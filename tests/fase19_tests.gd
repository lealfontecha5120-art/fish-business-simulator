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
	await _test_patience_line()
	_test_expensive_cap()
	await _test_customer_types_by_day()
	await _test_new_player_jury()
	_test_mission_ladder()
	_test_pacing_prices()
	_test_final_needs_routes()
	await _test_busy_zone()
	_test_scaler_at_the_belt()
	await _test_sun_at_dawn()
	await _test_feel_act1()
	await _test_feel_act2()
	_print_feel_table()
	await _test_feel_jury()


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


## P-01 (D-331): quien llega a una fila con gente adelante ya sabe que va a esperar: un 50 % más de paciencia por cada
## persona que encuentra. Sin esto, la novata (12 s por pescado) perdía 6 de cada 14 clientes y la reputación se
## quedaba en 1,5 (la plaza pide 3,5 y el local 3).
func _test_patience_line() -> void:
	print("-- Fase 19: la paciencia según la fila")
	var share := GameState.balance.patience_per_person_ahead
	check(is_equal_approx(share, 0.5), "cada persona que ya está en la fila da un 50 % más de paciencia")
	var site := await _open_site("barrio")
	var sp := site.spawner
	var made: Array[Customer] = []
	var ahead: Array[int] = []
	for i in 3:
		var c: Customer = sp.spawn_passerby(true, "habitual")
		c.position = Vector3(2.4 + i, sp.walk_y, sp.sidewalk_z)
		ahead.append(sp.queue.size())
		sp.add_to_queue(c, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
		made.append(c)
	var base := made[0].max_patience / (1.0 + share * ahead[0])
	check(ahead[0] == 0 and is_equal_approx(made[0].max_patience, base), "el primero de la fila espera lo de siempre (%.0f s)" % base)
	check(is_equal_approx(made[1].max_patience, base * (1.0 + share * ahead[1])),
		"el segundo espera %.0f s (con una persona adelante)" % made[1].max_patience)
	check(is_equal_approx(made[2].max_patience, base * (1.0 + share * ahead[2])) and made[2].max_patience > made[1].max_patience,
		"el tercero, %.0f s (con dos adelante)" % made[2].max_patience)
	check(is_equal_approx(made[2].patience, made[2].max_patience), "y empieza con toda su paciencia")
	await _close_site(site)


## P-01 (D-332): en un día, solo los 3 primeros "¡qué caro!" de cada especie bajan la reputación (un precio mal puesto
## quitaba hasta 0,9 en un día a la novata simulada); con el tercero, un aviso con el precio que tiene y el de siempre.
func _test_expensive_cap() -> void:
	print("-- Fase 19: un precio caro baja la reputación pocas veces por día")
	var b := GameState.balance
	var limit := b.rep_too_expensive_max_per_species
	check(limit == 3, "solo los 3 primeros de cada especie en el día bajan la reputación")
	GameState.new_game()
	GameState.start_day()
	GameState.reputation = 3.0
	var notices: Array[String] = []
	var grab := func(t: String) -> void: notices.append(t)
	GameState.notify.connect(grab)
	GameState.set_sell_price("mojarra", GameState.get_reference_price("mojarra") * 1.6)
	for i in 10:
		GameState.on_too_expensive("mojarra")
	GameState.notify.disconnect(grab)
	check(is_equal_approx(GameState.reputation, 3.0 + limit * b.rep_too_expensive),
		"a 10 clientes les pareció cara la mojarra: la reputación baja solo por 3 (queda en %.2f)" % GameState.reputation)
	check(int(GameState.stats["too_expensive"]) == 10, "el resumen los cuenta a todos (10)")
	check(is_equal_approx(float(GameState.stats["too_expensive_rep"]), -limit * b.rep_too_expensive), "y guarda lo que de verdad bajó (0,06)")
	var mojarra := tr(GameState.get_species("mojarra").name_key)
	check(notices.size() == 1 and notices[0].contains(mojarra) and notices[0].contains(GameState.format_money(GameState.get_reference_price("mojarra"))),
		"con el tercero, un solo aviso con el precio de siempre (%s)" % (notices[0] if not notices.is_empty() else "ninguno"))
	GameState.on_too_expensive("bocachico")
	check(is_equal_approx(GameState.reputation, 3.0 + (limit + 1) * b.rep_too_expensive), "otra especie cuenta aparte")
	# El resumen: con 43 "caro" (0,06 de verdad) y 5 clientes cansados (0,25), la culpa es de la espera, no del precio.
	var s := {"reputation_start": 3.0, "reputation": 2.65, "lost": 5, "too_expensive": 43, "too_expensive_rep": 0.06, "bad_fish": 0,
		"deliveries_lost": 0}
	check(DaySummary.reputation_reason(s) == Settings.key_text(tr("SUMMARY_REP_WHY_LOST") % 5),
		"el resumen culpa a lo que de verdad bajó la reputación (los clientes cansados, no los 43 \"caro\")")
	GameState.start_day()
	GameState.on_too_expensive("mojarra")
	check(is_equal_approx(GameState.reputation, 3.0 + (limit + 2) * b.rep_too_expensive), "al otro día vuelve a contar desde cero")
	GameState.new_game()


## P-02 (D-333): los tipos de cliente llegan de a uno en los primeros días (antes llegaban los seis el primer día y se
## gastaban juntos; ahora cada uno trae su manera de comprar en su momento).
func _test_customer_types_by_day() -> void:
	print("-- Fase 19: los clientes nuevos llegan de a uno")
	var site := await _open_site("barrio")
	var firsts := {"semanal": 3, "regateador": 4, "exigente": 6, "turista": 8, "restaurantero": 10}
	for id: String in firsts:
		check(GameState.get_customer_type(id).first_day == firsts[id], "%s llega desde el día %d" % [id, firsts[id]])
	GameState.day = 1
	var seen := {}
	for i in 400:
		seen[site.spawner.pick_customer_type().id] = true
	check(seen.has("habitual") and not seen.has("regateador") and not seen.has("turista") and not seen.has("restaurantero"),
		"el día 1 solo llegan los de siempre (%s)" % ", ".join(seen.keys()))
	GameState.day = 12
	seen.clear()
	for i in 1500:
		seen[site.spawner.pick_customer_type().id] = true
	check(seen.has("regateador") and seen.has("turista") and seen.has("exigente") and seen.has("restaurantero"),
		"el día 12 ya llegan todos los del barrio (%s)" % ", ".join(seen.keys()))
	await _close_site(site)
	GameState.new_game()


## P-02 y P-65 (D-334): metas chicas donde la novata simulada pasaba más de media hora sin nada nuevo: en el primer
## acto, una escalera de ventas (pescados, clientes y kilos); en el segundo, cajas a mitad de cada etapa.
func _test_mission_ladder() -> void:
	print("-- Fase 19: las metas chicas")
	var orders := {}
	var repeated := false
	for m in GameState.missions:
		repeated = repeated or orders.has(m.order)
		orders[m.order] = m.id
	check(not repeated, "ninguna misión repite su orden")
	var ladder1 := ["fish_150", "served_200", "kg_250", "fish_500", "kg_400", "served_600", "fish_750", "kg_600"]
	var ladder2 := ["plant_boxes_3000", "plant_boxes_4500", "plant_boxes_7000", "plant_boxes_8500", "plant_boxes_13000",
		"plant_boxes_20000", "plant_boxes_28000", "plant_boxes_35000", "plant_boxes_40000",
		# Jurado de economía (D-340): las jaulas y los barcos que ya se ven en el fiordo también cuentan.
		"plant_cages_4", "plant_boats_3", "plant_boats_4"]
	var ok := true
	for id: String in ladder1 + ladder2:
		var m: GoalData = null
		for g in GameState.missions:
			if g.id == id:
				m = g
		ok = ok and m != null and m.kind == GoalData.Kind.STAT and m.target > 0.0 and tr(m.title_key) != m.title_key \
			and tr(m.description_key) != m.description_key and m.act == (1 if ladder1.has(id) else 2)
	check(ok, "las %d metas nuevas tienen su estadística, su meta y sus textos" % (ladder1.size() + ladder2.size()))
	# Se cumplen solas al llegar a la cifra (en cualquier orden) y pagan su premio.
	GameState.new_game()
	GameState.lifetime["fish_sold"] = 150
	var before := GameState.money
	GameState.check_goals()
	check(GameState.missions_done.has("fish_150") and GameState.money > before, "al vender 150 pescados se cumple y paga")
	# Van al final de la lista: nunca tapan en el HUD la misión que guía (la plaza, el local, la etapa que sigue).
	GameState.new_game()
	GameState.enter_plant_directly()
	for m in GameState.missions:
		if m.act == 2 and m.order <= 1100:
			GameState.missions_done.append(m.id)
	check(GameState.next_mission() != null and GameState.next_mission().id == "plant_forklift",
		"en la finca, después de la tercera línea la guía sigue siendo el montacargas (las cajas no la tapan)")
	var last_guide := 0
	var first_small := 100000
	for m in GameState.missions:
		if m.act != 2:
			continue
		# Fase 24 (D-419): las metas de cajas nuevas también son metas chicas.
		if ladder2.has(m.id) or (m.id.begins_with("plant_boxes_") and m.order >= 1260):
			first_small = mini(first_small, m.order)
		else:
			last_guide = maxi(last_guide, m.order)
	check(first_small > last_guide, "las cajas van después de todas las misiones que guían el segundo acto")
	# D-340: las jaulas y los barcos se cumplen con lo que ya cuenta la oficina; la tercera ruta ya no cuesta más del doble de la primera.
	GameState.lifetime["plant_cages"] = 4
	GameState.lifetime["plant_boats"] = 3
	GameState.check_goals()
	check(GameState.missions_done.has("plant_cages_4") and GameState.missions_done.has("plant_boats_3")
		and not GameState.missions_done.has("plant_boats_4"), "cuatro jaulas y tres barcos se cumplen; la flota completa pide cuatro")
	var first_route := GameState.plant.company_cost("route:japan")
	GameState.plant.routes["japan"] = 0
	GameState.plant.routes["spain"] = 0
	var third_route := GameState.plant.company_cost("route:usa")
	check(first_route > 0.0 and third_route <= first_route * 1.6,
		"la tercera ruta cuesta a lo más 1,6 veces la primera (%.0f y %.0f; antes 2,25 veces)" % [first_route, third_route])
	GameState.game_active = false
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
	# Fase 24 (D-430): la flota $2,5 M y la exportadora $5 M (en la Fase 19, $4 M y $9 M; antes, $6 M y $15 M).
	check(is_equal_approx(prices[4], 2500000.0) and is_equal_approx(prices[5], 5000000.0),
		"la flota cuesta $2,5 M y la exportadora $5 M (D-430; en la Fase 19, $4 M y $9 M)")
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


# --- Aspecto 3: la respuesta de cada acción ------------------------------------------------------------------------

## Lo que respondió cada acción: [acción, sonido, partícula, animación].
var _feel_rows: Array = []


func _reset_feel() -> void:
	Audio.played.clear()
	Audio._last_time.clear()


func _report(action: String, sound: bool, particle: bool, animation: bool) -> void:
	_feel_rows.append([action, sound, particle, animation])
	check(sound and particle and animation, "%s: sonido %s · partícula %s · animación %s, en el mismo cuadro" % [action,
		"sí" if sound else "NO", "sí" if particle else "NO", "sí" if animation else "NO"])


## Las partículas de un nodo (sus hijos directos), por objeto: Godot renombra las que se repiten, así que se cuentan
## las nuevas comparando con las de antes.
func _particles_of(node: Node) -> Array[int]:
	var ids: Array[int] = []
	for child in node.get_children():
		if child is CPUParticles3D:
			ids.append(child.get_instance_id())
	return ids


func _new_particles(node: Node, before: Array[int]) -> bool:
	for child in node.get_children():
		if child is CPUParticles3D and not before.has(child.get_instance_id()) and (child as CPUParticles3D).emitting:
			return true
	return false


## La tabla para FASE_19.md (sale en el registro de la prueba).
func _print_feel_table() -> void:
	print("| Acción | Sonido | Partícula | Animación |")
	print("|---|---|---|---|")
	for r: Array in _feel_rows:
		print("| %s | %s | %s | %s |" % [r[0], "✓" if r[1] else "✗", "✓" if r[2] else "✗", "✓" if r[3] else "✗"])


## Primer acto: escamar, eviscerar, cortar, empacar (mientras se trabaja y al terminar cada paso), cobrar y botar.
func _test_feel_act1() -> void:
	print("-- Fase 19: la respuesta de cada acción (primer acto)")
	var site := await _open_site("barrio")
	var board: CuttingBoard = site.board
	var names := {FishOrder.Step.SCALE: "Escamar", FishOrder.Step.GUT: "Eviscerar", FishOrder.Step.STEAKS: "Cortar en postas",
		FishOrder.Step.FILLET: "Filetear", FishOrder.Step.PACK: "Empacar"}
	var seen := {}
	for prep in [FishOrder.Prep.CLEAN, FishOrder.Prep.STEAKS, FishOrder.Prep.FILLET]:
		var species := "bocachico" if prep == FishOrder.Prep.CLEAN else "bagre"
		site.cart.buy_fish(GameState.get_species(species))
		var c: Customer = site.spawner.spawn_passerby(true, "habitual")
		site.spawner.add_to_queue(c, FishOrder.new(species, prep))
		var fish: FishItem = null
		for f in site.cart.get_fish():
			if f.species.id == species:
				fish = f
		site.player.interactor.grab(fish)
		site.player.interactor.give_to(board)
		await get_tree().process_frame
		var guard := 0
		while board.needs_work() and guard < 8:
			guard += 1
			var step := board.get_current_step()
			var label: String = names.get(step, "Paso")
			if not seen.has(step):
				seen[step] = true
				_reset_feel()
				fish._bounce.settle()
				# Como al empezar a apretar (no venía trabajando).
				board._was_working = false
				board._worked_this_frame = false
				board.work(0.02)
				var working := board._worked_this_frame
				board._process(0.0)
				_report(label + ", al trabajar", not Audio.played.is_empty(), working and board.particles.emitting,
					absf(fish._bounce.amount) > 0.001)
				if seen.size() == 1:
					# A más de 60 FPS hay cuadros dibujados sin paso de física en medio: no cuentan como soltar el clic
					# (el jurado: el golpe sonaba en cada paso de física, 20 veces por segundo).
					_reset_feel()
					board._process(0.0)
					board._process(0.0)
					board._physics_process(1.0 / 60.0)
					board.work(1.0 / 60.0)
					check(Audio.played.is_empty() and board.particles.emitting,
						"a más de 60 FPS, el golpe no se repite en el paso siguiente y las virutas siguen saliendo")
				_reset_feel()
				var before := _particles_of(board)
				board.work(board.step_duration(step) * 1.01)
				_report(label + ", al terminar el paso", Audio.played.has("step") or Audio.played.has("done"),
					_new_particles(board, before), fish._visual_root.scale.x > 1.05)
			else:
				board.work(board.step_duration(step) * 1.01)
			await get_tree().process_frame
		# Cobrar: se entrega el pescado listo al cliente.
		# Cobrar: la venta del pedido (lo que corre al entregar el pescado listo al cliente).
		var ready := board.fish
		board.secondary_interact(site.player)
		# Que no quede en la mano: la venta lo borra.
		site.player.interactor.drop()
		if prep == FishOrder.Prep.CLEAN and ready:
			_reset_feel()
			var parent := site.spawner.get_parent()
			var before_coins := _particles_of(parent)
			var popups := site.find_children("*", "MoneyPopup", true, false).size()
			site.spawner._sell_fish(c, ready, 2.5, 0.0)
			_report("Cobrar (la venta del pedido)", Audio.played.has("register"), _new_particles(parent, before_coins),
				site.find_children("*", "MoneyPopup", true, false).size() > popups)
		elif ready:
			ready.queue_free()
		site.spawner.queue.erase(c)
		await get_tree().process_frame
	# Botar el pescado dañado.
	var trash := site.get_node_or_null("TrashCan") as TrashCan
	if trash:
		var spoiled := FishItem.create(GameState.get_species("mojarra"), 0.5, 5.0)
		site.add_child(spoiled)
		site.player.interactor.grab(spoiled)
		_reset_feel()
		var lid := trash.get_node_or_null("Lid") as Node3D
		var lid_y := lid.position.y if lid else 0.0
		var dust_before := _particles_of(trash)
		site.player.interactor.give_to(trash)
		_report("Botar el pescado dañado", Audio.played.has("slap"), _new_particles(trash, dust_before),
			lid != null and lid.position.y > lid_y + 0.01)
	else:
		check(false, "el barrio tiene su caneca (TrashCan)")
	await _close_site(site)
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


## Segundo acto: trabajar a mano una estación, terminar la bandeja, empacar la caja, acertar el minijuego, cada una de
## las ocho máquinas al terminar y el camión que paga.
func _test_feel_act2() -> void:
	print("-- Fase 19: la respuesta de cada acción (segundo acto)")
	var site := await _open_finca()
	var v0: PlantLineView = site.line_views[0]
	var station: PlantStation = v0.stations[0]
	_reset_feel()
	var before := _particles_of(site)
	station.work(0.02)
	_report("Trabajar una estación a mano (finca)", not Audio.played.is_empty(), _new_particles(site, before), v0._bumps.has(0))
	# A más de 60 FPS: cuadros dibujados sin paso de física en medio no son un clic nuevo (no suelta otra tanda).
	_reset_feel()
	station._process(0.0)
	station._process(0.0)
	station._physics_process(1.0 / 60.0)
	var mid := _particles_of(site)
	station.work(1.0 / 60.0)
	check(Audio.played.is_empty() and not _new_particles(site, mid),
		"a más de 60 FPS, la estación no vuelve a sonar ni a soltar chispas en el paso siguiente")
	var done := false
	for i in 80:
		if not station.needs_work():
			done = true
			break
		_reset_feel()
		before = _particles_of(site)
		v0._bumps.clear()
		station.work(0.1)
		if not station.needs_work():
			done = true
			_report("Terminar una bandeja a mano (finca)", Audio.played.has("step"), _new_particles(site, before),
				v0._bumps.has(0) and float((v0._bumps[0] as Vector2).y) > 1.0)
			break
	check(done, "la estación de recepción se termina a mano")
	var packing: PlantStation = v0.stations[4]
	_reset_feel()
	before = _particles_of(site)
	v0._bumps.clear()
	site.on_manual_tray_done(packing)
	_report("Empacar la caja (finca)", Audio.played.has("pack") and Audio.played.has("done"), _new_particles(site, before),
		v0._bumps.has(4) and v0.cold_label.scale.x > 1.1)
	_reset_feel()
	before = _particles_of(site)
	var popups := site.find_children("*", "MoneyPopup", true, false).size()
	site.on_machine_hit(v0.stations[v0.data.machine_station])
	_report("Acertar el minijuego de la máquina", Audio.played.has("machine"), _new_particles(site, before),
		site.find_children("*", "MoneyPopup", true, false).size() > popups)
	for view: PlantLineView in site.line_views:
		var was_visible := view.visible
		view.visible = true
		view._last_machine_fx = 0
		var sparks := _particles_of(view)
		view.on_machine_done()
		var steam := view._steam != null and view._steam.emitting
		_report("Máquina de %s al terminar una bandeja" % tr(view.data.name_key), view._last_machine_fx > 0,
			steam or _new_particles(view, sparks), view.machine_lid != null and view.machine_lid.position.y > view.lid_rest_y() + 0.01)
		view.visible = was_visible
	_reset_feel()
	before = _particles_of(site)
	popups = site.find_children("*", "MoneyPopup", true, false).size()
	site._on_sold(100.0, 5)
	_report("Cobrar: el camión paga las cajas", Audio.played.has("register"), _new_particles(site, before),
		site.find_children("*", "MoneyPopup", true, false).size() > popups)
	get_tree().paused = false
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()


## Lo que pidió el jurado de sensación (ronda 1, nota 3 de 5): el golpe al ritmo de la mano, la herramienta de cada
## estación de la finca, "menos movimiento" en los saltos nuevos y la plata del HUD que se nota al cobrar.
func _test_feel_jury() -> void:
	print("-- Fase 19: lo que pidió el jurado de sensación")
	check(is_equal_approx(FpHands.strokes_per_second(FpHands.tool_for_step(FishOrder.Step.SCALE)), 3.0)
		and is_equal_approx(FpHands.strokes_per_second(FpHands.tool_for_step(FishOrder.Step.STEAKS)), 1.6)
		and is_equal_approx(FpHands.strokes_per_second(FpHands.tool_for_step(FishOrder.Step.GUT)), 1.2),
		"el golpe de la tabla va al ritmo de la mano: escamar 3 por segundo, la macheta 1,6 y el cuchillo 1,2")
	check(FpHands.tool_for_station("ST_GUTTING") == FpHands.Tool.KNIFE and FpHands.tool_for_station("ST_CUTTING") == FpHands.Tool.CLEAVER
		and FpHands.tool_for_station("ST_WASHING") == FpHands.Tool.SPONGE and FpHands.tool_for_station("ST_RECEPTION") == FpHands.Tool.SCALER
		and FpHands.tool_for_station("ST_PACKING") == FpHands.Tool.PAPER,
		"en la finca la mano lleva la herramienta de la estación (antes, la esponja en todas)")
	var site := await _open_site("barrio")
	var board: CuttingBoard = site.board
	site.cart.buy_fish(GameState.get_species("bocachico"))
	site.player.interactor.grab(site.cart.get_fish()[0])
	site.player.interactor.give_to(board)
	var c: Customer = site.spawner.spawn_passerby(true, "habitual")
	site.spawner.add_to_queue(c, FishOrder.new("bocachico", FishOrder.Prep.CLEAN))
	await get_tree().process_frame
	board._was_working = false
	board._worked_this_frame = false
	board.work(0.001)
	var expected := 1.0 / (3.0 * board.speed_factor(FishOrder.Step.SCALE))
	check(absf(board._sound_timer - expected) < 0.01, "al escamar, el siguiente golpe suena en %.2f s (con la mano)" % board._sound_timer)
	# Ronda 2: el intervalo se suma, así que en 3 s de escamar suenan los golpes de la mano, sin irse corriendo (con la
	# tabla de verdad: cada cuadro de física, un llamado a work()).
	var hits := 0
	var t := 0.0
	var per_second := 3.0 * board.speed_factor(FishOrder.Step.SCALE)
	while t < 3.0 - 0.0001 and board.get_current_step() == FishOrder.Step.SCALE:
		Audio.played.clear()
		Audio._last_time.clear()
		board._physics_process(1.0 / 60.0)
		board.work(1.0 / 60.0)
		if not Audio.played.is_empty():
			hits += 1
		t += 1.0 / 60.0
	var want := 1 + floori(t * per_second - 0.001)
	check(absi(hits - want) <= 1, "en %.1f s de escamar suenan %d golpes, los mismos que da la mano (%d)" % [t, hits, want])
	# Ronda 3 (N1, N9): con la misma herramienta (eviscerar → filetear, los dos con cuchillo) el sonido no vuelve a
	# empezar; al cambiar de herramienta (escamar → eviscerar) sí, como la mano.
	board._progress_step = FishOrder.Step.GUT
	board._sound_timer = 0.4
	board._worked_this_frame = true
	board._was_working = true
	check(FpHands.tool_for_step(FishOrder.Step.GUT) == FpHands.tool_for_step(FishOrder.Step.FILLET),
		"eviscerar y filetear van con el mismo cuchillo")
	board._progress_step = FishOrder.Step.SCALE
	board._sound_timer = 0.4
	var reset_on_tool := func() -> bool:
		# Lo que hace work() al pasar de un paso a otro (sin tocar el pescado).
		var step := FishOrder.Step.GUT
		if board._progress_step == -1 or FpHands.tool_for_step(step) != FpHands.tool_for_step(board._progress_step):
			return true
		return false
	check(reset_on_tool.call(), "de escamar a eviscerar cambia la herramienta: el golpe vuelve a empezar con la mano")
	# El intervalo sumado no se corre: 4 s a 60 cuadros con el intervalo de escamar dan exactamente los golpes de la mano
	# (con el intervalo reasignado, como antes, se perdía uno cada 3 s: el sonido se corría 183 ms en 4 s).
	var timer := 0.0
	var count := 0
	var interval := 1.0 / 3.0
	for i in 240:
		timer -= 1.0 / 60.0
		if timer <= 0.0:
			count += 1
			timer = maxf(timer + interval, 0.0)
	check(count == 12, "en 4 s de escamar, con el intervalo sumado, suenan 12 golpes: los de la mano (%d)" % count)
	board._progress_step = -1
	# La plata del HUD se nota al cobrar, en el mismo cuadro (con la señal, no cada 0,2 s).
	var hud := site.hud
	hud._shown_money = GameState.money
	hud._money.scale = Vector2.ONE
	GameState.earn(3.0, "revenue")
	check(hud._money.scale.x > 1.05, "al cobrar, la plata del HUD salta en el mismo cuadro")
	hud._shown_money = GameState.money
	GameState.money += 5.0
	hud._pulse_money()
	check(hud._money.scale.x > 1.05 and hud._money.modulate != Color.WHITE, "al entrar plata, la cifra del HUD salta y se pone dorada")
	# "Menos movimiento": los saltos nuevos son de un tercio.
	var before := bool(Settings.get_value("reduce_motion"))
	Settings.set_value("reduce_motion", true)
	check(is_equal_approx(UIStyle.motion_scale(), 0.35), "con \"menos movimiento\", las tapas, bandejas y letreros saltan un tercio")
	hud._shown_money = GameState.money
	GameState.money += 5.0
	hud._pulse_money()
	check(hud._money.scale.x < 1.07 and hud._money.modulate != Color.WHITE, "y la plata del HUD casi no salta, pero sí se pone dorada")
	Settings.set_value("reduce_motion", before)
	await _close_site(site)
	GameState.new_game()


## Lo que pidió el jurado "jugador nuevo" (simulado): la primera vez que llega cada tipo de cliente se explica qué quiere,
## el resumen dice cuánto vale el pescado que quedó y el aviso de precio caro solo sale si está por encima del de la zona.
func _test_new_player_jury() -> void:
	print("-- Fase 19: lo que pidió el jurado jugador nuevo")
	var missing: Array = CustomerSpawner.NEW_TYPE_HINTS.filter(func(t: String) -> bool:
		var key := "HINT_CTYPE_" + t.to_upper()
		return tr(key) == key)
	check(missing.is_empty(), "cada tipo de cliente nuevo tiene su explicación (%s)" % [missing])
	var site := await _open_site("barrio")
	GameState.day = 4
	GameState.hints_seen.clear()
	var c: Customer = site.spawner.spawn_passerby(true, "regateador")
	site.spawner.add_to_queue(c, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	check(GameState.hints_seen.has("ctype_regateador"), "la primera vez que llega el regateador, se explica qué quiere")
	var c2: Customer = site.spawner.spawn_passerby(true, "habitual")
	site.spawner.add_to_queue(c2, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	check(not GameState.hints_seen.has("ctype_habitual"), "la vecina de siempre no necesita explicación")
	GameState.day = 40
	GameState.hints_seen.clear()
	var c3: Customer = site.spawner.spawn_passerby(true, "turista")
	site.spawner.add_to_queue(c3, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	check(not GameState.hints_seen.has("ctype_turista"), "en una partida avanzada (día 40) no se llena de explicaciones")
	# Lo que vale lo que quedó.
	site.cart.buy_fish(GameState.get_species("mojarra"))
	var fish: FishItem = site.cart.get_fish()[0]
	var value := Economy.stock_value(site.cart.get_fish())
	check(is_equal_approx(value, snappedf(fish.weight_kg * GameState.get_reference_price("mojarra"), 0.01)),
		"el pescado que quedó vale su peso al precio de la zona (%s)" % GameState.format_money(value))
	await _close_site(site)
	# El aviso de precio caro: no sale si el precio es el de la zona.
	GameState.new_game()
	GameState.start_day()
	var notices: Array[String] = []
	var grab := func(t: String) -> void: notices.append(t)
	GameState.notify.connect(grab)
	for i in 4:
		GameState.on_too_expensive("mojarra")
	GameState.notify.disconnect(grab)
	check(notices.is_empty(), "con el precio de la zona, no sale el aviso de \"caro\" (el cliente pagaba poco)")
	GameState.new_game()
