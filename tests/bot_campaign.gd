extends "res://tests/bot_day.gd"
## Robot de la partida completa (Fase 12): juega desde la carretilla en el barrio hasta tener la casa,
## en las escenas de verdad y día por día, como un jugador normal:
## - en la calle atiende igual que tests/bot_day.gd (compra, prepara, entrega, regatea y bota lo dañado);
## - al final de cada día compra la mejora más barata que alcance, desbloquea la plaza, compra el local
##   de La Esperanza, lo renueva (cada objeto toma su tiempo más 3 s de caminar), lo amuebla, abre la
##   pescadería y compra la casa;
## - anota el día y el dinero de cada etapa, y los días sin avanzar (dónde se atasca).
## Escribe el informe en docs/balance/PARTIDA_ROBOT.md (o en la ruta que se le pase).
## Uso (rápido, sin ventana):
##   godot --headless --fixed-fps 60 --path . res://tests/bot_campaign.tscn -- [días máximos] [segundos por pescado] [semilla] [informe] [velocidad] [estres] [plata inicial]
## La velocidad (por defecto 4) acelera el tiempo del juego, como la medición de rendimiento: el robot
## y los clientes hacen lo mismo, solo que la simulación termina antes.
## Con "seguir" no para al comprar la casa (sigue en la pescadería hasta los días máximos).
## Con "estres" (Fase 12, Paso 1) tampoco para al comprar la casa: sigue hasta los días máximos rotando por
## la pescadería, las zonas que vaya desbloqueando y la casa; cada noche guarda la partida, la vuelve a
## abrir (como el menú principal), compara que quedó igual y arma la escena de cero; y anota cada día la
## memoria, los objetos, los nodos, los nodos huérfanos y el tiempo de cada cuadro (para ver fugas o
## caídas de rendimiento). La plata inicial (opcional) sirve para llegar antes a todos los lugares.
## Con la variable de entorno BOT_DEBUG=1 imprime cada 600 cuadros el estado del día y de la fila.

const LOCAL_ID := "local_esperanza"
const HOME_ID := "casa_esperanza"
## Muebles del primer local (las posiciones que usa la prueba de la pescadería).
const SHOP_FURNITURE := [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
	{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.5, "rot": 0}]
const HOME_FURNITURE := [{"id": "bed_single", "x": 2.0, "z": -2.0, "rot": 0}]
## Plata que el robot guarda siempre (como haría un jugador cuidadoso).
const RESERVE := 40.0
## Segundos de caminar entre un objeto y otro al renovar.
const WALK_SECONDS := 3.0

var max_days := 120
var report_path := "res://docs/balance/PARTIDA_ROBOT.md"
## Etapas alcanzadas: id → {day, money, reputation}.
var stages := {}
const STAGE_ORDER := ["first_tool", "plaza", "tricycle", "local_bought", "local_renovated", "shop_open", "home_bought"]
const STAGE_NAMES := {"first_tool": "Primera mejora", "tricycle": "Triciclo", "plaza": "Permiso de la plaza",
	"local_bought": "Compra del local", "local_renovated": "Local renovado", "shop_open": "Pescadería abierta",
	"home_bought": "Casa propia"}
var _days: Array = []
var _last_stage_day := 0
var _stuck: Array = []
var _start_usec := 0
## Modo estrés (ver arriba).
var stress := false
## Seguir jugando después de comprar la casa ("seguir" o "estres").
var keep_going := false
var _frame_ms_sum := 0.0
var _frame_count := 0
var _frame_ms_max := 0.0
## Diferencias al guardar y volver a abrir la partida (debe quedar vacío).
var _roundtrip_errors: Array[String] = []
var _dbg_frames := 0
var _last_frame_usec := 0
## Al empezar cada día se revisa el pescado que quedó de días anteriores.
var _fresh_start := true


func _open_menus() -> String:
	var open := []
	if site and "menus" in site:
		for k in site.menus:
			if site.menus[k] is CanvasItem and site.menus[k].visible or site.menus[k] is CanvasLayer and site.menus[k].visible:
				open.append(k)
	return ",".join(open)
