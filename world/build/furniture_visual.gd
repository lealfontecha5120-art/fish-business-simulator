class_name FurnitureVisual
extends RefCounted
## Arma el modelo provisional de un mueble con cajas y cilindros, según su forma.
## El modelo queda centrado en X/Z con la base en y = 0, sin rotar (rotación 0).


static func build(data: FurnitureData) -> Node3D:
	var root := Node3D.new()
	var fp := data.footprint(0)
	var w := fp.x
	var d := fp.y
	var h := data.height
	var main := _mat(data.color)
	var accent := _mat(data.accent_color)
	if data.model_scene:
		# Modelo de un pack (CC0): se escala para ocupar su espacio en la rejilla.
		var model := data.model_scene.instantiate()
		root.add_child(model)
		if model is Node3D and data.model_size != Vector3.ZERO:
			(model as Node3D).scale = Vector3(w, h, d) / data.model_size
		return root
	match data.shape:
		FurnitureData.Shape.COUNTER:
			_box(root, Vector3(w, h * 0.92, d), Vector3(0, h * 0.46, 0), main)
			_box(root, Vector3(w + 0.04, h * 0.08, d + 0.04), Vector3(0, h * 0.96, 0), accent)
		FurnitureData.Shape.GLASS_CASE:
			_box(root, Vector3(w, h * 0.55, d), Vector3(0, h * 0.275, 0), main)
			_box(root, Vector3(w * 0.96, h * 0.42, d * 0.9), Vector3(0, h * 0.76, 0), _glass(data.accent_color))
			_box(root, Vector3(w * 0.8, 0.05, d * 0.6), Vector3(0, h * 0.57, 0), _mat(Color(0.82, 0.93, 1.0)))
		FurnitureData.Shape.FRIDGE:
			_box(root, Vector3(w, h, d), Vector3(0, h * 0.5, 0), main)
			_box(root, Vector3(w * 0.9, h * 0.9, 0.02), Vector3(0, h * 0.5, -d * 0.5 - 0.01), accent)
			_box(root, Vector3(0.05, h * 0.3, 0.05), Vector3(w * 0.35, h * 0.55, -d * 0.5 - 0.05), _mat(Color(0.3, 0.3, 0.32)))
		FurnitureData.Shape.CHEST:
			_box(root, Vector3(w, h, d), Vector3(0, h * 0.5, 0), main)
			_box(root, Vector3(w * 0.96, 0.05, d * 0.96), Vector3(0, h + 0.025, 0), accent)
		FurnitureData.Shape.PLANT:
			_cylinder(root, 0.18, 0.35, Vector3(0, 0.175, 0), main)
			# Las matas altas tienen tronco hasta el follaje (si no, flotaría sobre la matera).
			var crown := 0.32 if h < 1.5 else 0.42
			var crown_y := h - crown
			if crown_y - crown > 0.35:
				_cylinder(root, 0.05, crown_y - crown * 0.5 - 0.3, Vector3(0, 0.3 + (crown_y - crown * 0.5 - 0.3) * 0.5, 0),
					_mat(Color(0.45, 0.32, 0.2)))
			else:
				crown_y = h * 0.72
			_sphere(root, crown, Vector3(0, crown_y, 0), accent)
		FurnitureData.Shape.SIGN:
			_box(root, Vector3(0.06, h, 0.06), Vector3(-w * 0.4, h * 0.5, 0), _mat(Color(0.3, 0.3, 0.32)))
			_box(root, Vector3(0.06, h, 0.06), Vector3(w * 0.4, h * 0.5, 0), _mat(Color(0.3, 0.3, 0.32)))
			_box(root, Vector3(w, h * 0.35, 0.06), Vector3(0, h * 0.78, 0), main)
			_box(root, Vector3(w * 0.8, h * 0.08, 0.07), Vector3(0, h * 0.8, 0), accent)
		FurnitureData.Shape.WALL:
			_box(root, Vector3(w, h, 0.15), Vector3(0, h * 0.5, 0), main)
		FurnitureData.Shape.DOOR:
			_box(root, Vector3(0.15, h, 0.15), Vector3(-w * 0.5 + 0.075, h * 0.5, 0), main)
			_box(root, Vector3(0.15, h, 0.15), Vector3(w * 0.5 - 0.075, h * 0.5, 0), main)
			_box(root, Vector3(w, h * 0.25, 0.15), Vector3(0, h * 0.875, 0), main)
			_box(root, Vector3(0.05, h * 0.74, w * 0.6), Vector3(-w * 0.5 + 0.18, h * 0.37, w * 0.3), accent)
		FurnitureData.Shape.TANK:
			_box(root, Vector3(w, 0.6, d), Vector3(0, 0.3, 0), main)
			_box(root, Vector3(w * 0.95, h - 0.6, d * 0.9), Vector3(0, 0.6 + (h - 0.6) * 0.5, 0), _glass(data.accent_color))
			for i in 3:
				_box(root, Vector3(0.12, 0.06, 0.03), Vector3((i - 1) * w * 0.25, 0.9 + i * 0.12, 0), _mat(Color(1, 0.55, 0.2)))
		FurnitureData.Shape.LAMP:
			_cylinder(root, 0.03, h, Vector3(0, h * 0.5, 0), main)
			var shade := _mat(data.accent_color)
			shade.emission_enabled = true
			shade.emission = data.accent_color
			_cylinder(root, 0.2, 0.25, Vector3(0, h - 0.1, 0), shade)
		FurnitureData.Shape.BENCH:
			_box(root, Vector3(w, 0.08, d), Vector3(0, h - 0.04, 0), main)
			for x in [-w * 0.4, w * 0.4]:
				_box(root, Vector3(0.08, h - 0.08, d * 0.8), Vector3(x, (h - 0.08) * 0.5, 0), accent)
		FurnitureData.Shape.REGISTER:
			_box(root, Vector3(w, 0.9, d), Vector3(0, 0.45, 0), main)
			_box(root, Vector3(0.4, 0.15, 0.3), Vector3(0, 0.975, 0), accent)
			_box(root, Vector3(0.3, 0.2, 0.03), Vector3(0, 1.15, 0.1), _mat(Color(0.3, 0.8, 0.5)))
		FurnitureData.Shape.SINK:
			_box(root, Vector3(w, h, d), Vector3(0, h * 0.5, 0), main)
			_box(root, Vector3(w * 0.6, 0.04, d * 0.6), Vector3(0, h + 0.005, 0), accent)
			_cylinder(root, 0.025, 0.3, Vector3(0, h + 0.15, d * 0.35), _mat(Color(0.7, 0.7, 0.75)))
		FurnitureData.Shape.BED:
			_box(root, Vector3(w, 0.35, d), Vector3(0, 0.175, 0), main)
			_box(root, Vector3(w * 0.96, 0.15, d * 0.95), Vector3(0, 0.425, 0), _mat(Color(0.95, 0.95, 0.97)))
			_box(root, Vector3(w, 0.9, 0.08), Vector3(0, 0.45, -d * 0.5 + 0.04), main)
			_box(root, Vector3(w * 0.8, 0.1, d * 0.2), Vector3(0, 0.55, -d * 0.35), accent)
			_box(root, Vector3(w * 0.96, 0.05, d * 0.55), Vector3(0, 0.52, d * 0.18), accent)
		FurnitureData.Shape.SOFA:
			_box(root, Vector3(w, 0.42, d), Vector3(0, 0.21, 0), main)
			_box(root, Vector3(w, 0.5, 0.18), Vector3(0, 0.67, -d * 0.5 + 0.09), main)
			for x in [-w * 0.5 + 0.09, w * 0.5 - 0.09]:
				_box(root, Vector3(0.18, 0.25, d), Vector3(x, 0.55, 0), main)
			_box(root, Vector3(w * 0.85, 0.1, d * 0.7), Vector3(0, 0.47, 0.05), accent)
		FurnitureData.Shape.TV:
			_box(root, Vector3(w, 0.5, d), Vector3(0, 0.25, 0), main)
			_box(root, Vector3(w * 0.8, h - 0.6, 0.06), Vector3(0, 0.55 + (h - 0.6) * 0.5, 0), _mat(Color(0.08, 0.08, 0.1)))
			var screen := _mat(data.accent_color)
			screen.emission_enabled = true
			screen.emission = data.accent_color * 0.6
			_box(root, Vector3(w * 0.74, (h - 0.6) * 0.85, 0.02), Vector3(0, 0.55 + (h - 0.6) * 0.5, -0.04), screen)
		FurnitureData.Shape.FLAG:
			# Bandera de Colombia en un asta: amarillo (la mitad), azul y rojo.
			# Todo dentro de su espacio en la rejilla: el asta en un borde y la tela hasta el otro.
			var pole_x := -w * 0.5 + 0.06
			_box(root, Vector3(0.24, 0.06, minf(0.3, d)), Vector3(pole_x + 0.06, 0.03, 0), main)
			_cylinder(root, 0.025, h, Vector3(pole_x, h * 0.5, 0), main)
			var fw := w - 0.14
			var fh := fw * 0.62
			var top := h - 0.05
			var stripes := [[0.5, Color(0.99, 0.82, 0.09)], [0.25, Color(0.0, 0.22, 0.58)], [0.25, Color(0.81, 0.07, 0.15)]]
			var y := top
			for stripe in stripes:
				var sh: float = fh * float(stripe[0])
				_box(root, Vector3(fw, sh, 0.02), Vector3(pole_x + 0.03 + fw * 0.5, y - sh * 0.5, 0), _mat(stripe[1]))
				y -= sh
		FurnitureData.Shape.HAMMOCK:
			# Hamaca de rayas entre dos postes, colgando en el centro.
			for x in [-w * 0.5 + 0.06, w * 0.5 - 0.06]:
				_box(root, Vector3(0.1, h, 0.1), Vector3(x, h * 0.5, 0), _mat(Color(0.45, 0.32, 0.2)))
			var colors := [data.color, data.accent_color, Color(0.15, 0.45, 0.8), Color(0.95, 0.95, 0.9)]
			var segments := 12
			var span := w - 0.4
			var hang := h * 0.78
			for i in segments:
				var t := (float(i) + 0.5) / float(segments)
				var seg_y := hang - 0.55 * 4.0 * t * (1.0 - t)
				# Cada franja sigue la curva de la tela y se toca con la siguiente.
				var slope := atan2(-0.55 * 4.0 * (1.0 - 2.0 * t), span)
				var seg := _box(root, Vector3(span / segments / cos(slope) + 0.03, 0.04, d * 0.7), Vector3(-span * 0.5 + span * t, seg_y, 0),
					_mat(colors[i % colors.size()]))
				seg.rotation.z = slope
			# Cuerdas desde los postes hasta la tela
			for x in [-1.0, 1.0]:
				_box(root, Vector3(0.22, 0.03, 0.03), Vector3(x * (w * 0.5 - 0.17), hang + 0.02, 0), _mat(Color(0.9, 0.85, 0.7)))
		_:
			_box(root, Vector3(w, h, d), Vector3(0, h * 0.5, 0), main)
	return root


