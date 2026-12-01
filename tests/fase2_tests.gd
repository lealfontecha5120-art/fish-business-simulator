extends Node
## Pruebas automáticas de la Fase 2 (la carretilla). Las ejecuta tests/test_runner.gd.

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	_test_data()
	_test_economy()
	_test_game_state()
	_test_orders_and_fish()
	await _test_street_day()


func _test_data() -> void:
	print("-- Fase 2: datos de balance y especies")
	var b := GameState.balance
	check(b != null, "se carga data/balance.tres")
	check(GameState.get_zone_species(GameState.get_zone("barrio")).size() == 6, "en Colombia hay 6 especies (mojarra, bocachico, cachama, bagre, pargo rojo y corvina)")
	for s in GameState.species:
		check(s.reference_price_per_kg > s.wholesale_price_per_kg,
			"%s: se vende más caro de lo que cuesta" % s.id)
		check(s.min_weight_kg > 0.0 and s.min_weight_kg <= s.max_weight_kg, "%s: pesos válidos" % s.id)
	check(b.hour_flow.size() == b.day_end_hour - b.day_start_hour, "hay un valor de afluencia por cada hora del día")
	check(b.prep_weights.size() == 4, "hay probabilidad para cada preparación")


func _test_economy() -> void:
	print("-- Fase 2: reglas de venta")
	var b := GameState.balance
	var happy := Economy.compute_sale(5.0, 6.0, 5.0, 0.5, 95.0, 0.1, b)
	check(happy.accepted and is_equal_approx(happy.pay, 2.5), "venta normal: paga precio × peso (2.50)")
	check(happy.tip > 0.0 and happy.reputation > 0.0, "cliente contento deja propina y sube la reputación")
	var expensive := Economy.compute_sale(7.0, 6.0, 5.0, 0.5, 95.0, 0.1, b)
	check(not expensive.accepted and expensive.reason == "too_expensive", "si el precio supera su máximo, no compra")
	var spoiled := Economy.compute_sale(5.0, 6.0, 5.0, 0.5, 10.0, 0.1, b)
	check(not spoiled.accepted and spoiled.reason == "bad_fish" and spoiled.reputation < 0.0,
		"pescado dañado: lo rechaza y baja la reputación")
	var meh := Economy.compute_sale(5.5, 6.0, 5.0, 0.5, 30.0, 0.9, b)
	check(meh.accepted and meh.tip == 0.0 and meh.satisfaction < 0.6,
		"pescado regular y mucha espera: compra pero sin propina")
	check(Economy.quality_of(85.0, b) == Economy.Quality.FRESH and Economy.quality_of(60.0, b) == Economy.Quality.GOOD
		and Economy.quality_of(30.0, b) == Economy.Quality.REGULAR and Economy.quality_of(5.0, b) == Economy.Quality.BAD,
		"umbrales de calidad: fresco ≥80, bueno ≥50, regular ≥25")
	var always_one := true
	for i in 50:
		always_one = always_one and Economy.weighted_index([0.0, 1.0, 0.0]) == 1
	check(always_one, "la selección por pesos respeta las probabilidades")


