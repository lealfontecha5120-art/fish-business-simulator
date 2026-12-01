extends Node
## Pruebas automáticas de la Fase 3 (economía, zonas y clientes). Las ejecuta tests/test_runner.gd.

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	_test_data()
	_test_calendar_and_weather()
	_test_market_news()
	_test_zones()
	_test_cart_state()
	_test_simulator()
	await _test_customer_types()
	await _test_events()
	await _test_plaza()


func _test_data() -> void:
	print("-- Fase 3: datos de zonas y tipos de cliente")
	check(GameState.zones.size() >= 2 and GameState.zones[0].id == "barrio", "hay zonas y el barrio va primero")
	for z in GameState.zones:
		check(ResourceLoader.exists(z.scene_path), "%s: la escena existe" % z.id)
		var all_known := true
		for type_id in z.customer_weights:
			all_known = all_known and GameState.get_customer_type(type_id) != null
		check(all_known, "%s: todos sus tipos de cliente existen" % z.id)
	check(GameState.customer_types.size() >= 5, "hay al menos 5 tipos de cliente")
	var b := GameState.balance
	check(b.weekday_flow.size() == 7 and b.weather_weights.size() == 3 and b.weather_flow.size() == 3
		and b.weather_decay.size() == 3 and b.weather_ice_melt.size() == 3, "tablas de calendario y clima completas")


func _test_calendar_and_weather() -> void:
	print("-- Fase 3: calendario y clima")
	GameState.new_game()
	check(GameState.get_weekday() == 0 and GameState.get_weekday_name() == tr("DAY_MON"), "el día 1 es lunes")
	check(GameState.get_weekday(5) == 4 and GameState.is_weekend(6) and not GameState.is_weekend(5),
		"el día 5 es viernes y el 6 es sábado (fin de semana)")
	GameState.time_minutes = 8 * 60
	GameState.weather = GameState.Weather.SUNNY
	var sunny := GameState.passersby_per_second()
	var sunny_decay := GameState.decay_multiplier()
	GameState.weather = GameState.Weather.RAIN
	check(GameState.passersby_per_second() < sunny, "con lluvia pasa menos gente")
	GameState.weather = GameState.Weather.CLOUDY
	check(sunny_decay > GameState.decay_multiplier(), "con sol el pescado se daña más rápido")
	GameState.day = 4
	var thursday := GameState.calendar_flow_multiplier()
	GameState.day = 5
	check(GameState.calendar_flow_multiplier() > thursday, "el viernes sale más gente a comprar pescado")
	GameState.day = 1
	GameState.forecast = GameState.Weather.RAIN
	GameState.advance_day()
	check(GameState.weather == GameState.Weather.RAIN and GameState.day == 2, "el pronóstico de ayer es el clima de hoy")
	var morning := DayCycle.sun_vector_for_hour(6.5)
	var noon := DayCycle.sun_vector_for_hour(12.0)
	var afternoon := DayCycle.sun_vector_for_hour(14.0)
	check(morning.x > 0.0 and afternoon.x < 0.0 and noon.y > morning.y and noon.y > afternoon.y,
		"el sol sale por el este, sube al mediodía y baja hacia el oeste")


func _test_market_news() -> void:
	print("-- Fase 3: noticias del mayorista")
	var b := GameState.balance
	GameState.new_game()
	GameState.next_market_news = [{"type": "deal", "species": "bagre"}, {"type": "shortage", "species": "mojarra"}]
	GameState.advance_day()
	GameState.start_day()
	var bagre := GameState.get_species("bagre")
	var mojarra := GameState.get_species("mojarra")
	check(GameState.get_wholesale_price("bagre") <= bagre.wholesale_price_per_kg * (1.0 + b.wholesale_daily_variation) * (1.0 - b.deal_discount) + 0.01,
		"oferta: el bagre está más barato en el mayorista")
	check(GameState.get_wholesale_price("mojarra") >= mojarra.wholesale_price_per_kg * (1.0 - b.wholesale_daily_variation) * (1.0 + b.shortage_increase) - 0.01,
		"escasez: la mojarra está más cara en el mayorista")
	check(GameState.get_news_texts().size() == 2, "las dos noticias tienen texto")
	var any_news := false
	for i in 50:
		any_news = any_news or not GameState._roll_market_news().is_empty()
	check(any_news, "a veces hay noticias nuevas")
	GameState.day_running = false


