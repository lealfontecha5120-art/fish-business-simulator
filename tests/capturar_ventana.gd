extends Node
## Herramienta (Fase 12, G1 y G2): capturas de lo que solo se ve con ventana (Xvfb en el servidor).
## - "prueba": la Prueba de rendimiento (con recorridos cortos): el aviso de arriba mientras mide y el
##   informe al final.
## - "auto": el menú principal la primera vez (la calidad automática: la tarjeta con el avance y el aviso
##   con la calidad elegida).
## - "carga": la pantalla de carga al entrar al barrio desde el menú (con su avance) y el barrio ya cargado.
## Uso: godot --path . --resolution 1280x720 res://tests/capturar_ventana.tscn -- <modo> <carpeta> [en]

var _out := ""
var _mode := ""


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	_mode = args[0] if args.size() > 0 else "prueba"
	_out = args[1] if args.size() > 1 else "user://capturas_ventana"
	if args.size() > 2 and args[2] == "en":
		Settings.values["language"] = "en"
		TranslationServer.set_locale("en")
	DirAccess.make_dir_recursive_absolute(_out)
	# Quien captura va en la raíz: sigue vivo cuando el juego cambia de escena.
	var keeper := Node.new()
	keeper.name = "Capturador"
	keeper.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child.call_deferred(keeper)
	await get_tree().process_frame
	match _mode:
		"prueba":
			await _capture_performance_test(keeper)
		"auto":
			await _capture_auto_quality(keeper)
		"carga":
			await _capture_loading(keeper)
	get_tree().quit()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var lang := TranslationServer.get_locale().substr(0, 2)
	image.save_png("%s/%s_%s.png" % [_out, name, lang])
	print("captura ", name)


func _capture_performance_test(keeper: Node) -> void:
	var test: PerformanceTest = load(PerformanceTest.SCENE_PATH).instantiate()
	test.tour_seconds = 5.0
	keeper.add_child(test)
	# El aviso de arriba en el primer recorrido.
	var waited := 0
	var shot := false
	while test.results.is_empty() and waited < 4000:
		await get_tree().process_frame
		waited += 1
		# El aviso de arriba ya dice el lugar y los segundos que faltan (después de la carga).
		if not shot and test._overlay.text.contains(" s · "):
			shot = true
			await _shot("prueba_midiendo")
	while test._report_panel == null and waited < 8000:
		await get_tree().process_frame
		waited += 1
	for i in 5:
		await get_tree().process_frame
	await _shot("prueba_informe")
	print(test.report_text)


func _capture_auto_quality(keeper: Node) -> void:
	Settings.values["auto_quality_done"] = false
	var menu: Node = load("res://ui/main_menu.tscn").instantiate()
	keeper.add_child(menu)
	# Apenas sale la tarjeta de la medición (el menú se esconde mientras mide).
	var tries := 0
	while (menu.get("_menu_root") as Control).visible and tries < 200:
		await get_tree().process_frame
		tries += 1
	await _shot("calidad_automatica_midiendo")
	var waited := 0
	while menu.get_node_or_null("AutoQualityNotice") == null and waited < 3000:
		await get_tree().process_frame
		waited += 1
	for i in 4:
		await get_tree().process_frame
	await _shot("calidad_automatica_aviso")
	print("calidad elegida: ", Settings.get_value("quality"), " · escala ", Settings.get_value("render_scale"))


func _capture_loading(_keeper: Node) -> void:
	GameState.game_active = false
	GameState.new_game()
	GameState.quick_test = true
	GameState.zone_id = "barrio"
	# La pantalla de carga reemplaza la escena actual: se le da otra (vacía) para que esta herramienta siga.
	var dummy := Node.new()
	dummy.name = "EscenaQueSeVa"
	get_tree().root.add_child(dummy)
	get_tree().current_scene = dummy
	LoadingScreen.change_scene(get_tree(), GameState.get_zone("barrio").scene_path)
	await get_tree().process_frame
	await get_tree().process_frame
	await _shot("carga_avance")
	var waited := 0
	while LoadingScreen.busy and waited < 3000:
		await get_tree().process_frame
		waited += 1
	await _shot("carga_desvaneciendo")
	for i in 12:
		await get_tree().process_frame
	await _shot("carga_barrio")
