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
	_test_absent_staff()
	_test_first_day_weather()
	await _test_summary_lines()
	await _test_wanted_fish()
	await _test_first_day_tips()
	await _test_no_dead_air()
	await _test_day_loan()
	_test_roundtrip_before_tools()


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
	var paid := GameState.charge_fine(10.0)
	check(is_equal_approx(GameState.money, 0.0) and is_equal_approx(paid, 3.0),
		"una multa de $10 con $3 deja la plata en $0 y dice que se cobraron $3 (el aviso no dice $10)")
	GameState.money = 50.0
	paid = GameState.charge_fine(10.0)
	check(is_equal_approx(GameState.money, 40.0) and is_equal_approx(paid, 10.0), "una multa con plata se cobra completa")
	check(GameState.fine_text(10.0, 10.0) == GameState.format_money(10.0)
		and GameState.fine_text(10.0, 3.0) == tr("FINE_PARTIAL") % [GameState.format_money(10.0), GameState.format_money(3.0)]
		and GameState.fine_text(10.0, 0.0) == tr("FINE_WAIVED") % GameState.format_money(10.0),
		"el aviso de la multa dice la cifra completa y, si no alcanzó, lo que se pagó y que el resto se perdonó")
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
	var loan := GameState.balance.rescue_loan + GameState.get_zone("barrio").daily_cost
	check(is_equal_approx(GameState.money, loan)
		and GameState.overnight_notes.has(tr("HUD_RESCUE_LOAN") % GameState.format_money(loan)),
		"sin plata y con solo pescado dañado, el vecino le presta $%s más el permiso (antes no: la carretilla no estaba vacía)" % GameState.balance.rescue_loan)
	check(is_equal_approx(GameState.loan_debt, loan), "y queda debiéndoselo")
	GameState.start_day()
	check(is_equal_approx(GameState.money, GameState.balance.rescue_loan), "después del permiso quedan los $%s para el pescado" % GameState.balance.rescue_loan)
	# Se devuelve en la noche con la mitad de la ganancia del día (revisión del jurado, ronda 2: antes era la mitad de
	# cada venta y, con el pescado barato, quedaba menos de lo que costaba).
	GameState.missions_done.assign(GameState.missions.map(func(m: GoalData) -> String: return m.id))  # sin premios
	GameState.earn(10.0, "revenue")
	check(is_equal_approx(GameState.money, GameState.balance.rescue_loan + 10.0) and is_equal_approx(GameState.loan_debt, loan),
		"durante el día la venta entera es suya (+$10)")
	var permit := GameState.get_zone("barrio").daily_cost
	var day_profit := 10.0 - permit
	GameState.end_day()
	check(is_equal_approx(GameState.loan_debt, loan - day_profit * 0.5)
		and is_equal_approx(GameState.money, GameState.balance.rescue_loan + 10.0 - day_profit * 0.5)
		and is_equal_approx(float(GameState.stats.get("loan_repaid", 0.0)), day_profit * 0.5),
		"en la noche, la mitad de la ganancia del día ($%s) va para el vecino" % (day_profit * 0.5))
	var debt_left := GameState.loan_debt
	GameState.advance_day("barrio")
	GameState.start_day()
	GameState.end_day()
	check(is_equal_approx(GameState.loan_debt, debt_left) and float(GameState.stats.get("loan_repaid", 0.0)) == 0.0,
		"un día en pérdida no se le devuelve nada")
	# La deuda se guarda; las partidas de antes no la traen.
	var saved := GameState.to_save_dict()
	check(is_equal_approx(float(saved.get("loan_debt", -1.0)), debt_left), "la partida guarda lo que se le debe al vecino")
	GameState.from_save_dict(saved)
	check(is_equal_approx(GameState.loan_debt, debt_left), "y al cargarla sigue debiéndolo")
	saved.erase("loan_debt")
	GameState.from_save_dict(saved)
	check(GameState.loan_debt == 0.0, "una partida de antes de la Fase 18 no debe nada")
	GameState.missions_done.assign(GameState.missions.map(func(m: GoalData) -> String: return m.id))
	GameState.loan_debt = 3.0
	GameState.start_day()
	GameState.earn(100.0, "revenue")
	GameState.end_day()
	check(GameState.loan_debt == 0.0 and is_equal_approx(float(GameState.stats.get("loan_repaid", 0.0)), 3.0),
		"al terminar de pagar se le devuelve solo lo que faltaba")
	# En Noruega el permiso es más caro: el préstamo lo cubre y quedan los $20 para el pescado.
	GameState.new_game()
	GameState.zone_id = "noruega"
	GameState.money = 0.0
	GameState.advance_day()
	GameState.start_day()
	check(is_equal_approx(GameState.money, GameState.balance.rescue_loan) and GameState.money >= GameState.cheapest_fish_cost(),
		"en Noruega, después del permiso de $%s, quedan $%s para el pescado" % [GameState.get_zone("noruega").daily_cost, GameState.money])
	GameState.day_running = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	GameState.money = 0.0
	# Fase 22 (P-79, D-391): con tres pescados para vender no hace falta; con uno solo y sin plata, sí.
	var three := []
	for i in 3:
		three.append({"species": "mojarra", "weight": 0.5, "freshness": 95.0, "steps": []})
	GameState.cart_state["fish"] = three
	check(GameState.sellable_fish_count() == 3, "tres pescados frescos se pueden vender")
	GameState.advance_day("barrio")
	check(is_equal_approx(GameState.money, 0.0), "con pescado para vender (tres) no hace falta el préstamo")
	GameState.day_running = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	GameState.money = 0.0
	GameState.cart_state["fish"] = [{"species": "mojarra", "weight": 0.5, "freshness": 95.0, "steps": []}]
	GameState.advance_day("barrio")
	check(GameState.money > 0.0 and GameState.loan_debt > 0.0, "con un solo pescado y sin plata, el vecino presta (Fase 22)")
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
	var before_sale := false
	for i in 300:
		before_sale = before_sale or not GameState._roll_street_events().is_empty()
	check(not before_sale, "mientras no haya vendido su primer pescado, tampoco (aunque sea el día 2)")
	GameState.mark_tutorial("sold")
	var types := {}
	for i in 300:
		for ev: Dictionary in GameState._roll_street_events():
			types[ev.type] = true
	check(types.has("thief") and types.has("inspection"), "desde el día 2, con la primera venta hecha, llegan el ladrón y el inspector (%s)" % [types.keys()])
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
	# Fase 19: con −0,05 por cliente cansado, 5 explican 0,25 de una caída de 0,4 (más de la mitad).
	var s := {"reputation_start": 3.0, "reputation": 2.6, "lost": 5, "too_expensive": 2, "bad_fish": 0, "deliveries_lost": 0}
	var why := DaySummary.reputation_reason(s)
	check(why == Settings.key_text(tr("SUMMARY_REP_WHY_LOST") % 5), "con 5 clientes cansados, dice que fue por ellos y qué hacer (%s)" % why)
	check(why.contains("(hoy, 5)") and not why.contains("%"), "dice cuántos fueron, sin \"1 clientes\" (%s)" % why)
	check(not why.contains(tr("SUMMARY_REP_QUIETER")), "en el barrio no le dice que vaya al barrio")
	GameState.zone_id = "plaza"
	check(DaySummary.reputation_reason(s).ends_with(tr("SUMMARY_REP_QUIETER")), "en la calle de la plaza le dice que en el barrio hay menos gente")
	GameState.zone_id = "noruega"
	check(not DaySummary.reputation_reason(s).contains(tr("SUMMARY_REP_QUIETER")), "en Noruega no (el barrio queda en otro país)")
	GameState.zone_id = "plaza"
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "shop"
	check(not DaySummary.reputation_reason(s).contains(tr("SUMMARY_REP_QUIETER")), "en su pescadería tampoco (no se puede llevar al barrio)")
	GameState.activity = ""
	GameState.activity_mode = ""
	GameState.zone_id = "barrio"
	# Si lo que más bajó la reputación fue otra cosa (una inspección, por ejemplo), no culpa a los clientes cansados.
	check(DaySummary.reputation_reason({"reputation_start": 3.0, "reputation": 2.6, "lost": 1, "too_expensive": 0, "bad_fish": 0,
		"deliveries_lost": 0}) == "", "un cliente cansado no explica una caída de 0,4: no dice nada")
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
	var rep_mission: GoalData = null
	for m in GameState.missions:
		if m.kind == GoalData.Kind.REPUTATION:
			rep_mission = m
			break
	check(rep_mission != null and rep_mission.target > 0.0 and is_equal_approx(DaySummary.mission_reputation_needed(rep_mission), rep_mission.target),
		"la misión de llegar a una reputación pide esa reputación (también dice cómo subirla)")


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


