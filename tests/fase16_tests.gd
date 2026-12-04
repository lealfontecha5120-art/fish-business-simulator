extends Node
## Pruebas de la Fase 16 (la versión 1.0): el arte final de la planta con el Conveyor Kit y el Factory Kit de Kenney
## (CC0), y lo que se agregue en los pasos siguientes.

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	print("== Pruebas de la Fase 16 ==")
	_test_kenney_assets()
	await _test_plant_art()
	await _test_farm_life()
	_test_how_to_play()
	_test_moderator_arrival()


## Los modelos de Kenney convertidos están, se cargan y están en los créditos con su licencia.
func _test_kenney_assets() -> void:
	print("-- Fase 16: los modelos de Kenney de la planta")
	# Las 13 que usa la planta (revisión ronda 1: se quitaron cinco que no usaba nada).
	var pieces := ["conveyor-long-stripe-sides", "cover-window", "cover-stripe-window", "cover-hopper", "cover-stripe-top",
		"scanner-high", "scanner-low", "robot-arm-a", "box-small", "hopper-round", "machine-window", "pipe-large-long",
		"lever-double"]
	var bad: Array[String] = []
	for piece: String in pieces:
		var mesh := load(PlantLineView.KENNEY % piece) as ArrayMesh
		if mesh == null or mesh.get_surface_count() == 0 or (mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] as PackedColorArray).is_empty():
			bad.append(piece)
	check(bad.is_empty(), "las %d piezas de Kenney de la planta se cargan, con su color en los vértices %s" % [pieces.size(), bad])
	var credits := FileAccess.get_file_as_string("res://docs/CREDITOS.md")
	check(credits.contains("Conveyor Kit") and credits.contains("Factory Kit"), "los créditos nombran el Conveyor Kit y el Factory Kit de Kenney")
	var license := FileAccess.get_file_as_string("res://assets/descargas/kenney/factory/License.txt")
	var conveyor_license := FileAccess.get_file_as_string("res://assets/descargas/kenney/conveyor/License.txt")
	var readme := FileAccess.get_file_as_string("res://assets/descargas/kenney/conveyor/LEEME.md")
	check(license.contains("CC0") and conveyor_license.contains("Conveyor Kit") and conveyor_license.contains("CC0")
		and readme.contains("CC0") and readme.contains("md5"), "los dos kits llevan su licencia de Kenney (CC0), de dónde se bajaron y la comparación por md5")


