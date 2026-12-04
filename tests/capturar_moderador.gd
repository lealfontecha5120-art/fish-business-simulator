extends Node
## Herramienta (modo moderador): el panel en el menú principal y en la pausa (en el barrio, el día 15 de Feria) y la
## pescadería abierta del moderador.
## Uso (necesita pantalla o Xvfb): godot --path . --resolution 1280x720 res://tests/capturar_moderador.tscn -- <carpeta> [escala]


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://moderador"
	var scale := float(args[1]) if args.size() > 1 else float(Settings.get_value("ui_scale"))
	DirAccess.make_dir_recursive_absolute(out)
	get_tree().root.content_scale_factor = scale
	GameState.game_active = false
	GameState.new_game()
	var menu: Node = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	for i in 20:
		await get_tree().process_frame
	await _shot(out + "/menu_principal.png")
	menu.open_moderator()
	for i in 10:
		await get_tree().process_frame
	await _shot(out + "/panel_menu.png")
	Moderator.apply(0, 15, 0, 5.0, true, true)
	menu.queue_free()
	await get_tree().process_frame
	var site: Node = load(GameState.get_location_scene_path()).instantiate()
	site.set("change_scene_on_zone_change", false)
	site.set("autosave", false)
	add_child(site)
	for i in 40:
		await get_tree().process_frame
	await _shot(out + "/barrio_dia15.png")
	var pause := site.get_node("PauseMenu")
	pause.open()
	for i in 10:
		await get_tree().process_frame
	await _shot(out + "/pausa.png")
	pause.call("_open_moderator")
	for i in 10:
		await get_tree().process_frame
	await _shot(out + "/panel_pausa.png")
	# La pescadería abierta del moderador (terminada y amoblada, sin pasar por la obra).
	get_tree().paused = false
	Moderator.apply(6, 15, 0, 5.0, true, false)
	site.queue_free()
	await get_tree().process_frame
	var shop: Node = load(GameState.get_location_scene_path()).instantiate()
	shop.set("change_scene_on_zone_change", false)
	shop.set("autosave", false)
	add_child(shop)
	for i in 40:
		await get_tree().process_frame
	await _shot(out + "/pescaderia_abierta.png")
	get_tree().quit()


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("captura ", path.get_file())
