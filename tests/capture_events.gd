extends Node
## Herramienta: captura de los eventos nuevos (la competencia y la organizadora del matrimonio).
## Uso (necesita pantalla o Xvfb): godot --path . res://tests/capture_events.tscn -- <carpeta>

func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else OS.get_user_data_dir()
	GameState.new_game()
	GameState.reputation = 3.0
	GameState.weather = GameState.Weather.SUNNY
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	GameState.time_minutes = 9.0 * 60
	var stall := site.events.spawn_rival_stall()
	var planner := site.spawner.spawn_passerby(true, "boda")
	planner.position = Vector3(site.cart.global_position.x + 1.5, site.spawner.walk_y, site.spawner.sidewalk_z)
	site.spawner.add_to_queue(planner, FishOrder.new("mojarra", FishOrder.Prep.CLEAN), 5)
	var target := (stall.global_position + site.cart.global_position) * 0.5
	site.player.global_position = Vector3(target.x, 0.2, 1.0)
	var to := stall.global_position - site.player.global_position
	site.player.rotation = Vector3(0, atan2(-to.x, -to.z) + 0.5, 0)
	site.player.head.rotation = Vector3(deg_to_rad(2.0), 0, 0)
	site.hud.set_photo_mode(true)
	for i in 60:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join("eventos.png"))
	print("Captura: eventos")
	get_tree().quit()