## Lugares por los que rota el modo estrés cuando ya tiene la pescadería.
const STRESS_ZONES := ["plaza", "giron", "floridablanca", "noruega"]


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		max_days = int(args[0])
	if args.size() > 1:
		handling_seconds = float(args[1])
	seed(int(args[2]) if args.size() > 2 else 12)
	if args.size() > 3:
		report_path = args[3]
	Engine.time_scale = float(args[4]) if args.size() > 4 else 4.0
	stress = args.size() > 5 and args[5] == "estres"
	keep_going = args.size() > 5 and args[5] in ["estres", "seguir"]
	_start_usec = Time.get_ticks_usec()
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	if args.size() > 6:
		GameState.money = float(args[6])
	if stress:
		# Una ranura aparte: no toca las partidas del jugador.
		SaveGame.base = "user://estres_partida_%s" % (args[2] if args.size() > 2 else "12")
		SaveGame.select_slot(1)
		SaveGame.delete()
		GameState.achievements_path = "user://estres_logros_%s.json" % (args[2] if args.size() > 2 else "12")
	GameState.day_ended.connect(_on_day_ended)
	_load_site()


## Arma la escena del lugar de hoy (calle, local en renovación, pescadería o casa).
func _load_site() -> void:
	if site:
		# Como change_scene_to_file: la escena vieja sale del árbol antes de que entre la nueva (al salir
		# marca el día como terminado; si saliera después, apagaría el día que la nueva ya empezó).
		remove_child(site)
		site.queue_free()
		site = null
	cart = null
	board = null
	spawner = null
	site = load(GameState.get_location_scene_path()).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	if site is RenovationSite:
		if GameState.activity_mode == "shop":
			cart = site.shop_stock
			board = cart.get_node("CuttingBoard")
			spawner = site.shop
	else:
		cart = site.cart
		board = site.board
		spawner = site.spawner
	player = site.player


func _process(delta: float) -> void:
	if stress:
		# Tiempo real de cada cuadro (sin ventana es lo que tarda la simulación: si crece con los días, algo se acumula).
		var now := Time.get_ticks_usec()
		if _last_frame_usec > 0:
			var ms := float(now - _last_frame_usec) / 1000.0
			_frame_ms_sum += ms
			_frame_count += 1
			_frame_ms_max = maxf(_frame_ms_max, ms)
		_last_frame_usec = now
	_dbg_frames += 1
	if OS.has_environment("BOT_DEBUG") and _dbg_frames % 600 == 0:
		print("DBG f=%d running=%s paused=%s t=%.1f site=%s cart=%s menus=%s" % [_dbg_frames, GameState.day_running, get_tree().paused,
			GameState.time_minutes, site.name if site else "null", cart != null, _open_menus()])
		if spawner and cart:
			var states := []
			for c in spawner.queue:
				states.append("%s:%s" % [c.state, c.order.species_id if c.order else "-"])
			print("    cola=%s pescado=%d tabla=%s busy=%.1f clientes=%d tasa=%.4f auto=%s proc=%s entree=%s hora=%.2f rep=%.2f cal=%.2f zona=%s" % [states,
				cart.get_fish().size(), board.fish != null, _busy, spawner.customers.size(), GameState.passersby_per_second(),
				spawner.auto_spawn, spawner.can_process(), spawner.is_inside_tree(), GameState.hour_flow_multiplier(),
				GameState.reputation_flow_multiplier(), GameState.calendar_flow_multiplier(), GameState.zone_id])
	if not GameState.day_running or get_tree().paused or site == null:
		return
	if site is RenovationSite and GameState.activity_mode != "shop":
		_renovate(delta)
		return
	if cart == null:
		return
	super._process(delta)


