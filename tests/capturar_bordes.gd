extends Node
## Herramienta (Fase 12, G3): la misma escena con cada suavizado de bordes, con gente caminando frente a la
## cámara, para ver las estelas del TAA (lo que se mueve deja un rastro) contra MSAA y FXAA.
## Uso (necesita pantalla o Xvfb): godot --path . --resolution 1280x720 res://tests/capturar_bordes.tscn -- <carpeta>

const MODES := ["fxaa", "msaa2", "msaa4", "taa"]


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://bordes"
	DirAccess.make_dir_recursive_absolute(out)
	for mode: String in MODES:
		GameState.game_active = false
		GameState.new_game()
		GameState.zone_id = "barrio"
		seed(77)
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
		player.global_position = Vector3(-1.5, 0.2, 3.0)
		player.rotation = Vector3(0, deg_to_rad(-20.0), 0)
		player.head.rotation = Vector3(deg_to_rad(-4.0), 0, 0)
		# Tres personas que cruzan frente a la cámara, a distintas distancias.
		for i in 3:
			var c := site.spawner.spawn_passerby(false, ["habitual", "turista", "regateador"][i], 1.0)
			c._decided = true
			c.position = Vector3(-6.0 - i * 1.5, site.spawner.walk_y, site.spawner.sidewalk_z + (i - 1) * 0.3)
		var vp := get_viewport()
		vp.msaa_3d = Viewport.MSAA_DISABLED
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		vp.use_taa = false
		match mode:
			"fxaa":
				vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
			"msaa2":
				vp.msaa_3d = Viewport.MSAA_2X
			"msaa4":
				vp.msaa_3d = Viewport.MSAA_4X
			"taa":
				vp.use_taa = true
		for i in 150:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/bordes_%s.jpg" % [out, mode], 0.92)
		print("captura ", mode)
		remove_child(site)
		site.queue_free()
		await get_tree().process_frame
	get_tree().quit()