## La planta usa las piezas: la banda en tramos, cada máquina con las suyas (y su tapa y su letrero encima), las cajas
## de producto de cartón y el vapor redondo sobre la máquina.
func _test_plant_art() -> void:
	print("-- Fase 16: el arte de la planta")
	GameState.game_active = false
	GameState.new_game()
	GameState.quick_test = true
	var site: PlantSite = load(PerformanceTest.prepare_full_finca()).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site._on_plant_changed()
	for i in 3:
		await get_tree().process_frame
	var plain_machine := MeshBuilder.new()
	var probe: PlantLineView = site.line_views[0]
	probe._machine_mesh_plain(plain_machine)
	var plain_vertices := (plain_machine.commit().get_faces() as PackedVector3Array).size()
	var small: Array[String] = []
	var lids: Array[String] = []
	var ids := {}
	for view: PlantLineView in site.line_views:
		var st := view.stations[view.data.machine_station]
		var model := st.get_node("Model") as MeshInstance3D
		var vertices := model.mesh.get_faces().size()
		if vertices < plain_vertices + 150:
			small.append("%s %d" % [view.data.id, vertices])
		var top := model.mesh.get_aabb().end.y
		var name_label := st.get_node("Name") as Label3D
		# Revisión ronda 1: la tapa en reposo se apoya en lo más alto de la máquina debajo de ella (medido con rayos:
		# ni flota ni se mete), y el letrero va más arriba.
		var air := _air_under_lid(view, model)
		if absf(air) > 0.02 or name_label.position.y < view._machine_top + 0.3:
			lids.append("%s aire bajo la tapa %.2f, letrero %.2f" % [view.data.id, air, name_label.position.y])
		ids[vertices] = true
		if view._steam and view._steam.position.y < view._machine_top:
			lids.append(view.data.id + " vapor")
		if top > 3.2:
			lids.append("%s alta %.1f" % [view.data.id, top])
	check(small.is_empty(), "cada máquina tiene sus piezas de Kenney (más vértices que la gris: %d) %s" % [plain_vertices, small])
	check(ids.size() >= 6, "las máquinas son distintas entre sí (%d formas)" % ids.size())
	check(lids.is_empty(), "la tapa de cada máquina se apoya en ella (a 2 cm o menos, medido con rayos), el letrero va encima, el vapor sale de arriba y ninguna pasa de 3,2 m %s" % [lids])
	# Con la planta andando, la tapa se abre al entrar cada bandeja y se cierra mientras la máquina trabaja: nunca baja de
	# donde se apoya ni sube más de LID_TRAVEL, y la mayor parte del tiempo está apoyada (en las fotos no flota).
	var low := {}
	var high := {}
	var resting_checked := 0
	var lifted_mid_work: Array[String] = []
	for i in 90:
		await get_tree().process_frame
		for view: PlantLineView in site.line_views:
			low[view] = minf(float(low.get(view, 99.0)), view.machine_lid.position.y)
			high[view] = maxf(float(high.get(view, -99.0)), view.machine_lid.position.y)
			# Revisión ronda 3: con la bandeja ya adentro (más del 60 % del trabajo), la tapa está apoyada; antes la
			# prueba solo miraba la altura máxima y no veía una tapa subida todo el tiempo.
			var st: Plant.Station = GameState.plant.lines[view.line].stations[view.data.machine_station]
			if st.busy() and not st.finished and st.progress > 0.6:
				resting_checked += 1
				if view.machine_lid.position.y > view.lid_rest_y() + 0.003:
					lifted_mid_work.append("%s (%.3f sobre su apoyo)" % [view.data.id, view.machine_lid.position.y - view.lid_rest_y()])
	check(resting_checked > 0 and lifted_mid_work.is_empty(),
		"mientras la máquina trabaja (bandeja ya adentro), la tapa está apoyada (%d cuadros revisados) %s" % [resting_checked, lifted_mid_work.slice(0, 4)])
	check(PlantLineView.lid_open(0.0) == 1.0 and PlantLineView.lid_open(0.5) == 0.0, "la tapa se abre solo al entrar la bandeja")
	# Revisión ronda 2: medida cuadro a cuadro, la tapa nunca se separa más de 3 cm de su apoyo (con más, sin nada que la
	# sostenga, se ve flotando en una foto cualquiera).
	var sunk: Array[String] = []
	for view: PlantLineView in site.line_views:
		if float(low[view]) < view.lid_rest_y() - 0.001 or float(high[view]) > view.lid_rest_y() + 0.03:
			sunk.append("%s de %.3f a %.3f (apoyo %.3f)" % [view.data.id, low[view], high[view], view.lid_rest_y()])
	check(sunk.is_empty() and PlantLineView.LID_TRAVEL <= 0.03 and PlantLineView.lid_open(0.0) == 1.0,
		"la tapa da un golpecito al entrar cada bandeja (%.1f cm): nunca se separa más de 3 cm de su apoyo ni se mete en la máquina %s" % [PlantLineView.LID_TRAVEL * 100.0, sunk])
	# Revisión ronda 2: la hoja de la sierra y de la fileteadora va delante del pilar del escáner (nada de la máquina
	# queda delante de ella en el círculo que barre).
	var blades: Array[String] = []
	for view: PlantLineView in site.line_views:
		if view._blade == null:
			continue
		var model := view.stations[view.data.machine_station].get_node("Model") as MeshInstance3D
		var center := view._blade.global_position
		var front := -INF
		for v in model.mesh.get_faces():
			var g := model.global_transform * v
			if absf(g.x - center.x) <= 0.32 and absf(g.y - center.y) <= 0.32:
				front = maxf(front, g.z)
		if front > center.z - 0.01 - 0.01:
			blades.append("%s: la máquina llega a z %.2f y la hoja está en %.2f" % [view.data.id, front, center.z])
	check(blades.is_empty() and site.line_views.any(func(v: PlantLineView) -> bool: return v._blade != null),
		"la hoja que gira va delante del pilar del escáner, no adentro %s" % [blades])
	# Y el cuarto frío tiene la cortina de tiras en el lado del portón, por donde entra el montacargas.
	var cold := site.line_views[0].cold_spot.get_node("Model") as MeshInstance3D
	var strips := 0
	for v in cold.mesh.get_faces():
		if v.x > 1.215 and v.x < 1.245 and absf(v.z) < 0.55 and v.y < 1.9:
			strips += 1
	check(strips >= 6 * 12, "el cuarto frío tiene la cortina de tiras donde entra el montacargas (%d vértices)" % strips)
	# Revisión ronda 3: y detrás de las tiras, la boca oscura (sin ella la cortina se ve como una pared clara).
	var doorway := 0
	for si in cold.mesh.get_surface_count():
		var arrays := cold.mesh.surface_get_arrays(si)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		for vi in verts.size():
			var v := verts[vi]
			if v.x > 1.195 and v.x < 1.225 and absf(v.z) < 0.56 and v.y < 1.95 and vi < colors.size() and colors[vi].get_luminance() < 0.4:
				doorway += 1
	check(doorway >= 8, "el cuarto frío tiene la boca oscura detrás de la cortina (%d vértices)" % doorway)
	var belt := probe.get_node("Belt") as MeshInstance3D
	var belt_aabb := belt.mesh.get_aabb()
	check(belt.mesh.get_faces().size() > 1500 and is_equal_approx(belt_aabb.end.y, PlantLineView.BELT_TOP)
		and belt_aabb.size.x >= PlantLineView.BELT_X1 - PlantLineView.BELT_X0 - 0.01,
		"la banda es la de Kenney, de punta a punta y con el tablero a la altura de trabajo (%.2f m)" % belt_aabb.end.y)
	var product := probe._product_trays.multimesh.mesh
	check(product.get_faces().size() >= 28 * 3 and product.get_aabb().size.y < 0.3, "las cajas del producto son de cartón (la caja de Kenney, bajita)")
	var puff_ok := false
	for view: PlantLineView in site.line_views:
		if view._steam:
			var mat := (view._steam.mesh as QuadMesh).material as StandardMaterial3D
			puff_ok = mat.albedo_texture is GradientTexture2D and (mat.albedo_texture as GradientTexture2D).fill == GradientTexture2D.FILL_RADIAL
			break
	check(puff_ok, "el vapor sale en nubes redondas (no en cuadros)")
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()


