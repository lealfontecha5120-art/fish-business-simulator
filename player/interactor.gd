class_name Interactor
extends Node
## Detecta el objeto al que mira el jugador y permite agarrar, soltar, lanzar,
## entregar, usar y trabajar (mantener clic).
##
## Interfaces que puede tener un objeto (se revisan por nombre de método):
## - Usable:      get_interaction_text(), interact(player)
## - Secundaria:  secondary_interact(player)        (clic derecho sin nada en la mano)
## - Trabajo:     needs_work() -> bool, work(delta)  (mantener clic izquierdo / E)
## - Receptor:    can_receive(item), get_receive_text(item), receive(item) -> bool
## Los objetos agarrables son `PickableItem`.

signal prompt_changed(text: String)

## Distancia máxima para interactuar, en metros (medida desde la cabeza).
@export var reach := 3.0
@export var throw_speed := 7.0
## Posición donde se sostiene el objeto, relativa a la cabeza.
@export var hold_offset := Vector3(0.0, -0.25, -1.1)
## Si el objeto queda más lejos que esto (atascado), se suelta solo.
@export var max_hold_distance := 2.5
## Capas que detecta el rayo: mundo (1) + objetos (3) + clientes (4) + renovación (5).
@export_flags_3d_physics var ray_mask := 29

var player: Player
## Objeto en el que se trabaja solo con un clic (opción de accesibilidad).
var auto_work_target: Object = null
var held_item: PickableItem = null
var focused: Object = null
## En qué se está trabajando en este cuadro (null si no se trabaja). Solo lo leen las manos de
## primera persona para mostrar la herramienta (Paso 6).
var work_target: Object = null
## Contorno de lo que se mira (Paso 6): solo dibujo.
var outline := FocusOutline.new()

var _last_prompt := ""


func _ready() -> void:
	player = get_parent() as Player


func _physics_process(delta: float) -> void:
	_update_focus()
	if auto_work_target and (not is_instance_valid(auto_work_target) or focused != auto_work_target
			or not auto_work_target.needs_work() or held_item):
		auto_work_target = null
	work_target = null
	if held_item:
		_move_held_item()
	elif (_is_working_input() or auto_work_target) and focused and focused.has_method("needs_work") and focused.needs_work():
		work_target = focused
		focused.work(delta)
	_update_prompt()
	_update_outline()


## El contorno va en lo que se mira mientras el jugador puede usarlo (no en menús ni en el modo foto).
func _update_outline() -> void:
	var show := focused is Node and player.input_enabled \
		and player.get_tree().get_nodes_in_group("photo_mode_on").is_empty()
	outline.set_target(focused as Node if show else null)


func _exit_tree() -> void:
	outline.clear()


func _is_working_input() -> bool:
	if not player.input_enabled or not Input.is_action_pressed("interact"):
		return false
	# Con el ratón suelto (menús, Alt+Tab) el clic no cuenta como trabajo; la tecla y el mando sí.
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or _interact_key_or_pad_pressed() \
		or DisplayServer.get_name() == "headless"


## true si se mantiene una tecla o un botón del mando de "usar" (no el ratón), aunque se haya reasignado.
static func _interact_key_or_pad_pressed() -> bool:
	for ev in InputMap.action_get_events("interact"):
		if ev is InputEventKey:
			var k := ev as InputEventKey
			if (k.physical_keycode != KEY_NONE and Input.is_physical_key_pressed(k.physical_keycode)) \
					or (k.keycode != KEY_NONE and Input.is_key_pressed(k.keycode)):
				return true
		elif ev is InputEventJoypadButton:
			for device in Input.get_connected_joypads():
				if Input.is_joy_button_pressed(device, (ev as InputEventJoypadButton).button_index):
					return true
	return false


