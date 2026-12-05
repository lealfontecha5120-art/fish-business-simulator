extends Node
## Pruebas de la Fase 15 (la mayor empresa de pescado de Noruega): las etapas 5 y 6, la flota con su cuota, las
## jaulas del fiordo, las rutas de exportación, las temporadas de la planta, los socios (vender la empresa), el
## final y su escena, las partidas versión 4 y la escena con el muelle, la exportadora y sus menús.

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	print("== Pruebas de la Fase 15 ==")
	_test_stages_5_and_6()
	_test_fleet_and_cages()
	_test_export_routes()
	_test_plant_seasons()
	_test_partners()
	_test_final()
	_test_save_v4()
	await _test_scene()
	await _test_sell_and_ending_menus()
	await _test_menus_fit()
	await _test_art_and_sound()
	_test_one_box_texts()
	_test_old_plant_saves()
	await _test_review_round1()
	await _test_review_round2()


func _plant() -> Plant:
	return Plant.create(GameState.plant_balance, GameState.lines_data)


## Una planta con las ocho líneas abiertas en la etapa que se pida.
func _big_plant(stage: int) -> Plant:
	var p := _plant()
	p.stage = 4
	for li in p.lines.size():
		p.open_line(li)
	p.stage = stage
	return p


func _box(li: int, base := 10.0, fresh := 100.0) -> Dictionary:
	return {"base": base, "fresh": fresh, "line": li}


func _sell_one(p: Plant, li: int, fresh := 100.0) -> float:
	var boxes: Array[Dictionary] = [_box(li, 10.0, fresh)]
	return p._sell(boxes)


func _test_stages_5_and_6() -> void:
	print("-- Fase 15: la flota y la exportadora")
	var bal := GameState.plant_balance
	check(bal.stage_prices.size() == 6 and bal.stage_prices[3] < bal.stage_prices[4] and bal.stage_prices[4] < bal.stage_prices[5],
		"hay seis etapas y la flota y la exportadora cuestan más que el complejo")
	var p := _big_plant(3)
	p.lines[7].open = false
	p.lines[6].open = false
	check(p.next_stage() == 4, "con líneas cerradas, la etapa siguiente es la de esas líneas (el complejo)")
	p = _big_plant(4)
	check(p.next_stage() == 5 and p.buy_stage() and p.stage == 5 and p.next_stage() == 6 and p.buy_stage() and p.stage == 6,
		"con las ocho líneas abiertas siguen la flota (5) y la exportadora (6)")
	check(p.next_stage() == -1 and not p.buy_stage(), "después de la exportadora no hay más etapas")
	var q := _plant()
	check(q.next_stage() == -1, "en el galpón, sin abrir la línea 2, no se ofrece ninguna etapa")
	for key in ["STAGE_FLOTA", "STAGE_EXPORT", "STAGE_TEXT_5", "STAGE_TEXT_6"]:
		for lang in ["es", "en"]:
			TranslationServer.set_locale(lang)
			if tr(key) == key:
				check(false, "falta el texto %s (%s)" % [key, lang])
	TranslationServer.set_locale("es")
	check(FincaBuilder.stage_name(5, true) == "la flota y la acuicultura" and FincaBuilder.stage_name(6) == "La exportadora",
		"los nombres de las etapas nuevas")


func _test_fleet_and_cages() -> void:
	print("-- Fase 15: barcos y jaulas")
	var bal := GameState.plant_balance
	var p := _big_plant(4)
	check(p.company_problem("boat") == "PLANT_NEEDS_STAGE_5" and p.company_problem("cage") == "PLANT_NEEDS_STAGE_5",
		"los barcos y las jaulas piden la flota y la acuicultura")
	p.stage = 5
	var first := p.company_cost("boat")
	check(p.company_problem("boat") == "" and p.apply_company("boat") and p.boats == 1 and p.company_cost("boat") > first,
		"comprar un barco suma uno y el siguiente cuesta más")
	# La cuota: las cajas de las líneas de pesca pagan más hasta la cuota de cada línea por día (sin el pedido del día,
	# que también sube el precio).
	p.start_day(60)
	p.contract = {}
	var caballa := p.line_index("caballa")
	var salmon := p.line_index("salmon")
	var with_boat := _sell_one(p, caballa)
	check(is_equal_approx(with_boat, 10.0 * (1.0 + bal.boat_bonus)) and int(p.today_quota[caballa]) == 1,
		"una caja de caballa con un barco paga +%d %% y cuenta para la cuota" % roundi(bal.boat_bonus * 100.0))
	check(is_equal_approx(_sell_one(p, salmon), 10.0), "el salmón (de cría) no lleva el premio de la flota")
	p.today_quota[caballa] = bal.boat_quota
	check(is_equal_approx(_sell_one(p, caballa), 10.0), "pasada la cuota, la caja se vende al precio de siempre (la cuota es blanda)")
	p.start_day(61)
	check(p.today_quota.is_empty(), "la cuota vuelve a empezar cada día")
	for i in bal.boat_max:
		p.apply_company("boat")
	check(p.boats == bal.boat_max and p.company_problem("boat") == "BOARD_MAXED", "hasta %d barcos" % bal.boat_max)
	# Las jaulas: la trucha y el salmón valen más y la subasta no les baja el precio.
	var trucha := p.line_index("trucha")
	p.market[trucha] = 0.9
	p.market[salmon] = 1.1
	var before := p.box_base(trucha, {"grade": 0})
	p.apply_company("cage")
	check(is_equal_approx(p.market_mult(trucha), 1.0) and is_equal_approx(p.market_mult(salmon), 1.1)
		and is_equal_approx(p.box_base(trucha, {"grade": 0}), before / 0.9 * (1.0 + bal.cage_bonus)),
		"con una jaula, la trucha vale +%d %% y la subasta ya no le baja el precio" % roundi(bal.cage_bonus * 100.0))
	check(is_equal_approx(p.farm_mult(caballa), 1.0), "las jaulas no cambian las líneas de pesca")


