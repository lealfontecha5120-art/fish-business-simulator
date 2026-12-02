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
##   godot --headless --fixed-fps 60 --path . res://tests/bot_campaign.tscn -- [días máximos] [segundos por pescado] [semilla] [informe] [velocidad]
## La velocidad (por defecto 4) acelera el tiempo del juego, como la medición de rendimiento: el robot
## y los clientes hacen lo mismo, solo que la simulación termina antes.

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
const STAGE_ORDER := ["first_tool", "tricycle", "plaza", "local_bought", "local_renovated", "shop_open", "home_bought"]
const STAGE_NAMES := {"first_tool": "Primera mejora", "tricycle": "Triciclo", "plaza": "Permiso de la plaza",
	"local_bought": "Compra del local", "local_renovated": "Local renovado", "shop_open": "Pescadería abierta",
	"home_bought": "Casa propia"}
var _days: Array = []
var _last_stage_day := 0
var _stuck: Array = []
var _start_usec := 0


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
	_start_usec = Time.get_ticks_usec()
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	GameState.day_ended.connect(_on_day_ended)
	_load_site()


## Arma la escena del lugar de hoy (calle, local en renovación, pescadería o casa).
func _load_site() -> void:
	if site:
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
		if is_instance_valid(o) and o.needs_work():
			if GameState.money < o.material_cost() + RESERVE:
				return
			var seconds := o.work_seconds() + WALK_SECONDS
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
		"profit": summary.get("profit", 0.0), "served": summary.get("served", 0), "lost": summary.get("lost", 0)})
	print("Día %d %s: ganancia %s, atendidos %d, perdidos %d, reputación %.2f, dinero %s" % [summary.day, place,
		GameState.format_money(summary.get("profit", 0.0)), summary.get("served", 0), summary.get("lost", 0),
		GameState.reputation, GameState.format_money(GameState.money)])
	var choice := _plan_next_day()
	if stages.has("home_bought") or _results.size() >= max_days:
		_write_report()
		get_tree().quit()
		return
	(func() -> void:
		if site and site.menus.has("summary"):
			site.menus["summary"].close()
		var before := GameState.get_location_scene_path()
		GameState.advance_day(choice)
		if GameState.get_location_scene_path() != before:
			_load_site()
		else:
			site._begin_day()).call_deferred()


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


func _write_report() -> void:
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
	var file := FileAccess.open(report_path, FileAccess.WRITE)
	if file:
		file.store_string("\n".join(lines) + "\n")
		print("Informe: ", report_path)
