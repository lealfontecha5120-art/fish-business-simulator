extends Node
## Capturas del aviso de abajo al centro con textos reales del juego, la guía del primer día y un
## aviso de arriba, con la interfaz al tamaño pedido (revisión de los Pasos 7 y 8: así se ve si las
## tarjetas se montan en la Steam Deck al 120 %, con teclado y con mando).
## Uso: godot --path . --resolution 1280x800 res://tests/capture_avisos.tscn -- <carpeta> <escala> <sufijo>
## (si el sufijo empieza con "mando", las ayudas salen con los botones del mando).

func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://"
	var ui_scale := float(args[1]) if args.size() > 1 else 1.0
	var tag: String = args[2] if args.size() > 2 else "teclado"
	Settings.set_value("ui_scale", ui_scale)
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site.spawner.auto_spawn = false
	GameState.time_minutes = 9.5 * 60
	var player := site.player
	player.global_position = Vector3(0, 0.2, 3.3)
	player.rotation = Vector3(0, deg_to_rad(180.0), 0)
	player.head.rotation = Vector3(deg_to_rad(-22.0), 0, 0)
	for i in 40:
		await get_tree().process_frame
	# Sin esto, lo que se mira cambiaría el aviso en cada cuadro.
	player.interactor.set_process(false)
	player.interactor.set_physics_process(false)
	var hud: Node = site.hud
	if tag.begins_with("mando"):
		Settings.set_using_pad(true)
	var texts := {
		"cliente": "%s: %s" % [tr("CTYPE_HABITUAL"), tr("CUSTOMER_WANTS") % "Mojarra roja · limpio"],
		"regateo": Settings.key_text(tr("HAGGLE_PROMPT")) % ["$4.50", "$5.00"] + "\n" + tr("HAGGLE_NO_LEMONS"),
		"tabla": Settings.key_text(tr("BOARD_EMPTY")),
		"tomar": Settings.key_text(tr("BOARD_TAKE")),
		"trabajar": Settings.key_text(Settings.adapt_hold_text(tr("BOARD_HOLD_TO_WORK"))) % [tr("STEP_SCALE"), 60],
	}
	for key: String in texts:
		hud._on_prompt_changed(texts[key])
		hud.clear_toasts()
		hud.show_toast(tr("THIEF_ESCAPED"), 60.0)
		for i in 12:
			await get_tree().process_frame
		var path := out.path_join("aviso_%s_%s.png" % [key, tag])
		get_viewport().get_texture().get_image().save_png(path)
		print("Captura: ", path)
	get_tree().quit()
