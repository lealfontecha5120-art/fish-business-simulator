class_name CustomerSpawner
extends Node3D
## Hace aparecer personas en la acera según la hora y la reputación (GDD 7.2),
## maneja la fila de la carretilla y cobra las ventas.

const GROUP := "customer_spawner"

@export var cart: FishCart
@export var street_half_length := 40.0
## Z de la acera por donde caminan y donde hacen la fila.
@export var sidewalk_z := 6.4
## Distancia antes de la carretilla donde deciden si compran.
@export var decision_distance := 4.0
@export var queue_spacing := 1.5
## Si es false no llegan clientes solos (lo usan las pruebas automáticas).
@export var auto_spawn := true

var customers: Array[Customer] = []
var queue: Array[Customer] = []


func _ready() -> void:
	add_to_group(GROUP)
	GameState.day_ended.connect(func(_summary: Dictionary) -> void: send_everyone_home())


func _process(delta: float) -> void:
	if not GameState.day_running or not auto_spawn:
		return
	# Llegadas al azar con la tasa del momento (proceso de Poisson).
	if randf() < GameState.passersby_per_second() * delta:
		spawn_passerby()


func _cart_x() -> float:
	return cart.global_position.x if cart else 0.0


func spawn_passerby(force_buyer := false) -> Customer:
	var c := Customer.new()
	c.spawner = self
	c.walk_direction = 1.0 if randf() < 0.5 else -1.0
	c.street_half_length = street_half_length
	c.speed = GameState.balance.customer_speed * randf_range(0.85, 1.15)
	c.wants_to_buy = force_buyer or randf() < GameState.balance.base_interest
	c.decision_x = _cart_x() - c.walk_direction * decision_distance
	c.position = Vector3(-c.walk_direction * (street_half_length - 0.5), 0.15,
		sidewalk_z + randf_range(-0.25, 0.25))
	c.left_street.connect(_on_customer_left_street)
	add_child(c)
	customers.append(c)
	return c


# --- Decidir y hacer la fila ----------------------------------------------

func on_customer_decide(c: Customer) -> void:
	if not c.wants_to_buy or queue.size() >= GameState.balance.max_queue or not GameState.day_running:
		return
	var order := make_order()
	if order == null:
		c.say("CUSTOMER_NOTHING")
		return
	var b := GameState.balance
	var species := GameState.get_species(order.species_id)
	c.max_price_per_kg = species.reference_price_per_kg * randf_range(b.price_tolerance_min, b.price_tolerance_max)
	if GameState.get_sell_price(order.species_id) > c.max_price_per_kg:
		c.say("CUSTOMER_TOO_EXPENSIVE")
		GameState.stats["too_expensive"] += 1
		GameState.change_reputation(b.rep_too_expensive)
		return
	add_to_queue(c, order)


func add_to_queue(c: Customer, order: FishOrder) -> void:
	c.join_queue(order, GameState.balance.customer_patience_seconds)
	queue.append(c)
	_update_queue_targets()


func _update_queue_targets() -> void:
	for i in queue.size():
		queue[i].queue_target = Vector3(_cart_x() + i * queue_spacing, 0.15, sidewalk_z)


## Unidades disponibles de una especie (carretilla + tabla) que no están ya pedidas.
func available_stock(species_id: String) -> int:
	var n := cart.stock_of(species_id) if cart else 0
	var board := cart.get_node_or_null("CuttingBoard") as CuttingBoard if cart else null
	if board and board.fish and board.fish.species.id == species_id:
		n += 1
	for c in queue:
		if c.order.species_id == species_id:
			n -= 1
	return n


## Crea un pedido según lo que le gusta al barrio y lo que hay disponible.
func make_order() -> FishOrder:
	var all_species := GameState.species
	var weights := all_species.map(func(s: FishSpecies) -> float: return s.demand_weight)
	var wanted: FishSpecies = all_species[Economy.weighted_index(weights)]
	if available_stock(wanted.id) <= 0:
		var options := all_species.filter(func(s: FishSpecies) -> bool: return available_stock(s.id) > 0)
		if options.is_empty() or randf() < 0.5:
			return null
		wanted = options[randi() % options.size()]
	var prep: FishOrder.Prep = Economy.weighted_index(GameState.balance.prep_weights) as FishOrder.Prep
	return FishOrder.new(wanted.id, prep)


func get_front_order() -> FishOrder:
	return queue[0].order if not queue.is_empty() else null


# --- Vender ------------------------------------------------------------

## Cobra la venta. Devuelve true si el cliente aceptó el pescado.
func serve(c: Customer, fish: FishItem) -> bool:
	var b := GameState.balance
	var species := fish.species
	var wait_fraction := 1.0 - c.patience / c.max_patience
	var sale := Economy.compute_sale(GameState.get_sell_price(species.id), c.max_price_per_kg,
		species.reference_price_per_kg, fish.weight_kg, fish.freshness, wait_fraction, b)
	GameState.change_reputation(sale.reputation)
	if not sale.accepted:
		if sale.reason == "bad_fish":
			GameState.stats["bad_fish"] += 1
			_leave_queue(c, "CUSTOMER_BAD_FISH")
		else:
			GameState.stats["too_expensive"] += 1
			_leave_queue(c, "CUSTOMER_TOO_EXPENSIVE")
		return false

	GameState.earn(sale.pay, "revenue")
	if sale.tip > 0.0:
		GameState.earn(sale.tip, "tips")
	GameState.stats["served"] += 1
	GameState.stats["kg_sold"] += fish.weight_kg
	var total: float = sale.pay + sale.tip
	GameState.report(tr("SALE_DONE") % GameState.format_money(total)
		+ ("  " + tr("SALE_TIP") if sale.tip > 0.0 else ""))
	fish.queue_free()
	var mood := "CUSTOMER_HAPPY" if sale.satisfaction >= 0.85 else "CUSTOMER_OK"
	_leave_queue(c, mood)
	return true


func on_customer_gave_up(c: Customer) -> void:
	GameState.stats["lost"] += 1
	GameState.change_reputation(GameState.balance.rep_lost_customer)
	_leave_queue(c, "CUSTOMER_GAVE_UP")


func _leave_queue(c: Customer, say_key: String) -> void:
	queue.erase(c)
	c.leave(say_key)
	_update_queue_targets()


func _on_customer_left_street(c: Customer) -> void:
	customers.erase(c)
	queue.erase(c)


func send_everyone_home() -> void:
	for c in queue.duplicate():
		_leave_queue(c, "")
	for c in customers:
		if c.state == Customer.State.WALKING:
			c.leave("")


func clear_all() -> void:
	for c in customers:
		c.queue_free()
	customers.clear()
	queue.clear()