func _test_export_routes() -> void:
	print("-- Fase 15: las rutas de exportación")
	var bal := GameState.plant_balance
	var p := _big_plant(5)
	check(p.company_problem("route:japan") == "PLANT_NEEDS_STAGE_6" and p.company_problem("route:nada") == "PLANT_LINE_CLOSED",
		"las rutas piden la exportadora (y una ruta que no existe no se compra)")
	p.stage = 6
	check(p.company_problem("ship:japan") == "PLANT_ROUTE_FIRST", "un barco de carga pide su ruta abierta")
	var c1 := p.company_cost("route:japan")
	check(p.apply_company("route:japan") and p.routes.has("japan") and p.company_problem("route:japan") == "PLANT_ROUTE_OPEN"
		and p.company_cost("route:spain") > c1, "abrir una ruta la deja abierta y la siguiente cuesta más")
	p.start_day(62)
	p.contract = {}
	var salmon := p.line_index("salmon")
	check(is_equal_approx(_sell_one(p, salmon, 95.0), 16.0) and int(p.today_export["japan"]) == 1 and is_equal_approx(p.today_exported_sales, 16.0),
		"Japón paga ×1,6 el salmón muy fresco y lo cuenta como exportado")
	check(is_equal_approx(_sell_one(p, salmon, 80.0), 10.0), "el salmón con frescura menor de 90 no va a Japón")
	p.today_export["japan"] = p.route_capacity("japan")
	check(is_equal_approx(_sell_one(p, salmon, 99.0), 10.0), "con la ruta llena del día, la caja se vende al precio de siempre")
	var cap := p.route_capacity("japan")
	check(p.apply_company("ship:japan") and p.route_capacity("japan") == cap + bal.ship_capacity,
		"cada barco de carga suma %d cajas por día a su ruta" % bal.ship_capacity)
	p.lines[p.line_index("cangrejo_real")].open = false
	check(p.company_problem("route:usa") == "PLANT_LINE_CLOSED", "la ruta de una línea cerrada no se compra")


func _test_plant_seasons() -> void:
	print("-- Fase 15: las temporadas de la planta")
	var plant_seasons := GameState.seasons.filter(func(s: SeasonData) -> bool: return s.region == "plant")
	check(plant_seasons.size() == 5, "hay cinco temporadas de la planta (%d)" % plant_seasons.size())
	# Nunca dos el mismo día, y en cada ciclo hay de todo.
	var overlap := false
	var seen := {}
	for d in range(1, 57):
		var on := plant_seasons.filter(func(s: SeasonData) -> bool: return s.is_active_on(d))
		overlap = overlap or on.size() > 1
		for s: SeasonData in on:
			seen[s.id] = true
	check(not overlap and seen.size() == 5, "no se pisan y cada una sale en cada ciclo de 56 días")
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	GameState.day = 61
	var midnight := GameState.active_season()
	var street_season := GameState.active_season(61, "norway")
	check(midnight != null and midnight.id == "plant_sol_medianoche" and (street_season == null or street_season != midnight),
		"en la finca, la temporada de hoy es la de la planta (sol de medianoche el día 61)")
	GameState.start_day()
	var p := GameState.plant
	check(float(p.season.get("trucks", 1.0)) > 1.0 and p.truck_trip_seconds() < GameState.plant_balance.truck_trip_seconds / p.truck_speed(),
		"con el sol de medianoche los camiones van y vuelven más rápido")
	GameState.end_day()
	GameState.day = 73
	GameState.start_day()
	var bacalao := p.line_index("bacalao")
	check(str(p.season.get("id", "")) == "plant_skrei" and is_equal_approx(p.season_line_mult(bacalao), 1.3)
		and is_equal_approx(p.season_line_mult(p.line_index("caballa")), 1.0), "en la temporada del skrei el bacalao paga ×1,3 y lo demás igual")
	p.lines[bacalao].open = true
	check(is_equal_approx(_sell_one(p, bacalao), 13.0), "la venta del bacalao lleva la temporada")
	var summary := GameState.plant_day_summary()
	check(str(summary.get("season", "")) == "plant_skrei", "el resumen de la noche dice la temporada")
	GameState.end_day()
	# En la noche polar no sale el sol: la barra dice "Despejado" en vez de "Soleado" (en la calle, igual que siempre).
	GameState.day = 89
	GameState.weather = GameState.Weather.SUNNY
	check(GameState.polar_night_now() and GameState.get_weather_name() == tr("WEATHER_POLAR_CLEAR")
		and GameState.get_weather_name(GameState.Weather.SUNNY) == tr("WEATHER_SUNNY"), "en la noche polar un día sin nubes se lee \"Despejado\"")
	GameState.new_game()
	GameState.day = 89
	GameState.weather = GameState.Weather.SUNNY
	check(not GameState.polar_night_now() and GameState.get_weather_name() == tr("WEATHER_SUNNY"), "en la calle el mismo día sigue \"Soleado\"")
	GameState.new_game()


