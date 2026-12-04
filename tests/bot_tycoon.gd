extends Node
## Robot del tycoon (Fase 13, Paso 8): juega el segundo acto en las escenas de verdad. Empieza en la pescadería del
## barrio con el permiso de Noruega (como al final del primer acto), termina el día, compra la finca en el resumen
## de la noche y pasa a la finca. Ahí trabaja a mano (como mantener pulsado) la estación más adelantada que no
## tiene operario, ayuda a la máquina con su minijuego (espera la aguja en verde), contrata, compra la mejora del
## freno de ahora o el valor de la caja y abre la línea 2 en su puerta. Cada noche guarda y vuelve a cargar la
## partida (versión 2). Escribe un informe con el ritmo: la primera caja, las compras, la línea 2 y cada día.
## Uso: godot --headless --path . res://tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]

var days_to_play := 6
var report_path := ""
var site: Node
var _plant_days := 0
var _done := false
## Segundos de juego en la finca (para el ritmo de la primera hora).
var _play_seconds := 0.0
var _arrival_day := 0
var _purchases: Array[Dictionary] = []
var _days: Array[Dictionary] = []
var _novelties: Array[String] = []
var _errors: Array[String] = []
var _first_box := -1.0
var _first_sale := -1.0
var _line2 := -1.0
var _next_shop := 0.0
var _arrival_money := 0.0


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		days_to_play = int(args[0])
	report_path = args[1] if args.size() > 1 else "user://bot_tycoon.md"
	Engine.time_scale = float(args[2]) if args.size() > 2 else 8.0
	seed(13)
	# Una ranura y unos logros aparte: no toca lo del jugador.
	SaveGame.base = "user://robot_tycoon_partida"
	SaveGame.select_slot(1)
	SaveGame.delete()
	GameState.achievements_path = "user://robot_tycoon_logros.json"
	GameState.achievements_unlocked.clear()
	_setup_end_of_act1()
	GameState.day_ended.connect(_on_day_ended)
	GameState.goal_completed.connect(func(g: GoalData, is_achievement: bool) -> void:
		_novelties.append("%s %s: %s" % [_clock(), "Logro" if is_achievement else "Misión", tr(g.title_key)]))
	GameState.plant_changed.connect(func() -> void: pass)
	_load_site()


## Como el final del primer acto (docs/balance/RITMO.md): la pescadería del barrio abierta con su historia, la casa,
## el permiso de Noruega y unos $2.300.
func _setup_end_of_act1() -> void:
	GameState.game_active = false
	GameState.new_game()
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = Moderator.SHOP_FURNITURE.duplicate(true)
	p["floor"] = "floor_white"
	GameState.unlocked_zones.assign(["barrio", "plaza", "giron", "floridablanca", "noruega"])
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "shop"
	GameState.zone_id = "barrio"
	for i in 7:
		GameState.history.append({"day": 49 + i, "weekday": i % 7, "place": "local_esperanza", "mode": "shop",
			"income": 520.0, "expenses": 190.0, "profit": 230.0 + 25.0 * i, "served": 70, "reputation": 5.0})
	for m in GameState.missions:
		if m.act == 1 and m.order <= 21:
			GameState.missions_done.append(m.id)
	GameState.reputation = 5.0
	GameState.money = 2300.0
	GameState.day = 56
	for c in ToolData.Category.values():
		GameState.tool_levels[c] = 3


func _load_site() -> void:
	if site:
		remove_child(site)
		site.queue_free()
		site = null
	site = load(GameState.get_location_scene_path()).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = true
	add_child(site)


func _clock() -> String:
	return "%d:%02d" % [int(_play_seconds / 60.0), int(fmod(_play_seconds, 60.0))]


var _debug_t := 0.0


func _process(delta: float) -> void:
	_debug_t += delta
	if OS.has_environment("ROBOT_DEBUG") and _debug_t > 40.0:
		_debug_t = 0.0
		print("dbg fps=%d proc=%.1fms fis=%.1fms nodos=%d objetos=%d" % [Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
			Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT)])
		print("dbg día %d %s corre=%s pausa=%s planta=%s escena=%s menús=%s" % [GameState.day, GameState.format_time(), GameState.day_running,
			get_tree().paused, GameState.is_plant(), site.name if site else "-",
			get_tree().get_nodes_in_group(GameMenu.GROUP).filter(func(m: Control) -> bool: return m.visible).map(func(m: Control) -> String: return m.get_script().get_global_name())])


func _physics_process(delta: float) -> void:
	if _done or site == null or not is_instance_valid(site) or get_tree().paused:
		return
	if not GameState.is_plant():
		# El último día en la pescadería: que termine (el resumen ofrece la finca).
		if GameState.day_running:
			GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
		return
	if not GameState.day_running or not (site is PlantSite):
		return
	_play_seconds += delta
	var p := GameState.plant
	if _first_box < 0.0 and p.boxes_made_total() > 0:
		_first_box = _play_seconds
		_novelties.append("%s Primera caja" % _clock())
	_play(site as PlantSite, p, delta)
	if _play_seconds >= _next_shop:
		_next_shop = _play_seconds + 4.0
		_shop(p)