## Día de renovación: termina un objeto tras otro (con su tiempo de trabajo más caminar) mientras
## alcance la plata de los materiales. Si no queda nada por hacer, el día se termina.
func _renovate(delta: float) -> void:
	_busy -= delta
	if _busy > 0.0:
		return
	for o: RenoObject in (site as RenovationSite).objects:
		# Todos los arreglos: los de mantener clic, los instantáneos y los del minijuego (como si le
		# saliera bien). Si no alcanza la plata para uno, sigue con los demás.
		if not is_instance_valid(o) or o.done or GameState.money < o.material_cost() + RESERVE:
			continue
		var seconds := (o.work_seconds() if o.mode != RenoObject.Mode.INSTANT else 0.0) + WALK_SECONDS
		if o is RenoPaintPanel:
			# Pintar es mantener clic con un color distinto del que tiene la pared (cuando ya no tiene manchas).
			var panel := o as RenoPaintPanel
			if panel.is_blocked():
				continue
			if site.paint_color_index == panel.color_index:
				site.cycle_paint_color(1)
			panel.work(panel.work_seconds() + 0.01)
			if panel.done:
				_busy = seconds
				return
			continue
		if o.finish():
			_busy = seconds
			return
	# Nada más por hacer hoy: se pasa al día siguiente (como el jugador que duerme temprano).
	if GameState.day_running:
		GameState.advance_minutes(24 * 60)