func _test_partners() -> void:
	print("-- Fase 15: vender la empresa")
	var bal := GameState.plant_balance
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	check(GameState.sell_company_problem() == "PLANT_NEEDS_STAGE_4", "antes del complejo no se puede vender la empresa")
	var p := GameState.plant
	p.stage = 4
	for li in p.lines.size():
		p.open_line(li)
	GameState.start_day()
	check(GameState.sell_company_problem() == "SELL_COMPANY_AT_NIGHT", "de día no se vende (se vende en el resumen de la noche)")
	GameState.end_day()
	GameState.lifetime["company_earned"] = bal.partner_divisor * 100.0
	check(GameState.partners_if_sold() == 10 + bal.partner_first_gift, "con 100 veces el divisor ganado: 10 socios y %d de regalo la primera vez" % bal.partner_first_gift)
	p._note("caballa:2")
	GameState.money = 5.0e6
	var before_achievements := GameState.achievements_unlocked.size()
	var got := GameState.sell_company()
	var np := GameState.plant
	check(got == 12 and np != p and np.stage == 1 and np.open_lines() == 1 and np.partners == 12 and np.notebook.has("caballa:2")
		and is_equal_approx(GameState.money, bal.restart_money) and int(GameState.lifetime.get("company_sold", 0)) == 1,
		"vender deja la finca de cero con 12 socios, la libreta y %s" % GameState.format_money(bal.restart_money))
	check(GameState.achievements_unlocked.has("partners") and GameState.achievements_unlocked.size() > before_achievements,
		"la primera venta da el logro \"Socios\"")
	check(is_equal_approx(np.price_mult(), 1.0 + bal.partner_bonus * 12), "cada socio suma +2 % al precio de cada caja")
	# Los premios (misiones y libreta) salen de los días de la empresa de ahora, no de la vendida (lo mostró el robot).
	for i in 3:
		GameState.history.append({"day": GameState.day - 3 + i, "place": GameState.PLANT_ID, "sales": 5.0e6})
	var m: GoalData = GameState.missions.filter(func(g: GoalData) -> bool: return g.id == "plant_crew")[0]
	check(is_zero_approx(GameState.recent_plant_sales(3)) and is_equal_approx(GameState.mission_reward(m), maxf(m.reward, bal.mission_reward_min)),
		"después de vender, los premios no salen de los días de la empresa vieja")
	GameState.history.append({"day": GameState.day + 1, "place": GameState.PLANT_ID, "sales": 1000.0})
	check(is_equal_approx(GameState.recent_plant_sales(3), 1000.0), "los días de la empresa nueva sí cuentan")
	# Para tener el doble hay que ganar cuatro veces más; los que ya tiene no se pierden.
	np.stage = 4
	GameState.lifetime["company_earned"] = bal.partner_divisor * 400.0
	check(GameState.partners_if_sold() == 20, "con cuatro veces más ganado, el doble de socios (sin regalo la segunda vez)")
	GameState.lifetime["company_earned"] = bal.partner_divisor * 4.0
	check(GameState.partners_if_sold() == 12, "nunca menos socios de los que ya tiene")
	GameState.new_game()


func _test_final() -> void:
	print("-- Fase 15: el final")
	var bal := GameState.plant_balance
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	var p := GameState.plant
	p.stage = 4
	for li in p.lines.size():
		p.open_line(li)
	p.stage = 5
	GameState.start_day()
	GameState.earn(bal.final_day_profit + 1000.0, "plant_sales")
	GameState.end_day()
	check(not bool(GameState.company.get("final", false)), "sin la exportadora, un gran día no es el final")
	p.stage = 6
	for r: Dictionary in Plant.ROUTES:  # Fase 19 (P-12): el final pide también las tres rutas
		p.routes[str(r.id)] = 0
	GameState.start_day()
	GameState.earn(bal.final_day_profit + 1000.0, "plant_sales")
	GameState.end_day()
	check(bool(GameState.company.get("final", false)) and bool(GameState.company.get("final_pending", false))
		and GameState.missions_done.has("plant_final") and GameState.achievements_unlocked.has("final"),
		"con la exportadora y un día de %s llega el final (misión y logro)" % GameState.format_money(bal.final_day_profit))
	GameState.company["final_pending"] = false
	GameState.start_day()
	GameState.earn(bal.final_day_profit * 2.0, "plant_sales")
	GameState.end_day()
	check(not bool(GameState.company.get("final_pending", false)), "el final sale una sola vez; después se sigue jugando")
	GameState.new_game()


func _test_save_v4() -> void:
	print("-- Fase 15: partidas versión 4")
	check(GameState.SAVE_VERSION == 4, "el formato de las partidas es la versión 4")
	var p := _big_plant(6)
	p.apply_company("boat")
	p.apply_company("boat")
	p.apply_company("cage")
	p.apply_company("route:spain")
	p.apply_company("ship:spain")
	p.partners = 7
	p.season = {"id": "plant_gamba", "lines": {"gamba": 1.3}, "trucks": 1.0}
	p.today_quota = {0: 25, 2: 7}
	p.today_export = {"spain": 9}
	var data := JSON.parse_string(JSON.stringify(p.to_dict())) as Dictionary
	var q := Plant.from_dict(data, GameState.plant_balance, GameState.lines_data)
	check(q.stage == 6 and q.boats == 2 and q.cages == 1 and int(q.routes.get("spain", -1)) == 1 and q.partners == 7
		and is_equal_approx(q.season_line_mult(q.line_index("gamba")), 1.3) and int(q.today_quota.get(2, 0)) == 7
		and int(q.today_export.get("spain", 0)) == 9, "la flota, las jaulas, las rutas, los socios, la temporada y la cuota de hoy vuelven igual")
	# Una planta de la Fase 14 (versión 3) carga sin flota ni socios.
	var v3 := {"lines": [{"id": "caballa", "open": true}], "stage": 4, "manager": true}
	var old := Plant.from_dict(v3, GameState.plant_balance, GameState.lines_data)
	check(old.stage == 4 and old.boats == 0 and old.cages == 0 and old.routes.is_empty() and old.partners == 0 and old.season.is_empty(),
		"una planta de la Fase 14 carga igual, sin flota ni socios")
	# Datos imposibles.
	var bad := {"stage": 4, "boats": 99, "cages": -3, "routes": {"japan": 50, "luna": 3}, "partners": "muchos",
		"season": {"id": 5, "lines": {"caballa": 99.0, "nada": 2.0}, "trucks": NAN}, "today_quota": {"x": 3, "1": 1.0e9},
		"today_export": "lleno"}
	var r := Plant.from_dict(bad, GameState.plant_balance, GameState.lines_data)
	check(r.boats == 0 and r.cages == 0 and r.routes.is_empty() and r.partners == 0 and r.season_line_mult(0) <= 3.0
		and r.season_trucks() == 1.0 and int(r.today_quota.get(1, 0)) <= GameState.plant_balance.boat_quota and r.today_export.is_empty(),
		"datos dañados o imposibles cargan una planta válida (sin flota antes de su etapa, rutas que no existen, números locos)")
	# La empresa: el final y las ventas se guardan; una partida de la Fase 14 no los tiene.
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	GameState.company["final"] = true
	GameState.company["sold_times"] = 2
	var saved := JSON.parse_string(JSON.stringify(GameState.company_save_dict())) as Dictionary
	GameState.company = {}
	GameState._read_company(saved)
	check(bool(GameState.company.get("final", false)) and not bool(GameState.company.get("final_pending", false))
		and int(GameState.company.get("sold_times", 0)) == 2, "el final y las ventas de la empresa vuelven al cargar")
	GameState._read_company({"shops": {}, "moved_day": 1, "plant": {}})
	check(not bool(GameState.company.get("final", false)) and int(GameState.company.get("sold_times", 0)) == 0,
		"una empresa de la Fase 14 carga sin final ni ventas")
	var migrated := SaveGame.migrate({"version": 3, "act": 2, "company": {}})
	check(int(migrated.get("version", 0)) == 4, "una partida versión 3 pasa a la 4")
	GameState.new_game()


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