## Revisión del jurado (P-07): el empleado al que no se le puede pagar el sueldo no viene ese día (antes se le perdonaba
## y trabajaba igual: los sueldos se volvían opcionales). Primero se guarda lo de tres pescados si no hay qué vender.
func _test_absent_staff() -> void:
	print("-- Fase 18: sin sueldo no hay empleado")
	GameState.new_game()
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "shop"
	GameState.get_property("local_esperanza")["stock"] = {"fish": []}
	GameState.employees.assign(["ayudante", "repartidor"])
	var utilities := GameState.get_local("local_esperanza").utilities_per_day
	var reserve := GameState.cheapest_fish_cost() * 3.0
	var assistant_wage := GameState.get_employee("ayudante").wage_per_day
	GameState.money = utilities + reserve + assistant_wage
	GameState.overnight_notes.clear()
	GameState.start_day()
	check(GameState.absent_today.size() == 1 and GameState.absent_today[0] == "repartidor" and GameState.has_working_role(EmployeeData.Role.ASSISTANT)
		and not GameState.has_working_role(EmployeeData.Role.COURIER),
		"con plata para un sueldo y tres pescados, viene el ayudante y el repartidor no")
	check(is_equal_approx(float(GameState.stats["wages"]), assistant_wage) and is_equal_approx(GameState.money, reserve),
		"solo se paga el sueldo del que vino y queda la plata de tres pescados")
	check(GameState.overnight_notes.has(tr("HUD_STAFF_ABSENT_ONE") % tr("EMPLOYEE_COURIER")), "y se avisa en la mañana quién no vino (en singular)")
	GameState.day_running = false
	GameState.money = 500.0
	GameState.overnight_notes.clear()
	GameState.start_day()
	check(GameState.absent_today.is_empty() and GameState.has_working_role(EmployeeData.Role.COURIER)
		and is_equal_approx(float(GameState.stats["wages"]), GameState.total_wages()), "con plata, vienen todos y cobran")
	GameState.day_running = false
	# Con pescado de sobra para vender no hace falta guardar para comprar más.
	var stock: Array = []
	for i in 5:
		stock.append({"species": "mojarra", "weight": 0.5, "freshness": 90.0, "steps": []})
	GameState.get_property("local_esperanza")["stock"] = {"fish": stock}
	GameState.money = utilities + GameState.total_wages()
	GameState.start_day()
	check(GameState.absent_today.is_empty() and is_equal_approx(GameState.money, 0.0),
		"con 5 pescados para vender, se gasta todo en sueldos y vienen todos")
	GameState.day_running = false
	GameState.advance_day()
	check(GameState.absent_today.is_empty(), "cada mañana se decide de nuevo")
	# Ronda 2 del jurado: se paga primero al que más sirve (el ayudante), no en el orden en que se contrataron.
	GameState.get_property("local_esperanza")["stock"] = {"fish": []}
	GameState.employees.assign(["aseador", "ayudante"])
	GameState.money = utilities + reserve + assistant_wage
	GameState.overnight_notes.clear()
	GameState.start_day()
	check(GameState.has_working_role(EmployeeData.Role.ASSISTANT) and GameState.absent_today.size() == 1
		and GameState.absent_today[0] == "aseador", "con plata para un sueldo, viene el ayudante aunque el aseador se contrató primero")
	GameState.day_running = false
	# Después de un préstamo de noche, el préstamo es para pescado (antes se iba en sueldos).
	GameState._loan_for_fish = true
	GameState.money = utilities + GameState.balance.rescue_loan + assistant_wage
	GameState.start_day()
	check(GameState.has_working_role(EmployeeData.Role.ASSISTANT) and GameState.absent_today.has("aseador")
		and GameState.money >= GameState.balance.rescue_loan - 0.001 and not GameState._loan_for_fish,
		"la mañana después del préstamo, los $%s quedan para el pescado: viene el ayudante y el aseador no" % GameState.balance.rescue_loan)
	GameState.day_running = false
	# El aviso de la noche cuenta los pescados que seguirán vendibles mañana (lo que cuenta en la mañana).
	var stock2: Array = [{"species": "mojarra", "weight": 0.5, "freshness": 95.0, "steps": []},
		{"species": "mojarra", "weight": 0.5, "freshness": GameState.balance.regular_min + 5.0, "steps": []}]
	GameState.get_property("local_esperanza")["stock"] = {"fish": stock2}
	check(GameState.shop_sellable_after_night("local_esperanza") == 1,
		"un pescado apenas regular hoy ya no se puede vender mañana: no cuenta en el aviso de la noche")
	GameState.new_game()