func _on_day_ended(summary: Dictionary) -> void:
	_results.append(summary)
	var place := "%s/%s" % [summary.get("zone", GameState.zone_id), GameState.activity_mode if GameState.activity_mode != "" else "calle"]
	_days.append({"day": summary.day, "place": place, "money": GameState.money, "reputation": GameState.reputation,
		"profit": summary.get("profit", 0.0), "served": summary.get("served", 0), "lost": summary.get("lost", 0),
		"mem": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"orphans": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		"resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"frame_ms": _frame_ms_sum / maxf(_frame_count, 1), "frame_max": _frame_ms_max})
	_frame_ms_sum = 0.0
	_frame_count = 0
	_frame_ms_max = 0.0
	_last_frame_usec = 0
	print("Día %d %s: ganancia %s, atendidos %d, perdidos %d, reputación %.2f, dinero %s, memoria %.1f MB" % [summary.day, place,
		GameState.format_money(summary.get("profit", 0.0)), summary.get("served", 0), summary.get("lost", 0),
		GameState.reputation, GameState.format_money(GameState.money), Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0])
	if OS.has_environment("BOT_DEBUG"):
		var cache: Dictionary = MeshBuilder._arrays_cache
		var bytes := 0
		for k in cache:
			bytes += var_to_bytes(cache[k]).size()
		print("    caché de formas: %d entradas, %.1f MB; materiales de color: %d; íconos: %d" % [cache.size(), bytes / 1048576.0,
			ArtMaterials._colored.size(), HudIcon._baked.size()])
	var choice := _plan_next_day()
	if stress and stages.has("shop_open"):
		choice = _stress_choice()
	# El informe se reescribe cada día: si la corrida se corta, queda hasta el último día jugado.
	var last_day := (stages.has("home_bought") and not keep_going) or _results.size() >= max_days
	_write_report(last_day)
	if last_day:
		get_tree().quit()
		return
	(func() -> void:
		if site and site.menus.has("summary"):
			site.menus["summary"].close()
		var before := GameState.get_location_scene_path()
		GameState.advance_day(choice)
		_fresh_start = true
		if stress:
			# Como al cerrar el juego y abrirlo otra vez desde el menú.
			_save_roundtrip()
			_load_site()
		elif GameState.get_location_scene_path() != before or not site.is_current_location():
			# Como el juego: también se rearma al pasar del local en renovación a la pescadería abierta
			# (es la misma escena, pero con vitrinas y clientes).
			_load_site()
		else:
			site._begin_day()).call_deferred()


## Como un jugador: si el primero de la fila pide algo que no hay en la carretilla (o no le sirve), va al
## mayorista y lo compra; si no cabe, bota el pescado más viejo. (El robot de un día solo compraba con
## la carretilla casi vacía: con pescado viejo de otros días podía pasar un día entero sin vender.)
func _restock() -> void:
	if _fresh_start:
		# Al empezar el día bota el pescado viejo de otros días (regular o dañado), como un jugador cuidadoso:
		# los clientes solo piden lo que hay en buen estado, y con la carretilla llena de pescado viejo no se vende.
		_fresh_start = false
		for fish in cart.get_fish():
			if int(fish.get_quality()) >= Economy.Quality.REGULAR:
				_trash(fish)
	for fish in cart.get_fish():
		if fish.get_quality() == Economy.Quality.BAD:
			_trash(fish)
	super._restock()
	if board.fish != null:
		return
	var front := _target_customer()
	if front == null or front.order == null:
		return
	var min_quality: int = front.ctype.min_quality if front.ctype else 2
	for fish in cart.get_fish():
		if fish.is_compatible_with(front.order) and int(fish.get_quality()) <= min_quality:
			return
	if cart.free_slots() == 0:
		var worst: FishItem = null
		for fish in cart.get_fish():
			if worst == null or int(fish.get_quality()) > int(worst.get_quality()):
				worst = fish
		if worst == null:
			return
		_trash(worst)
	if cart.free_slots() > 0 and cart.buy_fish(GameState.get_species(front.order.species_id)) == FishCart.BuyResult.OK:
		_busy = handling_seconds * 3.0  # ir y volver del mayorista


## Bota un pescado en la caneca (el robot de un día lo devolvía a la carretilla si había espacio).
func _trash(fish: FishItem) -> void:
	player.interactor.grab(fish)
	if site.has_node("TrashCan"):
		player.interactor.give_to(site.get_node("TrashCan"))
	if player.interactor.held_item == fish:
		player.interactor.drop()
		fish.queue_free()


## Modo estrés: con la pescadería abierta, desbloquea las zonas que pueda y rota por todos los lugares.
func _stress_choice() -> String:
	for z: String in STRESS_ZONES:
		if GameState.zone_unlock_problem(z) == "" and GameState.money >= GameState.get_zone(z).unlock_cost + RESERVE + 200.0:
			GameState.unlock_zone(z)
	var places: Array[String] = [GameState.SHOP_CHOICE_PREFIX + LOCAL_ID]
	for z: String in STRESS_ZONES:
		if GameState.is_zone_unlocked(z):
			places.append(z)
	if GameState.owns_local(HOME_ID):
		places.append(GameState.LOCAL_CHOICE_PREFIX + HOME_ID)
	return places[_results.size() % places.size()]


## Guarda, abre la partida en un juego "nuevo" y compara que todo quedó igual (fuera de la hora del guardado).
func _save_roundtrip() -> void:
	var before := _normalized(GameState.to_save_dict())
	if not SaveGame.save():
		_roundtrip_errors.append("Día %d: no se pudo guardar" % GameState.day)
		return
	GameState.new_game()
	if not SaveGame.load_into_game():
		_roundtrip_errors.append("Día %d: no se pudo abrir lo guardado" % GameState.day)
		return
	var after := _normalized(GameState.to_save_dict())
	for key: String in before:
		if JSON.stringify(before[key], "", true) != JSON.stringify(after.get(key), "", true):
			_roundtrip_errors.append("Día %d: cambió \"%s\" al guardar y abrir" % [GameState.day, key])
	for key: String in after:
		if not before.has(key):
			_roundtrip_errors.append("Día %d: apareció \"%s\" al abrir" % [GameState.day, key])


## La partida como queda en el archivo (los números pasan por JSON igual que al guardar).
func _normalized(data: Dictionary) -> Dictionary:
	data.erase("saved_at")
	return JSON.parse_string(JSON.stringify(data))


## Decide qué comprar y adónde ir mañana. Devuelve la elección para GameState.advance_day.
func _plan_next_day() -> String:
	_buy_upgrades()
	if _any_tool_bought():
		_mark("first_tool")
	if GameState.get_tool_level(ToolData.Category.VEHICLE) >= 2:
		_mark("tricycle")
	# La plaza: en cuanto se pueda, se paga el permiso y se trabaja allá.
	if not GameState.is_zone_unlocked("plaza") and GameState.zone_unlock_problem("plaza") == "" \
			and GameState.money >= GameState.get_zone("plaza").unlock_cost + RESERVE:
		GameState.unlock_zone("plaza")
	if GameState.is_zone_unlocked("plaza"):
		_mark("plaza")
	# El local de La Esperanza: comprarlo, renovarlo, amoblarlo y abrir la pescadería.
	if not GameState.owns_local(LOCAL_ID) and GameState.local_purchase_problem(LOCAL_ID) == "" \
			and GameState.money >= GameState.get_local(LOCAL_ID).price + RESERVE + 120.0:
		GameState.buy_local(LOCAL_ID)
	if GameState.owns_local(LOCAL_ID):
		_mark("local_bought")
		var p := GameState.get_property(LOCAL_ID)
		if bool(p.get("completed", false)):
			_mark("local_renovated")
			if not GameState.shop_readiness(LOCAL_ID).ready:
				_furnish(LOCAL_ID, SHOP_FURNITURE)
			if GameState.shop_readiness(LOCAL_ID).ready:
				_mark("shop_open")
		# La casa (cuando la pescadería ya funciona).
		if stages.has("shop_open") and not GameState.owns_local(HOME_ID) and GameState.local_purchase_problem(HOME_ID) == "" \
				and GameState.money >= GameState.get_local(HOME_ID).price + RESERVE:
			GameState.buy_local(HOME_ID)
			_furnish(HOME_ID, HOME_FURNITURE)
			_mark("home_bought")
		if stages.has("shop_open"):
			return GameState.SHOP_CHOICE_PREFIX + LOCAL_ID
		if not bool(p.get("completed", false)):
			# Renueva si alcanza para materiales; si no, sale a vender un día.
			if GameState.money >= 60.0 + RESERVE:
				return GameState.LOCAL_CHOICE_PREFIX + LOCAL_ID
	var zone := "plaza" if GameState.is_zone_unlocked("plaza") else "barrio"
	_check_stuck()
	return zone


func _any_tool_bought() -> bool:
	for c in ToolData.Category.values():
		if GameState.get_tool_level(c) > 1:
			return true
	return false


## Compra los muebles que falten (pagando su precio) y los pone en el local.
func _furnish(local_id: String, items: Array) -> void:
	var placed := GameState.get_placed_furniture(local_id)
	for item: Dictionary in items:
		if placed.any(func(e: Dictionary) -> bool: return e.get("id") == item.id):
			continue
		var f := GameState.get_furniture(item.id)
		if f and GameState.spend(f.price, "furniture"):
			placed.append(item.duplicate())


func _mark(stage: String) -> void:
	if stages.has(stage):
		return
	var day: int = _results.size()
	stages[stage] = {"day": day, "money": GameState.money, "reputation": GameState.reputation}
	_last_stage_day = day
	print("  ETAPA %s: día %d, dinero %s, reputación %.2f" % [STAGE_NAMES[stage], day,
		GameState.format_money(GameState.money), GameState.reputation])


## Si pasan 6 días sin una etapa nueva, anota en qué se está esperando (para "dónde se atasca").
func _check_stuck() -> void:
	var day: int = _results.size()
	if day - _last_stage_day < 6 or (not _stuck.is_empty() and _stuck[-1].day > day - 6):
		return
	var next := ""
	for s in STAGE_ORDER:
		if not stages.has(s):
			next = s
			break
	var why := ""
	match next:
		"plaza":
			why = GameState.zone_unlock_problem("plaza")
		"local_bought":
			why = GameState.local_purchase_problem(LOCAL_ID)
		"home_bought":
			why = GameState.local_purchase_problem(HOME_ID)
	_stuck.append({"day": day, "waiting": STAGE_NAMES.get(next, next), "why": why if why != "" else "plata",
		"money": GameState.money, "reputation": GameState.reputation})


func _write_report(final := false) -> void:
	var minutes_per_day := 11.0
	var seconds := float(Time.get_ticks_usec() - _start_usec) / 1000000.0
	var lines: PackedStringArray = []
	lines.append("# Partida completa con el robot (carretilla → casa)")
	lines.append("")
	lines.append("Generado por `tests/bot_campaign.tscn` (Fase 12): el robot juega en las escenas de verdad, día por día, con %.0f s por pescado. Cada día de juego dura unos %d minutos." % [handling_seconds, int(minutes_per_day)])
	lines.append("Días jugados: %d (unos %.1f horas de juego). Tiempo de la simulación: %.0f s." % [_results.size(), _results.size() * minutes_per_day / 60.0, seconds])
	lines.append("")
	lines.append("## Etapas")
	lines.append("| Etapa | Día | Horas de juego | Dinero | Reputación |")
	lines.append("|---|---|---|---|---|")
	for s in STAGE_ORDER:
		if stages.has(s):
			var e: Dictionary = stages[s]
			lines.append("| %s | %d | %.1f | %s | %.2f |" % [STAGE_NAMES[s], e.day, e.day * minutes_per_day / 60.0,
				GameState.format_money(e.money), e.reputation])
		else:
			lines.append("| %s | — | — | — | — |" % STAGE_NAMES[s])
	lines.append("")
	lines.append("## Dónde se atasca (6 días o más sin una etapa nueva)")
	if _stuck.is_empty():
		lines.append("- En ninguna parte.")
	for st: Dictionary in _stuck:
		lines.append("- Día %d: esperando \"%s\" (%s); dinero %s, reputación %.2f." % [st.day, st.waiting, st.why,
			GameState.format_money(st.money), st.reputation])
	lines.append("")
	lines.append("## Día por día")
	lines.append("| Día | Lugar | Ganancia | Atendidos | Perdidos | Reputación | Dinero |")
	lines.append("|---|---|---|---|---|---|---|")
	for d: Dictionary in _days:
		lines.append("| %d | %s | %s | %d | %d | %.2f | %s |" % [d.day, d.place, GameState.format_money(d.profit), d.served,
			d.lost, d.reputation, GameState.format_money(d.money)])
	if stress:
		_append_stress_report(lines, final)
	var file := FileAccess.open(report_path, FileAccess.WRITE)
	if file:
		file.store_string("\n".join(lines) + "\n")
	if final:
		print("Informe: ", report_path)


## Modo estrés: memoria, objetos y tiempo por cuadro de cada día, y lo que cambió al guardar y abrir.
func _append_stress_report(lines: PackedStringArray, final: bool) -> void:
	lines.append("")
	lines.append("## Estabilidad (modo estrés)")
	lines.append("Cada noche se guardó la partida, se abrió de nuevo y se armó la escena de cero.")
	if _roundtrip_errors.is_empty():
		lines.append("- Guardar y abrir: igual las %d veces." % _days.size())
	for e in _roundtrip_errors:
		lines.append("- " + e)
	if final:
		print("ESTRES guardar y abrir: %d diferencias" % _roundtrip_errors.size())
	# Primera y última vez en cada lugar: si crecen la memoria, los objetos o los huérfanos, hay una fuga.
	var first := {}
	var last := {}
	for d: Dictionary in _days:
		if not first.has(d.place):
			first[d.place] = d
		last[d.place] = d
	lines.append("")
	lines.append("| Lugar | Días | Memoria (MB) | Objetos | Nodos | Huérfanos | ms por cuadro (medio, sin ventana) |")
	lines.append("|---|---|---|---|---|---|---|")
	for place: String in first:
		var a: Dictionary = first[place]
		var b: Dictionary = last[place]
		lines.append("| %s | %d → %d | %.1f → %.1f | %d → %d | %d → %d | %d → %d | %.2f → %.2f |" % [place, a.day, b.day,
			a.mem, b.mem, a.objects, b.objects, a.nodes, b.nodes, a.orphans, b.orphans, a.frame_ms, b.frame_ms])
		if final:
			print("ESTRES %s: días %d→%d, memoria %.1f→%.1f MB, objetos %d→%d, nodos %d→%d, huérfanos %d→%d, ms %.2f→%.2f" % [
			place, a.day, b.day, a.mem, b.mem, a.objects, b.objects, a.nodes, b.nodes, a.orphans, b.orphans, a.frame_ms, b.frame_ms])
	lines.append("")
	lines.append("| Día | Lugar | Memoria (MB) | Objetos | Nodos | Huérfanos | Recursos | ms medio | ms máximo |")
	lines.append("|---|---|---|---|---|---|---|---|---|")
	for d: Dictionary in _days:
		lines.append("| %d | %s | %.1f | %d | %d | %d | %d | %.2f | %.1f |" % [d.day, d.place, d.mem, d.objects, d.nodes,
			d.orphans, d.resources, d.frame_ms, d.frame_max])
