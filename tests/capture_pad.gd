extends Node
## Herramienta: captura de la calle con las ayudas del mando (botones en vez de teclas).
## Uso (necesita pantalla o Xvfb): godot --path . res://tests/capture_pad.tscn -- <carpeta> [tamaño de la interfaz]
## También captura el resumen del día (la pantalla con más texto).

func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else OS.get_user_data_dir()
	if args.size() > 1:
		get_tree().root.content_scale_factor = float(args[1])
	GameState.new_game()
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	Settings.set_using_pad(true)
	site.player.global_position = site.cart.global_position + Vector3(-0.4, 0.15, -1.6)
	site.player.rotation = Vector3(0, deg_to_rad(180.0), 0)
	site.player.head.rotation = Vector3(deg_to_rad(-28.0), 0, 0)
	for i in 40:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join("mando.png"))
	print("Captura: mando")
	GameState.advance_minutes(24 * 60)
	for i in 20:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join("resumen.png"))
	print("Captura: resumen")
	Settings.set_using_pad(false)
	get_tree().quit()
