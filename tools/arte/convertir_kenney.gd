extends SceneTree
## Convierte modelos de Kenney (.glb, CC0) en mallas con el color en los vértices, sin textura,
## pasando cada color al más cercano de la paleta del juego. Así se pueden unir a las mallas
## grandes (MeshBuilder.add_mesh: una sola llamada de dibujo) y quedan con los colores del juego.
##
## Uso (desde la carpeta del proyecto):
##   godot --headless --path . -s tools/arte/convertir_kenney.gd
## Lee assets/descargas/kenney/<kit>/<modelo>.glb (no se importan: tienen .gdignore) y escribe
## assets/kenney/<modelo>.res. Cada modelo convertido se anota en docs/CREDITOS.md.

const SOURCE := "res://assets/descargas/kenney/"
const DEST := "res://assets/kenney/"
## Modelo → escala en x, y, z (para que mida lo de la tabla de escala, docs/ESTILO.md 4.2). La
## escala se calcula con la caja completa del modelo (ruedas y manubrio incluidos).
## La moto de Kenney mide 1,09 x 1,27 x 2,44 m; queda de 0,82 x 1,09 x 2,0 m, como una moto de barrio.
const MODELS := {
	"racing/vehicle-motorcycle.glb": Vector3(0.75, 0.86, 0.82),
}


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	var done := 0
	for rel: String in MODELS:
		var mesh := convert_model(SOURCE + rel, MODELS[rel])
		if mesh == null:
			push_error("No se pudo convertir " + rel)
			continue
		var out := DEST + rel.get_file().get_basename() + ".res"
		ResourceSaver.save(mesh, out, ResourceSaver.FLAG_COMPRESS)
		print("Convertido: %s → %s (%d vértices)" % [rel, out, mesh.surface_get_array_len(0)])
		done += 1
	print("Listo: %d de %d modelos" % [done, MODELS.size()])
	quit(0 if done == MODELS.size() else 1)


## Carga un .glb sin importarlo y devuelve una sola malla con el color de su textura en los
## vértices (pasado a la paleta), escalada.
static func convert_model(path: String, scale: Vector3) -> ArrayMesh:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(path), state) != OK:
		return null
	var root := doc.generate_scene(state)
	if root == null:
		return null
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := 0
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var xform := _to_root(mi, root)
		xform = Transform3D(Basis.from_scale(scale), Vector3.ZERO) * xform
		for s in mi.mesh.get_surface_count():
			count = _append_surface(st, mi, s, xform, count)
	root.free()
	if count == 0:
		return null
	return st.commit()


static func _to_root(node: Node3D, root: Node) -> Transform3D:
	var t := node.transform
	var p := node.get_parent()
	while p and p != root:
		if p is Node3D:
			t = (p as Node3D).transform * t
		p = p.get_parent()
	return t


static func _append_surface(st: SurfaceTool, mi: MeshInstance3D, surface: int, xform: Transform3D, base: int) -> int:
	var arrays := mi.mesh.surface_get_arrays(surface)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var mat := mi.get_active_material(surface) as BaseMaterial3D
	var image: Image = null
	var tint := Color.WHITE
	if mat:
		tint = mat.albedo_color
		if mat.albedo_texture:
			image = mat.albedo_texture.get_image()
			if image and image.is_compressed():
				image.decompress()
	var normal_basis := xform.basis.inverse().transposed()
	for i in verts.size():
		var c := tint
		if image and i < uvs.size():
			var uv := uvs[i]
			var px := clampi(int(fposmod(uv.x, 1.0) * image.get_width()), 0, image.get_width() - 1)
			var py := clampi(int(fposmod(uv.y, 1.0) * image.get_height()), 0, image.get_height() - 1)
			c = image.get_pixel(px, py) * tint
		st.set_color(Palette.nearest(c))
		st.set_normal((normal_basis * normals[i]).normalized())
		st.add_vertex(xform * verts[i])
	if indices.is_empty():
		for i in verts.size():
			st.add_index(base + i)
	else:
		for index in indices:
			st.add_index(base + index)
	return base + verts.size()
