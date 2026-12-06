extends Node
## Pruebas de la Fase 27: las caras de las personas (ojos, párpados, cejas y boca con expresiones, y el parpadeo)
## y el fondo de Girón con forma (aspecto 12, docs/PROMPT_FASES_24_A_28.md).

var runner: Node


## Persona que dice su ánimo (como Customer.get_mood).
class MoodBody27 extends CharacterBody3D:
	var mood: StringName = &""

	func get_mood() -> StringName:
		return mood


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _run()


func _run() -> void:
	print("== Pruebas de la Fase 27 ==")
	_test_face_shapes()
	_test_face_stays_on_face()
	_test_moods_have_expressions()
	_test_sad_customer()
	await _test_blink()
	_test_giron_backdrop()


func _person_mesh(style: String, extras: Array = []) -> ArrayMesh:
	var look := NpcVisuals.Look.random(style)
	if not extras.is_empty():
		look.extras = extras
	var holder := Node3D.new()
	add_child(holder)
	var model := NpcVisuals.build_person(holder, look, false)
	var mesh := (model.get_node("Skeleton/BodyMesh") as MeshInstance3D).mesh as ArrayMesh
	holder.free()
	return mesh


## Cada persona tiene las siete expresiones (las tres de antes y parpadeo, tristeza, ojos muy abiertos y "de lado"), en
## una sola malla con un material (no cuesta llamadas de dibujo).
func _test_face_shapes() -> void:
	print("-- Fase 27: las formas de la cara")
	var names: Array[StringName] = []
	var mesh := _person_mesh("habitual")
	for i in mesh.get_blend_shape_count():
		names.append(mesh.get_blend_shape_name(i))
	check(names == [&"smile", &"frown", &"open", &"blink", &"sad", &"wide", &"side", &"far"],
		"la cara tiene sonrisa, enojo, boca abierta, parpadeo, tristeza, ojos muy abiertos, de lado y \"de lejos\" (Fase 29) (%s)" % str(names))
	check(mesh.get_surface_count() == 1, "sigue siendo una sola malla con un material")
	var base: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var shapes := mesh.surface_get_blend_shape_arrays(0)
	print("   vértices por persona: %d" % base.size())
	check(base.size() < 12000, "la persona no se volvió pesada (%d vértices)" % base.size())
	# Al parpadear el párpado de arriba baja hasta tapar el ojo (unos 3 cm) y nada se va lejos.
	var blink: PackedVector3Array = shapes[3][Mesh.ARRAY_VERTEX]
	var most_down := 0.0
	var farthest := 0.0
	for i in base.size():
		var d := blink[i] - base[i]
		most_down = minf(most_down, d.y)
		farthest = maxf(farthest, d.length())
	check(most_down < -0.02 and farthest < 0.05, "al parpadear el párpado baja %.1f cm (nada se mueve más de 5 cm)" % (-most_down * 100.0))
	# Sonriendo, el párpado de abajo sube; con los ojos muy abiertos, el de arriba sube.
	var smile: PackedVector3Array = shapes[0][Mesh.ARRAY_VERTEX]
	var wide: PackedVector3Array = shapes[5][Mesh.ARRAY_VERTEX]
	var smile_up := 0.0
	var wide_up := 0.0
	for i in base.size():
		if absf(base[i].y - NpcVisuals.EYE_Y) < 0.03 and absf(absf(base[i].x) - NpcVisuals.EYE_X) < 0.025:
			smile_up = maxf(smile_up, smile[i].y - base[i].y)
			wide_up = maxf(wide_up, wide[i].y - base[i].y)
	check(smile_up > 0.008 and wide_up > 0.005, "los ojos acompañan la expresión: sonriendo se entrecierran (%.1f mm) y bravo se abren (%.1f mm)"
		% [smile_up * 1000.0, wide_up * 1000.0])
	# "De lado": la mirada se corre (el iris de los dos ojos hacia el mismo lado) y una ceja sube más que la otra.
	var side: PackedVector3Array = shapes[6][Mesh.ARRAY_VERTEX]
	var gaze_r := 0.0
	var gaze_l := 0.0
	var brow_r := 0.0
	var brow_l := 0.0
	for i in base.size():
		var d := side[i] - base[i]
		if absf(base[i].y - NpcVisuals.EYE_Y) < 0.012 and absf(absf(base[i].x) - NpcVisuals.EYE_X) < 0.012:
			if base[i].x > 0.0:
				gaze_r = maxf(gaze_r, d.x)
			else:
				gaze_l = maxf(gaze_l, d.x)
		if absf(base[i].y - NpcVisuals.BROW_Y) < 0.012 and absf(base[i].x) > 0.015 and absf(base[i].x) < 0.075:
			if base[i].x > 0.0:
				brow_r = maxf(brow_r, d.y)
			else:
				brow_l = minf(brow_l, d.y)
	check(gaze_r > 0.004 and gaze_l > 0.004 and brow_r > 0.006 and brow_l <= 0.0,
		"de lado: los dos ojos miran al mismo lado (%.1f y %.1f mm) y una ceja sube (%.1f mm; la otra, %.1f)"
		% [gaze_r * 1000.0, gaze_l * 1000.0, brow_r * 1000.0, brow_l * 1000.0])
	# Sonriendo salen los cachetes (en reposo quedan dentro de la cara).
	var cheek_out := 0.0
	for i in base.size():
		if absf(absf(base[i].x) - NpcVisuals.CHEEK.x) < 0.02 and absf(base[i].y - NpcVisuals.CHEEK.y) < 0.012:
			cheek_out = minf(cheek_out, (smile[i] - base[i]).z)
	check(cheek_out < -0.003, "sonriendo salen los cachetes (%.1f mm)" % (-cheek_out * 1000.0))


