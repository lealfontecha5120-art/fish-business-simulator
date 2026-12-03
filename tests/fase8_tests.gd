extends Node
## Pruebas automáticas de la Fase 8 (zonas nuevas y Noruega, empleados, domicilios,
## inspección del local, misiones y logros).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


const LOCAL := "local_esperanza"
const SHOP_LAYOUT := [
	{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
	{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.0, "rot": 0},
]


func run() -> void:
	await _test_zones()
	await _test_staff()
	await _test_deliveries()
	await _test_shop_inspection()
	await _test_goals()
	GameState.day_running = false
	get_tree().paused = false


# --- Zonas nuevas y Noruega ------------------------------------------------

func _test_zones() -> void:
	print("-- Fase 8: zonas nuevas y Noruega")
	GameState.new_game()
	for id in ["giron", "floridablanca", "noruega"]:
		var z := GameState.get_zone(id)
		check(z != null and z.id == id, "existe la zona %s" % id)
		check(z.unlock_reputation >= 4.0 and z.unlock_cost > 0.0, "%s pide reputación alta y permiso" % id)
		check(ResourceLoader.exists(z.scene_path), "%s tiene su escena" % id)
		for type_id in z.customer_weights:
			check(GameState.get_customer_type(type_id) != null, "%s: el tipo de cliente '%s' existe" % [id, type_id])
		for species_id in z.species_demand:
			var s := GameState.get_species(species_id)
			check(s != null and s.region == z.region, "%s: la especie '%s' es de su región" % [id, species_id])
	var ids := GameState.zones.map(func(z: ZoneData) -> String: return z.id)
	check(ids == ["barrio", "plaza", "giron", "floridablanca", "noruega"], "las zonas van en orden: barrio → plaza → Girón → Floridablanca → Noruega")

	var colombia := GameState.get_zone_species(GameState.get_zone("barrio"))
	var norway := GameState.get_zone_species(GameState.get_zone("noruega"))
	check(colombia.size() == 6 and colombia.all(func(s: FishSpecies) -> bool: return s.region == "colombia"), "en Colombia se venden 6 especies")
	check(norway.map(func(s: FishSpecies) -> String: return s.id).has("salmon") and norway.size() == 3,
		"en Noruega se venden salmón, bacalao y caballa")
	check(norway.all(func(s: FishSpecies) -> bool: return s.wholesale_price_per_kg > 0.0 and s.reference_price_per_kg > s.wholesale_price_per_kg),
		"las especies noruegas dejan ganancia (se venden más caras de lo que cuestan)")

	# En Noruega hace frío: el pescado se daña más despacio
	GameState.weather = GameState.Weather.CLOUDY
	GameState.zone_id = "barrio"
	var decay_here := GameState.decay_multiplier()
	GameState.zone_id = "noruega"
	check(GameState.decay_multiplier() < decay_here, "en Noruega el pescado se daña más despacio (frío)")

	# Viajar a otra región: el pescado de la carretilla se vende al mayorista
	GameState.zone_id = "barrio"
	GameState.unlocked_zones.append("noruega")
	GameState.cart_state = {"ice": 50.0, "fish": [{"species": "mojarra", "weight": 0.5, "freshness": 90.0, "steps": []}], "lemons": 0}
	var money := GameState.money
	GameState.advance_day("noruega")
	check(GameState.zone_id == "noruega" and (GameState.cart_state.fish as Array).is_empty() and GameState.money > money,
		"al viajar a Noruega, el pescado colombiano se le vende al mayorista")
	GameState.cart_state = {"ice": 50.0, "fish": [{"species": "salmon", "weight": 2.5, "freshness": 90.0, "steps": []}], "lemons": 0}
	GameState.unlocked_zones.append("giron")
	GameState.advance_day("noruega")
	check((GameState.cart_state.fish as Array).size() == 1, "quedarse en la misma región no vende el pescado")

	# Las escenas de las zonas nuevas funcionan: carretilla, mayorista con sus especies y clientes
	for id in ["giron", "floridablanca", "noruega"]:
		GameState.new_game()
		GameState.zone_id = id
		GameState.weather = GameState.Weather.CLOUDY
		var site: WorkSite = load(GameState.get_zone(id).scene_path).instantiate()
		site.change_scene_on_zone_change = false
		add_child(site)
		await get_tree().process_frame
		await get_tree().physics_frame
		check(site.player.is_on_floor() or site.player.global_position.y > -1.0, "%s: el jugador queda en el suelo" % id)
		check(site.has_node("Wholesaler") and site.has_node("ToolShop"), "%s: tiene mayorista y ferretería" % id)
		site.open_menu("wholesale")
		var menu_text := _all_text(site.menus["wholesale"])
		site.menus["wholesale"].close()
		var expected := GameState.get_zone_species()
		check(expected.all(func(s: FishSpecies) -> bool: return menu_text.contains(s.name_key)),
			"%s: el mayorista vende las especies de la región" % id)
		var other := "FISH_SALMON" if GameState.get_zone().region == "colombia" else "FISH_MOJARRA"
		check(not menu_text.contains(other), "%s: el mayorista no vende especies de otra región" % id)
		GameState.money = 500.0
		for s in expected:
			site.cart.buy_fish(s)
		var all_from_region := true
		var orders := 0
		for i in 20:
			var order := site.spawner.make_order(GameState.get_customer_type("habitual"))
			if order:
				orders += 1
				all_from_region = all_from_region and GameState.get_species(order.species_id).region == GameState.get_zone().region
		check(orders > 0 and all_from_region, "%s: los clientes piden especies de la región" % id)
		site.queue_free()
		await get_tree().process_frame

	# Mapa: las zonas sin permiso se ven bloqueadas y dicen qué piden
	GameState.new_game()
	var locked := CityMapView.AREAS.filter(func(a: Array) -> bool: return CityMapView.is_area_locked(a))
	check(locked.size() == 4, "en una partida nueva solo el barrio está abierto en el mapa")
	GameState.unlocked_zones.append("noruega")
	check(not CityMapView.is_area_locked(CityMapView.AREAS[4]), "al comprar el permiso de Noruega se abre en el mapa")
	GameState.new_game()


# --- Empleados ----------------------------------------------------------------

## Marca todas las misiones como cumplidas (para que sus premios no cambien el dinero de la prueba).
func _skip_missions() -> void:
	for m in GameState.missions:
		GameState.missions_done.append(m.id)


func _prepare_shop_property() -> void:
	var p := GameState.get_property(LOCAL)
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = SHOP_LAYOUT.duplicate(true)


## Abre la pescadería de La Esperanza (sin clientes automáticos). Devuelve la escena.
func _open_shop() -> RenovationSite:
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + LOCAL)
	var site: RenovationSite = load(GameState.get_local(LOCAL).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 20:
		await get_tree().physics_frame
	site.shop.auto_spawn = false
	return site


## Pone un cliente directamente en la caja con un pedido.
func _customer_at_register(site: RenovationSite, species_id: String, prep := FishOrder.Prep.CLEAN) -> ShopCustomer:
	var c := site.shop.spawn_passerby(true, "habitual") as ShopCustomer
	c.browse_seconds = 999.0
	site.shop.add_to_queue(c, FishOrder.new(species_id, prep))
	c.position = c.queue_target
	c.path = PackedVector3Array()
	c.state = Customer.State.WAITING
	c.max_price_per_kg = 100.0
	return c


func _test_staff() -> void:
	print("-- Fase 8: empleados")
	GameState.new_game()
	_skip_missions()
	GameState.money = 1000.0
	GameState.reputation = 4.2
	check(GameState.employee_types.size() >= 2, "hay empleados para contratar (ayudante y domiciliario)")
	check(GameState.hire_problem("ayudante") == "EMPLOYEE_NEEDS_SHOP", "sin pescadería no se puede contratar")
	_prepare_shop_property()
	GameState.reputation = 3.0
	check(GameState.hire_problem("ayudante") == "EMPLOYEE_NEEDS_REPUTATION", "el ayudante pide reputación")
	GameState.reputation = 4.2
	var money := GameState.money
	check(GameState.hire_employee("ayudante") and GameState.is_hired("ayudante"), "se contrata al ayudante")
	check(is_equal_approx(GameState.money, money - GameState.get_employee("ayudante").hire_cost), "contratar cobra el pago único")
	check(GameState.hire_problem("ayudante") == "EMPLOYEE_ALREADY_HIRED", "no se contrata dos veces")
	var saved := GameState.to_save_dict()
	GameState.new_game()
	GameState.from_save_dict(saved)
	check(GameState.is_hired("ayudante"), "los empleados se guardan con la partida")

	# Sueldo: solo los días de pescadería abierta
	money = GameState.money
	var site := await _open_shop()
	var wage := GameState.get_employee("ayudante").wage_per_day
	check(is_equal_approx(GameState.stats["wages"], wage), "al abrir la pescadería se paga el sueldo del día")
	check(site.assistant != null and site.assistant.is_inside_tree(), "el ayudante aparece en la pescadería")
	var board := site.shop_stock.get_node("CuttingBoard") as Node3D
	check(site.assistant.position.distance_to(Vector3(board.global_position.x, 0, board.global_position.z)) < 1.6,
		"el ayudante trabaja junto a la mesa de preparación")

	# Atiende solo a un cliente con pescado del inventario
	for i in 3:
		site.shop_stock.buy_fish(GameState.get_species("mojarra"))
	var c := _customer_at_register(site, "mojarra")
	var in_stock := site.shop_stock.get_fish().size()
	check(site.assistant.try_start() and c.staff_claimed, "el ayudante toma el pedido del cliente de la caja")
	check(site.shop_stock.get_fish().size() == in_stock - 1, "el ayudante saca un pescado del inventario")
	check(site.get_objective_text() == tr("GOAL_SHOP_ASSISTANT"), "la pista avisa que el ayudante está atendiendo")
	var earned := GameState.money
	site.assistant.time_left = 0.0
	site.assistant.finish()
	check(GameState.money > earned and c.delivered == 1, "el ayudante prepara, entrega y el cliente paga")
	check(int(GameState.stats["assistant_served"]) == 1, "el resumen cuenta lo que entregó el ayudante")

	# No le quita al jugador el cliente que está atendiendo
	var c2 := _customer_at_register(site, "mojarra")
	var mine := site.shop_stock.get_fish()[0]
	site.player.interactor.grab(mine)
	check(not site.assistant.try_start() and not c2.staff_claimed, "si el jugador prepara un pescado para ese cliente, el ayudante no lo toma")
	site.player.interactor.drop()
	site.shop_stock.store_fish(mine)

	# Si el cliente se va, el pescado vuelve al inventario
	check(site.assistant.try_start(), "el ayudante atiende cuando el jugador está libre")
	var before := site.shop_stock.get_fish().size()
	site.shop.on_customer_gave_up(c2)
	site.assistant._process(0.1)
	check(site.assistant.state == ShopAssistant.State.IDLE and site.shop_stock.get_fish().size() == before + 1,
		"si el cliente se va, el ayudante devuelve el pescado")

	# Sin pescado de esa especie no puede atender
	var c3 := _customer_at_register(site, "bagre")
	check(not site.assistant.try_start(), "sin pescado de esa especie el ayudante no puede atender")
	site.shop._leave_queue(c3, "")

	# Despedir lo quita de la pescadería; el menú de empleados abre desde el tablero
	site.open_menu("reno_board")
	check(site.menus["reno_board"]._staff.visible, "el tablero del local tiene el botón Empleados")
	site.menus["reno_board"].close()
	site.open_menu("staff")
	check(site.menus["staff"].visible, "se abre el menú de empleados")
	site.menus["staff"]._on_fire("ayudante")
	check(not GameState.is_hired("ayudante") and site.assistant == null, "despedir quita al ayudante de la pescadería")
	site.menus["staff"]._on_hire("ayudante")
	check(GameState.is_hired("ayudante") and site.assistant != null, "contratar desde el menú lo pone a trabajar de una vez")
	site.menus["staff"].close()
	GameState.advance_minutes(24 * 60)
	site.menus["summary"].close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false

	# En la calle no se paga sueldo
	GameState.advance_day("barrio")
	GameState.start_day()
	check(is_equal_approx(GameState.stats["wages"], 0.0), "los días en la calle no se paga sueldo")
	GameState.day_running = false
	GameState.new_game()


# --- Domicilios y restaurantes ------------------------------------------------

## Un pescado ya preparado para un pedido (sin pasar por la tabla).
func _ready_fish(site: Node, species_id: String, prep: int) -> FishItem:
	var s := GameState.get_species(species_id)
	var fish := FishItem.create(s, s.average_weight(), 95.0)
	site.add_child(fish)
	for step in FishOrder.steps_for(prep as FishOrder.Prep):
		fish.add_step(step)
	return fish


func _test_deliveries() -> void:
	print("-- Fase 8: domicilios y restaurantes")
	GameState.new_game()
	GameState.money = 1000.0
	GameState.reputation = 3.6
	_prepare_shop_property()
	var site := await _open_shop()
	check(site.delivery_desk == null, "sin domiciliario no hay canasta de domicilios")
	GameState.reputation = 4.2
	site.menus["staff"]._on_hire("repartidor")
	var desk := site.delivery_desk
	check(desk != null and desk.is_inside_tree(), "al contratar al domiciliario aparece la canasta de domicilios")
	desk.auto_orders = false
	var board := site.get_node("TaskBoard") as Node3D
	check(desk.global_position.distance_to(Vector3(board.global_position.x, 0, board.global_position.z)) < 0.8,
		"la canasta queda debajo del tablero")

	# Un domicilio normal
	var order := desk.new_order(0)
	check(desk.orders.size() == 1 and not order.restaurant and int(order.quantity) <= 2, "llega un domicilio por teléfono")
	check(GameState.get_species(order.species).region == "colombia", "el domicilio pide una especie de la región")
	site.shop_stock.buy_fish(GameState.get_species(order.species))
	check(site.get_objective_text().contains(desk.order_text(order)), "la pista muestra el domicilio pendiente")
	var wrong := _ready_fish(site, order.species, FishOrder.Prep.WHOLE if order.prep != FishOrder.Prep.WHOLE else FishOrder.Prep.FILLET)
	check(not desk.can_receive(wrong), "la canasta no recibe un pescado mal preparado")
	wrong.queue_free()
	var money := GameState.money
	for i in int(order.quantity):
		var fish := _ready_fish(site, order.species, order.prep)
		site.player.interactor.grab(fish)
		check(site.player.interactor.give_to(desk), "el pescado preparado se deja en la canasta (%d)" % (i + 1))
	check(desk.orders.is_empty() and int(GameState.stats["deliveries"]) == 1, "al completar el pedido sale el domiciliario")
	check(GameState.money > money + GameState.balance.delivery_fee, "el domicilio se cobra con el envío")

	# La tabla prepara (y empaca) un domicilio aunque no haya clientes en la caja
	var d := desk.new_order(0)
	d.prep = FishOrder.Prep.STEAKS
	d.quantity = 1
	var board_node := site.shop_stock.get_node("CuttingBoard") as CuttingBoard
	var raw := FishItem.create(GameState.get_species(d.species), 0.8, 95.0)
	site.add_child(raw)
	site.player.interactor.grab(raw)
	site.player.interactor.give_to(board_node)
	var guard := 0
	while board_node.needs_work() and guard < 600:
		board_node.work(0.1)
		guard += 1
	check(raw.is_ready_for(FishOrder.new(d.species, FishOrder.Prep.STEAKS)), "la tabla prepara y empaca un domicilio aunque no haya clientes")
	board_node.interact(site.player)
	check(site.player.interactor.give_to(desk) and not desk.orders.has(d), "el domicilio preparado en la tabla se entrega en la canasta")

	# Precio máximo: un domicilio no paga precios exagerados
	GameState.set_sell_price(order.species, 999.0)
	var o2 := desk.new_order(0)
	o2.species = order.species
	o2.prep = FishOrder.Prep.WHOLE
	o2.quantity = 1
	money = GameState.money
	var f2 := _ready_fish(site, o2.species, FishOrder.Prep.WHOLE)
	var kg := f2.weight_kg
	desk.receive(f2)
	var cap := GameState.get_reference_price(o2.species) * GameState.balance.delivery_max_price_factor * kg + GameState.balance.delivery_fee
	check(GameState.money - money <= cap + 0.05, "un domicilio paga como máximo un precio razonable")

	# Pedido de restaurante: más grande y mejor pagado
	var r := desk.new_order(1)
	check(r.restaurant and int(r.quantity) >= GameState.balance.restaurant_quantity_min, "los restaurantes piden varios pescados")
	check(r.minutes_left > GameState.balance.delivery_deadline_minutes, "los restaurantes dan más tiempo")
	check(desk.get_board_text().contains(tr("DELIVERY_RESTAURANT_TAG")), "la canasta marca los pedidos de restaurante")

	# Si no se completa a tiempo, se cancela y baja la reputación
	var rep := GameState.reputation
	r.minutes_left = 0.5
	desk._process(1.0)
	check(desk.orders.is_empty() and GameState.reputation < rep and int(GameState.stats["deliveries_lost"]) == 1,
		"un domicilio que no llega a tiempo se cancela y baja la reputación")

	# Llegan pedidos solos durante el día (con el tiempo)
	desk.auto_orders = true
	GameState.time_minutes = 10 * 60
	var arrived := false
	for i in 400:
		desk._process(1.0)
		if not desk.orders.is_empty():
			arrived = true
			break
	check(arrived, "durante el día llegan domicilios solos")
	check(desk.orders.size() <= GameState.balance.delivery_max_pending, "no se acumulan más de %d domicilios" % GameState.balance.delivery_max_pending)
	desk.auto_orders = false

	GameState.advance_minutes(24 * 60)
	var summary_text: String = site.menus["summary"]._body.text
	check(summary_text.contains(tr("SUMMARY_DELIVERIES").get_slice("%", 0).strip_edges()), "el resumen muestra los domicilios")
	site.menus["summary"].close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()


# --- Higiene e inspección del local ------------------------------------------

func _test_shop_inspection() -> void:
	print("-- Fase 8: higiene e inspección del local")
	GameState.new_game()
	GameState.money = 1000.0
	GameState.reputation = 3.5
	_prepare_shop_property()
	var site := await _open_shop()
	var insp := site.inspection
	check(insp != null and insp.get_messes().is_empty(), "la pescadería empieza limpia")

	# Escamar deja manchas a veces; cortar en postas no
	check(insp.on_prep_step(FishOrder.Step.STEAKS, Vector3.ZERO, 0.0) == null, "cortar en postas no ensucia el piso")
	check(insp.on_prep_step(FishOrder.Step.SCALE, Vector3.ZERO, 0.99) == null, "escamar no siempre ensucia")
	var mess := insp.on_prep_step(FishOrder.Step.SCALE, Vector3.ZERO, 0.0)
	check(mess != null and insp.get_messes().size() == 1, "escamar puede dejar escamas y sangre en el piso")
	var l := site.local
	var far := insp.on_prep_step(FishOrder.Step.GUT, Vector3(50, 0, 50), 0.0)
	check(far.position.x <= l.room_max.x and far.position.z <= l.room_max.y, "las manchas quedan dentro del local")

	# La tabla del local avisa cuando se escama
	var board := site.shop_stock.get_node("CuttingBoard") as CuttingBoard
	var steps := []
	board.step_done.connect(func(step: int) -> void: steps.append(step))
	var fish := FishItem.create(GameState.get_species("mojarra"), 0.5, 95.0)
	site.add_child(fish)
	site.player.interactor.grab(fish)
	site.player.interactor.give_to(board)
	var guard := 0
	while board.needs_work() and guard < 400:
		board.work(0.1)
		guard += 1
	check(steps.has(FishOrder.Step.SCALE), "preparar en la tabla del local cuenta para las manchas")

	# Limpiar con clic sostenido
	check(mess.needs_work() and mess.get_interaction_text() != "", "una mancha se limpia manteniendo clic")
	var before := insp.get_messes().size()
	for i in 40:
		mess.work(0.1)
	check(mess.cleaned and insp.get_messes().size() == before - 1, "al limpiar, la mancha desaparece")
	board.take_fish().queue_free()
	site.shop_stock.buy_fish(GameState.get_species("bagre"))
	check(site.get_objective_text() == tr("GOAL_SHOP_CLEAN") % insp.get_messes().size(), "la pista pide limpiar las manchas")

	# Inspección: aprobada con el local limpio, reprobada con manchas y pescado dañado
	for m in insp.get_messes():
		m.queue_free()
	await get_tree().process_frame
	var rep := GameState.reputation
	check(insp.evaluate() == 100 and GameState.reputation > rep, "con el local limpio la inspección aprueba y sube la reputación")
	for i in 4:
		insp.on_prep_step(FishOrder.Step.GUT, Vector3.ZERO, 0.0)
	site.shop_stock.buy_fish(GameState.get_species("mojarra"))
	site.shop_stock.get_fish()[0].freshness = 5.0
	var money := GameState.money
	rep = GameState.reputation
	var score := insp.evaluate()
	check(score < GameState.balance.shop_inspection_pass_score, "con manchas y pescado dañado la inspección reprueba (%d)" % score)
	check(GameState.money < money and GameState.reputation < rep, "reprobar cobra multa y baja la reputación")

	# El inspector llega caminando a la hora programada, revisa y se va
	insp.score = -1
	insp.minute = GameState.time_minutes - 1.0
	insp._process(0.1)
	check(is_instance_valid(insp.inspector), "el inspector llega a la pescadería")
	var inspector := insp.inspector
	for i in 900:
		await get_tree().physics_frame
		if insp.score >= 0:
			break
	check(insp.score >= 0, "el inspector camina hasta la caja y da su resultado")
	for i in 900:
		await get_tree().physics_frame
		if not is_instance_valid(inspector):
			break
	check(not is_instance_valid(inspector), "el inspector se va por la puerta")

	# Las manchas quedan de un día para otro
	var count := insp.get_messes().size()
	GameState.advance_minutes(24 * 60)
	check((GameState.get_property(LOCAL).messes as Array).size() == count, "las manchas se guardan al cerrar el día")
	check(site.menus["summary"]._body.text.contains(tr("SUMMARY_SHOP_INSPECTION_FAIL") % insp.score)
		or site.menus["summary"]._body.text.contains(tr("SUMMARY_SHOP_INSPECTION_PASS") % insp.score), "el resumen muestra la inspección")
	site.menus["summary"].close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	var site2 := await _open_shop()
	check(site2.inspection.get_messes().size() == count, "al día siguiente las manchas siguen ahí")
	GameState.advance_minutes(24 * 60)
	site2.menus["summary"].close()
	site2.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()


# --- Misiones y logros ---------------------------------------------------------

func _test_goals() -> void:
	print("-- Fase 8: misiones y logros")
	GameState.new_game()
	check(GameState.missions.size() >= 12 and GameState.achievements.size() >= 10, "hay misiones y logros")
	var ids := {}
	var all_valid := true
	for g in GameState.missions + GameState.achievements:
		all_valid = all_valid and not ids.has(g.id + str(g.reward > 0.0)) and g.target > 0.0
		ids[g.id + str(g.reward > 0.0)] = true
		if g.kind == GoalData.Kind.ZONE:
			all_valid = all_valid and GameState.get_zone(g.target_id).id == g.target_id
		if g.kind in [GoalData.Kind.LOCAL_OWNED, GoalData.Kind.LOCAL_COMPLETED] and g.target_id != "":
			all_valid = all_valid and GameState.get_local(g.target_id) != null
	check(all_valid, "las misiones y logros apuntan a zonas y locales que existen")
	check(GameState.missions.all(func(m: GoalData) -> bool: return m.reward > 0.0), "todas las misiones dan premio")
	check(GameState.achievements.all(func(a: GoalData) -> bool: return a.steam_api_name != ""), "todos los logros tienen su nombre para Steam")
	check(GameState.next_mission().id == "first_sales", "la primera misión es vender 20 pescados")

	# Vender cuenta para las misiones (contando lo que va del día)
	GameState.start_day()
	GameState.stats["fish_sold"] = 19
	var first := GameState.next_mission()
	check(not GameState.is_goal_met(first) and GameState.goal_progress_text(first) == "19/20", "el avance se ve como 19/20")
	var money := GameState.money
	GameState.stats["fish_sold"] = 20
	GameState.check_goals()
	check(GameState.missions_done.has("first_sales") and is_equal_approx(GameState.money, money + first.reward),
		"al cumplir una misión se paga el premio")
	check(GameState.achievements_unlocked.has("first_sale"), "vender desbloquea el logro de la primera venta")
	GameState.check_goals()
	check(is_equal_approx(GameState.money, money + first.reward), "el premio de una misión se paga una sola vez")

	# Al terminar el día, lo del día pasa a lo acumulado (sin contarlo dos veces)
	GameState.end_day()
	check(int(GameState.lifetime.get("fish_sold", 0)) == 20 and GameState.lifetime_value("fish_sold") == 20.0,
		"las ventas del día se suman a lo acumulado al terminar")
	check(int(GameState.lifetime.get("days", 0)) == 1, "se cuentan los días jugados")

	# Otras metas: zona, herramienta, local, empleados
	GameState.money = 5000.0
	GameState.reputation = 3.6
	GameState.unlock_zone("plaza")
	check(GameState.missions_done.has("plaza"), "comprar el permiso de la plaza cumple su misión")
	GameState.buy_tool(ToolData.Category.KNIFE)
	check(GameState.missions_done.has("first_tool"), "comprar una mejora cumple su misión")
	check(GameState.missions_done.has("reputation_3"), "la reputación cumple su misión")
	GameState.reputation = 4.0
	# El local listo de la plaza es la segunda pescadería (Fase 12, Paso 5): pide La Esperanza arreglada.
	GameState.buy_local("local_esperanza")
	check(GameState.missions_done.has("first_local") and not GameState.missions_done.has("renovated"), "comprar el local abandonado cumple su misión")
	GameState.get_property("local_esperanza")["completed"] = true
	GameState.buy_local("local_plaza")
	check(GameState.missions_done.has("renovated") and GameState.missions_done.has("second_shop"), "con La Esperanza arreglada, el local listo de la plaza cumple la segunda pescadería")

	# Se guardan con la partida; los logros son de la computadora
	var saved := GameState.to_save_dict()
	GameState.new_game()
	check(GameState.missions_done.is_empty() and GameState.achievements_unlocked.has("first_sale"),
		"una partida nueva reinicia las misiones, pero no los logros")
	GameState.from_save_dict(saved)
	check(GameState.missions_done.has("plaza") and int(GameState.lifetime.get("fish_sold", 0)) == 20, "las misiones se guardan con la partida")
	GameState._load_achievements()
	check(GameState.achievements_unlocked.has("first_sale"), "los logros quedan guardados en un archivo aparte")

	# En prueba rápida (F6) no se desbloquean logros
	GameState.quick_test = true
	GameState.money = 20000.0
	GameState.check_goals()
	check(not GameState.achievements_unlocked.has("tycoon"), "la prueba rápida no desbloquea logros")
	GameState.quick_test = false

	# Página de misiones y logros en la pausa
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	add_child(site)
	await get_tree().process_frame
	var pause := site.get_node("PauseMenu")
	pause.open()
	pause._open_goals()
	await get_tree().process_frame
	var goals: GoalsPage = pause._goals
	check(goals.visible and goals._body.get_child_count() > 20, "la pausa muestra la página de misiones y logros")
	pause._close_options()
	pause.resume()
	GameState.advance_minutes(24 * 60)
	# Con lo que pide (su descripción) y no solo el nombre (revisión del Paso 5 de la Fase 12).
	check(site.menus["summary"]._tomorrow.text.contains(DaySummary.mission_line(GameState.next_mission())), "el resumen del día muestra la próxima misión")
	site.menus["summary"].close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()


## Todo el texto visible de un menú (para buscar palabras en las pruebas).
func _all_text(node: Node) -> String:
	var parts: PackedStringArray = []
	if node is Label:
		parts.append((node as Label).text)
	elif node is Button:
		parts.append((node as Button).text)
	for child in node.get_children():
		parts.append(_all_text(child))
	return "\n".join(parts)
