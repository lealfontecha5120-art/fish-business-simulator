extends Node
## Pruebas automáticas de la Fase 7 (pescadería abierta, casa, energía y ánimo, guía).

const LOCAL := "local_esperanza"
const HOME := "casa_esperanza"
const SHOP_LAYOUT := [
	{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
	{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.0, "rot": 0},
]

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	_test_energy_and_mood()
	_test_choices()
	await _test_shop()
	await _test_home()
	await _test_tutorial_and_help()
	await _test_quick_test()
	GameState.day_running = false
	get_tree().paused = false


func _prepare_shop_property() -> void:
	var p := GameState.get_property(LOCAL)
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = SHOP_LAYOUT.duplicate(true)


func _test_energy_and_mood() -> void:
	print("-- Fase 7: energía y ánimo")
	var b := GameState.balance
	GameState.new_game()
	check(is_equal_approx(GameState.energy, 100.0) and not GameState.is_tired(), "partida nueva: energía llena")
	GameState.advance_minutes(5 * 60)
	check(is_equal_approx(GameState.energy, 100.0 - b.energy_drain_per_hour * 5.0), "trabajar 5 horas gasta energía")
	GameState.advance_day()
	check(is_equal_approx(GameState.energy, b.energy_rented_room), "sin casa se despierta al 75 % (cuarto alquilado)")
	GameState.energy = 10.0
	check(GameState.is_tired() and is_equal_approx(GameState.work_speed_multiplier(), b.tired_speed), "cansado se trabaja más lento")
	GameState.mood = 0.0
	var low := GameState.mood_tip_multiplier()
	GameState.mood = 100.0
	check(GameState.mood_tip_multiplier() > 1.0 and low < 1.0, "con buen ánimo hay más propinas")
	var p := GameState.get_property(HOME)
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = [{"id": "bed_single", "x": 0, "z": 0, "rot": 0}, {"id": "sofa", "x": 2, "z": 0, "rot": 0}]
	check(GameState.best_home() == HOME and GameState.home_has_bed(HOME) and GameState.home_comfort(HOME) >= 7,
		"la casa con cama y sofá cuenta como hogar con comodidad")
	GameState.advance_day()
	check(is_equal_approx(GameState.energy, 100.0) and GameState.mood > b.mood_base, "con cama propia se despierta al 100 % y de mejor ánimo")


func _test_choices() -> void:
	print("-- Fase 7: abrir la pescadería y la casa como actividades del día")
	GameState.new_game()
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + LOCAL)
	check(not GameState.is_shop_open(), "no se puede abrir una pescadería sin muebles")
	_prepare_shop_property()
	check(GameState.shop_readiness(LOCAL).ready, "con nevera, vitrina, mesa, caja y lavaplatos queda lista")
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + LOCAL)
	check(GameState.is_shop_open() and not GameState.is_renovating() and GameState.is_at_property(), "elegir 'Abrir' abre la pescadería")
	var money := GameState.money
	GameState.start_day()
	check(is_equal_approx(GameState.money, money - GameState.get_local(LOCAL).utilities_per_day),
		"con la pescadería abierta se pagan los servicios del día")
	GameState.advance_day("barrio")
	check(not GameState.is_at_property(), "elegir el barrio vuelve a la carretilla")
	var home := GameState.get_property(HOME)
	home["owned"] = true
	home["completed"] = true
	GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + HOME)
	check(GameState.activity_mode == "home", "elegir 'Ir a casa' pasa el día en la casa")
	GameState.day_running = false


