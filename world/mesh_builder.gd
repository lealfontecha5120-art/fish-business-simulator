class_name MeshBuilder
extends RefCounted
## Une varias figuras (cajas, esferas, cápsulas...) en una sola malla, cada una con su color
## guardado en los vértices. Así un objeto hecho de muchas piezas se dibuja de una vez
## (menos "llamadas de dibujo" = más FPS en computadores modestos).
## Cada figura usa uno de los materiales base (ArtMaterials: mate, barniz, vidrio o acero).
## La malla tiene una parte por material usado: lo mate y lo barnizado de un mismo objeto
## cuestan dos llamadas de dibujo, así que el acero y el vidrio se usan donde se notan.

## Datos de figuras ya calculadas (la misma figura no se recalcula).
static var _arrays_cache := {}
## Tope del caché de formas: cada pescado tiene medidas al azar (sus cortes y espinas son cajitas de esas
## medidas) y las mallas hechas en el momento se guardan por su número; sin tope crecía todo el día
## (unos 30 formas y casi 1 MB por día de juego). Al llegar al tope se vacía: es solo para ir más rápido.
const ARRAYS_CACHE_MAX := 2000

## Una lista de vértices por material: tipo (ArtMaterials.Kind) → SurfaceTool.
var _surfaces := {}
var _counts := {}
var _count := 0
## Hueso al que se pegan las figuras que se agregan (personas con esqueleto: una sola malla que se
## mueve con huesos). -1 = sin huesos. En una misma malla, o todas las figuras tienen hueso o ninguna.
var bone := -1
## Dato extra para las figuras que se agregan, en UV2 (por ejemplo, el centro de un bote que se
## mece). null = sin UV2. En una misma malla, o todas las figuras lo llevan o ninguna.
var uv2: Variant = null
static var _one_weight := PackedFloat32Array([1.0, 0.0, 0.0, 0.0])


## Material compartido de color por vértice (mate). Lo usan las piezas que no se unen.
static func vertex_color_material() -> StandardMaterial3D:
	return ArtMaterials.vertex(ArtMaterials.Kind.MATTE)


func _surface(kind: int) -> SurfaceTool:
	if not _surfaces.has(kind):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_surfaces[kind] = st
		_counts[kind] = 0
	return _surfaces[kind]


static func _arrays_of(mesh: PrimitiveMesh) -> Array:
	var key := "%s:%s" % [mesh.get_class(), _shape_key(mesh)]
	if not _arrays_cache.has(key):
		_remember(key, mesh.get_mesh_arrays())
	return _arrays_cache[key]


static func _remember(key: String, arrays: Array) -> void:
	if _arrays_cache.size() >= ARRAYS_CACHE_MAX:
		_arrays_cache.clear()
	_arrays_cache[key] = arrays


static func _shape_key(mesh: PrimitiveMesh) -> String:
	if mesh is BoxMesh:
		return str((mesh as BoxMesh).size)
	if mesh is SphereMesh:
		var s := mesh as SphereMesh
		return "%s,%s,%d,%d" % [s.radius, s.height, s.radial_segments, s.rings]
	if mesh is CapsuleMesh:
		var c := mesh as CapsuleMesh
		return "%s,%s,%d,%d" % [c.radius, c.height, c.radial_segments, c.rings]
	if mesh is CylinderMesh:
		var y := mesh as CylinderMesh
		return "%s,%s,%s,%d" % [y.top_radius, y.bottom_radius, y.height, y.radial_segments]
	if mesh is PrismMesh:
		var p := mesh as PrismMesh
		return "%s,%s" % [p.size, p.left_to_right]
	if mesh is TorusMesh:
		var t := mesh as TorusMesh
		return "%s,%s,%d,%d" % [t.inner_radius, t.outer_radius, t.rings, t.ring_segments]
	return str(mesh.get_instance_id())


## Agrega una figura con su posición/giro/escala, su color y su material base.
func add(mesh: PrimitiveMesh, xform: Transform3D, color: Color, kind := ArtMaterials.Kind.MATTE) -> void:
	var st := _surface(kind)
	var base: int = _counts[kind]
	var arrays := _arrays_of(mesh)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var normal_basis := xform.basis.inverse().transposed()
	var bones := PackedInt32Array([bone, 0, 0, 0])
	for i in verts.size():
		st.set_color(color)
		st.set_normal((normal_basis * normals[i]).normalized())
		if uv2 != null:
			st.set_uv2(uv2)
		if bone >= 0:
			st.set_bones(bones)
			st.set_weights(_one_weight)
		st.add_vertex(xform * verts[i])
	for index in indices:
		st.add_index(base + index)
	_counts[kind] = base + verts.size()
	_count += verts.size()