## Como un jugador: va a la estación sin operario más adelantada que tenga algo y la trabaja (mantener pulsado); con
## todo atendido, ayuda a la que no da abasto; en la máquina espera la aguja en verde.
func _play(s: PlantSite, p: Plant, delta: float) -> void:
	var target: PlantStation = null
	for li in p.lines.size():
		if not p.lines[li].open:
			continue
		for si in range(p.lines[li].stations.size() - 1, -1, -1):
			var st: Plant.Station = p.lines[li].stations[si]
			if st.machine and p.machine_ready(li) and p.boxes_made_total() == 0:
				target = s.line_views[li].stations[si]
				break
			if not st.machine and not st.operator and p.can_work(li, si):
				target = s.line_views[li].stations[si]
				break
		if target:
			break
	if target == null:
		for li in p.lines.size():
			var slow := p.slow_station(li)
			if slow >= 0:
				target = s.line_views[li].stations[slow]
				break
	if target == null:
		return
	# Se para frente a la estación (como caminar hasta ahí) y la mira.
	var spot: Vector3 = s.line_views[target.line].work_spot(target.index)
	s.player.global_position = spot + Vector3(0, 0.2, 0.25)
	if target.machine:
		s.gauge.set_active(p.machine_ready(target.line))
		if s.gauge.in_zone():
			target.interact(s.player)
	elif target.needs_work():
		target.work(delta)


## Compra como el simulador: operarios, la puerta de la línea 2, el freno de ahora y el valor de la caja.
func _shop(p: Plant) -> void:
	for i in 10:
		var bought := ""
		for li in p.lines.size():
			if not p.lines[li].open or bought != "":
				continue
			for si in p.lines[li].stations.size():
				if p.hire_problem(li, si) == "" and GameState.hire_operator(li, si):
					bought = "operario L%d %s" % [li + 1, tr(p.lines[li].data.station_keys[si])]
					break
		var door := p.next_door()
		if bought == "" and door >= 0 and GameState.can_afford(p.lines[door].data.door_cost()):
			if GameState.open_plant_line(door):
				bought = "puerta L%d" % (door + 1)
				_line2 = _play_seconds
				(site as PlantSite)._on_plant_changed()
		if bought == "":
			var options: Array[Array] = []
			for li in p.lines.size():
				if not p.lines[li].open:
					continue
				if p.cold_full(li) or p.lines[li].cold_full_seconds > 10.0:
					if not p.trucks_maxed():
						options.append(["trucks", li, p.trucks_cost()])
					if not p.is_maxed(li, "cold"):
						options.append(["cold", li, p.upgrade_cost(li, "cold")])
				var slow := p.slow_station(li)
				if slow >= 0:
					var kind := "machine" if p.lines[li].stations[slow].machine else "operators"
					if not p.is_maxed(li, kind):
						options.append([kind, li, p.upgrade_cost(li, kind)])
				options.append(["value", li, p.upgrade_cost(li, "value")])
			options.sort_custom(func(a: Array, b: Array) -> bool: return float(a[2]) < float(b[2]))
			if options.is_empty():
				return
			var o: Array = options[0]
			if door >= 0 and float(o[2]) > p.lines[door].data.door_cost() - GameState.money:
				return
			var ok := GameState.buy_trucks() if o[0] == "trucks" else GameState.buy_plant_upgrade(o[1], o[0])
			if not ok:
				return
			bought = "%s L%d" % [o[0], int(o[1]) + 1]
		if bought == "":
			return
		_purchases.append({"t": _play_seconds, "what": bought})