## Forma de colisión del mueble (las puertas solo chocan en sus marcos).
static func add_collision(body: CollisionObject3D, data: FurnitureData) -> void:
	var fp := data.footprint(0)
	if data.shape == FurnitureData.Shape.DOOR:
		for x in [-fp.x * 0.5 + 0.075, fp.x * 0.5 - 0.075]:
			_shape(body, Vector3(0.15, data.height, 0.15), Vector3(x, data.height * 0.5, 0))
	elif data.shape == FurnitureData.Shape.WALL:
		_shape(body, Vector3(fp.x, data.height, 0.15), Vector3(0, data.height * 0.5, 0))
	elif data.shape == FurnitureData.Shape.GLASS_CASE:
		# Solo la base choca: así se puede agarrar el pescado que está en la vitrina.
		_shape(body, Vector3(fp.x, data.height * 0.55, fp.y), Vector3(0, data.height * 0.275, 0))
	else:
		_shape(body, Vector3(fp.x, maxf(data.height, 0.3), fp.y), Vector3(0, maxf(data.height, 0.3) * 0.5, 0))


## Pone un material transparente (verde = se puede, rojo = no) a todo el modelo.
static func tint(node: Node, color: Color) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_apply_override(node, mat)


static func _apply_override(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = mat
	for child in node.get_children():
		_apply_override(child, mat)


static func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.7
	return m


static func _glass(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, 0.3)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.05
	return m


static func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mat
	return _add(parent, mesh, pos)


static func _cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.material = mat
	_add(parent, mesh, pos)


static func _sphere(parent: Node3D, radius: float, pos: Vector3, mat: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.material = mat
	_add(parent, mesh, pos)


static func _add(parent: Node3D, mesh: Mesh, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi


static func _shape(body: CollisionObject3D, size: Vector3, pos: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	cs.position = pos
	body.add_child(cs)