## Lo que se mueve en la cara queda pegado a ella (no flota ni se hunde) y nunca pasa delante de las gafas.
func _test_face_stays_on_face() -> void:
	print("-- Fase 27: la cara no flota y no atraviesa las gafas")
	var mesh := _person_mesh("regateador", ["belly"])
	var base: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var shapes := mesh.surface_get_blend_shape_arrays(0)
	var worst_out := 0.0
	var worst_in := 0.0
	var front := 0.0
	for s in shapes.size():
		var moved: PackedVector3Array = shapes[s][Mesh.ARRAY_VERTEX]
		for i in base.size():
			if moved[i].is_equal_approx(base[i]):
				continue
			var p := moved[i]
			# Los cachetes viven dentro de la cara (salen al sonreír): de ellos solo cuenta que no salgan de más.
			var cheek := absf(absf(base[i].x) - NpcVisuals.CHEEK.x) < 0.03 and absf(base[i].y - NpcVisuals.CHEEK.y) < 0.025 \
				and base[i].z > NpcVisuals._face_z(base[i].x, base[i].y) - 0.001
			var gap := NpcVisuals._face_z(p.x, p.y) - p.z
			if cheek:
				gap = maxf(gap, 0.0)
			worst_out = maxf(worst_out, gap)
			worst_in = minf(worst_in, gap)
			front = minf(front, p.z)
	check(worst_out < 0.017 and worst_in > -0.004,
		"lo que se mueve queda sobre la cara: entre %.1f mm adentro y %.1f mm afuera" % [-worst_in * 1000.0, worst_out * 1000.0])
	# Las gafas van en z = -0,13 con 3 mm de medio grueso: su cara de atrás en -0,127 (y 2 mm de aire).
	check(front > -0.125, "ojos, párpados, cejas y boca quedan detrás de las gafas (lo más adelante: z = %.4f)" % front)


