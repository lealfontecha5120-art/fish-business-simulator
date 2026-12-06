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
	_test_small_goals()
	_test_plant_small_goals()
	_test_late_small_goals()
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


## D-418: metas chicas para cuando se ahorra para el local (los días 19 a 25 de la novata).
func _test_small_goals() -> void:
	print("-- Fase 24: las metas chicas de antes del local (D-418)")
	for spec: Array in [["kg_200", "kg_sold", 200.0], ["served_250", "served", 250.0], ["fish_300", "fish_sold", 300.0]]:
		var found: GoalData = null
		for m in GameState.missions:
			if m.id == spec[0]:
				found = m
		check(found != null and found.act == 1 and found.kind == GoalData.Kind.STAT and found.stat == spec[1]
			and is_equal_approx(found.target, spec[2]) and found.reward > 0.0 and tr(found.title_key) != found.title_key
			and tr(found.description_key) != found.description_key,
			"la misión %s existe en el primer acto, con su premio y sus textos" % spec[0])


## D-419: metas chicas de cajas en el segundo acto, entre las que ya había (de 13.500 a 75.000).
func _test_plant_small_goals() -> void:
	print("-- Fase 24: las metas chicas del segundo acto (D-419)")
	var targets: Array[float] = []
	var ok := true
	for m in GameState.missions:
		if m.act == 2 and m.kind == GoalData.Kind.STAT and m.stat == "boxes_sold":
			targets.append(m.target)
			ok = ok and m.reward > 0.0 and tr(m.title_key) != m.title_key
	for n: float in [13500.0, 18500.0, 31000.0, 47000.0, 52000.0, 57000.0, 65000.0, 70000.0, 75000.0]:
		ok = ok and targets.has(n)
	targets.sort()
	var gaps_ok := true
	for i in range(1, targets.size()):
		if targets[i] >= 11500.0 and targets[i] - targets[i - 1] > 11000.0:
			gaps_ok = false
	check(ok, "las nueve misiones de cajas nuevas existen en el segundo acto, con premio y texto")
	check(gaps_ok, "desde 11.500 cajas, ninguna meta de cajas queda a más de 11.000 cajas de la anterior: %s" % [targets])


## D-431: once metas chicas del final del primer acto (días 42 a 82 de la novata) y cinco de cajas en el segundo, donde
## la ronda 2 dejó tramos de más de 30 minutos. Las del primer acto van después de la finca en la lista: se cumplen
## solas, pero nunca tapan en el HUD la misión que lleva al segundo acto.
func _test_late_small_goals() -> void:
	print("-- Fase 24: las metas chicas del final de cada acto (D-431)")
	var finca: GoalData = null
	for m in GameState.missions:
		if m.act == 1 and m.kind == GoalData.Kind.ACT:
			finca = m
	var act1 := {"fish_1000": 1000.0, "kg_800": 800.0, "fish_1250": 1250.0, "served_1000": 1000.0, "kg_1100": 1100.0,
		"fish_1600": 1600.0, "fish_2200": 2200.0, "served_1750": 1750.0, "kg_2000": 2000.0, "fish_2800": 2800.0,
		"served_2000": 2000.0, "served_900": 900.0, "fish_1800": 1800.0,
		"fish_1400": 1400.0, "served_1400": 1400.0, "kg_1850": 1850.0, "served_1850": 1850.0,
		# Fase 29 (P-89): los tramos largos de la novata mientras ahorra.
		"served_300": 300.0, "fish_350": 350.0, "served_800": 800.0, "served_1300": 1300.0, "fish_2000": 2000.0,
		"kg_2250": 2250.0}
	var found := 0
	var ok := finca != null
	for m in GameState.missions:
		if act1.has(m.id):
			found += 1
			ok = ok and m.act == 1 and m.kind == GoalData.Kind.STAT and is_equal_approx(m.target, act1[m.id]) \
				and m.reward > 0.0 and m.order > finca.order and tr(m.title_key) != m.title_key \
				and tr(m.description_key) != m.description_key
	check(ok and found == act1.size(), "las %d metas nuevas del primer acto existen, con premio y textos, después de la finca (%d)"
		% [act1.size(), found])
	var boxes: Array[float] = []
	for m in GameState.missions:
		if m.act == 2 and m.stat == "boxes_sold":
			boxes.append(m.target)
	var ok2 := true
	for n: float in [6000.0, 7800.0, 12500.0, 15500.0, 17500.0, 22000.0, 27500.0, 61000.0]:
		ok2 = ok2 and boxes.has(n)
	check(ok2, "las ocho metas de cajas nuevas existen en el segundo acto")
	# Con todo lo demás cumplido y 2.800 pescados vendidos, la que se ve sigue siendo la finca, y la de 2.800 se paga.
	GameState.game_active = false
	GameState.new_game()
	for m in GameState.missions:
		if m.act == 1 and m.order < finca.order:
			GameState.missions_done.append(m.id)
	GameState.lifetime["fish_sold"] = 2800
	var before := GameState.money
	GameState.check_goals()
	check(GameState.missions_done.has("fish_2800") and GameState.money > before, "al vender 2.800 pescados se cumple y paga")
	check(GameState.next_mission() != null and GameState.next_mission().id == finca.id,
		"la misión que se ve es la de la finca, no una meta chica")
	GameState.game_active = false
	GameState.new_game()
