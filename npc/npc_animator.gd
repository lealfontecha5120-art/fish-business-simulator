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

const SWING := 0.45
const STEP_RATE := 9.0
## Cuánto sube y baja la cadera al caminar (metros de la persona de 1,70 m).
const BOB := 0.035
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
## Objetos que saca según lo que hace (bolsa de la compra, billete, cuchillo, trapero, balde):
## nombre → nodo (null si no le cabe en las manos).
var _props := {}
## Lo que lleva desde que se armó la persona (NpcVisuals: bolsa de fique, celular, ramo...).
var _extras: Array = []
## Balde en el piso mientras trapea (el aseador).
var _floor_bucket: Node3D
## Trapero: el palo sale de la mano derecha hacia un punto del piso que va y viene (se orienta en cada
## cuadro, así la cabeza del trapero se desliza por el piso sin clavarse ni flotar).
var _mop_stick: MeshInstance3D
var _mop_head: MeshInstance3D
var _mop_hand_local := Vector3.ZERO
## Pose de este cuadro (hueso → ángulos de Euler).
var _pose := {}
## Lejos de la cámara se anima menos seguido (segundos que faltan para la próxima vez).
var _far_wait := 0.0
## Cuánto pasó desde la última vez que se puso al día (lejos, quieta o fuera de la pantalla).
var _far_elapsed := 0.0
## En qué momento de cada FAR_STEP le toca ponerse al día (al azar y fijo por persona): así la gente lejana o
## fuera de la pantalla no se pone al día toda en el mismo cuadro (G2, corrección: eran picos de CPU cada 0,2 s).
var _far_offset := 0.0
## true si este cuadro no se animó en cada cuadro (lejos, quieta o fuera de la pantalla).
var throttled := false
## Posición del cuadro anterior, para girar el cuerpo en cada cuadro.
var _turn_last := Vector3.ZERO
const FAR_DISTANCE := 30.0
const FAR_STEP := 0.2
## Quieta: a menos de STILL_FULL de la cámara se anima en cada cuadro (es la gente que se mira de
## cerca: la fila), hasta STILL_NEAR 10 veces por segundo y más lejos, 5. El cuerpo gira siempre en
## cada cuadro (es barato): así nadie gira a saltos.
const STILL_FULL := 6.0
const STILL_NEAR := 15.0
const STILL_STEP := 0.1
## Fuera de la pantalla también se anima como lejos (Fase 12, G2: no se simula lo que no se ve). La
## persona cuenta como "en pantalla" si una esfera de este radio alrededor de su pecho toca lo que ve la
## cámara: el margen cubre los brazos, el trapero y casi toda su sombra, y la pose se pone al día antes de
## que asome por el borde.
const VIEW_RADIUS := 1.6
## Lo que ve la cámara en este cuadro (se calcula una vez por cuadro para toda la gente).
static var _view_frame := -1
static var _view_cam := 0
static var _view_planes: Array[Plane] = []
## Cara (G4, Fase 27): la malla de la persona y sus expresiones (NpcVisuals.EXPRESSIONS: sonrisa, enojo, boca
## abierta, parpadeo, tristeza y ojos muy abiertos), con el peso que tiene cada una ahora. Cambian suave según el
## ánimo.
var _face: MeshInstance3D
var _face_index: Array[int] = [-1, -1, -1, -1, -1, -1, -1]
var _face_weight: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
## Parpadeo (Fase 27): cada persona parpadea cada 2 a 6 s (a veces dos seguidas), solo si está cerca de la cámara
## y se anima en cada cuadro (lejos o fuera de la pantalla no se ve y no cuesta). BLINK es el número de la forma.
const BLINK := 3
const BLINK_TIME := 0.16
const BLINK_DISTANCE := 9.0
## Las herramientas de captura lo apagan para que los ojos salgan abiertos.
static var blinking := true
var _blink_wait := 3.0
var _blink_time := -1.0
var _blink_shown := 0.0
## true si este cuadro la persona está a menos de BLINK_DISTANCE de la cámara.
var _face_near := false
## Fase 27 (jurado, rondas 1 y 2): de lejos la cara es chica y el gesto se perdía. Desde FACE_BOOST_FROM metros la
## expresión se exagera, hasta FACE_BOOST veces a FACE_BOOST_TO metros (las formas aguantan pesos de más).
const FACE_BOOST := 1.6
const FACE_BOOST_FROM := 2.5
const FACE_BOOST_TO := 6.0
var _face_boost := 1.0
## Forma "de lejos" (Fase 29, P-85): de FAR_FACE_FROM a FAR_FACE_TO metros de la cámara pasa de 0 a 1.
const FAR_FACE_FROM := 2.0
const FAR_FACE_TO := 5.0
var _far_index := -1
var _far_shown := 0.0

