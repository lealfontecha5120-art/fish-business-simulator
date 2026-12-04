extends Node
## Pruebas de la Fase 18 (la primera hora y la estabilidad): la plata nunca queda negativa sin salida, el día 1 sin
## eventos, el inglés de la guía, por qué cambia la reputación, los avisos que se alcanzan a leer, la marca del pescado
## que pide el cliente y los detalles de la primera hora.

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	print("== Pruebas de la Fase 18 ==")
	_test_money_floor()
	_test_rescue_loan()
	_test_no_events_day1()
	_test_board_words()
	_test_reputation_reason()
	_test_toast_reading()
	await _test_summary_lines()
	await _test_wanted_fish()
	await _test_first_day_tips()
	await _test_no_dead_air()


func _open_site() -> Node:
	var site: Node = load(GameState.get_location_scene_path()).instantiate()
	site.set("change_scene_on_zone_change", false)
	site.set("autosave", false)
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	return site


func _close_site(site: Node) -> void:
	get_tree().paused = false
	remove_child(site)
	site.queue_free()
	await get_tree().process_frame


## P-07: los gastos fijos del día y las multas cobran como mucho hasta dejar la plata en $0 (y se avisa).
func _test_money_floor() -> void:
	print("-- Fase 18: la plata no queda negativa por los gastos del día")
	GameState.new_game()
	GameState.zone_id = "barrio"
	var permit := GameState.get_zone().daily_cost
	check(permit > 1.0, "el permiso del barrio cuesta algo (%s)" % permit)
	GameState.money = 1.0
	GameState.overnight_notes.clear()
	GameState.start_day()
	check(is_equal_approx(GameState.money, 0.0), "con $1 y el permiso de %s, la plata queda en $0 (no %s)" % [permit, GameState.money])
	check(is_equal_approx(float(GameState.stats.get("unpaid", 0.0)), permit - 1.0) and is_equal_approx(float(GameState.stats["permit"]), 1.0),
		"se pagó lo que había y el resto se perdona (%s)" % GameState.stats.get("unpaid"))
	check(GameState.overnight_notes.has(tr("HUD_UNPAID_TODAY") % GameState.format_money(permit - 1.0)), "y se avisa en la mañana")
	GameState.day_running = false
	# Con plata, se cobra completo y sin aviso.
	GameState.money = 100.0
	GameState.overnight_notes.clear()
	GameState.start_day()
	check(is_equal_approx(GameState.money, 100.0 - permit) and not GameState.stats.has("unpaid") and GameState.overnight_notes.is_empty(),
		"con plata, el permiso se cobra completo y no hay aviso")
	GameState.day_running = false
	# Sueldos (o lo que sea) y multas: nunca bajo cero.
	GameState.money = 5.0
	var unpaid := GameState._charge_up_to(36.0, "wages")
	check(is_equal_approx(GameState.money, 0.0) and is_equal_approx(unpaid, 31.0) and is_equal_approx(float(GameState.stats["wages"]), 5.0),
		"de $36 de sueldos con $5, se pagan $5 y se perdonan $31")
	GameState.money = 3.0
	GameState.charge_fine(10.0)
	check(is_equal_approx(GameState.money, 0.0), "una multa de $10 con $3 deja la plata en $0")
	GameState.money = 50.0
	GameState.charge_fine(10.0)
	check(is_equal_approx(GameState.money, 40.0), "una multa con plata se cobra completa")
	# Las compras siguen pidiendo tener la plata (nunca la dejan negativa).
	GameState.money = 1.0
	check(not GameState.spend(5.0, "tools_bought") and is_equal_approx(GameState.money, 1.0), "una compra sin plata no se hace")
	GameState.new_game()


