class_name NpcAnimator
extends Node
## Anima a una persona (Paso 6, docs/ESTILO.md). No necesita que el personaje le avise de nada:
## mira cuánto se movió y, si la persona lo tiene, le pregunta su ánimo (get_mood()).
## - Caminando: piernas y brazos en vaivén, la cadera sube y baja con cada paso, el pecho gira un
##   poco al revés de la cadera y los codos se doblan hacia adelante. Se gira hacia donde camina.
## - Quieta: respira, cambia el peso de pierna y de vez en cuando mira a los lados.
## - Según su ánimo: impaciente (brazos cruzados o mira el reloj), regateando (mueve la mano al
##   hablar), al comprar (paga y se va con su bolsa; si quedó contenta se despide con la mano, si
##   no, niega con la cabeza), brava al irse sin comprar (niega con la cabeza), trabajando con
##   cuchillo (ayudante), trapeando (aseador), anotando (inspector) y huyendo (ladrón).
## Las personas del juego tienen esqueleto (NpcVisuals): se giran sus huesos. Los modelos de un
## pack que traigan nodos "LegL", "LegR", "ArmL" y "ArmR" también funcionan (solo el vaivén).
## Es solo dibujo: no cambia por dónde camina nadie ni cuánto tarda.

const SWING := 0.6
const STEP_RATE := 9.0
## Cuánto sube y baja la cadera al caminar (metros de la persona de 1,70 m).
const BOB := 0.025
const BONES: Array[String] = ["Hips", "Chest", "Head", "LegL", "LegR", "ArmL", "ArmR", "ForearmL", "ForearmR"]

## Si es true, la persona gira hacia donde camina (los NPC). El jugador gira con el ratón.
var turn_with_movement := true
var _body: Node3D
var _last := Vector3.ZERO
var _phase := 0.0
var _time := 0.0
var _parts := {}
var _skeleton: Skeleton3D
var _bones := {}
var _hips_rest := Vector3.ZERO
## Mirada a un lado mientras está quieta (giro de la cabeza) y cuándo cambia.
var _glance := 0.0
var _glance_target := 0.0
var _glance_timer := 2.0
## Ánimo anterior y desde cuándo lo tiene (los gestos de despedida duran un rato).
var _mood: StringName = &""
var _mood_time := 0.0
var _rng := RandomNumberGenerator.new()
## Bolsa de la compra (aparece cuando la persona paga y se va contenta).
var _bag: Node3D
## Pose de este cuadro (hueso → ángulos de Euler).
var _pose := {}
## Lejos de la cámara se anima menos seguido (segundos que faltan para la próxima vez).
var _far_wait := 0.0
const FAR_DISTANCE := 30.0
const FAR_STEP := 0.2


func _ready() -> void:
	_body = get_parent() as Node3D
	_skeleton = _body.get_node_or_null("Model/Skeleton") as Skeleton3D
	for part in BONES:
		if _skeleton:
			_bones[part] = _skeleton.find_bone(part)
		else:
			_parts[part] = _body.get_node_or_null(part)
	if _skeleton and _bones.get("Hips", -1) >= 0:
		_hips_rest = _skeleton.get_bone_rest(_bones["Hips"]).origin
	_last = _body.global_position
	_rng.seed = hash(_body.get_instance_id())
	_time = _rng.randf() * 10.0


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
	_time += delta
	var moved := _body.global_position - _last
	_last = _body.global_position
	moved.y = 0.0
	var speed := moved.length() / delta
	var walking := speed > 0.2 and speed < 20.0
	var mood: StringName = _body.call("get_mood") if _body.has_method("get_mood") else &""
	if mood != _mood:
		_mood = mood
		_mood_time = 0.0
	else:
		_mood_time += delta
	if walking:
		_phase += delta * STEP_RATE * clampf(speed / 1.2, 0.6, 1.6)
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
	_pose.clear()
	_base_pose(walking, delta)
	_mood_pose(walking)
	_apply()