func _test_game_state() -> void:
	print("-- Fase 2: dinero, reloj y días")
	var b := GameState.balance
	var ended := []
	var on_end := func(summary: Dictionary) -> void: ended.append(summary)
	GameState.day_ended.connect(on_end)
	GameState.new_game()
	check(not GameState.day_running and is_equal_approx(GameState.money, b.starting_money),
		"partida nueva: dinero inicial, el día aún no empieza")
	GameState.start_day()
	var permit := GameState.get_zone().daily_cost
	check(is_equal_approx(GameState.money, b.starting_money - permit),
		"al empezar el día se cobra el permiso de la zona")
	check(GameState.day == 1 and GameState.format_time() == "06:00" and GameState.day_running, "empieza el día 1 a las 06:00")
	var prices_ok := true
	for s in GameState.species:
		var ratio := GameState.get_wholesale_price(s.id) / s.wholesale_price_per_kg
		prices_ok = prices_ok and ratio >= 1.0 - b.wholesale_daily_variation - 0.01 \
			and ratio <= 1.0 + b.wholesale_daily_variation + 0.01
	check(prices_ok, "precios del mayorista dentro de ±15 %")
	GameState.advance_minutes(90)
	check(GameState.format_time() == "07:30", "el reloj avanza (07:30)")
	check(GameState.passersby_per_second() > 0.0, "a esta hora pasa gente por la calle")
	check(not GameState.spend(99999.0, "fish_cost"), "no se puede gastar más de lo que se tiene")
	GameState.set_sell_price("mojarra", 999.0)
	check(GameState.get_sell_price("mojarra") <= 15.0 + 0.01, "el precio de venta tiene un máximo (3× referencia)")
	GameState.set_sell_price("mojarra", 5.0)
	GameState.reputation = 1.0
	check(is_equal_approx(GameState.reputation_flow_multiplier(), 0.5), "1 estrella = mitad de clientes")
	GameState.reputation = 5.0
	check(is_equal_approx(GameState.reputation_flow_multiplier(), 2.0), "5 estrellas = el doble de clientes")
	GameState.reputation = b.starting_reputation
	GameState.advance_minutes(24 * 60)
	check(not GameState.day_running and ended.size() == 1, "a las 14:00 termina el día y se emite el resumen")
	check(ended.size() == 1 and ended[0].has("profit"), "el resumen trae la ganancia del día")
	GameState.money = 100.0
	GameState.advance_day()
	GameState.start_day()
	check(GameState.day == 2 and is_equal_approx(GameState.money, 100.0 - permit),
		"día siguiente: día 2 y se cobra el permiso otra vez")
	GameState.day_ended.disconnect(on_end)
	GameState.day_running = false


func _test_orders_and_fish() -> void:
	print("-- Fase 2: pedidos y pescado")
	check(FishOrder.steps_for(FishOrder.Prep.WHOLE) == [FishOrder.Step.PACK], "entero: solo empacar")
	check(FishOrder.steps_for(FishOrder.Prep.CLEAN) == [FishOrder.Step.SCALE, FishOrder.Step.GUT, FishOrder.Step.PACK],
		"limpio: escamar, eviscerar, empacar")
	check(FishOrder.steps_for(FishOrder.Prep.FILLET).has(FishOrder.Step.FILLET), "filete incluye filetear")

	var mojarra := GameState.get_species("mojarra")
	var fish := FishItem.create(mojarra, 0.5, 100.0)
	add_child(fish)
	var clean := FishOrder.new("mojarra", FishOrder.Prep.CLEAN)
	check(fish.next_step_for(clean) == FishOrder.Step.SCALE, "primer paso para 'limpio' es escamar")
	fish.add_step(FishOrder.Step.SCALE)
	fish.add_step(FishOrder.Step.GUT)
	check(not fish.is_ready_for(clean), "sin empacar todavía no está listo")
	fish.add_step(FishOrder.Step.PACK)
	check(fish.is_ready_for(clean), "escamado + eviscerado + empacado = listo para 'limpio'")
	check(not fish.is_ready_for(FishOrder.new("bagre", FishOrder.Prep.CLEAN)), "no sirve para un pedido de otra especie")

	var steaks := FishItem.create(mojarra, 0.5, 100.0)
	add_child(steaks)
	steaks.add_step(FishOrder.Step.STEAKS)
	check(steaks.is_compatible_with(FishOrder.new("mojarra", FishOrder.Prep.STEAKS)), "en postas sirve para pedido de postas")
	check(not steaks.is_compatible_with(FishOrder.new("mojarra", FishOrder.Prep.FILLET)), "en postas ya no sirve para filete")

	var b := GameState.balance
	GameState.day_running = false
	GameState.weather = GameState.Weather.CLOUDY  # clima neutro (×1)
	fish.freshness = 100.0
	fish.cooled = false
	fish.decay(1.0)
	check(is_equal_approx(fish.freshness, 100.0 - b.freshness_loss_per_hour), "sin hielo pierde 6 de frescura por hora")
	fish.cooled = true
	fish.decay(1.0)
	check(is_equal_approx(fish.freshness, 100.0 - b.freshness_loss_per_hour - b.freshness_loss_per_hour_iced),
		"con hielo pierde mucho menos (1.5 por hora)")
	check(fish.get_display_name().contains("kg"), "el nombre muestra el peso")
	fish.queue_free()
	steaks.queue_free()