## P-07: el préstamo del vecino mira el pescado que todavía se puede vender (el dañado no cuenta).
func _test_rescue_loan() -> void:
	print("-- Fase 18: el préstamo del vecino")
	var species := GameState.get_species("mojarra")
	GameState.new_game()
	GameState.zone_id = "barrio"
	GameState.money = 0.0
	GameState.cart_state["fish"] = [{"species": "mojarra", "weight": 0.5, "freshness": 5.0, "steps": []}]
	GameState.overnight_notes.clear()
	check(GameState.sellable_fish_count() == 0, "un pescado dañado no se puede vender")
	GameState.advance_day("barrio")
	check(is_equal_approx(GameState.money, GameState.balance.rescue_loan)
		and GameState.overnight_notes.has(tr("HUD_RESCUE_LOAN") % GameState.format_money(GameState.balance.rescue_loan)),
		"sin plata y con solo pescado dañado, el vecino le presta (antes no: la carretilla no estaba vacía)")
	GameState.new_game()
	GameState.zone_id = "barrio"
	GameState.money = 0.0
	GameState.cart_state["fish"] = [{"species": "mojarra", "weight": 0.5, "freshness": 95.0, "steps": []}]
	check(GameState.sellable_fish_count() == 1, "un pescado fresco se puede vender")
	GameState.advance_day("barrio")
	check(is_equal_approx(GameState.money, 0.0), "con pescado para vender no hace falta el préstamo")
	# En la pescadería cuentan las neveras y vitrinas, y los gastos de mañana son los servicios y los sueldos.
	GameState.new_game()
	var shop := GameState.get_local("local_esperanza")
	GameState.get_property("local_esperanza")["stock"] = {"fish": [{"species": "mojarra", "weight": 0.5, "freshness": 90.0, "steps": []}]}
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "shop"
	check(GameState.sellable_fish_count() == 1, "en la pescadería cuenta el pescado de las neveras y vitrinas")
	GameState.employees.append("ayudante")
	var expected := shop.utilities_per_day + GameState.total_wages()
	check(is_equal_approx(GameState.fixed_costs_for_choice(GameState.SHOP_CHOICE_PREFIX + "local_esperanza"), expected),
		"los gastos de mañana en la pescadería son los servicios y los sueldos (%s)" % expected)
	check(is_equal_approx(GameState.fixed_costs_for_choice("barrio"), GameState.get_zone("barrio").daily_cost)
		and GameState.fixed_costs_for_choice(GameState.LOCAL_CHOICE_PREFIX + "casa_esperanza") == 0.0,
		"en la calle es el permiso, y en la casa o la obra no hay gastos")
	check(GameState.cheapest_fish_cost() > 0.0 and GameState.cheapest_fish_cost() < 10.0 and species != null,
		"el pescado más barato del mayorista cuesta poco (%s)" % GameState.cheapest_fish_cost())
	GameState.new_game()


## P-28: el primer día no llega ningún evento de la calle; desde el segundo, sí.
func _test_no_events_day1() -> void:
	print("-- Fase 18: el día 1 sin ladrón ni inspector")
	GameState.new_game()
	GameState.reputation = 3.5
	GameState.day = 1
	var any_day1 := false
	for i in 300:
		any_day1 = any_day1 or not GameState._roll_street_events().is_empty()
	check(not any_day1, "el día 1 (el de la guía) no trae eventos de la calle")
	GameState.day = 2
	var types := {}
	for i in 300:
		for ev: Dictionary in GameState._roll_street_events():
			types[ev.type] = true
	check(types.has("thief") and types.has("inspection"), "desde el día 2 llegan el ladrón y el inspector (%s)" % [types.keys()])
	GameState.new_game()