func _test_scene() -> void:
	print("-- Fase 15: el muelle y la exportadora en la finca")
	var site := await _open_finca()
	check(site.stage_buildings.has(5) and site.stage_buildings.has(6) and (site.stage_gates[5] as PlantSpot).visible
		and (site.stage_gates[6] as PlantSpot).visible and site.fleet_spots.all(func(s: PlantSpot) -> bool: return not s.visible),
		"el muelle y la exportadora están, cerrados con su portón, y sus letreros no se usan todavía")
	var r: Rect2 = FincaBuilder.BOUNDS
	check(r.has_point(Vector2(-17, -50)) and r.has_point(Vector2(27, -32)), "el muelle y la exportadora quedan dentro del borde de la finca")
	var p := GameState.plant
	p.stage = 4
	for li in p.lines.size():
		p.open_line(li)
	p.stage = 6
	p.boats = 3
	p.cages = 2
	p.routes = {"japan": 0}
	site._on_plant_changed()
	await get_tree().process_frame
	var boats := site.fleet_root.find_children("Boat*", "Node3D", false, false).size()
	var cages := site.fleet_root.find_children("Cage*", "Node3D", false, false).size()
	check(boats == 3 and cages == 2 and site.fleet_root.has_node("CargoShip") and not (site.stage_gates[5] as PlantSpot).visible
		and site.fleet_spots.all(func(s: PlantSpot) -> bool: return s.visible),
		"con lo comprado se ven los barcos (%d), las jaulas (%d) y el barco de carga, y los letreros abren la oficina" % [boats, cages])
	site.fleet_spots[0].interact(site.player)
	await get_tree().process_frame
	check(site.menus["office"].visible, "el letrero del muelle abre la oficina")
	site.menus["office"].close()
	get_tree().paused = false
	# El objetivo de las etapas 5 y 6 no dice que abren líneas (no traen líneas nuevas).
	var obj5 := tr("OBJ_PLANT_STAGE_NEXT") % [FincaBuilder.stage_name(5, true), "$1"]
	check(obj5.contains(FincaBuilder.stage_name(5, true)) and not obj5.contains("línea") and tr("OBJ_PLANT_STAGE").contains("línea"),
		"el objetivo de la flota no dice que abre líneas (%s)" % obj5)
	await _close(site)