## Revisión del jurado: el primer día, el de la guía, no llueve (con lluvia llega un 40 % menos de gente).
func _test_first_day_weather() -> void:
	print("-- Fase 18: el primer día sin lluvia")
	var rained := false
	for i in 60:
		GameState.new_game()
		rained = rained or GameState.weather == GameState.Weather.RAIN
	check(not rained, "en 60 partidas nuevas, ningún primer día con lluvia")
	GameState.new_game()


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
	GameState.reputation = 1.5
	GameState.employees.append("ayudante")
	GameState.money = 1.0
	GameState.loan_debt = 1000.0
	GameState.stats["loan_repaid"] = 8.0
	GameState.end_day()
	await get_tree().process_frame
	var summary: Node = site.menus["summary"]
	var body: String = summary._body.text
	var plan: String = summary._tomorrow.text
	check(body.contains(tr("SUMMARY_REP_WHY_LOST").split("%d")[0]), "el resumen dice que la reputación bajó por los clientes que se cansaron")
	var repaid_today := float(GameState.stats.get("loan_repaid", 0.0))
	check(repaid_today >= 8.0 and body.contains(tr("SUMMARY_LOAN_REPAID") % [GameState.format_money(repaid_today),
		GameState.format_money(GameState.loan_debt)]), "y cuánto le devolvió hoy al vecino y cuánto falta (%s)" % repaid_today)
	var money_at := body.find(tr("SUMMARY_MONEY").split("%s")[0])
	var repaid_at := body.find(tr("SUMMARY_LOAN_REPAID").split("%s")[0])
	check(repaid_at >= 0 and money_at > repaid_at, "lo devuelto va justo antes del dinero total (para que las cuentas cuadren)")
	var debt_before := GameState.loan_debt
	GameState.loan_debt = 0.0
	var done_lines := DaySummary.loan_lines({"loan_repaid": 5.0, "loan": 20.0})
	check(done_lines.size() == 2 and done_lines[0] == tr("SUMMARY_LOAN_TODAY") % GameState.format_money(20.0)
		and done_lines[1] == tr("SUMMARY_LOAN_DONE") % GameState.format_money(5.0),
		"el día que termina de pagar lo dice (sin \"le faltan $0.00\"), y el préstamo de hoy también sale")
	GameState.loan_debt = 9.0
	var owed := DaySummary.loan_lines({})
	check(owed.size() == 1 and owed[0] == tr("HUD_DEBT") % GameState.format_money(9.0),
		"si hoy no le devolvió nada, el resumen igual dice cuánto le debe")
	GameState.loan_debt = debt_before
	# Ronda 2 del jurado: en la calle de otra zona, si no alcanza para el permiso y algo de pescado, sugiere La Esperanza.
	if not GameState.unlocked_zones.has("noruega"):
		GameState.unlocked_zones.append("noruega")
	var money_was := GameState.money
	GameState.money = 5.0
	check(DaySummary.street_low_money("noruega") and not DaySummary.street_low_money("barrio")
		and not DaySummary.street_low_money(GameState.SHOP_CHOICE_PREFIX + "local_esperanza"),
		"con $5 y el permiso de Noruega, sugiere trabajar en La Esperanza (en el barrio no hace falta)")
	GameState.money = 500.0
	check(not DaySummary.street_low_money("noruega"), "con plata, no lo sugiere")
	GameState.money = money_was
	check(plan.contains(tr("SUMMARY_REP_HOW")) and not plan.contains(tr("SUMMARY_REP_QUIETER")),
		"y, como la misión del local pide más reputación, cómo subirla (sin decirle que vaya al barrio: ya está ahí)")
	check(not summary.warning.text.contains(tr("SUMMARY_LOW_MONEY").split("%s")[0]), "si mañana trabaja en la calle, no avisa (no se pagan sueldos)")
	# Si mañana trabaja en su pescadería con empleados y le queda $1, avisa que no alcanza para los gastos y el pescado.
	GameState.money = 1.0
	summary.selected_zone = GameState.SHOP_CHOICE_PREFIX + "local_esperanza"
	summary._refresh_plan()
	plan = summary.warning.text
	var needed := GameState.fixed_costs_for_choice(summary.selected_zone) + DaySummary._fish_reserve("local_esperanza")
	check(plan.contains(tr("SUMMARY_LOW_MONEY") % [GameState.format_money(1.0), GameState.format_money(needed)]),
		"con empleados y $1, avisa que mañana en la pescadería no alcanza, con la cifra que cuenta en la mañana (gastos y tres pescados)")
	# Fase 21 (P-77): el aviso va aparte, arriba del plan y en color de aviso.
	check(summary.warning.visible and summary.warning.modulate == UIStyle.COLOR_HIGHLIGHT
		and not summary._tomorrow.text.contains(tr("SUMMARY_LOW_MONEY").split("%s")[0]), "el aviso va aparte del plan, en color de aviso")
	GameState.money = 500.0
	summary._refresh_plan()
	check(not summary.warning.visible, "con plata, no avisa")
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
	var regular := FishItem.create(GameState.get_species("mojarra"), 0.5, 30.0)
	cart.store_fish(mojarra)
	cart.store_fish(bocachico)
	cart.store_fish(spoiled)
	cart.store_fish(regular)
	var c: Customer = site.spawner.spawn_passerby(true, "habitual")
	c.order = FishOrder.new("mojarra", FishOrder.Prep.WHOLE)
	site.spawner.queue.append(c)
	site._mark_wanted_fish()
	check(mojarra.highlighted and not bocachico.highlighted and not spoiled.highlighted,
		"se marca la mojarra que pide (y no el bocachico ni la mojarra dañada)")
	check(regular.get_quality() == Economy.Quality.REGULAR and regular.highlighted == (int(Economy.Quality.REGULAR) <= c.ctype.min_quality),
		"la mojarra regular se marca solo si ese cliente acepta pescado regular")
	c.ctype = c.ctype.duplicate() as CustomerType
	c.ctype.min_quality = Economy.Quality.GOOD
	site._mark_wanted_fish()
	check(mojarra.highlighted and not regular.highlighted, "a un cliente que pide pescado bueno no se le marca la mojarra regular")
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
	var menu: Node = site.menus["wholesale"]
	check(menu._tip.text == tr("WHOLESALE_FIRST_DAY_TIP") and menu._tip.visible and menu._message.text == "",
		"el primer día el mayorista sugiere qué comprar, en su propio renglón (no lo tapa el mensaje de cada compra)")
	menu.close()
	site.cart.store_fish(FishItem.create(GameState.get_species("mojarra"), 0.5, 95.0))
	site.open_menu("wholesale")
	await get_tree().process_frame
	check(menu._tip.text == "" and not menu._tip.visible, "con pescado en la carretilla ya no lo sugiere")
	menu.close()
	await _close_site(site)
	GameState.new_game()
	GameState.day = 2
	site = await _open_site()
	GameState.hints_seen.erase("stats")
	site._on_objective_tick()
	check(GameState.hints_seen.has("stats"), "el día 2 se explican la reputación, la energía y el ánimo")
	site.open_menu("wholesale")
	await get_tree().process_frame
	check(site.menus["wholesale"]._tip.text == "", "desde el día 2 el mayorista ya no sugiere nada")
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
	check(sent.size() == 1 and (sent[0] as Customer).wants_to_buy and (sent[0] as Customer).first_buyer
		and (sent[0] as Customer).ctype and (sent[0] as Customer).ctype.id == "habitual",
		"al minuto sin nadie en la fila, se acerca un comprador fácil (pide algo que hay y acepta el precio de siempre)")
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
	site.cart.store_fish(FishItem.create(GameState.get_species("mojarra"), 0.5, 5.0))
	spawner._avoid_dead_air(120.0)
	check(spawner.customers.size() == empty_cart, "con solo pescado dañado, tampoco")
	await _close_site(site)
	GameState.new_game()


