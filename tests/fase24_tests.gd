extends Node
## Pruebas de la Fase 24 (el ritmo de los finales, aspecto 4b).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _run()


func _run() -> void:
	print("== Pruebas de la Fase 24 ==")
	_test_cheapest_furniture()
	await _test_checklist_says_cheapest()


## D-416: el mueble más barato de cada función para abrir, y lo que falta como mínimo.
func _test_cheapest_furniture() -> void:
	print("-- Fase 24: el mueble más barato para abrir la pescadería (D-416)")
	GameState.game_active = false
	GameState.new_game()
	for fn: String in FurnitureData.FUNCTION_KEYS:
		var best := GameState.cheapest_furniture_for(fn)
		var ok := best != null and int(best.functions.get(fn, 0)) > 0
		for f in GameState.furniture:
			if int(f.functions.get(fn, 0)) > 0 and f.required_reputation <= GameState.reputation and f.price < best.price:
				ok = false
		check(ok, "para \"%s\" sale el mueble más barato que lo cumple (%s)" % [fn, best.id if best else "ninguno"])
	check(GameState.cheapest_furniture_for("display").id == "ice_table", "para exhibir, lo más barato es la mesa con hielo")
	var l := "local_plaza"
	var expected := 0.0
	var r := GameState.shop_readiness(l)
	for fn: String in FurnitureData.FUNCTION_KEYS:
		if int(r[fn]) < 1:
			expected += GameState.cheapest_furniture_for(fn).price
	check(expected > 0.0 and is_equal_approx(GameState.shop_missing_cost(l), expected),
		"lo que falta para abrir el local vacío es la suma de lo más barato de cada cosa (%s)" % GameState.format_money(expected))
	var p := GameState.get_property(l)
	p["furniture"] = [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "ice_table", "x": 2.0, "z": -0.5, "rot": 0},
		{"id": "pro_board", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.5, "rot": 0},
		{"id": "sink", "x": -3.0, "z": -2.0, "rot": 0}]
	check(GameState.shop_readiness(l).ready and GameState.shop_missing_cost(l) == 0.0,
		"con la nevera, la mesa con hielo, la tabla, la caja y el lavaplatos el local está listo y no falta nada")
	p["furniture"] = []


## La lista del modo construir dice, para cada cosa que falta, desde cuánto se consigue, y el total.
func _test_checklist_says_cheapest() -> void:
	print("-- Fase 24: la lista del modo construir dice lo más barato (D-416)")
	GameState.game_active = false
	GameState.new_game()
	GameState.money = 3000.0
	GameState.reputation = 4.5
	var p := GameState.get_property("local_plaza")
	p["owned"] = true
	p["completed"] = true
	GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + "local_plaza")
	var site: RenovationSite = load(GameState.get_local("local_plaza").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	var ui: BuildModeUI = site.build_mode.ui
	site.build_mode.enter()
	ui.refresh()
	await get_tree().process_frame
	var text: String = ui._checklist.text
	var ice := GameState.get_furniture("ice_table")
	check(text.contains(tr("BUILD_CHEAPEST") % [tr(FurnitureData.FUNCTION_KEYS["display"]), GameState.format_money(ice.price)]),
		"la lista dice el precio de lo más barato para la exhibición (la mesa con hielo): %s" % text.replace("\n", " | "))
	check(text.contains(tr("BUILD_MISSING_COST") % GameState.format_money(GameState.shop_missing_cost("local_plaza"))),
		"la lista dice lo que falta como mínimo para abrir")
	site.build_mode.exit()
	site.queue_free()
	await get_tree().process_frame