## Caminar o estar quieta.
func _base_pose(walking: bool, delta: float) -> void:
	var swing := sin(_phase) * SWING if walking else sin(_phase) * SWING * 0.3
	_put("LegL", Vector3(swing, 0, 0))
	_put("LegR", Vector3(-swing, 0, 0))
	# Brazos un poco abiertos (en Z, un ángulo negativo abre el izquierdo y uno positivo el derecho).
	_put("ArmL", Vector3(-swing * 0.8, 0, -0.04))
	_put("ArmR", Vector3(swing * 0.8, 0, 0.04))
	# Codos doblados hacia adelante (ángulo positivo: el antebrazo va al frente).
	var elbow := 0.25 + absf(swing) * 0.3 if walking else 0.1
	_put("ForearmL", Vector3(elbow, 0, 0))
	_put("ForearmR", Vector3(elbow, 0, 0))
	if walking:
		# La cadera gira con las piernas y el pecho al revés; la cabeza mira al frente.
		_put("Hips", Vector3(0, swing * 0.12, 0))
		_put("Chest", Vector3(0.04, -swing * 0.2, 0))
		_put("Head", Vector3(-0.03, swing * 0.08, 0))
		_glance = lerpf(_glance, 0.0, clampf(delta * 4.0, 0.0, 1.0))
	else:
		# Respira, cambia el peso de pierna y a ratos mira a un lado.
		var breath := sin(_time * 1.7) * 0.025
		var weight := sin(_time * 0.35) * 0.03
		_glance_timer -= delta
		if _glance_timer <= 0.0:
			_glance_target = 0.0 if _glance_target != 0.0 or _rng.randf() < 0.4 else _rng.randf_range(-0.5, 0.5)
			_glance_timer = _rng.randf_range(1.5, 4.0)
		_glance = lerpf(_glance, _glance_target, clampf(delta * 3.0, 0.0, 1.0))
		_put("Hips", Vector3(0, 0, weight))
		_put("Chest", Vector3(breath, 0, -weight * 0.6))
		_put("Head", Vector3(-breath * 0.5, _glance, 0))


## Gestos según el ánimo (encima de la pose de base). Ángulos: en X, positivo lleva el brazo o el
## antebrazo hacia el frente; en Z, positivo sube el brazo derecho por el lado (el izquierdo, con
## negativo); en Y, positivo gira la cabeza hacia la izquierda de la persona.
func _mood_pose(walking: bool) -> void:
	match _mood:
		&"impatient":
			if fmod(_mood_time, 8.0) < 4.0:
				# Brazos cruzados y niega con la cabeza cada tanto.
				_put("ArmL", Vector3(0.35, 0, 0.12))
				_put("ArmR", Vector3(0.35, 0, -0.12))
				_put("ForearmL", Vector3(1.45, -0.9, 0))
				_put("ForearmR", Vector3(1.45, 0.9, 0))
				var shake := sin(_time * 9.0) * 0.18 if fmod(_time, 4.0) < 1.0 else 0.0
				_plus("Head", Vector3(0, shake, 0))
			else:
				# Mira el reloj de la muñeca izquierda.
				_put("ArmL", Vector3(0.6, 0, 0.1))
				_put("ForearmL", Vector3(1.6, -0.5, 0))
				_put("Head", Vector3(0.35, 0.3, 0))
		&"haggle":
			# Explica con la mano derecha mientras regatea.
			var talk := sin(_time * 5.0)
			_put("ArmR", Vector3(0.55 + talk * 0.12, 0, 0.1))
			_put("ForearmR", Vector3(1.0 + talk * 0.25, 0, 0))
			_plus("Head", Vector3(sin(_time * 3.0) * 0.06, 0, 0))
		&"happy", &"paid", &"grumble":
			if _mood_time < 0.7:
				# Paga: estira la mano derecha con la plata.
				_put("ArmR", Vector3(0.9, 0, 0))
				_put("ForearmR", Vector3(0.3, 0, 0))
			else:
				# Se va con su bolsa en la mano derecha; contenta, se despide con la izquierda;
				# de mala gana, niega con la cabeza.
				_show_bag()
				if _mood == &"happy" and _mood_time < 2.0:
					_put("ArmL", Vector3(0.2, 0, -2.5))
					_put("ForearmL", Vector3(0, 0, -sin(_mood_time * 14.0) * 0.4))
				elif _mood == &"grumble" and _mood_time < 2.2:
					_plus("Head", Vector3(0.1, sin(_mood_time * 10.0) * 0.25, 0))
			if _mood == &"happy":
				_plus("Head", Vector3(-0.08, 0, 0))
		&"angry":
			# Niega con la cabeza al irse.
			if _mood_time < 1.8:
				_plus("Head", Vector3(0.1, sin(_mood_time * 12.0) * 0.3, 0))
			_plus("Chest", Vector3(0.06, 0, 0))
		&"work_knife":
			# Ayudante cortando en la tabla: la mano derecha sube y baja.
			if not walking:
				var chop := maxf(0.0, sin(_time * 8.0))
				_put("ArmR", Vector3(0.7 + chop * 0.25, 0, 0))
				_put("ForearmR", Vector3(0.6 - chop * 0.3, 0, 0))
				_put("ArmL", Vector3(0.6, 0, 0.1))
				_put("ForearmL", Vector3(0.7, 0, 0))
				_plus("Head", Vector3(0.35, 0, 0))
				_plus("Chest", Vector3(0.12, 0, 0))
		&"work_mop":
			# Aseador trapeando: los dos brazos van y vienen.
			if not walking:
				var mop := sin(_time * 3.5)
				_put("ArmR", Vector3(0.6 + mop * 0.3, 0, 0))
				_put("ArmL", Vector3(0.5 + mop * 0.3, 0, 0))
				_put("ForearmR", Vector3(0.5, 0, 0))
				_put("ForearmL", Vector3(0.6, 0, 0))
				_plus("Chest", Vector3(0.18, mop * 0.12, 0))
				_plus("Head", Vector3(0.2, 0, 0))
		&"inspect":
			# Inspector anotando en su tabla.
			_put("ArmL", Vector3(0.5, 0, 0.1))
			_put("ForearmL", Vector3(1.2, -0.3, 0))
			_put("ArmR", Vector3(0.45, 0, -0.05))
			_put("ForearmR", Vector3(1.1 + sin(_time * 6.0) * 0.08, 0.3, 0))
			_plus("Head", Vector3(0.3, 0, 0))
		&"run":
			# Ladrón huyendo: inclinado hacia adelante.
			_plus("Chest", Vector3(0.25, 0, 0))
			_plus("Head", Vector3(-0.15, 0, 0))