## Tercera medición (P-09): sin pescado que vender y sin plata para el más barato, el vecino presta durante el día
## (antes había que esperar a las 14:00 sin poder hacer nada).
func _test_day_loan() -> void:
	print("-- Fase 18: el préstamo del vecino durante el día")
	GameState.new_game()
	GameState.day = 3
	var site: Node = await _open_site()
	for f in site.cart.get_fish():
		site.cart.remove_fish(f)
		f.queue_free()
	var fresh := FishItem.create(GameState.get_species("mojarra"), 0.5, 95.0)
	site.cart.store_fish(fresh)
	GameState.money = 1.0
	GameState.loan_debt = 0.0
	site._check_day_loan()
	check(is_equal_approx(GameState.money, 1.0), "con pescado para vender no presta")
	site.cart.remove_fish(fresh)
	fresh.queue_free()
	site.cart.store_fish(FishItem.create(GameState.get_species("mojarra"), 0.5, 5.0))
	GameState.money = GameState.cheapest_fish_cost() + 1.0
	site._check_day_loan()
	check(is_equal_approx(GameState.money, GameState.cheapest_fish_cost() + 1.0), "con plata para el pescado más barato tampoco")
	GameState.money = 1.0
	site._check_day_loan()
	var loan := GameState.balance.rescue_loan
	check(is_equal_approx(GameState.money, 1.0 + loan) and is_equal_approx(GameState.loan_debt, loan),
		"con solo pescado dañado y $1, el vecino presta $%s en ese momento" % loan)
	site.hud._update_status()
	var debt_row: Control = site.hud._debt.get_parent().get_parent()
	check(debt_row.visible and site.hud._debt.text == tr("HUD_DEBT") % GameState.format_money(loan),
		"arriba a la derecha dice cuánto se le debe al vecino")
	GameState.money = 1.0
	site._check_day_loan()
	check(is_equal_approx(GameState.money, 1.0) and is_equal_approx(GameState.loan_debt, loan), "una sola vez por día")
	GameState.day = 4
	GameState.time_minutes = (GameState.balance.day_end_hour - 0.5) * 60.0
	site._check_day_loan()
	check(is_equal_approx(GameState.money, 1.0), "a menos de una hora del cierre no presta (ya no alcanza a vender)")
	GameState.loan_debt = 0.0
	site.hud._update_status()
	check(not debt_row.visible, "sin deuda, ese renglón no se ve")
	await _close_site(site)
	GameState.new_game()