## Agrega una malla ya hecha con el color en los vértices (por ejemplo, un modelo de Kenney
## convertido a la paleta con tools/arte/convertir_kenney.gd). `tint` multiplica el color.
func add_mesh(mesh: ArrayMesh, xform: Transform3D, kind := ArtMaterials.Kind.MATTE, tint := Color.WHITE) -> void:
	var st := _surface(kind)
	var normal_basis := xform.basis.inverse().transposed()
	for s in mesh.get_surface_count():
		var key := "%d:%d" % [mesh.get_instance_id(), s]
		if not _arrays_cache.has(key):
			_remember(key, mesh.surface_get_arrays(s))
		var arrays: Array = _arrays_cache[key]
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var base: int = _counts[kind]
		for i in verts.size():
			st.set_color((colors[i] if i < colors.size() else Color.WHITE) * tint)
			st.set_normal((normal_basis * normals[i]).normalized())
			st.add_vertex(xform * verts[i])
		if indices.is_empty():
			for i in verts.size():
				st.add_index(base + i)
		else:
			for index in indices:
				st.add_index(base + index)
		_counts[kind] = base + verts.size()
		_count += verts.size()


func add_box(size: Vector3, pos: Vector3, color: Color, rotation := Vector3.ZERO, kind := ArtMaterials.Kind.MATTE) -> void:
	var box := BoxMesh.new()
	box.size = size
	add(box, Transform3D(Basis.from_euler(rotation), pos), color, kind)


func add_sphere(radius: float, pos: Vector3, color: Color, scale := Vector3.ONE, segments := 12, rings := 6,
		kind := ArtMaterials.Kind.MATTE) -> void:
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = segments
	sphere.rings = rings
	add(sphere, Transform3D(Basis.from_scale(scale), pos), color, kind)


func add_capsule(radius: float, height: float, pos: Vector3, color: Color, scale := Vector3.ONE,
		kind := ArtMaterials.Kind.MATTE) -> void:
	var capsule := CapsuleMesh.new()
	capsule.radius = radius
	capsule.height = maxf(height, radius * 2.0 + 0.01)
	capsule.radial_segments = 12
	capsule.rings = 4
	add(capsule, Transform3D(Basis.from_scale(scale), pos), color, kind)


## Cápsula girada (por defecto la cápsula va de pie, a lo largo de Y).
func add_capsule_rotated(radius: float, height: float, pos: Vector3, color: Color, rotation := Vector3.ZERO,
		scale := Vector3.ONE, kind := ArtMaterials.Kind.MATTE) -> void:
	var capsule := CapsuleMesh.new()
	capsule.radius = radius
	capsule.height = maxf(height, radius * 2.0 + 0.01)
	capsule.radial_segments = 12
	capsule.rings = 4
	add(capsule, Transform3D(Basis.from_euler(rotation).scaled(scale), pos), color, kind)


func add_cylinder(radius: float, height: float, pos: Vector3, color: Color, rotation := Vector3.ZERO, scale := Vector3.ONE,
		kind := ArtMaterials.Kind.MATTE) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = height
	cyl.radial_segments = 16
	add(cyl, Transform3D(Basis.from_euler(rotation).scaled(scale), pos), color, kind)


## Cono truncado (falda, maceta, embudo): radio de arriba y de abajo distintos.
func add_cone(top_radius: float, bottom_radius: float, height: float, pos: Vector3, color: Color,
		rotation := Vector3.ZERO, scale := Vector3.ONE, kind := ArtMaterials.Kind.MATTE) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = top_radius
	cyl.bottom_radius = bottom_radius
	cyl.height = height
	cyl.radial_segments = 12
	cyl.rings = 1
	add(cyl, Transform3D(Basis.from_euler(rotation).scaled(scale), pos), color, kind)


func add_prism(size: Vector3, pos: Vector3, color: Color, rotation := Vector3.ZERO, left_to_right := 0.5,
		kind := ArtMaterials.Kind.MATTE) -> void:
	var prism := PrismMesh.new()
	prism.size = size
	prism.left_to_right = left_to_right
	add(prism, Transform3D(Basis.from_euler(rotation), pos), color, kind)


