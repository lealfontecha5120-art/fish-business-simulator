extends Node
## Pruebas de la Fase 14 (la empresa crece): las ocho líneas y las etapas, los grados, la subasta, los subproductos,
## los pedidos, la inspección y el sello, el surtidor, el jefe de planta y los días delegados, la marca, el
## laboratorio, la libreta, las partidas versión 3 y la escena con sus edificios.

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	print("== Pruebas de la Fase 14 ==")
	_test_lines_and_stages()
	_test_grades_and_market()
	_test_byproducts_contracts_inspection()
	_test_staff_brand_research()
	_test_delegated_day()
	_test_notebook()
	_test_save_v3()
	await _test_scene_stages()
	await _test_menus_fit()
	await _test_full_plant_and_captures()


func _plant() -> Plant:
	return Plant.create(GameState.plant_balance, GameState.lines_data)


func _run(p: Plant, seconds: float, step := 0.2) -> void:
	var t := 0.0
	while t < seconds:
		p.tick(step)
		t += step


## Una planta con todas las estaciones atendidas en las líneas abiertas (sin pasar por la primera caja a mano).
func _staff_all(p: Plant) -> void:
	for li in p.lines.size():
		if p.lines[li].open:
			for st in p.lines[li].stations:
				st.learned = not st.machine
				st.operator = not st.machine


func _test_lines_and_stages() -> void:
	print("-- Fase 14: las ocho líneas y las etapas")
	var lines := GameState.lines_data
	var ids := lines.map(func(l: LineData) -> String: return l.id)
	check(ids == ["caballa", "arenque", "bacalao", "trucha", "salmon", "fletan", "gamba", "cangrejo_real"],
		"ocho líneas en orden (%s)" % [ids])
	var problems := []
	for i in lines.size():
		var l: LineData = lines[i]
		if i > 0 and not is_equal_approx(l.base_profit, lines[i - 1].base_profit * 2.0):
			problems.append("%s no paga el doble" % l.id)
		if l.stage != [1, 1, 2, 2, 3, 3, 4, 4][i]:
			problems.append("%s en la etapa %d" % [l.id, l.stage])
		if l.station_count() != 5 or l.machine_station < 0 or l.machine_station > 4 or l.species == null:
			problems.append("%s: estaciones o especie" % l.id)
		for key in [l.name_key, l.machine_key, l.machine_upgrade_key, l.minigame_key] + Array(l.station_keys):
			for lang in ["es", "en"]:
				TranslationServer.set_locale(lang)
				if tr(key) == key:
					problems.append("sin texto %s (%s)" % [key, lang])
		TranslationServer.set_locale("es")
	check(problems.is_empty(), "cada línea paga el doble que la anterior, está en su etapa y tiene sus textos %s" % [problems])
	check(GameState.get_species("trucha") == null and GameState.get_species("cangrejo_real") == null,
		"las especies nuevas son solo de la planta (no aparecen en la calle)")
	var p := _plant()
	_staff_all(p)
	p.open_line(1)
	check(p.next_door() == -1 and p.next_stage() == 2 and not p.open_line(2), "con las dos líneas del galpón, la siguiente pide la nave")
	check(p.buy_stage() and p.stage == 2 and p.next_door() == 2 and p.open_line(2) and p.open_line(3) and p.next_stage() == 3,
		"comprar la nave abre las puertas del bacalao y la trucha")
	check(p.stage_price(2) < p.stage_price(3) and p.stage_price(3) < p.stage_price(4), "cada etapa cuesta más que la anterior")
	# Con GameState: la etapa se paga y queda en las estadísticas.
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	GameState.plant.open_line(1)
	var start_money := GameState.plant.stage_price(2) + 5000.0
	GameState.money = start_money
	var rewards_before := float(GameState.stats.get("mission_rewards", 0.0)) + float(GameState.stats.get("notebook_rewards", 0.0))
	var bought := GameState.buy_plant_stage()
	var rewards := float(GameState.stats.get("mission_rewards", 0.0)) + float(GameState.stats.get("notebook_rewards", 0.0)) - rewards_before
	check(bought and GameState.plant.stage == 2 and is_equal_approx(GameState.money, start_money - GameState.plant.stage_price(2) + rewards)
		and int(GameState.lifetime.get("plant_stage", 0)) == 2, "comprar la nave cobra su precio")
	check(not GameState.buy_plant_stage(), "la etapa siguiente no se compra sin abrir antes las líneas de esta")
	GameState.new_game()


