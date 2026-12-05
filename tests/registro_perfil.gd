class_name RegistroPerfil
extends Node
## Fase 17, Paso 3: el registro de un jugador sintético (SIMULADO). Lo pone el robot que juega con un perfil
## (tests/perfiles.gd) y anota, con el tiempo de juego a velocidad normal (el día jugado más el rato en los menús):
## - el minuto de la primera venta;
## - cada atasco de más de 2 minutos (ni una venta, ni una compra, ni una caja, ni una novedad) y dónde pasó;
## - cada tramo de más de 20 minutos sin algo nuevo (misión, logro, herramienta, zona, etapa, línea, especie);
## - la curva de la plata (cada 10 minutos de juego);
## - los errores y avisos del motor;
## - los FPS del servidor y las llamadas de dibujo (sin pantalla no hay dibujo: se anota así);
## - cuántas veces suena el mismo efecto (el mismo archivo) en un minuto, como máximo (Fase 21, aspecto 6).

const STUCK_SECONDS := 120.0
const GAP_SECONDS := 1200.0
const MONEY_EVERY := 600.0
const PERF_EVERY_MSEC := 5000
## La meta del aspecto 6: ningún efecto idéntico más de 6 veces por minuto.
const SAME_SOUND_PER_MINUTE := 6

## Cuenta los errores y avisos del motor (lo puede llamar desde otro hilo).
class Contador extends Logger:
	var errors := 0
	var warnings := 0
	var first: Array[String] = []
	var _mutex := Mutex.new()

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		_mutex.lock()
		if error_type == ERROR_TYPE_WARNING:
			warnings += 1
		else:
			errors += 1
		if first.size() < 12:
			first.append("%s %s (%s:%d %s)" % ["AVISO" if error_type == ERROR_TYPE_WARNING else "ERROR",
				rationale if rationale != "" else code, file.get_file(), line, function])
		_mutex.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass


var profile: Dictionary
var path := ""
var act := "1"
## Qué estaba haciendo el robot (para decir dónde se atascó): lo llena el robot.
var doing := Callable()
## Segundos de juego a velocidad normal: los del día (delta ya trae la velocidad) más los de los menús.
var t := 0.0
var first_sale := -1.0
var stuck: Array[Dictionary] = []
var gaps: Array[Dictionary] = []
var novelties: Array[Dictionary] = []
var money_curve: Array[Array] = []
var notices: Array[String] = []
var _last_progress := 0.0
var _stuck_open := false
var _last_novelty := 0.0
var _last_money_sample := -MONEY_EVERY
var _last_perf_msec := 0
var _fps: Array[float] = []
## Fase 21: los momentos (en tiempo de juego) en que sonó cada archivo, y lo más que sonó cada uno en un minuto.
var _sound_times := {}
var sound_max_per_minute := {}
var sound_total := {}
var _draws: Array[int] = []
var _counter := Contador.new()
var _seen := {}
var _money := 0.0
var _sold := 0
var _boxes := 0


func _ready() -> void:
	name = "RegistroPerfil"
	process_mode = Node.PROCESS_MODE_ALWAYS
	OS.add_logger(_counter)
	Audio.sound_played.connect(_on_sound)
	_money = GameState.money
	GameState.goal_completed.connect(func(g: GoalData, is_achievement: bool) -> void:
		novelty(("Logro: " if is_achievement else "Misión: ") + tr(g.title_key)))
	GameState.tool_bought.connect(func(tool: ToolData) -> void: novelty("Herramienta: " + tr(tool.name_key)))
	GameState.zone_unlocked.connect(func(z: String) -> void: novelty("Zona: " + tr(GameState.get_zone(z).name_key)))
	GameState.day_started.connect(func(_day: int) -> void: _begin_day())
	GameState.notify_important.connect(func(text: String) -> void:
		if notices.size() < 40:
			notices.append("%s  %s" % [clock(t), text.replace("\n", " / ")]))


