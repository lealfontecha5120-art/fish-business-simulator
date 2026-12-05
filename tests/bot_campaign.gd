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
## Paso 5 (ritmo y balance): el robot sigue la lista de misiones en orden (ahorra para
## la próxima meta y compra herramientas con lo que sobra; contrata cuando la misión lo pide; después de la
## casa abre las zonas y va a Noruega por la misión del salmón) y anota cada novedad (misión, logro,
## herramienta, zona, lugar nuevo, empleado, evento nuevo y temporada) con el tiempo de juego de verdad
## (lo que dura cada día a velocidad normal, más un rato en los menús), para ver los tramos sin novedad.
## Con "seguir" termina cuando ya no quedan misiones (o en los días máximos).
## Sigue la lista de misiones (no el resumen de la noche, que también propone la mejora más barata): guarda
## para lo que pide la próxima misión (zona o local), compra mejoras si la misión lo pide, contrata a quien la
## misión necesita (por ejemplo al domiciliario para los domicilios), va a conocer cada zona nueva el día siguiente de abrirla, y empieza sin
## logros de otras partidas (cada logro cuenta como novedad, como en un computador nuevo). También anota como
## novedad el primer mueble de cada clase.

const LOCAL_ID := "local_esperanza"
const HOME_ID := "casa_esperanza"
## Muebles del primer local (las posiciones que usa la prueba de la pescadería).
## Fase 24 (D-416): lo más barato de cada cosa, como lo dice la lista del modo construir (la mesa con hielo de
## exhibición y la tabla de preparación; antes, la vitrina y la mesa de acero, $130 más).
const SHOP_FURNITURE := [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "ice_table", "x": 2.0, "z": -0.5, "rot": 0},
	{"id": "pro_board", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.5, "rot": 0}]
const HOME_FURNITURE := [{"id": "bed_single", "x": 2.0, "z": -2.0, "rot": 0}]
## Paso 5: muebles de una segunda pescadería en el local de la plaza (si una misión la pide), con paso libre
## de la puerta a la caja y a la vitrina.
const SECOND_SHOP_ID := "local_plaza"
const SECOND_SHOP_FURNITURE := [{"id": "fridge", "x": 3.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 1.0, "z": -0.5, "rot": 0},
	{"id": "steel_table", "x": -1.0, "z": -2.0, "rot": 0}, {"id": "register", "x": -2.5, "z": 1.0, "rot": 0},
	{"id": "sink", "x": -3.0, "z": -2.0, "rot": 0}]
## Plata que el robot guarda siempre (como haría un jugador cuidadoso).
const RESERVE := 40.0
## Fase 17: la plata que guarda el perfil (la del robot de siempre por su "reserva").
func _reserve() -> float:
	return RESERVE * float(perfil.get("reserva", 1.0))