func _test_grades_and_market() -> void:
	print("-- Fase 14: grados y subasta")
	var p := _plant()
	p.rng.seed = 7
	var normal_only := true
	for i in 300:
		normal_only = normal_only and int(p._new_tray().grade) == 0
	check(normal_only, "en el galpón (antes de la nave) todo el pescado es normal")
	p.stage = 2
	var counts := [0, 0, 0]
	for i in 5000:
		counts[int(p._new_tray().grade)] += 1
	var bal := GameState.plant_balance
	check(absf(counts[1] / 5000.0 - bal.grade_prime_chance) < 0.02 and counts[2] > 0 and absf(counts[2] / 5000.0 - bal.grade_trophy_chance) < 0.01,
		"desde la nave sale pescado de primera y ejemplares trofeo (%d y %d de 5000)" % [counts[1], counts[2]])
	var base := p.box_base(0, {"grade": 0})
	check(is_equal_approx(p.box_base(0, {"grade": 1}), base * bal.grade_prime_mult) and is_equal_approx(p.box_base(0, {"grade": 2}), base * bal.grade_trophy_mult),
		"una caja de primera paga ×%.0f y una de trofeo ×%.0f" % [bal.grade_prime_mult, bal.grade_trophy_mult])
	p.start_day(40)
	var m1 := p.market.duplicate()
	p.start_day(40)
	check(p.market == m1 and p.market.all(func(v: float) -> bool: return v >= 1.0 - bal.market_spread - 0.001 and v <= 1.0 + bal.market_spread + 0.001),
		"la subasta de un día es siempre la misma y queda dentro de ±%d %%" % roundi(bal.market_spread * 100))
	p.start_day(41)
	check(p.market != m1, "otro día, otra subasta")
	var q := _plant()
	q.start_day(40)
	check(q.market.all(func(v: float) -> bool: return is_equal_approx(v, 1.0)), "antes de la nave no hay subasta (todo a 1)")


