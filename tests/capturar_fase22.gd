extends Node
## Herramienta (Fase 22): capturas para el jurado de accesibilidad y del paso al segundo acto: la pizarra con sus
## palabras (P-27), un subtítulo que dice qué pasa y la mira grande sobre el pescado marcado (P-60, P-45, P-75), y el
## resumen con la tarjeta de la finca (P-62).
## Uso (necesita pantalla o Xvfb): godot --path . --resolution 1280x800 res://tests/capturar_fase22.tscn -- <carpeta>
## Con captura_interfaz=1.2 y captura_idioma=en sale como en la Steam Deck, en inglés.

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(_out)
	GameState.game_active = false
	GameState.new_game()
	GameState.weather = GameState.Weather.SUNNY
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site.spawner.auto_spawn = false
	var player := site.player
	await _frames(30)
	for id in ["bocachico", "mojarra", "cachama", "pargo", "bocachico", "cachama"]:
		site.cart.buy_fish(GameState.get_species(id))
	site.cart.buy_ice()
	GameState.prices_reviewed = true
	for step in ["bought", "prices", "prepared", "sold"]:
		GameState.mark_tutorial(step)
	# 1. La pizarra: un precio justo, uno algo caro y uno muy caro.
	var zone_species := GameState.get_zone_species()
	for i in mini(3, zone_species.size()):
		var s: FishSpecies = zone_species[i]
		GameState.set_sell_price(s.id, GameState.get_reference_price(s.id) * [1.0, 1.1, 1.4][i])
	site.open_menu("prices")
	await _frames(15)
	_save("1_pizarra_palabras")
	# 1b. La misma pizarra con los colores para daltonismo.
	Settings.set_value("colorblind", true)
	site.menus["prices"].refresh()
	await _frames(10)
	_save("1b_pizarra_daltonismo")
	Settings.set_value("colorblind", false)
	site.menus["prices"].close()
	get_tree().paused = false
	await _frames(5)
	# 2. Subtítulos encendidos y grandes, la mira al 175 % y el pescado del pedido marcado.
	Settings.set_value("subtitles", true)
	Settings.set_value("subtitle_size", 1.25)
	Settings.set_value("crosshair_size", 1.75)
	var c := site.spawner.spawn_passerby(true, "habitual")
	c.position = Vector3(2.4, site.spawner.walk_y, site.spawner.sidewalk_z)
	site.spawner.add_to_queue(c, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	_look(player, Vector3(0, 0.2, 2.6), 180.0, -24.0)
	site._on_objective_tick()
	Audio.play("phone", -4.0, 0.0, 0.05, 1.0, "SFX", "CAPTION_PHONE_DELIVERY")
	await _frames(20)
	_save("2_subtitulo_mira_marca")
	# 3. El resumen con la oferta de la finca en su tarjeta.
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = Moderator.SHOP_FURNITURE.duplicate(true)
	GameState.unlocked_zones.assign(["barrio", "plaza", "noruega"])
	GameState.money = 3200.0
	GameState.stats["reputation_start"] = GameState.reputation
	GameState.end_day()
	await _frames(20)
	_save("3_resumen_tarjeta_finca")
	get_tree().quit()


func _look(player: Player, at: Vector3, yaw: float, pitch: float) -> void:
	player.global_position = at
	player.rotation = Vector3(0, deg_to_rad(yaw), 0)
	player.head.rotation = Vector3(deg_to_rad(pitch), 0, 0)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _save(shot: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