func _on_sound(file_path: String, pitch: float) -> void:
	# El mismo archivo con otro tono pedido (el que sube con cada paso) no es el mismo sonido.
	var sound_path := file_path if is_equal_approx(pitch, 1.0) else "%s@%.2f" % [file_path, pitch]
	var times: Array = _sound_times.get(sound_path, [])
	times.append(t)
	while not times.is_empty() and t - float(times[0]) > 60.0:
		times.pop_front()
	_sound_times[sound_path] = times
	sound_total[sound_path] = int(sound_total.get(sound_path, 0)) + 1
	sound_max_per_minute[sound_path] = maxi(int(sound_max_per_minute.get(sound_path, 0)), times.size())


## Los efectos que más se repiten en un minuto (archivo y veces), de más a menos.
func sounds_by_repetition() -> Array:
	var rows: Array = []
	for p: String in sound_max_per_minute:
		rows.append([p.get_file().replace(".ogg", ""), int(sound_max_per_minute[p]), int(sound_total[p])])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	return rows


func _exit_tree() -> void:
	OS.remove_logger(_counter)


func _process(delta: float) -> void:
	# En el segundo acto solo cuenta el tiempo en la finca (el robot llega desde el último día de la pescadería).
	if GameState.day_running and not get_tree().paused and (act != "2" or GameState.is_plant()):
		t += delta
	_watch()
	var now := Time.get_ticks_msec()
	if now - _last_perf_msec >= PERF_EVERY_MSEC:
		_last_perf_msec = now
		_fps.append(Engine.get_frames_per_second())
		_draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))


## Suma el rato en el resumen y los menús de cada noche (según cuánto lee el perfil).
func add_menu_time(seconds: float) -> void:
	t += seconds


func progress() -> void:
	_last_progress = t
	_stuck_open = false


func novelty(text: String) -> void:
	if t - _last_novelty > GAP_SECONDS:
		gaps.append({"from": _last_novelty, "to": t, "next": text})
	_last_novelty = t
	novelties.append({"t": t, "day": GameState.day, "text": text})
	progress()


## Fase 19: lo nuevo también es la primera vez de cada evento, temporada y tipo de cliente (sin contar las
## repeticiones), como propuso `docs/beta/perfiles/LEEME.md` para la meta del aspecto 4.
var _firsts := {}
var _last_firsts_scan := -10.0
## Fase 22 (aspecto 9): lo que pasó cada día, para ver si un día repite al anterior: {day, place, weather, season,
## news, events: {tipo: true}, customers: {tipo: veces}}.
var days: Array[Dictionary] = []
var _seen_customers := {}


func _first_time(key: String, text: String) -> void:
	if _firsts.has(key):
		return
	_firsts[key] = true
	novelty(text)


## Fase 22: abre el registro del día que empieza (el clima, la temporada y las noticias se saben en la mañana).
func _begin_day() -> void:
	var season := GameState.active_season()
	var news: Array[String] = []
	for n: Dictionary in GameState.market_news:
		news.append("%s %s" % [n.get("type", ""), n.get("species", "")])
	days.append({"day": GameState.day, "place": "finca" if GameState.is_plant() else (GameState.activity if GameState.activity != "" else GameState.zone_id),
		"weather": GameState.Weather.keys()[GameState.weather].to_lower(), "season": season.id if season else "",
		"news": ", ".join(news), "events": {}, "customers": {}, "crowd": GameState.crowd_type()})


func _scan_firsts() -> void:
	var today: Dictionary = days.back() if not days.is_empty() and int(days.back()["day"]) == GameState.day else {}
	for ev: Dictionary in GameState.street_events:
		if bool(ev.get("fired", false)):
			_first_time("event_" + str(ev.get("type", "")), "Evento nuevo: " + str(ev.get("type", "")))
			if not today.is_empty():
				today["events"][str(ev.get("type", ""))] = true
	var season := GameState.active_season()
	if season and GameState.day_running:
		_first_time("season_" + season.id, "Temporada: " + tr(season.name_key))
	for spawner: Node in get_tree().get_nodes_in_group(CustomerSpawner.GROUP):
		for c: Variant in spawner.customers:
			if is_instance_valid(c) and c is Customer and (c as Customer).ctype:
				var ctype: CustomerType = (c as Customer).ctype
				_first_time("customer_" + ctype.id, "Cliente nuevo: " + tr(ctype.name_key))
				# Cada persona cuenta una vez por día (se la ve en muchos barridos).
				if not today.is_empty() and not _seen_customers.has(c.get_instance_id()):
					_seen_customers[c.get_instance_id()] = true
					today["customers"][ctype.id] = int(today["customers"].get(ctype.id, 0)) + 1


