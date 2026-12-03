extends Node
## Herramienta (Fase 12, Paso 9): capturas del kit de pruebas con jugadores: la pregunta del registro de la
## sesión antes de jugar la primera vez y el aviso de F8 (reporte de error) en la calle. El registro y el
## reporte quedan en la carpeta de usuario, como en el juego (el aviso de F8 muestra esa ruta).
## Uso (necesita pantalla o Xvfb): godot --path . --fixed-fps 30 --resolution 1600x900 res://tests/capture_registro.tscn -- <carpeta>

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	# 1. La pregunta, la primera vez que se va a jugar.
	Settings.set_value("session_log", -1)
	var menu: Node = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	for i in 40:
		await get_tree().process_frame
	menu.go_play("")
	for i in 10:
		await get_tree().process_frame
	_save("1_pregunta_registro")
	menu.answer_log_question(true)
	remove_child(menu)
	menu.queue_free()
	# 2. Un rato en la calle del barrio y F8.
	GameState.new_game()
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 150:
		await get_tree().process_frame
	var f8 := InputEventKey.new()
	f8.keycode = KEY_F8
	f8.physical_keycode = KEY_F8
	f8.pressed = true
	Input.parse_input_event(f8)
	for i in 3:
		await get_tree().process_frame
	var up := f8.duplicate() as InputEventKey
	up.pressed = false
	Input.parse_input_event(up)
	for i in 20:
		await get_tree().process_frame
	_save("2_reporte_f8")
	get_tree().quit()


func _save(shot: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
