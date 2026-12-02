class_name FocusOutline
extends RefCounted
## Contorno de lo que mira el jugador (Paso 6, docs/ESTILO.md): mientras mira algo que se puede
## usar o agarrar, sus mallas se dibujan con un borde dorado alrededor (con el "stencil" de Godot:
## el objeto marca su silueta y el borde, art/materials/contorno.gdshader, solo sale por fuera de
## ella, aunque el objeto esté contra un fondo de su mismo color). El borde crece desde el centro de
## cada malla, así queda cerrado también en las esquinas de las cajas.
## Al mirar otra cosa vuelven sus materiales de siempre. Es solo dibujo: no cambia qué se puede usar.
## No entra en los objetos de adentro que se usan por separado (los pescados de una carretilla, por
## ejemplo), ni en los textos, ni en el vidrio (las piezas transparentes no llevan borde).

## Color del borde: dorado moneda de la paleta (el color reservado para lo que se puede usar).
const COLOR_ID := "dorado_moneda"
## Grosor del borde en metros (a la distancia de uso, unos 2 o 3 píxeles en 1080p).
const THICKNESS := 0.014
const OUTLINE_SHADER := preload("res://art/materials/contorno.gdshader")
## Valor con el que el objeto marca su silueta en el stencil.
const STENCIL_REF := 1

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
		# Una pieza que ya no existe (por ejemplo, pescado de la vitrina que se vendió mientras se miraba)
		# se salta antes de convertirla: convertir un objeto liberado es un error y cortaba la limpieza.
		if not is_instance_valid(entry[0]):
			continue
		var gi := entry[0] as GeometryInstance3D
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
	var center := mi.mesh.get_aabb().get_center()
	if mi.material_override:
		var copy := _copy(mi.material_override, center)
		if copy:
			_changed.append([mi, -1, mi.material_override])
			mi.material_override = copy
		return
	for i in mi.mesh.get_surface_count():
		var active := mi.get_active_material(i)
		var copy := _copy(active, center)
		if copy:
			_changed.append([mi, i, mi.get_surface_override_material(i)])
			mi.set_surface_override_material(i, copy)


## Copia del material con el borde, o null si no se le puede poner (sin material, de sombreador
## propio o transparente). Se hace al mirar y se suelta al dejar de mirar: así sale con el aspecto
## de ese momento (un pescado que se dañó o se cortó cambia su material).
static func _copy(material: Material, center: Vector3) -> Material:
	var base := material as BaseMaterial3D
	if base == null or base.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		return null
	var copy := base.duplicate() as BaseMaterial3D
	copy.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM
	copy.stencil_flags = BaseMaterial3D.STENCIL_FLAG_WRITE
	copy.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_ALWAYS
	copy.stencil_reference = STENCIL_REF
	var outline := ShaderMaterial.new()
	outline.shader = OUTLINE_SHADER
	outline.set_shader_parameter("outline_color", Palette.color(COLOR_ID))
	outline.set_shader_parameter("thickness", THICKNESS)
	outline.set_shader_parameter("center", center)
	copy.next_pass = outline
	return copy
