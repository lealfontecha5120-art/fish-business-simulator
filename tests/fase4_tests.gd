extends Node
## Pruebas automáticas de la Fase 4 (herramientas, mejoras, ñapa y partida guardada).

const TEST_SAVE := "user://test_partida.json"

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	var real_path := SaveGame.path
	SaveGame.path = TEST_SAVE
	_test_tool_data()
	_test_buying_and_effects()
	_test_save_load()
	_test_simulator_campaign()
	await _test_main_menu()
	await _test_site()
	SaveGame.delete()
	SaveGame.path = real_path


func _test_tool_data() -> void:
	print("-- Fase 4: datos de herramientas")
	for c in ToolData.Category.values():
		var level_one := GameState.get_tool(c, 1)
		check(level_one != null and level_one.price == 0.0, "%s: el nivel 1 existe y es gratis" % tr(ToolData.CATEGORY_KEYS[c]))
		var previous := 0.0
		var level := 2
		var ordered := true
		while GameState.get_tool(c, level):
			ordered = ordered and GameState.get_tool(c, level).price > previous
			previous = GameState.get_tool(c, level).price
			level += 1
		check(level >= 3 and ordered, "%s: tiene mejoras y cada nivel cuesta más" % tr(ToolData.CATEGORY_KEYS[c]))
	var knife := GameState.get_tool(ToolData.Category.KNIFE, 2)
	check(not knife.describe(self).is_empty(), "cada mejora describe sus efectos")


func _test_buying_and_effects() -> void:
	print("-- Fase 4: comprar mejoras y sus efectos")
	GameState.new_game()
	GameState.missions_done.assign(GameState.missions.map(func(m: GoalData) -> String: return m.id))  # sin premios de misiones
	check(GameState.get_tool_level(ToolData.Category.KNIFE) == 1 and is_equal_approx(GameState.tool_effect("cut_speed"), 1.0),
		"partida nueva: herramientas básicas")
	check(GameState.get_next_goal_text().contains(tr("TOOL_KNIFE_2")), "la próxima meta es la mejora más barata (cuchillo de cocina)")
	GameState.money = 10.0
	check(GameState.tool_purchase_problem(ToolData.Category.KNIFE) == "NOT_ENOUGH_MONEY", "sin dinero no se puede comprar")
	GameState.money = 100.0
	check(GameState.buy_tool(ToolData.Category.KNIFE) and GameState.get_tool_level(ToolData.Category.KNIFE) == 2
		and is_equal_approx(GameState.money, 70.0), "comprar el cuchillo de cocina ($30)")
	check(GameState.tool_effect("cut_speed") > 1.0, "el cuchillo nuevo corta más rápido")
	GameState.money = 1000.0
	GameState.reputation = 2.0
	check(GameState.tool_purchase_problem(ToolData.Category.KNIFE) == "TOOL_NEEDS_REPUTATION", "las mejoras avanzadas piden reputación")
	GameState.reputation = 5.0
	GameState.buy_tool(ToolData.Category.VEHICLE)
	check(GameState.cart_capacity() == 20, "el triciclo lleva 20 pescados")
	check(GameState.tool_purchase_problem(ToolData.Category.VEHICLE) == "TOOL_NEEDS_ZONE", "el puesto fijo pide el permiso de la plaza")
	GameState.unlocked_zones.append("plaza")
	check(GameState.buy_tool(ToolData.Category.VEHICLE), "con el permiso se compra el puesto fijo")
	GameState.zone_id = "barrio"
	check(GameState.cart_capacity() == 20, "en el barrio se sigue usando el triciclo")
	GameState.zone_id = "plaza"
	check(GameState.cart_capacity() == 30 and GameState.tool_effect("interest") > 1.0, "en la plaza el puesto fijo lleva 30 y atrae más gente")
	while GameState.buy_tool(ToolData.Category.KNIFE):
		pass
	check(GameState.tool_purchase_problem(ToolData.Category.KNIFE) == "TOOL_MAX_LEVEL", "al llegar al último nivel no hay más")
	GameState.buy_tool(ToolData.Category.UNIFORM)
	check(GameState.has_tool_flag("inspection_bonus"), "el delantal le gusta al inspector")


