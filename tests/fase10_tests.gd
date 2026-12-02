extends Node
## Pruebas automáticas de la Fase 10 (Acceso Anticipado: mando en pantalla, Steam Deck y contenido).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _test_pad_prompts()
	_test_first_run_defaults()
	Settings.set_using_pad(false)
	GameState.day_running = false
	get_tree().paused = false


func _pad(button: JoyButton, pressed := true) -> InputEventJoypadButton:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	ev.pressed = pressed
	return ev


func _key(code: Key, pressed := true) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	return ev


# --- Botones del mando en pantalla ---------------------------------------------------

func _test_pad_prompts() -> void:
	print("-- Fase 10: botones del mando en pantalla")
	Settings.reset_bindings()
	Settings.set_using_pad(false)
	var changes := [0]
	var count := func(_pad: bool) -> void: changes[0] += 1
	Settings.input_device_changed.connect(count)
	get_viewport().push_input(_pad(JOY_BUTTON_A))
	get_viewport().push_input(_pad(JOY_BUTTON_A, false))
	check(Settings.using_pad and changes[0] == 1, "al usar el mando, las ayudas pasan a sus botones")
	get_viewport().push_input(_key(KEY_W))
	get_viewport().push_input(_key(KEY_W, false))
	check(not Settings.using_pad and changes[0] == 2, "al tocar el teclado vuelven las teclas")
	Settings.input_device_changed.disconnect(count)

	# Las marcas muestran botones del mando o teclas
	check(Settings.key_text("{interact}: x") == "E: x" and Settings.key_text("{hold}: x") == tr("TOKEN_HOLD") + ": x"
		and Settings.key_text("{right_click}: x") == tr("KEY_MOUSE_RIGHT") + ": x", "con teclado: E, mantenga clic y clic derecho")
	Settings.set_using_pad(true)
	check(Settings.key_text("{interact}: x") == tr("PAD_X") + ": x", "con mando: X para usar")
	check(Settings.key_text("{hold}: x") == tr("TOKEN_HOLD_PAD") % tr("PAD_X") + ": x", "con mando: 'Mantenga X' para trabajar")
	check(Settings.key_text("{right_click}: x") == tr("PAD_RB") + ": x" and Settings.key_text("{offer_extra}") == tr("PAD_B"),
		"con mando: RB en vez del clic derecho y B para la ñapa")
	check(Settings.key_text("{move_forward}") == tr("PAD_LEFT_STICK"), "moverse es el stick izquierdo")
	Settings.set_value("hold_to_work", false)
	check(Settings.key_text(Settings.adapt_hold_text("{hold}: x")) == tr("TOKEN_TAP_PAD") % tr("PAD_X") + ": x",
		"trabajar con un toque: 'Pulse X'")
	Settings.set_value("hold_to_work", true)
	check(Settings.key_text("{interact}", true) == "E", "la página Cómo jugar siempre muestra las teclas")
	check(Settings.get_binding_text("interact", false) == "E", "el panel de cambiar teclas siempre muestra el teclado")

	# Ningún texto queda con una marca desconocida (ni en español ni en inglés)
	var known: Array[String] = ["hold", "hold_lc", "tap", "tap_lc", "right_click", "right_click_lc"]
	known.append_array(Settings.REBINDABLE_ACTIONS)
	var unknown: Array[String] = []
	var file := FileAccess.open("res://translations/textos.csv", FileAccess.READ)
	while not file.eof_reached():
		var row := file.get_csv_line()
		for i in range(1, row.size()):
			var rx := RegEx.create_from_string("\\{([a-z_]+)\\}")
			for m in rx.search_all(row[i]):
				if not known.has(m.get_string(1)) and not unknown.has(row[0]):
					unknown.append(row[0])
	check(unknown.is_empty(), "todas las marcas {…} de los textos se conocen %s" % [unknown])
	for key in ["BOARD_HOLD_TO_WORK", "GOAL_HAGGLE", "RENO_ACTION_DIRT", "SHOP_MESS_CLEAN", "GOAL_SHOP_CLEAN", "PROMPT_PHONE_PRICES"]:
		var shown := Settings.key_text(tr(key))
		check(not shown.contains("{") and not shown.to_lower().contains("clic"), "%s con mando: %s" % [key, shown.left(60)])

	# En el juego: la ayuda F1, los avisos al mirar algo y los letreros
	GameState.new_game()
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	check(site.hud.get_help_text() == tr("HELP_PAD"), "la ayuda F1 explica el mando")
	var target: Node = null
	for n in site.find_children("*", "", true, false):
		if n.has_method("get_interaction_text") and n.has_method("interact") and str(n.get_interaction_text()).contains("{interact}"):
			target = n
			break
	site.player.interactor.focused = target
	site.player.interactor._update_prompt()
	check(target != null and site.player.interactor._last_prompt.begins_with(tr("PAD_X") + ":"),
		"al mirar algo, el aviso dice el botón del mando (%s)" % site.player.interactor._last_prompt)
	var hints := site.find_children("Hint", "Label3D", true, false)
	check(not hints.is_empty() and (hints[0] as Label3D).text.begins_with(tr("PAD_X")), "los letreros cambian al botón del mando")
	Settings.set_using_pad(false)
	check((hints[0] as Label3D).text.begins_with("E") and site.hud.get_help_text() != tr("HELP_PAD"), "y vuelven a la tecla con el teclado")
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()


# --- Steam Deck y primera vez ---------------------------------------------------------

func _test_first_run_defaults() -> void:
	print("-- Fase 10: primera vez (Steam Deck e idioma)")
	var saved: Dictionary = Settings.values.duplicate()
	check(not Settings.DEFAULTS["show_fps"], "el contador de FPS empieza apagado (F3 lo muestra)")
	Settings.values = Settings.DEFAULTS.duplicate()
	Settings.apply_first_run_defaults(1280, "es")
	check(is_equal_approx(Settings.values["ui_scale"], 1.2) and Settings.values["window_mode"] == Settings.WindowMode.BORDERLESS
		and Settings.values["language"] == "es", "en la Steam Deck (1280×800): pantalla completa y texto al 120 %")
	Settings.values = Settings.DEFAULTS.duplicate()
	Settings.apply_first_run_defaults(1920, "pt")
	check(is_equal_approx(Settings.values["ui_scale"], 1.0) and Settings.values["window_mode"] == Settings.WindowMode.WINDOWED
		and Settings.values["language"] == "en", "en un monitor normal todo queda igual; con el sistema en otro idioma, inglés")
	Settings.values = Settings.DEFAULTS.duplicate()
	Settings.apply_first_run_defaults(2560, "es")
	check(Settings.values["language"] == "es", "con el sistema en español, español")
	Settings.values = saved
	Settings.apply_all()
