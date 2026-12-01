class_name NpcAnimator
extends Node
## Mueve brazos y piernas de una persona hecha con figuras cuando camina (balanceo simple),
## y la gira hacia donde camina. No necesita que el personaje le avise: mira cuánto se movió.

const SWING := 0.6
const STEP_RATE := 9.0

## Si es true, la persona gira hacia donde camina (los NPC). El jugador gira con el ratón.
var turn_with_movement := true
var _body: Node3D
var _last := Vector3.ZERO
var _phase := 0.0
var _parts := {}


func _ready() -> void:
	_body = get_parent() as Node3D
	for part in ["LegL", "LegR", "ArmL", "ArmR"]:
		_parts[part] = _body.get_node_or_null(part)
	_last = _body.global_position


func _process(delta: float) -> void:
	if _body == null or delta <= 0.0:
		return
	var moved := _body.global_position - _last
	_last = _body.global_position
	moved.y = 0.0
	var speed := moved.length() / delta
	var walking := speed > 0.2 and speed < 20.0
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


func _rotate(part: String, angle: float) -> void:
	var node: Node3D = _parts.get(part)
	if node:
		node.rotation.x = angle
