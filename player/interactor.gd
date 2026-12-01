class_name Interactor
extends Node
## Detecta el objeto al que mira el jugador y permite agarrar, soltar, lanzar o usar.
##
## Un objeto es "usable" si tiene los métodos `get_interaction_text()` e
## `interact(player)`. Los objetos agarrables son `PickableItem`.

signal prompt_changed(text: String)

## Distancia máxima para interactuar, en metros (medida desde la cabeza).
@export var reach := 2.5
@export var throw_speed := 7.0
## Posición donde se sostiene el objeto, relativa a la cabeza.
@export var hold_offset := Vector3(0.0, -0.25, -1.1)
## Si el objeto queda más lejos que esto (atascado), se suelta solo.
@export var max_hold_distance := 2.5
## Capas que detecta el rayo: mundo (1) + objetos (3).
@export_flags_3d_physics var ray_mask := 5

var player: Player
var held_item: PickableItem = null
var focused: Object = null

var _last_prompt := ""


func _ready() -> void:
	player = get_parent() as Player


func _physics_process(_delta: float) -> void:
	_update_focus()
	if held_item:
		_move_held_item()
	_update_prompt()


## El rayo sale de la cabeza en la dirección de la mirada. En tercera persona
## la cámara está alineada detrás de la cabeza, así que la mira coincide.
func _update_focus() -> void:
	focused = null
	if held_item:
		return
	var from := player.head.global_position
	var to := from - player.head.global_basis.z * reach
	var query := PhysicsRayQueryParameters3D.create(from, to, ray_mask, [player.get_rid()])
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var collider: Object = hit["collider"]
	if collider is PickableItem or (collider and collider.has_method("interact")):
		focused = collider


func _update_prompt() -> void:
	var text := ""
	if held_item:
		text = tr("PROMPT_HOLDING")
	elif focused and focused.has_method("get_interaction_text"):
		text = focused.get_interaction_text()
	if text != _last_prompt:
		_last_prompt = text
		prompt_changed.emit(text)


func _unhandled_input(event: InputEvent) -> void:
	if not player.input_enabled:
		return
	if event.is_action_pressed("interact"):
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and event is InputEventMouseButton:
			return  # Ese clic sirve para recapturar el ratón, no para interactuar.
		try_interact()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("throw") and held_item:
		throw()
		get_viewport().set_input_as_handled()


## Acción principal: soltar lo que tiene, agarrar lo que mira o usarlo.
func try_interact() -> void:
	if held_item:
		drop()
	elif focused is PickableItem:
		grab(focused as PickableItem)
	elif focused and focused.has_method("interact"):
		focused.interact(player)


func grab(item: PickableItem) -> void:
	held_item = item
	item.on_grabbed()


func drop() -> void:
	if held_item == null:
		return
	held_item.on_released()
	held_item = null


func throw() -> void:
	if held_item == null:
		return
	var item := held_item
	drop()
	item.linear_velocity = -player.head.global_basis.z * throw_speed


func get_hold_position() -> Vector3:
	return player.head.global_transform * hold_offset


## Mueve el objeto hacia el punto de agarre usando su velocidad, así sigue
## chocando con paredes en lugar de atravesarlas.
func _move_held_item() -> void:
	if not is_instance_valid(held_item):
		held_item = null
		return
	var to_target := get_hold_position() - held_item.global_position
	if to_target.length() > max_hold_distance:
		drop()
		return
	held_item.linear_velocity = to_target * 18.0
	held_item.angular_velocity = held_item.angular_velocity.lerp(Vector3.ZERO, 0.3)
