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
	await _test_review_round1()
	await _test_review_round2()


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
	var to_board := site.line_views[1].board.global_position - site.player.global_position
	var forward := -site.player.global_transform.basis.z
	check(Vector2(to_board.x, to_board.z).length() < 2.0 and Vector2(forward.x, forward.z).normalized().dot(Vector2(to_board.x, to_board.z).normalized()) > 0.95,
		"Ir a la línea deja al jugador frente al tablero de esa línea, mirándolo")
	site.toggle_top_view()
	check(site.top_view and site.top_camera.current and not site.player.input_enabled, "B: la vista desde arriba")
	site.toggle_top_view()
	check(not site.top_view and site.player.input_enabled, "otra vez B vuelve")
	GameState.company["speed"] = 2
	site.apply_game_speed()
	var p2 := GameState.plant
	var first := p2.lines[0].stations[0]
	first.operator = true
	var progress_before := first.progress
	for i in 10:
		await get_tree().physics_frame
	var gained := first.progress - progress_before
	check(is_equal_approx(site.game_speed, 2.0) and is_equal_approx(GameState.time_speed, 2.0) and is_equal_approx(Engine.time_scale, 1.0),
		"la velocidad ×2 apura la planta y el reloj, no todo el motor (la cámara, el jugador y los avisos siguen igual)")
	check(gained > 0.0, "con ×2 la planta avanza")
	site.queue_free()
	await get_tree().process_frame
	check(is_equal_approx(GameState.time_speed, 1.0) and is_equal_approx(Engine.time_scale, 1.0), "al salir de la finca la velocidad vuelve a ×1")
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