## P-05: en inglés, "board" siempre dice cuál: la pizarra de precios, la tabla de cortar, el tablero de tareas o el de
## la línea.
func _test_board_words() -> void:
	print("-- Fase 18: el inglés de la guía")
	var file := FileAccess.open("res://translations/textos.csv", FileAccess.READ)
	var loose: Array[String] = []
	var word := RegEx.create_from_string("(?i)\\bboard\\b")
	file.get_csv_line()
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < 3:
			continue
		var en := row[2]
		for m in word.search_all(en):
			var before := en.substr(0, m.get_start()).strip_edges().to_lower()
			var prev := before.get_slice(" ", before.get_slice_count(" ") - 1) if before != "" else ""
			if not prev in ["cutting", "price", "task", "line", "%d"]:
				loose.append("%s (\"%s board\")" % [row[0], prev])
	check(loose.is_empty(), "ningún texto en inglés dice \"board\" sin decir cuál %s" % [loose])
	TranslationServer.set_locale("en")
	check(tr("GOAL_PRICES").contains("price board") and tr("GOAL_PUT_ON_BOARD").contains("cutting board")
		and tr("GOAL_WORK").contains("cutting board"), "los pasos de la guía del primer día distinguen las dos")
	TranslationServer.set_locale("es")


## P-08: si la reputación bajó, el resumen dice por qué (lo que más la bajó) y qué hacer.
func _test_reputation_reason() -> void:
	print("-- Fase 18: por qué bajó la reputación")
	var s := {"reputation_start": 3.0, "reputation": 2.4, "lost": 5, "too_expensive": 2, "bad_fish": 0, "deliveries_lost": 0}
	var why := DaySummary.reputation_reason(s)
	var lost_text := tr("SUMMARY_REP_WHY_LOST") % [5, 5 * -GameState.balance.rep_lost_customer]
	check(why == Settings.key_text(lost_text), "con 5 clientes cansados, dice que fue por ellos y qué hacer (%s)" % why)
	check(not why.contains(tr("SUMMARY_REP_QUIETER")), "en el barrio no le dice que vaya al barrio")
	GameState.zone_id = "plaza"
	check(DaySummary.reputation_reason(s).ends_with(tr("SUMMARY_REP_QUIETER")), "en la plaza le dice que en el barrio hay menos gente")
	GameState.zone_id = "barrio"
	s["lost"] = 0
	s["too_expensive"] = 30
	check(DaySummary.reputation_reason(s).begins_with(tr("SUMMARY_REP_WHY_EXPENSIVE").split("%")[0]), "con muchos \"muy caro\", dice que fue por los precios")
	s["reputation"] = 3.2
	check(DaySummary.reputation_reason(s) == "", "si la reputación no bajó, no dice nada")
	# La reputación que pide la próxima misión (la de comprar el local pide 3).
	GameState.new_game()
	var local_mission: GoalData = null
	for m in GameState.missions:
		if m.kind == GoalData.Kind.LOCAL_OWNED:
			local_mission = m
			break
	check(local_mission != null and is_equal_approx(DaySummary.mission_reputation_needed(local_mission),
		GameState.get_local("local_esperanza").required_reputation), "la misión del local pide la reputación del local")


## P-10: un aviso dura al menos lo que se tarda en leerlo con calma, y la opción lo estira.
func _test_toast_reading() -> void:
	print("-- Fase 18: los avisos se alcanzan a leer")
	var hud_script := load("res://ui/hud.gd")
	var long_text := "x".repeat(132)
	var seconds: float = hud_script.toast_seconds({"text": long_text, "seconds": 2.5})
	check(long_text.length() / (seconds - hud_script.NOTICE_SECONDS) <= 14.01, "un aviso de 132 letras dura %.1f s (antes 2,5): unas 14 letras por segundo" % seconds)
	check(is_equal_approx(hud_script.toast_seconds({"text": "Hola", "seconds": 6.0}), 6.0), "un aviso corto dura lo que se pidió")
	check(is_equal_approx(hud_script.toast_seconds({"text": long_text, "seconds": 1.5, "feedback": true}), 1.5),
		"lo que responde a una tecla dura lo que se pidió")
	var before: float = Settings.get_value("toast_time")
	Settings.set_value("toast_time", 2.0)
	check(is_equal_approx(hud_script.toast_seconds({"text": long_text, "seconds": 2.5}), seconds * 2.0), "con la opción al 200 %, dura el doble")
	Settings.set_value("toast_time", 9.0)
	check(is_equal_approx(float(Settings.get_value("toast_time")), 2.0), "la opción no pasa del doble")
	Settings.set_value("toast_time", before)


