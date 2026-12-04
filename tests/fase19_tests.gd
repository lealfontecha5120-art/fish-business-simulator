extends Node
## Pruebas de la Fase 19 (la sensación al trabajar, el ritmo y la economía): el pozo de la reputación (P-01), el ritmo
## de los dos actos (P-02, P-12, P-14, P-65), la plaza (P-29), el escamador en la banda (P-13), el sol continuo (P-64) y
## la respuesta de cada acción del trabajo (aspecto 3).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	print("== Pruebas de la Fase 19 ==")
	_test_reputation_pit()
	_test_pacing_prices()
	_test_final_needs_routes()
	await _test_busy_zone()
	_test_scaler_at_the_belt()
	await _test_sun_at_dawn()


## P-01: un cliente cansado quita la mitad que antes; de noche, una reputación baja se recupera un poco; y la misión
## de la primera mejora ($30) va antes que la de la reputación 3.
func _test_reputation_pit() -> void:
	print("-- Fase 19: el pozo de la reputación")
	var b := GameState.balance
	check(is_equal_approx(b.rep_lost_customer, -0.05), "un cliente que se cansa de esperar quita 0,05 (antes 0,10)")
	# Con lo que gana cada venta (0,01 a 0,025), la reputación aguanta perder hasta 1 de cada 3 o 4 clientes.
	var break_even: float = b.rep_ok / (b.rep_ok - b.rep_lost_customer)
	check(break_even >= 0.15, "con ventas regulares, la reputación no baja hasta perder el %d %% de los clientes" % roundi(break_even * 100))
	GameState.new_game()
	GameState.zone_id = "barrio"
	GameState.cart_state["fish"] = [{"species": "mojarra", "weight": 0.5, "freshness": 95.0, "steps": []}]
	GameState.reputation = 0.0
	GameState.advance_day("barrio")
	check(is_equal_approx(GameState.reputation, b.rep_recovery_target * b.rep_recovery_share),
		"de noche, desde 0 la reputación sube %.2f" % (b.rep_recovery_target * b.rep_recovery_share))
	GameState.reputation = 2.0
	GameState.advance_day("barrio")
	check(is_equal_approx(GameState.reputation, 2.0 + (b.rep_recovery_target - 2.0) * b.rep_recovery_share), "desde 2,0 sube un poco (2,05)")
	GameState.reputation = 3.0
	GameState.advance_day("barrio")
	check(is_equal_approx(GameState.reputation, 3.0), "desde %.1f o más no cambia" % b.rep_recovery_target)
	# Las misiones: después de las primeras ventas, la mejora de $30 (que sí se alcanza), y después la reputación 3.
	GameState.new_game()
	GameState.missions_done.append("first_sales")
	check(GameState.next_mission() != null and GameState.next_mission().id == "first_tool",
		"después de las primeras ventas, la próxima misión es comprar la primera mejora")
	GameState.missions_done.append("first_tool")
	check(GameState.next_mission() != null and GameState.next_mission().id == "reputation_3", "y después, la reputación 3")
	GameState.new_game()


