class_name ShopAssistant
extends AnimatableBody3D
## Ayudante de mostrador (empleado). Atiende solo a los clientes de la fila con el pescado
## del local: toma uno compatible de las vitrinas o neveras, lo prepara (más lento que el
## jugador) y se lo entrega. No toma al cliente de la caja si el jugador ya está preparando
## un pescado para él. Los regateos los sigue decidiendo el jugador.
## Fase 12, Paso 7: con la orden "la fila y los domicilios" (GameState.assistant_order), cuando no hay a quién
## atender prepara los domicilios con el pescado del local y los deja en la canasta.

## Terminó de preparar un pescado (pasos que hizo), para las manchas del piso.
signal fish_prepared(steps: Array)

enum State { IDLE, WORKING }

## Tiempo mínimo por pedido (ir por el pescado y volver), en segundos reales.
const MIN_SECONDS := 2.0

var data: EmployeeData
var manager: ShopManager
var stock: ShopStock
var board: CuttingBoard
var player: Player
var state := State.IDLE
var customer: Customer
## Pedido de domicilio que está preparando (Paso 7), o {} si atiende a un cliente.
var delivery: Dictionary = {}
var fish: FishItem
var time_left := 0.0
var served := 0
## Pescados que dejó en la canasta de domicilios hoy (Paso 7).
var deliveries_prepared := 0
var _label: Label3D
var _think := 0.0


func _ready() -> void:
	sync_to_physics = false
	# Sin capa de choque: se para junto a la mesa de preparación y no debe tapar la mirada del jugador.
	collision_layer = 0
	collision_mask = 0
	var color := data.color if data else Color(0.2, 0.55, 0.85)
	_label = NpcVisuals.build(self, color, CustomerType.Hat.CAP, Color(0.95, 0.95, 0.95), null, "asistente")
	_update_label()


func _process(delta: float) -> void:
	if not GameState.day_running or manager == null or stock == null:
		return
	match state:
		State.IDLE:
			_think -= delta
			if _think <= 0.0:
				_think = 0.25
				try_start()
		State.WORKING:
			if not _task_still_valid():
				_return_fish()
			else:
				time_left -= delta
				if time_left <= 0.0:
					finish()
	_update_label()


## Busca un cliente de la fila al que pueda atender con el pescado que hay. Devuelve true si empezó.
func try_start() -> bool:
	if state != State.IDLE:
		return false
	var front := manager.get_front_customer()
	for c in manager.queue:
		if c.staff_claimed or c.state != Customer.State.WAITING or c.order == null or c.remaining() <= 0:
			continue
		if c == front and _player_is_preparing_for(c):
			continue
		var chosen := _pick_fish(c.order)
		if chosen:
			_start(c, chosen)
			return true
	return _try_start_delivery()


## Sin nadie a quién atender: un domicilio que se pueda armar con el pescado del local (si la orden lo permite).
func _try_start_delivery() -> bool:
	if GameState.assistant_order != "line_deliveries":
		return false
	var desk := _desk()
	if desk == null:
		return false
	var needs := _queue_needs()
	for o in desk.orders:
		if int(o.delivered) >= int(o.quantity):
			continue
		var order := FishOrder.new(o.species, o.prep as FishOrder.Prep)
		if _player_is_preparing_order(order) or _spare_fish(str(o.species), needs) <= 0:
			continue
		var chosen := _pick_fish(order)
		if chosen:
			_start_delivery(o, chosen, order)
			return true
	return false


## Cuántos pescados de cada especie le faltan todavía a la fila (sin contar el que el jugador ya prepara para
## alguien): para un domicilio el ayudante no se lleva un pescado que la fila necesita, aunque el domicilio pida
## otro corte (revisión del Paso 7).
func _queue_needs() -> Dictionary:
	var needs := {}
	for c in manager.queue:
		# También los que van llegando a la fila: ya pidieron (revisión del Paso 7, ronda 2).
		if not c.is_waiting() or c.order == null or c.remaining() <= 0:
			continue
		var n := c.remaining() - (1 if _player_is_preparing_for(c) else 0)
		needs[c.order.species_id] = int(needs.get(c.order.species_id, 0)) + maxi(n, 0)
	return needs


## Los pescados de esa especie que sobran en el local después de lo que necesita la fila.
func _spare_fish(species_id: String, needs: Dictionary) -> int:
	var count := 0
	for f in stock.get_fish():
		if f.species.id == species_id and f.get_quality() != Economy.Quality.BAD:
			count += 1
	return count - int(needs.get(species_id, 0))


func _desk() -> DeliveryDesk:
	return get_tree().get_first_node_in_group(DeliveryDesk.GROUP) as DeliveryDesk if is_inside_tree() else null


## El jugador ya tiene en la tabla o en la mano un pescado para ese pedido: no hace falta otro.
func _player_is_preparing_order(order: FishOrder) -> bool:
	if board and board.fish and board.fish.is_compatible_with(order):
		return true
	var held: PickableItem = player.interactor.held_item if player else null
	return held is FishItem and (held as FishItem).is_compatible_with(order)