func _test_street_day() -> void:
	print("-- Fase 2: un día en la calle")
	GameState.game_active = false  # la escena empieza una partida nueva
	var street: Node3D = load("res://world/zones/barrio.tscn").instantiate()
	add_child(street)
	await runner.wait_physics(20)
	var cart: FishCart = street.get_node("Cart")
	var board: CuttingBoard = street.get_node("Cart/CuttingBoard")
	var spawner: CustomerSpawner = street.get_node("CustomerSpawner")
	var player: Player = street.get_node("Player")
	spawner.auto_spawn = false
	var mojarra := GameState.get_species("mojarra")

	check(cart.get_fish().is_empty() and GameState.day_running, "el día empieza con la carretilla vacía")
	check(street.get_objective_text() == tr("GOAL_BUY"), "la primera pista dice que vaya al mayorista")

	# Compras
	var money_before := GameState.money
	check(cart.buy_fish(mojarra) == FishCart.BuyResult.OK, "comprar una mojarra")
	check(GameState.money < money_before and cart.stock_of("mojarra") == 1, "la compra cobra y deja el pescado en la carretilla")
	for i in cart.capacity - 1:
		cart.buy_fish(mojarra)
	check(cart.free_slots() == 0 and cart.buy_fish(mojarra) == FishCart.BuyResult.NO_SPACE,
		"no se puede comprar con la carretilla llena (12)")
	var saved_money := GameState.money
	GameState.money = 0.1
	var test_fish: FishItem = cart.get_fish()[0]
	cart.remove_fish(test_fish)
	check(cart.buy_fish(mojarra) == FishCart.BuyResult.NO_MONEY, "no se puede comprar sin dinero")
	cart.store_fish(test_fish)
	GameState.money = saved_money
	check(cart.buy_ice() == FishCart.BuyResult.OK and is_equal_approx(cart.ice_level, 50.0), "comprar hielo (+50 %)")
	cart.buy_ice()
	check(cart.buy_ice() == FishCart.BuyResult.FULL_ICE, "no se compra hielo si ya está lleno")
	cart._process(GameState.balance.real_seconds_per_game_hour)
	check(cart.ice_level < 100.0 and test_fish.cooled, "el hielo se derrite con el tiempo y enfría el pescado guardado")

	# Menús
	street.open_menu("wholesale")
	check(street.menus["wholesale"].visible and get_tree().paused, "el menú del mayorista se abre y pausa el juego")
	street.menus["wholesale"].close()
	street.open_menu("prices")
	check(GameState.prices_reviewed, "abrir la pizarra cuenta como revisar precios")
	street.menus["prices"].close()
	check(not get_tree().paused, "cerrar los menús reanuda el juego")

	# Un cliente pide mojarra limpia
	var customer := spawner.spawn_passerby(true, "habitual")
	spawner.add_to_queue(customer, FishOrder.new("mojarra", FishOrder.Prep.CLEAN))
	customer.max_price_per_kg = 100.0
	check(spawner.get_front_order() != null and street.get_objective_text().contains(tr("FISH_MOJARRA")),
		"la pista indica qué pidió el cliente")

	var fish: FishItem = cart.get_fish()[0]
	player.interactor.grab(fish)
	check(cart.stock_of("mojarra") == 11 and player.interactor.held_item == fish, "tomar un pescado de la carretilla")
	check(board.can_receive(fish), "la tabla acepta el pescado")
	player.interactor.give_to(board)
	check(board.fish == fish and player.interactor.held_item == null, "poner el pescado en la tabla")
	check(board.needs_work() and board.get_current_step() == FishOrder.Step.SCALE, "el primer paso es escamar")
	var guard := 0
	while board.needs_work() and guard < 500:
		board.work(0.1)
		guard += 1
	check(fish.is_ready_for(spawner.get_front_order()), "manteniendo clic se completan escamar, eviscerar y empacar")
	board.interact(player)
	check(player.interactor.held_item == fish and board.fish == null, "tomar el pescado listo de la tabla")

	var served_before: int = GameState.stats["served"]
	money_before = GameState.money
	check(customer.can_receive(fish), "el cliente acepta su pedido")
	var weight := fish.weight_kg
	player.interactor.give_to(customer)
	var expected := GameState.get_sell_price("mojarra") * weight
	check(GameState.money >= money_before + expected - 0.02, "la venta suma el dinero (precio × peso)")
	check(GameState.stats["served"] == served_before + 1 and spawner.queue.is_empty(), "el cliente queda atendido y sale de la fila")

	# Pedido equivocado y pescado dañado
	var picky := spawner.spawn_passerby(true, "habitual")
	spawner.add_to_queue(picky, FishOrder.new("bagre", FishOrder.Prep.CLEAN))
	var other: FishItem = cart.get_fish()[0]
	player.interactor.grab(other)
	check(not picky.can_receive(other) and picky.get_receive_text(other) != "", "un pedido equivocado no se puede entregar")
	player.interactor.drop()
	spawner.on_customer_gave_up(picky)
	check(GameState.stats["lost"] == 1, "si se acaba la paciencia, cuenta como cliente perdido")

	var unlucky := spawner.spawn_passerby(true, "habitual")
	spawner.add_to_queue(unlucky, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	unlucky.max_price_per_kg = 100.0
	other.add_step(FishOrder.Step.PACK)
	other.freshness = 5.0
	player.interactor.grab(other)
	check(not player.interactor.give_to(unlucky) and player.interactor.held_item == other,
		"el pescado dañado se rechaza y sigue en la mano")
	check(GameState.stats["bad_fish"] == 1, "se cuenta el pescado dañado rechazado")
	player.interactor.drop()

	# Adelantar trabajo sin clientes: escamar y eviscerar, sin empacar.
	var spare: FishItem = cart.get_fish()[0]
	player.interactor.grab(spare)
	player.interactor.give_to(board)
	guard = 0
	while board.needs_work() and guard < 500:
		board.work(0.1)
		guard += 1
	check(spare.has_step(FishOrder.Step.GUT) and not spare.is_packed(), "sin clientes se adelanta la limpieza pero no se empaca")
	board.secondary_interact(player)
	check(player.interactor.held_item == spare, "clic derecho retira el pescado de la tabla")
	player.interactor.give_to(cart)
	check(cart.stock_of("mojarra") >= 1 and player.interactor.held_item == null, "el pescado limpio vuelve a la carretilla")

	# Los clientes solo piden lo que hay
	var only_mojarra := true
	for i in 40:
		var order := spawner.make_order()
		if order and order.species_id != "mojarra":
			only_mojarra = false
	check(only_mojarra, "los clientes solo piden especies que hay en la carretilla")

	# Fin del día y noche
	var freshness_before: float = cart.get_fish()[0].freshness
	GameState.advance_minutes(24 * 60)
	check(street.menus["summary"].visible and get_tree().paused, "a las 14:00 aparece el resumen del día")
	street.menus["summary"].close()
	street.start_next_day()
	check(GameState.day == 2 and GameState.day_running and not get_tree().paused, "empieza el día 2")
	check(cart.get_fish()[0].freshness < freshness_before and cart.ice_level == 0.0,
		"durante la noche el pescado pierde frescura y el hielo se derrite")

	street.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.day_running = false
