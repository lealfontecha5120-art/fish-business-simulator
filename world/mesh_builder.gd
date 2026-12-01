class_name MeshBuilder
extends RefCounted
## Une varias figuras (cajas, esferas, cápsulas...) en una sola malla, cada una con su color
## guardado en los vértices. Así un objeto hecho de muchas piezas se dibuja de una vez
## (menos "llamadas de dibujo" = más FPS en computadores modestos).

## Material compartido que usa el color de los vértices.
static var _vertex_color_material: StandardMaterial3D
## Datos de figuras ya calculadas (la misma figura no se recalcula).
static var _arrays_cache := {}

var _st := SurfaceTool.new()
var _count := 0


func _init() -> void:
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)


static func vertex_color_material() -> StandardMaterial3D:
	if _vertex_color_material == null:
		_vertex_color_material = StandardMaterial3D.new()
		_vertex_color_material.vertex_color_use_as_albedo = true
		# Los colores se escriben como en el editor (sRGB). Sin esto, en Forward+ todo lo unido
		# se vería más claro que los bloques sueltos del mismo color.
		_vertex_color_material.vertex_color_is_srgb = true
		_vertex_color_material.roughness = 1.0
		_vertex_color_material.metallic_specular = 0.15
	return _vertex_color_material


static func _arrays_of(mesh: PrimitiveMesh) -> Array:
	var key := "%s:%s" % [mesh.get_class(), _shape_key(mesh)]
	if not _arrays_cache.has(key):
		_arrays_cache[key] = mesh.get_mesh_arrays()
	return _arrays_cache[key]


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
	return str(mesh.get_instance_id())


## Agrega una figura con su posición/giro/escala y su color.
func add(mesh: PrimitiveMesh, xform: Transform3D, color: Color) -> void:
	var arrays := _arrays_of(mesh)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var normal_basis := xform.basis.inverse().transposed()
	for i in verts.size():
		_st.set_color(color)
		_st.set_normal((normal_basis * normals[i]).normalized())
		_st.add_vertex(xform * verts[i])
	for index in indices:
		_st.add_index(_count + index)
	_count += verts.size()


func add_box(size: Vector3, pos: Vector3, color: Color, rotation := Vector3.ZERO) -> void:
	var box := BoxMesh.new()
	box.size = size
	add(box, Transform3D(Basis.from_euler(rotation), pos), color)


func add_sphere(radius: float, pos: Vector3, color: Color, scale := Vector3.ONE, segments := 12, rings := 6) -> void:
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = segments
	sphere.rings = rings
	add(sphere, Transform3D(Basis.from_scale(scale), pos), color)


func add_capsule(radius: float, height: float, pos: Vector3, color: Color, scale := Vector3.ONE) -> void:
	var capsule := CapsuleMesh.new()
	capsule.radius = radius
	capsule.height = maxf(height, radius * 2.0 + 0.01)
	capsule.radial_segments = 12
	capsule.rings = 4
	add(capsule, Transform3D(Basis.from_scale(scale), pos), color)


func add_cylinder(radius: float, height: float, pos: Vector3, color: Color, rotation := Vector3.ZERO, scale := Vector3.ONE) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = height
	cyl.radial_segments = 16
	add(cyl, Transform3D(Basis.from_euler(rotation).scaled(scale), pos), color)


func add_prism(size: Vector3, pos: Vector3, color: Color, rotation := Vector3.ZERO, left_to_right := 0.5) -> void:
	var prism := PrismMesh.new()
	prism.size = size
	prism.left_to_right = left_to_right
	add(prism, Transform3D(Basis.from_euler(rotation), pos), color)


func is_empty() -> bool:
	return _count == 0


## Crea la malla final. Sin material se usa el compartido de color por vértice.
func commit(material: Material = null) -> ArrayMesh:
	_st.set_material(material if material else vertex_color_material())
	return _st.commit()


## Atajo: crea un MeshInstance3D con la malla, dentro de `parent`.
func commit_to(parent: Node3D, node_name := "Mesh", material: Material = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = commit(material)
	parent.add_child(mi)
	return mi
