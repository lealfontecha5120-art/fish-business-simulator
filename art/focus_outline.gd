class_name FocusOutline
extends RefCounted
## Contorno de lo que mira el jugador (Paso 6, docs/ESTILO.md): mientras mira algo que se puede
## usar o agarrar, sus mallas se dibujan con un borde claro alrededor (el "stencil" de Godot: el
## borde solo sale por fuera de la silueta, aunque el objeto esté contra un fondo de su mismo color).
## Al mirar otra cosa vuelven sus materiales de siempre. Es solo dibujo: no cambia qué se puede usar.
## No entra en los objetos de adentro que se usan por separado (los pescados de una carretilla, por
## ejemplo), ni en los textos, ni en el vidrio (las piezas transparentes no llevan borde).

## Color del borde (crema cálido de la paleta, se lee sobre fondos claros y oscuros).
const COLOR := Color(1.0, 0.9, 0.55, 1.0)
## Grosor del borde en metros (a la distancia de uso, unos 2 o 3 píxeles en 1080p).
const THICKNESS := 0.012

## Material original → copia con borde (se comparten entre objetos).
static var _outlined := {}

var _target: Node = null
## Lo que se cambió, para devolverlo: [instancia, superficie (-1 = material_override), material de antes].
var _changed: Array = []


## Pone el borde en `target` (o lo quita si es null). Si el objetivo no cambió, no hace nada.
func set_target(target: Node) -> void:
	if target == _target and (target == null or is_instance_valid(target)):
		return
	clear()
	_target = target
	if target and is_instance_valid(target):
		_apply(target, true)


func get_target() -> Node:
	return _target


func clear() -> void:
	for entry: Array in _changed:
		var gi := entry[0] as GeometryInstance3D
		if not is_instance_valid(gi):
			continue
		if entry[1] < 0:
			gi.material_override = entry[2]
		else:
			(gi as MeshInstance3D).set_surface_override_material(entry[1], entry[2])
	_changed.clear()
	_target = null


func _apply(node: Node, is_root: bool) -> void:
	# Lo de adentro que se usa por separado (otro objeto con choque) no lleva el borde.
	if not is_root and node is CollisionObject3D:
		return
	if node is MeshInstance3D and (node as MeshInstance3D).visible:
		_outline_mesh(node as MeshInstance3D)
	for child in node.get_children():
		_apply(child, false)


func _outline_mesh(mi: MeshInstance3D) -> void:
	if mi.mesh == null:
		return
	if mi.material_override:
		var copy := _copy(mi.material_override)
		if copy:
			_changed.append([mi, -1, mi.material_override])
			mi.material_override = copy
		return
	for i in mi.mesh.get_surface_count():
		var active := mi.get_active_material(i)
		var copy := _copy(active)
		if copy:
			_changed.append([mi, i, mi.get_surface_override_material(i)])
			mi.set_surface_override_material(i, copy)


## Copia del material con el borde, o null si no se le puede poner (sin material, de sombreador
## propio o transparente).
static func _copy(material: Material) -> Material:
	var base := material as BaseMaterial3D
	if base == null or base.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		return null
	if not _outlined.has(base):
		var copy := base.duplicate() as BaseMaterial3D
		copy.stencil_mode = BaseMaterial3D.STENCIL_MODE_OUTLINE
		copy.stencil_color = COLOR
		copy.stencil_outline_thickness = THICKNESS
		_outlined[base] = copy
	return _outlined[base]
