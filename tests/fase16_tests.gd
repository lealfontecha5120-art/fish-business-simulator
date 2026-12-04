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


## Los modelos de Kenney convertidos están, se cargan y están en los créditos con su licencia.
func _test_kenney_assets() -> void:
	print("-- Fase 16: los modelos de Kenney de la planta")
	var pieces := ["conveyor-long-stripe-sides", "conveyor-stripe-sides", "cover-window", "cover-stripe-window", "cover-hopper",
		"cover-stripe-top", "cover-top", "scanner-high", "scanner-low", "robot-arm-a", "robot-arm-b", "box-small", "box-wide",
		"box-long", "hopper-round", "machine-window", "pipe-large-long", "lever-double"]
	var bad: Array[String] = []
	for piece: String in pieces:
		var mesh := load(PlantLineView.KENNEY % piece) as ArrayMesh
		if mesh == null or mesh.get_surface_count() == 0 or (mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] as PackedColorArray).is_empty():
			bad.append(piece)
	check(bad.is_empty(), "las %d piezas de Kenney de la planta se cargan, con su color en los vértices %s" % [pieces.size(), bad])
	var credits := FileAccess.get_file_as_string("res://docs/CREDITOS.md")
	check(credits.contains("Conveyor Kit") and credits.contains("Factory Kit"), "los créditos nombran el Conveyor Kit y el Factory Kit de Kenney")
	var license := FileAccess.get_file_as_string("res://assets/descargas/kenney/factory/License.txt")
	var readme := FileAccess.get_file_as_string("res://assets/descargas/kenney/conveyor/LEEME.md")
	check(license.contains("CC0") and readme.contains("CC0"), "los kits llevan su licencia (CC0) y de dónde se bajaron")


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
		# La tapa sube y baja (hasta 0,25 m) sobre el techo de la máquina; nunca se hunde adentro.
		if view.machine_lid.position.y < view._machine_top - 0.3 or name_label.position.y < view._machine_top + 0.3:
			lids.append("%s tapa %.2f techo %.2f letrero %.2f" % [view.data.id, view.machine_lid.position.y, view._machine_top, name_label.position.y])
		ids[vertices] = true
		if view._steam and view._steam.position.y < view._machine_top:
			lids.append(view.data.id + " vapor")
		if top > 3.2:
			lids.append("%s alta %.1f" % [view.data.id, top])
	check(small.is_empty(), "cada máquina tiene sus piezas de Kenney (más vértices que la gris: %d) %s" % [plain_vertices, small])
	check(ids.size() >= 6, "las máquinas son distintas entre sí (%d formas)" % ids.size())
	check(lids.is_empty(), "la tapa y el letrero van encima de cada máquina, el vapor sale de arriba y ninguna pasa de 3,2 m %s" % [lids])
	for i in 60:
		await get_tree().process_frame
	var sunk: Array[String] = []
	for view: PlantLineView in site.line_views:
		if view.machine_lid.position.y < view._machine_top - 0.3:
			sunk.append("%s %.2f < %.2f" % [view.data.id, view.machine_lid.position.y, view._machine_top])
	check(sunk.is_empty(), "con la planta andando, la tapa de cada máquina sube y baja sobre su techo (no se hunde) %s" % [sunk])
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


## Paso 2: las gaviotas del muelle y el montacargas del surtidor (solo con el surtidor contratado: va del cuarto frío
## al camión con la tarima cargada, anda con la velocidad del juego y espera si el jugador se le cruza).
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
	p.forklift = true
	site.player.global_position = Vector3(-5.0, 0.2, 3.0)
	var start := site.forklift.position
	var loaded := false
	var moved := 0.0
	var start_ms := Time.get_ticks_msec()
	# Unos segundos de juego (los cuadros sin pantalla son muy cortos): carga, sale y llega al camión.
	while Time.get_ticks_msec() - start_ms < 6000 and not (loaded and not site.forklift.carrying):
		await get_tree().process_frame
		loaded = loaded or site.forklift.carrying
		moved = maxf(moved, site.forklift.position.distance_to(start))
	check(site.forklift.visible and moved > 2.0, "con el surtidor, el montacargas anda por el patio (%.1f m)" % moved)
	check(loaded and not site.forklift.carrying and not (site.forklift.get_node("Load") as Node3D).visible,
		"carga la tarima en el cuarto frío y la deja junto al camión")
	# Si el jugador se le cruza adelante, espera.
	site.forklift._wait = 0.0
	var goal: Vector3 = Forklift.ROUTE[site.forklift._target][0]
	var dir := (goal - site.forklift.position)
	dir.y = 0.0
	if dir.length() > 0.1:
		site.player.global_position = site.forklift.global_position + dir.normalized() * 1.2 + Vector3(0, 0.2, 0)
		var before := site.forklift.position
		for i in 20:
			await get_tree().process_frame
		check(site.forklift.position.distance_to(before) < 0.05, "si el jugador se le cruza, el montacargas espera")
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()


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