## Cuánto aire queda entre la tapa en reposo y lo más alto de la máquina debajo de ella: rayos hacia abajo en toda la
## huella de la tapa (negativo si la tapa se mete en la máquina). La tapa y la máquina están en la misma estación.
func _air_under_lid(view: PlantLineView, model: MeshInstance3D) -> float:
	var faces := model.mesh.get_faces()
	var lid := view.machine_lid
	var half := view.lid_size * 0.5
	var cx := lid.position.x
	var cz := lid.position.z
	var near: Array[int] = []
	for t in range(0, faces.size(), 3):
		var a := faces[t]
		var b := faces[t + 1]
		var d := faces[t + 2]
		if maxf(a.x, maxf(b.x, d.x)) < cx - half.x or minf(a.x, minf(b.x, d.x)) > cx + half.x:
			continue
		if maxf(a.z, maxf(b.z, d.z)) < cz - half.y or minf(a.z, minf(b.z, d.z)) > cz + half.y:
			continue
		near.append(t)
	var highest := -INF
	for ix in 9:
		for iz in 9:
			var from := Vector3(cx + half.x * (-1.0 + 0.25 * ix), 9.0, cz + half.y * (-1.0 + 0.25 * iz))
			for t in near:
				var hit: Variant = Geometry3D.ray_intersects_triangle(from, Vector3.DOWN, faces[t], faces[t + 1], faces[t + 2])
				if hit != null:
					highest = maxf(highest, (hit as Vector3).y)
	return view.lid_rest_y() + lid.mesh.get_aabb().position.y - highest


