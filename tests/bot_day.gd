extends Node
## Herramienta de balance: un "jugador robot" juega días completos en la escena real.
## Compra, prepara y entrega pedidos, acepta regateos y bota pescado dañado, con un
## retraso por pescado que imita a un jugador humano. Los eventos ocurren al azar.
## Uso (rápido, sin ventana):
##   godot --headless --fixed-fps 60 --path . res://tests/bot_day.tscn -- <días> <segundos> [barrio|plaza|giron|floridablanca|noruega|tienda|tienda_empleados] [solo_fila]
## "tienda" abre la pescadería propia de La Esperanza ya amoblada; "tienda_empleados" además
## con ayudante y domiciliario ("solo_fila": con la orden de que el ayudante no prepare domicilios). Girón, Floridablanca y Noruega empiezan como a mitad o final
## del juego (con dinero, reputación y herramientas de esa etapa).

var days := 2
## Segundos que tarda el robot en mover cada pescado (caminar, mirar, etc.).
var handling_seconds := 4.0
var zone_id := "barrio"
var site: DaySite
var cart: FishCart
var board: CuttingBoard
var spawner: CustomerSpawner
var player: Player
var _busy := 0.0
var _results: Array = []
## Domicilios que el ayudante ya había preparado (para contar los de cada día).
var _assistant_deliveries := 0
## Fase 17: el perfil de jugador sintético (tests/perfiles.gd; vacío = el robot de siempre) y su registro.
var perfil := {}
var registro: RegistroPerfil
## Clientes ya juzgados por el perfil (deja ir a algunos) y pescados ya cortados (corta mal algunos).
var _judged_customers := {}
var _judged_fish := {}
## Día en que el perfil puso los precios (y los que tenía antes, para devolverlos al día siguiente).
var _price_day := -1
var _price_before := {}


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var opts := PerfilJugador.parse_args(OS.get_cmdline_user_args())
	var args: Array[String] = opts["positional"]
	if args.size() > 0:
		days = int(args[0])
	if args.size() > 1:
		handling_seconds = float(args[1])
	if args.size() > 2:
		zone_id = args[2]
	GameState.game_active = false
	var with_staff := zone_id == "tienda_empleados"
	if with_staff:
		zone_id = "tienda"
	if zone_id == "tienda":
		GameState.new_game()
		if with_staff:
			GameState.reputation = 4.2
			GameState.money = 600.0
		var p := GameState.get_property("local_esperanza")
		p["owned"] = true
		p["completed"] = true
		p["furniture"] = [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0},
			{"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0}, {"id": "display_small", "x": -0.5, "z": -0.5, "rot": 0},
			{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.5, "rot": 0},
			{"id": "plant", "x": 4.25, "z": 3.25, "rot": 0}, {"id": "aquarium", "x": 3.5, "z": 2.0, "rot": 0}]
		if with_staff:
			GameState.hire_employee("ayudante")
			GameState.hire_employee("repartidor")
			if args.size() > 3 and args[3] == "solo_fila":
				GameState.assistant_order = "line"
		GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
		GameState.day = 1
		site = load(GameState.get_local("local_esperanza").scene_path).instantiate()
	else:
		var zone := GameState.get_zone(zone_id)
		if zone.unlock_reputation >= 4.0:
			# Zona de mitad o final del juego: dinero, reputación y herramientas de esa etapa.
			GameState.new_game()
			GameState.money = 1500.0 if zone.region == "norway" else 400.0
			GameState.reputation = zone.unlock_reputation
			for c in ToolData.Category.values():
				while GameState.get_next_tool(c) and GameState.get_next_tool(c).requires_zone == "" \
						and GameState.get_next_tool(c).level <= 3:
					GameState.tool_levels[c] = GameState.get_next_tool(c).level
			GameState.zone_id = zone_id
		site = load(zone.scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	if site is RenovationSite:
		cart = site.shop_stock
		board = cart.get_node("CuttingBoard")
		spawner = site.shop
	else:
		cart = site.cart
		board = site.board
		spawner = site.spawner
	player = site.player
	GameState.day_ended.connect(_on_day_ended)
	_setup_profile(opts)


## Fase 17: pone el perfil de jugador sintético y su registro, si se pidieron ("perfil=<id>" y "registro=<archivo>").
func _setup_profile(opts: Dictionary, act := "1") -> void:
	perfil = PerfilJugador.get_profile(str(opts.get("perfil", "")))
	if perfil.is_empty():
		return
	handling_seconds = float(perfil["segundos_pescado"])
	PerfilJugador.apply_display(perfil)
	registro = RegistroPerfil.new()
	registro.profile = perfil
	registro.path = str(opts.get("registro", ""))
	registro.act = act
	registro.doing = _doing
	add_child(registro)


## Qué está haciendo el robot (para el registro: dónde se atascó).
func _doing() -> String:
	if spawner == null or cart == null:
		return "fuera de la venta (obra, casa o menús)"
	if cart.get_fish().is_empty():
		return "sin pescado para vender"
	if spawner.queue.is_empty():
		return "sin clientes en la fila"
	return "atendiendo (%d en la fila)" % spawner.queue.size()


## Fase 17: cada mañana el perfil pone mal algunos precios (muy caros o muy baratos) y devuelve los del día anterior.
func _profile_prices() -> void:
	if perfil.is_empty() or GameState.day == _price_day:
		return
	_price_day = GameState.day
	for id: String in _price_before:
		GameState.set_sell_price(id, _price_before[id])
	_price_before.clear()
	var chance := float(perfil.get("error_precio", 0.0))
	for s: FishSpecies in GameState.get_zone_species():
		if randf() < chance:
			_price_before[s.id] = GameState.get_sell_price(s.id)
			GameState.set_sell_price(s.id, GameState.get_reference_price(s.id) * (1.6 if randf() < 0.5 else 0.6))


func _on_day_ended(summary: Dictionary) -> void:
	_results.append(summary)
	_buy_upgrades()
	print("Día %d (%s, %s, %s): ventas %s, gastos %s, ganancia %s, atendidos %d, perdidos %d, caro %d, regateos %d, robado %d, multas %s, reputación %.2f, dinero %s" % [
		summary.day, GameState.get_weekday_name(summary.day), GameState.get_weather_name(summary.weather), summary.zone,
		GameState.format_money(summary.income), GameState.format_money(summary.expenses),
		GameState.format_money(summary.profit), summary.served, summary.lost, summary.too_expensive,
		summary.haggles, summary.stolen, GameState.format_money(summary.fines), summary.reputation,
		GameState.format_money(summary.money)])
	if summary.get("activity_mode", "") == "shop":
		var prepared := 0
		if site is RenovationSite and site.assistant:
			prepared = site.assistant.deliveries_prepared - _assistant_deliveries
			_assistant_deliveries = site.assistant.deliveries_prepared
		print("    ayudante entregó %d · domicilios %d (%s; el ayudante preparó %d) · cancelados %d · sueldos %s · inspección %d" % [
			summary.get("assistant_served", 0), summary.get("deliveries", 0), GameState.format_money(summary.get("delivery_revenue", 0.0)),
			prepared, summary.get("deliveries_lost", 0), GameState.format_money(summary.get("wages", 0.0)), summary.get("shop_inspection", -1)])
	if _results.size() >= days:
		get_tree().quit()
		return
	(func() -> void:
		site.menus["summary"].close()
		site.start_next_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza" if zone_id == "tienda" else zone_id)).call_deferred()


func _process(delta: float) -> void:
	if not GameState.day_running or get_tree().paused:
		return
	var haggler := spawner.get_haggling_customer()
	if haggler:
		if spawner.can_offer_napa():
			haggler.offer_extra_interact(player)
		else:
			haggler.interact(player)
	_busy -= delta
	if _busy > 0.0:
		return
	_profile_prices()
	_restock()
	if board.fish and board.needs_work():
		board.work(delta)
		return
	# Fase 17: el perfil se equivoca en una parte de los pescados. Fase 24 (D-414): el error cuesta tiempo (rehacer:
	# devolver el pescado equivocado y sacar el que era), no el pescado entero. En el juego la tabla solo hace los
	# pasos del pedido, así que un corte no deja el pescado inservible (lo anotó la Fase 18); botarlo hacía la economía
	# de la novata simulada mucho peor que la de una persona.
	if board.fish and not perfil.is_empty() and not _judged_fish.has(board.fish.get_instance_id()):
		_judged_fish[board.fish.get_instance_id()] = true
		if randf() < float(perfil.get("error_corte", 0.0)):
			_busy = handling_seconds
			return
	var front := _target_customer()
	var order := front.order if front else null
	# Domicilios (si hay domiciliario): cuando no hay clientes o cuando uno está por vencerse.
	var desk: DeliveryDesk = site.delivery_desk if site is RenovationSite else null
	if desk and not desk.orders.is_empty() and (order == null or desk.most_urgent().minutes_left < 60.0):
		var o := desk.most_urgent()
		order = FishOrder.new(o.species, o.prep as FishOrder.Prep)
		front = null
	if order == null and site is RenovationSite and site.inspection and not site.inspection.get_messes().is_empty():
		var mess: ShopMess = site.inspection.get_messes()[0]
		_busy = mess.work_seconds()
		mess.work(_busy + 0.1)
		return
	if board.fish and order and board.fish.is_ready_for(order):
		board.interact(player)
		var target: Node = front if front else desk
		if not player.interactor.give_to(target):
			_discard_held()
		_busy = handling_seconds
		return
	if board.fish and (order == null or not board.fish.is_compatible_with(order)):
		board.secondary_interact(player)
		player.interactor.give_to(cart)
		_busy = handling_seconds * 0.5
		return
	if board.fish == null and order:
		var min_quality: int = front.ctype.min_quality if front and front.ctype else 2
		for fish in cart.get_fish():
			if fish.is_compatible_with(order) and int(fish.get_quality()) <= min_quality:
				player.interactor.grab(fish)
				player.interactor.give_to(board)
				_busy = handling_seconds
				return
		if front == null and desk:
			# Domicilio sin pescado de esa especie: se pide por teléfono.
			cart.buy_fish(GameState.get_species(order.species_id))
			_busy = handling_seconds


## El primer cliente de la fila que espera y que no está atendiendo el ayudante.
func _target_customer() -> Customer:
	for c in spawner.queue:
		# Fase 17: el perfil impaciente deja ir a una parte de los clientes (no los atiende).
		if not perfil.is_empty():
			var id := c.get_instance_id()
			if not _judged_customers.has(id):
				_judged_customers[id] = randf() < float(perfil.get("deja_ir", 0.0))
			if _judged_customers[id]:
				continue
		if c.state == Customer.State.WAITING and not c.staff_claimed:
			# Un encargo grande (el matrimonio) espera a que haya pescado; mientras, atiende a los demás.
			if c.order and c.remaining() > _stock_of(c.order.species_id):
				continue
			return c
	return null


## Pescado de esa especie en la carretilla y en la tabla (que no esté dañado).
func _stock_of(species_id: String) -> int:
	var n := 0
	for f in cart.get_fish():
		if f.species.id == species_id and f.get_quality() != Economy.Quality.BAD:
			n += 1
	if board.fish and board.fish.species.id == species_id:
		n += 1
	return n


## Bota lo dañado y compra cuando queda poco pescado, según la demanda de la zona.
func _restock() -> void:
	for fish in cart.get_fish():
		if fish.get_quality() == Economy.Quality.BAD:
			player.interactor.grab(fish)
			_discard_held()
	if cart.ice_level < 30.0:
		cart.buy_ice()
	if cart.lemons == 0:
		cart.buy_lemons()
	# Encargos grandes: compra lo que falta de esa especie.
	for c in spawner.queue:
		if c.order and c.remaining() > _stock_of(c.order.species_id):
			var missing := c.remaining() - _stock_of(c.order.species_id)
			for i in mini(missing, cart.free_slots()):
				if cart.buy_fish(GameState.get_species(c.order.species_id)) != FishCart.BuyResult.OK:
					break
			_busy = handling_seconds * 3.0
	if cart.get_fish().size() > 3 or GameState.get_hour() > 12.5:
		return
	var zone_demand: Dictionary = GameState.get_zone().species_demand
	if cart.free_slots() == 0:
		return
	var zone_species := GameState.get_zone_species()
	var weights := zone_species.map(func(s: FishSpecies) -> float:
		return s.demand_weight * float(zone_demand.get(s.id, 1.0)))
	for i in cart.free_slots():
		var s: FishSpecies = zone_species[Economy.weighted_index(weights)]
		if cart.buy_fish(s) != FishCart.BuyResult.OK:
			break
	_busy = handling_seconds * 3.0  # ir y volver del mayorista


## Al final del día compra la mejora más barata que pueda pagar (dejando $30 de reserva).
func _buy_upgrades() -> void:
	var best := -1
	for c in ToolData.Category.values():
		var next := GameState.get_next_tool(c)
		if next and GameState.tool_purchase_problem(c) == "" and GameState.money >= next.price + 30.0 * float(perfil.get("reserva", 1.0)):
			if best == -1 or next.price < GameState.get_next_tool(best).price:
				best = c
	if best != -1:
		var tool := GameState.get_next_tool(best)
		GameState.buy_tool(best)
		print("  Compra: %s (%s)" % [tr(tool.name_key), GameState.format_money(tool.price)])


func _discard_held() -> void:
	var held := player.interactor.held_item
	if held == null:
		return
	if cart.can_receive(held):
		player.interactor.give_to(cart)
	elif site.has_node("TrashCan"):
		player.interactor.give_to(site.get_node("TrashCan"))
	else:
		player.interactor.drop()
		held.queue_free()


## Fase 17: bota a la basura lo que tiene en la mano (un corte mal hecho no vuelve a la carretilla).
func _waste_held() -> void:
	var held := player.interactor.held_item
	if held == null:
		return
	if site.has_node("TrashCan"):
		player.interactor.give_to(site.get_node("TrashCan"))
	if player.interactor.held_item == held:
		player.interactor.drop()
		held.queue_free()
