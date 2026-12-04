extends Node
## Herramienta (Fase 15): la mayor empresa de Noruega. El muelle con la flota y las jaulas, la exportadora con el barco
## de carga, la oficina con la flota y la exportadora, la noche polar con la aurora, la ventana de vender la empresa y
## la escena del final.
## Uso (necesita pantalla o Xvfb): godot --path . --resolution 1280x720 res://tests/capturar_final.tscn -- <carpeta> [escala]

var site: PlantSite


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://final"
	var scale := float(args[1]) if args.size() > 1 else float(Settings.get_value("ui_scale"))
	DirAccess.make_dir_recursive_absolute(out)
	get_tree().root.content_scale_factor = scale
	GameState.game_active = false
	GameState.new_game()
	GameState.quick_test = true
	PerformanceTest.prepare_full_finca()
	var p := GameState.plant
	p.manager = true
	p.partners = 12
	GameState.money = 3.0e7
	GameState.lifetime["company_earned"] = 9.0e7
	site = load(GameState.PLANT_SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 40:
		await get_tree().process_frame
	_look(Vector3(-4.0, 4.0, -42.0), Vector3(-26.0, 0.0, -66.0))
	await _shot(out + "/01_muelle_flota_y_jaulas.png")
	_look(Vector3(12.0, 2.5, -48.0), Vector3(2.0, 1.0, -63.0))
	await _shot(out + "/02_barco_de_carga.png")
	_look(Vector3(27.0, 1.7, -16.0), Vector3(27.0, 1.5, -36.0))
	await _shot(out + "/03_la_exportadora.png")
	site.open_menu("office")
	for i in 6:
		await get_tree().process_frame
	var scrolls: Array[Node] = (site.menus["office"] as Node).find_children("*", "ScrollContainer", true, false)
	for sc in scrolls:
		if (sc as ScrollContainer).is_visible_in_tree() and sc.name != "PanelScroll":
			(sc as ScrollContainer).scroll_vertical = 100000
	for i in 6:
		await get_tree().process_frame
	await _shot(out + "/04_oficina_flota_y_exportadora.png")
	site.menus["office"].close()
	# La noche polar (el día 89): menos luz, la aurora y en la barra "Despejado" con la temporada.
	var day_before := GameState.day
	GameState.day = 89
	GameState.weather = GameState.Weather.SUNNY
	p.season = GameState.plant_season_effects(89)
	site._apply_season_look()
	_look(Vector3(-17.0, 3.0, -40.0), Vector3(-15.0, 40.0, -150.0))
	site.hud._update_status()
	await _shot(out + "/05_noche_polar_aurora.png")
	GameState.day = day_before
	p.season = {}
	site._apply_season_look()
	# La noche: vender la empresa y el final.
	get_tree().paused = false
	site.end_day_early()
	for i in 20:
		await get_tree().process_frame
	await _shot(out + "/06_resumen_con_vender.png")
	get_tree().call_group("menu_host", "open_menu", "sell")
	for i in 10:
		await get_tree().process_frame
	await _shot(out + "/07_vender_la_empresa.png")
	site.menus["sell"].close()
	GameState.company["final"] = true
	GameState.company["final_pending"] = true
	get_tree().call_group("menu_host", "open_menu", "ending")
	for i in 30:
		await get_tree().process_frame
	await _shot(out + "/08_el_final.png")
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
