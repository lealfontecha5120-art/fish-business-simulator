extends Node
## Herramienta: capturas de la decoración de cada temporada en la calle.
## Uso (necesita pantalla o Xvfb): godot --path . res://tests/capture_seasons.tscn -- <carpeta>

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	await _shot("barrio", "feria_bucaramanga", "temporada_feria", Vector3(-14.0, 0.2, 5.6), -95.0, 14.0)
	await _shot("barrio", "semana_santa", "temporada_semana_santa", Vector3(-14.0, 0.2, 5.6), -95.0, 14.0)
	await _shot("noruega", "skrei", "temporada_skrei", Vector3(-10.0, 0.2, 5.0), -120.0, 2.0)
	GameState.new_game()
	get_tree().quit()


func _shot(zone: String, season_id: String, file: String, pos: Vector3, yaw: float, pitch: float) -> void:
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = zone
	GameState.unlocked_zones = ["barrio", zone] as Array[String]
	GameState.weather = GameState.Weather.SUNNY
	for s in GameState.seasons:
		if s.id == season_id:
			GameState.day = s.start_day
	var site: WorkSite = load(GameState.get_zone(zone).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	GameState.time_minutes = 9.0 * 60
	site.player.global_position = pos
	site.player.rotation = Vector3(0, deg_to_rad(yaw), 0)
	site.player.head.rotation = Vector3(deg_to_rad(pitch), 0, 0)
	site.hud.set_photo_mode(true)
	for i in 30:
		await get_tree().process_frame
	print("Decoración '%s': %d piezas" % [site.season_decor.current, site.season_decor.pieces])
	get_viewport().get_texture().get_image().save_png(_out.path_join(file + ".png"))
	print("Captura: ", file)
	site.queue_free()
	await get_tree().process_frame
