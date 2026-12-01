class_name Customer
extends AnimatableBody3D
## Cliente (modelo provisional: cápsula de color). Camina por la acera; si le
## interesa, hace la fila en la carretilla, pide, espera y paga o se va.

signal left_street(customer: Customer)

enum State { WALKING, TO_QUEUE, WAITING, LEAVING }

const COLORS: Array[Color] = [
	Color(0.9, 0.35, 0.3), Color(0.3, 0.55, 0.9), Color(0.95, 0.8, 0.3),
	Color(0.4, 0.75, 0.45), Color(0.75, 0.45, 0.8), Color(0.35, 0.7, 0.75),
]

var state: State = State.WALKING
var order: FishOrder = null
var wants_to_buy := false
## Lo máximo que paga por kilo (lo decide al ver la pizarra).
var max_price_per_kg := 0.0
var patience := 70.0
var max_patience := 70.0
var speed := 1.4
## Dirección en X al caminar (+1 o -1).
var walk_direction := 1.0
## Punto en X donde decide si compra.
var decision_x := 0.0
var queue_target := Vector3.ZERO
var street_half_length := 40.0
var spawner: CustomerSpawner

var _decided := false
var _label: Label3D
var _say_key := ""


func _ready() -> void:
	sync_to_physics = false
	collision_layer = 8
	collision_mask = 0
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.7
	shape.shape = capsule
	shape.position.y = 0.85
	add_child(shape)

	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.3
	mesh.height = 1.7
	var mat := StandardMaterial3D.new()
	mat.albedo_color = COLORS[randi() % COLORS.size()]
	mesh.material = mat
	body.mesh = mesh
	body.position.y = 0.85
	add_child(body)

	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.position.y = 2.15
	_label.font_size = 36
	_label.pixel_size = 0.0026
	_label.outline_size = 10
	_label.no_depth_test = true
	add_child(_label)


func _physics_process(delta: float) -> void:
	match state:
		State.WALKING:
			position.x += walk_direction * speed * delta
			if not _decided and signf(position.x - decision_x) == walk_direction:
				_decided = true
				if spawner:
					spawner.on_customer_decide(self)
			_check_end_of_street()
		State.TO_QUEUE, State.WAITING:
			_move_towards(queue_target, delta)
			if state == State.TO_QUEUE and position.distance_to(queue_target) < 0.05:
				state = State.WAITING
			# La paciencia empieza a bajar desde que hace la fila.
			patience -= delta
			if patience <= 0.0 and spawner:
				spawner.on_customer_gave_up(self)
		State.LEAVING:
			position.x += walk_direction * speed * delta
			_check_end_of_street()
	_update_label()


func _move_towards(target: Vector3, delta: float) -> void:
	position = position.move_toward(target, speed * delta)


func _check_end_of_street() -> void:
	if absf(position.x) > street_half_length:
		left_street.emit(self)
		queue_free()


func join_queue(p_order: FishOrder, p_patience: float) -> void:
	order = p_order
	max_patience = p_patience
	patience = p_patience
	state = State.TO_QUEUE


## Se va de la calle diciendo algo (clave de traducción, puede ser "").
func leave(say_key := "") -> void:
	state = State.LEAVING
	_say_key = say_key


## Dice algo sin irse de la fila ni dejar de caminar.
func say(say_key: String) -> void:
	_say_key = say_key


func is_waiting() -> bool:
	return state == State.TO_QUEUE or state == State.WAITING


# --- Interacción con el jugador -----------------------------------------

func get_interaction_text() -> String:
	if is_waiting() and order:
		return tr("CUSTOMER_WANTS") % order.get_text(self)
	return ""


func interact(_player: Node) -> void:
	pass


func can_receive(item: PickableItem) -> bool:
	return is_waiting() and item is FishItem and (item as FishItem).is_ready_for(order)


func get_receive_text(item: PickableItem) -> String:
	if not is_waiting() or not item is FishItem:
		return ""
	var fish := item as FishItem
	if fish.is_ready_for(order):
		return tr("PROMPT_GIVE_ORDER")
	if fish.species.id != order.species_id or not fish.is_compatible_with(order):
		return tr("CUSTOMER_WRONG_ORDER") % order.get_text(self)
	return tr("CUSTOMER_NOT_READY") % tr(FishOrder.STEP_KEYS[fish.next_step_for(order)])


## Devuelve true si el cliente aceptó el pescado.
func receive(item: PickableItem) -> bool:
	if spawner == null or not can_receive(item):
		return false
	return spawner.serve(self, item as FishItem)


func _update_label() -> void:
	if is_waiting() and order:
		var p := clampf(patience / max_patience, 0.0, 1.0)
		_label.text = "%s\n%s %d%%" % [order.get_text(self), tr("CUSTOMER_PATIENCE"), int(p * 100)]
		_label.modulate = Color(1, 0.35, 0.3).lerp(Color(0.5, 1, 0.5), p)
	elif _say_key != "":
		_label.text = tr(_say_key)
		_label.modulate = Color(1, 0.95, 0.7)
	else:
		_label.text = ""