func _test_byproducts_contracts_inspection() -> void:
	print("-- Fase 14: subproductos, pedidos e inspección")
	var p := _plant()
	p.stage = 3
	p.open_line(1)
	p.open_line(2)
	_staff_all(p)
	var oil := [0.0]
	p.byproducts_sold.connect(func(v: float) -> void: oil[0] += v)
	_run(p, 200.0)
	check(p.byproduct_tank > 0.0, "las cajas de bacalao llenan el tanque de subproductos (%s)" % GameState.format_money(p.byproduct_tank))
	var tank := p.byproduct_tank
	p.end_day()
	check(is_equal_approx(oil[0], snappedf(tank, 0.01)) and p.byproduct_tank == 0.0 and is_equal_approx(p.today_byproducts, oil[0]),
		"el tanque se vende solo al terminar el día")
	# Un pedido: las cajas de su línea pagan más hasta completarlo.
	p.contract = {"line": 0, "need": 2, "done": 0, "mult": 1.25, "min_fresh": 0.0, "kind": "super"}
	var done := [false]
	p.contract_done.connect(func(_c: Dictionary) -> void: done[0] = true)
	var boxes: Array[Dictionary] = [{"base": 10.0, "fresh": 100.0, "line": 0}, {"base": 10.0, "fresh": 100.0, "line": 0}, {"base": 10.0, "fresh": 100.0, "line": 0}]
	check(is_equal_approx(p._sell(boxes), 35.0) and done[0] and int(p.contract["done"]) == 2, "un pedido de 2 cajas paga +25 %% esas dos (la tercera a precio normal) y avisa que se cumplió")
	# El restaurante con estrella solo acepta cajas muy frescas.
	p.contract = {"line": 0, "need": 1, "done": 0, "mult": 3.0, "min_fresh": 90.0, "kind": "star"}
	var stale: Array[Dictionary] = [{"base": 10.0, "fresh": 70.0, "line": 0}]
	var fresh: Array[Dictionary] = [{"base": 10.0, "fresh": 95.0, "line": 0}]
	check(p._sell(stale) < 10.0 + 0.01 and is_equal_approx(p._sell(fresh), 30.0), "el restaurante con estrella paga el triple solo por cajas con frescura 90 o más")
	# Los pedidos llegan desde la planta con muelle y a veces son del restaurante con estrella.
	var kinds := {}
	p.open_line(4)
	for d in 60:
		p.start_day(d)
		if not p.contract.is_empty():
			kinds[p.contract.kind] = true
	check(kinds.has("star") and (kinds.has("super") or kinds.has("restaurant")), "hay pedidos de supermercados, restaurantes y del restaurante con estrella (%s)" % [kinds.keys()])
	# La inspección: pasa con lo vendido fresco y da el sello (+10 %); nunca quita nada.
	p.inspection_today = true
	p._today_fresh_sum = 90.0 * 10
	p._today_fresh_count = 10
	var before := p.price_mult()
	check(p.inspection_result() == "pass" and p.seal_days == GameState.plant_balance.seal_days and is_equal_approx(p.price_mult(), before * 1.1),
		"pasar la inspección da el sello de calidad por %d días (+10 %%)" % p.seal_days)
	p.inspection_today = true
	p._today_fresh_sum = 60.0
	p._today_fresh_count = 1
	var seal := p.seal_days
	check(p.inspection_result() == "fail" and p.seal_days == seal, "no pasarla no quita el sello ni nada")
	p.end_day()
	check(p.seal_days == seal - 1, "el sello se gasta un día cada noche")


func _test_staff_brand_research() -> void:
	print("-- Fase 14: surtidor, jefe de planta, marca y laboratorio")
	var p := _plant()
	check(p.company_problem("forklift") == "PLANT_NEEDS_STAGE_2" and p.company_problem("brand") == "PLANT_NEEDS_STAGE_3"
		and p.company_problem("manager") == "PLANT_NEEDS_STAGE_4" and p.company_problem("cold") == "PLANT_NEEDS_STAGE_4",
		"cada cosa llega con su etapa")
	p.stage = 4
	var cap := p.truck_capacity()
	var load := p.truck_load_seconds()
	check(p.apply_company("forklift") and p.truck_capacity() == cap + GameState.plant_balance.forklift_capacity and p.truck_load_seconds() < load,
		"el surtidor: el camión lleva %d cajas más y carga más rápido" % GameState.plant_balance.forklift_capacity)
	check(p.apply_company("forklift") and p.truck_capacity() == cap + GameState.plant_balance.forklift_capacity + GameState.plant_balance.forklift_capacity_step,
		"cada mejora del montacargas suma cajas por viaje")
	_staff_all(p)
	var rate := p.station_rate(0, 1)
	check(p.apply_company("manager") and is_equal_approx(p.station_rate(0, 1), rate * GameState.plant_balance.manager_mult)
		and not p.apply_company("manager"), "el jefe de planta hace a los operarios ×1,5 (y se contrata una vez)")
	var wages := p.daily_wages()
	check(wages > 0.0 and p.daily_wages() >= GameState.plant_balance.forklift_wage + GameState.plant_balance.manager_wage,
		"el surtidor y el jefe cobran su sueldo")
	var price := p.price_mult()
	p.apply_company("brand")
	check(is_equal_approx(p.price_mult(), price * (1.0 + GameState.plant_balance.brand_step)), "la marca sube el precio un 5 %")
	var cap_cold := p.cold_capacity(0)
	p.apply_company("cold")
	check(p.cold_capacity(0) == cap_cold + GameState.plant_balance.cold_research_capacity and p.cold_decay_mult() < 1.0,
		"el frío del laboratorio: más cajas en el cuarto frío y la frescura dura más")
	var machine_rate := p.station_rate(0, 3)
	p.apply_company("automation")
	check(p.station_rate(0, 3) > machine_rate, "la automatización hace más rápida la máquina")
	for i in 5:
		p.apply_company("packing")
	check(int(p.research.packing) == GameState.plant_balance.research_max and p.company_problem("packing") == "BOARD_MAXED",
		"cada investigación tiene %d niveles" % GameState.plant_balance.research_max)