## Dónde quedan las manos en la pose de reposo (en el espacio del modelo, como en NpcVisuals).
const HAND_R := Vector3(0.26, 0.8, -0.02)
const HAND_L := Vector3(-0.26, 0.8, -0.02)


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
	_turn_last = _last
	var model := _body.get_node_or_null("Model")
	if model:
		_extras = model.get_meta(&"extras", [])
	_rng.seed = hash(_body.get_instance_id())
	_time = _rng.randf() * 10.0
	_far_offset = _rng.randf() * FAR_STEP
	_far_wait = _far_offset
	_blink_wait = _rng.randf_range(0.5, 5.0)
	_face = _body.get_node_or_null("Model/Skeleton/BodyMesh") as MeshInstance3D
	if _face and _face.mesh and _face.mesh.get_blend_shape_count() > 0:
		for i in NpcVisuals.EXPRESSIONS.size():
			_face_index[i] = _face.find_blend_shape_by_name(NpcVisuals.EXPRESSIONS[i])
		_far_index = _face.find_blend_shape_by_name(NpcVisuals.FAR_SHAPE)
	else:
		_face = null


func _process(delta: float) -> void:
	if _body == null or delta <= 0.0:
		return
	# Lejos de la cámara, quieta o fuera de la pantalla, unas pocas veces por segundo (con el tiempo que
	# pasó desde la última): los vendedores de fondo no mueven sus huesos en cada cuadro.
	_turn(delta)
	var cam := _body.get_viewport().get_camera_3d() if _body.is_inside_tree() else null
	var step := 0.0
	if cam:
		var dist2 := cam.global_position.distance_squared_to(_body.global_position)
		_face_near = dist2 < BLINK_DISTANCE * BLINK_DISTANCE
		_face_boost = face_boost(sqrt(dist2))
		_set_far(far_weight(sqrt(dist2)))
		var still := _body.global_position.distance_squared_to(_last) < 0.000001 and _mood == &""
		if dist2 > FAR_DISTANCE * FAR_DISTANCE or (still and dist2 > STILL_NEAR * STILL_NEAR) \
				or not in_view(cam, _body.global_position + Vector3(0, 0.9, 0), VIEW_RADIUS):
			step = FAR_STEP
		elif still and dist2 > STILL_FULL * STILL_FULL:
			step = STILL_STEP
	throttled = step > 0.0
	if step > 0.0:
		_far_wait -= delta
		_far_elapsed += delta
		if _far_wait > 0.0:
			return
		delta = _far_elapsed
		_far_elapsed = 0.0
		_far_wait = step
	else:
		_far_wait = _far_offset
		_far_elapsed = 0.0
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
	else:
		_phase = lerpf(_phase, roundf(_phase / PI) * PI, clampf(delta * 8.0, 0.0, 1.0))
	_pose.clear()
	_base_pose(walking, delta)
	_mood_pose(walking)
	_apply()
	_update_face(delta)
	_update_mop()


## true si una esfera (centro y radio) toca lo que ve la cámara. Los planos de la cámara miran hacia
## afuera: si el centro queda más allá del radio de alguno, no se ve.
static func in_view(cam: Camera3D, center: Vector3, radius: float) -> bool:
	var frame := Engine.get_process_frames()
	var id := cam.get_instance_id()
	if frame != _view_frame or id != _view_cam:
		_view_frame = frame
		_view_cam = id
		_view_planes = cam.get_frustum()
	for plane in _view_planes:
		if plane.distance_to(center) > radius:
			return false
	return true