## Revisión ronda 1 de la Fase 14: los grados vuelven al cargar; una partida de la Fase 13 tiene las máquinas de sus
## líneas en la libreta; el camión con surtidor no pierde cajas al cargar; el día delegado paga la libreta (al 60 %);
## la oficina al máximo no dice el nivel siguiente; los portones muestran su precio; la ayuda nombra la vista desde
## arriba y al entrar dice cómo volver; los textos sin "%%" ni "1 cajas"; y el resumen de la noche con 8 líneas cabe
## (o se desplaza) en la Steam Deck al 120 y 140 %.
func _test_review_round1() -> void:
	print("-- Fase 14: revisión ronda 1")
	# Los grados de las bandejas y de las cajas vuelven al cargar.
	var p := _plant()
	p.stage = 2
	p.lines[0].stations[1].queue.append({"id": 900, "fresh": 80.0, "bonus": 0.0, "grade": 2})
	p.lines[0].cold.append({"base": 30.0, "fresh": 90.0, "grade": 1})
	var q := Plant.from_dict(JSON.parse_string(JSON.stringify(p.to_dict())) as Dictionary, GameState.plant_balance, GameState.lines_data)
	check(int(q.lines[0].stations[1].queue.back().get("grade", 0)) == 2 and int(q.lines[0].cold.back().get("grade", 0)) == 1,
		"los grados (trofeo y de primera) vuelven al cargar")
	# Una partida de la Fase 13 con el arenque abierto tiene la marinadora en la libreta (si no, nunca llega a 32).
	var v2 := {"lines": [{"id": "caballa", "open": true}, {"id": "arenque", "open": true}]}
	var old := Plant.from_dict(v2, GameState.plant_balance, GameState.lines_data)
	check(old.notebook.has("machine:caballa") and old.notebook.has("machine:arenque"), "una partida de la Fase 13 anota las máquinas de sus líneas abiertas")
	# El camión con el surtidor lleva más de 12 cajas: al cargar no se pierden.
	var t := _plant()
	t.stage = 2
	t.forklift = true
	for i in 16:
		t.truck_boxes.append({"base": 6.0, "fresh": 100.0, "line": 0})
	var t2 := Plant.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())) as Dictionary, GameState.plant_balance, GameState.lines_data)
	check(t2.truck_boxes.size() == 16, "el camión con surtidor vuelve con sus 16 cajas")
	# El día delegado: las casillas nuevas de la libreta pagan el 60 %.
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	var gp := GameState.plant
	_staff_all(gp)
	gp.stage = 4
	gp.manager = true
	gp.open_line(1)
	_staff_all(gp)
	var before := gp.notebook.size()
	GameState.delegate_day()
	check(gp.notebook.size() > before and float(GameState.stats.get("notebook_rewards", 0.0)) > 0.0,
		"el día delegado también paga las casillas nuevas de la libreta (%s)" % GameState.format_money(float(GameState.stats.get("notebook_rewards", 0.0))))
	GameState.new_game()
	# Textos.
	var bad: Array[String] = []
	for loc in ["es", "en"]:
		TranslationServer.set_locale(loc)
		if tr("PLANT_CONTRACT_DONE").contains("%%"):
			bad.append("PLANT_CONTRACT_DONE " + loc)
		if (tr("SUMMARY_PLANT_GRADES") % [1, 1]).contains("1 cajas") or (tr("SUMMARY_PLANT_GRADES") % [1, 1]).contains("1 boxes"):
			bad.append("SUMMARY_PLANT_GRADES " + loc)
		if (tr("OFFICE_SEAL") % 1).contains("1 días") or (tr("OFFICE_SEAL") % 1).contains("1 more days"):
			bad.append("OFFICE_SEAL " + loc)
	TranslationServer.set_locale("es")
	check(bad.is_empty(), "sin \"%%\" en el aviso del pedido ni \"1 cajas\" o \"1 días\" %s" % [bad])
	# La escena: portones con su precio, la ayuda y la vista desde arriba, la oficina al máximo, el resumen grande.
	var site := await _open_finca()
	# Las marcas de grado sobre las bandejas de primera y trofeo.
	var view0: PlantLineView = site.line_views[0]
	GameState.plant.lines[0].stations[1].queue.append({"id": 9901, "fresh": 100.0, "bonus": 0.0, "grade": 2})
	GameState.plant.lines[0].stations[2].queue.append({"id": 9902, "fresh": 100.0, "bonus": 0.0, "grade": 1})
	view0._update_trays(GameState.plant, 0.1)
	check(view0.grade_marks_drawn() == 2, "las bandejas de primera y los ejemplares trofeo llevan su marca en la banda (%d)" % view0.grade_marks_drawn())
	var gate_label := (site.stage_gates[2] as PlantSpot).get_node("Label") as Label3D
	check(gate_label.text.contains(GameState.format_money(GameState.plant.stage_price(2))), "el portón de la nave muestra su precio sin acercarse (%s)" % gate_label.text)
	var help: String = site.hud.get_help_text()
	var expected: String = tr("HELP_SYSTEM_PLANT") % [Settings.get_binding_text("tablet", false), Settings.get_binding_text("build_mode", false),
		Settings.get_binding_text("toggle_help", false)]
	check(help.contains(expected) and tr("HELP_PAD_PLANT").contains("↑"), "la ayuda de la finca (teclado y mando) nombra la vista desde arriba (%s)" % help.replace("\n", " / "))
	site.hud.clear_toasts()
	site.toggle_top_view()
	# Lo que se ve en pantalla (el HUD pone la tecla o el botón al mostrar el aviso).
	var toast_text: String = site.hud.get_toast_text()
	check(toast_text.contains(Settings.key_text("{build_mode}")) and not toast_text.contains("{"), "al entrar a la vista desde arriba sale cómo volver (%s)" % toast_text)
	site.toggle_top_view()
	var gp2 := GameState.plant
	gp2.stage = 4
	for li in gp2.lines.size():
		gp2.open_line(li)
	gp2.forklift = true
	gp2.forklift_level = GameState.plant_balance.forklift_max
	gp2.brand_level = GameState.plant_balance.brand_max
	for kind in ["cold", "packing", "automation"]:
		gp2.research[kind] = GameState.plant_balance.research_max
	site._on_plant_changed()
	site.open_menu("office")
	await get_tree().process_frame
	var office_text := ""
	for l in site.menus["office"].find_children("*", "Label", true, false):
		office_text += (l as Label).text + "\n"
	var arrows := 0
	for row in office_text.split("\n"):
		if (row.begins_with(tr("OFFICE_FORKLIFT_MAXED").split(":")[0]) or row.begins_with(tr("OFFICE_BRAND_MAXED").split(":")[0])
				or row.begins_with(tr("OFFICE_RESEARCH_MAXED").split(",")[0])) and row.contains("→"):
			arrows += 1
	check(arrows == 0 and office_text.contains(tr("OFFICE_FORKLIFT_MAXED") % gp2.truck_capacity()), "al máximo, la oficina dice lo de ahora sin el nivel siguiente")
	site.menus["office"].close()
	get_tree().paused = false
	# El resumen de la noche con las ocho líneas en la Steam Deck: cabe (desplazándose si hace falta).
	GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
	for i in 3:
		await get_tree().process_frame
	var summary: DaySummary = site.menus["summary"]
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	var cut: Array[String] = []
	for scale in [1.2, 1.4]:
		root.content_scale_factor = scale
		for loc in ["es", "en"]:
			TranslationServer.set_locale(loc)
			summary.show_summary(GameState.get_summary())
			for i in 6:
				await get_tree().process_frame
			var panel := summary._column.get_parent() as Control
			if not root.get_visible_rect().grow(1.0).encloses(panel.get_global_rect()):
				cut.append("%s %d %% %s" % [loc, roundi(scale * 100), panel.get_global_rect()])
	TranslationServer.set_locale("es")
	root.size = old_size
	root.content_scale_factor = old_scale
	check(cut.is_empty() and summary._body.text.split("\n").size() < 30, "el resumen de la noche con 8 líneas cabe en la Steam Deck al 120 y 140 %% %s" % [cut])
	summary.close()
	await _close(site)


