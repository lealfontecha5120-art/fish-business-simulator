class_name Player
extends CharacterBody3D
## Jugador: movimiento (teclado/ratón y mando) y cámara en primera o tercera persona.

signal camera_mode_changed(third_person: bool)

@export var walk_speed := 4.0
@export var sprint_speed := 6.5
@export var jump_velocity := 4.5
## Qué tan rápido alcanza la velocidad deseada (más alto = más reactivo).
@export var acceleration := 12.0
## Grados por segundo al mirar con el stick derecho del mando.
@export var gamepad_look_speed := 150.0
@export var max_pitch_degrees := 85.0

@onready var head: Node3D = $Head
@onready var fp_camera: Camera3D = $Head/FirstPersonCamera
@onready var spring_arm: SpringArm3D = $Head/SpringArm
@onready var tp_camera: Camera3D = $Head/SpringArm/ThirdPersonCamera
@onready var body_mesh: MeshInstance3D = $Body
@onready var visor_mesh: MeshInstance3D = $Body/Visor
@onready var interactor: Interactor = $Interactor

var third_person := false
## Se desactiva en menús para que el jugador no se mueva.
var input_enabled := true

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)

## Capa visual del cuerpo del jugador. La cámara de primera persona no la
## dibuja (para no ver el propio cuerpo), pero el cuerpo sigue haciendo sombra.
const BODY_VISUAL_LAYER := 2


func _ready() -> void:
	spring_arm.add_excluded_object(get_rid())
	body_mesh.layers = BODY_VISUAL_LAYER
	visor_mesh.layers = BODY_VISUAL_LAYER
	# Modelo del pescadero (se ve en tercera persona y hace sombra; la cámara en primera
	# persona no lo dibuja). La cápsula queda oculta.
	var person := Node3D.new()
	person.name = "Person"
	add_child(person)
	NpcVisuals.build_fishmonger(person)
	_set_visual_layer(person, BODY_VISUAL_LAYER)
	body_mesh.visible = false
	fp_camera.cull_mask &= ~BODY_VISUAL_LAYER
	# Manos con la herramienta al trabajar, solo en primera persona (Paso 6).
	var hands := FpHands.new()
	hands.name = "Hands"
	hands.player = self
	fp_camera.add_child(hands)
	Settings.settings_changed.connect(_on_settings_changed)
	_on_settings_changed()
	set_third_person(false)


func _set_visual_layer(node: Node, layer: int) -> void:
	if node is VisualInstance3D:
		(node as VisualInstance3D).layers = layer
	for child in node.get_children():
		_set_visual_layer(child, layer)


func _on_settings_changed() -> void:
	var fov := float(Settings.get_value("fov"))
	fp_camera.fov = fov
	tp_camera.fov = fov


func get_active_camera() -> Camera3D:
	return tp_camera if third_person else fp_camera


func set_third_person(enabled: bool) -> void:
	third_person = enabled
	use_own_camera()
	camera_mode_changed.emit(enabled)


## Vuelve a la cámara del jugador (la que tenía) sin avisar de un cambio de cámara.
func use_own_camera() -> void:
	tp_camera.current = third_person
	fp_camera.current = not third_person


func toggle_camera() -> void:
	set_third_person(not third_person)


func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# La sensibilidad 1.0 equivale a 0.1 grados por píxel.
		var sens := float(Settings.get_value("mouse_sensitivity")) * 0.1
		var motion := (event as InputEventMouseMotion).relative
		_rotate_look(-motion.x * sens, -motion.y * sens * _invert_factor())
	elif event.is_action_pressed("toggle_camera"):
		toggle_camera()
		get_viewport().set_input_as_handled()


func _invert_factor() -> float:
	return -1.0 if Settings.get_value("invert_y") else 1.0


## Fase 22 (P-57): con "Correr: pulsar una vez", cada pulsada prende o apaga el correr, y al pararse se apaga.
var _sprint_on := false


func _sprinting(input_dir: Vector2, just_pressed: bool, held: bool) -> bool:
	if not bool(Settings.get_value("sprint_toggle")):
		_sprint_on = false
		return held
	if just_pressed:
		_sprint_on = not _sprint_on
	if input_dir.length() < 0.1:
		_sprint_on = false
	return _sprint_on


## Gira el cuerpo (izquierda/derecha) y la cabeza (arriba/abajo), en grados.
func _rotate_look(yaw_degrees: float, pitch_degrees: float) -> void:
	rotate_y(deg_to_rad(yaw_degrees))
	var limit := deg_to_rad(max_pitch_degrees)
	head.rotation.x = clampf(head.rotation.x + deg_to_rad(pitch_degrees), -limit, limit)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	var input_dir := Vector2.ZERO
	var sprinting := false
	if input_enabled:
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		sprinting = _sprinting(input_dir, Input.is_action_just_pressed("sprint"), Input.is_action_pressed("sprint"))
		var look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
		if look != Vector2.ZERO:
			# Sensibilidad del mando (Opciones, Fase 12 Paso 8): de 0,3 a 3 veces la velocidad de fábrica.
			var step := gamepad_look_speed * float(Settings.get_value("pad_sensitivity")) * delta
			_rotate_look(-look.x * step, -look.y * step * _invert_factor())
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = jump_velocity

	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y))
	direction.y = 0.0
	direction = direction.normalized() * minf(input_dir.length(), 1.0)
	var speed := (sprint_speed if sprinting else walk_speed) * (0.9 if GameState.is_tired() else 1.0)
	var weight := clampf(acceleration * delta, 0.0, 1.0)
	velocity.x = lerpf(velocity.x, direction.x * speed, weight)
	velocity.z = lerpf(velocity.z, direction.z * speed, weight)
	move_and_slide()
