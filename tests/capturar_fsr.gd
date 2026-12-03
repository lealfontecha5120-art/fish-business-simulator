extends Node
## Herramienta (Fase 12, G7): la nitidez al bajar la escala 3D. La misma vista del barrio (la carretilla con la
## pizarra de precios y los letreros) al 100 %, y al 75 % con AMD FSR 1 (nitidez 0, 0,25 y 0,6) y con AMD FSR 2.
## Uso (necesita pantalla o Xvfb): godot --path . --resolution 1280x720 res://tests/capturar_fsr.tscn -- <carpeta>

const MODES := [["100", 1.0, -1, 0.0], ["fsr1_000", 0.75, Viewport.SCALING_3D_MODE_FSR, 0.0],
	["fsr1_025", 0.75, Viewport.SCALING_3D_MODE_FSR, 0.25], ["fsr1_060", 0.75, Viewport.SCALING_3D_MODE_FSR, 0.6],
	["fsr2", 0.75, Viewport.SCALING_3D_MODE_FSR2, 0.25]]


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://fsr"
	DirAccess.make_dir_recursive_absolute(out)
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	site.hud.visible = false
	GameState.time_minutes = 10.0 * 60.0
	var player := site.player
	player.input_enabled = false
	player.global_position = Vector3(-1.2, 0.2, 2.2)
	player.rotation = Vector3(0, deg_to_rad(-25.0), 0)
	player.head.rotation = Vector3(deg_to_rad(-8.0), 0, 0)
	for s in GameState.get_zone_species():
		site.cart.buy_fish(s)
	var vp := get_viewport()
	for mode: Array in MODES:
		Settings.apply_world_quality()
		vp.scaling_3d_scale = float(mode[1])
		if int(mode[2]) >= 0:
			vp.scaling_3d_mode = int(mode[2]) as Viewport.Scaling3DMode
			vp.fsr_sharpness = float(mode[3])
			if int(mode[2]) == Viewport.SCALING_3D_MODE_FSR2:
				vp.msaa_3d = Viewport.MSAA_DISABLED
		for i in 40:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_jpg("%s/fsr_%s.jpg" % [out, mode[0]], 0.95)
		print("captura ", mode[0])
	get_tree().quit()
