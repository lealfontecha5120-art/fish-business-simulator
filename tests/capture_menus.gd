extends Node
## Herramienta: capturas del menú principal, opciones, cambiar teclas y créditos.
## Uso (necesita pantalla o Xvfb): godot --path . res://tests/capture_menus.tscn -- <carpeta> [tamaño de la interfaz]

var _out := ""


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	# Tamaño de la interfaz (por ejemplo 1.4), sin cambiar las opciones guardadas.
	if args.size() > 1:
		get_tree().root.content_scale_factor = float(args[1])
	var menu: Control = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await _frames(20)
	_save("menu_principal")
	menu._open_options()
	await _frames(10)
	_save("opciones")
	menu._options._controls.visible = true
	await _frames(10)
	_save("cambiar_teclas")
	menu._options._controls.visible = false
	menu._close_options()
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
