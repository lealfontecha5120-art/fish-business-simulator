@tool
class_name GreyboxBlock
extends StaticBody3D
## Bloque de prueba ("greybox"): una caja sólida de color.
##
## Sirve para armar escenarios provisionales antes de tener los modelos finales.
## El origen está en la BASE de la caja, así se apoya fácil en el suelo.
## Se ve y se edita también en el editor (por eso es @tool).

@export var size := Vector3(2.0, 2.0, 2.0):
	set(value):
		size = value
		_rebuild()

@export var color := Color(0.8, 0.8, 0.8):
	set(value):
		color = value
		_rebuild()

## Materiales compartidos por color, para no crear uno por bloque.
static var _material_cache := {}

var _mesh_instance: MeshInstance3D
var _collision: CollisionShape3D
## true cuando su dibujo se unió a una malla grande (StaticMerger): solo queda la colisión.
var _visual_detached := false


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	if _collision == null:
		_collision = CollisionShape3D.new()
		add_child(_collision)
	if _mesh_instance == null and not _visual_detached:
		_mesh_instance = MeshInstance3D.new()
		add_child(_mesh_instance)
	if _mesh_instance:
		var mesh := BoxMesh.new()
		mesh.size = size
		mesh.material = _get_material(color)
		_mesh_instance.mesh = mesh
		_mesh_instance.position = Vector3(0.0, size.y * 0.5, 0.0)

	var shape := BoxShape3D.new()
	shape.size = size
	_collision.shape = shape
	_collision.position = Vector3(0.0, size.y * 0.5, 0.0)


func get_mesh_instance() -> MeshInstance3D:
	return _mesh_instance


## Quita el dibujo del bloque (otra malla lo dibuja); la colisión se queda.
func detach_visual() -> void:
	_visual_detached = true
	if _mesh_instance:
		_mesh_instance.queue_free()
		_mesh_instance = null


static func _get_material(c: Color) -> StandardMaterial3D:
	var key := c.to_html()
	if not _material_cache.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = c
		mat.roughness = 1.0
		# Poco brillo: evita que el piso refleje el cielo y se vea azul.
		mat.metallic_specular = 0.15
		_material_cache[key] = mat
	return _material_cache[key]