## P-08 y P-07 en el resumen de la noche: por qué bajó la reputación, cómo subirla si la misión la pide, y el aviso de
## poca plata para mañana con empleados.
func _test_summary_lines() -> void:
	print("-- Fase 18: el resumen de la noche")
	GameState.new_game()
	# La próxima misión es la del local (pide 3 de reputación) y la reputación está en 1.
	for m in GameState.missions:
		if m.kind == GoalData.Kind.LOCAL_OWNED:
			break
		if not GameState.missions_done.has(m.id):
			GameState.missions_done.append(m.id)
	var site: Node = await _open_site()
	GameState.stats["reputation_start"] = 2.0
	GameState.stats["lost"] = 6
	GameState.reputation = 1.0
	GameState.employees.append("ayudante")
	GameState.money = 1.0
	GameState.end_day()
	await get_tree().process_frame
	var summary: Node = site.menus["summary"]
	var body: String = summary._body.text
	var plan: String = summary._tomorrow.text
	check(body.contains(tr("SUMMARY_REP_WHY_LOST").split("%d")[0]), "el resumen dice que la reputación bajó por los clientes que se cansaron")
	check(plan.contains(tr("SUMMARY_REP_HOW")) and not plan.contains(tr("SUMMARY_REP_QUIETER")),
		"y, como la misión del local pide más reputación, cómo subirla (sin decirle que vaya al barrio: ya está ahí)")
	check(not plan.contains(tr("SUMMARY_LOW_MONEY").split("%s")[0]), "si mañana trabaja en la calle, no avisa (no se pagan sueldos)")
	# Si mañana trabaja en su pescadería con empleados y le queda $1, avisa que no alcanza para los gastos y el pescado.
	GameState.money = 1.0
	summary.selected_zone = GameState.SHOP_CHOICE_PREFIX + "local_esperanza"
	summary._refresh_plan()
	plan = summary._tomorrow.text
	check(plan.contains(tr("SUMMARY_LOW_MONEY") % [GameState.format_money(1.0),
		GameState.format_money(GameState.fixed_costs_for_choice(summary.selected_zone))]),
		"con empleados y $1, avisa que mañana en la pescadería no alcanza")
	GameState.money = 500.0
	summary._refresh_plan()
	check(not summary._tomorrow.text.contains(tr("SUMMARY_LOW_MONEY").split("%s")[0]), "con plata, no avisa")
	await _close_site(site)
	GameState.new_game()


## P-11: los pescados de la carretilla que sirven para el pedido de quien está primero llevan la marca dorada.
func _test_wanted_fish() -> void:
	print("-- Fase 18: la marca del pescado que pide el cliente")
	GameState.new_game()
	GameState.day = 3
	var site: Node = await _open_site()
	var cart: Node = site.cart
	for f in cart.get_fish():
		cart.remove_fish(f)
		f.queue_free()
	var mojarra := FishItem.create(GameState.get_species("mojarra"), 0.5, 95.0)
	var bocachico := FishItem.create(GameState.get_species("bocachico"), 0.6, 95.0)
	var spoiled := FishItem.create(GameState.get_species("mojarra"), 0.5, 5.0)
	cart.store_fish(mojarra)
	cart.store_fish(bocachico)
	cart.store_fish(spoiled)
	var c: Customer = site.spawner.spawn_passerby(true, "habitual")
	c.order = FishOrder.new("mojarra", FishOrder.Prep.WHOLE)
	site.spawner.queue.append(c)
	site._mark_wanted_fish()
	check(mojarra.highlighted and not bocachico.highlighted and not spoiled.highlighted,
		"se marca la mojarra que pide (y no el bocachico ni la mojarra dañada)")
	mojarra.on_grabbed()
	check(not mojarra.highlighted, "al agarrarlo, deja de estar marcado")
	site.spawner.queue.erase(c)
	site._mark_wanted_fish()
	check(not bocachico.highlighted and not spoiled.highlighted, "sin pedido, no se marca nada")
	await _close_site(site)
	GameState.new_game()