func _test_shop() -> void:
	print("-- Fase 7: la pescadería abierta")
	GameState.new_game()
	GameState.money = 500.0
	_prepare_shop_property()
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + LOCAL)
	var site: RenovationSite = load(GameState.get_local(LOCAL).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 20:
		await get_tree().physics_frame
	var stock := site.shop_stock
	var shop := site.shop
	shop.auto_spawn = false
	check(stock != null and shop != null and site.has_node("Phone"), "al abrir hay inventario, clientes y teléfono")
	check(stock.capacity == ShopStock.PER_DISPLAY + ShopStock.PER_COLD, "capacidad: 6 en la vitrina + 8 en la nevera")
	check(shop.is_open() and not shop.browse_spots.is_empty(), "los clientes pueden llegar a la caja y a la vitrina")
	var line := shop.path_between(shop.entrance, shop.register_spot)
	var clear := true
	for point in line:
		var cell := shop.cell_of(point)
		clear = clear and not shop.grid.is_point_solid(cell)
	check(clear and line.size() > 1, "el camino de la puerta a la caja no atraviesa muebles")
	var board := stock.get_node("CuttingBoard") as CuttingBoard
	check(board.global_position.y > 0.9, "la tabla de cortar queda sobre la mesa de acero")

	site.get_node("Phone").interact(site.player)
	check(site.menus["wholesale"].visible, "el teléfono abre el pedido al mayorista")
	site.menus["wholesale"].close()
	check(site.get_node("Phone").get_interaction_text().contains(tr("PROMPT_PHONE_PRICES")), "el teléfono avisa que con clic derecho se cambian los precios")
	site.get_node("Phone").secondary_interact(site.player)
	check(site.menus["prices"].visible, "clic derecho en el teléfono abre los precios")
	site.menus["prices"].close()
	var chalk := PlacedFurniture.create(GameState.get_furniture("price_chalk"), Vector2(-3.0, 2.5), 0)
	site.add_child(chalk)
	check(chalk.get_interaction_text() == tr("PROMPT_PRICES"), "una pizarra de precios en la pescadería sirve para cambiar precios")
	chalk.interact(site.player)
	check(site.menus["prices"].visible, "la pizarra abre los precios")
	site.menus["prices"].close()
	chalk.queue_free()
	for i in 10:
		stock.buy_fish(GameState.get_species("mojarra"))
	check(stock.get_fish().size() == 10 and stock.buy_ice() == FishCart.BuyResult.FULL_ICE, "el pedido llega al inventario; no hace falta hielo")
	var spent: float = GameState.stats.fish_cost
	var full_price := 0.0
	for f in stock.get_fish():
		full_price += f.weight_kg * GameState.get_wholesale_price("mojarra")
	check(spent < full_price - 0.01, "por teléfono el mayorista da precio de distribuidor (más barato)")
	check(shop.price_tolerance_bonus() > 1.0, "en la pescadería los clientes aceptan precios un poco más altos")
	stock._process(0.1)
	check(stock.get_fish().all(func(f: FishItem) -> bool: return f.cooled), "todo el pescado de la pescadería está refrigerado")
	check(stock.cold_count() == 4, "6 pescados quedan en la vitrina y 4 en la nevera")

	# Un cliente entra, mira la vitrina, decide y hace fila
	var c := shop.spawn_passerby(true, "habitual") as ShopCustomer
	check(c.shop_state == ShopCustomer.ShopState.ENTERING and not c.path.is_empty(), "el cliente entra caminando hacia la vitrina")
	c.browse_seconds = 999.0  # que no decida solo (al azar): la prueba le da el pedido
	for i in 600:
		await get_tree().physics_frame
		if c.shop_state == ShopCustomer.ShopState.BROWSING:
			break
	check(c.shop_state == ShopCustomer.ShopState.BROWSING and shop.browse_spots.any(
		func(spot: Vector3) -> bool: return c.position.distance_to(spot) < 0.1), "el cliente llega a la vitrina y la mira")
	shop.add_to_queue(c, FishOrder.new("mojarra", FishOrder.Prep.CLEAN))
	check(shop.queue.has(c) and c.order != null and not c.path.is_empty(), "después de mirar, pide y camina a la caja")
	for i in 400:
		await get_tree().physics_frame
		if c.state == Customer.State.WAITING:
			break
	check(c.state == Customer.State.WAITING and c.position.distance_to(shop.register_spot) < 0.1, "el cliente llega a la caja")
	c.max_price_per_kg = 100.0

	# Fila: solo el primero muestra su pedido; los demás avisan si se impacientan
	var second := shop.spawn_passerby(true, "habitual") as ShopCustomer
	shop.add_to_queue(second, FishOrder.new("bagre", FishOrder.Prep.CLEAN))
	c._update_label()
	second._update_label()
	check(c._label.text.contains(c.get_order_text()) and second._label.text == "",
		"en la fila solo el cliente de la caja muestra su pedido (los textos no se encimen)")
	second.patience = second.max_patience * 0.3
	second._update_label()
	check(second._label.text.contains("30"), "un cliente de la fila avisa cuando se le acaba la paciencia")
	shop._leave_queue(second, "")

	# Preparar y entregar
	var fish: FishItem = null
	for f in stock.get_fish():
		if f.is_compatible_with(c.order):
			fish = f
	if fish == null:
		var bought := FishItem.create(GameState.get_species(c.order.species_id), 0.6, 95.0)
		site.add_child(bought)
		fish = bought
	site.player.interactor.grab(fish)
	site.player.interactor.give_to(board)
	var guard := 0
	while board.needs_work() and guard < 600:
		board.work(0.1)
		guard += 1
	board.interact(site.player)
	var money := GameState.money
	check(site.player.interactor.give_to(c) and GameState.money > money, "preparar en la mesa y entregar en la caja: venta")
	for i in 600:
		await get_tree().physics_frame
		if not is_instance_valid(c):
			break
	check(not is_instance_valid(c), "el cliente sale por la puerta")

	# Nevera
	var fridge: PlacedFurniture = null
	for p in site.build_mode.placed:
		if p.data.id == "fridge":
			fridge = p
	check(fridge.get_interaction_text() != "", "la nevera ofrece sacar pescado")
	var in_cold := stock.cold_count()
	fridge.interact(site.player)
	check(site.player.interactor.held_item is FishItem and stock.cold_count() == in_cold - 1, "E saca un pescado de la nevera")
	site.player.interactor.drop()

	# Sin caja, los clientes no pueden llegar
	var register: PlacedFurniture = null
	for p in site.build_mode.placed:
		if p.data.id == "register":
			register = p
	site.build_mode.enter()
	check(not site.hud.visible, "el HUD del día se oculta en el modo construir")
	site.build_mode.sell(register)
	site.build_mode.exit()
	check(site.hud.visible, "el HUD vuelve al salir del modo construir")
	check(not shop.is_open() and site.get_objective_text() == tr("GOAL_SHOP_NO_ROUTE"), "sin caja la pista pide despejar el camino")

	# Fin del día: el inventario se guarda
	var count := stock.get_fish().size()
	GameState.advance_minutes(24 * 60)
	check((GameState.get_property(LOCAL).stock.fish as Array).size() >= count, "al cerrar, el pescado queda guardado en el local")
	site.menus["summary"].close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false


func _test_home() -> void:
	print("-- Fase 7: la casa")
	GameState.new_game()
	var home := GameState.get_local(HOME)
	check(home.kind == "home" and ResourceLoader.exists(home.scene_path), "la casa existe en los datos y tiene escena")
	GameState.money = 5000.0
	GameState.reputation = 4.0
	check(GameState.buy_local(HOME) and GameState.get_property(HOME).completed, "comprar la casa (lista para vivir)")
	GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + HOME)
	GameState.game_active = true
	var site: RenovationSite = load(home.scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 10:
		await get_tree().physics_frame
	var build := site.build_mode
	check(build.can_build() and build.enter(), "en la casa se puede usar el modo construir")
	check(build.ui.categories == FurnitureData.HOME_CATEGORIES, "el catálogo muestra dormitorio, sala y cocina")
	check(site.get_objective_text() == tr("GOAL_HOME_BED"), "la pista sugiere comprar una cama")
	build.select_item(GameState.get_furniture("bed_double"))
	build.set_ghost_center(Vector2(2.5, -2.0))
	check(build.place(), "colocar una cama doble")
	build.exit()
	check(GameState.home_has_bed(HOME), "la casa ya tiene cama")
	var bed: PlacedFurniture = build.placed[0]
	check(bed.get_interaction_text() == tr("PROMPT_SLEEP"), "la cama ofrece dormir")
	GameState.energy = 20.0
	bed.interact(site.player)
	check(site.menus["summary"].visible and not GameState.day_running, "dormir en la cama termina el día")
	site.menus["summary"].close()
	site.start_next_day("barrio")
	check(is_equal_approx(GameState.energy, 100.0), "al despertar en su cama, energía al 100 %")
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false


func _test_tutorial_and_help() -> void:
	print("-- Fase 7: guía del primer día y Cómo jugar")
	GameState.game_active = false
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site.spawner.auto_spawn = false
	await get_tree().process_frame
	site.hud._update_status()
	check(site.hud.is_tutorial_visible() and not GameState.tutorial.bought, "el primer día se ve la guía con los pasos")
	site.cart.buy_fish(GameState.get_species("mojarra"))
	site.open_menu("prices")
	site.menus["prices"].close()
	check(GameState.tutorial.bought and GameState.tutorial.prices, "comprar pescado y revisar precios marcan sus pasos")
	var c := site.spawner.spawn_passerby(true, "habitual")
	site.spawner.add_to_queue(c, FishOrder.new("mojarra", FishOrder.Prep.CLEAN))
	c.max_price_per_kg = 100.0
	var fish: FishItem = site.cart.get_fish()[0]
	site.player.interactor.grab(fish)
	site.player.interactor.give_to(site.board)
	while site.board.needs_work():
		site.board.work(0.2)
	check(GameState.tutorial.prepared, "preparar en la tabla marca su paso")
	site.board.interact(site.player)
	site.player.interactor.give_to(c)
	check(GameState.tutorial.sold, "vender marca su paso")
	GameState.advance_minutes(24 * 60)
	site.hud._update_status()
	check(GameState.tutorial.day_done and not site.hud.is_tutorial_visible(), "al terminar el día la guía se completa y desaparece")
	site.menus["summary"].close()
	var pause := site.get_node("PauseMenu")
	pause.open()
	pause._open_how_to()
	check(pause._how_to.visible, "la pausa tiene la página 'Cómo jugar'")
	pause._close_options()
	pause.resume()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false


## Prueba rápida (F6 desde el editor): dinero de prueba y nunca guarda la partida real.
func _test_quick_test() -> void:
	print("-- Prueba rápida (F6)")
	var real_path := SaveGame.path
	SaveGame.path = "user://test_prueba_rapida.json"
	SaveGame.delete()
	GameState.new_game()
	check(not GameState.quick_test, "una partida normal no es prueba rápida")
	var site: DaySite = load("res://world/zones/barrio.tscn").instantiate()
	add_child(site)
	await get_tree().process_frame
	site._start_quick_test_if_editor()
	check(not GameState.quick_test, "sin editor (pruebas o juego exportado) nunca se activa la prueba rápida")
	GameState.quick_test = true
	GameState.advance_minutes(24 * 60)
	var summary_text: String = site.menus["summary"]._tomorrow.text
	check(summary_text.contains(tr("QUICK_TEST_NO_SAVE")), "en prueba rápida el resumen avisa que no se guarda")
	site.menus["summary"].close()
	site.start_next_day("barrio")
	check(not SaveGame.exists(), "en prueba rápida dormir NO guarda la partida")
	GameState.new_game()
	check(not GameState.quick_test, "empezar una partida desde el menú quita la prueba rápida")
	SaveGame.delete()
	SaveGame.path = real_path
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false

	# Abrir directamente (F6) un local que viene listo deja construir de una vez
	for path in ["res://world/renovation/local_plaza.tscn", "res://world/renovation/casa_esperanza.tscn"]:
		GameState.game_active = false
		var direct: RenovationSite = load(path).instantiate()
		add_child(direct)
		await get_tree().process_frame
		check(direct.build_mode.can_build(), "abrir %s con F6 deja usar el modo construir" % path.get_file())
		direct.queue_free()
		await get_tree().process_frame
	GameState.day_running = false
	get_tree().paused = false