func _open_site(zone: String) -> WorkSite:
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = zone
	if not GameState.unlocked_zones.has(zone):
		GameState.unlocked_zones.append(zone)
	var site: WorkSite = load(GameState.get_zone(zone).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	site.spawner.auto_spawn = false
	return site


func _close_site(site: Node) -> void:
	get_tree().paused = false
	remove_child(site)
	site.queue_free()
	await get_tree().process_frame


## P-14 y P-02: el local y la casa más baratos (y el premio de la casa); P-12: la flota y la exportadora más baratas.
func _test_pacing_prices() -> void:
	print("-- Fase 19: los precios del ritmo")
	check(is_equal_approx(GameState.get_local("local_esperanza").price, 300.0), "el primer local cuesta $300 (antes $400)")
	check(is_equal_approx(GameState.get_local("casa_esperanza").price, 1000.0), "la casa cuesta $1.000 (antes $1.200)")
	var home_mission: GoalData = null
	for m in GameState.missions:
		if m.id == "home":
			home_mission = m
	check(home_mission != null and is_equal_approx(home_mission.reward, 100.0), "el premio de la casa propia es $100 (antes $120)")
	var prices := GameState.plant_balance.stage_prices
	check(is_equal_approx(prices[4], 4000000.0) and is_equal_approx(prices[5], 9000000.0),
		"la flota cuesta $4 M y la exportadora $9 M (antes $6 M y $15 M)")
	var growing := true
	for i in range(1, prices.size()):
		growing = growing and prices[i] > prices[i - 1]
	check(growing, "cada etapa sigue costando más que la anterior")


## P-12: el final pide también las tres rutas de exportación (antes llegaba al comprar la exportadora y sus rutas se
## estrenaban con el juego ya terminado).
func _test_final_needs_routes() -> void:
	print("-- Fase 19: el final pide las tres rutas")
	var bal := GameState.plant_balance
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	var p := GameState.plant
	p.stage = 4
	for li in p.lines.size():
		p.open_line(li)
	p.stage = 6
	GameState.start_day()
	GameState.earn(bal.final_day_profit + 1000.0, "plant_sales")
	GameState.end_day()
	check(not bool(GameState.company.get("final", false)), "con la exportadora pero sin las rutas, un gran día todavía no es el final")
	for r: Dictionary in Plant.ROUTES:
		p.routes[str(r.id)] = 0
	GameState.start_day()
	GameState.earn(bal.final_day_profit + 1000.0, "plant_sales")
	GameState.end_day()
	check(bool(GameState.company.get("final", false)), "con las %d rutas abiertas, sí" % Plant.ROUTES.size())
	check(tr("OFFICE_FINAL_ROUTES") != "OFFICE_FINAL_ROUTES" and tr("HOWTO_FINAL").contains("rutas"),
		"la oficina y \"Cómo jugar\" dicen que el final pide las rutas")
	GameState.new_game()


## P-29: la primera vez en una calle con más gente que el barrio, la explicación; y si la reputación baja tres días
## seguidos fuera del barrio, el resumen sugiere volver.
func _test_busy_zone() -> void:
	print("-- Fase 19: la plaza avisa")
	var site := await _open_site("plaza")
	GameState.hints_seen.erase("busy_zone")
	GameState.day_running = true
	site._on_objective_tick()
	check(GameState.hints_seen.has("busy_zone"), "el primer día en la plaza explica que se le pueden juntar los clientes")
	await _close_site(site)
	site = await _open_site("barrio")
	GameState.hints_seen.erase("busy_zone")
	GameState.day_running = true
	site._on_objective_tick()
	check(not GameState.hints_seen.has("busy_zone"), "en el barrio no")
	await _close_site(site)
	GameState.new_game()
	GameState.unlocked_zones.append("plaza")
	GameState.history.clear()
	for rep in [3.0, 2.8, 2.6, 2.4]:
		GameState.history.append({"day": GameState.history.size() + 1, "place": "plaza", "mode": "", "reputation": rep})
	check(DaySummary.rep_falling_away_from_barrio(), "tres días bajando en la plaza: sugiere volver al barrio")
	GameState.history[2]["reputation"] = 2.9
	check(not DaySummary.rep_falling_away_from_barrio(), "si un día subió, no")
	GameState.history[2]["reputation"] = 2.6
	GameState.history[3]["place"] = "barrio"
	check(not DaySummary.rep_falling_away_from_barrio(), "si el último fue en el barrio, no")
	GameState.new_game()


## P-13: en la banda de la finca, el escamador acelera las estaciones de limpiar el pescado (antes no hacía nada).
func _test_scaler_at_the_belt() -> void:
	print("-- Fase 19: el escamador en la banda")
	GameState.new_game()
	var site_script: GDScript = load("res://world/tycoon/plant_site.gd")
	var site: Node = site_script.new()
	GameState.tool_levels[ToolData.Category.SCALER] = 3
	var work := GameState.work_speed_multiplier()
	var scaler: float = GameState.tool_effect("scale_speed")
	check(scaler > 1.0 and is_equal_approx(site.manual_multiplier("ST_RECEPTION"), scaler * work)
		and is_equal_approx(site.manual_multiplier("ST_WASHING"), scaler * work),
		"con el escamador eléctrico, recibir y lavar van %.1f veces más rápido" % scaler)
	check(is_equal_approx(site.manual_multiplier("ST_GUTTING"), maxf(GameState.tool_effect("cut_speed"), 1.0) * work),
		"eviscerar sigue con el cuchillo")
	GameState.tool_levels[ToolData.Category.KNIFE] = 4
	check(site.manual_multiplier("ST_RECEPTION") >= GameState.tool_effect("cut_speed") * work - 0.001,
		"en las de limpiar sirve la mejor de las dos herramientas (nada se pone más lento)")
	site.free()
	GameState.new_game()


## P-64: al amanecer (sombras largas) el sol se mueve de a un cuarto de minuto de juego; el resto del día, de a uno.
func _test_sun_at_dawn() -> void:
	print("-- Fase 19: el sol al amanecer")
	var site := await _open_site("barrio")
	var cycle: DayCycle = site.day_cycle
	GameState.day_running = false
	GameState.time_minutes = 6.5 * 60.0
	cycle.apply_weather()
	var start := cycle.sun.global_basis
	GameState.time_minutes = 6.5 * 60.0 + 0.1
	cycle._update_sun()
	var tiny := cycle.sun.global_basis
	GameState.time_minutes = 6.5 * 60.0 + 0.26
	cycle._update_sun()
	var quarter := cycle.sun.global_basis
	check(start.is_equal_approx(tiny) and not start.is_equal_approx(quarter),
		"a las 6:30 el sol se mueve al cuarto de minuto (antes, al minuto: la sombra saltaba unos 55 cm)")
	GameState.time_minutes = 9.0 * 60.0
	cycle._update_sun()
	var nine := cycle.sun.global_basis
	GameState.time_minutes = 9.0 * 60.0 + 0.3
	cycle._update_sun()
	check(nine.is_equal_approx(cycle.sun.global_basis), "a las 9:00 sigue de a un minuto (D-232: menos trabajo para la tarjeta)")
	await _close_site(site)
	GameState.new_game()