func _test_sell_and_ending_menus() -> void:
	print("-- Fase 15: vender la empresa y el final, desde el resumen")
	var site := await _open_finca()
	var p := GameState.plant
	p.stage = 4
	for li in p.lines.size():
		p.open_line(li)
	site._on_plant_changed()
	GameState.lifetime["company_earned"] = GameState.plant_balance.partner_divisor * 25.0
	GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
	for i in 3:
		await get_tree().process_frame
	var summary: DaySummary = site.menus["summary"]
	var sell_button := summary.find_child("SellCompany", true, false) as Button
	check(summary.visible and sell_button != null and sell_button.visible and sell_button.text.contains("%d" % GameState.partners_if_sold()),
		"con el complejo, el resumen de la noche ofrece vender la empresa (%s)" % (sell_button.text if sell_button else "no está"))
	sell_button.pressed.emit()
	await get_tree().process_frame
	var menu: SellCompanyMenu = site.menus["sell"]
	var sell := menu.find_child("Sell", true, false) as Button
	check(menu.visible and menu._first_focus == menu.find_child("Back", true, false) and menu.focus_delay >= 0.5,
		"la ventana de vender abre con el foco en Volver y una pausa corta")
	sell.pressed.emit()
	await get_tree().process_frame
	check(GameState.plant == p and menu._armed and menu._message.text == tr("SELL_CONFIRM"), "el primer clic en Vender solo pregunta")
	# Revisión ronda 1: un doble clic (o A-A, Enter-Enter) no vende: el botón queda apagado un momento.
	menu._on_sell()
	await get_tree().process_frame
	check(GameState.plant == p and sell.disabled, "un doble clic en Vender no vende la empresa (el botón se apaga un momento)")
	await get_tree().create_timer(GameMenu.CONFIRM_DELAY + 0.2, true, false, true).timeout
	check(not sell.disabled, "y después de la pausa se puede confirmar")
	sell.pressed.emit()
	await get_tree().process_frame
	check(GameState.plant != p and GameState.plant.partners == 5 + GameState.plant_balance.partner_first_gift and not menu.visible
		and summary._tomorrow.text.contains(tr("SUMMARY_SOLD") % [GameState.plant.partners, roundi(GameState.plant_balance.partner_bonus * 100.0 * GameState.plant.partners)]),
		"el segundo vende y el plan de mañana dice que se empieza de nuevo con los socios")
	check(not site.is_current_location(), "al día siguiente la finca se vuelve a armar con la planta nueva")
	summary.close()
	get_tree().paused = false
	# Revisión ronda 1: la finca del día siguiente se arma de verdad con la planta nueva (una línea, sin flota).
	site.queue_free()
	await get_tree().process_frame
	GameState.advance_day(GameState.PLANT_CHOICE)
	var next_site: PlantSite = load(GameState.PLANT_SCENE).instantiate()
	next_site.change_scene_on_zone_change = false
	next_site.autosave = false
	add_child(next_site)
	for i in 3:
		await get_tree().process_frame
	var boats_after: int = next_site.fleet_root.get_child_count() if next_site.fleet_root else -1
	check(next_site.is_current_location() and next_site.line_views[0].board.visible and not next_site.line_views[1].board.visible
		and boats_after == 0 and GameState.plant.partners > 0 and GameState.day_running,
		"la finca del día siguiente se arma con la planta nueva: una línea abierta, sin barcos y con los socios (%d barcos)" % boats_after)
	await _close(next_site)
	# El final: el resumen de esa noche muestra la escena una sola vez.
	site = await _open_finca()
	GameState.company["final"] = true
	GameState.company["final_pending"] = true
	GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
	for i in 4:
		await get_tree().process_frame
	var ending: EndingMenu = site.menus["ending"]
	# Fase 21 (P-34): los días van en la tabla del final, no en el texto.
	var stat_texts := ending._stats.get_children().map(func(l: Label) -> String: return l.text)
	check(ending.visible and stat_texts.has(str(GameState.day)), "la noche del final sale la escena de cierre, con los días en su tabla (%s)" % [stat_texts])
	ending.close()
	check(not bool(GameState.company.get("final_pending", true)), "al cerrarla no vuelve a salir (se sigue jugando)")
	site.menus["summary"].close()
	get_tree().paused = false
	await _close(site)


func _test_menus_fit() -> void:
	print("-- Fase 15: los menús nuevos caben en la Steam Deck")
	var site := await _open_finca()
	var p := GameState.plant
	p.stage = 4
	for li in p.lines.size():
		p.open_line(li)
	p.stage = 6
	p.apply_company("boat")
	p.apply_company("route:japan")
	p.partners = 14
	site._on_plant_changed()
	GameState.money = 1.0e9
	GameState.company["final"] = false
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
			site.open_stage(6)
			await _expect_fits(site.menus["stage"], "etapa " + what, cut)
			site.open_menu("sell")
			(site.menus["sell"] as SellCompanyMenu)._armed = true
			(site.menus["sell"] as SellCompanyMenu).refresh()
			await _expect_fits(site.menus["sell"], "vender " + what, cut)
			site.open_menu("ending")
			await _expect_fits(site.menus["ending"], "final " + what, cut)
	TranslationServer.set_locale("es")
	root.size = old_size
	root.content_scale_factor = old_scale
	check(cut.is_empty(), "la oficina con la flota, la exportadora, vender la empresa y el final caben al 120 y 140 %% %s" % [cut])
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


