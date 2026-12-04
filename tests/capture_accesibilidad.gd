extends Node
## Herramienta (Fase 12, Paso 8): capturas de la accesibilidad en la calle: los subtítulos de los sonidos
## importantes ("[Suena el teléfono]") y la paciencia de los clientes con y sin los colores para daltonismo.
## Uso (necesita pantalla o Xvfb):
##   godot --path . --fixed-fps 30 --resolution 1280x800 res://tests/capture_accesibilidad.tscn -- <carpeta>
## Con captura_interfaz=1.2 y captura_idioma=en en el entorno sale como en la Steam Deck, en inglés.

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	GameState.weather = GameState.Weather.SUNNY
	for step in GameState.tutorial:
		GameState.tutorial[step] = true
	GameState.hints_seen.assign(GameState.HINT_IDS)
	GameState.hints_seen.append_array(CustomerSpawner.NEW_TYPE_HINTS.map(func(t: String) -> String: return "ctype_" + t))
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	GameState.time_minutes = 9.0 * 60
	var species := GameState.get_zone_species()
	for s in species:
		site.cart.buy_fish(s)
	site.cart.buy_ice()
	var queue: Array[Customer] = []
	for i in 3:
		var c := site.spawner.spawn_passerby(true, ["habitual", "sancocho", "turista"][i])
		c.position = Vector3(2.0 + i * 1.5, site.spawner.walk_y, site.spawner.sidewalk_z)
		site.spawner.add_to_queue(c, FishOrder.new(species[i % species.size()].id, (i % 3 + 1) as FishOrder.Prep))
		c.max_price_per_kg = 100.0
		queue.append(c)
	for i in 240:
		await get_tree().process_frame
	# Paciencia alta, media y baja: se ve cómo cambia el color.
	var levels := [0.9, 0.5, 0.15]
	for i in queue.size():
		queue[i].max_patience = 1000.0
		queue[i].patience = 1000.0 * levels[i]
	# Desde detrás de la carretilla, como el vendedor.
	var player := site.player
	var cart_pos := site.cart.global_position
	player.global_position = Vector3(cart_pos.x + 0.9, 0.2, cart_pos.z - 1.4)
	var target := Vector3(cart_pos.x + 0.6, 1.3, cart_pos.z + 1.6)
	var d := target - player.head.global_position
	player.rotation = Vector3(0, atan2(-d.x, -d.z), 0)
	player.head.rotation = Vector3(atan2(d.y, Vector2(d.x, d.z).length()), 0, 0)
	player.set_third_person(false)
	player.interactor.set_process(false)
	player.interactor.set_physics_process(false)
	site.hud.clear_toasts()
	# 1. Sin la opción de daltonismo; 2. con ella y con los subtítulos.
	Settings.set_value("colorblind", false)
	for i in 20:
		await get_tree().process_frame
	_save("1_paciencia_colores_normales")
	Settings.set_value("colorblind", true)
	Settings.set_value("subtitles", true)
	Audio.play("whistle")
	Audio.play("phone")
	for i in 20:
		await get_tree().process_frame
	_save("2_daltonismo_y_subtitulos")
	get_tree().quit()


func _save(shot: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