func _test_save_load() -> void:
	print("-- Fase 4: guardar y cargar la partida")
	SaveGame.delete()
	check(not SaveGame.exists() and not SaveGame.load_into_game(), "sin partida guardada no hay nada que cargar")
	GameState.new_game()
	GameState.money = 123.45
	GameState.day = 7
	GameState.reputation = 3.3
	GameState.unlocked_zones.append("plaza")
	GameState.zone_id = "plaza"
	GameState.forecast = GameState.Weather.RAIN
	GameState.tool_levels[ToolData.Category.KNIFE] = 3
	GameState.set_sell_price("bagre", 9.0)
	GameState.cart_state = {"ice": 40.0, "lemons": 4,
		"fish": [{"species": "bagre", "weight": 1.2, "freshness": 77.0, "steps": [0, 1]}]}
	check(SaveGame.save() and SaveGame.exists(), "se guarda la partida")
	GameState.new_game()
	check(SaveGame.load_into_game(), "se carga la partida")
	check(is_equal_approx(GameState.money, 123.45) and GameState.day == 7 and is_equal_approx(GameState.reputation, 3.3),
		"se recuperan dinero, día y reputación")
	check(GameState.zone_id == "plaza" and GameState.is_zone_unlocked("plaza"), "se recuperan la zona y los permisos")
	check(GameState.get_tool_level(ToolData.Category.KNIFE) == 3, "se recuperan las herramientas")
	check(is_equal_approx(GameState.get_sell_price("bagre"), 9.0) and GameState.forecast == GameState.Weather.RAIN,
		"se recuperan precios y pronóstico")
	var fish: Array = GameState.cart_state.fish
	check(fish.size() == 1 and is_equal_approx(float(fish[0].freshness), 77.0) and int(GameState.cart_state.lemons) == 4,
		"se recupera la carretilla (pescado y limones)")
	var file := FileAccess.open(SaveGame.path, FileAccess.WRITE)
	file.store_string("{esto no es json")
	file.close()
	check(not SaveGame.load_into_game(), "una partida dañada no se carga (y el juego no se cae)")
	SaveGame.delete()


func _test_simulator_campaign() -> void:
	print("-- Fase 4: simulador con mejoras")
	seed(7)
	var with_upgrades := EconomySim.new(7.0).campaign(30)
	seed(7)
	var without := EconomySim.new(7.0).campaign(30, false)
	var bought := 0
	var late_with := 0.0
	var late_without := 0.0
	for i in 30:
		bought += with_upgrades[i].bought.size()
		if i >= 20:
			late_with += with_upgrades[i].profit
			late_without += without[i].profit
	check(bought >= 6, "en 30 días el jugador modelo compra varias mejoras (%d)" % bought)
	check(late_with > late_without, "con mejoras se gana más al final ($%.0f vs $%.0f en 10 días)" % [late_with, late_without])


func _test_main_menu() -> void:
	print("-- Fase 4: menú principal")
	var suite_path := SaveGame.path
	for n in range(1, SaveGame.SLOTS + 1):
		SaveGame.delete_slot(n)
	SaveGame.select_slot(1)
	var menu: Control = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	check(not menu._continue_button.visible, "sin partida guardada no aparece Continuar")
	menu.queue_free()
	GameState.new_game()
	GameState.day = 4
	SaveGame.save()
	menu = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	check(menu._continue_button.visible and menu._continue_button.text.contains("4"), "con partida guardada aparece Continuar (día 4)")
	menu._on_new_game()
	check(menu._slots_root.visible and menu.slots_mode == "new", "con una partida guardada, Nueva partida deja elegir dónde")
	menu.choose_new_slot(1)
	check(menu._confirm_root.visible, "reemplazar una partida guardada pide confirmación")
	menu.queue_free()
	await get_tree().process_frame
	SaveGame.delete()
	SaveGame.path = suite_path