## El arte y el sonido de la planta: los sonidos hechos en el proyecto se cargan; cada línea tiene su zumbido, el
## sonido de su máquina, la banda que avanza (solo abierta), el vapor en los cocedores y el ahumadero y la hoja de la
## sierra que gira; un día delegado no hace sonar la máquina cien veces.
func _test_art_and_sound() -> void:
	print("-- Fase 15: arte y sonido de la planta")
	var missing: Array[String] = []
	for path in ["res://audio/ambience/plant_belt.ogg", "res://audio/sfx/steam.ogg", "res://audio/sfx/saw.ogg",
			"res://audio/sfx/can_seal.ogg", "res://audio/sfx/ship_horn.ogg"]:
		if not ResourceLoader.exists(path) or load(path) == null:
			missing.append(path)
	check(missing.is_empty(), "los sonidos de la planta (hechos en el proyecto) están y se cargan %s" % [missing])
	var site := await _open_finca()
	var p := GameState.plant
	var v0: PlantLineView = site.line_views[0]
	var v4: PlantLineView = site.line_views[4]
	var v5: PlantLineView = site.line_views[5]
	var v3: PlantLineView = site.line_views[3]
	# La banda la mueve la línea en cada cuadro (revisión ronda 1: con TIME corría en pausa y no seguía la velocidad).
	var v1: PlantLineView = site.line_views[1]
	var moved: Array[float] = []
	for speed in [1, 2]:
		GameState.company["speed"] = speed
		site.apply_game_speed()
		var b0 := v0.belt_offset
		var start := Time.get_ticks_usec()
		var frames := 0
		while frames < 20:
			await get_tree().process_frame
			frames += 1
		var elapsed := (Time.get_ticks_usec() - start) / 1.0e6
		moved.append((v0.belt_offset - b0) / maxf(elapsed, 0.001))
	GameState.company["speed"] = 1
	site.apply_game_speed()
	var shader_offset := float((v0._belt_top.material_override as ShaderMaterial).get_shader_parameter("offset"))
	var closed_before := v1.belt_offset
	get_tree().paused = true
	var paused_before := v0.belt_offset
	for i in 5:
		await get_tree().process_frame
	var paused_after := v0.belt_offset
	get_tree().paused = false
	check(moved[0] > 0.0 and moved[1] > moved[0] * 1.5 and is_equal_approx(shader_offset, v0.belt_offset) and is_zero_approx(closed_before),
		"la banda de la línea abierta avanza (más rápido con ×2: %.2f y %.2f m/s) y la de la cerrada no" % [moved[0], moved[1]])
	check(is_equal_approx(paused_before, paused_after), "en pausa la banda se detiene")
	check(v0._hum != null and v0._machine_audio != null and v0._machine_audio.stream != null
		and v0._machine_audio.stream.resource_path.ends_with("can_seal.ogg"), "la enlatadora suena a lata que se cierra")
	check(v3._steam != null and v5._blade != null and v4._blade != null and v0._steam == null,
		"el ahumadero echa vapor y la sierra y la fileteadora tienen su hoja")
	v0._last_machine_fx = 0
	v0.on_machine_done()
	var first := v0._last_machine_fx
	v0.on_machine_done()
	check(first > 0 and v0._last_machine_fx == first, "la máquina no suena dos veces seguidas en un instante (un día delegado no la satura)")
	get_tree().paused = true
	v0._last_machine_fx = 0
	v0.on_machine_done()
	get_tree().paused = false
	check(v0._last_machine_fx == 0, "en pausa (un día delegado con el resumen abierto) la máquina no suena: no se juntan para después")
	# La noche polar: menos luz y la aurora sobre el fiordo; otro día, todo como siempre.
	var sun := site.get_tree().get_first_node_in_group("sun") as DirectionalLight3D
	var energy := sun.light_energy
	var we := site.get_tree().get_first_node_in_group("world_environment") as WorldEnvironment
	var scene_env := we.environment
	var fog_before := [scene_env.fog_light_energy, scene_env.fog_light_color, scene_env.background_energy_multiplier, scene_env.ambient_light_energy]
	p.season = GameState.plant_season_effects(89)
	site._apply_season_look()
	var env := we.environment
	var polar_ok := site.aurora != null and site.aurora.visible and sun.light_energy < energy and env.fog_light_energy < float(fog_before[0]) * 0.5 \
		and env.background_energy_multiplier < float(fog_before[2]) * 0.5 and env.ambient_light_energy < float(fog_before[3])
	p.season = {}
	site._apply_season_look()
	check(str(GameState.plant_season_effects(89).get("id", "")) == "plant_noche_polar" and polar_ok and not site.aurora.visible
		and is_equal_approx(sun.light_energy, energy), "en la noche polar baja la luz y sale la aurora; después vuelve todo")
	check(is_equal_approx(env.fog_light_energy, float(fog_before[0])) and env.fog_light_color.is_equal_approx(fog_before[1] as Color)
		and is_equal_approx(env.background_energy_multiplier, float(fog_before[2])) and is_equal_approx(env.ambient_light_energy, float(fog_before[3]))
		and is_equal_approx(scene_env.fog_light_energy, float(fog_before[0])),
		"el cielo, la neblina y la luz ambiente vuelven al pasar la noche polar (y el ambiente de la escena no se oscurece: es una copia)")
	await _close(site)


## Las capturas de la Fase 15 mostraron "Exportado hoy: 1 cajas"; el tablero de cada línea decía igual "Hoy: 1 cajas".
## Con una sola caja, ningún texto de la finca dice "1 cajas" ni "1 boxes".
func _test_one_box_texts() -> void:
	print("-- Fase 15: textos con una sola caja")
	var bad: Array[String] = []
	for loc in ["es", "en"]:
		TranslationServer.set_locale(loc)
		for text in [tr("SUMMARY_EXPORTED") % [1, "$9.00"], tr("BOARD_TODAY") % [1, "$9.00", "$9.00"], tr("PLANT_TRUCK_LEFT") % [1, "$9.00"]]:
			if text.contains("1 cajas") or text.contains("1 boxes"):
				bad.append(text)
	TranslationServer.set_locale("es")
	check(bad.is_empty(), "con una caja no dice \"1 cajas\" %s" % [bad])


## Revisión ronda 1: partidas reales de las Fases 13 (versión 2) y 14 (versión 3), hechas con el código de esas ramas
## (tests/datos/partidas_fase13 y partidas_fase14): cargan en la finca con todo y traen lo ganado por la empresa (de
## ahí salen los socios; antes empezaba en 0 y una empresa grande ofrecía 2 socios).
func _test_old_plant_saves() -> void:
	print("-- Fase 15: partidas reales de las Fases 13 y 14")
	var total := 0
	for folder in ["partidas_fase13", "partidas_fase14"]:
		var dir: String = "res://tests/datos/" + folder
		var files := Array(DirAccess.get_files_at(dir)).filter(func(f: String) -> bool: return f.ends_with(".json"))
		check(files.size() >= 2, "hay partidas de %s para probar (%d)" % [folder, files.size()])
		for f: String in files:
			var raw := JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(f))) as Dictionary
			var sales := 0.0
			for e: Variant in raw.get("history", []):
				if e is Dictionary and str((e as Dictionary).get("place", "")) == GameState.PLANT_ID:
					sales += float((e as Dictionary).get("sales", 0.0))
			var raw_plant: Dictionary = (raw["company"] as Dictionary)["plant"]
			var open_before := (raw_plant["lines"] as Array).filter(func(l: Variant) -> bool: return l is Dictionary and (l as Dictionary).get("open") == true).size()
			GameState.new_game()
			var ok := GameState.from_save_dict(SaveGame.migrate(raw.duplicate(true)))
			ok = ok and GameState.act == 2 and GameState.is_plant() and GameState.day == int(raw["day"]) and is_equal_approx(GameState.money, float(raw["money"]))
			ok = ok and GameState.plant.open_lines() == open_before and GameState.plant.stage == int(raw_plant.get("stage", 1))
			check(ok, "%s/%s carga en la finca con su día, su plata, su etapa y sus %d líneas" % [folder, f, open_before])
			var earned := float(GameState.lifetime.get("company_earned", -1.0))
			check(sales > 0.0 and is_equal_approx(earned, snappedf(sales, 0.01)),
				"%s/%s trae lo ganado por la empresa (lo que pagaron los camiones: %s)" % [folder, f, GameState.format_money(earned)])
			if GameState.plant.stage >= 4:
				var by_profit := int(floor(sqrt(earned / GameState.plant_balance.partner_divisor)))
				check(by_profit > 0 and GameState.partners_if_sold() == by_profit + GameState.plant_balance.partner_first_gift,
					"%s/%s: vender la empresa ofrece los socios de lo que ganó (%d)" % [folder, f, GameState.partners_if_sold()])
			var again := JSON.parse_string(JSON.stringify(GameState.to_save_dict())) as Dictionary
			GameState.new_game()
			var ok2 := GameState.from_save_dict(SaveGame.migrate(again.duplicate(true)))
			ok2 = ok2 and is_equal_approx(float(GameState.lifetime.get("company_earned", -1.0)), earned) and GameState.plant.open_lines() == open_before
			check(ok2 and int(again.get("version", 0)) == GameState.SAVE_VERSION, "%s/%s se guarda en la versión %d y vuelve igual" % [folder, f, GameState.SAVE_VERSION])
			total += 1
	GameState.new_game()
	check(total >= 4, "se probaron %d partidas del segundo acto" % total)