## Gira el cuerpo hacia donde camina o, quieta, hacia lo que mira (en cada cuadro).
func _turn(delta: float) -> void:
	var moved := _body.global_position - _turn_last
	_turn_last = _body.global_position
	moved.y = 0.0
	var speed := moved.length() / delta
	if speed > 0.2 and speed < 20.0:
		if turn_with_movement:
			_body.rotation.y = lerp_angle(_body.rotation.y, atan2(-moved.x, -moved.z), clampf(delta * 10.0, 0.0, 1.0))
		return
	var look: Variant = _body.call("get_look_target") if _body.has_method("get_look_target") else null
	if look is Vector3:
		var to := (look as Vector3) - _body.global_position
		if Vector2(to.x, to.z).length() > 0.3:
			_body.rotation.y = lerp_angle(_body.rotation.y, atan2(-to.x, -to.z), clampf(delta * 6.0, 0.0, 1.0))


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
		_put("Chest", Vector3(-0.04, -swing * 0.2, 0))
		_put("Head", Vector3(0.03, swing * 0.08, 0))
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
## antebrazo hacia el frente, pero en la cabeza y el pecho positivo los echa hacia atrás (negativo
## mira abajo o se inclina adelante); en Z, positivo sube el brazo derecho por el lado (el izquierdo,
## con negativo); en Y, positivo gira la cabeza hacia la izquierda de la persona.
func _mood_pose(walking: bool) -> void:
	if _mood != &"work_knife" and _props.get("knife"):
		_set_prop("knife", false)
	if _mood != &"work_mop" and "bucket" in _extras:
		# El aseador lleva su balde en la mano cuando no está trapeando.
		_show_mop(false)
		_set_prop("bucket", true)
		_show_floor_bucket(false)
	match _mood:
		&"impatient":
			if fmod(_mood_time, 8.0) < 4.0:
				# Brazos cruzados (el derecho un poco más abajo, para que no se atraviesen) y niega
				# con la cabeza cada tanto.
				_put("ArmL", Vector3(0.35, 0, 0.12))
				_put("ArmR", Vector3(0.28, 0, -0.12))
				# Fase 29 (P-86): los antebrazos más cruzados, así cada mano llega al codo contrario (antes flotaban
				# delante del pecho como paletas).
				_put("ForearmL", Vector3(1.5, -1.2, 0))
				_put("ForearmR", Vector3(1.3, 1.15, 0))
				var shake := sin(_time * 9.0) * 0.18 if fmod(_time, 4.0) < 1.0 else 0.0
				_plus("Head", Vector3(0, shake, 0))
			else:
				# Mira el reloj: el antebrazo izquierdo de lado delante del pecho y la cabeza hacia la
				# muñeca.
				_put("ArmL", Vector3(0.35, 0, -0.12))
				_put("ForearmL", Vector3(1.4, -0.25, 0))
				_put("Head", Vector3(-0.4, 0.15, 0))
		&"haggle":
			# Explica con la mano derecha mientras regatea y con la izquierda muestra el pescado al frente
			# (G6: lo tiene en esa mano, NpcVisuals.hold_item).
			var talk := sin(_time * 5.0)
			_put("ArmR", Vector3(0.55 + talk * 0.12, 0, 0.1))
			_put("ForearmR", Vector3(1.0 + talk * 0.25, 0, 0))
			_put("ArmL", Vector3(0.45, 0, -0.05))
			_put("ForearmL", Vector3(1.05, 0, 0))
			_plus("Head", Vector3(sin(_time * 3.0) * 0.06, 0, 0))
		&"happy", &"paid", &"grumble":
			if _mood_time < 0.7:
				# Paga: estira el brazo libre con un billete en la mano (con las dos manos ocupadas,
				# como la organizadora con su carpeta y su ramo, solo se inclina un poco).
				var pay := "R" if not _hand_busy(true) else ("L" if not _hand_busy(false) else "")
				if pay != "":
					_put("Arm" + pay, Vector3(1.1, 0, 0.05 if pay == "R" else -0.05))
					_put("Forearm" + pay, Vector3(0.15, 0, 0))
					_set_prop("bill", true)
				_plus("Chest", Vector3(-0.08, 0, 0))
			else:
				_set_prop("bill", false)
				# Se va con su bolsa en la mano derecha; contenta, se despide con la izquierda;
				# de mala gana, niega con la cabeza.
				_show_bag()
				if _mood == &"happy" and _mood_time < 2.0:
					# Se despide con la mano que no lleva la bolsa; si las dos están ocupadas, no.
					var wave := _free_hand_for_wave()
					if wave != "":
						var sgn := 1.0 if wave == "R" else -1.0
						_put("Arm" + wave, Vector3(0.2, 0, sgn * 2.5))
						_put("Forearm" + wave, Vector3(0, 0, -sgn * sin(_mood_time * 14.0) * 0.4))
				elif _mood == &"grumble" and _mood_time < 2.2:
					_plus("Head", Vector3(-0.1, sin(_mood_time * 10.0) * 0.25, 0))
			if _mood == &"happy":
				if walking or _mood_time < 2.0:
					_plus("Head", Vector3(0.08, 0, 0))
				else:
					# Quieta y contenta (Fase 27): la cabeza ladeada que se mece, un pequeño rebote y los brazos sueltos
					# que se balancean.
					var sway := sin(_time * 3.2)
					_plus("Head", Vector3(0.02, 0, 0.16 * sin(_time * 1.6)))
					_plus("Chest", Vector3(0.03 + 0.03 * absf(sway), 0, 0.04 * sway))
					if not _hand_busy(false) and _free_hand_for_wave() == "L":
						_put("ArmL", Vector3(0.12 * sway, 0, -0.2))
						_put("ForearmL", Vector3(0.35, 0, 0))
		&"angry":
			# Se va brava: un manotazo al aire con la mano derecha y niega con la cabeza (se ve
			# también de espaldas).
			if _mood_time < 0.9:
				var flick := sin(minf(_mood_time / 0.9, 1.0) * PI)
				_put("ArmR", Vector3(0.4 * flick, 0, 0.15 + 1.0 * flick))
				_put("ForearmR", Vector3(0.9 * flick, 0, 0))
			if _mood_time < 1.8:
				_plus("Head", Vector3(-0.1, sin(_mood_time * 12.0) * 0.3, 0))
			elif not walking:
				# Quieta y brava (Fase 27): las manos libres en la cintura, los codos afuera (la mano que lleva algo, no:
				# la carpeta de la organizadora se metía en la vecina).
				if not _hand_busy(false):
					_put("ArmL", Vector3(-0.15, 0, -0.62))
					_put("ForearmL", Vector3(0.35, 0, 1.45))
				if not _hand_busy(true):
					_put("ArmR", Vector3(-0.15, 0, 0.62))
					_put("ForearmR", Vector3(0.35, 0, -1.45))
			_plus("Chest", Vector3(-0.06, 0, 0))
		&"work_knife":
			# Ayudante cortando en la tabla con su cuchillo: la mano derecha sube y baja.
			_set_prop("knife", not walking)
			if not walking:
				var chop := maxf(0.0, sin(_time * 8.0))
				_put("ArmR", Vector3(0.7 + chop * 0.25, 0, 0))
				_put("ForearmR", Vector3(0.6 - chop * 0.3, 0, 0))
				_put("ArmL", Vector3(0.6, 0, 0.1))
				_put("ForearmL", Vector3(0.7, 0, 0))
				_plus("Head", Vector3(-0.35, 0, 0))
				_plus("Chest", Vector3(-0.12, 0, 0))
		&"work_mop":
			# Aseador trapeando con las dos manos en el trapero y el balde en el piso.
			_show_mop(not walking)
			_set_prop("bucket", walking)
			_show_floor_bucket(not walking)
			if not walking:
				# Brazos casi fijos, con las manos a la altura de la cintura; el vaivén va de lado (gira
				# el pecho) y el palo sigue a la cabeza del trapero por el piso.
				var sway := sin(_time * MOP_SWAY_RATE)
				_put("ArmR", Vector3(0.45, 0, 0.05))
				_put("ArmL", Vector3(0.5, 0, 0.12))
				_put("ForearmR", Vector3(0.55, 0, 0))
				_put("ForearmL", Vector3(0.8, -0.35, 0))
				_plus("Chest", Vector3(-0.18, sway * 0.22, 0))
				_plus("Head", Vector3(-0.2, 0, 0))
		&"inspect":
			# Inspector anotando en su tabla.
			_put("ArmL", Vector3(0.5, 0, 0.1))
			_put("ForearmL", Vector3(1.2, -0.3, 0))
			_put("ArmR", Vector3(0.45, 0, -0.05))
			_put("ForearmR", Vector3(1.1 + sin(_time * 6.0) * 0.08, 0.3, 0))
			_plus("Head", Vector3(-0.3, 0, 0))
		&"sad":
			# Pasa de largo decepcionada (no había lo que buscaba): cabeza gacha y hombros caídos.
			# Quieta, las manos juntas por delante (si están libres).
			_plus("Head", Vector3(-0.08, 0, 0))
			_plus("Chest", Vector3(-0.17, 0, 0))
			if not walking and not _hand_busy(false) and not _hand_busy(true):
				_put("ArmL", Vector3(0.3, 0, 0.06))
				_put("ArmR", Vector3(0.3, 0, -0.06))
				_put("ForearmL", Vector3(0.75, -0.65, 0))
				_put("ForearmR", Vector3(0.75, 0.65, 0))
			else:
				_plus("ArmL", Vector3(0.06, 0, 0.03))
				_plus("ArmR", Vector3(0.06, 0, -0.03))
		&"run":
			# Ladrón huyendo: inclinado hacia adelante.
			_plus("Chest", Vector3(-0.25, 0, 0))
			_plus("Head", Vector3(0.15, 0, 0))


