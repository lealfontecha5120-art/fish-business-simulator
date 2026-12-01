extends Node
## Herramienta: capturas del menú principal, opciones, cambiar teclas y créditos.
## Uso (necesita pantalla o Xvfb): godot --path . res://tests/capture_menus.tscn -- <carpeta>

var _out := ""


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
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
	get_tree().quit()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _save(shot: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
