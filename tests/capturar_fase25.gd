extends Node
## Herramienta (Fase 25): capturas de lo que hay que leer en la interfaz: la tarjeta "Fila" con cuatro clientes y uno
## regateando, en la carretilla, mirando a la fila y de espaldas a ella (los globos 3D tapados o fuera de la vista).
## Uso (necesita pantalla o Xvfb): godot --path . --resolution 1280x800 res://tests/capturar_fase25.tscn -- <carpeta>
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
	var preps := [FishOrder.Prep.WHOLE, FishOrder.Prep.CLEAN, FishOrder.Prep.FILLET, FishOrder.Prep.WHOLE, FishOrder.Prep.CLEAN]
	var species := ["mojarra", "bocachico", "cachama", "pargo", "mojarra"]
	for i in 5:
		var c := site.spawner.spawn_passerby(true, ["habitual", "regateador", "sancocho", "habitual", "turista"][i])
		c.position = Vector3(2.4 + i * 1.2, site.spawner.walk_y, site.spawner.sidewalk_z)
		site.spawner.add_to_queue(c, FishOrder.new(species[i], preps[i]))
	await _frames(60)
	var first: Customer = site.spawner.queue[0]
	var fish := FishItem.create(GameState.get_species("mojarra"), 1.0, 100.0)
	site.add_child(fish)
	first.start_haggle(fish, 9.5, 7.6, 0.0)
	_look(player, Vector3(0, 0.2, 2.6), 180.0, -20.0)
	site._on_objective_tick()
	await _frames(20)
	_save("1_fila_mirando")
	# De espaldas a la fila: los globos no se ven, la tarjeta sí.
	_look(player, Vector3(0, 0.2, 2.6), 0.0, -10.0)
	await _frames(20)
	_save("2_fila_de_espaldas")
	# 3. La pausa con "Cerrar el día ahora".
	var pause: Node = site.get_node_or_null("PauseMenu")
	if pause:
		pause.call("open")
		await _frames(15)
		_save("3_pausa_cerrar_dia")
		pause.call("resume")
	site.queue_free()
	await _frames(5)
	# 4. La finca: mirando la estación que no da abasto (el aviso de la interfaz lo dice).
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	var plant_site: PlantSite = load(GameState.PLANT_SCENE).instantiate()
	plant_site.change_scene_on_zone_change = false
	plant_site.autosave = false
	add_child(plant_site)
	await _frames(30)
	var p := GameState.plant
	for st: Plant.Station in p.lines[0].stations:
		if not st.machine:
			st.operator = true
	var slow := p.slow_station(0)
	var view: PlantLineView = plant_site.line_views[0]
	if slow >= 0:
		var target: Node3D = view.stations[slow]
		var pl := plant_site.player
		pl.global_position = target.global_position + target.global_transform.basis.z * 1.6
		pl.look_at(Vector3(target.global_position.x, pl.global_position.y, target.global_position.z), Vector3.UP)
		pl.head.rotation = Vector3(deg_to_rad(-25.0), 0, 0)
	await _frames(30)
	_save("4_finca_no_da_abasto")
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
