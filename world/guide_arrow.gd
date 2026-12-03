class_name GuideArrow
extends Node3D
## Flecha dorada que señala qué usar cuando el jugador parece perdido (Fase 12, Paso 2): el mismo
## objetivo un rato y el jugador lejos de lo que tiene que usar (el mayorista, la pizarra, la tabla, el
## cliente o la caneca). Flota y sube y baja sobre el objeto; se ve a través de las cosas para que se
## encuentre aunque esté detrás de algo. No sale en el modo foto. Es solo una ayuda: no cambia el juego.
## Va por encima de los letreros del objeto; si tiene justo encima un toldo, una sombrilla o un techo,
## va por encima de eso (revisión 2: bajo el techo tapaba el globo del cliente o el letrero). Tiene un
## borde azul noche para verse también sobre las fachadas amarillas y naranjas.

## Cuánto flota por encima de lo más alto del objeto.
const ABOVE := 0.7
const BOB := 0.15
## Medio cono, el vaivén y un poco de aire: si no cabe debajo de lo que hay encima, va por encima.
const CEILING_MARGIN := 0.6
const RADIUS := 0.42
const LENGTH := 0.8
const RIM := 0.07

var _target: Node3D
## Altura de la flecha sobre el origen del objeto (lo más alto que se ve de él, más ABOVE).
var _height := 2.4
var _mesh: MeshInstance3D
var _time := 0.0


func _ready() -> void:
	_mesh = _cone(RADIUS, LENGTH, Palette.color("dorado_moneda"), 10)
	add_child(_mesh)
	# Borde: el mismo cono un poco más grande y oscuro, dibujado antes que el dorado.
	_mesh.add_child(_cone(RADIUS + RIM, LENGTH + RIM * 2.0, Palette.color("azul_noche"), 9))
	visible = false


func _cone(radius: float, length: float, color: Color, priority: int) -> MeshInstance3D:
	var cone := CylinderMesh.new()
	cone.top_radius = radius
	cone.bottom_radius = 0.0
	cone.height = length
	cone.radial_segments = 12
	cone.rings = 1
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.no_depth_test = true
	m.render_priority = priority
	cone.material = m
	var mesh := MeshInstance3D.new()
	mesh.mesh = cone
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh


## Señala `target` (o se esconde con null).
func point_at(target: Node3D) -> void:
	target = target if target and is_instance_valid(target) else null
	if target != _target and target:
		_place_over(target)
	_target = target
	visible = _target != null and get_tree().get_nodes_in_group("photo_mode_on").is_empty()


func _place_over(target: Node3D) -> void:
	_height = top_of(target) + ABOVE
	var ceiling := ceiling_above(target)
	if _height + CEILING_MARGIN > ceiling:
		# No cabe debajo: por encima del toldo, la sombrilla o el techo (se ve a través de las cosas).
		_height = cover_top(target, ceiling) + ABOVE


## Lo más alto que se ve del objeto, medido desde su origen (el camión del mayorista, una persona...),
## con sus letreros ("E: comprar", lo que pide el cliente) o sin ellos.
static func top_of(target: Node3D, labels := true) -> float:
	var top := -INF
	var parts: Array = target.find_children("*", "VisualInstance3D", true, false)
	if target is VisualInstance3D:
		parts.append(target)
	for v: VisualInstance3D in parts:
		if v.is_visible_in_tree() and (labels or not v is Label3D):
			top = maxf(top, (v.global_transform * v.get_aabb()).end.y)
	return top - target.global_position.y if top > -INF else 1.7


## Altura (desde el origen del objeto) del techo o toldo que tiene encima, o INF si no hay.
func ceiling_above(target: Node3D) -> float:
	if not is_inside_tree():
		return INF
	var from := target.global_position + Vector3(0, top_of(target, false) + 0.05, 0)
	var hit := _ray(from, from + Vector3(0, 4.0, 0), target)
	return (hit.position as Vector3).y - target.global_position.y if not hit.is_empty() else INF


## Lo más alto de lo que tiene encima (el techo o toldo y lo que haya sobre él), desde el origen del objeto.
func cover_top(target: Node3D, ceiling: float) -> float:
	var top := target.global_position.y + ceiling
	var from := Vector3(target.global_position.x, top + 4.0, target.global_position.z)
	var hit := _ray(from, Vector3(from.x, top, from.z), target)
	return ((hit.position as Vector3).y if not hit.is_empty() else top + 0.1) - target.global_position.y


## Rayo que no cuenta lo que no se ve (revisión 2: los vehículos guardados de la carretilla están ocultos
## pero tienen choque) ni el objeto mismo.
func _ray(from: Vector3, to: Vector3, target: Node3D) -> Dictionary:
	var exclude: Array[RID] = []
	if target is CollisionObject3D:
		exclude.append((target as CollisionObject3D).get_rid())
	for i in 6:
		var query := PhysicsRayQueryParameters3D.create(from, to)
		query.exclude = exclude
		var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty():
			return hit
		var body := hit.collider as CollisionObject3D
		if body == null or body.is_visible_in_tree():
			return hit
		exclude.append(body.get_rid())
	return {}


func get_target() -> Node3D:
	return _target


func get_height() -> float:
	return _height


func _process(delta: float) -> void:
	if not visible or _target == null or not is_instance_valid(_target):
		return
	# Con "Reducir movimiento y destellos" la flecha se queda quieta (ni flota ni gira).
	if not UIStyle.reduce_motion():
		_time += delta
	global_position = _target.global_position + Vector3(0, _height + sin(_time * 3.0) * BOB, 0)
	_mesh.rotation.y = _time * 1.5