func _start_delivery(o: Dictionary, f: FishItem, order: FishOrder) -> void:
	delivery = o
	fish = f
	stock.remove_fish(f)
	f.reparent(self)
	f.freeze = true
	f.position = Vector3(0, 1.0, -0.4)
	f.rotation = Vector3.ZERO
	time_left = maxf(work_seconds(f, order), MIN_SECONDS)
	state = State.WORKING


func _player_is_preparing_for(c: Customer) -> bool:
	if board and board.fish and board.fish.is_compatible_with(c.order):
		return true
	var held: PickableItem = player.interactor.held_item if player else null
	return held is FishItem and (held as FishItem).is_compatible_with(c.order)


## El mejor pescado del inventario para ese pedido: primero uno ya preparado, luego el más fresco.
func _pick_fish(order: FishOrder) -> FishItem:
	var best: FishItem = null
	for f in stock.get_fish():
		if not f.is_compatible_with(order) or f.get_quality() == Economy.Quality.BAD:
			continue
		if best == null or (f.is_ready_for(order) and not best.is_ready_for(order)) \
				or (f.is_ready_for(order) == best.is_ready_for(order) and f.freshness > best.freshness):
			best = f
	return best


func _start(c: Customer, f: FishItem) -> void:
	customer = c
	fish = f
	c.staff_claimed = true
	stock.remove_fish(f)
	f.reparent(self)
	f.freeze = true
	f.position = Vector3(0, 1.0, -0.4)
	f.rotation = Vector3.ZERO
	time_left = maxf(work_seconds(f, c.order), MIN_SECONDS)
	state = State.WORKING


## ¿Sigue haciendo falta lo que está preparando? (el cliente sigue esperando o el pedido sigue abierto).
func _task_still_valid() -> bool:
	if not delivery.is_empty():
		var desk := _desk()
		return desk != null and desk.orders.has(delivery) and int(delivery.delivered) < int(delivery.quantity)
	return _customer_still_waiting()


## Segundos que tarda en preparar ese pescado para el pedido (usa las herramientas del jugador).
func work_seconds(f: FishItem, order: FishOrder) -> float:
	var total := 0.0
	for step in order.required_steps():
		if not f.has_step(step):
			total += board.step_duration(step) if board else 2.0
	return total / maxf(data.work_speed if data else 0.7, 0.1)


## Termina de preparar y entrega el pescado al cliente (o lo deja en la canasta de domicilios).
func finish() -> void:
	if fish == null:
		state = State.IDLE
		return
	if not delivery.is_empty():
		_finish_delivery()
		return
	if not _customer_still_waiting():
		_return_fish()
		return
	var done_steps := []
	var step := fish.next_step_for(customer.order)
	while step != -1:
		fish.add_step(step)
		done_steps.append(step)
		step = fish.next_step_for(customer.order)
	fish_prepared.emit(done_steps)
	var c := customer
	var f := fish
	c.staff_claimed = false
	customer = null
	fish = null
	state = State.IDLE
	if manager.serve(c, f):
		# Si el cliente regatea, la venta la decide el jugador: no cuenta como entrega del ayudante.
		if not (is_instance_valid(c) and c.state == Customer.State.HAGGLING):
			served += 1
			GameState.stats["assistant_served"] = int(GameState.stats.get("assistant_served", 0)) + 1
	elif is_instance_valid(f) and f.get_parent() == self:
		fish = f
		_return_fish()


func _finish_delivery() -> void:
	var desk := _desk()
	if not _task_still_valid() or desk == null:
		_return_fish()
		return
	var order := FishOrder.new(delivery.species, delivery.prep as FishOrder.Prep)
	var done_steps := []
	var step := fish.next_step_for(order)
	while step != -1:
		fish.add_step(step)
		done_steps.append(step)
		step = fish.next_step_for(order)
	fish_prepared.emit(done_steps)
	var f := fish
	if desk.receive(f):
		fish = null
		delivery = {}
		state = State.IDLE
		deliveries_prepared += 1
	else:
		_return_fish()


func _customer_still_waiting() -> bool:
	return customer != null and is_instance_valid(customer) and customer.is_waiting() \
		and customer.state != Customer.State.HAGGLING and customer.remaining() > 0


## Devuelve el pescado que tenía al inventario (o lo deja en el piso si ya no cabe).
func _return_fish() -> void:
	if customer and is_instance_valid(customer):
		customer.staff_claimed = false
	customer = null
	delivery = {}
	if fish and is_instance_valid(fish) and not stock.store_fish(fish):
		fish.reparent(get_parent())
		fish.freeze = false
	fish = null
	state = State.IDLE


## Al final del día devuelve lo que tenga en la mano.
func put_away() -> void:
	if fish:
		_return_fish()


func get_status_text() -> String:
	if state == State.WORKING and fish and not delivery.is_empty():
		return tr("STAFF_ASSISTANT_DELIVERY") % tr(fish.species.name_key)
	if state == State.WORKING and fish:
		return tr("STAFF_ASSISTANT_WORKING") % tr(fish.species.name_key)
	return tr("STAFF_ASSISTANT_IDLE")


func _update_label() -> void:
	if _label:
		_label.text = get_status_text()
		_label.modulate = Color(0.75, 0.9, 1.0)

## Ánimo para las animaciones (solo dibujo, Paso 6): corta en la tabla mientras prepara un pedido.
func get_mood() -> StringName:
	return &"work_knife" if state == State.WORKING else &""