## El nombre del control con el foco después de hasta `frames` cuadros (antes si ya es el que se espera), o "nada".
func _focus_after(frames: int, expected: String) -> String:
	var name := "nada"
	for i in frames:
		await get_tree().process_frame
		var owner := get_viewport().gui_get_focus_owner()
		name = str(owner.name) if owner else "nada"
		if name == expected:
			break
	return name


## Revisión ronda 1 de la Fase 15 (los bajos y las sospechas).
func _test_review_round1() -> void:
	print("-- Fase 15: revisión ronda 1")
	# Los avisos de la mañana de la finca no los borra el aviso general (la bienvenida del primer día) y la temporada de
	# la planta sale en ese aviso.
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	GameState.day = 89
	var site: PlantSite = load(GameState.PLANT_SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	var hud := site.hud
	var toasts: Array[String] = [str(hud._toast_current.get("text", ""))]
	for t: Dictionary in hud._toast_queue:
		toasts.append(str(t.text))
	var joined := "\n".join(toasts)
	check(joined.contains(tr("PLANT_WELCOME")), "la bienvenida del primer día en la finca no la borra el aviso de la mañana")
	check(joined.contains(tr("SEASON_POLAR_NIGHT")), "el aviso de la mañana dice la temporada de la planta (la noche polar)")
	# La oficina: la temporada de hoy, la subasta como se aplica (con jaulas la trucha no baja) y el mejor día con la
	# exportadora.
	var p := GameState.plant
	var office: PlantOfficeMenu = site.menus["office"]
	p.stage = 4
	var trucha := p.line_index("trucha")
	p.market.resize(p.lines.size())
	for li in p.lines.size():
		p.market[li] = 1.0
	p.market[trucha] = 0.9
	p.lines[trucha].open = true
	p.cages = 1
	var today := "\n".join(office._today_lines(p))
	var trucha_name := tr(p.lines[trucha].data.species.name_key)
	check(today.contains(tr("SEASON_POLAR_NIGHT")) and today.contains(trucha_name + " +0 %") and not today.contains(trucha_name + " -10 %"),
		"la oficina dice la temporada y, con jaulas, la trucha sin la baja de la subasta (%s)" % today.replace("\n", " / "))
	p.cages = 0
	# El portón de la etapa que sigue dice qué falta (abrir la línea), no "compre" la misma etapa.
	for li in p.lines.size():
		p.lines[li].open = li < 6
	var gate := site._gate_text(5)
	var stage_menu: PlantStageMenu = site.menus["stage"]
	stage_menu.open_for(5)
	var stage_message := stage_menu._message.text
	stage_menu.close()
	check(gate == tr("PLANT_PROMPT_STAGE_LINES") % [FincaBuilder.stage_name(5), 7] and stage_message == tr("PLANT_PROMPT_STAGE_LINES") % [FincaBuilder.stage_name(5), 7],
		"con líneas del complejo cerradas, el portón y la ventana de la flota dicen que abra la línea 7 (%s / %s)" % [gate, stage_message])
	# El foco después de comprar una ruta o un barco de carga.
	for li in p.lines.size():
		p.lines[li].open = true
	p.stage = 6
	GameState.money = 1.0e9
	office.open()
	for i in 3:
		await get_tree().process_frame
	# Se guarda el nombre: al comprar después, la oficina se rehace y el botón de antes ya no existe.
	office._on_company("route:japan")
	var focus_route := await _focus_after(10, "Company_ship_japan")
	office._on_company("ship:japan")
	var focus_ship := await _focus_after(10, "Company_ship_japan")
	check(focus_route == "Company_ship_japan" and focus_ship == "Company_ship_japan",
		"después de comprar la ruta o su barco, el foco queda en el barco de carga (%s, %s)" % [focus_route, focus_ship])
	# Con teclado, Av Pág baja la oficina larga.
	office._scroll.custom_minimum_size.y = 120.0
	office._scroll.size.y = 120.0
	for i in 3:
		await get_tree().process_frame
	office._scroll.scroll_vertical = 0
	var key := InputEventKey.new()
	key.keycode = KEY_PAGEDOWN
	key.pressed = true
	office._input(key)
	await get_tree().process_frame
	check(office._scroll.scroll_vertical > 0, "con teclado, Av Pág baja la oficina (%d)" % office._scroll.scroll_vertical)
	office.close()
	# La meta final cuenta solo los días de esta empresa con la exportadora.
	GameState.company["best_final_day"] = 0.0
	p.stage = 5
	GameState.stats["plant_sales"] = 9.0e6
	GameState.stats["wages"] = 0.0
	GameState._track_company_day()
	var without_export := float(GameState.company.get("best_final_day", -1.0))
	p.stage = 6
	GameState.stats["plant_sales"] = 1.0e6
	GameState._track_company_day()
	check(is_zero_approx(without_export) and is_equal_approx(float(GameState.company.get("best_final_day", 0.0)), 1.0e6),
		"el mejor día de la meta final cuenta solo los días con la exportadora")
	get_tree().paused = false
	await _close(site)
	# En la noche polar, el plan de mañana dice "Despejado" (no "Soleado").
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	check(GameState.weather_name_on(GameState.Weather.SUNNY, 89) == tr("WEATHER_POLAR_CLEAR")
		and GameState.weather_name_on(GameState.Weather.SUNNY, 60) == tr("WEATHER_SUNNY")
		and GameState.weather_name_on(GameState.Weather.RAIN, 89) == tr("WEATHER_RAIN"), "el clima de mañana en la noche polar se dice \"Despejado\"")
	GameState.day = 88
	site = load(GameState.PLANT_SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	GameState.forecast = GameState.Weather.SUNNY
	GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
	for i in 3:
		await get_tree().process_frame
	var plan: String = (site.menus["summary"] as DaySummary)._tomorrow.text
	check(plan.contains(tr("WEATHER_POLAR_CLEAR")) and not plan.contains(tr("WEATHER_SUNNY")), "la noche del día 88 el plan de mañana dice \"Despejado\" (%s)" % plan.get_slice("\n", 0))
	site.menus["summary"].close()
	get_tree().paused = false
	await _close(site)


## Revisión ronda 2 de la Fase 15 (bajos): el foco de la oficina con la plata justa y con el último barco; un día
## delegado sin cartelitos de plata, avisos de camión ni sonidos para después; Av Pág no mueve la oficina con la
## libreta encima.
func _test_review_round2() -> void:
	print("-- Fase 15: revisión ronda 2")
	var site := await _open_finca()
	var p := GameState.plant
	p.stage = 6
	for li in p.lines.size():
		p.open_line(li)
	var office: PlantOfficeMenu = site.menus["office"]
	# La ruta con la plata justa: el barco de carga queda apagado, pero el foco va ahí.
	GameState.money = p.company_cost("route:japan") + 1000.0
	office.open()
	for i in 3:
		await get_tree().process_frame
	office._on_company("route:japan")
	var after_route := await _focus_after(10, "Company_ship_japan")
	var ship := office._body.find_child("Company_ship_japan", true, false) as Button
	check(p.routes.has("japan") and after_route == "Company_ship_japan" and ship != null and ship.disabled,
		"con la plata justa para la ruta, el foco queda en su barco de carga (apagado: %s)" % after_route)
	# El último barco propio: su fila ya no tiene botón y el foco pasa al siguiente (las jaulas).
	p.boats = GameState.plant_balance.boat_max - 1
	GameState.money = p.company_cost("boat")
	office.refresh()
	office._on_company("boat")
	var after_boat := await _focus_after(10, "Company_cage")
	check(p.boats == GameState.plant_balance.boat_max and after_boat == "Company_cage",
		"después del último barco, el foco pasa a la fila siguiente (%s)" % after_boat)
	# Con la libreta encima, Av Pág y Fin no mueven la oficina de abajo.
	office._scroll.custom_minimum_size.y = 120.0
	for i in 3:
		await get_tree().process_frame
	office._scroll.scroll_vertical = 0
	site.open_menu("notebook")
	await get_tree().process_frame
	var key := InputEventKey.new()
	key.keycode = KEY_END
	key.pressed = true
	office._input(key)
	await get_tree().process_frame
	check(office._scroll.scroll_vertical == 0, "con la libreta encima, Fin no mueve la oficina (%d)" % office._scroll.scroll_vertical)
	site.menus["notebook"].close()
	office.close()
	get_tree().paused = false
	await _close(site)
	# Un día delegado: sin cartelitos de plata ni avisos de camión que se junten para el día siguiente.
	site = await _open_finca()
	p = GameState.plant
	p.stage = 4
	for li in p.lines.size():
		p.open_line(li)
	for li in p.lines.size():
		for si in p.lines[li].stations.size():
			p.lines[li].stations[si].learned = true
			p.hire(li, si)
	p.manager = true
	site._on_plant_changed()
	GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
	for i in 3:
		await get_tree().process_frame
	var summary: DaySummary = site.menus["summary"]
	var popups_before := site.find_children("*", "MoneyPopup", true, false).size()
	site.hud.clear_toasts()
	summary._on_delegate()
	var popups_after := site.find_children("*", "MoneyPopup", true, false).size()
	var truck_word := tr("PLANT_TRUCK_LEFT").get_slice("·", 0).strip_edges()
	var truck_toasts: int = site.hud._toast_queue.filter(func(t: Dictionary) -> bool: return str(t.text).contains(truck_word)).size()
	var sold_delegated := float((GameState.history.back() as Dictionary).get("sales", 0.0)) if not GameState.history.is_empty() else 0.0
	check(summary._message.text != "" and sold_delegated > 0.0 and popups_after == popups_before and truck_toasts == 0 and not GameState.is_delegating(),
		"el día delegado vende (%s) sin dejar cartelitos de plata (%d → %d) ni avisos de camión (%d) para después"
			% [GameState.format_money(sold_delegated), popups_before, popups_after, truck_toasts])
	summary.close()
	get_tree().paused = false
	await _close(site)