## Rectángulo plano mirando hacia arriba (marcas del piso): sin caras de lado, que según el ángulo
## salen como rayas oscuras y parpadean al caminar.
func add_flat_rect(center: Vector3, size: Vector2, color: Color, kind := ArtMaterials.Kind.MATTE) -> void:
	var st := _surface(kind)
	var base: int = _counts[kind]
	var hx := size.x * 0.5
	var hz := size.y * 0.5
	for corner: Vector3 in [Vector3(-hx, 0, -hz), Vector3(hx, 0, -hz), Vector3(hx, 0, hz), Vector3(-hx, 0, hz)]:
		st.set_color(color)
		st.set_normal(Vector3.UP)
		if bone >= 0:
			st.set_bones(PackedInt32Array([bone, 0, 0, 0]))
			st.set_weights(_one_weight)
		st.add_vertex(center + corner)
	for index in [0, 1, 2, 0, 2, 3]:
		st.add_index(base + index)
	_counts[kind] = base + 4
	_count += 4


## Rectángulo plano mirando hacia arriba, girado `angle` radianes alrededor de Y (como rotation.y; marcas y
## grietas del piso, G6).
func add_flat_quad(center: Vector3, size: Vector2, angle: float, color: Color, kind := ArtMaterials.Kind.MATTE) -> void:
	var points: Array[Vector3] = []
	var hx := size.x * 0.5
	var hz := size.y * 0.5
	for corner: Vector2 in [Vector2(-hx, -hz), Vector2(hx, -hz), Vector2(hx, hz), Vector2(-hx, hz)]:
		var r := corner.rotated(-angle)
		points.append(center + Vector3(r.x, 0, r.y))
	_flat_fan(points, center, color, kind, false)


## Óvalo plano mirando hacia arriba (manchas del piso, G6): `segments` triángulos.
func add_flat_disc(center: Vector3, radius: float, color: Color, stretch := 1.0, angle := 0.0, segments := 8,
		kind := ArtMaterials.Kind.MATTE) -> void:
	var points: Array[Vector3] = []
	for i in segments:
		var a := -PI + TAU * i / segments
		var r := Vector2(cos(a) * radius, sin(a) * radius * stretch).rotated(-angle)
		points.append(center + Vector3(r.x, 0, r.y))
	_flat_fan(points, center, color, kind, true)


## Polígono plano y convexo (puntos en orden de ángulo creciente, como add_flat_rect): en abanico.
func _flat_fan(points: Array[Vector3], center: Vector3, color: Color, kind: int, use_center: bool) -> void:
	var st := _surface(kind)
	var base: int = _counts[kind]
	var verts: Array[Vector3] = points.duplicate()
	if use_center:
		verts.push_front(center)
	for v in verts:
		st.set_color(color)
		st.set_normal(Vector3.UP)
		if bone >= 0:
			st.set_bones(PackedInt32Array([bone, 0, 0, 0]))
			st.set_weights(_one_weight)
		st.add_vertex(v)
	if use_center:
		for i in points.size():
			st.add_index(base)
			st.add_index(base + 1 + i)
			st.add_index(base + 1 + (i + 1) % points.size())
	else:
		for i in range(1, points.size() - 1):
			st.add_index(base)
			st.add_index(base + i)
			st.add_index(base + i + 1)
	_counts[kind] = base + verts.size()
	_count += verts.size()


## Tira de cuadros entre dos líneas de puntos (por ejemplo, la cresta y el pie de un cerro): un
## cuadro por cada par de puntos seguidos. Arriba y abajo pueden tener colores distintos.
func add_strip(tops: PackedVector3Array, bottoms: PackedVector3Array, top_color: Color, bottom_color: Color,
		kind := ArtMaterials.Kind.MATTE) -> void:
	var st := _surface(kind)
	var base: int = _counts[kind]
	var last := tops.size() - 1
	var bones := PackedInt32Array([bone, 0, 0, 0])
	for i in tops.size():
		var along := tops[mini(i + 1, last)] - tops[maxi(i - 1, 0)]
		var normal := along.cross(tops[i] - bottoms[i]).normalized()
		for k in 2:
			st.set_color(top_color if k == 0 else bottom_color)
			st.set_normal(normal)
			# En las personas (con huesos) también va pegada a su hueso (G4: la boca).
			if uv2 != null:
				st.set_uv2(uv2)
			if bone >= 0:
				st.set_bones(bones)
				st.set_weights(_one_weight)
			st.add_vertex(tops[i] if k == 0 else bottoms[i])
	for i in last:
		var t := base + i * 2
		for index in [t, t + 2, t + 1, t + 1, t + 2, t + 3]:
			st.add_index(index)
	_counts[kind] = base + tops.size() * 2
	_count += tops.size() * 2