## La prueba de estrés de después encontró que una partida guardada antes de comprar la primera mejora no quedaba igual
## al abrirla (la migración de las partidas viejas le agregaba el contador de mejoras).
func _test_roundtrip_before_tools() -> void:
	print("-- Fase 18: guardar y abrir antes de la primera mejora")
	GameState.new_game()
	GameState.loan_debt = 7.5
	# Como la prueba de estrés: los números pasan por JSON igual que al guardar, y la hora del guardado no cuenta.
	var before: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save_dict()))
	GameState.from_save_dict(before.duplicate(true))
	var after: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save_dict()))
	var changed: Array[String] = []
	for key: String in before:
		if key != "saved_at" and JSON.stringify(before[key], "", true) != JSON.stringify(after.get(key), "", true):
			changed.append(key)
	check(changed.is_empty(), "una partida nueva sin mejoras queda igual al guardar y abrir, con la deuda del vecino (cambió: %s)" % [changed])
	# Una partida vieja sin el contador sigue contando las mejoras que ya compró.
	var old := GameState.to_save_dict()
	(old["lifetime"] as Dictionary).erase("tools_count")
	old["tool_levels"] = {"0": 2}
	GameState.from_save_dict(old)
	check(int(GameState.lifetime.get("tools_count", -1)) == 1, "una partida vieja sin el contador cuenta la mejora ya comprada")
	GameState.new_game()
