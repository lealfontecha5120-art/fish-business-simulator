extends Node
## Herramienta (Fase 16): una captura de cerca de la máquina de cada línea de la finca llena y una de la banda, para
## revisar el arte de la planta (las piezas de Kenney). No guarda la partida.
## Uso (necesita pantalla o Xvfb): godot --path . --resolution 1280x720 res://tests/capturar_maquinas.tscn -- <carpeta>

var site: PlantSite


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://maquinas"
	DirAccess.make_dir_recursive_absolute(out)
	GameState.game_active = false
	GameState.new_game()
	GameState.quick_test = true
	site = load(PerformanceTest.prepare_full_finca()).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site._on_plant_changed()
	for i in 30:
		await get_tree().process_frame
	site.hud.visible = false
	var cam := Camera3D.new()
	cam.fov = 60.0
	add_child(cam)
	cam.make_current()
	for li in site.line_views.size():
		var view: PlantLineView = site.line_views[li]
		var mx: float = PlantLineView.STATION_X[view.data.machine_station]
		var xf := view.global_transform
		cam.global_position = xf * Vector3(mx - 2.4, 2.0, 3.2)
		cam.look_at(xf * Vector3(mx, 1.1, 0.0))
		await _shot(out + "/maquina_%d_%s.png" % [li + 1, view.data.id])
	# La banda con sus bandejas y las cajas, de cerca.
	var v0: PlantLineView = site.line_views[0]
	cam.global_position = v0.global_transform * Vector3(-3.0, 1.8, 2.6)
	cam.look_at(v0.global_transform * Vector3(1.5, 0.9, 0.0))
	await _shot(out + "/banda_de_cerca.png")
	# El montacargas del surtidor, con la tarima, saliendo por el portón al camión.
	GameState.plant.forklift = true
	site.forklift.visible = true
	var waited := 0
	while not site.forklift.carrying and waited < 600:
		await get_tree().process_frame
		waited += 1
	for i in 90:
		await get_tree().process_frame
	cam.global_position = Vector3(16.5, 2.6, 2.5)
	cam.look_at(site.forklift.global_position + Vector3(0, 0.8, 0))
	await _shot(out + "/montacargas.png")
	# Las gaviotas en el muelle.
	cam.global_position = Vector3(-27.0, 2.2, -46.0)
	cam.look_at(Vector3(-32.0, 0.4, -51.5))
	await _shot(out + "/gaviotas.png")
	get_tree().quit()


func _shot(path: String) -> void:
	for i in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