## Un triángulo suelto de cara plana (Fase 20: los cerros y los cascos de los barcos, hechos a mano). `outward` dice
## hacia dónde mira la cara que se ve: si los puntos vienen al revés, se dan vuelta.
func add_triangle(a: Vector3, b: Vector3, c: Vector3, color: Color, outward: Vector3, kind := ArtMaterials.Kind.MATTE) -> void:
	# En Godot la cara de adelante va en el sentido de las agujas del reloj: su normal es (c - a) × (b - a).
	var n := (c - a).cross(b - a)
	if n.dot(outward) < 0.0:
		var t := b
		b = c
		c = t
		n = -n
	if n.length_squared() < 1e-10:
		return
	n = n.normalized()
	var st := _surface(kind)
	var base: int = _counts[kind]
	for v in [a, b, c]:
		st.set_color(color)
		st.set_normal(n)
		st.add_vertex(v)
	for i in 3:
		st.add_index(base + i)
	_counts[kind] = base + 3
	_count += 3


## Una caja de `a` a `b` (vigas, cables y reticulados de la grúa): `thick` de ancho y alto.
func add_beam(a: Vector3, b: Vector3, thick: float, color: Color, kind := ArtMaterials.Kind.MATTE) -> void:
	var d := b - a
	var length := d.length()
	if length < 0.001:
		return
	var up := Vector3.UP if absf(d.normalized().y) < 0.99 else Vector3.RIGHT
	var basis := Basis.looking_at(d, up)
	var box := BoxMesh.new()
	box.size = Vector3(thick, thick, length)
	add(box, Transform3D(basis, (a + b) * 0.5), color, kind)


func is_empty() -> bool:
	return _count == 0


## Partes con nombre (G4): los vértices que se agregan entre mark_begin(nombre) y mark_end(nombre) quedan
## marcados para moverlos en las formas de mezcla (las expresiones de la cara). Solo en lo mate.
var _marks := {}


func mark_begin(part: String) -> void:
	_marks[part] = Vector2i(int(_counts.get(ArtMaterials.Kind.MATTE, 0)), -1)


func mark_end(part: String) -> void:
	var range_of: Vector2i = _marks[part]
	_marks[part] = Vector2i(range_of.x, int(_counts.get(ArtMaterials.Kind.MATTE, 0)))


## Como commit() para una malla de un solo material (lo mate), con formas de mezcla: `shapes` es
## nombre de la forma → Callable(punto: Vector3, parte: String) -> Vector3, que dice dónde queda cada vértice de
## las partes marcadas en esa forma (los demás no se mueven). Sirve para las caras de la gente: una sola malla y
## un solo material, y la expresión cambia con el peso de cada forma.
func commit_with_shapes(shapes: Dictionary) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if not _surfaces.has(ArtMaterials.Kind.MATTE) or _surfaces.size() != 1:
		return commit()
	var arrays: Array = (_surfaces[ArtMaterials.Kind.MATTE] as SurfaceTool).commit_to_arrays()
	var base: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var blend: Array = []
	for shape_name: String in shapes:
		mesh.add_blend_shape(shape_name)
		var moved := base.duplicate()
		var mover: Callable = shapes[shape_name]
		for part: String in _marks:
			var range_of: Vector2i = _marks[part]
			for i in range(range_of.x, maxi(range_of.y, range_of.x)):
				moved[i] = mover.call(base[i], part)
		var shape_arrays := []
		shape_arrays.resize(Mesh.ARRAY_MAX)
		shape_arrays[Mesh.ARRAY_VERTEX] = moved
		shape_arrays[Mesh.ARRAY_NORMAL] = arrays[Mesh.ARRAY_NORMAL]
		if arrays[Mesh.ARRAY_TANGENT] != null:
			shape_arrays[Mesh.ARRAY_TANGENT] = arrays[Mesh.ARRAY_TANGENT]
		blend.append(shape_arrays)
	mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, blend)
	mesh.surface_set_material(0, ArtMaterials.vertex(ArtMaterials.Kind.MATTE))
	return mesh


## Crea la malla final: una parte por material base usado, con su material compartido de
## color por vértice. Con `material`, todo va en una sola parte con ese material.
func commit(material: Material = null) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var kinds := _surfaces.keys()
	kinds.sort()
	if material:
		# Todas las figuras juntas con el material pedido (por ejemplo, el del pescado).
		var all := SurfaceTool.new()
		all.begin(Mesh.PRIMITIVE_TRIANGLES)
		for kind in kinds:
			all.append_from(_surfaces[kind].commit(), 0, Transform3D.IDENTITY)
		all.set_material(material)
		return all.commit() if not kinds.is_empty() else mesh
	for kind in kinds:
		var st: SurfaceTool = _surfaces[kind]
		st.set_material(ArtMaterials.vertex(kind))
		st.commit(mesh)
	return mesh


## Atajo: crea un MeshInstance3D con la malla, dentro de `parent`.
func commit_to(parent: Node3D, node_name := "Mesh", material: Material = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = commit(material)
	parent.add_child(mi)
	return mi
