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

## Material base (docs/ESTILO.md 4.4): mate, barniz, vidrio o acero.
@export var finish := ArtMaterials.Kind.MATTE:
	set(value):
		finish = value
		_rebuild()

## Material propio (hielo o agua, art/materials/): si se pone, se usa en vez del color.
## Estos bloques no se unen a las mallas grandes.
@export var custom_material: Material:
	set(value):
		custom_material = value
		_rebuild()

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
		mesh.material = custom_material if custom_material else ArtMaterials.colored(color, finish)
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