## Segundos de caminar entre un objeto y otro al renovar.
const WALK_SECONDS := 3.0
## Paso 5: tiempo que una persona pasa cada día en el resumen y en los menús (comprar, contratar, elegir).
const MENU_SECONDS_PER_DAY := 45.0
## Paso 5: los tramos sin novedad no deberían pasar de 45 minutos (y lo ideal es algo nuevo cada 15 a 30).
const MAX_GAP_MINUTES := 45.0
## Paso 5: zonas que abre el robot después de la casa (en el orden de las misiones).
const LATER_ZONES := ["giron", "floridablanca", "noruega"]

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
## Paso 5: segundos de juego a velocidad normal (el día jugado más los menús) y las novedades.
var _play_seconds := 0.0
var _novelties: Array = []
var _seen := {}
## Zona recién abierta que el robot va a conocer mañana.
var _visit_zone := ""
## Segunda pescadería (si una misión la pidió y ya se compró).
var _second_shop := ""
## Paso 6: tipos de cliente que llegaron hoy (para ver si un día se parece a otro).
var _day_types := {}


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
	var opts := PerfilJugador.parse_args(OS.get_cmdline_user_args())
	var args: Array[String] = opts["positional"]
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
	# Logros aparte y de cero (no toca los del jugador; como un jugador nuevo, cada logro es una novedad).
	GameState.achievements_path = "user://%s_logros_%s.json" % ["estres" if stress else "ritmo", args[2] if args.size() > 2 else "12"]
	for path: String in [GameState.achievements_path, GameState.achievements_path + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	GameState.achievements_unlocked.clear()
	GameState.day_ended.connect(_on_day_ended)
	GameState.goal_completed.connect(func(g: GoalData, is_achievement: bool) -> void:
		_novelty(("Logro: " if is_achievement else "Misión: ") + tr(g.title_key)))
	GameState.tool_bought.connect(func(t: ToolData) -> void: _novelty("Herramienta: " + tr(t.name_key)))
	GameState.zone_unlocked.connect(func(z: String) -> void: _novelty("Zona nueva: " + tr(GameState.get_zone(z).name_key)))
	_load_site()
	# Fase 17: el perfil de jugador sintético y su registro (si se pidieron).
	_setup_profile(opts, "1")


## Paso 5: anota una novedad con el tiempo de juego.
func _novelty(text: String) -> void:
	_novelties.append({"seconds": _play_seconds, "day": GameState.day, "text": text})
	print("  NOVEDAD %s: %s (día %d)" % [_clock(_play_seconds), text, GameState.day])


func _clock(seconds: float) -> String:
	return "%d:%02d" % [int(seconds / 3600.0), int(fmod(seconds / 60.0, 60.0))]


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
	if GameState.day_running and not get_tree().paused:
		_play_seconds += delta  # delta ya viene con la velocidad: son segundos de juego a velocidad normal
		if spawner and _dbg_frames % 30 == 0:
			for c in spawner.queue:
				if c.ctype:
					_day_types[c.ctype.id] = true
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
		if not is_instance_valid(o) or o.done or GameState.money < o.material_cost() + _reserve():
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
	_day_novelties(place)
	_play_seconds += MENU_SECONDS_PER_DAY
	_days.append({"day": summary.day, "place": place, "money": GameState.money, "reputation": GameState.reputation,
		"seconds": _play_seconds, "target": _next_target_cost(), "variety": _day_variety(),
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
	if OS.has_environment("BOT_DETALLE"):
		print("    ventas %s, gastos %s, caro %d, regateos %d, robado %d, multas %s, malos %d" % [
			GameState.format_money(summary.get("income", 0.0)), GameState.format_money(summary.get("expenses", 0.0)),
			summary.get("too_expensive", 0), summary.get("haggles", 0), summary.get("stolen", 0),
			GameState.format_money(summary.get("fines", 0.0)), int(GameState.stats.get("bad_fish", 0))])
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
	var last_day := (stages.has("home_bought") and not keep_going) or _results.size() >= max_days \
		or (keep_going and not stress and (GameState.next_mission() == null or GameState.next_mission().kind == GoalData.Kind.ACT))
	_write_report(last_day)
	if registro:
		registro.add_menu_time(MENU_SECONDS_PER_DAY * maxf(float(perfil.get("lectura", 1.0)), 0.25))
		var reached: PackedStringArray = []
		for st in STAGE_ORDER:
			if stages.has(st):
				reached.append("%s (día %d)" % [STAGE_NAMES[st], int((stages[st] as Dictionary).get("day", 0))])
		registro.write(PackedStringArray(["- Etapas: " + (", ".join(reached) if not reached.is_empty() else "ninguna") + ".",
			"- Días sin avanzar de etapa (el robot de siempre los anota como atascos de días): %d." % _stuck.size()]))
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
		if GameState.zone_unlock_problem(z) == "" and GameState.money >= GameState.get_zone(z).unlock_cost + _reserve() + 200.0:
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
	_buy_upgrades_for_goal()
	if _any_tool_bought():
		_mark("first_tool")
	if GameState.get_tool_level(ToolData.Category.VEHICLE) >= 2:
		_mark("tricycle")
	# La plaza: en cuanto se pueda, se paga el permiso y se trabaja allá.
	if not GameState.is_zone_unlocked("plaza") and GameState.zone_unlock_problem("plaza") == "" \
			and GameState.money >= GameState.get_zone("plaza").unlock_cost + _reserve():
		GameState.unlock_zone("plaza")
	if GameState.is_zone_unlocked("plaza"):
		_mark("plaza")
	# El local de La Esperanza: comprarlo, renovarlo, amoblarlo y abrir la pescadería.
	if not GameState.owns_local(LOCAL_ID) and GameState.local_purchase_problem(LOCAL_ID) == "" \
			and GameState.money >= GameState.get_local(LOCAL_ID).price + _reserve() + 120.0:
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
				and GameState.money >= GameState.get_local(HOME_ID).price + _reserve() + _other_purchase_cost():
			GameState.buy_local(HOME_ID)
			_furnish(HOME_ID, HOME_FURNITURE)
			_mark("home_bought")
		if stages.has("shop_open"):
			_hire_for_goal()
			_unlock_zones()
			_second_shop_step()
			# La misión del salmón se cumple vendiendo en Noruega.
			var next := GameState.next_mission()
			if next and next.stat == "kg_norway" and GameState.is_zone_unlocked("noruega"):
				return "noruega"
			# Una zona recién abierta se va a conocer al día siguiente (una vez).
			if _visit_zone != "":
				var visit := _visit_zone
				_visit_zone = ""
				return visit
			return GameState.SHOP_CHOICE_PREFIX + _best_shop()
		if not bool(p.get("completed", false)):
			# Renueva si alcanza para materiales; si no, sale a vender un día.
			if GameState.money >= 60.0 + _reserve():
				return GameState.LOCAL_CHOICE_PREFIX + LOCAL_ID
	var zone := "plaza" if GameState.is_zone_unlocked("plaza") else "barrio"
	_check_stuck()
	return zone


## Paso 5: plata que hace falta para la próxima meta grande que ya se puede comprar (permiso de la plaza,
## local, renovación y muebles, casa, zonas). 0 si no hay o si la frena la reputación.
func _next_target_cost() -> float:
	if not GameState.is_zone_unlocked("plaza"):
		return GameState.get_zone("plaza").unlock_cost if GameState.zone_unlock_problem("plaza") in ["", "NOT_ENOUGH_MONEY"] else 0.0
	if not GameState.owns_local(LOCAL_ID):
		return GameState.get_local(LOCAL_ID).price + 120.0 if GameState.local_purchase_problem(LOCAL_ID) in ["", "NOT_ENOUGH_MONEY"] else 0.0
	if not stages.has("shop_open"):
		return _missing_furniture_cost(LOCAL_ID, SHOP_FURNITURE)
	var other := _other_purchase_cost()
	if other > 0.0:
		return other
	if not GameState.owns_local(HOME_ID):
		return GameState.get_local(HOME_ID).price if GameState.local_purchase_problem(HOME_ID) in ["", "NOT_ENOUGH_MONEY"] else 0.0
	for z: String in LATER_ZONES:
		if not GameState.is_zone_unlocked(z):
			return GameState.get_zone(z).unlock_cost if GameState.zone_unlock_problem(z) in ["", "NOT_ENOUGH_MONEY"] else 0.0
	return 0.0


## Paso 5: lo que pide la próxima misión de la lista (como la lee un jugador en el resumen de la noche): una
## zona, un local, mejoras o un empleado (-1: cualquiera; si no, el papel que hace falta para la misión).
func _mission_need() -> Dictionary:
	var m := GameState.next_mission()
	if m == null:
		return {}
	match m.kind:
		GoalData.Kind.ZONE:
			return {"zone": m.target_id}
		GoalData.Kind.LOCAL_OWNED:
			return {"local": m.target_id if m.target_id != "" else LOCAL_ID}
		GoalData.Kind.TOOLS:
			return {"tools": true}
		GoalData.Kind.HIRED:
			return {"hire": -1}
		GoalData.Kind.STAT:
			if m.stat == "deliveries":
				return {"hire": EmployeeData.Role.COURIER}
			if m.stat == "assistant_served":
				return {"hire": EmployeeData.Role.ASSISTANT}
	return {}


## Paso 5: plata para la zona o el local que pide la misión (que no sea la casa), o 0 si no pide ninguno.
func _other_purchase_cost() -> float:
	var need := _mission_need()
	if need.has("zone") and not GameState.is_zone_unlocked(need.zone):
		return GameState.get_zone(need.zone).unlock_cost if GameState.zone_unlock_problem(need.zone) in ["", "NOT_ENOUGH_MONEY"] else 0.0
	if need.has("local") and need.local == SECOND_SHOP_ID and not GameState.owns_local(need.local):
		if GameState.local_purchase_problem(need.local) in ["", "NOT_ENOUGH_MONEY"]:
			return GameState.get_local(need.local).price
	if _second_shop != "" and not GameState.shop_readiness(_second_shop).ready:
		return _missing_furniture_cost(_second_shop, SECOND_SHOP_FURNITURE)
	return 0.0


## Lo que cuestan los muebles de la lista que todavía no están en el local.
func _missing_furniture_cost(local_id: String, items: Array) -> float:
	var placed := GameState.get_placed_furniture(local_id)
	var total := 0.0
	for item: Dictionary in items:
		if not placed.any(func(e: Dictionary) -> bool: return e.get("id") == item.id):
			total += GameState.get_furniture(item.id).price
	return total


## Paso 5: si la misión pide el local de la plaza (una segunda pescadería), lo compra cuando alcanza y después lo
## amuebla con lo que va ganando (como un jugador: no espera a tener todo junto).
func _second_shop_step() -> void:
	var need := _mission_need()
	if need.get("local", "") == SECOND_SHOP_ID and not GameState.owns_local(SECOND_SHOP_ID) \
			and GameState.local_purchase_problem(SECOND_SHOP_ID) == "" \
			and GameState.money >= GameState.get_local(SECOND_SHOP_ID).price + _reserve():
		GameState.buy_local(SECOND_SHOP_ID)
		_second_shop = SECOND_SHOP_ID
	if _second_shop != "" and not GameState.shop_readiness(_second_shop).ready:
		_furnish(_second_shop, SECOND_SHOP_FURNITURE)


## La pescadería que se abre mañana: la segunda (si ya está lista), que está en una zona con más gente.
func _best_shop() -> String:
	if _second_shop != "" and GameState.shop_readiness(_second_shop).ready:
		return _second_shop
	return LOCAL_ID


## Paso 5: abre las zonas que pide la misión de ahora (y, con la casa, las que siguen en orden) si alcanza la
## plata; la última que abre la va a conocer mañana.
func _unlock_zones() -> void:
	var need := _mission_need()
	for z: String in LATER_ZONES:
		if GameState.zone_unlock_problem(z) != "" or GameState.money < GameState.get_zone(z).unlock_cost + _reserve():
			continue
		if need.get("zone", "") == z or stages.has("home_bought"):
			GameState.unlock_zone(z)
			_visit_zone = z


## Paso 5: compra una mejora (la más barata) solo con la plata que sobra después de guardar para la meta (o
## con la que haya, si la misión pide mejoras).
func _buy_upgrades_for_goal() -> void:
	var keep := _next_target_cost()
	if _mission_need().has("tools"):
		# Con la misión de mejoras compra con lo que haya, pero antes los muebles de la segunda pescadería (sin
		# ellos no abre).
		keep = _missing_furniture_cost(_second_shop, SECOND_SHOP_FURNITURE) if _second_shop != "" else 0.0
	var spare := GameState.money - _reserve() - keep
	var best := -1
	for c in ToolData.Category.values():
		var next := GameState.get_next_tool(c)
		if next and GameState.tool_purchase_problem(c) == "" and next.price <= spare:
			if best == -1 or next.price < GameState.get_next_tool(best).price:
				best = c
	if best != -1:
		var tool := GameState.get_next_tool(best)
		GameState.buy_tool(best)
		print("  Compra: %s (%s)" % [tr(tool.name_key), GameState.format_money(tool.price)])


## Paso 5: contrata cuando la misión lo pide (al que hace falta para la misión) o cuando sobra plata (uno por
## noche, el primero que se pueda).
func _hire_for_goal() -> void:
	var asked_role: int = _mission_need().get("hire", -2)
	for e: EmployeeData in GameState.employee_types:
		if GameState.hire_problem(e.id) != "":
			continue
		if asked_role >= 0 and e.role != asked_role:
			continue
		var asked := asked_role == -1 or asked_role == e.role
		var keep := _reserve() + e.wage_per_day * 5.0 + (0.0 if asked else _next_target_cost())
		if GameState.money - e.hire_cost >= keep:
			GameState.hire_employee(e.id)
			_novelty("Empleado: " + tr(e.name_key))
		return


## Lo que tuvo de distinto el día (para ver si el día 20 se siente igual al día 5): eventos, noticias del
## mercado, temporada y clima.
func _day_variety() -> Array:
	var things := []
	for ev: Dictionary in GameState.street_events:
		if ev.get("fired", false):
			things.append(str(ev.get("type", "")))
	for n: Dictionary in GameState.market_news:
		things.append("%s:%s" % [n.get("type", ""), n.get("species", "")])
	var season := GameState.active_season()
	if season:
		things.append("temporada:" + season.id)
	if GameState.weather == GameState.Weather.RAIN:
		things.append("lluvia")
	# Paso 6: quién llegó (tipos de cliente que hicieron la fila).
	for id: String in _day_types:
		things.append("cliente:" + id)
	_day_types.clear()
	return things


## Paso 5: novedades del día que no llegan por una señal: lugar nuevo, evento nuevo, temporada y empleados.
func _day_novelties(place: String) -> void:
	if not _seen.has("lugar " + place):
		_seen["lugar " + place] = true
		if _results.size() > 1:
			_novelty("Lugar nuevo: " + place)
	for ev: Dictionary in GameState.street_events:
		if ev.get("fired", false) and not _seen.has("evento " + str(ev.get("type", ""))):
			_seen["evento " + str(ev.get("type", ""))] = true
			_novelty("Evento nuevo: " + str(ev.get("type", "")))
	var season := GameState.active_season()
	var season_id := season.id if season else ""
	if season_id != str(_seen.get("temporada", "")):
		_seen["temporada"] = season_id
		if season:
			_novelty("Temporada: " + tr(season.name_key))


func _any_tool_bought() -> bool:
	for c in ToolData.Category.values():
		if GameState.get_tool_level(c) > 1:
			return true
	return false


## Compra los muebles que falten (pagando su precio) y los pone en el local. Guarda siempre la plata del pescado
## de mañana (Paso 5: gastándolo todo en muebles se quedaba sin pescado, los clientes se iban y la reputación caía).
func _furnish(local_id: String, items: Array) -> void:
	var placed := GameState.get_placed_furniture(local_id)
	for item: Dictionary in items:
		if placed.any(func(e: Dictionary) -> bool: return e.get("id") == item.id):
			continue
		var f := GameState.get_furniture(item.id)
		# Fase 22 (P-79): como una persona que lee el aviso del modo construir, guarda al menos lo de un día de pescado.
		if f and GameState.money - f.price >= maxf(_reserve(), GameState.fish_day_reserve()) and GameState.spend(f.price, "furniture"):
			placed.append(item.duplicate())
			if not _seen.has("mueble " + f.id):
				_seen["mueble " + f.id] = true
				_novelty("Mueble nuevo: " + tr(f.name_key))


func _mark(stage: String) -> void:
	if stages.has(stage):
		return
	var day: int = _results.size()
	stages[stage] = {"day": day, "money": GameState.money, "reputation": GameState.reputation, "seconds": _play_seconds}
	_last_stage_day = day
	if stage == "shop_open":
		_novelty("Pescadería abierta")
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
	var seconds := float(Time.get_ticks_usec() - _start_usec) / 1000000.0
	var lines: PackedStringArray = []
	lines.append("# Partida completa con el robot (carretilla → casa)")
	lines.append("")
	lines.append("Generado por `tests/bot_campaign.tscn` (Fase 12): el robot juega en las escenas de verdad, día por día, con %.0f s por pescado, y sigue las misiones (Paso 5). El tiempo de juego es lo que dura cada día a velocidad normal más %d s en los menús." % [handling_seconds, int(MENU_SECONDS_PER_DAY)])
	lines.append("Días jugados: %d (%s horas de juego; %.1f minutos por día). Tiempo de la simulación: %.0f s." % [_results.size(),
		_clock(_play_seconds), _play_seconds / 60.0 / maxf(_results.size(), 1), seconds])
	lines.append("")
	lines.append("## Etapas")
	lines.append("| Etapa | Día | Horas de juego | Dinero | Reputación |")
	lines.append("|---|---|---|---|---|")
	for s in STAGE_ORDER:
		if stages.has(s):
			var e: Dictionary = stages[s]
			lines.append("| %s | %d | %s | %s | %.2f |" % [STAGE_NAMES[s], e.day, _clock(e.get("seconds", 0.0)),
				GameState.format_money(e.money), e.reputation])
		else:
			lines.append("| %s | — | — | — | — |" % STAGE_NAMES[s])
	_append_novelties(lines)
	lines.append("")
	lines.append("## Dónde se atasca (6 días o más sin una etapa nueva)")
	if _stuck.is_empty():
		lines.append("- En ninguna parte.")
	for st: Dictionary in _stuck:
		lines.append("- Día %d: esperando \"%s\" (%s); dinero %s, reputación %.2f." % [st.day, st.waiting, st.why,
			GameState.format_money(st.money), st.reputation])
	lines.append("")
	lines.append("## Día por día")
	lines.append("| Día | Horas | Lugar | Ganancia | Atendidos | Perdidos | Reputación | Dinero | Próxima meta |")
	lines.append("|---|---|---|---|---|---|---|---|---|")
	for d: Dictionary in _days:
		lines.append("| %d | %s | %s | %s | %d | %d | %.2f | %s | %s |" % [d.day, _clock(d.seconds), d.place, GameState.format_money(d.profit),
			d.served, d.lost, d.reputation, GameState.format_money(d.money), GameState.format_money(d.target) if d.target > 0.0 else "—"])
	# Datos para las curvas del informe de balance (docs/balance/).
	var data := FileAccess.open(report_path.get_basename() + ".json", FileAccess.WRITE)
	if data:
		data.store_string(JSON.stringify({"days": _days.map(func(d: Dictionary) -> Dictionary: return {"day": d.day,
			"seconds": d.seconds, "money": d.money, "profit": d.profit, "target": d.target, "place": d.place,
			"variety": d.get("variety", [])}),
			"novelties": _novelties}, " "))
	if stress:
		_append_stress_report(lines, final)
	var file := FileAccess.open(report_path, FileAccess.WRITE)
	if file:
		file.store_string("\n".join(lines) + "\n")
	if final:
		print("Informe: ", report_path)


## Paso 5: cada novedad con su hora de juego, y los tramos sin novedad.
func _append_novelties(lines: PackedStringArray) -> void:
	lines.append("")
	lines.append("## Novedades")
	var gaps: Array[float] = []
	var long_gaps: Array[String] = []
	var last := 0.0
	for n: Dictionary in _novelties:
		var gap: float = (n.seconds - last) / 60.0
		if gap > 0.5:
			gaps.append(gap)
		if gap > MAX_GAP_MINUTES:
			long_gaps.append("- De %s a %s (%.0f min, hasta el día %d): %s." % [_clock(last), _clock(n.seconds), gap, n.day, n.text])
		last = n.seconds
	var tail: float = (_play_seconds - last) / 60.0
	if tail > MAX_GAP_MINUTES:
		long_gaps.append("- Desde %s hasta el final (%.0f min)." % [_clock(last), tail])
	gaps.sort()
	if not gaps.is_empty():
		lines.append("%d novedades en %s horas: una cada %.0f minutos en promedio (la mitad de las veces, en menos de %.0f); el tramo más largo sin novedad, %.0f minutos." % [
			_novelties.size(), _clock(_play_seconds), _play_seconds / 60.0 / maxf(_novelties.size(), 1), gaps[gaps.size() / 2], gaps.back()])
	lines.append("")
	lines.append("### Tramos de más de %d minutos sin novedad" % int(MAX_GAP_MINUTES))
	if long_gaps.is_empty():
		lines.append("- Ninguno.")
	lines.append_array(long_gaps)
	lines.append("")
	lines.append("| Hora de juego | Día | Novedad |")
	lines.append("|---|---|---|")
	for n: Dictionary in _novelties:
		lines.append("| %s | %d | %s |" % [_clock(n.seconds), n.day, n.text])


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
