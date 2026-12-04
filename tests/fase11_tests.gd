extends Node
## Pruebas automáticas de la Fase 11 (arte "barrio alegre low-poly"). No cambian la jugabilidad:
## revisan la base de arte (paleta, materiales, escala, texto 3D, letras de la interfaz, sombras).

const ZONES: Array[String] = ["barrio", "plaza", "giron", "floridablanca", "noruega"]
const INTERIORS: Array[String] = ["res://world/renovation/local_esperanza.tscn",
	"res://world/renovation/local_plaza.tscn", "res://world/renovation/casa_esperanza.tscn"]

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	_test_palette()
	_test_gameplay_colors_kept()
	_test_materials()
	_test_scale_constants()
	await _test_interiors_scale()
	await _test_door_passable()
	await _test_text_3d()
	await _test_ui_fonts()
	_test_quality_settings()
	await _test_credits_fonts()
	await _test_barrio_kit()
	await _test_fish_models()
	await _test_people()
	await _test_zone_kits()
	await _test_abandoned_local()
	_test_furniture_details()
	await _test_zone_light()
	await _test_interior_light()
	await _test_depth()
	await _test_focus_outline()
	_test_fp_hands_tools()
	await _test_fp_hands_player()
	_test_customer_moods()
	await _test_mood_poses()
	await _test_ambience_barrio()
	await _test_ambience_noruega()
	await _test_ambience_local()
	await _test_final_ui()
	await _test_ui_review_fixes()
	_test_upscaling()
	GameState.day_running = false
	get_tree().paused = false


# --- Paleta ----------------------------------------------------------------------

func _test_palette() -> void:
	print("-- Fase 11: paleta de arte")
	var data := Palette.data()
	check(data != null and data.ids.size() == 36 and data.colors.size() == 36 and data.names.size() == 36
		and data.groups.size() == 36, "la paleta tiene 36 colores con nombre y grupo")
	var unique := {}
	for id in data.ids:
		unique[id] = true
	check(unique.size() == 36, "los ids de la paleta no se repiten")
	check(Palette.color("ocre").to_html(false) == "e8b65a" and Palette.color("azul_noche").to_html(false) == "12212f",
		"los colores salen del archivo de datos (ocre y azul noche)")
	var groups := {}
	for g in data.groups:
		groups[g] = int(groups.get(g, 0)) + 1
	check(groups.get("fachadas") == 10 and groups.get("carpinteria") == 5 and groups.get("suelos") == 8
		and groups.get("noruega") == 5 and groups.get("interfaz") == 8, "los 5 grupos tienen 10, 5, 8, 5 y 8 colores")
	check(FileAccess.file_exists("res://docs/arte/informe_colores.md"), "existe el informe de colores")
	# Los bloques de las calles e interiores (fachadas, pisos, puestos) usan colores de la paleta.
	var off: Array[String] = []
	var scenes: Array[String] = []
	for zone in ZONES:
		scenes.append("res://world/zones/%s.tscn" % zone)
	scenes.append_array(INTERIORS)
	scenes.append_array(["res://world/fish_cart.tscn", "res://world/wholesaler.tscn"])
	var rx := RegEx.create_from_string("(?m)^color = Color\\(([0-9.e-]+), ([0-9.e-]+), ([0-9.e-]+), ([0-9.e-]+)\\)")
	for path in scenes:
		var text := FileAccess.get_file_as_string(path)
		# Los objetos de la renovación (sucio o dañado) son estados del juego: se quedan.
		var reno_ids := _script_ids(text, ["reno_object.gd", "reno_paint_panel.gd"])
		for section in text.split("\n["):
			if _uses_script(section, reno_ids):
				continue
			for m in rx.search_all(section):
				var c := Color(float(m.get_string(1)), float(m.get_string(2)), float(m.get_string(3)))
				if not _in_palette(c):
					off.append("%s %s" % [path.get_file(), c.to_html(false)])
	check(off.is_empty(), "los bloques de las escenas usan colores de la paleta %s" % [off.slice(0, 6)])


func _script_ids(text: String, files: Array[String]) -> Array[String]:
	var ids: Array[String] = []
	var rx := RegEx.create_from_string("\\[ext_resource [^\\]]*path=\"([^\"]+)\"[^\\]]* id=\"([^\"]+)\"")
	for m in rx.search_all(text):
		for f in files:
			if m.get_string(1).ends_with(f):
				ids.append(m.get_string(2))
	return ids


func _uses_script(section: String, ids: Array[String]) -> bool:
	for id in ids:
		if section.contains('script = ExtResource("%s")' % id):
			return true
	return false


func _in_palette(c: Color) -> bool:
	for p in Palette.data().colors:
		if absf(p.r - c.r) < 0.003 and absf(p.g - c.g) < 0.003 and absf(p.b - c.b) < 0.003:
			return true
	return false


## Los colores de juego no se unificaron: cada especie, cada tipo de cliente y cada empleado
## sigue teniendo su propio color, y el pescado dañado se distingue del fresco.
func _test_gameplay_colors_kept() -> void:
	print("-- Fase 11: colores de juego sin unificar")
	var species := {}
	for s: FishSpecies in GameState.species:
		species[s.color.to_html()] = true
	check(species.size() == GameState.species.size(), "cada especie tiene su color (%d)" % species.size())
	var types := {}
	for t: CustomerType in GameState.customer_types:
		types[t.color.to_html() + t.hat_color.to_html() + str(t.hat)] = true
	check(types.size() == GameState.customer_types.size(), "cada tipo de cliente se viste distinto")
	var staff := {}
	for e: EmployeeData in GameState.employee_types:
		staff[e.color.to_html()] = true
	check(staff.size() == GameState.employee_types.size(), "cada empleado tiene su color")
	check(FishItem.SPOILED_COLOR != FishItem.FLESH_COLOR and FishItem.SPOILED_TINT.s > 0.2,
		"el pescado dañado tiene su propio color")
	check(BuildMode.GHOST_OK.g > BuildMode.GHOST_OK.r and BuildMode.GHOST_BAD.r > BuildMode.GHOST_BAD.g,
		"construir: verde = cabe y rojo = no cabe")


# --- Materiales -------------------------------------------------------------------