## Bolsa con el pescado comprado, colgando de la mano derecha (aparece al pagar).
func _show_bag() -> void:
	if _bag or _skeleton == null or _bones.get("ForearmR", -1) < 0:
		return
	var attach := BoneAttachment3D.new()
	attach.name = "BagAttachment"
	attach.bone_name = "ForearmR"
	_skeleton.add_child(attach)
	var mb := MeshBuilder.new()
	var plastic := Palette.color("cal_blanca")
	mb.add_box(Vector3(0.17, 0.2, 0.09), Vector3(0, -0.4, -0.02), plastic)
	mb.add_box(Vector3(0.12, 0.05, 0.02), Vector3(0, -0.4, -0.07), Palette.color("azul_anil"))
	for side: float in [-1.0, 1.0]:
		mb.add_box(Vector3(0.015, 0.1, 0.015), Vector3(side * 0.05, -0.27, -0.02), plastic)
	var mi := mb.commit_to(attach, "Bag")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bag = attach


func _put(part: String, euler: Vector3) -> void:
	_pose[part] = euler


func _plus(part: String, euler: Vector3) -> void:
	_pose[part] = _pose.get(part, Vector3.ZERO) + euler


func _apply() -> void:
	for part: String in _pose:
		var e: Vector3 = _pose[part]
		if _skeleton:
			var bone: int = _bones.get(part, -1)
			if bone >= 0:
				_skeleton.set_bone_pose_rotation(bone, Quaternion.from_euler(e))
		else:
			var node: Node3D = _parts.get(part)
			if node:
				node.rotation.x = e.x
	# La cadera sube y baja con cada paso (dos veces por ciclo).
	if _skeleton and _bones.get("Hips", -1) >= 0:
		var bob := -absf(sin(_phase)) * BOB + BOB * 0.5 if _pose.has("LegL") and absf(sin(_phase)) > 0.0 else 0.0
		_skeleton.set_bone_pose_position(_bones["Hips"], _hips_rest + Vector3(0, bob, 0))


## Ángulo actual de una parte (las pruebas lo usan para ver que se mueve).
func get_angle(part: String) -> float:
	if _skeleton and _bones.get(part, -1) >= 0:
		return _skeleton.get_bone_pose_rotation(_bones[part]).get_euler().x
	var node: Node3D = _parts.get(part)
	return node.rotation.x if node else 0.0
