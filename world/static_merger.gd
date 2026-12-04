class_name StaticMerger
extends RefCounted
## Une los bloques fijos de una zona (edificios, pisos, puestos, decoración) en pocas mallas
## grandes, una por trozo de terreno. Las colisiones de cada bloque se quedan igual.
## Antes: un bloque = una llamada de dibujo (cientos por zona). Después: unas pocas.
## No toca bloques de objetos con script (carretilla, mayorista, ferretería, letreros),
## porque esos pueden cambiar durante el juego.

const CHUNK_SIZE := 24.0


static func merge_greybox(root: Node3D) -> int:
	var builders := {}
	var merged := 0
	var to_local := root.global_transform.affine_inverse()
	for node in root.find_children("*", "StaticBody3D", true, false):
		var block := node as GreyboxBlock
		if block == null or not _is_static(block, root) or block.color.a < 0.999 or not block.is_visible_in_tree() \
				or block.finish == ArtMaterials.Kind.GLASS or block.custom_material != null or block.has_meta(&"no_merge"):
			continue
		var mi := block.get_mesh_instance()
		if mi == null or not mi.mesh is PrimitiveMesh:
			continue
		var xform := to_local * mi.global_transform
		var key := Vector2i(floori(xform.origin.x / CHUNK_SIZE), floori(xform.origin.z / CHUNK_SIZE))
		if not builders.has(key):
			builders[key] = MeshBuilder.new()
		(builders[key] as MeshBuilder).add(mi.mesh as PrimitiveMesh, xform, block.color, block.finish)
		block.detach_visual()
		merged += 1
	if merged == 0:
		return 0
	var holder := Node3D.new()
	holder.name = "MergedGeometry"
	root.add_child(holder)
	for key: Vector2i in builders:
		(builders[key] as MeshBuilder).commit_to(holder, "Chunk_%d_%d" % [key.x, key.y])
	return merged


## Un bloque es fijo si ninguno de sus padres (hasta la escena) tiene script.
static func _is_static(block: Node, root: Node) -> bool:
	var parent := block.get_parent()
	while parent and parent != root:
		if parent.get_script() != null:
			return false
		parent = parent.get_parent()
	return parent == root