func _test_delegated_day() -> void:
	print("-- Fase 14: un día que lleva el jefe de planta")
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	var p := GameState.plant
	_staff_all(p)
	GameState.money = 1000.0
	check(GameState.delegate_day().is_empty(), "sin jefe de planta no se puede dejar el día")
	p.stage = 4
	p.manager = true
	var day := GameState.day
	var money := GameState.money
	var result := GameState.delegate_day()
	check(not result.is_empty() and GameState.day == day + 1 and not GameState.day_running and float(result.sales) > 0.0
		and is_equal_approx(float(result.paid), snappedf(float(result.sales) * GameState.plant_balance.delegate_share, 0.01)),
		"el jefe lleva el día: la planta vende sola y le toca el 60 %% (%s de %s)" % [GameState.format_money(float(result.get("paid", 0.0))), GameState.format_money(float(result.get("sales", 0.0)))])
	check(GameState.money > money - p.daily_wages() and str(GameState.history.back().get("place", "")) == GameState.PLANT_ID,
		"la plata sube (con los sueldos de la mañana) y el día queda en el libro de cuentas")
	check(p.contract.is_empty() and not p.inspection_today, "un día delegado no tiene pedido ni inspección")
	GameState.new_game()


func _test_notebook() -> void:
	print("-- Fase 14: la libreta")
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	var p := GameState.plant
	check(p.notebook.has("machine:caballa") and p.notebook_total() == GameState.lines_data.size() * 4,
		"la libreta tiene %d casillas y la enlatadora ya está" % p.notebook_total())
	var money := GameState.money
	var boxes: Array[Dictionary] = [{"base": 10.0, "fresh": 100.0, "line": 0, "grade": 2}]
	p._sell(boxes)
	check(p.notebook.has("caballa:2") and GameState.money > money and int(GameState.lifetime.get("trophies", 0)) == 1
		and int(GameState.lifetime.get("notebook", 0)) == p.notebook.size(),
		"un ejemplar trofeo de caballa llena su casilla, cuenta como trofeo y da un premio")
	var again := GameState.money
	p._sell(boxes)
	check(is_equal_approx(GameState.money, again), "la misma casilla no vuelve a dar premio")
	p.stage = 1
	p.open_line(1)
	check(p.notebook.has("machine:arenque"), "abrir una línea anota su máquina")
	GameState.new_game()


