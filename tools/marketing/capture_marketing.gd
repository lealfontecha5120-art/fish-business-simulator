extends Node
## Herramienta: capturas limpias (sin interfaz) para la tienda de Steam y las cápsulas.
## Uso (necesita pantalla o Xvfb):
##   godot --path . --resolution 1920x1080 res://tools/marketing/capture_marketing.tscn -- <carpeta>

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	Settings.set_value("quality", Settings.Quality.ULTRA)
	# Fase 16: la finca de Noruega (el segundo acto), con "-- <carpeta> finca".
	if OS.get_cmdline_user_args().has("finca"):
		await _finca()
		get_tree().quit()
		return
	await _street("barrio", "steam_carretilla", Vector3(0.6, 0.2, 3.2), 172.0, -17.0, false)
	await _street("plaza", "steam_plaza", Vector3(4.2, 0.2, 1.4), 142.0, -9.0, true)
	await _street("giron", "steam_giron", Vector3(7.5, 0.2, 2.2), 122.0, 0.0, false)
	await _street("noruega", "steam_noruega", Vector3(7.5, 0.2, 2.2), 122.0, 2.0, false)
	# Con temporada (la calle decorada): pasar solo estas con "-- <carpeta> temporadas".
	await _street("barrio", "steam_feria", Vector3(-4.2, 0.2, 1.2), 214.0, 13.0, false, "feria_bucaramanga")
	get_tree().quit()


func _street(zone: String, shot: String, pos: Vector3, yaw: float, pitch: float, third_person: bool, season_id := "") -> void:
	if OS.get_cmdline_user_args().has("temporadas") and season_id == "":
		return
	GameState.game_active = false
	GameState.new_game()
	for season in GameState.seasons:
		if season.id == season_id:
			GameState.day = season.start_day
	GameState.zone_id = zone
	GameState.weather = GameState.Weather.SUNNY
	GameState.unlocked_zones = ["barrio", "plaza", zone] as Array[String]
	GameState.money = 2000.0
	GameState.reputation = 4.5
	for c in ToolData.Category.values():
		GameState.tool_levels[c] = 2
	var site: WorkSite = load(GameState.get_zone(zone).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	GameState.time_minutes = 8.5 * 60
	for s in GameState.get_zone_species():
		for i in 3:
			site.cart.buy_fish(s)
	site.cart.buy_ice()
	var types := ["habitual", "turista", "restaurantero", "exigente", "habitual"]
	var species := GameState.get_zone_species()
	for i in types.size():
		var c := site.spawner.spawn_passerby(true, types[i])
		c.position = Vector3(i * 1.5, site.spawner.walk_y, site.spawner.sidewalk_z)
		site.spawner.add_to_queue(c, FishOrder.new(species[i % species.size()].id, (i % 3 + 1) as FishOrder.Prep))
		c.max_price_per_kg = 100.0
	for i in 8:
		var w := site.spawner.spawn_passerby(false, "")
		w.position.x = randf_range(-25.0, 25.0)
	var fish: FishItem = site.cart.get_fish()[0]
	site.player.interactor.grab(fish)
	site.player.interactor.give_to(site.board)
	site.board.work(1.2)
	for i in 90:
		await get_tree().process_frame
	site.player.global_position = pos
	site.player.rotation = Vector3(0, deg_to_rad(yaw), 0)
	site.player.head.rotation = Vector3(deg_to_rad(pitch), 0, 0)
	site.player.set_third_person(third_person)
	site.hud.set_photo_mode(true)
	# Sin globos de texto sobre las personas (imagen más limpia para la tienda).
	for label in site.find_children("*", "Label3D", true, false):
		var parent := label.get_parent()
		if parent is Customer or parent is Thief or parent is CuttingBoard or parent is FishCart or label.name == "Hint":
			label.visible = false
	ScreenFade.fade_in(0.01)
	for i in 30:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
	site.queue_free()
	await get_tree().process_frame


## Fase 16: tres capturas del segundo acto, sin interfaz: la planta por dentro con sus máquinas, el muelle con la flota
## y las jaulas, y la noche polar con la aurora sobre el fiordo.
func _finca() -> void:
	GameState.game_active = false
	GameState.new_game()
	GameState.quick_test = true
	var scene := PerformanceTest.prepare_full_finca()
	GameState.plant.forklift = true
	GameState.weather = GameState.Weather.SUNNY
	var site: PlantSite = load(scene).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site._on_plant_changed()
	for i in 60:
		await get_tree().process_frame
	site.hud.set_photo_mode(true)
	# Sin los letreros de estado de las estaciones ni el del muelle, que va en el aire (imagen más limpia para la
	# tienda). Los pintados en un tablero o una pared (el de la flota, los tableros de las líneas, los cuartos fríos, el
	# galpón) se dejan: sin su texto quedaban como tableros en blanco (revisión ronda 1 de la Fase 16).
	for label in site.find_children("*", "Label3D", true, false):
		if label.get_parent() is PlantStation or label.has_meta(&"floating"):
			label.visible = false
	# Y sus íconos ("no da abasto"), que sin el letrero quedaban sueltos en el aire (revisión ronda 2). La planta los
	# prende y apaga cada cuadro: se sacan de las capas que ve la cámara.
	for view: PlantLineView in site.line_views:
		for icon in view.station_icons:
			if icon:
				icon.layers = 0
	var cam := Camera3D.new()
	cam.fov = 58.0
	add_child(cam)
	cam.make_current()
	ScreenFade.fade_in(0.01)
	cam.global_position = Vector3(-37.5, 2.7, 3.2)
	cam.look_at(Vector3(-27.0, 0.9, -6.5))
	await _finca_shot("steam_finca_planta")
	cam.global_position = Vector3(-9.0, 3.4, -43.0)
	cam.look_at(Vector3(-25.0, 0.2, -66.0))
	await _finca_shot("steam_finca_muelle")
	GameState.day = 89
	GameState.plant.season = GameState.plant_season_effects(89)
	site._apply_season_look()
	cam.global_position = Vector3(-17.0, 3.0, -40.0)
	cam.look_at(Vector3(-15.0, 40.0, -150.0))
	await _finca_shot("steam_finca_aurora")
	site.queue_free()
	await get_tree().process_frame


func _finca_shot(shot: String) -> void:
	for i in 30:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
