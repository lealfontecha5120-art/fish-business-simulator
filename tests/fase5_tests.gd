extends Node
## Pruebas automáticas de la Fase 5 (comprar y renovar un local estilo House Flipper).

const LOCAL := "local_esperanza"
const SCENE := "res://world/renovation/local_esperanza.tscn"
const TEST_SAVE := "user://test_partida_f5.json"

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	var real_path := SaveGame.path
	SaveGame.path = TEST_SAVE
	_test_data()
	_test_buying()
	await _test_scene_matches_data()
	await _test_renovation_work()
	await _test_full_renovation_and_sale()
	await _test_persistence()
	await _test_barrio_sign()
	SaveGame.delete()
	SaveGame.path = real_path
	GameState.day_running = false
	get_tree().paused = false


func _test_data() -> void:
	print("-- Fase 5: datos del local")
	var l := GameState.get_local(LOCAL)
	check(l != null and ResourceLoader.exists(l.scene_path), "el local existe y tiene su escena")
	check(l.renovated_value > l.price + l.total_material_cost(), "renovar deja ganancia si se vende")
	var hold_seconds := 0.0
	for task in l.task_seconds:
		hold_seconds += float(l.task_seconds[task]) * int(l.task_counts.get(task, 0))
	var estimate := (hold_seconds + l.total_objects() * 3.0 + 40.0) / 60.0
	check(estimate >= 10.0 and estimate <= 30.0, "renovarlo toma unos %.0f minutos (meta: 15 a 30 con calma)" % estimate)
	check(GameState.get_tool(ToolData.Category.CLEANING, 2) != null and GameState.get_tool(ToolData.Category.REPAIR, 2) != null,
		"la ferretería vende herramientas de limpieza y construcción")


func _test_buying() -> void:
	print("-- Fase 5: comprar el local")
	GameState.new_game()
	GameState.missions_done.assign(GameState.missions.map(func(m: GoalData) -> String: return m.id))  # sin premios de misiones
	var l := GameState.get_local(LOCAL)
	GameState.reputation = l.required_reputation - 0.5
	GameState.money = 1000.0
	check(GameState.local_purchase_problem(LOCAL) == "LOCAL_NEEDS_REPUTATION", "el local pide reputación")
	GameState.reputation = l.required_reputation
	GameState.money = l.price - 1.0
	check(GameState.local_purchase_problem(LOCAL) == "NOT_ENOUGH_MONEY", "el local pide dinero")
	GameState.money = l.price + 100.0
	check(GameState.buy_local(LOCAL) and GameState.owns_local(LOCAL) and is_equal_approx(GameState.money, 100.0),
		"comprar el local")
	check(not GameState.buy_local(LOCAL), "no se compra dos veces")
	check(GameState.sell_local(LOCAL) == 0.0, "no se puede vender sin terminar la renovación")
	GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + LOCAL)
	check(GameState.is_renovating() and GameState.get_location_scene_path() == l.scene_path,
		"elegir 'Renovar' lleva al local al día siguiente")
	var money := GameState.money
	GameState.start_day()
	check(is_equal_approx(GameState.money, money) and GameState.street_events.is_empty(),
		"renovando no se paga permiso ni hay eventos de la calle")
	GameState.advance_day("barrio")
	check(not GameState.is_renovating(), "elegir una zona vuelve a vender pescado")
	GameState.day_running = false