func _key_event(code: Key) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = true
	return ev


## Revisión ronda 2 de la Fase 14: ×2 apura la planta el doble que ×1 y la velocidad se guarda; el día delegado paga la
## libreta exactamente al 60 %; el resumen después de delegar cabe en la Steam Deck al 120 y 140 % en los dos idiomas y
## con teclado se desplaza (Av Pág); el aviso de la vista desde arriba sale enseguida; y "Salió el camión" sin "1 cajas".
func _test_review_round2() -> void:
	print("-- Fase 14: revisión ronda 2")
	# La velocidad: en el mismo tiempo, ×2 avanza el doble que ×1, el reloj y la planta (ronda 3: antes solo el reloj).
	var site := await _open_finca()
	var p := GameState.plant
	var st0 := p.lines[0].stations[0]
	st0.operator = true
	st0.learned = true
	var gains: Array[float] = []
	var work: Array[float] = []
	var done := [0]
	var count_done := func(line: int, station: int) -> void:
		if line == 0 and station == 0:
			done[0] += 1
	p.tray_done.connect(count_done)
	for speed in [1, 2]:
		GameState.company["speed"] = speed
		site.apply_game_speed()
		var clock_before := GameState.time_minutes
		var work_before: float = done[0] + st0.progress
		for i in 20:
			await get_tree().physics_frame
		gains.append(GameState.time_minutes - clock_before)
		work.append(done[0] + st0.progress - work_before)
	p.tray_done.disconnect(count_done)
	check(gains[1] > gains[0] * 1.6 and gains[1] < gains[0] * 2.4, "con ×2 el reloj de la finca avanza el doble que con ×1 (%.2f y %.2f min)" % [gains[0], gains[1]])
	check(work[0] > 0.0 and work[1] > work[0] * 1.6 and work[1] < work[0] * 2.4, "con ×2 la estación con operario trabaja el doble que con ×1 (%.3f y %.3f)" % [work[0], work[1]])
	GameState.company["speed"] = 3
	var saved := JSON.parse_string(JSON.stringify(GameState.company_save_dict())) as Dictionary
	GameState.company["speed"] = 1
	GameState._read_company(saved)
	check(int(GameState.company.get("speed", 0)) == 3, "la velocidad ×3 se guarda y vuelve al cargar")
	GameState.company["speed"] = 1
	await _close(site)
	# El resumen después de dejarle el día al jefe, con las ocho líneas, en la Steam Deck: un día delegado por cada idioma
	# y tamaño de letra (ronda 3: antes se delegaba una vez en español y solo se cambiaba el idioma).
	site = await _open_finca()
	p = GameState.plant
	p.stage = 4
	for li in p.lines.size():
		p.open_line(li)
	_staff_all(p)
	p.manager = true
	site._on_plant_changed()
	GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
	for i in 3:
		await get_tree().process_frame
	var summary: DaySummary = site.menus["summary"]
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	# La libreta del día delegado: sin días anotados, cada casilla nueva paga el mínimo al 60 % (ronda 3: la prueba de
	# antes no calculaba el monto esperado).
	GameState.history.clear()
	var expected_reward := snappedf(snappedf(GameState.plant_balance.notebook_min, 1.0) * GameState.plant_balance.delegate_share, 1.0)
	var notebook_before := float(GameState.lifetime.get("notebook", 0))
	var cut: Array[String] = []
	var english_ok := true
	var first := true
	for loc in ["es", "en"]:
		TranslationServer.set_locale(loc)
		for scale in [1.2, 1.4]:
			root.content_scale_factor = scale
			await get_tree().process_frame
			summary._on_delegate()
			for i in 8:
				await get_tree().process_frame
			if first:
				first = false
				var notebook_new := float(GameState.lifetime.get("notebook", 0)) - notebook_before
				var paid := float(GameState.stats.get("notebook_rewards", 0.0))
				check(notebook_new > 0 and is_equal_approx(paid, expected_reward * notebook_new),
					"el día delegado paga cada casilla nueva al 60 %% (%s por %d casillas; %s cada una)" % [GameState.format_money(paid), int(notebook_new), GameState.format_money(expected_reward)])
			if loc == "en":
				# Todo en inglés: el aviso del día delegado y los resultados (no quedan en español de la vez anterior).
				english_ok = english_ok and summary._message.text.begins_with("The plant manager") and not summary._body.text.contains("Línea")
			var panel := summary._column.get_parent() as Control
			if not root.get_visible_rect().grow(1.0).encloses(panel.get_global_rect()):
				cut.append("%s %d %% %s" % [loc, roundi(scale * 100), panel.get_global_rect()])
	check(cut.is_empty() and summary._message.text != "" and english_ok,
		"después de dejarle el día al jefe, el resumen cabe en la Steam Deck al 120 y 140 %% en los dos idiomas %s" % [cut])
	TranslationServer.set_locale("es")
	# Con teclado: Av Pág desplaza los resultados cuando no entran.
	summary._body_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	summary._body_scroll.custom_minimum_size.y = 120.0
	for i in 3:
		await get_tree().process_frame
	summary._body_scroll.scroll_vertical = 0
	summary._input(_key_event(KEY_PAGEDOWN))
	await get_tree().process_frame
	check(summary._body_scroll.scroll_vertical > 0, "con teclado, Av Pág desplaza los resultados del resumen (%d)" % summary._body_scroll.scroll_vertical)
	root.size = old_size
	root.content_scale_factor = old_scale
	summary.close()
	get_tree().paused = false
	await _close(site)
	# El aviso de la vista desde arriba sale enseguida, aunque haya otro aviso en pantalla; al volver se quita solo él
	# y los demás siguen en su fila (ronda 3: B y B borraba todos los avisos).
	site = await _open_finca()
	var hud := site.hud
	var hint := tr("TOP_VIEW_HINT")
	hud.clear_toasts()
	hud.show_toast("aviso A", 8.0)
	hud.show_toast("aviso B", 8.0)
	site.toggle_top_view()
	check(str(hud._toast_current.get("text", "")) == hint, "el aviso de la vista desde arriba no espera detrás de otros")
	site.toggle_top_view()
	var texts := func() -> Array:
		var all := [str(hud._toast_current.get("text", ""))]
		for t: Dictionary in hud._toast_queue:
			all.append(str(t.text))
		return all
	var after: Array = texts.call()
	check(not after.has(hint) and after.has("aviso A") and after.has("aviso B") and str(hud._toast_current.get("text", "")) == "aviso A",
		"al volver de la vista desde arriba se quita solo su aviso y los demás siguen (%s)" % [after])
	# Con un aviso importante en pantalla, el de cómo volver sale justo después (no se pierde).
	hud.clear_toasts()
	hud.show_toast("importante", 5.0, true)
	site.toggle_top_view()
	var waiting: Array = texts.call()
	check(str(hud._toast_current.get("text", "")) == "importante" and waiting.size() > 1 and waiting[1] == hint,
		"con un aviso importante en pantalla, el de la vista desde arriba espera primero en la fila (%s)" % [waiting])
	site.toggle_top_view()
	check(not texts.call().has(hint) and str(hud._toast_current.get("text", "")) == "importante", "y al volver se quita de la fila")
	hud.clear_toasts()
	await _close(site)
	# Al cargar, el cuarto frío lleno con la investigación de frío no pierde cajas (la investigación se lee después de
	# las líneas: el tope de antes dejaba afuera las cajas de más).
	var c := _plant()
	c.stage = 4
	c.research["cold"] = GameState.plant_balance.research_max
	var full := c.cold_capacity(0)
	for i in full:
		c.lines[0].cold.append({"base": 30.0, "fresh": 90.0, "grade": 0})
	var c2 := Plant.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())) as Dictionary, GameState.plant_balance, GameState.lines_data)
	var without_research := full - GameState.plant_balance.cold_research_capacity * GameState.plant_balance.research_max
	check(c2.lines[0].cold.size() == full and full > without_research,
		"el cuarto frío lleno con la investigación de frío vuelve con sus %d cajas (%d; sin investigar caben %d)" % [full, c2.lines[0].cold.size(), without_research])
	var truck := tr("PLANT_TRUCK_LEFT") % [1, "$6.00"]
	check(not truck.contains("1 cajas"), "el aviso del camión no dice \"1 cajas\" (%s)" % truck)
