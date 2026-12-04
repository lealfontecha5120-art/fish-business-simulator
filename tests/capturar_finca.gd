extends Node
## Herramienta (Fase 13): la finca en gris desde varios lugares. Primero la llegada (la primera bandeja en la
## recepción) y después la planta andando (operarios, bandejas en la banda, el camión y la línea 2 tapada o abierta).
## Uso (necesita pantalla o Xvfb): godot --path . --resolution 1280x720 res://tests/capturar_finca.tscn -- <carpeta> [escala]

var site: PlantSite


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://finca"
	var scale := float(args[1]) if args.size() > 1 else float(Settings.get_value("ui_scale"))
	DirAccess.make_dir_recursive_absolute(out)
	get_tree().root.content_scale_factor = scale
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	GameState.money = 40.0
	GameState.quick_test = true
	site = load(GameState.PLANT_SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 40:
		await get_tree().process_frame
	await _shot(out + "/01_llegada.png")
	_look(Vector3(-6.5, 1.7, 4.5), Vector3(-2.0, 1.0, -3.0))
	await _shot(out + "/02_galpon.png")
	# La planta andando: la línea 1 con sus operarios y mejoras, un rato después.
	var p := GameState.plant
	for si in [0, 1, 2, 4]:
		p.lines[0].stations[si].learned = true
		p.hire(0, si)
	for i in 3:
		p.apply_upgrade(0, "operators")
	site._on_plant_changed()
	for i in 600:
		p.tick(0.1)
	for i in 30:
		await get_tree().process_frame
	_look(Vector3(-3.0, 1.75, 2.2), Vector3(2.5, 1.0, -2.0))
	await _shot(out + "/03_linea_andando.png")
	_look(Vector3(1.0, 1.7, 1.2), Vector3(2.5, 1.4, -1.5))
	await _shot(out + "/04_enlatadora.png")
	_look(Vector3(-11.0, 1.7, 0.8), Vector3(-11.5, 1.45, -0.25))
	await _shot(out + "/05_tablero.png")
	_look(Vector3(8.0, 2.2, 3.5), Vector3(16.0, 1.2, -4.5))
	await _shot(out + "/06_patio_de_carga.png")
	_look(Vector3(-9.0, 1.7, -4.4), Vector3(-6.0, 1.0, -7.5))
	await _shot(out + "/07_linea2_tapada.png")
	_look(Vector3(-2.0, 9.0, 16.0), Vector3(0.0, 1.0, -4.0))
	await _shot(out + "/08_finca_desde_afuera.png")
	site.open_board(0)
	for i in 10:
		await get_tree().process_frame
	await _shot(out + "/09_menu_tablero.png")
	site.menus["board"].close()
	site.open_menu("office")
	for i in 10:
		await get_tree().process_frame
	await _shot(out + "/10_menu_oficina.png")
	site.menus["office"].close()
	# La noche en la finca: el resumen de la empresa.
	get_tree().paused = false
	site.end_day_early()
	for i in 20:
		await get_tree().process_frame
	await _shot(out + "/11_resumen_finca.png")
	# La llegada: la noche en la pescadería ofrece la finca.
	get_tree().paused = false
	site.queue_free()
	await get_tree().process_frame
	GameState.game_active = false
	GameState.new_game()
	GameState.quick_test = true
	var p_local := GameState.get_property("local_esperanza")
	p_local["owned"] = true
	p_local["completed"] = true
	p_local["furniture"] = Moderator.SHOP_FURNITURE.duplicate(true)
	p_local["floor"] = "floor_white"
	GameState.unlocked_zones.assign(["barrio", "plaza", "giron", "floridablanca", "noruega"])
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "shop"
	for i in 7:
		GameState.history.append({"day": 49 + i, "weekday": i % 7, "place": "local_esperanza", "mode": "shop",
			"income": 520.0, "expenses": 190.0, "profit": 230.0 + 25.0 * i, "served": 70, "reputation": 5.0})
	GameState.money = 2300.0
	GameState.day = 56
	var shop: Node = load(GameState.get_location_scene_path()).instantiate()
	shop.set("change_scene_on_zone_change", false)
	shop.set("autosave", false)
	add_child(shop)
	for i in 30:
		await get_tree().process_frame
	GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
	for i in 20:
		await get_tree().process_frame
	await _shot(out + "/12_resumen_oferta_finca.png")
	get_tree().call_group("menu_host", "open_menu", "finca")
	for i in 10:
		await get_tree().process_frame
	await _shot(out + "/13_la_finca_en_noruega.png")
	get_tree().quit()


## Pone al jugador en `from` mirando hacia `at` (la cámara de primera persona va en su cabeza).
func _look(from: Vector3, at: Vector3) -> void:
	get_tree().paused = false
	var player: Player = site.player
	player.global_position = from - Vector3(0, 1.6, 0)
	var dir := (at - from).normalized()
	player.rotation.y = atan2(-dir.x, -dir.z)
	player.head.rotation.x = asin(clampf(dir.y, -1.0, 1.0))


func _shot(path: String) -> void:
	for i in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("captura ", path.get_file())
