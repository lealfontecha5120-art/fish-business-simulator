extends Node
## Herramienta: capturas del local en renovación (antes, a medias, después, menús).
## Uso (necesita pantalla o Xvfb): godot --path . res://tests/capture_renovation.tscn -- <carpeta>

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	GameState.game_active = false
	GameState.new_game()
	GameState.money = 2000.0
	GameState.reputation = 3.5
	var site: RenovationSite = load("res://world/renovation/local_esperanza.tscn").instantiate()
	site.autosave = false
	add_child(site)
	var player := site.player
	for i in 40:
		await get_tree().process_frame
	await _view(player, Vector3(0, 0.15, 2.6), 0.0, -12.0, "local_antes")
	await _view(player, Vector3(3.5, 0.15, 2.5), 40.0, -20.0, "local_esquina")
	# A medias: basura, manchas del piso y una pared pintada
	for o in site.objects:
		if o.task == "trash" or (o.task == "dirt" and o.panel_id == ""):
			o.finish()
	for o in site.objects:
		if o.panel_id == "N2":
			o.finish()
	site.paint_color_index = 1
	var panel: RenoPaintPanel = site.get_node("Walls/N2")
	while panel.needs_work():
		panel.work(0.5)
	await _view(player, Vector3(0, 0.15, 2.6), 0.0, -8.0, "local_a_medias")
	# Minijuego
	(site.get_node("Mess/Pipe") as RenoObject).interact(player)
	for i in 10:
		await get_tree().process_frame
	_save("local_minijuego")
	site.menus["minigame"].close()
	# Todo terminado, con colores variados
	var colors := [0, 1, 2, 3, 4, 5, 0, 2, 3]
	var k := 0
	for o in site.objects:
		if not o is RenoPaintPanel:
			o.finish()
	for o in site.objects:
		if o is RenoPaintPanel:
			site.paint_color_index = colors[k % colors.size()]
			k += 1
			while o.needs_work():
				o.work(0.5)
	for i in 30:
		await get_tree().process_frame
	await _view(player, Vector3(0, 0.15, 2.6), 0.0, -8.0, "local_despues")
	site.open_menu("reno_board")
	for i in 10:
		await get_tree().process_frame
	_save("local_tablero")
	site.menus["reno_board"].close()
	GameState.advance_minutes(24 * 60)
	for i in 10:
		await get_tree().process_frame
	_save("local_resumen")
	get_tree().quit()


func _view(player: Player, pos: Vector3, yaw: float, pitch: float, shot: String) -> void:
	player.global_position = pos
	player.rotation = Vector3(0, deg_to_rad(yaw), 0)
	player.head.rotation = Vector3(deg_to_rad(pitch), 0, 0)
	for i in 15:
		await get_tree().process_frame
	_save(shot)


func _save(shot: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
