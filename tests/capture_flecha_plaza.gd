extends Node
## Herramienta (Fase 12, Paso 2): la flecha dorada en la plaza de mercado, que va por encima del techo (y así
## no tapa el letrero de lo que señala).
## Uso (necesita pantalla o Xvfb): godot --path . --fixed-fps 30 res://tests/capture_flecha_plaza.tscn -- <archivo.png>


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else OS.get_user_data_dir().path_join("7_flecha_plaza.png")
	GameState.game_active = false
	GameState.new_game()
	GameState.weather = GameState.Weather.SUNNY
	GameState.unlocked_zones.append("plaza")
	GameState.zone_id = "plaza"
	var plaza: WorkSite = load(GameState.get_zone("plaza").scene_path).instantiate()
	plaza.change_scene_on_zone_change = false
	plaza.autosave = false
	add_child(plaza)
	plaza.spawner.auto_spawn = false
	for i in 30:
		await get_tree().process_frame
	# Perdido unos segundos: la flecha señala el puesto del mayorista.
	for i in int(DaySite.LOST_SECONDS_DAY1 / 0.3) + 2:
		plaza._on_objective_tick()
	var stall: Node3D = plaza.get_node("Wholesaler")
	var from := stall.global_position + Vector3(0, 0, 7.0)
	var d := stall.global_position - from
	plaza.player.global_position = from
	plaza.player.rotation = Vector3(0, atan2(-d.x, -d.z), 0)
	plaza.player.head.rotation = Vector3(deg_to_rad(14.0), 0, 0)
	for i in 20:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out)
	print("Captura: ", out)
	get_tree().quit()