## El rayo sale de la cabeza en la dirección de la mirada. En tercera persona
## la cámara está alineada detrás de la cabeza, así que la mira coincide.
func _update_focus() -> void:
	focused = null
	var from := player.head.global_position
	var to := from - player.head.global_basis.z * reach
	var exclude: Array[RID] = [player.get_rid()]
	if held_item:
		exclude.append(held_item.get_rid())
	var query := PhysicsRayQueryParameters3D.create(from, to, ray_mask, exclude)
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var collider: Object = hit["collider"]
	if collider == null:
		return
	# Si el rayo toca una pieza de algo que se usa (el furgón del camión del mayorista, la caja de hielo o
	# la báscula de un puesto), cuenta como ese algo (Fase 12, Paso 2, revisión 2: en el medio del camión
	# la tecla no hacía nada).
	var target := _usable_owner(collider)
	if target:
		focused = target


## Lo que se puede usar con lo que toca el rayo: la pieza misma o algo de lo que forma parte. Una pieza que no
## se ve no cuenta (revisión 3: la pared invisible de un vehículo guardado se tomaba por la carretilla).
func _usable_owner(collider: Object) -> Object:
	var node := collider as Node
	if node is Node3D and not (node as Node3D).is_visible_in_tree():
		return null
	for i in 4:
		if node == null:
			return null
		if held_item:
			if node.has_method("can_receive"):
				return node
		elif node is PickableItem or node.has_method("interact"):
			return node
		node = node.get_parent()
	return null


func _update_prompt() -> void:
	var text := ""
	if held_item:
		text = Settings.key_text(tr("PROMPT_HOLDING"))
		if focused:
			var receive_text: String = focused.get_receive_text(held_item)
			if focused.can_receive(held_item):
				text = receive_text
			elif receive_text != "":
				text = receive_text + "\n" + text
	elif focused and focused.has_method("get_interaction_text"):
		text = Settings.adapt_hold_text(focused.get_interaction_text())
	# Las marcas {acción} se cambian por la tecla que tenga el jugador (por ejemplo "{interact}" → "E").
	text = Settings.key_text(text)
	if text != _last_prompt:
		_last_prompt = text
		prompt_changed.emit(text)


func _unhandled_input(event: InputEvent) -> void:
	if not player.input_enabled:
		return
	if event.is_action_pressed("interact"):
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and event is InputEventMouseButton:
			return  # Ese clic sirve para recapturar el ratón, no para interactuar.
		_toggle_auto_work()
		try_interact()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("offer_extra"):
		if held_item == null and focused and focused.has_method("offer_extra_interact"):
			focused.offer_extra_interact(player)
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("throw"):
		if held_item:
			throw()
		elif focused and focused.has_method("secondary_interact"):
			focused.secondary_interact(player)
		get_viewport().set_input_as_handled()


## Accesibilidad: con "mantener clic para trabajar" apagado, un clic empieza a trabajar
## (escamar, limpiar, reparar...) y otro clic, o dejar de mirarlo, lo detiene.
func _toggle_auto_work() -> void:
	if Settings.get_value("hold_to_work") or held_item:
		auto_work_target = null
		return
	if auto_work_target and auto_work_target == focused:
		auto_work_target = null
	elif focused and focused.has_method("needs_work") and focused.needs_work():
		auto_work_target = focused


## Acción principal: entregar/soltar lo que tiene, agarrar lo que mira o usarlo.
func try_interact() -> void:
	if held_item:
		if focused and focused.can_receive(held_item):
			give_to(focused)
		else:
			drop()
	elif focused is PickableItem:
		grab(focused as PickableItem)
	elif focused and focused.has_method("interact"):
		focused.interact(player)


## Entrega lo que tiene en la mano a un receptor. Si no lo acepta, lo sigue sosteniendo.
func give_to(receiver: Object) -> bool:
	if held_item == null:
		return false
	var item := held_item
	held_item = null
	if receiver.receive(item):
		# El pescado suena a golpe húmedo; el bloque de hielo, a hielo.
		Audio.play("slap" if item is FishItem else "ice", -6.0)
		return true
	held_item = item
	return false


func grab(item: PickableItem) -> void:
	held_item = item
	item.on_grabbed()
	Audio.play("grab", -8.0)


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
	Audio.play("whoosh", -6.0)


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
