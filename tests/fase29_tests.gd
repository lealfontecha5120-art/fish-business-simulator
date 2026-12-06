extends Node
## Pruebas de la Fase 29: lo que quedó abierto después de la segunda candidata (P-85 a P-89).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	print("== Pruebas de la Fase 29 ==")
	_test_far_face()


func _person_mesh(style: String) -> ArrayMesh:
	var look := NpcVisuals.Look.random(style)
	var holder := Node3D.new()
	var model := NpcVisuals.build_person(holder, look, false)
	var mesh := (model.get_node("Skeleton/BodyMesh") as MeshInstance3D).mesh as ArrayMesh
	holder.free()
	return mesh


## Alto (en y) de los puntos de `verts` entre `from` y `to` en x, con y entre `y0` y `y1`.
func _span_y(verts: PackedVector3Array, x0: float, x1: float, y0: float, y1: float) -> float:
	var lo := INF
	var hi := -INF
	for v in verts:
		if v.x > x0 and v.x < x1 and v.y > y0 and v.y < y1 and v.z < -0.09:
			lo = minf(lo, v.y)
			hi = maxf(hi, v.y)
	return hi - lo if hi > lo else 0.0


## P-85: de lejos la cara mide unos 30 px; la forma "de lejos" engruesa las cejas y la boca y agranda el iris, y el
## animador la sube con la distancia (de cerca la cara no cambia).
func _test_far_face() -> void:
	print("-- Fase 29: la cara se lee de lejos (P-85)")
	var mesh := _person_mesh("habitual")
	var idx := -1
	for i in mesh.get_blend_shape_count():
		if mesh.get_blend_shape_name(i) == NpcVisuals.FAR_SHAPE:
			idx = i
	check(idx >= 0, "la persona tiene la forma \"de lejos\"")
	if idx < 0:
		return
	var base: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var far: PackedVector3Array = mesh.surface_get_blend_shape_arrays(0)[idx][Mesh.ARRAY_VERTEX]
	# La ceja y la boca, medidas sobre la forma: el borde de arriba y el de abajo se separan FAR_THICK veces.
	var brow_top := Vector3(0.044, NpcVisuals.BROW_Y + 0.008, NpcVisuals._face_z(0.044, NpcVisuals.BROW_Y + 0.008))
	var brow_low := Vector3(0.044, NpcVisuals.BROW_Y - 0.008, NpcVisuals._face_z(0.044, NpcVisuals.BROW_Y - 0.008))
	var brow := NpcVisuals._far_shape(brow_top, "brows").y - NpcVisuals._far_shape(brow_low, "brows").y
	check(brow > 0.016 * 1.5, "de lejos la ceja es más gruesa (%.1f mm en vez de 16)" % (brow * 1000.0))
	var h := NpcVisuals.MOUTH_HALF_HEIGHT
	var mouth := NpcVisuals._far_shape(Vector3(0, NpcVisuals.MOUTH_Y + h, -0.12), "mouth").y \
		- NpcVisuals._far_shape(Vector3(0, NpcVisuals.MOUTH_Y - h, -0.12), "mouth").y
	var corner := NpcVisuals._far_shape(Vector3(NpcVisuals.MOUTH_HALF_WIDTH, NpcVisuals.MOUTH_Y, -0.11), "mouth").x
	check(mouth > 2.0 * h * 1.5 and corner > NpcVisuals.MOUTH_HALF_WIDTH * 1.1,
		"de lejos la boca es más gruesa (%.1f mm en vez de %.1f) y más ancha" % [mouth * 1000.0, 2.0 * h * 1000.0])
	var iris := NpcVisuals.eye_frame(1.0) * Vector3(0.0118, 0.0, -0.007)
	var iris_far := NpcVisuals.eye_frame(1.0).affine_inverse() * NpcVisuals._far_shape(iris, "pupils")
	check(iris_far.x > 0.0118 * 1.2, "de lejos el iris es más grande (%.1f mm de radio en vez de 11,8)" % (iris_far.x * 1000.0))
	var moved := 0
	for i in base.size():
		if (far[i] - base[i]).length() > 0.0005:
			moved += 1
	check(moved > 50, "la forma mueve la cara (%d puntos)" % moved)
	var farthest := 0.0
	var off_face := 0
	for i in base.size():
		var d := far[i] - base[i]
		farthest = maxf(farthest, d.length())
		# Lo que se mueve sigue sobre la cara: no se hunde ni flota más de 3 mm respecto de donde estaba.
		if d.length() > 0.0001 and absf(far[i].z - NpcVisuals._face_z(far[i].x, far[i].y) - (base[i].z - NpcVisuals._face_z(base[i].x, base[i].y))) > 0.003:
			off_face += 1
	check(farthest < 0.02, "con la forma \"de lejos\" nada se mueve más de 2 cm (%.1f mm)" % (farthest * 1000.0))
	check(off_face == 0, "lo que crece sigue pegado a la cara (%d puntos fuera)" % off_face)
	check(NpcAnimator.far_weight(1.5) == 0.0 and NpcAnimator.far_weight(2.0) == 0.0,
		"de cerca (hasta 2 m) la cara es la de siempre")
	check(NpcAnimator.far_weight(3.5) > 0.4 and NpcAnimator.far_weight(3.5) < 0.6 and NpcAnimator.far_weight(8.0) == 1.0,
		"a la distancia de la fila (3,5 m) va a la mitad, y de 5 m en adelante, entera")