func _watch() -> void:
	if t - _last_firsts_scan >= 1.0:
		_last_firsts_scan = t
		_scan_firsts()
	# Ventas (primer acto) y cajas (segundo acto) son avance; la primera venta se anota aparte.
	var sold := int(GameState.stats.get("fish_sold", 0)) if GameState.stats else 0
	if sold != _sold:
		if sold > _sold and first_sale < 0.0 and act != "2":
			first_sale = t
		_sold = sold
		progress()
	if GameState.plant:
		var boxes := 0
		for line in GameState.plant.lines:
			boxes += line.boxes_total
		if boxes != _boxes:
			_boxes = boxes
			progress()
		if first_sale < 0.0 and act == "2" and float(GameState.stats.get("plant_sales", 0.0)) > 0.0:
			first_sale = t
		_novel_value("Etapa %d" % GameState.plant.stage, "stage_%d" % GameState.plant.stage)
		_novel_value("Líneas abiertas: %d" % GameState.plant.open_lines(), "lines_%d" % GameState.plant.open_lines())
		_novel_value("Libreta: %d entradas" % GameState.plant.notebook.size(), "notebook_%d" % (GameState.plant.notebook.size() / 4))
		# Fase 19: cada ruta de exportación que se abre es algo nuevo, como una línea (un destino y un barco nuevos).
		if not GameState.plant.routes.is_empty():
			_novel_value("Rutas de exportación: %d" % GameState.plant.routes.size(), "routes_%d" % GameState.plant.routes.size())
	if not is_equal_approx(GameState.money, _money):
		_money = GameState.money
		progress()
	if t - _last_money_sample >= MONEY_EVERY:
		_last_money_sample = t
		# Fase 24: con lo vendido hasta ahí (pescados, kilos, clientes), para poner las metas chicas donde faltan.
		money_curve.append([t, GameState.day, GameState.money, int(GameState.lifetime_value("fish_sold")),
			int(GameState.lifetime_value("kg_sold")), int(GameState.lifetime_value("served"))])
	if GameState.day_running and not _stuck_open and t - _last_progress > STUCK_SECONDS:
		# Solo cuenta mientras vende: en la obra, la casa o los menús no hay ventas y no es un atasco.
		var what := str(doing.call()) if doing.is_valid() else ""
		if what.begins_with("fuera"):
			_last_progress = t
			return
		_stuck_open = true
		var place := "la finca" if GameState.is_plant() else (GameState.activity if GameState.activity != "" else GameState.zone_id)
		var minutes := int(GameState.time_minutes)
		var where := "%s, %02d:%02d" % [place, minutes / 60, minutes % 60]
		stuck.append({"t": _last_progress, "day": GameState.day, "where": where, "doing": str(doing.call()) if doing.is_valid() else ""})


func _novel_value(text: String, key: String) -> void:
	if _seen.has(key):
		return
	_seen[key] = true
	if _seen.size() > 1:
		novelty(text)


## Fase 22 (aspecto 9): un día repite al anterior si tuvo los mismos eventos y los mismos tipos de cliente (y en el
## mismo lugar). Una semana trae algo si tiene una novedad (una primera vez de cualquier cosa).
static func same_as(a: Dictionary, b: Dictionary) -> bool:
	return a["place"] == b["place"] and str(a.get("crowd", "")) == str(b.get("crowd", "")) and (a["events"] as Dictionary).keys().size() == (b["events"] as Dictionary).keys().size() \
		and (a["events"] as Dictionary).keys().all(func(k: Variant) -> bool: return (b["events"] as Dictionary).has(k)) \
		and (a["customers"] as Dictionary).keys().size() == (b["customers"] as Dictionary).keys().size() \
		and (a["customers"] as Dictionary).keys().all(func(k: Variant) -> bool: return (b["customers"] as Dictionary).has(k))