## Bolsa con el pescado comprado (aparece al pagar): en la mano que esté libre. Quien trae su
## bolsa de fique guarda ahí la compra (asoman el papel y la cola del pescado); quien tiene las dos
## manos ocupadas no saca bolsa.
func _show_bag() -> void:
	if _props.has("bag"):
		return
	if "market_bag" in _extras:
		_props["bag"] = _attach("BagAttachment", "ForearmR", Vector3(0.26, 0.83, 0.0), _build_bag_fill)
	elif not _hand_busy(true):
		_props["bag"] = _attach("BagAttachment", "ForearmR", HAND_R + Vector3(0, -0.15, 0.01), _build_bag)
	elif not _hand_busy(false):
		_props["bag"] = _attach("BagAttachment", "ForearmL", HAND_L + Vector3(0, -0.15, 0.01), _build_bag)
	else:
		_props["bag"] = null


## Mano libre para despedirse ("L", "R" o "" si las dos están ocupadas): no la que lleva la bolsa.
func _free_hand_for_wave() -> String:
	var bag := _props.get("bag") as BoneAttachment3D
	var bag_left := bag != null and String(bag.bone_name) == "ForearmL"
	if not bag_left and not _hand_busy(false):
		return "L"
	if bag_left and not _hand_busy(true):
		return "R"
	return ""


