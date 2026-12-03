class_name ShopCustomer
extends Customer
## Cliente dentro de la pescadería: entra por la puerta, camina por la rejilla (esquivando
## muebles), mira una vitrina, decide, hace fila en la caja, recibe su pedido y sale.

enum ShopState { ENTERING, BROWSING, IN_QUEUE, EXITING }

var shop_state: ShopState = ShopState.ENTERING
var manager: ShopManager
var path: PackedVector3Array = []
var browse_seconds := 2.5
## La vitrina que mira (G4: dos clientes no miran desde el mismo sitio).
var browse_spot := Vector3.ZERO


## En la tienda, mientras espera, mira la caja (y mientras mira una vitrina, la vitrina).
func get_look_target() -> Variant:
	if shop_state == ShopState.IN_QUEUE and manager and manager.register_center != null:
		return manager.register_center
	return null


func set_path(points: PackedVector3Array) -> void:
	path = points


func _physics_process(delta: float) -> void:
	match shop_state:
		ShopState.ENTERING, ShopState.EXITING:
			if _follow_path(delta):
				if shop_state == ShopState.ENTERING:
					shop_state = ShopState.BROWSING
				else:
					left_street.emit(self)
					queue_free()
					return
		ShopState.BROWSING:
			browse_seconds -= delta
			if browse_seconds <= 0.0 and manager:
				manager.on_customer_decide(self)
		ShopState.IN_QUEUE:
			if not path.is_empty():
				_follow_path(delta)
			else:
				position = position.move_toward(queue_target, speed * delta)
			if state == State.TO_QUEUE and position.distance_to(queue_target) < 0.05:
				state = State.WAITING
			if state != State.HAGGLING:
				patience -= delta
			if patience <= 0.0 and manager:
				manager.on_customer_gave_up(self)
	_update_label()


## Avanza por el camino. Devuelve true al llegar al final.
func _follow_path(delta: float) -> bool:
	var step := speed * delta
	while not path.is_empty() and step > 0.0:
		var target := path[0]
		var dist := position.distance_to(target)
		if dist <= step:
			position = target
			path.remove_at(0)
			step -= dist
		else:
			position = position.move_toward(target, step)
			step = 0.0
	return path.is_empty()


func join_queue(p_order: FishOrder, p_quantity: int, p_patience: float) -> void:
	super.join_queue(p_order, p_quantity, p_patience)
	shop_state = ShopState.IN_QUEUE


func leave(say_key := "") -> void:
	super.leave(say_key)
	shop_state = ShopState.EXITING
	if manager:
		set_path(manager.path_to_exit(position))


## En la fila de la tienda solo el primero (el que está en la caja) muestra su pedido
## completo; los demás solo avisan cuando se les acaba la paciencia, para que los
## textos no se encimen.
const QUEUE_WARN_PATIENCE := 0.6


func _update_label() -> void:
	super._update_label()
	if state == State.HAGGLING or not is_waiting() or order == null or manager == null:
		return
	if manager.queue.find(self) > 0:
		var p := clampf(patience / max_patience, 0.0, 1.0)
		_label.text = "%s\u00a0%d%%" % [tr("CUSTOMER_PATIENCE"), int(p * 100)] if p < QUEUE_WARN_PATIENCE else ""
		# En la fila de la tienda (gente muy junta) solo el de la caja lleva la barra de paciencia (G5); los
		# demás solo avisan con texto cuando se impacientan.
		_show_patience(false, 0.0)
		_label.position.y -= PATIENCE_GAP