## Cada ánimo tiene su expresión, distinta de las otras (las seis de las capturas).
func _test_moods_have_expressions() -> void:
	print("-- Fase 27: cada ánimo, su cara")
	var happy := NpcAnimator.face_targets(&"happy", 0.0)
	var angry := NpcAnimator.face_targets(&"angry", 0.0)
	var impatient := NpcAnimator.face_targets(&"impatient", 0.0)
	var sad := NpcAnimator.face_targets(&"sad", 0.0)
	var calm := NpcAnimator.face_targets(&"", 0.0)
	check(happy[0] > 0.9 and happy[2] > 0.2, "contenta: sonrisa entera y se le ven los dientes")
	check(angry[1] > 0.9 and angry[5] > 0.4, "brava: el ceño en V y los ojos muy abiertos")
	check(impatient[1] > 0.4 and impatient[6] > 0.9, "impaciente: el ceño, una ceja arriba, la boca torcida y la mirada a un lado")
	check(sad[4] > 0.9, "triste: cejas arriba por dentro y la boca hacia abajo")
	check(calm[0] > 0.1 and calm[1] == 0.0 and calm[4] == 0.0, "tranquila: una sonrisa leve")
	check(NpcAnimator.face_boost(2.0) == 1.0 and NpcAnimator.face_boost(5.0) > 1.1 and NpcAnimator.face_boost(30.0) <= 1.6,
		"de lejos el gesto se exagera un poco (a 2 m no; a 5 m, %.2f)" % NpcAnimator.face_boost(5.0))
	var talking: Array[float] = []
	for t in [0.0, 0.05, 0.1, 0.15, 0.2]:
		talking.append(NpcAnimator.face_targets(&"haggle", t)[2])
	check(talking.max() - talking.min() > 0.3 and NpcAnimator.face_targets(&"haggle", 0.0)[5] > 0.3,
		"regateando: habla (la boca se abre y se cierra) con las cejas arriba")
	check(NpcAnimator.face_targets(&"haggle", 0.0)[6] > 0.5,
		"regateando (Fase 29, P-86): una ceja arriba y la boca ladeada (\"¿cuánto?\"), distinta de la neutra")
	var moods: Array[StringName] = [&"", &"happy", &"angry", &"impatient", &"haggle", &"sad"]
	var all_apart := true
	for a in moods.size():
		for b in range(a + 1, moods.size()):
			var wa := NpcAnimator.face_targets(moods[a], 0.3)
			var wb := NpcAnimator.face_targets(moods[b], 0.3)
			var dist := 0.0
			for k in wa.size():
				dist += absf(wa[k] - wb[k])
			if dist < 0.5:
				all_apart = false
				print("   se parecen: %s y %s" % [moods[a], moods[b]])
	check(all_apart, "las seis caras de las capturas son distintas entre sí")
	# El parpadeo baja el párpado hasta el de abajo, también sonriendo (ahí ya está entrecerrado: baja menos).
	var open_eyes := NpcAnimator.blink_weight(calm, 0.0)
	var closed := NpcAnimator.blink_weight(calm, 1.0)
	var closed_smiling := NpcAnimator.blink_weight(happy, 1.0)
	check(open_eyes == 0.0 and closed > 0.8 and closed_smiling > 0.0 and closed_smiling < closed,
		"parpadeo: cierra (%.2f) y sonriendo baja menos (%.2f)" % [closed, closed_smiling])


## El cliente que pasa de largo porque no hay lo que busca va triste (antes, sin gesto).
func _test_sad_customer() -> void:
	print("-- Fase 27: el cliente decepcionado")
	var c := Customer.new()
	c.state = Customer.State.WALKING
	var calm := c.get_mood()
	c.say("CUSTOMER_NOTHING")
	var sad := c.get_mood()
	c.leave("CUSTOMER_GAVE_UP")
	var angry := c.get_mood()
	check(calm == &"" and sad == &"sad" and angry == &"angry", "pasa de largo triste si no hay lo que busca; brava si se cansó de esperar")
	c.free()
	var anim := NpcAnimator.new()
	anim._mood = &"sad"
	anim._mood_pose(true)
	var head := anim._pose.get("Head", Vector3.ZERO) as Vector3
	anim.free()
	check(head.x < -0.05, "triste camina con la cabeza gacha")