## ¿Esa mano ya lleva algo desde que se armó la persona?
func _hand_busy(right: bool) -> bool:
	var busy := ["market_bag", "phone", "bouquet", "bucket"] if right else ["folder", "clipboard"]
	for e in busy:
		if e in _extras:
			return true
	return false


## Muestra u oculta un objeto de la mano (lo arma la primera vez que se muestra).
func _set_prop(key: String, show: bool) -> void:
	if not _props.has(key):
		if not show:
			return
		match key:
			"bill":
				# Girado para que al estirar el brazo quede mirando al frente (no de canto).
				var right := not _hand_busy(true)
				_props[key] = _attach("BillAttachment", "ForearmR" if right else "ForearmL",
					(HAND_R if right else HAND_L) + Vector3(0, -0.03, -0.05), _build_bill, Vector3(-1.25, 0, 0))
			"knife":
				_props[key] = _attach("KnifeAttachment", "ForearmR", HAND_R + Vector3(0, -0.02, -0.03), _build_knife)
			"bucket":
				_props[key] = _attach("BucketAttachment", "ForearmR", Vector3(0.27, 0.72, 0.0), _build_bucket)
			_:
				return
	var node := _props[key] as Node3D
	if node:
		node.visible = show


## Muestra u oculta el trapero (lo arma la primera vez).
func _show_mop(show: bool) -> void:
	if _mop_stick == null:
		var bone: int = _bones.get("ForearmR", -1)
		if not show or _skeleton == null or bone < 0:
			return
		_mop_hand_local = _skeleton.get_bone_global_rest(bone).affine_inverse() * (HAND_R + Vector3(0, -0.02, -0.03))
		var stick := MeshBuilder.new()
		stick.add_cylinder(0.014, 1.0, Vector3(0, -0.5, 0), Palette.color("madera_oscura"))
		_mop_stick = stick.commit_to(_body, "MopStick")
		_mop_stick.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var head := MeshBuilder.new()
		head.add_box(Vector3(0.32, 0.05, 0.12), Vector3(0, 0.025, 0), Palette.color("blanco_hueso"))
		_mop_head = head.commit_to(_body, "MopHead")
		_mop_head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mop_stick.visible = show
	_mop_head.visible = show


