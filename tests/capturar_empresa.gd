extends Node
## Herramienta (Fase 14): la empresa grande en gris. Primero los lotes de las etapas con su portón y su precio y la
## ventana de comprar la nave; después la finca llena (las ocho líneas andando) por dentro de cada edificio, desde
## arriba, la oficina con la empresa, la libreta y el resumen de la noche con el día delegado.
## Uso (necesita pantalla o Xvfb): godot --path . --resolution 1280x720 res://tests/capturar_empresa.tscn -- <carpeta> [escala]

var site: PlantSite


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://empresa"
	var scale := float(args[1]) if args.size() > 1 else float(Settings.get_value("ui_scale"))
	DirAccess.make_dir_recursive_absolute(out)
	get_tree().root.content_scale_factor = scale
	# 1. Con el galpón solo: los lotes de las etapas, cada uno con su portón y su precio.
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	GameState.quick_test = true
	GameState.plant.open_line(1)
	GameState.money = 25000.0
	await _load_site()
	_look(Vector3(14.0, 15.0, 26.0), Vector3(-22.0, 0.0, -18.0))
	await _shot(out + "/01_lotes_de_las_etapas.png")
	_look(Vector3(-4.0, 1.7, -12.5), Vector3(0.0, 1.5, -19.0))
	await _shot(out + "/02_porton_de_la_nave.png")
	site.open_stage(2)
	for i in 10:
		await get_tree().process_frame
	await _shot(out + "/03_comprar_la_nave.png")
	site.menus["stage"].close()
	# 2. La finca llena: las cuatro etapas y las ocho líneas con operarios, un minuto andando.
	get_tree().paused = false
	site.queue_free()
	await get_tree().process_frame
	GameState.game_active = false
	GameState.new_game()
	GameState.quick_test = true
	PerformanceTest.prepare_full_finca()
	var p := GameState.plant
	p.forklift = true
	p.manager = true
	p.brand_level = 3
	p.research = {"cold": 1, "packing": 2, "automation": 1}
	p.notebook = {"caballa:0": true, "caballa:1": true, "arenque:0": true, "bacalao:0": true, "bacalao:2": true,
		"machine:caballa": true, "machine:arenque": true, "machine:bacalao": true, "machine:salmon": true}
	GameState.money = 250000.0
	await _load_site()
	_look(Vector3(-6.0, 1.7, -14.5), Vector3(3.0, 1.0, -26.0))
	await _shot(out + "/04_la_nave.png")
	_look(Vector3(-37.0, 1.7, 4.0), Vector3(-26.0, 1.0, -5.0))
	await _shot(out + "/05_la_planta_con_muelle.png")
	_look(Vector3(-37.0, 1.7, -14.5), Vector3(-26.0, 1.0, -27.0))
	await _shot(out + "/06_el_complejo.png")
	_look(Vector3(8.0, 2.2, 3.5), Vector3(-20.0, 1.0, -15.0))
	await _shot(out + "/07_patio_con_todo.png")
	site.toggle_top_view()
	for i in 10:
		await get_tree().process_frame
	await _shot(out + "/08_vista_desde_arriba.png")
	site.toggle_top_view()
	site.open_menu("office")
	for i in 10:
		await get_tree().process_frame
	await _shot(out + "/09_oficina_empresa.png")
	var office: Control = site.menus["office"]
	var scrolls := office.find_children("*", "ScrollContainer", true, false)
	var scroll: ScrollContainer = null
	for sc in scrolls:
		if (sc as ScrollContainer).is_visible_in_tree() and sc.name != "PanelScroll":
			scroll = sc
	if scroll:
		scroll.scroll_vertical = 100000
		for i in 6:
			await get_tree().process_frame
		await _shot(out + "/10_oficina_abajo.png")
	site.menus["office"].close()
	site.open_menu("notebook")
	for i in 10:
		await get_tree().process_frame
	await _shot(out + "/11_libreta.png")
	site.menus["notebook"].close()
	# La noche: grados, subproductos, el pedido, la inspección y el botón de dejarle el día al jefe.
	get_tree().paused = false
	for i in 600:
		await get_tree().physics_frame
	site.end_day_early()
	for i in 20:
		await get_tree().process_frame
	await _shot(out + "/12_resumen_empresa.png")
	get_tree().quit()


func _load_site() -> void:
	site = load(GameState.PLANT_SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 40:
		await get_tree().process_frame


## Pone al jugador en `from` mirando hacia `at` (la cámara de primera persona va en su cabeza).
func _look(from: Vector3, at: Vector3) -> void:
	get_tree().paused = false
	var player: Player = site.player
	player.global_position = from - Vector3(0, 1.6, 0)
	var dir := (at - from).normalized()
	player.rotation.y = atan2(-dir.x, -dir.z)
	player.head.rotation.x = asin(clampf(dir.y, -1.0, 1.0))


func _shot(path: String) -> void:
	for i in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("captura ", path.get_file())