func _on_day_ended(summary: Dictionary) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(site):
		return
	var s: DaySummary = site.menus["summary"]
	if not GameState.is_plant():
		# La noche del último día en Colombia: el resumen ofrece la finca; se compra y se guarda.
		var see := s.find_child("SeeFinca", true, false) as Button
		if see == null:
			_errors.append("el resumen no ofreció la finca")
			_finish()
			return
		see.pressed.emit()
		await get_tree().process_frame
		var buy := site.menus["finca"].find_child("Buy", true, false) as Button
		if buy == null or buy.disabled:
			_errors.append("no se pudo comprar la finca (%s, plata %s)" % [GameState.finca_problem(), GameState.format_money(GameState.money)])
			_finish()
			return
		# Comprar pregunta antes (revisión ronda 1): el primer clic pregunta y el segundo compra.
		buy.pressed.emit()
		await get_tree().process_frame
		buy.pressed.emit()
		if not GameState.is_plant():
			_errors.append("comprar la finca dos veces no la compró")
			_finish()
			return
		_arrival_day = GameState.day + 1
		await get_tree().process_frame
		_arrival_money = GameState.money
		_novelties.append("Compra la finca con %s (quedan %s)" % [GameState.format_money(GameState.plant_balance.finca_price), GameState.format_money(GameState.money)])
	else:
		_plant_days += 1
		var plant_info: Dictionary = summary.get("plant", {})
		var boxes := 0
		for e: Dictionary in plant_info.get("lines", []):
			boxes += int(e.get("boxes", 0))
		_days.append({"day": _plant_days, "profit": float(summary.get("profit", 0.0)), "sales": float(summary.get("plant_sales", 0.0)),
			"boxes": boxes, "money": GameState.money, "lines": plant_info.get("lines", []).size(),
			"operators": GameState.plant.operators_total()})
		if _first_sale < 0.0 and float(summary.get("plant_sales", 0.0)) > 0.0:
			_first_sale = _play_seconds
		# La partida de la noche (versión 2) se lee de nuevo: tiene que seguir siendo la misma finca.
		var saved := SaveGame.read()
		if int(saved.get("version", 0)) != GameState.SAVE_VERSION or int(saved.get("act", 0)) != 2:
			_errors.append("día %d: la partida guardada no es del acto 2 (%s)" % [GameState.day, saved.get("act")])
		if _plant_days >= days_to_play:
			_finish()
			return
	(func() -> void:
		s.close()
		get_tree().paused = false
		# Como "Siguiente día" (DaySite.start_next_day): pasa la noche, guarda y arma el lugar de mañana. Después
		# carga la partida guardada (como cerrar y abrir el juego) y revisa que la finca siga igual.
		var before := GameState.get_location_scene_path()
		GameState.advance_day(GameState.default_next_choice())
		if not SaveGame.save():
			_errors.append("día %d: no se pudo guardar" % GameState.day)
		elif GameState.is_plant():
			var expect := [GameState.day, snappedf(GameState.money, 0.01), GameState.plant.open_lines(),
				GameState.plant.operators_total(), GameState.plant.level(0, "value"), GameState.plant.boxes_made_total()]
			if not SaveGame.load_into_game():
				_errors.append("día %d: no se pudo cargar la partida" % GameState.day)
			else:
				var got := [GameState.day, snappedf(GameState.money, 0.01), GameState.plant.open_lines(),
					GameState.plant.operators_total(), GameState.plant.level(0, "value"), GameState.plant.boxes_made_total()]
				if got != expect:
					_errors.append("día %d: la partida cargada no es igual (%s, se esperaba %s)" % [GameState.day, got, expect])
		if GameState.get_location_scene_path() != before or not site.is_current_location():
			_load_site()
		else:
			site._begin_day()).call_deferred()


func _finish() -> void:
	_done = true
	Engine.time_scale = 1.0
	var lines: PackedStringArray = []
	lines.append("# Robot del tycoon (Fase 13)")
	lines.append("")
	lines.append("Generado por `tests/bot_tycoon.tscn`: llega desde la pescadería con el permiso de Noruega, compra la finca")
	lines.append("en el resumen de la noche y juega %d días en la finca, en las escenas de verdad (ver el encabezado del" % _plant_days)
	lines.append("script). Llega con %s después de comprar la finca, con la remesa de la pescadería cada noche." % GameState.format_money(_arrival_money))
	lines.append("")
	lines.append("- Primera caja: %s de juego en la finca." % ("%d s" % roundi(_first_box) if _first_box >= 0.0 else "no salió"))
	lines.append("- La línea 2: %s." % ("a los %d min" % roundi(_line2 / 60.0) if _line2 >= 0.0 else "no se abrió"))
	var first_hour := _purchases.filter(func(e: Dictionary) -> bool: return float(e["t"]) <= 3600.0)
	lines.append("- Compras en la primera hora: %d." % first_hour.size())
	var gap := 0.0
	var last := 0.0
	for e in first_hour:
		gap = maxf(gap, float(e["t"]) - last)
		last = float(e["t"])
	lines.append("- Mayor rato sin comprar en la primera hora: %.1f min." % (gap / 60.0))
	lines.append("- Errores: %s." % ("ninguno" if _errors.is_empty() else "; ".join(_errors)))
	lines.append("")
	lines.append("| Día en la finca | Cajas | Pagaron los camiones | Ganancia del día | Plata | Líneas | Operarios |")
	lines.append("|---|---|---|---|---|---|---|")
	for d in _days:
		lines.append("| %d | %d | %s | %s | %s | %d | %d |" % [d["day"], d["boxes"], GameState.format_money(d["sales"]),
			GameState.format_money(d["profit"]), GameState.format_money(d["money"]), d["lines"], d["operators"]])
	lines.append("")
	lines.append("## Lo que pasó")
	lines.append("")
	for n in _novelties:
		lines.append("- " + n)
	lines.append("")
	lines.append("## Compras de la primera hora")
	lines.append("")
	for e in first_hour:
		lines.append("- %d:%02d %s" % [int(float(e["t"]) / 60.0), int(fmod(float(e["t"]), 60.0)), e["what"]])
	var file := FileAccess.open(report_path, FileAccess.WRITE)
	if file:
		file.store_string("\n".join(lines) + "\n")
		file.close()
	print("\n".join(lines))
	print("ROBOT_TYCOON %s" % ("OK" if _errors.is_empty() and _first_box >= 0.0 else "FALLO"))
	get_tree().quit(0 if _errors.is_empty() and _first_box >= 0.0 else 1)