func _test_materials() -> void:
	print("-- Fase 11: materiales base")
	var expect := {
		ArtMaterials.Kind.MATTE: [0.85, 0.0], ArtMaterials.Kind.VARNISH: [0.45, 0.0],
		ArtMaterials.Kind.GLASS: [0.1, 0.0], ArtMaterials.Kind.STEEL: [0.35, 0.6],
	}
	var ok := true
	for kind: int in expect:
		var m := ArtMaterials.base(kind)
		ok = ok and m != null and is_equal_approx(m.roughness, expect[kind][0]) and is_equal_approx(m.metallic, expect[kind][1])
	check(ok, "mate 0,85, barniz 0,45, vidrio 0,1 y acero 0,35 con metal 0,6")
	check(ArtMaterials.base(ArtMaterials.Kind.GLASS).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA,
		"el vidrio es transparente")
	check(ArtMaterials.ice() != null and ArtMaterials.water() != null and ArtMaterials.ice() != ArtMaterials.water(),
		"hielo y agua tienen material propio")
	# Sombras: cada persona (una sola malla con esqueleto) proyecta la sombra de una cápsula sencilla.
	var person := CharacterBody3D.new()
	add_child(person)
	NpcVisuals.build(person, Color.WHITE, CustomerType.Hat.NONE, Color.WHITE)
	var casters := person.find_children("*", "MeshInstance3D", true, false).filter(func(m: MeshInstance3D) -> bool:
		return m.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	check(casters.size() == 1 and (casters[0] as MeshInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,
		"cada persona proyecta una sola sombra simple")
	person.free()
	check(ArtMaterials.colored(Color.RED) == ArtMaterials.colored(Color.RED)
		and ArtMaterials.colored(Color.RED) != ArtMaterials.colored(Color.RED, ArtMaterials.Kind.STEEL),
		"un material por color y tipo, compartido")
	check(ArtMaterials.vertex(ArtMaterials.Kind.MATTE).vertex_color_use_as_albedo
		and ArtMaterials.vertex(ArtMaterials.Kind.MATTE).vertex_color_is_srgb, "lo unido usa el color de los vértices (sRGB)")
	# MeshBuilder: una parte por material usado
	var mb := MeshBuilder.new()
	mb.add_box(Vector3.ONE, Vector3.ZERO, Color.WHITE)
	mb.add_box(Vector3.ONE, Vector3(2, 0, 0), Color.GRAY, Vector3.ZERO, ArtMaterials.Kind.STEEL)
	var mesh := mb.commit()
	check(mesh.get_surface_count() == 2 and mesh.surface_get_material(0) == ArtMaterials.vertex(ArtMaterials.Kind.MATTE)
		and mesh.surface_get_material(1) == ArtMaterials.vertex(ArtMaterials.Kind.STEEL),
		"MeshBuilder hace una parte por material (mate y acero)")
	var single := MeshBuilder.new()
	single.add_box(Vector3.ONE, Vector3.ZERO, Color.WHITE)
	check(single.commit().get_surface_count() == 1, "si todo es mate, sigue siendo una sola llamada de dibujo")
	var ice := (load("res://props/ice_block.tscn") as PackedScene).instantiate()
	var ice_mesh := (ice.get_node("Mesh") as MeshInstance3D).mesh
	check(ice_mesh.surface_get_material(0) == ArtMaterials.ice(), "el bloque de hielo usa el material de hielo")
	ice.free()


# --- Escala -------------------------------------------------------------------------

func _test_scale_constants() -> void:
	print("-- Fase 11: tabla de escala")
	check(ArtScale.DOOR_HEIGHT == 2.1 and ArtScale.DOOR_WIDTH == 0.9 and ArtScale.DOUBLE_DOOR_WIDTH == 1.6
		and ArtScale.CEILING == 3.0 and ArtScale.EYE_HEIGHT == 1.6, "puertas 2,1 x 0,9 (doble 1,6), techo 3,0 y ojos 1,6")
	var door := GameState.get_furniture("door")
	var wall := GameState.get_furniture("wall")
	check(is_equal_approx(door.height, wall.height) and is_equal_approx(wall.height, ArtScale.CEILING),
		"la puerta y la pared que se compran miden lo mismo que el techo")


func _block(site: Node, path: String) -> GreyboxBlock:
	return site.get_node_or_null(path) as GreyboxBlock


func _open_interior(path: String) -> RenovationSite:
	GameState.game_active = false
	GameState.new_game()
	var site: RenovationSite = load(path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	return site


func _test_interiors_scale() -> void:
	print("-- Fase 11: techos y puertas de los interiores")
	for path in INTERIORS:
		var site := await _open_interior(path)
		var room := path.get_file().get_basename()
		var ceiling := _block(site, "Room/Ceiling")
		var door := _block(site, "Room/Door")
		var lintel := _block(site, "Room/Lintel")
		check(ceiling != null and is_equal_approx(ceiling.position.y, ArtScale.CEILING), "%s: techo a 3,0 m" % room)
		check(door != null and is_equal_approx(door.size.y, ArtScale.DOOR_HEIGHT)
			and (is_equal_approx(door.size.x, ArtScale.DOOR_WIDTH) or is_equal_approx(door.size.x, ArtScale.DOUBLE_DOOR_WIDTH)),
			"%s: puerta de 2,1 m de alto y 0,9 o 1,6 de ancho" % room)
		check(lintel != null and is_equal_approx(lintel.position.y, ArtScale.DOOR_HEIGHT)
			and is_equal_approx(lintel.position.y + lintel.size.y, ArtScale.CEILING), "%s: el dintel va de la puerta al techo" % room)
		# Ninguna pared ni objeto pasa del techo, y las lámparas quedan debajo.
		var above: Array[String] = []
		for node in site.find_children("*", "Node3D", true, false):
			var n := node as Node3D
			if n is GreyboxBlock and n.name != "Ceiling":
				var b := n as GreyboxBlock
				if b.global_position.y + b.size.y > ArtScale.CEILING + 0.01:
					above.append(String(n.name))
			elif n is RenoObject:
				var r := n as RenoObject
				if r.global_position.y + r.size.y * 0.5 > ArtScale.CEILING + 0.01:
					above.append(String(n.name))
			elif n is OmniLight3D and n.global_position.y >= ArtScale.CEILING:
				above.append(String(n.name))
		check(above.is_empty(), "%s: nada atraviesa el techo %s" % [room, above])
		# La cámara de tercera persona no se sale por el techo, mire a donde mire.
		var player := site.player
		player.set_third_person(true)
		var highest := 0.0
		for spot: Vector3 in [Vector3(0, 0.15, 0), Vector3(2.5, 0.15, -1.5), Vector3(-2.5, 0.15, 1.5)]:
			player.global_position = spot
			for pitch in [-75.0, -45.0, 0.0, 30.0]:
				player.head.rotation = Vector3(deg_to_rad(pitch), 0, 0)
				for i in 4:
					await get_tree().physics_frame
				highest = maxf(highest, player.tp_camera.global_position.y)
		check(highest < ArtScale.CEILING - 0.15, "%s: la cámara de tercera persona queda bajo el techo (%.2f m)" % [room, highest])
		player.set_third_person(false)
		# Los clientes de la pescadería entran por el hueco de la puerta.
		var local := site.local
		var entrance := Vector2(local.entrance.x, local.entrance.y)
		check(door != null and absf(entrance.x - door.position.x) + 0.3 <= door.size.x * 0.5,
			"%s: los clientes entran y salen por el hueco de la puerta" % room)
		site.queue_free()
		await get_tree().process_frame


## El jugador cabe por la puerta que se compra (hueco de 0,9 m), y el marco choca.
func _test_door_passable() -> void:
	print("-- Fase 11: se pasa por las puertas")
	var site := await _open_interior("res://world/renovation/casa_esperanza.tscn")
	var door_data := GameState.get_furniture("door")
	var door := PlacedFurniture.create(door_data, Vector2(0.0, 0.0), 0)
	site.add_child(door)
	await get_tree().physics_frame
	var player := site.player
	player.global_position = Vector3(0.0, 0.15, 1.2)
	player.rotation = Vector3.ZERO
	player.set_physics_process(false)
	for i in 120:
		player.velocity = Vector3(0, -1.0, -2.0)
		player.move_and_slide()
		await get_tree().physics_frame
	check(player.global_position.z < -0.8, "el jugador pasa por la puerta (llegó a z=%.2f)" % player.global_position.z)
	# Por el marco no se pasa: el jugador se queda frente al poste.
	player.global_position = Vector3(-0.52, 0.15, 1.2)
	for i in 120:
		player.velocity = Vector3(0, -1.0, -2.0)
		player.move_and_slide()
		await get_tree().physics_frame
	check(player.global_position.z > -0.3 or absf(player.global_position.x) < 0.45,
		"el marco de la puerta choca (no se atraviesa)")
	player.set_physics_process(true)
	# El hueco mide lo de la tabla de escala.
	var jamb := FurnitureVisual.door_jamb(door_data.footprint(0).x)
	check(is_equal_approx(door_data.footprint(0).x - jamb * 2.0, ArtScale.DOOR_WIDTH), "el hueco de la puerta mide 0,9 m")
	site.queue_free()
	await get_tree().process_frame


# --- Texto en 3D ------------------------------------------------------------------------

func _cap_ok(label: Label3D) -> bool:
	var cap := ArtText.cap_height_of(label)
	for c in ArtText.CAP_HEIGHT:
		if absf(cap - c) < 0.002:
			return true
	return false


func _test_text_3d() -> void:
	print("-- Fase 11: tamaños del texto 3D")
	var bad: Array[String] = []
	var count := 0
	for zone in ZONES:
		GameState.game_active = false
		GameState.new_game()
		GameState.zone_id = zone
		var site: WorkSite = load(GameState.get_zone(zone).scene_path).instantiate()
		site.change_scene_on_zone_change = false
		site.autosave = false
		add_child(site)
		await get_tree().process_frame
		site.spawner.auto_spawn = false
		site.spawner.spawn_passerby(true, "habitual")
		await get_tree().process_frame
		for node in site.find_children("*", "Label3D", true, false):
			var label := node as Label3D
			count += 1
			var size_id := ArtText.SIZE_NAMES.find(str(label.get_meta(ArtText.META_SIZE, "")))
			if size_id < 0 or not _cap_ok(label) or label.font_size != ArtText.FONT_SIZES[size_id]:
				bad.append("%s/%s" % [zone, site.get_path_to(label)])
		site.queue_free()
		await get_tree().process_frame
	for path in INTERIORS:
		var site := await _open_interior(path)
		for node in site.find_children("*", "Label3D", true, false):
			count += 1
			if not node.has_meta(ArtText.META_SIZE) or not _cap_ok(node as Label3D):
				bad.append("%s/%s" % [path.get_file(), site.get_path_to(node)])
		site.queue_free()
		await get_tree().process_frame
	check(count > 40 and bad.is_empty(), "los %d textos 3D usan uno de los tamaños %s" % [count, bad])
	var sign := Label3D.new()
	ArtText.apply(sign, ArtText.Size.SIGN)
	var bubble := Label3D.new()
	ArtText.apply(bubble, ArtText.Size.BUBBLE)
	check(absf(ArtText.cap_height_of(sign) - 0.30) < 0.001 and absf(ArtText.cap_height_of(bubble) - ArtText.CAP_HEIGHT[ArtText.Size.BUBBLE]) < 0.001,
		"letrero de 30 cm y globo de %d cm (alto de las mayúsculas)" % roundi(ArtText.CAP_HEIGHT[ArtText.Size.BUBBLE] * 100))
	var base := (sign.font as FontVariation).base_font as FontFile
	check(base.generate_mipmaps and not base.multichannel_signed_distance_field and sign.outline_size > 0
		and sign.font_size >= 128, "las letras 3D son grandes, con mipmaps (sin manchas de MSDF) y con contorno")
	sign.free()
	bubble.free()


# --- Letras de la interfaz ----------------------------------------------------------------

## Revisa todos los textos de un menú: Baloo 2 o Nunito y nada por debajo de 20.
func _scan_ui(root: Node, where: String, small: Array[String], wrong_font: Array[String]) -> void:
	for node in root.find_children("*", "Control", true, false):
		var c := node as Control
		if not (c is Label or c is Button or c is RichTextLabel or c is LineEdit):
			continue
		var size := c.get_theme_font_size("normal_font_size" if c is RichTextLabel else "font_size")
		if size < UIStyle.SIZE_DETAIL:
			small.append("%s:%s=%d" % [where, c.name, size])
		var f := c.get_theme_font("normal_font" if c is RichTextLabel else "font")
		var base: Font = (f as FontVariation).base_font if f is FontVariation else f
		var path := base.resource_path if base else ""
		if not (path.contains("Nunito") or path.contains("Baloo")):
			wrong_font.append("%s:%s" % [where, c.name])


func _test_ui_fonts() -> void:
	print("-- Fase 11: letras de la interfaz")
	var scale: Array[int] = [48, 34, 26, 22, 20]
	check(UIStyle.SIZES == scale, "escala de 5 tamaños: 48, 34, 26, 22 y 20")
	var small: Array[String] = []
	var wrong_font: Array[String] = []
	var menu: Control = (load("res://ui/main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	await get_tree().process_frame
	_scan_ui(menu, "menú", small, wrong_font)
	menu.queue_free()
	await get_tree().process_frame
	GameState.game_active = false
	GameState.new_game()
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	_scan_ui(site.hud, "HUD", small, wrong_font)
	for key: String in site.menus:
		_scan_ui(site.menus[key], key, small, wrong_font)
	var pause := site.get_node_or_null("PauseMenu")
	if pause:
		_scan_ui(pause, "pausa", small, wrong_font)
	site.queue_free()
	await get_tree().process_frame
	for script_path in ["res://ui/credits_page.gd", "res://ui/how_to_play.gd", "res://ui/goals_page.gd",
			"res://ui/ledger_page.gd", "res://ui/controls_panel.gd", "res://ui/options_menu.gd"]:
		var page: Control = (load(script_path) as GDScript).new()
		add_child(page)
		await get_tree().process_frame
		_scan_ui(page, script_path.get_file(), small, wrong_font)
		page.queue_free()
		await get_tree().process_frame
	check(small.is_empty(), "nada por debajo de 20 en la interfaz %s" % [small.slice(0, 8)])
	check(wrong_font.is_empty(), "toda la interfaz usa Baloo 2 o Nunito %s" % [wrong_font.slice(0, 8)])


# --- Sombras y bordes por calidad ------------------------------------------------------------

func _test_quality_settings() -> void:
	print("-- Fase 11: sombras y bordes por calidad")
	check(Settings.MSAA_BY_QUALITY[Settings.Quality.LOW] == Viewport.MSAA_DISABLED
		and Settings.MSAA_BY_QUALITY[Settings.Quality.MEDIUM] == Viewport.MSAA_2X, "Baja sin MSAA (FXAA); MSAA 2x desde Media")
	check(Settings.SHADOW_ATLAS_BY_QUALITY[Settings.Quality.MEDIUM] > 2048
		and Settings.SHADOW_DISTANCE_BY_QUALITY[Settings.Quality.MEDIUM] < 60.0
		and Settings.SOFT_SHADOWS_BY_QUALITY[Settings.Quality.MEDIUM] != RenderingServer.SHADOW_QUALITY_HARD,
		"Media: sombras con más resolución, bordes suaves y menos distancia que antes")
	check(Settings.SHADOW_ATLAS_BY_QUALITY[Settings.Quality.LOW] == 1024
		and Settings.SOFT_SHADOWS_BY_QUALITY[Settings.Quality.LOW] == RenderingServer.SHADOW_QUALITY_HARD,
		"Baja sigue liviana (sombra pequeña y dura)")
	var sun := DirectionalLight3D.new()
	sun.add_to_group("sun")
	add_child(sun)
	var before := int(Settings.get_value("quality"))
	Settings.values["quality"] = Settings.Quality.MEDIUM
	Settings.apply_world_quality()
	# Desde la Fase 12 (G3, D-230) Media usa 2 cortes (antes 4): el primero, de 9 m, deja nítidos el puesto y la fila.
	check(sun.directional_shadow_mode == DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS and sun.directional_shadow_blend_splits
		and is_equal_approx(sun.directional_shadow_max_distance, 45.0) and is_equal_approx(sun.directional_shadow_split_1, 0.2),
		"Media: 2 cortes de sombra a 45 m, el primero de 9 m (G3)")
	check(get_viewport().msaa_3d == Viewport.MSAA_2X, "Media: MSAA 2x en la vista")
	Settings.values["quality"] = Settings.Quality.LOW
	Settings.apply_world_quality()
	check(sun.directional_shadow_mode == DirectionalLight3D.SHADOW_ORTHOGONAL and get_viewport().msaa_3d == Viewport.MSAA_DISABLED,
		"Baja: un solo corte y sin MSAA")
	Settings.values["quality"] = before
	Settings.apply_world_quality()
	sun.queue_free()


# --- Créditos ------------------------------------------------------------------------------------

func _test_credits_fonts() -> void:
	print("-- Fase 11: créditos de las fuentes")
	var page: Control = (load("res://ui/credits_page.gd") as GDScript).new()
	add_child(page)
	await get_tree().process_frame
	var text := ""
	for node in page.find_children("*", "Label", true, false):
		text += (node as Label).text + "\n"
	check(text.contains("Baloo 2") and text.contains("Nunito") and text.contains("SIL Open Font License")
		and text.contains("Copyright 2019 The Baloo 2 Project Authors") and text.contains("Copyright 2014 The Nunito Project Authors"),
		"Créditos muestra las dos fuentes y el texto de su licencia OFL")
	page.queue_free()
	await get_tree().process_frame
	check(FileAccess.file_exists("res://docs/CREDITOS.md") and not FileAccess.file_exists("res://CREDITOS.md"),
		"los créditos están en docs/CREDITOS.md")
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	check(presets.contains("assets/fonts/*.txt"), "el juego exportado incluye el texto de las licencias de las fuentes")


# --- Paso 2: el barrio terminado ---------------------------------------------------------------

func _test_barrio_kit() -> void:
	print("-- Fase 11: barrio terminado (fachadas, calle, carretilla, camión)")
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	var kit := site.get_node_or_null("FacadeKit")
	check(kit != null and kit.get_child_count() > 0, "el barrio tiene el kit de fachadas")
	check(site.facade_counts.get("windows", 0) >= 20 and site.facade_counts.get("doors", 0) >= 20
		and site.facade_counts.get("signs", 0) >= 3 and site.facade_counts.get("awnings", 0) >= 3,
		"fachadas con ventanas, puertas, letreros pintados y toldos %s" % [site.facade_counts])
	# Cada piso tiene su fila de ventanas (los pisos se cuentan con el alto de la casa) y hay
	# balcones en los segundos y terceros pisos.
	check(site.facade_counts.get("upper_rows_missing", -1) == 0 and site.facade_counts.get("windows", 0) >= 70
		and site.facade_counts.get("balconies", 0) >= 6,
		"una fila de ventanas por piso y balcones arriba %s" % [site.facade_counts])
	var owners := site.find_children("ShopOwner*", "Label3D", true, false)
	check(owners.size() == site.facade_counts.get("signs", -1),
		"cada letrero pintado lleva debajo el nombre propio de la tienda")
	var names: Array[String] = []
	for shop_sign in site.find_children("ShopSign*", "Label3D", true, false):
		names.append((shop_sign as Label3D).text)
	var unique := {}
	for n in names:
		unique[n] = true
	check(names.size() >= 3 and unique.size() == names.size(), "ninguna tienda repite nombre en la zona %s" % [names])
	var props := site.get_node_or_null("StreetProps")
	check(props != null and site.prop_counts.get("poles", 0) >= 8 and site.prop_counts.get("motorbikes", 0) >= 3
		and site.prop_counts.get("plants", 0) >= 4, "postes, cables, motos y matas en la calle %s" % [site.prop_counts])
	# Nada de la calle queda en el carril de los clientes ni frente a la carretilla.
	var lane_min: float = site.spawner.sidewalk_z - 0.6
	var lane_max: float = site.spawner.sidewalk_z + 0.6
	var in_lane: Array[String] = []
	for shape in site.get_node("StreetPropsCollision").get_children():
		var p := (shape as Node3D).global_position
		if p.z > lane_min and p.z < lane_max:
			in_lane.append(str(p))
	check(in_lane.is_empty(), "ningún objeto de la calle estorba el carril de los clientes %s" % [in_lane])
	# Las puertas viejas ya no se dibujan pero siguen chocando.
	var door := site.get_node("Buildings/DoorN0") as GreyboxBlock
	check(door.get_mesh_instance() == null and door.get_child_count() >= 1, "las puertas del kit conservan su choque")
	# Carretilla y camión nuevos con el mismo choque.
	check(site.cart.get_node_or_null("VehicleCart/Model") != null and site.cart.get_node_or_null("TrayModel") != null,
		"la carretilla nueva se dibuja con su modelo")
	var tray := site.cart.get_node("Tray") as GreyboxBlock
	check(tray.get_mesh_instance() == null and is_equal_approx(tray.position.y + tray.size.y, 0.85),
		"la bandeja de la carretilla sigue a la misma altura (puntos de interacción iguales)")
	var truck := site.get_node("Wholesaler")
	var truck_shape := (truck.get_node("Collision") as CollisionShape3D).shape as BoxShape3D
	check(truck.get_node_or_null("TruckModel") != null and truck_shape.size == Vector3(5.6, 2.6, 2.0),
		"el camión nuevo del mayorista conserva su choque")
	# Luz del barrio: mañana dorada, mediodía neutro; nubes; noche fuera de la jornada.
	var cycle := site.day_cycle
	check(cycle.look != null and cycle.clouds != null, "el barrio tiene su ambiente y nubes")
	GameState.day_running = false
	GameState.time_minutes = 6.3 * 60.0
	cycle._update_sun()
	var morning := cycle.sun.light_color
	GameState.time_minutes = 11.0 * 60.0
	cycle._update_sun()
	var noon := cycle.sun.light_color
	check(morning.b < noon.b - 0.1, "el sol de la mañana es más dorado que el del mediodía")
	GameState.time_minutes = 20.0 * 60.0
	cycle._update_sun()
	check(cycle.sun.light_energy < 0.3, "a las 20:00 (fuera de la jornada) es de noche")
	GameState.time_minutes = 10.0 * 60.0
	cycle._update_sun()
	var env := site.get_node("WorldEnvironment") as WorldEnvironment
	check(env.environment.fog_enabled and env.environment.tonemap_mode == cycle.look.tonemap_mode,
		"neblina de distancia y tono del ambiente del barrio")
	site.queue_free()
	await get_tree().process_frame


func _test_fish_models() -> void:
	print("-- Fase 11: pescados nuevos")
	var sizes := {}
	for s: FishSpecies in GameState.species:
		var mb := MeshBuilder.new()
		FishVisual.build_whole(mb, s, false)
		var mesh := mb.commit()
		var aabb := mesh.get_aabb()
		sizes[s.id] = aabb.size
		check(aabb.size.x > s.length_m * 0.9 and aabb.size.x < s.length_m * 1.35, "%s mide su largo real (%.2f m)" % [s.id, aabb.size.x])
	check(sizes["cachama"].y / sizes["cachama"].x > sizes["bagre"].y / sizes["bagre"].x + 0.15,
		"la cachama es alta y redonda; el bagre, largo y bajo")
	var bagre := MeshBuilder.new()
	FishVisual.build_whole(bagre, GameState.get_species("bagre"), false)
	var mojarra := MeshBuilder.new()
	FishVisual.build_whole(mojarra, GameState.get_species("mojarra"), false)
	check(bagre.commit().get_aabb().size.z > mojarra.commit().get_aabb().size.z, "el bagre tiene bigotes a los lados")
	var fish := FishItem.create(GameState.get_species("salmon"), 2.0, 100.0)
	add_child(fish)
	await get_tree().process_frame
	var mi := fish.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	check(mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and float(fish._body_material.get_shader_parameter("roughness")) < 0.4,
		"el pescado brilla (piel mojada) y no proyecta sombra")
	# Acostado de lado (como en el hielo de una pesquería): desde arriba se ve la silueta.
	check(is_equal_approx(fish._visual_root.rotation.x, -PI * 0.5), "el pescado entero se acuesta de lado")
	# En el piso (o en la tabla) el dibujo descansa sobre la forma de choque, no flota.
	var bottom := fish._visual_root.position.y - fish._visual_bottom
	check(absf(bottom + fish.species.length_m * 0.2) < 0.001, "suelto, el pescado se apoya donde se apoya su choque")
	fish.add_step(FishOrder.Step.STEAKS)
	await get_tree().process_frame
	check(is_zero_approx(fish._visual_root.rotation.x) and float(fish._body_material.get_shader_parameter("metallic")) == 0.0,
		"las postas van acostadas con el corte hacia arriba y la carne no brilla como metal")
	fish.add_step(FishOrder.Step.FILLET)
	await get_tree().process_frame
	check(fish.find_children("*", "MeshInstance3D", true, false).size() >= 1, "el filete se dibuja con vetas")
	fish.queue_free()
	# En la carretilla y en las vitrinas, los pescados se acuestan sobre el hielo (ni flotan ni se
	# hunden), y al sacarlos vuelven a apoyarse en su choque.
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	GameState.money = 2000.0
	var off: Array[String] = []
	for s: FishSpecies in GameState.get_zone_species():
		site.cart.buy_fish(s)
	for f: FishItem in site.cart.get_fish():
		var index := site.cart._slots.find(f)
		if index >= FishCart.SLOT_X.size() * FishCart.SLOT_Z.size():
			continue
		var lift := 0.025 if index % FishCart.SLOT_X.size() == 1 else 0.0
		var low := f.position.y + f._visual_root.position.y - f._visual_bottom
		if absf(low - FishCart.ICE_TOP_Y - lift) > 0.002:
			off.append("%s %.3f" % [f.species.id, low])
	check(not site.cart.get_fish().is_empty() and off.is_empty(), "los pescados se acuestan sobre el hielo de la carretilla %s" % [off])
	var grabbed: FishItem = site.cart.get_fish()[0]
	site.player.interactor.grab(grabbed)
	check(grabbed.rest_height < 0.0, "al sacarlo de la carretilla vuelve a apoyarse en su choque")
	site.queue_free()
	await get_tree().process_frame


# --- Paso 3: personas, zonas, local abandonado y muebles ------------------------------------------

func _test_people() -> void:
	print("-- Fase 11: personas con esqueleto")
	# El aspecto de las personas sale de su propio azar: no cambia el azar del juego (dónde y
	# cuándo llega la gente sigue igual, D-150).
	seed(4242)
	var expected := randi()
	seed(4242)
	NpcVisuals.Look.random("habitual")
	NpcVisuals.Look.random("turista")
	check(randi() == expected, "el aspecto de las personas no gasta el azar del juego")
	var heights: Array[float] = []
	var bad: Array[String] = []
	var styles := ["habitual", "restaurantero", "turista", "regateador", "exigente", "boda", "influencer",
		"asistente", "aseador", "inspector", "domiciliario", "ladron"]
	for i in 24:
		var body := CharacterBody3D.new()
		add_child(body)
		NpcVisuals.build(body, Color.WHITE, CustomerType.Hat.CAP, Color.BLACK, null, styles[i % styles.size()])
		var model := body.get_node_or_null("Model") as Node3D
		var skel := body.get_node_or_null("Model/Skeleton") as Skeleton3D
		var meshes := body.find_children("*", "MeshInstance3D", true, false).filter(func(m: MeshInstance3D) -> bool:
			return m.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY)
		var shape := (body.get_child(0) as CollisionShape3D).shape as CapsuleShape3D
		if model == null or skel == null or skel.get_bone_count() != NpcVisuals.BONE_NAMES.size() or meshes.size() != 1 \
				or (meshes[0] as MeshInstance3D).skin == null or shape == null or not is_equal_approx(shape.radius, 0.3) \
				or not is_equal_approx(shape.height, 1.7):
			bad.append(styles[i % styles.size()])
		else:
			heights.append(NpcVisuals.BASE_HEIGHT * model.scale.y)
			var top: float = model.get_meta(&"top", 0.0)
			if float(body.get_meta(NpcVisuals.META_BUBBLE_Y)) < top:
				bad.append("%s globo" % styles[i % styles.size()])
		body.free()
	heights.sort()
	check(bad.is_empty(), "cada persona es una malla con esqueleto, la cápsula de choque no cambia y el globo va encima %s" % [bad])
	check(not heights.is_empty() and heights[0] >= 1.55 and heights[-1] <= 1.85 and heights[-1] - heights[0] > 0.1,
		"las personas miden entre 1,55 y 1,85 m (%.2f a %.2f)" % [heights[0] if heights.size() > 0 else 0.0, heights[-1] if heights.size() > 0 else 0.0])
	var looks := {}
	for st in ["turista", "restaurantero", "domiciliario"]:
		looks[st] = NpcVisuals.Look.random(st).extras
	check("backpack" in looks["turista"] and "chef_jacket" in looks["restaurantero"] and "helmet" in looks["domiciliario"],
		"cada tipo de persona tiene sus cosas (morral del turista, chaqueta de chef, casco del domiciliario)")


func _test_zone_kits() -> void:
	print("-- Fase 11: kits de las zonas")
	var expect := {
		"plaza": {"roofs": 2, "trusses": 8, "stalls": 20, "crates": 60, "windows": 8},
		"giron": {"roofs": 20, "windows": 50, "balconies": 50, "doors": 20, "towers": 2},
		"floridablanca": {"towers": 10, "windows": 70, "balconies": 1, "shops": 3},
		"noruega": {"houses": 10, "roofs": 10, "windows": 50, "doors": 10, "planks": 100},
	}
	for zone: String in expect:
		GameState.game_active = false
		GameState.new_game()
		GameState.zone_id = zone
		var site: WorkSite = load(GameState.get_zone(zone).scene_path).instantiate()
		site.change_scene_on_zone_change = false
		site.autosave = false
		add_child(site)
		await get_tree().process_frame
		site.spawner.auto_spawn = false
		var short: Array[String] = []
		for key: String in expect[zone]:
			if int(site.zone_kit_counts.get(key, 0)) < int(expect[zone][key]):
				short.append("%s %d" % [key, int(site.zone_kit_counts.get(key, 0))])
		check(short.is_empty(), "%s tiene su kit propio %s %s" % [zone, site.zone_kit_counts, short])
		# Los bloques que el kit dibuja de nuevo conservan su choque.
		var detached := 0
		var without_collision := 0
		for node in site.find_children("*", "StaticBody3D", true, false):
			var b := node as GreyboxBlock
			if b and b.get_mesh_instance() == null:
				detached += 1
				if b.find_children("*", "CollisionShape3D", false, false).is_empty():
					without_collision += 1
		check(detached > 0 and without_collision == 0, "%s: los %d bloques dibujados de nuevo conservan su choque" % [zone, detached])
		# Puesto propio del mayorista, apoyado en sus parales y con el mismo choque de la escena.
		var stall := site.get_node_or_null("Wholesaler") as Node3D
		var fresh := (load(GameState.get_zone(zone).scene_path) as PackedScene).instantiate()
		var shape_now := (stall.get_node("Collision") as CollisionShape3D).shape as BoxShape3D
		var shape_scene := (fresh.get_node("Wholesaler/Collision") as CollisionShape3D).shape as BoxShape3D
		check(stall.get_node_or_null("StallModel") != null and int(stall.get_meta(&"stall_posts", 0)) >= 2
			and shape_now.size == shape_scene.size,
			"%s: el puesto del mayorista tiene su dibujo, se apoya en parales y conserva el choque" % zone)
		check(site.get_node_or_null("ToolShop/StallModel") != null, "%s: la ferretería tiene su puesto" % zone)
		fresh.free()
		site.queue_free()
		await get_tree().process_frame


func _test_abandoned_local() -> void:
	print("-- Fase 11: local abandonado")
	var site := await _open_interior("res://world/renovation/local_esperanza.tscn")
	var shaped := 0
	for o in site.objects:
		if o.task in ["dirt", "crack", "trash"] and o._mesh and not o._mesh.mesh is BoxMesh:
			shaped += 1
	check(shaped >= 30, "manchas, grietas y basura tienen forma propia (%d)" % shaped)
	var broken := 0
	for o in site.objects:
		if o.task in ["tile", "window"] and o._mesh and not o._mesh.mesh is BoxMesh:
			broken += 1
	check(broken >= 10, "las baldosas y los vidrios rotos se ven rotos (%d)" % broken)
	# Las caras de arriba de las baldosas rotas se ven desde arriba (Godot dibuja las caras en el
	# sentido del reloj; al revés quedaban invisibles y solo se veía el fondo oscuro).
	var hidden_faces := 0
	var up_faces := 0
	for o in site.objects:
		if o.task != "tile" or o._mesh == null or o._mesh.mesh is BoxMesh:
			continue
		var mesh := o._mesh.mesh as ArrayMesh
		for surface in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(surface)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			for t in range(0, indices.size(), 3):
				var a := verts[indices[t]]
				if normals[indices[t]].y < 0.9:
					continue
				up_faces += 1
				var cross := (verts[indices[t + 1]] - a).cross(verts[indices[t + 2]] - a)
				if cross.y > 0.0:
					hidden_faces += 1
	check(up_faces > 0 and hidden_faces == 0, "los pedazos de las baldosas rotas se ven desde arriba (%d de %d caras al revés)" % [hidden_faces, up_faces])
	# Al arreglarlos quedan lisos (baldosa o vidrio nuevo).
	var fixed_ok := true
	for o in site.objects:
		if o.task in ["tile", "window"]:
			o.apply_done()
			fixed_ok = fixed_ok and o._mesh.mesh is BoxMesh
	check(fixed_ok, "al cambiar la baldosa o el vidrio quedan lisos")
	var cobwebs := site.get_node_or_null("Cobwebs") as MeshInstance3D
	check(cobwebs != null and cobwebs.visible, "hay telarañas mientras el local está sucio")
	for o in site.objects:
		if o.task == "dirt":
			o.apply_done()
	site._update_cobwebs()
	check(not cobwebs.visible, "al limpiar toda la suciedad se van las telarañas")
	site.queue_free()
	await get_tree().process_frame


func _test_furniture_details() -> void:
	print("-- Fase 11: muebles propios")
	var parts := func(id: String) -> int:
		var v := FurnitureVisual.build(GameState.get_furniture(id))
		var n := int(v.get_meta(&"parts", v.get_child_count()))
		var meshes := v.get_child_count()
		v.free()
		return n if meshes <= n else -1
	check(parts.call("bookshelf") > 30, "la biblioteca tiene repisas y libros")
	check(parts.call("dining_table") >= 25, "la mesa del comedor tiene patas y cuatro sillas")
	check(parts.call("fridge") >= 20, "la nevera de la tienda tiene repisas con productos y puerta de vidrio")
	check(parts.call("stove") >= 12, "la estufa tiene fogones, horno y perillas")
	# Los muebles de muchas piezas se dibujan con una malla por material (no una por pieza).
	var shelf := FurnitureVisual.build(GameState.get_furniture("bookshelf"))
	check(shelf.get_child_count() <= 8, "la biblioteca se une en pocas mallas (%d)" % shelf.get_child_count())
	shelf.free()
	# Con rotación 0 el frente (horno, puertas, manijas, tablas) mira a +Z: sobresale más adelante
	# que atrás (la espalda queda casi plana contra la pared).
	var wrong: Array[String] = []
	for id in ["stove", "fridge", "home_fridge", "cold_room", "freezer", "sink", "kitchen_counter", "register"]:
		var f := GameState.get_furniture(id)
		if f == null:
			continue
		var v := FurnitureVisual.build(f)
		var box := AABB()
		var first := true
		for mi in v.find_children("*", "MeshInstance3D", true, false):
			var b := (mi as MeshInstance3D).transform * (mi as MeshInstance3D).get_aabb()
			box = b if first else box.merge(b)
			first = false
		var half := f.footprint(0).y * 0.5
		var front := box.end.z - half
		var back := -half - box.position.z
		if not (front > back + 0.004):
			wrong.append("%s adelante %.3f, atrás %.3f" % [id, front, back])
		v.free()
	check(wrong.is_empty(), "los muebles miran hacia el cuarto con rotación 0 %s" % [wrong])


# --- Paso 4: luz y ambiente ---------------------------------------------------------------------

func _test_zone_light() -> void:
	print("-- Fase 11: luz de cada zona")
	var noon := {}
	var ambient := {}
	for zone in ZONES:
		var look_path := "res://art/looks/%s.tres" % zone
		var look := load(look_path) as ZoneLook
		check(look != null, "%s tiene su ambiente (%s)" % [zone, look_path])
		if look:
			noon[zone] = look.sun_color_at(11.0)
			ambient[zone] = look.ambient_color
	check(noon["noruega"].b - noon["noruega"].r > noon["barrio"].b - noon["barrio"].r
		and ambient["noruega"].b - ambient["noruega"].r >= ambient["barrio"].b - ambient["barrio"].r,
		"la luz de Noruega es más fría que la de Bucaramanga")
	# Cada escena usa su ambiente; SSIL solo en Alta y Ultra.
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "giron"
	var site: WorkSite = load(GameState.get_zone("giron").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	var env := (site.get_node("WorldEnvironment") as WorldEnvironment).environment
	check(site.day_cycle.look != null and site.day_cycle.clouds != null and env.tonemap_mode == Environment.TONE_MAPPER_AGX,
		"Girón tiene ambiente, nubes y tono AgX")
	var saved := int(Settings.get_value("quality"))
	Settings.set_value("quality", Settings.Quality.MEDIUM)
	Settings.apply_all()
	var medium_ok := env.ssao_enabled and not env.ssil_enabled
	Settings.set_value("quality", Settings.Quality.HIGH)
	Settings.apply_all()
	var high_ok := env.ssao_enabled and env.ssil_enabled
	Settings.set_value("quality", Settings.Quality.LOW)
	Settings.apply_all()
	var low_ok := not env.ssao_enabled and not env.ssil_enabled and not env.glow_enabled
	Settings.set_value("quality", saved)
	Settings.apply_all()
	check(medium_ok and high_ok and low_ok, "oclusión desde Media, luz rebotada (SSIL) en Alta y nada caro en Baja")
	site.queue_free()
	await get_tree().process_frame


func _test_interior_light() -> void:
	print("-- Fase 11: luz de los interiores")
	var site := await _open_interior("res://world/renovation/local_esperanza.tscn")
	var env := (site.get_node("WorldEnvironment") as WorldEnvironment).environment
	check(env.background_color.get_luminance() > 0.5 and env.tonemap_mode == Environment.TONE_MAPPER_AGX,
		"detrás de las ventanas hay luz de día (no fondo negro)")
	var ceiling := site.get_node_or_null("Room/Ceiling") as Node3D
	var bulbs := site.find_child("LampBulbs", true, false) as Node3D
	check(bulbs != null and site.find_child("LampFixtures", true, false) != null,
		"las lámparas tienen pantalla y bombillo")
	# Las lámparas van dentro del techo: en el modo construir se esconden con él.
	check(ceiling != null and bulbs != null and ceiling.is_ancestor_of(bulbs), "las lámparas se esconden con el techo")
	# El vidrio roto del local abandonado sigue oscuro (con sus grietas); al cambiarlo, brilla.
	var broken: RenoObject = null
	var broken_glowing := 0
	for node in site.find_children("Window*", "", true, false):
		if node is RenoObject and not (node as RenoObject).done:
			broken = node as RenoObject
			broken_glowing += 1 if broken._material.emission_enabled else 0
	check(broken != null and broken_glowing == 0, "el vidrio roto no brilla como vidrio limpio")
	if broken:
		broken.apply_done()
	check(broken != null and broken._material.emission_enabled, "al cambiar el vidrio, brilla con la luz del día")
	check(not site.find_children("Daylight", "OmniLight3D", true, false).is_empty(), "entra luz de día por las ventanas")
	var probe := site.get_node_or_null("RoomReflections") as ReflectionProbe
	var saved := int(Settings.get_value("quality"))
	Settings.set_value("quality", Settings.Quality.LOW)
	Settings.apply_all()
	var hidden_low := probe != null and not probe.visible
	Settings.set_value("quality", Settings.Quality.MEDIUM)
	Settings.apply_all()
	check(hidden_low and probe.visible, "la sonda de reflejos va desde Media (en Baja no)")
	Settings.set_value("quality", saved)
	Settings.apply_all()
	site.queue_free()
	await get_tree().process_frame
	# Al abrir un interior ya tiene la oclusión y la luz rebotada de la calidad elegida (sin
	# volver a aplicar las opciones).
	Settings.set_value("quality", Settings.Quality.HIGH)
	var high := await _open_interior("res://world/renovation/local_esperanza.tscn")
	var high_env := (high.get_node("WorldEnvironment") as WorldEnvironment).environment
	check(high_env.ssao_enabled and high_env.ssil_enabled, "al abrir un interior en Alta ya tiene oclusión y luz rebotada")
	high.queue_free()
	await get_tree().process_frame
	Settings.set_value("quality", saved)
	Settings.apply_all()


# --- Paso 5: profundidad ------------------------------------------------------------------------

func _test_depth() -> void:
	print("-- Fase 11: profundidad (cerros, montañas, marcas del piso y niveles de detalle)")
	for zone in ZONES:
		GameState.game_active = false
		GameState.new_game()
		GameState.zone_id = zone
		var site: WorkSite = load(GameState.get_zone(zone).scene_path).instantiate()
		site.change_scene_on_zone_change = false
		site.autosave = false
		add_child(site)
		await get_tree().process_frame
		site.spawner.auto_spawn = false
		var far := site.get_node_or_null("Backdrop/Far") as MeshInstance3D
		var counts := site.backdrop_counts
		var city_ok := zone == "noruega" or int(counts.get("silhouettes", 0)) > 10
		check(far != null and far.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and int(counts.get("hills", 0)) > 10
			and city_ok and int(counts.get("marks", 0)) >= 1, "%s tiene cerros o montañas, siluetas y marcas en el piso %s" % [zone, counts])
		# Los cerros usan el material de bruma (sin luz ni neblina propia) y el ciclo del día lo tiñe.
		var haze := far.material_override as ShaderMaterial if far else null
		var sky := site.day_cycle._sky
		var sky_color: Color = sky.sky_horizon_color.lerp(sky.sky_top_color, DayCycle.BACKDROP_SKY_MIX) if sky \
			else site.day_cycle.world_environment.environment.fog_light_color
		check(haze != null and haze.shader.resource_path.ends_with("cerros.gdshader")
			and Color(haze.get_shader_parameter("haze_color")).is_equal_approx(sky_color),
			"%s: los cerros se aclaran con la distancia hacia el color del cielo detrás de las crestas" % zone)
		# De noche los cerros quedan como siluetas oscuras (el material no recibe la luz de la luna).
		if haze:
			site.day_cycle._set_night(true)
			var night_light := float(haze.get_shader_parameter("light"))
			site.day_cycle._set_night(false)
			check(night_light <= 0.12 and float(haze.get_shader_parameter("light")) == 1.0,
				"%s: de noche los cerros no brillan (%.2f)" % [zone, night_light])
		# Sin niveles de detalle generales (D-156): nada grande se desvanece; solo el empedrado de Girón
		# y las tablas del muelle tienen distancia (y cosas chicas como los pájaros).
		var faded := []
		for node in site.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			var small := mi.mesh != null and mi.mesh.get_aabb().size.length() < 2.0
			if mi.visibility_range_end > 0.0 and not small and not (String(mi.name).begins_with("Cobbles") or String(mi.name).begins_with("Planks")):
				faded.append(mi.name)
		check(faded.is_empty(), "%s: nada grande se desvanece con la distancia salvo empedrado y tablas %s" % [zone, faded.slice(0, 4)])
		if zone == "noruega":
			check(site.get_node_or_null("Backdrop/FarWater") != null, "noruega: el agua del fiordo llega hasta la otra orilla")
			var mountains := 0
			for node in site.find_children("DecorFlat_*", "MeshInstance3D", true, false):
				mountains += 1 if (node as MeshInstance3D).visibility_range_end == 0.0 else 0
			check(mountains > 0, "noruega: las montañas del muelle no se desvanecen")
		if zone == "barrio":
			# Los pasos de cebra quedan en los huecos del eje (los trazos están cada 8 m desde x=-36).
			check(int(counts.get("marks", 0)) >= 6, "barrio: pasos de cebra y tapas de alcantarilla %s" % counts)
		if zone in ["floridablanca", "giron"]:
			var min_palms := 2 if zone == "floridablanca" else 1
			check(int(site.decor_counts.get("palms", 0)) >= min_palms, "%s tiene palmas entre los árboles %s" % [zone, site.decor_counts])
		site.queue_free()
		await get_tree().process_frame


# --- Paso 6: animación y partículas ------------------------------------------------------------

## Persona de prueba que dice su ánimo (para ver los gestos del animador).
class MoodBody extends CharacterBody3D:
	var mood: StringName = &""

	func get_mood() -> StringName:
		return mood


func _test_focus_outline() -> void:
	print("-- Fase 11: contorno de lo que se mira")
	var board := CuttingBoard.create_standalone()
	add_child(board)
	var fish := FishItem.create(GameState.species[0], 1.0, 100.0)
	board.add_child(fish)
	var outline := FocusOutline.new()
	outline.set_target(board)
	var mesh := board.find_children("*", "MeshInstance3D", false, false)[0] as MeshInstance3D
	var mat := mesh.get_active_material(0) as BaseMaterial3D
	var pass2 := mat.next_pass as ShaderMaterial if mat else null
	check(mat != null and mat.stencil_mode == BaseMaterial3D.STENCIL_MODE_CUSTOM and pass2 != null
		and pass2.shader.resource_path.ends_with("contorno.gdshader"), "lo que se mira lleva contorno")
	check(pass2 != null and Color(pass2.get_shader_parameter("outline_color")).is_equal_approx(Palette.color("dorado_moneda")),
		"el contorno es dorado moneda (de la paleta)")
	var fish_outlined := false
	for m in fish.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		for i in (mi.mesh.get_surface_count() if mi.mesh else 0):
			var fm := mi.get_active_material(i) as BaseMaterial3D
			fish_outlined = fish_outlined or (fm != null and fm.stencil_mode != BaseMaterial3D.STENCIL_MODE_DISABLED)
	check(not fish_outlined, "lo de adentro que se usa por separado (el pescado en la tabla) no lleva el contorno")
	outline.set_target(null)
	# Cada vez que se mira se copia el material de ese momento (no queda una copia vieja guardada).
	outline.set_target(board)
	var again := mesh.get_active_material(0)
	check(again != mat, "al mirarlo otra vez el contorno sale del material de ese momento")
	outline.set_target(null)
	var back := mesh.get_active_material(0) as BaseMaterial3D
	check(back != null and back.stencil_mode == BaseMaterial3D.STENCIL_MODE_DISABLED and mesh.get_surface_override_material(0) == null,
		"al dejar de mirarlo vuelve su material de siempre")
	board.queue_free()
	await get_tree().process_frame


func _test_fp_hands_tools() -> void:
	print("-- Fase 11: manos de primera persona")
	check(FpHands.tool_for(null) == FpHands.Tool.NONE, "sin trabajo no hay herramienta")
	# Con los nombres de verdad de las tareas (LocalData.TASKS).
	var expected := {"trash": FpHands.Tool.SPONGE, "dirt": FpHands.Tool.SPONGE, "tile": FpHands.Tool.TROWEL,
		"crack": FpHands.Tool.TROWEL, "window": FpHands.Tool.TROWEL}
	var wrong := []
	for task: String in expected:
		check(task in LocalData.TASKS, "la tarea %s existe en el juego" % task)
		var obj := RenoObject.new()
		obj.task = task
		if FpHands.tool_for(obj) != expected[task]:
			wrong.append(task)
		obj.free()
	check(wrong.is_empty(), "la esponja limpia y la llana resana, cambia baldosas y pone vidrios %s" % [wrong])


func _test_fp_hands_player() -> void:
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	var hands := site.player.fp_camera.get_node_or_null("Hands") as FpHands
	check(hands != null, "el jugador tiene manos en la cámara de primera persona")
	for i in 3:
		await get_tree().process_frame
	check(hands != null and not hands.visible, "las manos no se ven si no se está trabajando")
	# Trabajar en la tabla de la carretilla: escamar saca el escamador.
	var fish := FishItem.create(GameState.species[0], 1.0, 100.0)
	site.add_child(fish)
	site.board.receive(fish)
	site.player.interactor.work_target = site.board
	hands._process(0.5)
	check(hands.visible and hands.tool == FpHands.tool_for(site.board) and hands.tool != FpHands.Tool.NONE,
		"al trabajar en la tabla salen las manos con la herramienta del paso (%d)" % hands.tool)
	site.queue_free()
	await get_tree().process_frame


func _test_customer_moods() -> void:
	print("-- Fase 11: ánimo de los clientes (solo dibujo)")
	# En la cabeza y el pecho, un ángulo X negativo mira abajo o se inclina adelante.
	var anim := NpcAnimator.new()
	anim._mood = &"impatient"
	anim._mood_time = 5.0
	anim._mood_pose(false)
	var watch_down := (anim._pose.get("Head", Vector3.ZERO) as Vector3).x < 0.0
	anim._pose.clear()
	anim._mood = &"inspect"
	anim._mood_pose(false)
	var inspect_down := (anim._pose.get("Head", Vector3.ZERO) as Vector3).x < 0.0
	anim.free()
	check(watch_down and inspect_down, "al mirar el reloj o la tabla la persona baja la cabeza (no mira al cielo)")
	var c := Customer.new()
	c.state = Customer.State.WAITING
	c.max_patience = 100.0
	c.patience = 90.0
	var calm := c.get_mood()
	c.patience = 20.0
	var impatient := c.get_mood()
	c.state = Customer.State.HAGGLING
	var haggle := c.get_mood()
	c.leave("CUSTOMER_HAPPY")
	var happy := c.get_mood()
	c.leave("CUSTOMER_GAVE_UP")
	var angry := c.get_mood()
	check(calm == &"" and impatient == &"impatient" and haggle == &"haggle" and happy == &"happy" and angry == &"angry",
		"el cliente está tranquilo, impaciente, regateando, contento o bravo según lo que pasa")
	c.free()


func _test_mood_poses() -> void:
	print("-- Fase 11: gestos de las personas")
	var body := MoodBody.new()
	add_child(body)
	NpcVisuals.build(body, Color.WHITE, CustomerType.Hat.NONE, Color.BLACK, null, "exigente")
	var animator := body.get_node("Animator") as NpcAnimator
	for i in 3:
		await get_tree().process_frame
	var calm := animator.get_angle("ForearmL")
	body.mood = &"impatient"
	for i in 3:
		await get_tree().process_frame
	var crossed := animator.get_angle("ForearmL")
	check(calm < 0.5 and crossed > 1.0, "impaciente cruza los brazos (antebrazo %.2f → %.2f)" % [calm, crossed])
	body.mood = &"happy"
	await get_tree().create_timer(1.0).timeout
	check(body.find_child("BagAttachment", true, false) != null, "al pagar se va con su bolsa en la mano")
	body.queue_free()
	await get_tree().process_frame


func _open_zone(zone: String) -> WorkSite:
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = zone
	var site: WorkSite = load(GameState.get_zone(zone).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	return site


static func _uses_shader(mi: MeshInstance3D, shader_file: String) -> bool:
	if mi == null or mi.mesh == null:
		return false
	var m: Material = mi.material_override if mi.material_override else mi.mesh.surface_get_material(0)
	return m is ShaderMaterial and (m as ShaderMaterial).shader.resource_path.get_file() == shader_file


func _test_ambience_barrio() -> void:
	print("-- Fase 11: ambiente del barrio (palomas, viento, flores, vapor del hielo, lluvia)")
	var site := await _open_zone("barrio")
	check(site.birds != null and site.birds.count >= 5, "hay palomas en el andén del barrio")
	# Al acercarse el jugador, las palomas vuelan.
	var bird: Dictionary = site.birds._birds[0]
	site.player.global_position = (bird.node as Node3D).global_position + Vector3(0.5, 0, 0)
	for i in 3:
		await get_tree().physics_frame
	site.birds._process(0.1)
	check(bird.state != Birds.State.GROUND, "las palomas salen volando cuando el jugador se acerca")
	var bird_at := (bird.node as Node3D).position
	check(absf((bird.target as Vector3).x - bird_at.x) < 0.5 and (bird.target as Vector3).y > bird_at.y + 1.5
		and absf((bird.away as Vector3).z - (bird.target as Vector3).z) < 1.5,
		"al espantarse suben en vertical y se van a lo largo de la calle (sin cruzar las fachadas)")
	check(_uses_shader(site.find_children("Foliage_*", "MeshInstance3D", true, false).front() as MeshInstance3D, "viento.gdshader"),
		"las copas de los guayacanes se mecen con el viento")
	check(_uses_shader(site.find_children("Awnings_*", "MeshInstance3D", true, false).front() as MeshInstance3D, "viento.gdshader"),
		"los toldos de lona se mecen con el viento")
	check(_uses_shader(site.cart.get_node_or_null("VehicleCart/Canvas") as MeshInstance3D, "viento.gdshader"),
		"la sombrilla de la carretilla se mece con el viento")
	check(not site.find_children("Petals*", "CPUParticles3D", true, false).is_empty(), "caen flores de los guayacanes")
	check(site.cart.get_node_or_null("IceVapor") != null and site.cart.get_node_or_null("IceDrips") != null,
		"el hielo de la carretilla echa vapor y gotea")
	GameState.weather = GameState.Weather.RAIN
	site.day_cycle.apply_weather()
	var wind := float(ArtMaterials.foliage().get_shader_parameter("strength"))
	check(site.day_cycle.rain_splash.emitting and wind > 0.06, "con lluvia salpica el piso y sopla más viento (%.3f)" % wind)
	GameState.weather = GameState.Weather.SUNNY
	site.day_cycle.apply_weather()
	site.queue_free()
	await get_tree().process_frame


func _test_ambience_noruega() -> void:
	print("-- Fase 11: ambiente de Noruega (olas, botes, gaviotas, humo)")
	var site := await _open_zone("noruega")
	check(_uses_shader(site.get_node_or_null("Waves") as MeshInstance3D, "agua_olas.gdshader"), "el agua del fiordo tiene olas")
	var water := site.get_node_or_null("Ground/Water") as GreyboxBlock
	check(water != null and water.get_mesh_instance() == null and not water.find_children("*", "CollisionShape3D", false, false).is_empty(),
		"la caja del agua ya no se dibuja pero conserva su choque")
	check(_uses_shader(site.get_node_or_null("DecorKit/Boats") as MeshInstance3D, "bote.gdshader"), "los botes flotan y se mecen")
	check(site.birds != null and site.birds._gull and site.birds.count >= 4, "hay gaviotas en el muelle")
	var smoke := site.find_children("Smoke*", "CPUParticles3D", true, false).size()
	check(smoke >= 3, "sale humo de las chimeneas (%d)" % smoke)
	site.queue_free()
	await get_tree().process_frame


func _test_ambience_local() -> void:
	print("-- Fase 11: ambiente del local abandonado (moscas y polvo)")
	var site := await _open_interior("res://world/renovation/local_esperanza.tscn")
	var flies := 0
	for o in site.objects:
		if o.task == "trash" and o.find_child("Flies", false, false) != null:
			flies += 1
	check(flies >= 1, "hay moscas sobre la basura (%d)" % flies)
	check(site.get_node_or_null("Cobwebs/Dust") != null, "flota polvo en el local sucio")
	var dirt: RenoObject = null
	for o in site.objects:
		if o.task == "dirt" and not o.done:
			dirt = o
			break
	if dirt:
		dirt.work(0.01)
	check(dirt != null and dirt._puffs != null and dirt._puffs.emitting, "al limpiar una mancha sale polvo")
	site.queue_free()
	await get_tree().process_frame


# --- Paso 8: rendimiento y opciones --------------------------------------------------------------

func _test_upscaling() -> void:
	print("-- Fase 11: escalado de la imagen (FSR)")
	check(Settings.scaling_mode(1.0, Settings.Upscaler.FSR2, "forward_plus") == Viewport.SCALING_3D_MODE_BILINEAR,
		"con la escala al 100 % no se agranda nada")
	check(Settings.scaling_mode(0.75, Settings.Upscaler.FSR2, "forward_plus") == Viewport.SCALING_3D_MODE_FSR2,
		"con escala menor y FSR 2 se usa FSR 2 (Forward+)")
	check(Settings.scaling_mode(0.75, Settings.Upscaler.FSR2, "gl_compatibility") == Viewport.SCALING_3D_MODE_BILINEAR,
		"el renderizador de respaldo usa el escalado básico")
	check(Settings.scaling_mode(0.75, Settings.Upscaler.FSR1, "mobile") == Viewport.SCALING_3D_MODE_FSR,
		"FSR 1 también sirve en Mobile")
	check(Settings.DEFAULTS.has("upscaler") and Settings.RANGES.has("upscaler") and Settings.UPSCALER_KEYS.size() == 3,
		"la opción de escalado tiene valor por defecto, límites y textos")


# --- Paso 7: interfaz final ---------------------------------------------------------------------

func _test_final_ui() -> void:
	print("-- Fase 11: interfaz final (HUD con íconos, aviso abajo al centro y menú principal)")
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	var hud: Node = site.hud
	var icons := 0
	for node in hud.find_children("*", "Control", true, false):
		if node is HudIcon:
			icons += 1
	check(icons >= 8, "el HUD lleva sus íconos dibujados (%d)" % icons)
	var prompt_anchor := (hud.get("_prompt_card") as Control).get_parent() as Control
	check(is_equal_approx(prompt_anchor.anchor_left, 0.5) and is_equal_approx(prompt_anchor.anchor_top, 1.0),
		"el aviso de lo que se mira va abajo al centro")
	var status := hud.get("_status_card") as Control
	var top_right := status.get_parent() as Control
	while top_right and not is_equal_approx(top_right.anchor_left, 1.0) and top_right != hud:
		top_right = top_right.get_parent() as Control
	check(top_right != null and is_equal_approx(top_right.anchor_left, 1.0) and is_zero_approx(top_right.anchor_top),
		"el estado (plata, día, hora, reputación) va en una tarjeta arriba a la derecha")
	site.queue_free()
	await get_tree().process_frame
	# Fondo del menú principal: la calle del barrio de verdad, con cámara y gente (en las pruebas el
	# menú usa un color: aquí se arma el fondo aparte).
	var backdrop := MenuBackdrop.new()
	add_child(backdrop)
	await get_tree().process_frame
	check(backdrop.camera != null and backdrop.get_node_or_null("FacadeKit") != null and backdrop.walkers.size() >= 5,
		"el fondo del menú es la calle del barrio, con gente caminando")
	backdrop.queue_free()
	await get_tree().process_frame
	var menu: Control = (load("res://ui/main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	await get_tree().process_frame
	var logos := 0
	for node in menu.find_children("*", "Control", true, false):
		if node is GameLogo:
			logos += 1
	check(logos == 1, "el menú principal tiene el logo dibujado")
	menu.queue_free()
	await get_tree().process_frame


# --- Revisión de los Pasos 7 y 8 ----------------------------------------------------------------

func _test_ui_review_fixes() -> void:
	print("-- Fase 11: aviso con teclas de verdad, tarjetas sin montarse y escalado")
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	var hud: Node = site.hud
	# Íconos en textura: la copia escala sus formas a los píxeles de destino (a 720p un ícono de 30
	# mide 20 píxeles; a 1440p, 40). Así salen completos con cualquier escala de interfaz.
	check(is_equal_approx(HudIcon.bake_scale(20, 30.0) * 30.0, 20.0) and is_equal_approx(HudIcon.bake_scale(40, 30.0) * 30.0, 40.0),
		"los íconos se dibujan completos en su textura con cualquier escala de interfaz")
	var interact := Settings.get_binding_text("interact", false)
	check(not (hud._key_parts(interact) as Array).is_empty(), "la tecla de usar sale como tecla (%s)" % interact)
	var not_keys := []
	for prefix: String in ["Vecina habitual", "Tabla de cortar", "Todavía falta", "Materiales", "(Sin limones para la ñapa"]:
		if not (hud._key_parts(prefix) as Array).is_empty():
			not_keys.append(prefix)
	check(not_keys.is_empty(), "los nombres y frases no salen como tecla %s" % [not_keys])
	var hold: Array = hud._key_parts(tr("TOKEN_HOLD"))
	check(hold.size() == 3 and hold[0] != "" and hold[2] == "mouse_left", "\"%s\": la palabra va como texto y el clic con el dibujo del ratón" % tr("TOKEN_HOLD"))
	var right: Array = hud._key_parts(tr("KEY_MOUSE_RIGHT"))
	check(right.size() == 3 and right[2] == "mouse_right", "el clic derecho sale con el dibujo del ratón")
	# Un aviso con un nombre de cliente y una tecla: una sola tecla dibujada.
	hud._on_prompt_changed("Vecina habitual: mojarra entera    " + interact + ": atender")
	await get_tree().process_frame
	var glyphs := 0
	for row in (hud._prompt_box as Node).get_children():
		for child in row.get_children():
			if child is PanelContainer:
				glyphs += 1
	check(glyphs == 1, "el aviso dibuja como tecla solo la tecla de verdad (%d)" % glyphs)
	# El primer día la guía está abajo a la izquierda: el aviso largo no se le monta encima.
	hud._on_prompt_changed("Vecina habitual: mojarra entera, sin escamas y en postas para el almuerzo de hoy    " + interact + ": atender")
	for i in 3:
		await get_tree().process_frame
	hud._place_cards()
	await get_tree().process_frame
	var prompt_rect: Rect2 = (hud._prompt_card as Control).get_global_rect()
	var stack := hud._bottom_left as Control
	var stack_rect := Rect2(stack.global_position, stack.get_combined_minimum_size())
	check(not prompt_rect.intersects(stack_rect), "el aviso de abajo no se monta sobre la guía del primer día")
	site.queue_free()
	await get_tree().process_frame
	# La opción de escalado se apaga si la escala 3D está al 100 %.
	var before := float(Settings.get_value("render_scale"))
	var options := OptionsMenu.new()
	add_child(options)
	await get_tree().process_frame
	var upscaler: OptionButton = null
	for node in options.find_children("*", "OptionButton", true, false):
		if (node as OptionButton).tooltip_text == "OPT_UPSCALER_HINT":
			upscaler = node
	Settings.set_value("render_scale", 1.0)
	var off_at_full := upscaler != null and upscaler.disabled
	Settings.set_value("render_scale", 0.75)
	var on_at_75 := upscaler != null and not upscaler.disabled
	Settings.set_value("render_scale", before)
	check(off_at_full and on_at_75, "\"Al bajar la escala, usar\" solo se puede elegir con la escala por debajo de 100 %")
	options.queue_free()
	await get_tree().process_frame