func _test_zones() -> void:
	print("-- Fase 3: zonas y permisos")
	GameState.new_game()
	GameState.missions_done.assign(GameState.missions.map(func(m: GoalData) -> String: return m.id))  # sin premios de misiones
	var plaza := GameState.get_zone("plaza")
	check(GameState.unlocked_zones == ["barrio"], "al empezar solo se puede vender en el barrio")
	GameState.reputation = plaza.unlock_reputation - 0.5
	check(GameState.zone_unlock_problem("plaza") == "ZONE_NEEDS_REPUTATION", "la plaza pide reputación")
	GameState.reputation = plaza.unlock_reputation
	GameState.money = plaza.unlock_cost - 1.0
	check(GameState.zone_unlock_problem("plaza") == "NOT_ENOUGH_MONEY", "la plaza pide dinero para el permiso")
	GameState.money = plaza.unlock_cost + 50.0
	check(GameState.unlock_zone("plaza") and GameState.is_zone_unlocked("plaza"), "comprar el permiso de la plaza")
	check(is_equal_approx(GameState.money, 50.0), "el permiso cuesta lo indicado")
	check(not GameState.unlock_zone("plaza"), "no se compra dos veces")
	GameState.advance_day("plaza")
	check(GameState.zone_id == "plaza", "se puede elegir trabajar en la plaza mañana")
	check(is_equal_approx(GameState.get_reference_price("bagre"),
		GameState.get_species("bagre").reference_price_per_kg * plaza.price_level), "cada zona tiene su precio de referencia")
	GameState.advance_day("zona_inexistente")
	check(GameState.zone_id == "plaza", "no se puede ir a una zona sin permiso")


func _test_cart_state() -> void:
	print("-- Fase 3: la carretilla se guarda entre días")
	GameState.new_game()
	var bagre := GameState.get_species("bagre")
	var fish := FishItem.create(bagre, 1.23, 88.0)
	fish.steps = [FishOrder.Step.SCALE, FishOrder.Step.GUT]
	var copy := FishItem.from_dict(fish.to_dict())
	check(copy.species == bagre and is_equal_approx(copy.weight_kg, 1.23) and is_equal_approx(copy.freshness, 88.0)
		and copy.has_step(FishOrder.Step.GUT), "un pescado se guarda y se recupera igual (especie, peso, frescura, pasos)")
	fish.free()
	copy.free()
	GameState.cart_state = {"ice": 60.0, "fish": [{"species": "mojarra", "weight": 0.5, "freshness": 90.0, "steps": []}]}
	GameState.apply_overnight_to_cart()
	var b := GameState.balance
	check(is_equal_approx(GameState.cart_state.fish[0].freshness, 90.0 - b.overnight_loss_iced)
		and GameState.cart_state.ice == 0.0, "con hielo, el pescado pierde poco en la noche y el hielo se acaba")
	GameState.cart_state = {"ice": 0.0, "fish": []}
	GameState.money = 0.0
	GameState.advance_day()
	check(GameState.money >= b.rescue_loan - 0.01, "sin dinero ni pescado, un vecino presta para seguir")


func _test_simulator() -> void:
	print("-- Fase 3: simulador de economía")
	var sim := EconomySim.new(5.0)
	var barrio := GameState.get_zone("barrio")
	var avg := sim.average(barrio, GameState.Weather.CLOUDY, 3.0, 20)
	check(avg.profit > 0.0 and avg.served > 5.0, "un jugador normal gana dinero en el barrio (%.2f/día)" % avg.profit)
	var fast := EconomySim.new(3.0).average(barrio, GameState.Weather.CLOUDY, 3.0, 30)
	var slow := EconomySim.new(12.0).average(barrio, GameState.Weather.CLOUDY, 3.0, 30)
	check(fast.profit > slow.profit, "atender más rápido da más ganancia")
	check(fast.lost < slow.lost, "atender lento hace perder más clientes")


func _load_zone(path: String) -> WorkSite:
	GameState.game_active = false
	var site: WorkSite = load(path).instantiate()
	site.change_scene_on_zone_change = false
	add_child(site)
	site.spawner.auto_spawn = false
	for i in 20:
		await get_tree().physics_frame
	return site


func _ready_fish(site: WorkSite, species_id: String, prep: FishOrder.Prep, freshness := 95.0) -> FishItem:
	var fish := FishItem.create(GameState.get_species(species_id), 0.8, freshness)
	site.add_child(fish)
	for step in FishOrder.steps_for(prep):
		fish.add_step(step)
	return fish


