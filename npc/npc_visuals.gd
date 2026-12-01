class_name NpcVisuals
extends RefCounted
## Modelo provisional de una persona: cápsula de color, sombrero según el tipo
## y un globo de texto encima. Lo usan clientes, inspector y ladrón.


const SKIN_TONES: Array[Color] = [Color(0.96, 0.8, 0.69), Color(0.87, 0.67, 0.52), Color(0.74, 0.55, 0.4),
	Color(0.56, 0.39, 0.27), Color(0.42, 0.29, 0.2)]
const HAIR_COLORS: Array[Color] = [Color(0.1, 0.08, 0.07), Color(0.25, 0.16, 0.1), Color(0.45, 0.3, 0.15),
	Color(0.7, 0.55, 0.3), Color(0.6, 0.6, 0.6)]
const PANTS_COLORS: Array[Color] = [Color(0.18, 0.22, 0.35), Color(0.25, 0.25, 0.27), Color(0.42, 0.36, 0.28),
	Color(0.15, 0.3, 0.25)]


## Agrega cuerpo, colisión, sombrero y globo a `body`. Devuelve el globo (Label3D).
## Si se da `model` (una escena .glb/.tscn, por ejemplo de un pack CC0), se usa en lugar
## de la persona hecha con figuras; el modelo debe medir unos 1.7 m y mirar hacia -Z.
static func build(body: CollisionObject3D, color: Color, hat: int, hat_color: Color, model: PackedScene = null) -> Label3D:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.7
	shape.shape = capsule
	shape.position.y = 0.85
	body.add_child(shape)

	if model:
		var instance := model.instantiate()
		instance.name = "Model"
		body.add_child(instance)
	else:
		_build_person(body, color)
		var hat_mat := _material(hat_color)
		match hat:
			CustomerType.Hat.CAP:
				_add_cylinder(body, 0.15, 0.07, Vector3(0, 1.69, 0), hat_mat)
				_add_box(body, Vector3(0.2, 0.025, 0.14), Vector3(0, 1.66, -0.17), hat_mat)
			CustomerType.Hat.CHEF:
				_add_cylinder(body, 0.15, 0.3, Vector3(0, 1.8, 0), hat_mat)
			CustomerType.Hat.SUN_HAT:
				_add_cylinder(body, 0.32, 0.025, Vector3(0, 1.67, 0), hat_mat)
				_add_cylinder(body, 0.15, 0.12, Vector3(0, 1.73, 0), hat_mat)
			CustomerType.Hat.SCARF:
				_add_cylinder(body, 0.16, 0.08, Vector3(0, 1.4, 0), hat_mat)

	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = 2.25
	label.font_size = 36
	label.pixel_size = 0.0023
	label.outline_size = 10
	label.no_depth_test = true
	body.add_child(label)
	return label


## Persona de figuras simples (estilo bajo en polígonos): piernas, cuerpo, brazos y cabeza.
## Cada una sale con piel, pelo y pantalón al azar. Brazos y piernas se mueven al caminar.
static func _build_person(body: Node3D, shirt: Color, turn_with_movement := true) -> void:
	var skin := _material(SKIN_TONES.pick_random())
	var hair := _material(HAIR_COLORS.pick_random())
	var pants := _material(PANTS_COLORS.pick_random())
	var shirt_mat := _material(shirt)
	var shoes := _material(Color(0.12, 0.1, 0.09))
	for side in [-1, 1]:
		var hip := Node3D.new()
		hip.name = "LegL" if side < 0 else "LegR"
		hip.position = Vector3(0.09 * side, 0.8, 0)
		body.add_child(hip)
		_add_capsule(hip, 0.075, 0.78, Vector3(0, -0.39, 0), pants)
		_add_box(hip, Vector3(0.12, 0.07, 0.22), Vector3(0, -0.77, -0.04), shoes)
		var shoulder := Node3D.new()
		shoulder.name = "ArmL" if side < 0 else "ArmR"
		shoulder.position = Vector3(0.24 * side, 1.36, 0)
		body.add_child(shoulder)
		_add_capsule(shoulder, 0.055, 0.5, Vector3(0, -0.24, 0), shirt_mat)
		_add_sphere(shoulder, 0.055, Vector3(0, -0.5, 0), skin)
	_add_capsule(body, 0.2, 0.68, Vector3(0, 1.1, 0), shirt_mat, Vector3(1.0, 1.0, 0.75))
	_add_sphere(body, 0.13, Vector3(0, 1.56, 0), skin)
	_add_sphere(body, 0.135, Vector3(0, 1.6, 0.02), hair, Vector3(1.0, 0.7, 1.0))
	var eye := _material(Color(0.08, 0.08, 0.1))
	for side in [-1, 1]:
		_add_sphere(body, 0.018, Vector3(0.045 * side, 1.58, -0.12), eye)
	var animator := NpcAnimator.new()
	animator.name = "Animator"
	animator.turn_with_movement = turn_with_movement
	body.add_child(animator)


## Vendedor de fondo (quieto): persona con camisa de color al azar.
static func build_vendor(parent: Node3D) -> void:
	var shirts: Array[Color] = [Color(0.85, 0.35, 0.3), Color(0.3, 0.55, 0.8), Color(0.95, 0.8, 0.3), Color(0.4, 0.7, 0.45)]
	_build_person(parent, shirts.pick_random(), false)


## Modelo del jugador: pescadero con camisa blanca, delantal azul, botas y gorra.
## No gira solo (el jugador gira con el ratón); brazos y piernas se mueven al caminar.
static func build_fishmonger(parent: Node3D) -> void:
	_build_person(parent, Color(0.95, 0.95, 0.95), false)
	var apron := _material(Color(0.15, 0.4, 0.65))
	_add_box(parent, Vector3(0.36, 0.62, 0.04), Vector3(0, 1.02, -0.17), apron)
	var boots := _material(Color(0.95, 0.85, 0.2))
	for side in [-1, 1]:
		_add_box(parent.get_node("LegL" if side < 0 else "LegR"), Vector3(0.14, 0.26, 0.2), Vector3(0, -0.66, -0.02), boots)
	var cap := _material(Color(0.15, 0.4, 0.65))
	_add_cylinder(parent, 0.15, 0.07, Vector3(0, 1.69, 0), cap)
	_add_box(parent, Vector3(0.2, 0.025, 0.14), Vector3(0, 1.66, -0.17), cap)


static func _add_capsule(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material, scale := Vector3.ONE) -> void:
	var capsule := CapsuleMesh.new()
	capsule.radius = radius
	capsule.height = maxf(height, radius * 2.0 + 0.01)
	capsule.radial_segments = 12
	capsule.rings = 4
	capsule.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = capsule
	mi.position = pos
	mi.scale = scale
	parent.add_child(mi)


static func _add_sphere(parent: Node3D, radius: float, pos: Vector3, mat: Material, scale := Vector3.ONE) -> void:
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 12
	sphere.rings = 6
	sphere.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = sphere
	mi.position = pos
	mi.scale = scale
	parent.add_child(mi)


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
	item.position = Vector3(0.3, 0.95, -0.25)
	item.rotation = Vector3.ZERO


## Suelta un objeto al suelo para que el jugador lo pueda recoger.
static func drop_item(holder: Node3D, item: PickableItem) -> void:
	var world := holder.get_parent()
	item.reparent(world)
	item.collision_layer = 4
	item.freeze = false
	item.gravity_scale = 1.0
	item.linear_velocity = Vector3(0, 1.5, 0)