## Paso 2: las gaviotas del muelle y el montacargas del surtidor. Revisión ronda 1: el montacargas saca la tarima por
## la cortina del cuarto frío y la mete al camión por sus puertas de atrás, sin atravesar nada (lo revisan las cajas de
## sus piezas contra las del cuarto frío, las paredes, la oficina y el camión, cuadro a cuadro); espera el camión,
## trabaja solo si hay cajas, frena si el jugador se le cruza y se ve desde la vista de arriba.
func _test_farm_life() -> void:
	print("-- Fase 16: vida en la finca")
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	var site: PlantSite = load(GameState.PLANT_SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	check(site.gulls != null and site.gulls._gull and site.gulls._birds.size() >= 7, "hay gaviotas en el muelle de la finca (%d)" % (site.gulls._birds.size() if site.gulls else 0))
	check(site.forklift != null and not site.forklift.visible, "sin el surtidor no anda el montacargas")
	var p := GameState.plant
	# Las constantes del montacargas siguen a la finca.
	check(is_equal_approx(Forklift.COLD_Z[0], PlantSite.LINE_POS[0].z) and is_equal_approx(Forklift.COLD_Z[1], PlantSite.LINE_POS[1].z)
		and is_equal_approx(Forklift.TRUCK_SPOT.z, PlantSite.TRUCK_DOCK.z), "la ruta del montacargas va a los cuartos fríos de las líneas 1 y 2 y al camión")
	# El surtidor va de pie con la cabeza bajo el techo de la jaula, y todo se ve desde la vista de arriba.
	var fl := Forklift.new()
	site.add_child(fl)
	var driver_box := AABB()
	var first := true
	for mi in fl._driver.find_children("*", "MeshInstance3D", true, false):
		var box := (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		driver_box = box if first else driver_box.merge(box)
		first = false
	var feet := driver_box.position.y - fl.global_position.y
	var head := driver_box.end.y - fl.global_position.y
	check(feet >= 0.72 and head <= 2.72, "el surtidor va de pie sobre el montacargas y su cabeza no toca el techo (de %.2f a %.2f m; el techo, a 2,725)" % [feet, head])
	var short_range: Array[String] = []
	for g in fl.find_children("*", "GeometryInstance3D", true, false):
		if (g as GeometryInstance3D).visibility_range_end > 0.0 and (g as GeometryInstance3D).visibility_range_end < 60.0:
			short_range.append(String(g.name))
	check(short_range.is_empty(), "el montacargas se ve desde la vista de arriba (la cámara está a unos 57 m) %s" % [short_range])
	# Dos vueltas completas (una por cuarto frío), cuadro a cuadro, sin tocar nada.
	var obstacles := _forklift_obstacles(site)
	fl.work = true
	fl.lines_open = [true, true]
	fl.truck_ready = true
	var hits: Array[String] = []
	var picked_hidden := true
	var dropped_inside := true
	var picks := 0
	var steps := 0
	var delivered_before := fl.delivered
	while fl.delivered - delivered_before < 2 and steps < 3600:
		var was_carrying := fl.carrying
		var was_delivered := fl.delivered
		fl.update(1.0 / 30.0, null)
		steps += 1
		var touch := _forklift_touches(fl, obstacles)
		if touch != "" and hits.size() < 5:
			hits.append("%.1f s: %s" % [steps / 30.0, touch])
		var pallet := _pallet_box(fl)
		if fl.carrying and not was_carrying:
			picks += 1
			# La tarima aparece adentro del cuarto frío (detrás de la cortina), donde no se ve.
			picked_hidden = picked_hidden and pallet.end.x <= PlantLineView.COLD_X + 1.2 + 0.001
		if fl.delivered > was_delivered:
			# Y desaparece ya adentro del furgón (detrás de la boca oscura).
			dropped_inside = dropped_inside and pallet.position.x >= PlantSite.TRUCK_DOCK.x - 2.2 - 0.001
	check(fl.delivered - delivered_before == 2 and picks == 2, "en %.0f s de juego, saca dos tarimas (una de cada cuarto frío) y las sube al camión" % (steps / 30.0))
	check(hits.is_empty(), "el montacargas, las horquillas y la tarima no atraviesan el cuarto frío, las paredes, la oficina ni el camión (solo pasan por la cortina y por la boca del furgón) %s" % [hits])
	check(picked_hidden and dropped_inside, "la tarima aparece detrás de la cortina del cuarto frío y desaparece ya adentro del camión")
	# Sin el camión en el muelle, lo espera en el portón con la tarima (no la deja en el aire).
	fl.truck_ready = false
	var waited := fl.delivered
	for i in 1500:
		fl.update(1.0 / 30.0, null)
		if _forklift_touches(fl, obstacles) != "" and hits.size() < 5:
			hits.append("esperando el camión")
	check(fl.delivered == waited and fl.carrying and fl.position.distance_to(Forklift.TURN_SPOT) < 0.01 and fl.lift() < 0.1,
		"sin el camión en el muelle, espera en el portón con la tarima")
	# Si el camión se va mientras entra, sale en reversa con la tarima.
	fl.truck_ready = true
	var entering := false
	for i in 300:
		fl.update(1.0 / 30.0, null)
		if fl.position.x > Forklift.TURN_SPOT.x + 0.3:
			entering = true
			break
	fl.truck_ready = false
	for i in 200:
		fl.update(1.0 / 30.0, null)
	check(entering and fl.carrying and fl.delivered == waited and fl.position.distance_to(Forklift.TURN_SPOT) < 0.01 and fl.lift() < 0.1,
		"si el camión se va mientras entra, sale en reversa con la tarima y lo vuelve a esperar")
	# Sin cajas para subir, no trabaja.
	var idle := Forklift.new()
	site.add_child(idle)
	idle.work = false
	idle.truck_ready = true
	for i in 600:
		idle.update(1.0 / 30.0, null)
	check(idle.position.distance_to(Forklift.TURN_SPOT) < 0.01 and not idle.carrying, "sin cajas para subir, el montacargas espera en su sitio")
	# Revisión ronda 2: frena antes de que la tarima, al girar, alcance al jugador (su ancho, 0,35 m), y quieto su cuerpo
	# choca (andando no: frena antes de tocar al jugador).
	check(Forklift.CLEARANCE >= Forklift.SWEEP_RADIUS + 0.35, "frena con el jugador a %.1f m: más que lo que barre la tarima al girar (%.2f m) más el ancho del jugador" % [Forklift.CLEARANCE, Forklift.SWEEP_RADIUS])
	# Revisión ronda 3: lo que barre se mide en el modelo (las horquillas y la tarima), no solo en las constantes.
	var sweep := 0.0
	var to_local := idle.global_transform.affine_inverse()
	var reach: Array = [[idle._carriage.global_transform, (idle._carriage.get_node("Forks") as MeshInstance3D).get_aabb()],
		[idle._load.global_transform, (idle._load.get_node("Boxes") as MeshInstance3D).get_aabb()]]
	for part: Array in reach:
		var box: AABB = part[1]
		for c in 8:
			var corner: Vector3 = to_local * ((part[0] as Transform3D) * box.get_endpoint(c))
			sweep = maxf(sweep, Vector2(corner.x, corner.z).length())
	check(sweep > 1.0 and Forklift.SWEEP_RADIUS >= sweep - 0.02 and Forklift.CLEARANCE >= sweep + 0.35,
		"lo que barre la tarima, medido en el modelo (%.2f m), cabe en SWEEP_RADIUS y CLEARANCE deja el ancho del jugador" % sweep)
	check(idle.blocks_player(), "quieto (esperando trabajo), el montacargas choca: el jugador no lo atraviesa")
	# Si el jugador se le cruza adelante, espera.
	idle.work = true
	var blocker := Node3D.new()
	site.add_child(blocker)
	blocker.global_position = Vector3(0, -50, 0)
	var moving_dir := Vector3.ZERO
	var before := idle.position
	for i in 200:
		before = idle.position
		idle.update(1.0 / 30.0, blocker)
		if idle.position.distance_to(before) > 0.01:
			moving_dir = (idle.position - before).normalized()
			break
	blocker.global_position = idle.global_position + moving_dir * 1.2
	before = idle.position
	for i in 30:
		idle.update(1.0 / 30.0, blocker)
	check(moving_dir != Vector3.ZERO and idle.position.distance_to(before) < 0.001 and idle.blocks_player(),
		"si el jugador se le cruza, el montacargas espera (y quieto, choca)")
	blocker.global_position = Vector3(0, -50, 0)
	for i in 30:
		idle.update(1.0 / 30.0, blocker)
	check(idle.position.distance_to(before) > 0.2 and not idle.blocks_player(), "y sigue cuando el jugador se quita (andando, no choca)")
	# Revisión ronda 3: andando también espera al jugador que tiene al lado o detrás (lo toca), no solo adelante.
	var side := idle.to_global(Vector3(Forklift.BODY_SIZE.x * 0.5 + 0.25, 0.0, Forklift.BODY_CENTER.z))
	blocker.global_position = side
	before = idle.position
	for i in 30:
		idle.update(1.0 / 30.0, blocker)
	check(idle.touches(blocker) and idle.position.distance_to(before) < 0.001, "andando, si el jugador lo toca por el costado, el montacargas espera")
	check(not idle.blocks_player(), "y con el jugador tocándolo, quieto no se prende el choque (antes lo sacaba de golpe o lo trababa)")
	blocker.global_position = Vector3(0, -50, 0)
	idle.work = false
	for i in 900:
		idle.update(1.0 / 30.0, blocker)
	check(idle.blocks_player(), "quieto y sin nadie tocándolo, choca")
	# El choque es una caja de verdad en la capa del mundo: un punto en medio del cuerpo la toca (no basta una bandera).
	await get_tree().physics_frame
	await get_tree().physics_frame
	var query := PhysicsPointQueryParameters3D.new()
	query.position = idle.to_global(Forklift.BODY_CENTER)
	query.collision_mask = PlantLineView.LAYER_WORLD
	var body_hits := idle.get_world_3d().direct_space_state.intersect_point(query)
	check(body_hits.any(func(h: Dictionary) -> bool: return h.collider and (h.collider as Node).get_parent() == idle),
		"el cuerpo del montacargas choca de verdad en la capa del mundo")
	var shape := (idle._body_shape.shape as BoxShape3D)
	check(shape and shape.size.is_equal_approx(Forklift.BODY_SIZE) and Forklift.BODY_SIZE.x > 0.9 and Forklift.BODY_SIZE.z > 1.5,
		"y del tamaño del cuerpo (%s)" % (shape.size if shape else Vector3.ZERO))
	blocker.global_position = idle.to_global(Forklift.BODY_CENTER + Vector3(0.2, -Forklift.BODY_CENTER.y, 0.0))
	idle.update(1.0 / 30.0, blocker)
	check(not idle.blocks_player(), "si el jugador quedó dentro de la caja, el choque se apaga hasta que salga")
	fl.queue_free()
	idle.queue_free()
	blocker.queue_free()
	# En la finca de verdad: con el surtidor y cajas en el cuarto frío, el montacargas sabe que hay trabajo, que el
	# camión está en el muelle (con las puertas abiertas) y qué líneas están abiertas.
	p.forklift = true
	p.lines[0].cold.append({"base": 30.0, "fresh": 100.0, "grade": 1})
	for i in 3:
		await get_tree().process_frame
	var open_model := site.truck.get_node("TruckModelOpen") as Node3D
	var closed_model := site.truck.get_node("TruckModel") as Node3D
	# Revisión ronda 2: el camión abierto tiene la boca oscura atrás (no la puerta blanca), de lado a lado de la puerta.
	var dark := 0
	var z_span := Vector2(INF, -INF)
	var open_mesh := (open_model as MeshInstance3D).mesh
	for si in open_mesh.get_surface_count():
		var arrays := open_mesh.surface_get_arrays(si)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		for vi in verts.size():
			var v := verts[vi]
			if v.x > 2.195 and v.x < 2.225 and v.y > 0.75 and v.y < 2.7 and vi < colors.size() and colors[vi].get_luminance() < 0.2:
				dark += 1
				z_span = Vector2(minf(z_span.x, v.z), maxf(z_span.y, v.z))
	check(dark >= 8 and z_span.y - z_span.x >= 1.8, "el camión abierto tiene la boca oscura del furgón atrás, de lado a lado (%d vértices)" % dark)
	check(site.forklift.visible and site.forklift.work and site.forklift.truck_ready and site.forklift.lines_open[0]
		and not site.forklift.lines_open[1] and open_model.visible and not closed_model.visible,
		"con el surtidor y cajas, el montacargas trabaja; el camión espera en el muelle con las puertas abiertas")
	# Cuando el camión se va, cierra las puertas y el montacargas deja de subirle tarimas.
	p.truck_state = Plant.Truck.AWAY
	p.truck_timer = p.truck_trip_seconds() * 0.5
	for i in 3:
		await get_tree().process_frame
	check(not site.forklift.truck_ready and closed_model.visible and not open_model.visible, "el camión de viaje: puertas cerradas y el montacargas no le sube nada")
	# Revisión ronda 3: llegando (todavía andando, a menos de un metro del muelle) sigue con las puertas cerradas.
	p.truck_timer = PlantSite.TRUCK_DRIVE * 0.04
	for i in 3:
		await get_tree().process_frame
	var arriving := site.truck.position.distance_to(PlantSite.TRUCK_DOCK)
	check(arriving > 0.0 and arriving < 1.0 and closed_model.visible and not open_model.visible,
		"llegando al muelle (a %.2f m, andando) las puertas siguen cerradas" % arriving)
	p.truck_state = Plant.Truck.PARKED
	p.truck_timer = 0.0
	for i in 3:
		await get_tree().process_frame
	check(site.truck.position.distance_to(PlantSite.TRUCK_DOCK) < 0.01 and open_model.visible and not closed_model.visible,
		"ya quieto en el muelle, abre las puertas")
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()


## Lo que el montacargas no puede atravesar: [nombre, caja en el mundo, boca por donde sí pueden pasar las horquillas y
## la tarima (o una caja vacía), hacia dónde tienen que mirar para pasar].
func _forklift_obstacles(site: PlantSite) -> Array:
	var out := []
	for li in 2:
		var model := site.line_views[li].cold_spot.get_node("Model") as MeshInstance3D
		var box := model.global_transform * model.get_aabb()
		var z := PlantSite.LINE_POS[li].z
		var opening := AABB(Vector3(box.position.x, 0.0, z - 0.55), Vector3(box.size.x, 1.9, 1.1))
		out.append(["el cuarto frío %d" % (li + 1), box, opening, Vector3.LEFT])
	var truck_box := AABB()
	var first := true
	for node_name in ["TruckModel", "TruckModelOpen"]:
		var mi := site.truck.get_node(node_name) as MeshInstance3D
		var tb := mi.global_transform * mi.get_aabb()
		truck_box = tb if first else truck_box.merge(tb)
		first = false
	var door := AABB(Vector3(truck_box.position.x, 0.74, PlantSite.TRUCK_DOCK.z - 0.95), Vector3(truck_box.size.x, 1.94, 1.9))
	out.append(["el camión", truck_box, door, Vector3.RIGHT])
	var x := FincaBuilder.SHED_MAX.x - FincaBuilder.WALL * 0.5
	out.append(["la pared de atrás del portón", AABB(Vector3(x, 0, FincaBuilder.SHED_MIN.z), Vector3(FincaBuilder.WALL, 6, FincaBuilder.DOCK_GAP.x - FincaBuilder.SHED_MIN.z)), AABB(), Vector3.ZERO])
	out.append(["la pared de adelante del portón", AABB(Vector3(x, 0, FincaBuilder.DOCK_GAP.y), Vector3(FincaBuilder.WALL, 6, FincaBuilder.SHED_MAX.z - FincaBuilder.DOCK_GAP.y)), AABB(), Vector3.ZERO])
	var office := site.office.get_node("Model") as MeshInstance3D
	out.append(["la oficina", office.global_transform * office.get_aabb(), AABB(), Vector3.ZERO])
	return out


## "" si ninguna pieza del montacargas toca nada; si no, qué tocó. Las horquillas y la tarima pueden entrar por la
## cortina del cuarto frío o por la boca del camión, de frente y sin salirse de ellas.
func _forklift_touches(fl: Forklift, obstacles: Array) -> String:
	for piece: Array in fl.collision_boxes():
		var xf: Transform3D = piece[1]
		var local: AABB = piece[2]
		for ob: Array in obstacles:
			var box: AABB = ob[1]
			if not _obb_touches_box(xf, local, box):
				continue
			var opening: AABB = ob[2]
			var through: Vector3 = ob[3]
			if piece[0] != "body" and through != Vector3.ZERO and absf(wrapf(fl.rotation.y - Forklift.facing(through), -PI, PI)) < 0.01:
				var world := xf * local
				if world.position.z >= opening.position.z - 0.001 and world.end.z <= opening.end.z + 0.001 \
						and world.position.y >= opening.position.y - 0.001 and world.end.y <= opening.end.y + 0.001:
					continue
			return "%s toca %s (en %.2f, %.2f)" % [piece[0], ob[0], fl.position.x, fl.position.z]
	return ""


## ¿Se tocan una caja girada solo en y (xf, local) y una caja del mundo alineada con los ejes? Ejes separadores en el
## piso (x, z) y las alturas aparte.
static func _obb_touches_box(xf: Transform3D, local: AABB, box: AABB) -> bool:
	var world := xf * local
	if world.position.y >= box.end.y or world.end.y <= box.position.y:
		return false
	var center3 := xf * local.get_center()
	var c := Vector2(center3.x, center3.z) - Vector2(box.get_center().x, box.get_center().z)
	var u := Vector2(xf.basis.x.x, xf.basis.x.z).normalized()
	var v := Vector2(xf.basis.z.x, xf.basis.z.z).normalized()
	var hx := local.size.x * 0.5
	var hz := local.size.z * 0.5
	var ax := box.size.x * 0.5
	var az := box.size.z * 0.5
	for axis: Vector2 in [Vector2(1, 0), Vector2(0, 1), u, v]:
		var r1 := hx * absf(u.dot(axis)) + hz * absf(v.dot(axis))
		var r2 := ax * absf(axis.x) + az * absf(axis.y)
		if absf(c.dot(axis)) >= r1 + r2:
			return false
	return true


func _pallet_box(fl: Forklift) -> AABB:
	var mi := fl._load.get_node("Boxes") as MeshInstance3D
	return mi.global_transform * mi.get_aabb()


## Paso 4: "Cómo jugar" explica el segundo acto (la finca, la empresa y el final con los socios), en los dos idiomas y
## con las teclas que tenga el jugador.
func _test_how_to_play() -> void:
	print("-- Fase 16: Cómo jugar con el segundo acto")
	var keys := ["HOWTO_FINCA", "HOWTO_COMPANY", "HOWTO_FINAL"]
	check(keys.all(func(k: String) -> bool: return HowToPlay.SECTIONS.has(k)), "Cómo jugar tiene la finca, la empresa y el final")
	var bad: Array[String] = []
	for loc in ["es", "en"]:
		TranslationServer.set_locale(loc)
		for k: String in keys:
			var title := tr(k + "_TITLE")
			var text := Settings.key_text(tr(k), true)
			if title == k + "_TITLE" or text == k or text.contains("{") or text.length() < 200:
				bad.append("%s %s" % [loc, k])
	TranslationServer.set_locale("es")
	check(bad.is_empty(), "sus textos están en español e inglés, con las teclas puestas %s" % [bad])
	# Revisión ronda 1: en la demo no se ofrece la finca, así que "Cómo jugar" no habla del segundo acto.
	var full := HowToPlay.sections()
	GameState.demo_override = true
	var demo := HowToPlay.sections()
	GameState.demo_override = false
	check(keys.all(func(k: String) -> bool: return full.has(k) and not demo.has(k)) and demo.has("HOWTO_GOALS") and demo.size() == full.size() - 3,
		"en la demo, Cómo jugar no muestra la finca, la empresa ni el final (en el juego completo, sí)")
	# Y el final dice que la empresa se puede vender desde el complejo, sin esperar al final.
	TranslationServer.set_locale("en")
	var final_en := tr("HOWTO_FINAL")
	TranslationServer.set_locale("es")
	check(tr("HOWTO_FINAL").contains("complejo") and final_en.contains("complex"), "Cómo jugar dice que la empresa se vende desde el complejo industrial")


## Revisión ronda 1: el kit de pruebas del segundo acto (docs/PRUEBAS_JUGADORES.md, sección 8) usa el modo moderador
## con la finca y sin las dos casillas: el jugador llega como al final del primer acto, con la plata de llegada y la
## remesa de la pescadería (no con todo comprado y plata infinita).
func _test_moderator_arrival() -> void:
	print("-- Fase 16: el kit de pruebas del segundo acto")
	GameState.game_active = false
	GameState.new_game()
	var finca := Moderator.PLACES.find(["finca", "plant"])
	Moderator.apply(finca, 1, 0, 3.0, false, false)
	var p := GameState.plant
	check(GameState.is_plant() and p.stage == 1 and p.open_lines() == 1 and is_equal_approx(GameState.money, Moderator.ARRIVAL_MONEY)
		and not GameState.can_afford(Moderator.ARRIVAL_MONEY + 1.0),
		"sin las dos casillas, llega a la finca con la primera línea y $%d (la plata no es infinita)" % roundi(Moderator.ARRIVAL_MONEY))
	check(is_equal_approx(GameState.total_remittance(), Moderator.ARRIVAL_REMITTANCE) and GameState.owns_local(Moderator.ARRIVAL_SHOP),
		"y la pescadería del barrio le manda $%d de remesa cada noche (se puede vender desde la oficina)" % roundi(Moderator.ARRIVAL_REMITTANCE))
	var kit := FileAccess.get_file_as_string("res://docs/PRUEBAS_JUGADORES.md")
	check(kit.contains("desmarquen") and kit.contains("Dinero infinito") and kit.contains("$450"), "el kit dice que se desmarquen las dos casillas y con cuánta plata llega")
	GameState.new_game()