func _load_local() -> RenovationSite:
	GameState.game_active = false
	var site: RenovationSite = load(SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 30:
		await get_tree().physics_frame
	return site


func _test_scene_matches_data() -> void:
	print("-- Fase 5: la escena coincide con los datos")
	var site := await _load_local()
	var counts := site.count_objects_by_task()
	for task in LocalData.TASKS:
		check(int(counts.get(task, 0)) == int(site.local.task_counts.get(task, 0)),
			"%s: %d objetos en la escena" % [tr(LocalData.TASK_KEYS[task]), int(counts.get(task, 0))])
	check(GameState.is_renovating() and GameState.owns_local(LOCAL), "abrir el local lo marca como actividad de hoy")
	check(site.player.is_on_floor(), "el jugador queda de pie dentro del local")
	site.queue_free()
	await get_tree().process_frame


func _first(site: RenovationSite, task: String) -> RenoObject:
	for o in site.objects:
		if o.task == task and not o.done and not o is RenoPaintPanel:
			return o
	return null


func _hold(o: RenoObject, max_seconds := 60.0) -> void:
	var t := 0.0
	while o.needs_work() and t < max_seconds:
		o.work(0.1)
		t += 0.1


func _test_renovation_work() -> void:
	print("-- Fase 5: trabajos de renovación")
	var site := await _load_local()
	GameState.money = 500.0

	var trash := _first(site, "trash")
	trash.interact(site.player)
	check(trash.done and not trash.visible and GameState.task_done_count(LOCAL, "trash") == 1, "E recoge la basura")

	var stain := _first(site, "dirt")
	stain.work(stain.work_seconds() * 0.5)
	check(not stain.done and stain.progress > 0.4, "manteniendo clic la mancha se va borrando")
	_hold(stain)
	check(stain.done and not stain.visible, "la mancha queda limpia")

	var money := GameState.money
	var tile := _first(site, "tile")
	_hold(tile)
	# La baldosa nueva queda como el resto del piso: la pieza aparte se deja de dibujar (Fase 11).
	check(tile.done and is_equal_approx(GameState.money, money - 3.0) and not tile.visible,
		"cambiar una baldosa cuesta $3 y queda como el resto del piso")

	var panel: RenoPaintPanel = site.get_node("Walls/N2")
	check(panel.is_blocked() and not panel.needs_work(), "una pared con manchas o grietas no se puede pintar")
	for o in site.objects:
		if o.panel_id == "N2":
			_hold(o)
	check(not panel.is_blocked(), "al limpiar y resanar la pared, ya se puede pintar")
	site.paint_color_index = 1
	money = GameState.money
	_hold(panel)
	check(panel.color_index == 1 and panel.done and is_equal_approx(GameState.money, money - 4.0),
		"pintar la pared de azul cielo cuesta $4")
	check(int(GameState.get_property(LOCAL).paint["N2"]) == 1, "el color de la pared se guarda")
	panel.offer_extra_interact(site.player)
	check(site.paint_color_index == 2 and panel.needs_work(), "R cambia el color y se puede volver a pintar")

	# Minijuego de la tubería
	var pipe: RenoObject = site.get_node("Mess/Pipe")
	pipe.interact(site.player)
	var game: TimingMinigame = site.menus["minigame"]
	check(game.visible and get_tree().paused, "la tubería abre el minijuego de precisión")
	game.press(game.zone_center)
	check(game.hits == 1, "pulsar en la zona verde cuenta un acierto")
	game.press(wrapf(game.zone_center + 0.5, 0.0, 1.0))
	check(game.hits == 0, "pulsar fuera de la zona resta un acierto")
	for i in TimingMinigame.HITS_NEEDED:
		game.press(game.zone_center)
	check(pipe.done and not game.visible and not get_tree().paused, "con 3 aciertos la tubería queda arreglada")

	GameState.money = 0.0
	var window := _first(site, "window")
	check(not window.needs_work() and window.get_interaction_text().contains("$"), "sin dinero para el vidrio no se puede cambiar")
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false


func _test_full_renovation_and_sale() -> void:
	print("-- Fase 5: renovar todo y vender")
	var site := await _load_local()
	GameState.money = 1000.0
	var l := site.local
	var money_before := GameState.money
	for o in site.objects:
		if o is RenoPaintPanel:
			continue
		match o.mode:
			RenoObject.Mode.INSTANT, RenoObject.Mode.MINIGAME:
				o.finish()
			_:
				_hold(o)
	for o in site.objects:
		if o is RenoPaintPanel:
			_hold(o)
	check(is_equal_approx(GameState.renovation_progress(LOCAL), 1.0) and GameState.get_property(LOCAL).completed,
		"todas las tareas completas: local renovado al 100 %")
	var rewards := 0.0
	for task in l.task_rewards:
		rewards += float(l.task_rewards[task])
	var expected := money_before - l.total_material_cost() + rewards
	check(absf(GameState.money - expected) < 0.05, "se cobran los materiales y se pagan todas las tareas (%s)" % GameState.format_money(GameState.money))
	check(site.get_objective_text().begins_with(tr("GOAL_BUILD").split("%")[0]),
		"la pista dice que ya se puede amoblar (B)")
	site.open_menu("reno_board")
	var board: RenovationBoardMenu = site.menus["reno_board"]
	check(board.visible and board._sell.visible and board._keep.visible, "el tablero ofrece quedarse el local o venderlo")
	var money := GameState.money
	# D-417: la primera pulsada solo pregunta; la segunda (entre 0,5 y 6 s después) vende.
	board._on_sell()
	check(GameState.owns_local(LOCAL) and is_equal_approx(GameState.money, money) and board._sell.text.begins_with(tr("RENO_SELL_CONFIRM").split("%")[0]),
		"la primera pulsada de \"Vender\" solo pregunta (D-417): %s" % board._sell.text)
	board._on_sell()
	check(GameState.owns_local(LOCAL), "dos pulsadas seguidas (menos de medio segundo) no venden el local")
	board._sell_asked_at -= 1000
	board._on_sell()
	check(is_equal_approx(GameState.money, money + l.renovated_value) and GameState.get_property(LOCAL).sold
		and not GameState.owns_local(LOCAL) and not GameState.is_renovating(), "vender el local renovado")
	board.close()
	site.queue_free()
	await get_tree().process_frame


func _test_persistence() -> void:
	print("-- Fase 5: el avance se guarda")
	var site := await _load_local()
	GameState.money = 300.0
	var trash := _first(site, "trash")
	var trash_name := trash.name
	trash.interact(site.player)
	var panel: RenoPaintPanel = site.get_node("Walls/E1")
	for o in site.objects:
		if o.panel_id == "E1":
			_hold(o)
	site.paint_color_index = 4
	_hold(panel)
	# Fin del día dentro del local
	GameState.advance_minutes(24 * 60)
	var summary: DaySummary = site.menus["summary"]
	check(summary.visible and summary._body.text.contains("%"), "el resumen del día muestra el avance de la renovación")
	var has_local_option := false
	for row in summary._zones_box.get_children():
		for child in row.get_children():
			if child is Label and (child as Label).text.contains(tr("LOCAL_ESPERANZA")):
				has_local_option = true
	check(has_local_option and summary.selected_zone == GameState.LOCAL_CHOICE_PREFIX + LOCAL,
		"en 'Planear mañana' aparece el local y queda elegido para seguir renovando")
	summary.close()
	site.start_next_day(summary.selected_zone)
	check(GameState.day_running and GameState.is_renovating(), "al día siguiente se sigue renovando")
	SaveGame.save()
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()
	check(SaveGame.load_into_game() and GameState.is_renovating(), "la partida guardada recuerda que se está renovando")
	GameState.game_active = true
	var site2: RenovationSite = load(SCENE).instantiate()
	site2.change_scene_on_zone_change = false
	site2.autosave = false
	add_child(site2)
	await get_tree().process_frame
	var restored: RenoObject = site2.get_node("Mess/" + trash_name)
	var panel2: RenoPaintPanel = site2.get_node("Walls/E1")
	check(restored.done and not restored.visible, "al cargar, la basura recogida sigue recogida")
	check(panel2.done and panel2.color_index == 4, "al cargar, la pared sigue pintada de terracota")
	site2.queue_free()
	await get_tree().process_frame
	get_tree().paused = false


func _test_barrio_sign() -> void:
	print("-- Fase 5: el local en venta en el barrio")
	GameState.game_active = false
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site.spawner.auto_spawn = false
	await get_tree().process_frame
	var sign: ForSaleSign = site.get_node("LocalForSale")
	check(sign.get_interaction_text().contains(GameState.format_money(GameState.get_local(LOCAL).price)),
		"el letrero muestra 'SE VENDE' con el precio")
	sign.interact(site.player)
	var menu: PropertyMenu = site.menus["property"]
	check(menu.visible and menu._buy.disabled, "la ficha se abre; al principio no alcanza para comprarlo")
	GameState.money = 1000.0
	GameState.reputation = 3.5
	menu.refresh()
	menu._on_buy()
	check(GameState.owns_local(LOCAL) and menu._buy.disabled, "comprar el local desde la ficha")
	menu.close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