## El palo va de la mano derecha a un punto del piso delante de la persona que va de un lado al otro.
func _update_mop() -> void:
	if _mop_stick == null or not _mop_stick.visible:
		return
	# G6: las dos manos en el palo. La derecha arriba, delante del pecho; el palo baja de ahí hasta la cabeza
	# del trapero (que va y viene por el piso) y la izquierda lo agarra 30 cm más abajo. Las dos con
	# cinemática inversa (antes la izquierda quedaba en el aire).
	_hand_to(false, _skeleton.global_transform * MOP_RIGHT_HAND)
	var bone: int = _bones.get("ForearmR", -1)
	var hand := _skeleton.global_transform * (_skeleton.get_bone_global_pose(bone) * _mop_hand_local)
	var forward := -_body.global_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var side := _body.global_basis.x
	side.y = 0.0
	side = side.normalized()
	var target := _body.global_position + forward * 0.55 + side * sin(_time * MOP_SWAY_RATE) * 0.32
	target.y = _body.global_position.y + 0.005
	var dir := target - hand
	var length := dir.length()
	if length < 0.1:
		return
	var y_axis := -dir / length
	var x_axis := y_axis.cross(forward)
	x_axis = x_axis.normalized() if x_axis.length() > 0.01 else side
	var z_axis := x_axis.cross(y_axis).normalized()
	_mop_stick.global_transform = Transform3D(Basis(x_axis, y_axis * length, z_axis), hand)
	_mop_head.global_position = target
	_mop_head.global_rotation = Vector3(0, _body.global_rotation.y, 0)
	_hand_to(true, hand + dir.normalized() * MOP_HAND_GAP)


## Dónde va la mano derecha al trapear (en el espacio de la persona: delante del pecho, un poco a la
## derecha) y a cuánto más abajo en el palo va la izquierda.
const MOP_RIGHT_HAND := Vector3(0.0, 1.15, -0.24)
const MOP_HAND_GAP := 0.2


## Lleva una mano (izquierda o derecha) a `target` (en el mundo) girando el brazo y el antebrazo
## (cinemática inversa de dos huesos, en el espacio del pecho). El codo apunta hacia atrás y afuera. Si no
## alcanza, estira el brazo hacia allá. Es solo dibujo.
func _hand_to(left: bool, target_global: Vector3) -> void:
	var arm: int = _bones.get("ArmL" if left else "ArmR", -1)
	var fore: int = _bones.get("ForearmL" if left else "ForearmR", -1)
	if _skeleton == null or arm < 0 or fore < 0:
		return
	var chest := _skeleton.get_bone_parent(arm)
	var chest_pose := _skeleton.get_bone_global_pose(chest) if chest >= 0 else Transform3D.IDENTITY
	var target := chest_pose.affine_inverse() * (_skeleton.global_transform.affine_inverse() * target_global)
	var shoulder := _skeleton.get_bone_rest(arm).origin
	var elbow_rest := _skeleton.get_bone_rest(fore).origin
	var l1 := elbow_rest.length()
	var hand_rest := (HAND_L - Vector3(-0.235, 1.11, 0.0)) if left else (HAND_R - Vector3(0.235, 1.11, 0.0))
	var l2 := hand_rest.length()
	var to_target := target - shoulder
	var d := clampf(to_target.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.005)
	var dir := to_target.normalized()
	var cos_a := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)
	var pole := Vector3(-0.4 if left else 0.4, -0.3, 1.0).normalized()
	var axis := dir.cross(pole)
	if axis.length() < 0.001:
		return
	var upper := dir.rotated(axis.normalized(), acos(cos_a))
	var elbow := shoulder + upper * l1
	var lower := (shoulder + dir * d - elbow).normalized()
	var q_arm := Quaternion(elbow_rest.normalized(), upper)
	var q_fore := Quaternion(hand_rest.normalized(), q_arm.inverse() * lower)
	_skeleton.set_bone_pose_rotation(arm, q_arm)
	_skeleton.set_bone_pose_rotation(fore, q_fore)


## El trapeo va y viene de lado (vueltas por segundo en radianes).
const MOP_SWAY_RATE := 1.8


func _show_floor_bucket(show: bool) -> void:
	if _floor_bucket == null:
		if not show:
			return
		_floor_bucket = Node3D.new()
		_floor_bucket.name = "FloorBucket"
		_body.add_child(_floor_bucket)
		_floor_bucket.position = Vector3(0.5, 0.0, -0.15)
		var mb := MeshBuilder.new()
		_build_bucket(mb)
		var mi := mb.commit_to(_floor_bucket, "Mesh")
		mi.position.y = 0.1
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_floor_bucket.visible = show