## Cada persona parpadea sola (cada pocos segundos) y el ojo vuelve a abrirse; lejos de la cámara no parpadea.
func _test_blink() -> void:
	print("-- Fase 27: el parpadeo")
	var holder := Node3D.new()
	add_child(holder)
	var cam := Camera3D.new()
	holder.add_child(cam)
	cam.position = Vector3(0, 1.6, 2.0)
	cam.current = true
	var body := MoodBody27.new()
	holder.add_child(body)
	NpcVisuals.build(body, Color.WHITE, CustomerType.Hat.NONE, Color.BLACK, null, "habitual")
	var anim := body.get_node("Animator") as NpcAnimator
	anim.set_process(false)
	var was_blinking := NpcAnimator.blinking
	NpcAnimator.blinking = true
	await get_tree().process_frame
	var most := 0.0
	var count := 0
	var closed := false
	for k in 240:
		anim._process(0.04)
		var w := anim.get_expression(&"blink")
		most = maxf(most, w)
		if w > 0.5 and not closed:
			count += 1
		closed = w > 0.5
	var after := anim.get_expression(&"blink")
	for k in 5:
		anim._process(0.04)
	check(most > 0.7 and count >= 1, "parpadea sola: %d veces en 9,6 s (el párpado llega a %.2f)" % [count, most])
	check(count <= 8, "no parpadea a cada rato (%d veces en 9,6 s)" % count)
	anim.blink_now()
	anim._process(0.08)
	var mid := anim.get_expression(&"blink")
	anim._process(0.1)
	anim._process(0.05)
	var back := anim.get_expression(&"blink")
	check(mid > 0.8 and back < 0.05, "el ojo se cierra (%.2f) y vuelve a abrirse (%.2f)" % [mid, back])
	# Lejos (a 20 m) no parpadea: no se vería y no cuesta.
	cam.position = Vector3(0, 1.6, 20.0)
	var far_most := 0.0
	for k in 240:
		anim._process(0.04)
		far_most = maxf(far_most, anim.get_expression(&"blink"))
	check(far_most < 0.05 and after < 1.0, "lejos de la cámara no parpadea (%.2f)" % far_most)
	NpcAnimator.blinking = was_blinking
	holder.queue_free()
	await get_tree().process_frame


## Girón: al fondo de la calle hay un pueblo con techos de teja, torres y árboles (antes eran cajas lisas), todo en
## la misma malla del fondo; las otras zonas siguen con sus siluetas.
func _test_giron_backdrop() -> void:
	print("-- Fase 27: el fondo de Girón")
	var site := Node3D.new()
	add_child(site)
	var kit := BackdropKit.new()
	kit.build(site, "giron")
	var holder := site.get_node_or_null("Backdrop")
	var meshes := holder.find_children("*", "MeshInstance3D", true, false) if holder else []
	check(kit.counts.roofs > 30 and kit.counts.towers == 2 and kit.counts.trees > 0,
		"Girón tiene casas con techo de teja (%d), dos torres de iglesia y árboles (%d) al fondo" % [kit.counts.roofs, kit.counts.trees])
	check(meshes.size() == 1 and (meshes[0] as MeshInstance3D).mesh.get_surface_count() == 1,
		"todo el fondo de Girón sigue en una sola malla (una llamada de dibujo)")
	check(int(kit.counts.silhouettes) > 10, "las casas del fondo cuentan como siluetas de ciudad")
	site.free()
	var barrio := Node3D.new()
	add_child(barrio)
	var kit2 := BackdropKit.new()
	kit2.build(barrio, "barrio")
	check(kit2.counts.roofs == 0 and kit2.counts.silhouettes > 10, "el barrio sigue con sus siluetas de ciudad")
	barrio.free()
