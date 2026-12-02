class_name NpcAnimator
extends Node
## Mueve brazos y piernas de una persona cuando camina (balanceo simple) y la gira hacia donde
## camina. No necesita que el personaje le avise: mira cuánto se movió.
## Las personas del juego tienen esqueleto (NpcVisuals): se giran sus huesos. Los modelos de un
## pack que traigan nodos "LegL", "LegR", "ArmL" y "ArmR" también funcionan.

const SWING := 0.6
const STEP_RATE := 9.0

## Si es true, la persona gira hacia donde camina (los NPC). El jugador gira con el ratón.
var turn_with_movement := true
var _body: Node3D
var _last := Vector3.ZERO
var _phase := 0.0
var _parts := {}
var _skeleton: Skeleton3D
var _bones := {}
## Quieta y ya en su pose de descanso: no hay que mover los huesos cada cuadro (en la plaza hay
## decenas de vendedores quietos).
var _settled := false
## Lejos de la cámara se anima menos seguido (segundos que faltan para la próxima vez).
var _far_wait := 0.0
const FAR_DISTANCE := 30.0
const FAR_STEP := 0.2


func _ready() -> void:
	_body = get_parent() as Node3D
	_skeleton = _body.get_node_or_null("Model/Skeleton") as Skeleton3D
	for part in ["LegL", "LegR", "ArmL", "ArmR", "ForearmL", "ForearmR", "Hips"]:
		if _skeleton:
			_bones[part] = _skeleton.find_bone(part)
		else:
			_parts[part] = _body.get_node_or_null(part)
	_last = _body.global_position


func _process(delta: float) -> void:
	if _body == null or delta <= 0.0:
		return
	# Lejos de la cámara, unas pocas veces por segundo (con el tiempo que pasó desde la última).
	var cam := _body.get_viewport().get_camera_3d() if _body.is_inside_tree() else null
	if cam and cam.global_position.distance_squared_to(_body.global_position) > FAR_DISTANCE * FAR_DISTANCE:
		_far_wait -= delta
		if _far_wait > 0.0:
			return
		delta = FAR_STEP - _far_wait
		_far_wait = FAR_STEP
	var moved := _body.global_position - _last
	_last = _body.global_position
	moved.y = 0.0
	var speed := moved.length() / delta
	var walking := speed > 0.2 and speed < 20.0
	if walking:
		_settled = false
	elif _settled:
		return
	if walking:
		_phase += delta * STEP_RATE * clampf(speed / 1.2, 0.6, 1.6)
		# Mira hacia donde camina (las personas miran hacia -Z).
		if turn_with_movement:
			var target_yaw := atan2(-moved.x, -moved.z)
			_body.rotation.y = lerp_angle(_body.rotation.y, target_yaw, clampf(delta * 10.0, 0.0, 1.0))
	else:
		_phase = lerpf(_phase, roundf(_phase / PI) * PI, clampf(delta * 8.0, 0.0, 1.0))
		var look: Variant = _body.call("get_look_target") if _body.has_method("get_look_target") else null
		if look is Vector3:
			var to := (look as Vector3) - _body.global_position
			if Vector2(to.x, to.z).length() > 0.3:
				_body.rotation.y = lerp_angle(_body.rotation.y, atan2(-to.x, -to.z), clampf(delta * 6.0, 0.0, 1.0))
	var swing := sin(_phase) * SWING if walking else sin(_phase) * SWING * 0.3
	_rotate("LegL", swing)
	_rotate("LegR", -swing)
	_rotate("ArmL", -swing * 0.8)
	_rotate("ArmR", swing * 0.8)
	# Codos un poco doblados hacia adelante al caminar (con esqueleto; un ángulo positivo lleva
	# el antebrazo hacia el frente de la persona, que mira hacia -Z).
	var elbow := 0.25 + absf(swing) * 0.3 if walking else 0.08
	_rotate("ForearmL", elbow)
	_rotate("ForearmR", elbow)
	# Quieta, mirando a donde debe y con los brazos ya abajo: no hay más que mover.
	if not walking and absf(sin(_phase)) < 0.002 and not _body.has_method("get_look_target"):
		_settled = true


## Ángulo actual de una parte (las pruebas lo usan para ver que se mueve).
func get_angle(part: String) -> float:
	if _skeleton and _bones.get(part, -1) >= 0:
		return _skeleton.get_bone_pose_rotation(_bones[part]).get_euler().x
	var node: Node3D = _parts.get(part)
	return node.rotation.x if node else 0.0


func _rotate(part: String, angle: float) -> void:
	if _skeleton:
		var bone: int = _bones.get(part, -1)
		if bone >= 0:
			_skeleton.set_bone_pose_rotation(bone, Quaternion(Vector3.RIGHT, angle))
		return
	var node: Node3D = _parts.get(part)
	if node:
		node.rotation.x = angle