func _test_customer_types() -> void:
	print("-- Fase 3: tipos de cliente")
	var site := await _load_zone("res://world/zones/barrio.tscn")
	var spawner := site.spawner
	var interactor := site.player.interactor
	GameState.set_sell_price("mojarra", 5.0)
	GameState.set_sell_price("bagre", 8.0)

	# Regateador: pide descuento
	var haggler := spawner.spawn_passerby(true, "regateador")
	spawner.add_to_queue(haggler, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	haggler.max_price_per_kg = 100.0
	var fish := _ready_fish(site, "mojarra", FishOrder.Prep.WHOLE)
	interactor.grab(fish)
	var money := GameState.money
	check(interactor.give_to(haggler) and haggler.state == Customer.State.HAGGLING, "el regateador recibe el pescado y pide descuento")
	check(haggler.haggle_offer < haggler.haggle_full and GameState.money == money, "ofrece menos y todavía no paga")
	check(haggler.get_interaction_text().contains(GameState.format_money(haggler.haggle_offer)), "el mensaje muestra la oferta")
	check(spawner.get_front_order() == null, "mientras regatea, la tabla atiende al siguiente cliente")
	haggler.interact(site.player)
	check(is_equal_approx(GameState.money, money + haggler.haggle_offer) and GameState.stats.haggles == 1,
		"E acepta: cobra el precio con descuento")
	check(haggler.state == Customer.State.LEAVING, "el regateador se va contento")

	var stubborn := spawner.spawn_passerby(true, "regateador")
	spawner.add_to_queue(stubborn, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	stubborn.max_price_per_kg = 100.0
	fish = _ready_fish(site, "mojarra", FishOrder.Prep.WHOLE)
	interactor.grab(fish)
	interactor.give_to(stubborn)
	money = GameState.money
	spawner.resolve_haggle(stubborn, false, 0.0)
	check(is_equal_approx(GameState.money, money + stubborn.haggle_full), "clic derecho: a veces paga el precio completo")

	var leaver := spawner.spawn_passerby(true, "regateador")
	spawner.add_to_queue(leaver, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	leaver.max_price_per_kg = 100.0
	fish = _ready_fish(site, "mojarra", FishOrder.Prep.WHOLE)
	interactor.grab(fish)
	interactor.give_to(leaver)
	money = GameState.money
	spawner.resolve_haggle(leaver, false, 0.99)
	check(GameState.money == money and is_instance_valid(fish) and fish.collision_layer == 4 and not fish.freeze,
		"o se va sin comprar y deja el pescado en el piso para recogerlo")
	fish.queue_free()

	# Restaurantero: varios pescados
	var chef := spawner.spawn_passerby(true, "restaurantero")
	spawner.add_to_queue(chef, FishOrder.new("bagre", FishOrder.Prep.CLEAN), 2)
	chef.max_price_per_kg = 100.0
	check(chef.get_order_text().begins_with("2 ×"), "el restaurantero pide 2 pescados")
	var served := int(GameState.stats.served)
	interactor.grab(_ready_fish(site, "bagre", FishOrder.Prep.CLEAN))
	interactor.give_to(chef)
	check(chef.is_waiting() and chef.remaining() == 1 and GameState.stats.served == served, "después del primero sigue esperando el segundo")
	interactor.grab(_ready_fish(site, "bagre", FishOrder.Prep.CLEAN))
	interactor.give_to(chef)
	check(chef.state == Customer.State.LEAVING and GameState.stats.served == served + 1, "con el segundo queda atendido")

	# Exigente: solo pescado fresco
	var picky := spawner.spawn_passerby(true, "exigente")
	spawner.add_to_queue(picky, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	picky.max_price_per_kg = 100.0
	var good := _ready_fish(site, "mojarra", FishOrder.Prep.WHOLE, 60.0)
	check(not picky.can_receive(good) and picky.get_receive_text(good) == tr("CUSTOMER_WANTS_FRESHER"),
		"el exigente no acepta pescado que no esté fresco")
	var fresh := _ready_fish(site, "mojarra", FishOrder.Prep.WHOLE, 95.0)
	check(picky.can_receive(fresh), "el exigente sí acepta pescado fresco")
	good.queue_free()
	fresh.queue_free()

	# Tipos según la zona y bus de turistas
	var counts := {}
	for i in 400:
		var t := spawner.pick_customer_type()
		counts[t.id] = int(counts.get(t.id, 0)) + 1
	check(int(counts.get("habitual", 0)) > int(counts.get("turista", 0)), "en el barrio hay más vecinas que turistas")
	var before := spawner.customers.size()
	spawner.spawn_tourist_bus(5)
	var tourists := spawner.customers.slice(before)
	check(tourists.size() == 5 and tourists.all(func(c: Customer) -> bool: return c.ctype.id == "turista" and c.wants_to_buy),
		"un bus trae 5 turistas con ganas de comprar")
	site.queue_free()
	await get_tree().process_frame


func _test_events() -> void:
	print("-- Fase 3: eventos, caneca y clima")
	var site := await _load_zone("res://world/zones/barrio.tscn")
	var cart := site.cart
	var interactor := site.player.interactor
	for i in 4:
		cart.buy_fish(GameState.get_species("mojarra"))
	cart.buy_ice()

	# Caneca
	var spoiled := _ready_fish(site, "mojarra", FishOrder.Prep.WHOLE, 5.0)
	interactor.grab(spoiled)
	check(site.get_objective_text() == tr("GOAL_TRASH"), "la pista pide botar el pescado dañado")
	check(site.get_node("TrashCan").can_receive(spoiled), "la caneca acepta pescado")
	interactor.give_to(site.get_node("TrashCan"))
	check(GameState.stats.discarded == 1 and interactor.held_item == null, "botar pescado en la caneca")

	# Inspector
	var inspector := site.events.spawn_inspector()
	var rep := GameState.reputation
	check(inspector.inspect() == "INSPECTION_PASS" and GameState.reputation > rep, "inspección aprobada: sube la reputación")
	cart.get_fish()[0].freshness = 5.0
	var money := GameState.money
	inspector = site.events.spawn_inspector()
	check(inspector.inspect() == "INSPECTION_FAIL" and GameState.money < money and GameState.stats.fines > 0.0,
		"pescado dañado en la carretilla: multa")
	cart.get_fish()[0].freshness = 95.0
	cart.ice_level = 0.0
	inspector = site.events.spawn_inspector()
	check(inspector.inspect() == "INSPECTION_WARN_ICE", "sin hielo: advertencia")

	# Ladrón
	var stock := cart.get_fish().size()
	var thief := site.events.spawn_thief()
	thief.steal()
	check(thief.stolen != null and cart.get_fish().size() == stock - 1 and thief.state == Thief.State.FLEEING,
		"el ladrón roba un pescado y huye")
	check(site.get_objective_text() == tr("GOAL_CATCH_THIEF"), "la pista avisa del ladrón")
	var stolen := thief.stolen
	thief.interact(site.player)
	check(thief.stolen == null and stolen.collision_layer == 4 and thief.state == Thief.State.LEAVING,
		"E atrapa al ladrón y el pescado queda en el piso")
	var thief2 := site.events.spawn_thief()
	thief2.steal()
	thief2._escape()
	check(GameState.stats.stolen == 1, "si escapa, cuenta como pescado robado")

	# Eventos programados (sin clientes al azar, para contar solo los del bus)
	site.spawner.auto_spawn = false
	site.spawner.clear_all()
	await get_tree().process_frame
	var before := site.spawner.customers.size()
	GameState.street_events = [{"type": "tourist_bus", "minute": int(GameState.time_minutes) - 1, "fired": false}]
	await get_tree().process_frame
	await get_tree().process_frame
	check(site.spawner.customers.size() == before + GameState.balance.tourist_bus_size and GameState.street_events[0].fired,
		"el bus de turistas llega a la hora programada")
	for i in 10:
		await get_tree().physics_frame
	check(site.spawner.customers.size() == before + GameState.balance.tourist_bus_size,
		"todos los turistas del bus siguen en la calle (no desaparecen al llegar)")

	# Clima
	GameState.weather = GameState.Weather.RAIN
	site.day_cycle.apply_weather()
	check(site.day_cycle.rain.emitting and site.world_environment_fog(), "con lluvia caen gotas y hay neblina")
	GameState.weather = GameState.Weather.SUNNY
	site.day_cycle.apply_weather()
	check(not site.day_cycle.rain.emitting, "con sol no llueve")

	# Fin del día: el pescado se guarda y el resumen permite elegir zona
	var in_cart := cart.get_fish().size()
	GameState.advance_minutes(24 * 60)
	check(GameState.cart_state.fish.size() == in_cart, "al terminar el día se guarda lo que hay en la carretilla")
	var summary: DaySummary = site.menus["summary"]
	check(summary.visible and summary._zones_box.get_child_count() == GameState.zones.size(),
		"el resumen muestra las zonas para mañana")
	summary.close()
	site.start_next_day("barrio")
	check(GameState.day_running and cart.get_fish().size() == in_cart, "al día siguiente la carretilla tiene el mismo pescado")
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false


func _test_plaza() -> void:
	print("-- Fase 3: plaza de mercado")
	var site := await _load_zone("res://world/zones/plaza.tscn")
	check(GameState.zone_id == "plaza" and GameState.get_zone().id == "plaza", "la escena de la plaza usa la zona plaza")
	check(site.player.is_on_floor(), "el jugador queda de pie en la plaza")
	check(site.spawner.walk_y == 0.0 and site.cart != null and site.get_node("Wholesaler") is Wholesaler,
		"la plaza tiene carretilla, clientes y bodega mayorista")
	site.get_node("Wholesaler").interact(site.player)
	check(site.menus["wholesale"].visible, "la bodega abre el menú del mayorista")
	site.menus["wholesale"].close()
	var c := site.spawner.spawn_passerby(true, "habitual")
	check(is_equal_approx(c.position.y, 0.0), "los clientes caminan sobre el piso de la plaza")
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.day_running = false
