extends Node
## Herramienta: capturas del menú principal, opciones, cambiar teclas, accesibilidad, gráficos avanzados y créditos.
## Uso (necesita pantalla o Xvfb): godot --path . res://tests/capture_menus.tscn -- <carpeta> [tamaño de la interfaz]

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	# Tamaño de la interfaz (por ejemplo 1.4), sin cambiar las opciones guardadas.
	if args.size() > 1:
		# Como opción (Fase 22): cambiar otra opción vuelve a poner el tamaño del texto guardado.
		Settings.set_value("ui_scale", float(args[1]))
		get_tree().root.content_scale_factor = float(args[1])
	# Partidas de ejemplo en archivos aparte (no toca las del jugador)
	var real_base := SaveGame.base
	SaveGame.base = "user://captura_ranura"
	GameState.new_game()
	GameState.day = 23
	GameState.money = 1240.5
	GameState.zone_id = "plaza"
	SaveGame.select_slot(1)
	SaveGame.save()
	GameState.new_game()
	GameState.day = 4
	GameState.money = 86.0
	SaveGame.select_slot(3)
	SaveGame.save()
	var menu: Control = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await _frames(20)
	_save("menu_principal")
	menu.open_slots("load")
	await _frames(10)
	_save("partidas")
	menu.close_slots()
	for n in range(1, SaveGame.SLOTS + 1):
		SaveGame.delete_slot(n)
	SaveGame.base = real_base
	SaveGame.select_slot(1)
	# Fase 22 (P-60): la pregunta de los subtítulos la primera vez que se va a jugar.
	Settings.set_value("session_log", 0)
	Settings.set_value("subtitles_asked", false)
	menu.go_play("")
	await _frames(10)
	_save("subtitulos_pregunta")
	menu._subs_root.visible = false
	menu._menu_root.visible = true
	Settings.set_value("subtitles_asked", true)
	menu._open_options()
	await _frames(10)
	_save("opciones")
	menu._options._controls.visible = true
	await _frames(10)
	_save("cambiar_teclas")
	menu._options._controls.visible = false
	# La página Accesibilidad (Fase 12, Paso 8).
	menu._options._access.visible = true
	await _frames(10)
	_save("accesibilidad")
	menu._options._access.visible = false
	# Gráficos avanzados (Fase 12, G8).
	menu._options._graphics.visible = true
	await _frames(10)
	_save("graficos_avanzados")
	menu._options._graphics.visible = false
	menu._close_options()
	# Fase 22 (P-63): Cómo jugar, en la sección de las palabras de Colombia.
	var howto := HowToPlay.new()
	add_child(howto)
	await _frames(5)
	if howto.has_method("_scroll_to"):
		howto.call("_scroll_to", "HOWTO_WORDS")
	await _frames(10)
	_save("como_jugar_palabras")
	howto.queue_free()
	menu._open_credits()
	await _frames(10)
	_save("creditos")
	menu.queue_free()
	# Libro de cuentas con días de ejemplo (en memoria, no se guarda)
	GameState.new_game()
	for i in 18:
		var profit := 12.0 + i * 3.5 + float(i % 4) * 2.5 - (45.0 if i == 7 else 0.0)
		GameState.zone_id = ["barrio", "plaza", "giron"][mini(i / 6, 2)]
		GameState.record_history({"day": i + 1, "weekday": i % 7, "income": 60.0 + i * 5.0,
			"expenses": 60.0 + i * 5.0 - profit, "profit": profit, "served": 6 + i})
	var ledger := LedgerPage.new()
	add_child(ledger)
	ledger.visible = false
	ledger.visible = true
	await _frames(10)
	_save("cuentas")
	GameState.new_game()
	get_tree().quit()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _save(shot: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