func _test_save_v3() -> void:
	print("-- Fase 14: partidas versión 3")
	check(GameState.SAVE_VERSION >= 3, "el formato de las partidas es la versión 3 o más nueva")
	var p := _plant()
	p.open_line(1)
	p.stage = 4
	for li in [2, 3, 4, 5, 6, 7]:
		p.open_line(li)
	p.apply_company("forklift")
	p.apply_company("forklift")
	p.apply_company("manager")
	p.apply_company("brand")
	p.apply_company("packing")
	p.seal_days = 4
	p.byproduct_tank = 123.0
	p.start_day(77)
	p.contract = {"line": 4, "need": 10, "done": 3, "mult": 3.0, "min_fresh": 90.0, "kind": "star"}
	p._note("salmon:1")
	var data := JSON.parse_string(JSON.stringify(p.to_dict())) as Dictionary
	var q := Plant.from_dict(data, GameState.plant_balance, GameState.lines_data)
	check(q.stage == 4 and q.forklift and q.forklift_level == 1 and q.manager and q.brand_level == 1 and int(q.research.packing) == 1
		and q.seal_days == 4 and is_equal_approx(q.byproduct_tank, 123.0) and q.notebook.has("salmon:1") and q.lines[7].open
		and int(q.contract.get("done", 0)) == 3 and q.market.size() == q.lines.size(),
		"la planta grande vuelve con su etapa, su personal, la marca, el laboratorio, el sello, la libreta y el pedido")
	# Una planta de la Fase 13 (versión 2) carga como antes, en el galpón.
	var v2 := {"lines": [{"id": "caballa", "open": true, "levels": {"value": 3}}, {"id": "arenque", "open": true}], "truck_level": 2}
	var old := Plant.from_dict(v2, GameState.plant_balance, GameState.lines_data)
	check(old.stage == 1 and not old.forklift and not old.manager and old.brand_level == 0 and old.lines[1].open and old.level(0, "value") == 3,
		"una planta de la Fase 13 carga igual, en el galpón")
	# Datos imposibles.
	var bad := {"stage": 99, "forklift": "sí", "forklift_level": 500, "manager": true, "brand_level": -4, "research": {"cold": 77, "packing": NAN},
		"seal_days": 9999, "notebook": [1, "x".repeat(100), "caballa:1"], "contract": {"line": 99}, "market": [5.0, -3.0, "a"]}
	var r := Plant.from_dict(bad, GameState.plant_balance, GameState.lines_data)
	check(r.stage == GameState.plant_balance.stage_prices.size() and not r.forklift and r.manager and r.brand_level == 0
		and int(r.research.cold) == GameState.plant_balance.research_max and int(r.research.packing) == 0
		and r.seal_days == GameState.plant_balance.seal_days and r.notebook.has("caballa:1") and r.notebook.size() <= 3
		and r.contract.is_empty() and r.market.all(func(v: float) -> bool: return v <= 1.0 + GameState.plant_balance.market_spread + 0.001 and v >= 1.0 - GameState.plant_balance.market_spread - 0.001),
		"los datos imposibles de la planta grande vuelven a valores válidos")


