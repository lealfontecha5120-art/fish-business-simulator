extends Node
## Herramienta (Fase 12, revisión de G3 a G8): de frente, de día, la ferretería y el local en venta del barrio, para
## ver que sus frentes (G6) no tapan los letreros: de cerca (unos 4 m) y, la ferretería, también desde 8 y 12 m (desde
## la carretilla se ve a unos 12 m; en la ronda 2 el faldón del toldo tapaba las letras desde más de 4 m).
## Uso (necesita pantalla o Xvfb): godot --path . --resolution 1280x720 res://tests/capturar_frentes.tscn -- <carpeta>

const VIEWS := [["ferreteria", Vector3(8.0, 0.2, -2.4)], ["ferreteria_8m", Vector3(8.0, 0.2, 1.3)],
	["ferreteria_12m", Vector3(9.2, 0.2, 5.4)], ["local_en_venta", Vector3(-24.0, 0.2, -2.2)]]


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://frentes"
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
	GameState.time_minutes = 10.0 * 60.0
	var player := site.player
	player.input_enabled = false
	for view: Array in VIEWS:
		player.global_position = view[1]
		player.rotation = Vector3.ZERO
		player.head.rotation = Vector3(deg_to_rad(6.0), 0, 0)
		for i in 30:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/frente_%s.jpg" % [out, view[0]], 0.9)
		print("captura ", view[0])
	get_tree().quit()