func repeated_days() -> Array[int]:
	var result: Array[int] = []
	for i in range(1, days.size()):
		if same_as(days[i], days[i - 1]):
			result.append(int(days[i]["day"]))
	return result


func weeks_without_novelty() -> Array[int]:
	var result: Array[int] = []
	if days.is_empty():
		return result
	var last_day := int(days.back()["day"])
	for week in range(1, last_day / 7 + 1):
		var from := (week - 1) * 7 + 1
		if not novelties.any(func(n: Dictionary) -> bool: return int(n["day"]) >= from and int(n["day"]) < from + 7):
			result.append(week)
	return result


func days_section() -> PackedStringArray:
	var lines: PackedStringArray = []
	if days.is_empty():
		return lines
	var rep := repeated_days()
	var empty_weeks := weeks_without_novelty()
	lines.append("## Cada día (variedad, aspecto 9)")
	lines.append("Días iguales al anterior (mismo lugar, mismos eventos, mismos tipos de cliente y el mismo \"cliente del día\"): **%d**%s. Semanas sin nada nuevo: **%d**%s." % [
		rep.size(), "" if rep.is_empty() else " (" + ", ".join(rep.map(func(d: int) -> String: return str(d))) + ")",
		empty_weeks.size(), "" if empty_weeks.is_empty() else " (" + ", ".join(empty_weeks.map(func(w: int) -> String: return str(w))) + ")"])
	lines.append("")
	lines.append("| Día | Lugar | Clima | Temporada | Noticias | Eventos | Cliente del día | Clientes (tipo × veces) | ¿Igual al anterior? |")
	lines.append("|---|---|---|---|---|---|---|---|---|")
	for i in days.size():
		var d: Dictionary = days[i]
		var customers: PackedStringArray = []
		for k: String in d["customers"]:
			customers.append("%s ×%d" % [k, d["customers"][k]])
		lines.append("| %d | %s | %s | %s | %s | %s | %s | %s | %s |" % [d["day"], d["place"], d["weather"], d["season"], d["news"],
			", ".join((d["events"] as Dictionary).keys()), d.get("crowd", ""), ", ".join(customers), "**sí**" if rep.has(int(d["day"])) else ""])
	lines.append("")
	return lines


static func clock(seconds: float) -> String:
	return "%d:%02d" % [int(seconds / 3600.0), int(fmod(seconds / 60.0, 60.0))]