## Pega un objeto a un hueso. `at` es dónde queda en la pose de reposo, en el espacio del modelo
## (como las piezas de NpcVisuals); `build` arma la malla alrededor de (0, 0, 0).
func _attach(node_name: String, bone_name: String, at: Vector3, build: Callable, rot := Vector3.ZERO) -> Node3D:
	var bone: int = _bones.get(bone_name, -1)
	if _skeleton == null or bone < 0:
		return null
	var attach := BoneAttachment3D.new()
	attach.name = node_name
	attach.bone_name = bone_name
	_skeleton.add_child(attach)
	var holder := Node3D.new()
	attach.add_child(holder)
	holder.transform = _skeleton.get_bone_global_rest(bone).affine_inverse() * Transform3D(Basis.from_euler(rot), at)
	var mb := MeshBuilder.new()
	build.call(mb)
	var mi := mb.commit_to(holder, "Mesh")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return attach


static func _build_bag(mb: MeshBuilder) -> void:
	var plastic := Palette.color("cal_blanca")
	mb.add_box(Vector3(0.17, 0.2, 0.09), Vector3.ZERO, plastic)
	mb.add_box(Vector3(0.12, 0.05, 0.02), Vector3(0, 0, -0.05), Palette.color("azul_anil"))
	for side: float in [-1.0, 1.0]:
		mb.add_box(Vector3(0.015, 0.1, 0.015), Vector3(side * 0.05, 0.13, 0), plastic)


## La compra dentro de la bolsa de fique: el paquete de papel y la cola del pescado asomando.
static func _build_bag_fill(mb: MeshBuilder) -> void:
	mb.add_box(Vector3(0.13, 0.07, 0.1), Vector3.ZERO, Color(0.93, 0.89, 0.8))
	mb.add_prism(Vector3(0.08, 0.07, 0.012), Vector3(0.03, 0.07, 0.0), Palette.color("zinc"), Vector3(0, 0, -0.3))


static func _build_bill(mb: MeshBuilder) -> void:
	mb.add_box(Vector3(0.08, 0.04, 0.004), Vector3.ZERO, Color(0.55, 0.75, 0.5))


## Cuchillo a lo largo del antebrazo (en la pose de cortar queda hacia adelante, con el filo abajo).
static func _build_knife(mb: MeshBuilder) -> void:
	mb.add_box(Vector3(0.025, 0.1, 0.025), Vector3(0, -0.03, 0), Palette.color("azul_noche"))
	mb.add_box(Vector3(0.006, 0.17, 0.035), Vector3(0, -0.16, 0), Palette.color("zinc").lightened(0.35), Vector3.ZERO,
		ArtMaterials.Kind.STEEL)


static func _build_bucket(mb: MeshBuilder) -> void:
	mb.add_cone(0.11, 0.085, 0.2, Vector3.ZERO, Color(0.1176, 0.6157, 0.7098))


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


## Expresión que corresponde a cada ánimo (G4, Fase 27): pesos de [sonrisa, enojo, boca abierta, parpadeo,
## tristeza, ojos muy abiertos, de lado]. Tranquila, una sonrisa leve; contenta al pagar, sonrisa entera con los ojos
## en media luna, los cachetes y los dientes; brava, el ceño en V y los ojos muy abiertos; impaciente, una ceja arriba,
## la boca torcida y la mirada a un lado; regateando ("¿cuánto?"), una ceja arriba, la boca ladeada con media
## sonrisa, y habla (la boca se abre y se cierra); triste
## (no había lo que buscaba), las cejas suben por dentro y la boca cae.
static func face_targets(mood: StringName, time: float) -> Array[float]:
	match mood:
		&"happy":
			return [1.0, 0.0, 0.35, 0.0, 0.0, 0.0, 0.0]
		&"paid":
			return [0.8, 0.0, 0.15, 0.0, 0.0, 0.0, 0.0]
		&"grumble":
			return [0.0, 0.3, 0.0, 0.2, 0.55, 0.0, 0.3]
		&"angry":
			return [0.0, 1.0, 0.2, 0.0, 0.0, 0.6, 0.0]
		&"impatient":
			return [0.0, 0.45, 0.0, 0.1, 0.0, 0.0, 1.0]
		&"haggle":
			# "¿Cuánto?" (Fase 29, P-86): una ceja arriba, la boca ladeada con media sonrisa, y habla.
			return [0.3, 0.0, 0.35 + 0.35 * sin(time * 14.0), 0.0, 0.0, 0.35, 0.75]
		&"inspect":
			return [0.0, 0.3, 0.0, 0.3, 0.0, 0.0, 0.0]
		&"run":
			return [0.0, 0.4, 0.6, 0.0, 0.0, 0.8, 0.0]
		&"sad":
			return [0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0]
		&"work_knife", &"work_mop":
			return [0.1, 0.0, 0.0, 0.2, 0.0, 0.0, 0.0]
	return [0.2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]


