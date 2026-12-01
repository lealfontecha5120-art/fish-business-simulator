class_name NpcVisuals
extends RefCounted
## Modelo provisional de una persona: cápsula de color, sombrero según el tipo
## y un globo de texto encima. Lo usan clientes, inspector y ladrón.


## Agrega cuerpo, colisión, sombrero y globo a `body`. Devuelve el globo (Label3D).
static func build(body: CollisionObject3D, color: Color, hat: int, hat_color: Color) -> Label3D:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.7
	shape.shape = capsule
	shape.position.y = 0.85
	body.add_child(shape)

	var mesh := CapsuleMesh.new()
	mesh.radius = 0.3
	mesh.height = 1.7
	mesh.material = _material(color)
	var body_mesh := MeshInstance3D.new()
	body_mesh.mesh = mesh
	body_mesh.position.y = 0.85
	body.add_child(body_mesh)

	var hat_mat := _material(hat_color)
	match hat:
		CustomerType.Hat.CAP:
			_add_cylinder(body, 0.22, 0.08, Vector3(0, 1.72, 0), hat_mat)
			_add_box(body, Vector3(0.3, 0.03, 0.2), Vector3(0, 1.69, -0.25), hat_mat)
		CustomerType.Hat.CHEF:
			_add_cylinder(body, 0.2, 0.38, Vector3(0, 1.86, 0), hat_mat)
		CustomerType.Hat.SUN_HAT:
			_add_cylinder(body, 0.45, 0.03, Vector3(0, 1.7, 0), hat_mat)
			_add_cylinder(body, 0.2, 0.16, Vector3(0, 1.78, 0), hat_mat)
		CustomerType.Hat.SCARF:
			_add_cylinder(body, 0.32, 0.12, Vector3(0, 1.42, 0), hat_mat)

	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = 2.25
	label.font_size = 36
	label.pixel_size = 0.0023
	label.outline_size = 10
	label.no_depth_test = true
	body.add_child(label)
	return label


static func _material(c: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	return mat


static func _add_cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = height
	cyl.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = cyl
	mi.position = pos
	parent.add_child(mi)


static func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> void:
	var box := BoxMesh.new()
	box.size = size
	box.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = box
	mi.position = pos
	parent.add_child(mi)


## Hace que un objeto quede "en las manos" de una persona (sin física ni colisión).
static func hold_item(holder: Node3D, item: PickableItem) -> void:
	item.is_held = false
	item.freeze = true
	item.collision_layer = 0
	if item.get_parent():
		item.reparent(holder)
	else:
		holder.add_child(item)
	item.position = Vector3(0.35, 1.0, -0.2)
	item.rotation = Vector3.ZERO


## Suelta un objeto al suelo para que el jugador lo pueda recoger.
static func drop_item(holder: Node3D, item: PickableItem) -> void:
	var world := holder.get_parent()
	item.reparent(world)
	item.collision_layer = 4
	item.freeze = false
	item.gravity_scale = 1.0
	item.linear_velocity = Vector3(0, 1.5, 0)