func _test_site() -> void:
	print("-- Fase 4: ferretería, vehículos, ñapa y autoguardado")
	GameState.game_active = false
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	add_child(site)
	site.spawner.auto_spawn = false
	for i in 10:
		await get_tree().physics_frame
	var cart := site.cart
	var board := site.board

	# Ferretería
	site.get_node("ToolShop").interact(site.player)
	var shop: ToolShopMenu = site.menus["tools"]
	check(shop.visible and shop._grid.get_child_count() > 6, "la ferretería abre su menú con las categorías")
	var normal_scale := board.step_duration(FishOrder.Step.SCALE)
	GameState.money = 500.0
	shop._buy(ToolData.Category.SCALER)
	check(GameState.get_tool_level(ToolData.Category.SCALER) == 2 and board.step_duration(FishOrder.Step.SCALE) < normal_scale,
		"comprar el escamador de cepillo hace más rápido escamar en la tabla")
	shop._buy(ToolData.Category.VEHICLE)
	shop.close()
	check(cart.capacity == 20 and cart.get_node("VehicleTricycle").visible and not cart.get_node("VehicleCart").visible,
		"al comprar el triciclo cambia el modelo y caben 20 pescados")
	for i in 20:
		cart.buy_fish(GameState.get_species("mojarra"))
	check(cart.get_fish().size() == 20 and cart.free_slots() == 0, "el triciclo se llena con 20 pescados")

	# Paciencia con uniforme
	GameState.buy_tool(ToolData.Category.UNIFORM)
	var c := site.spawner.spawn_passerby(true, "habitual")
	site.spawner.add_to_queue(c, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	var expected := GameState.balance.customer_patience_seconds * c.ctype.patience_multiplier * 1.1
	check(is_equal_approx(c.max_patience, expected), "con delantal los clientes esperan 10 % más")
	site.spawner.on_customer_gave_up(c)

	# Ñapa
	check(cart.buy_lemons() == FishCart.BuyResult.OK and cart.lemons == GameState.balance.lemon_pack_size, "comprar limones para la ñapa")
	var haggler := site.spawner.spawn_passerby(true, "regateador")
	site.spawner.add_to_queue(haggler, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	haggler.max_price_per_kg = 100.0
	var fish := FishItem.create(GameState.get_species("mojarra"), 0.6, 95.0)
	site.add_child(fish)
	fish.add_step(FishOrder.Step.PACK)
	site.player.interactor.grab(fish)
	site.player.interactor.give_to(haggler)
	check(Settings.key_text(haggler.get_interaction_text()).contains("R:"), "al regatear aparece la opción de ñapa (R)")
	var money := GameState.money
	var rep := GameState.reputation
	var full := haggler.haggle_full
	haggler.offer_extra_interact(site.player)
	check(is_equal_approx(GameState.money, money + snappedf(full * (1.0 - GameState.balance.napa_discount), 0.01)),
		"con ñapa cobra el precio con un descuento pequeño (5 %)")
	check(cart.lemons == GameState.balance.lemon_pack_size - 1 and GameState.stats.napas == 1 and GameState.reputation > rep,
		"la ñapa gasta un limón y sube la reputación")
	check(haggler.state == Customer.State.LEAVING, "el cliente se va feliz con su ñapa")
	cart.lemons = 0
	var haggler2 := site.spawner.spawn_passerby(true, "regateador")
	site.spawner.add_to_queue(haggler2, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	haggler2.max_price_per_kg = 100.0
	var fish2 := FishItem.create(GameState.get_species("mojarra"), 0.6, 95.0)
	site.add_child(fish2)
	fish2.add_step(FishOrder.Step.PACK)
	site.player.interactor.grab(fish2)
	site.player.interactor.give_to(haggler2)
	check(not site.spawner.resolve_haggle_with_napa(haggler2) and haggler2.state == Customer.State.HAGGLING,
		"sin limones no se puede dar ñapa")
	haggler2.interact(site.player)

	# Autoguardado al dormir
	SaveGame.delete()
	GameState.advance_minutes(24 * 60)
	site.menus["summary"].close()
	site.start_next_day("barrio")
	var saved := SaveGame.read()
	check(SaveGame.exists() and int(saved.get("day", 0)) == GameState.day, "al dormir se guarda la partida automáticamente")
	check(int(saved.tool_levels.get(str(ToolData.Category.VEHICLE), 0)) == 2, "la partida guardada incluye el triciclo")
	check(cart.capacity == 20 and cart.get_fish().size() > 0, "al día siguiente el triciclo conserva su pescado")
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.day_running = false