## P-37, P-38 y P-39: el último paso de la guía dice cuál es, el día 2 se explican la reputación, la energía y el ánimo,
## y el primer día el mayorista sugiere qué comprar.
func _test_first_day_tips() -> void:
	print("-- Fase 18: detalles de la primera hora")
	GameState.new_game()
	var site: Node = await _open_site()
	for step in ["bought", "prices", "prepared", "sold"]:
		GameState.mark_tutorial(step)
	site.hud._update_tutorial()
	check(site.hud._tutorial.text == tr("TUTORIAL_LAST_STEP") % [5, 5], "el paso 5 de 5 dice que siga vendiendo hasta las 14:00 (%s)" % site.hud._tutorial.text)
	site.open_menu("wholesale")
	await get_tree().process_frame
	check(site.menus["wholesale"]._message.text == tr("WHOLESALE_FIRST_DAY_TIP"), "el primer día el mayorista sugiere qué comprar")
	site.menus["wholesale"].close()
	await _close_site(site)
	GameState.new_game()
	GameState.day = 2
	site = await _open_site()
	GameState.hints_seen.erase("stats")
	site._on_objective_tick()
	check(GameState.hints_seen.has("stats"), "el día 2 se explican la reputación, la energía y el ánimo")
	site.open_menu("wholesale")
	await get_tree().process_frame
	check(site.menus["wholesale"]._message.text == "", "desde el día 2 el mayorista ya no sugiere nada")
	site.menus["wholesale"].close()
	await _close_site(site)
	GameState.new_game()


## Segunda vuelta (P-09): con la fila vacía 60 s seguidos, pescado en la carretilla y de día, se acerca un comprador.
func _test_no_dead_air() -> void:
	print("-- Fase 18: nunca más de un minuto sin nadie en la fila")
	GameState.new_game()
	GameState.day = 3
	var site: Node = await _open_site()
	var spawner: Node = site.spawner
	site.cart.store_fish(FishItem.create(GameState.get_species("mojarra"), 0.5, 95.0))
	spawner.queue.clear()
	var before: int = spawner.customers.size()
	spawner._avoid_dead_air(30.0)
	check(spawner.customers.size() == before, "a los 30 s sin nadie todavía no manda a nadie")
	spawner._avoid_dead_air(31.0)
	var sent: Array = spawner.customers.slice(before)
	check(sent.size() == 1 and (sent[0] as Customer).wants_to_buy, "al minuto sin nadie en la fila, se acerca un comprador")
	spawner._avoid_dead_air(59.0)
	check(spawner.customers.size() == before + 1, "y vuelve a contar desde cero")
	# Con alguien en la fila, o sin pescado, no manda a nadie.
	var c: Customer = spawner.spawn_passerby(true, "habitual")
	spawner.queue.append(c)
	var with_queue: int = spawner.customers.size()
	spawner._avoid_dead_air(120.0)
	check(spawner.customers.size() == with_queue, "con alguien en la fila, no manda a nadie más")
	spawner.queue.clear()
	for f in site.cart.get_fish():
		site.cart.remove_fish(f)
		f.queue_free()
	var empty_cart: int = spawner.customers.size()
	spawner._avoid_dead_air(120.0)
	check(spawner.customers.size() == empty_cart, "sin pescado en la carretilla, no manda compradores")
	await _close_site(site)
	GameState.new_game()