## Escribe el registro en Markdown. `extra` son líneas del robot (por ejemplo, su resumen).
func write(extra: PackedStringArray = PackedStringArray()) -> void:
	if path == "":
		return
	# El registro se reescribe cada noche: el tramo abierto hasta ahora va solo en esta copia.
	var all_gaps := gaps.duplicate()
	if t - _last_novelty > GAP_SECONDS:
		all_gaps.append({"from": _last_novelty, "to": t, "next": "(hasta ahora)"})
	var lines: PackedStringArray = []
	lines.append("# Jugador sintético: %s (acto %s)" % [profile.get("nombre", "?"), act])
	lines.append("")
	lines.append("> **Simulado**: lo jugó un robot con el perfil \"%s\" (tests/perfiles.gd) en las escenas de verdad. No es una persona." % profile.get("id", "?"))
	lines.append("> Tiempos en horas:minutos de juego a velocidad normal (el día jugado más el rato en los menús).")
	lines.append("")
	lines.append("- Perfil: %d s por pescado, lectura ×%.1f, errores de corte %d %%, de precio %d %%, deja ir %d %% de los clientes, reserva ×%.1f%s%s%s." % [
		int(profile.get("segundos_pescado", 0)), float(profile.get("lectura", 1.0)), roundi(float(profile.get("error_corte", 0)) * 100),
		roundi(float(profile.get("error_precio", 0)) * 100), roundi(float(profile.get("deja_ir", 0)) * 100), float(profile.get("reserva", 1.0)),
		", solo mando" if profile.get("mando", false) else "", ", Steam Deck (1280×800, texto 120 %, calidad Baja)" if profile.get("deck", false) else "",
		", completista" if profile.get("completista", false) else ""])
	lines.append("- Jugado: %s (día %d), %d novedades." % [clock(t), GameState.day, novelties.size()])
	lines.append("- Primera venta: %s." % ("no vendió" if first_sale < 0.0 else "a los %s (%.1f min)" % [clock(first_sale), first_sale / 60.0]))
	lines.append("- Atascos de más de 2 minutos: %d." % stuck.size())
	lines.append("- Tramos de más de 20 minutos sin algo nuevo: %d." % all_gaps.size())
	lines.append("- Errores del motor: %d · avisos: %d." % [_counter.errors, _counter.warnings])
	var fps_avg := 0.0
	for f in _fps:
		fps_avg += f
	fps_avg = fps_avg / maxf(_fps.size(), 1.0)
	var draw_max := 0
	var draw_sum := 0
	for d in _draws:
		draw_max = maxi(draw_max, d)
		draw_sum += d
	if draw_max == 0:
		lines.append("- FPS del servidor: %.0f de promedio (sin pantalla: no hay llamadas de dibujo que medir)." % fps_avg)
	else:
		lines.append("- FPS del servidor: %.0f de promedio · llamadas de dibujo: %d de promedio, %d como máximo." % [fps_avg, draw_sum / maxi(_draws.size(), 1), draw_max])
	var sounds := sounds_by_repetition()
	var over := sounds.filter(func(r: Array) -> bool: return r[1] > SAME_SOUND_PER_MINUTE)
	lines.append("- Efectos que suenan iguales (el mismo archivo) más de %d veces en un minuto: %d%s." % [SAME_SOUND_PER_MINUTE,
		over.size(), "" if over.is_empty() else " (" + ", ".join(over.map(func(r: Array) -> String: return "%s %d" % [r[0], r[1]])) + ")"])
	lines.append_array(extra)
	lines.append("")
	lines.append("## Efectos: lo más que suena el mismo archivo en un minuto")
	lines.append("| Archivo | Veces en un minuto (máximo) | Veces en total |")
	lines.append("|---|---|---|")
	for r: Array in sounds.slice(0, 15):
		lines.append("| %s | %d | %d |" % r)
	lines.append("")
	lines.append("## Atascos (más de 2 minutos sin avanzar)")
	if stuck.is_empty():
		lines.append("Ninguno.")
	for s in stuck.slice(0, 40):
		lines.append("- %s (día %d) en %s%s" % [clock(s["t"]), s["day"], s["where"], " · " + str(s["doing"]) if str(s["doing"]) != "" else ""])
	lines.append("")
	lines.append("## Tramos de más de 20 minutos sin algo nuevo")
	if all_gaps.is_empty():
		lines.append("Ninguno.")
	for g in all_gaps:
		lines.append("- de %s a %s (%.0f min), hasta: %s" % [clock(g["from"]), clock(g["to"]), (float(g["to"]) - float(g["from"])) / 60.0, g["next"]])
	lines.append("")
	lines.append_array(days_section())
	lines.append("## La plata")
	lines.append("| Tiempo | Día | Plata | Pescados vendidos | Kilos | Clientes atendidos |")
	lines.append("|---|---|---|---|---|---|")
	var step := maxi(1, money_curve.size() / 120)
	for i in range(0, money_curve.size(), step):
		var m: Array = money_curve[i]
		lines.append("| %s | %d | %s | %d | %d | %d |" % [clock(m[0]), m[1], GameState.format_money(m[2]), m[3], m[4], m[5]])
	lines.append("")
	lines.append("## Novedades")
	for n in novelties.slice(0, 200):
		lines.append("- %s (día %d) %s" % [clock(n["t"]), n["day"], n["text"]])
	lines.append("")
	lines.append("## Avisos importantes del juego")
	if notices.is_empty():
		lines.append("Ninguno.")
	for n in notices:
		lines.append("- " + n)
	lines.append("")
	lines.append("## Errores y avisos del motor")
	if _counter.first.is_empty():
		lines.append("Ninguno.")
	for e in _counter.first:
		lines.append("- " + e)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string("\n".join(lines) + "\n")
		f.close()