## Peso de la forma "de lejos" a `distance` metros de la cámara (0 cerca, 1 lejos).
static func far_weight(distance: float) -> float:
	return clampf(inverse_lerp(FAR_FACE_FROM, FAR_FACE_TO, distance), 0.0, 1.0)


func _set_far(w: float) -> void:
	if _face == null or _far_index < 0 or absf(w - _far_shown) < 0.02 and not (w == 0.0 and _far_shown != 0.0):
		return
	_far_shown = w
	_face.set_blend_shape_value(_far_index, w)


## Cuánto se exagera la expresión a `distance` metros de la cámara (1 cerca; FACE_BOOST lejos).
static func face_boost(distance: float) -> float:
	return lerpf(1.0, FACE_BOOST, clampf(inverse_lerp(FACE_BOOST_FROM, FACE_BOOST_TO, distance), 0.0, 1.0))


## Peso de la forma "blink" con la expresión `weights` y el parpadeo `amount` (0 abierto, 1 cerrado): el párpado
## baja desde donde lo deja la expresión hasta tocar el de abajo (sonriendo, los ojos ya están entrecerrados y el
## párpado baja menos; si no, pasaba de largo).
static func blink_weight(weights: Array[float], amount: float) -> float:
	var cover := NpcVisuals.LID_REST
	var low := NpcVisuals.LOWLID_REST
	for i in mini(weights.size(), NpcVisuals.EXPRESSIONS.size()):
		var lids: Vector2 = NpcVisuals.EYE_LIDS[NpcVisuals.EXPRESSIONS[i]]
		cover += weights[i] * (lids.x - NpcVisuals.LID_REST)
		low += weights[i] * (lids.y - NpcVisuals.LOWLID_REST)
	var full: float = (NpcVisuals.EYE_LIDS[&"blink"] as Vector2).x - NpcVisuals.LID_REST
	return weights[BLINK] + amount * maxf(1.0 - low - 0.02 - cover, 0.0) / full


func _update_face(delta: float) -> void:
	if _face == null:
		return
	var target := face_targets(_mood, _time)
	for i in target.size():
		if i != BLINK:
			target[i] *= _face_boost
	var k := clampf(delta * 8.0, 0.0, 1.0)
	for i in _face_index.size():
		if _face_index[i] < 0:
			continue
		var w := lerpf(_face_weight[i], target[i], k)
		if absf(w - _face_weight[i]) > 0.002:
			_face_weight[i] = w
			if i != BLINK:
				_face.set_blend_shape_value(_face_index[i], w)
	if _face_index[BLINK] < 0:
		return
	var shown := blink_weight(_face_weight, _blink_amount(delta))
	if absf(shown - _blink_shown) > 0.002 or (shown == 0.0 and _blink_shown != 0.0):
		_blink_shown = shown
		_face.set_blend_shape_value(_face_index[BLINK], shown)


## Cuánto está cerrado el ojo por el parpadeo ahora (0 a 1). Solo empieza uno si la persona está cerca y se anima
## en cada cuadro.
func _blink_amount(delta: float) -> float:
	if _blink_time >= 0.0:
		_blink_time += delta
		if _blink_time < BLINK_TIME:
			return sin(PI * _blink_time / BLINK_TIME)
		_blink_time = -1.0
		return 0.0
	_blink_wait -= delta
	if _blink_wait <= 0.0:
		# A veces parpadea dos veces seguidas.
		_blink_wait = 0.3 if _rng.randf() < 0.15 else _rng.randf_range(2.0, 6.0)
		if blinking and _face_near and not throttled:
			_blink_time = 0.0
	return 0.0


## Empieza un parpadeo ya (las pruebas lo usan).
func blink_now() -> void:
	_blink_time = 0.0


## Peso de una expresión ahora (para las pruebas; el parpadeo, con lo que se ve).
func get_expression(name: StringName) -> float:
	if name == &"blink":
		return _blink_shown
	var i := NpcVisuals.EXPRESSIONS.find(name)
	return _face_weight[i] if i >= 0 else 0.0