func _open_finca() -> PlantSite:
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	GameState.money = 50.0
	var site: PlantSite = load(GameState.PLANT_SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	return site


func _close(site: Node) -> void:
	get_tree().paused = false
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()


func _test_scene_stages() -> void:
	print("-- Fase 14: los edificios de la finca")
	var site := await _open_finca()
	check(site.stage_buildings.size() >= 3 and site.stage_gates.size() >= 3 and (site.stage_gates[2] as PlantSpot).visible,
		"la nave, la planta con muelle y el complejo están, cerrados con su portón")
	var hidden_ok := true
	for li in range(2, 8):
		var v: PlantLineView = site.line_views[li]
		hidden_ok = hidden_ok and not v.visible and v.stations.all(func(s: PlantStation) -> bool: return s.collision_layer == 0)
	check(hidden_ok, "las líneas de los edificios cerrados no se ven ni se tocan")
	var p := GameState.plant
	p.open_line(1)
	GameState.money = 100000.0
	site.open_stage(2)
	await get_tree().process_frame
	(site.menus["stage"].find_child("Buy", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	check(p.stage == 2 and not (site.stage_gates[2] as PlantSpot).visible and site.line_views[2].visible and site.line_views[3].visible
		and site.line_views[2].door != null, "comprar la nave abre su portón y muestra sus dos líneas con su puerta")
	get_tree().paused = false
	site.go_to_line(1)
	check(site.player.global_position.distance_to(site.line_views[1].to_global(Vector3(PlantLineView.BELT_X0 + 1.5, 0.2, 2.2))) < 0.5,
		"Ir a la línea lleva al jugador frente al tablero de esa línea")
	site.toggle_top_view()
	check(site.top_view and site.top_camera.current and not site.player.input_enabled, "B: la vista desde arriba")
	site.toggle_top_view()
	check(not site.top_view and site.player.input_enabled, "otra vez B vuelve")
	GameState.company["speed"] = 2
	site.apply_game_speed()
	check(is_equal_approx(Engine.time_scale, 2.0), "la velocidad ×2 apura la finca")
	site.queue_free()
	await get_tree().process_frame
	check(is_equal_approx(Engine.time_scale, 1.0), "al salir de la finca la velocidad vuelve a ×1")
	GameState.new_game()


func _test_menus_fit() -> void:
	print("-- Fase 14: los menús de la empresa grande caben en la Steam Deck")
	var site := await _open_finca()
	var p := GameState.plant
	p.stage = 4
	for li in p.lines.size():
		p.open_line(li)
	p.contract = {"line": 4, "need": 10, "done": 3, "mult": 3.0, "min_fresh": 90.0, "kind": "star"}
	p.inspection_today = true
	p.seal_days = 3
	site._on_plant_changed()
	GameState.money = 1.0e7
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	var cut: Array[String] = []
	for scale in [1.2, 1.4]:
		root.content_scale_factor = scale
		for loc in ["es", "en"]:
			TranslationServer.set_locale(loc)
			var what := "%s %d %%" % [loc, roundi(scale * 100)]
			site.open_menu("office")
			await _expect_fits(site.menus["office"], "oficina " + what, cut)
			site.open_menu("notebook")
			await _expect_fits(site.menus["notebook"], "libreta " + what, cut)
			site.open_stage(3)
			await _expect_fits(site.menus["stage"], "etapa " + what, cut)
	TranslationServer.set_locale("es")
	root.size = old_size
	root.content_scale_factor = old_scale
	check(cut.is_empty(), "la oficina, la libreta y la compra de una etapa caben en la Steam Deck al 120 y 140 %% %s" % [cut])
	await _close(site)


func _expect_fits(node: Node, what: String, cut: Array[String]) -> void:
	for i in 3:
		await get_tree().process_frame
	var visible := get_tree().root.get_visible_rect()
	var found := false
	for scroll in node.find_children("PanelScroll", "ScrollContainer", true, false):
		if not (scroll as Control).is_visible_in_tree():
			continue
		found = true
		var panel := (scroll as Node).get_child(0).get_child(0) as Control
		if not visible.grow(1.0).encloses(panel.get_global_rect()):
			cut.append("%s %s" % [what, panel.get_global_rect()])
	if not found:
		cut.append("%s: no se abrió" % what)
	if node is GameMenu:
		(node as GameMenu).close()


## La finca llena (rendimiento) y lo que mostraron las capturas: las bandejas van en MultiMesh, las piezas de las
## líneas no hacen sombra del sol (están bajo techo), los letreros chicos se apagan lejos; la vista desde arriba no
## dibuja los techos; los nombres de las etapas en medio de una frase van con minúscula; el jefe de planta contratado
## dice eso y no "Ya tiene operario"; y las cajas del resumen y de la oficina no dicen "1 cajas".
func _test_full_plant_and_captures() -> void:
	print("-- Fase 14: la finca llena y las capturas")
	GameState.game_active = false
	GameState.new_game()
	GameState.quick_test = true
	var site: PlantSite = load(PerformanceTest.prepare_full_finca()).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 5:
		await get_tree().process_frame
	var p := GameState.plant
	check(p.open_lines() == 8 and p.operators_total() == 32 and site.line_views.all(func(v: PlantLineView) -> bool: return v.visible),
		"la finca llena de la Prueba de rendimiento tiene las ocho líneas abiertas con sus 32 operarios")
	var trays := 0
	var tray_nodes := 0
	var shadows := 0
	var far_signs := true
	for v: PlantLineView in site.line_views:
		trays += v.trays_drawn()
		tray_nodes += v.find_children("Tray", "MeshInstance3D", true, false).size()
		for n in v.find_children("*", "GeometryInstance3D", true, false):
			var gi := n as GeometryInstance3D
			if gi.is_visible_in_tree() and gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				shadows += 1
		for l: Label3D in v.station_status + v.station_names:
			far_signs = far_signs and l.visibility_range_end > 0.0 and l.visibility_range_end <= 30.0
	check(trays > 40 and tray_nodes == 0, "las bandejas de las ocho bandas se dibujan con MultiMesh (%d bandejas, sin un nodo por bandeja)" % trays)
	check(shadows == 0, "bajo los techos, las piezas de las líneas no hacen sombra del sol (%d la hacen)" % shadows)
	check(far_signs, "los letreros chicos de las estaciones se apagan lejos")
	# La vista desde arriba no dibuja los techos; la cámara del jugador sí.
	site.toggle_top_view()
	await get_tree().process_frame
	var roofs := site.find_children("Roof*", "GreyboxBlock", true, false)
	var roofs_hidden := not roofs.is_empty() and roofs.all(func(r: Node) -> bool:
		return (r as GreyboxBlock).get_mesh_instance().layers == FincaBuilder.ROOF_LAYER)
	check(site.top_view and roofs_hidden and not (site.top_camera.cull_mask & FincaBuilder.ROOF_LAYER)
		and (site.player.get_active_camera().cull_mask & FincaBuilder.ROOF_LAYER) != 0,
		"desde arriba no se dibujan los techos (%d) y se ven las líneas; en primera persona sí" % roofs.size())
	site.toggle_top_view()
	# El jefe de planta contratado y los nombres de las etapas.
	p.manager = true
	site.open_menu("office")
	await get_tree().process_frame
	var office_text := ""
	for l in site.menus["office"].find_children("*", "Label", true, false):
		office_text += (l as Label).text + "\n"
	check(office_text.contains(tr("OFFICE_MANAGER_HIRED")) and not office_text.contains(tr("PLANT_ALREADY_HIRED")),
		"con el jefe de planta contratado, la oficina dice \"%s\"" % tr("OFFICE_MANAGER_HIRED"))
	site.menus["office"].close()
	get_tree().paused = false
	site.queue_free()
	await get_tree().process_frame
	var names: Array[String] = []
	for loc in ["es", "en"]:
		TranslationServer.set_locale(loc)
		names.append(tr("STAGE_TITLE") % FincaBuilder.stage_name(2, true))
		names.append(tr("STAGE_BOUGHT") % FincaBuilder.stage_name(4, true))
	TranslationServer.set_locale("es")
	check(names == ["Comprar la nave", "¡Compró el complejo industrial!", "Buy the processing hall", "You bought the industrial complex!"],
		"los nombres de las etapas en medio de una frase van con minúscula y sin errores de género %s" % [names])
	# "Ojo de pescador" (estaba en el plan): pasar la inspección da el sello y cumple la misión.
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	GameState.start_day()
	var gp := GameState.plant
	gp.stage = 3
	gp.inspection_today = true
	var fresh_box: Array[Dictionary] = [{"base": 6.0, "fresh": 100.0, "line": 0}]
	gp._sell(fresh_box)
	GameState.end_day()
	check(GameState.stats.get("plant_inspection") == "pass" and int(GameState.lifetime.get("plant_seals", 0)) == 1
		and GameState.missions_done.has("plant_seal") and gp.seal_days > 0, "pasar la inspección da el sello de calidad y cumple \"Ojo de pescador\"")
	var one_box := tr("SUMMARY_PLANT_LINE") % ["Línea 1", 1, 1, "$6.00"] + tr("OFFICE_LINE_ROW") % ["Línea 1", 1, "$6.00", 1]
	check(not one_box.contains("1 cajas") and not one_box.contains("1 operarios"), "con una sola caja no dice \"1 cajas\" (%s)" % one_box)
	GameState.new_game()
