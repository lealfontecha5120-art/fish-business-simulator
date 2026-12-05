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
		site.spawner.add_to_queue(c, FishOrder.new(species[i], preps[i]), 2 if i % 2 == 1 else 1)
	await _frames(60)
	var first: Customer = site.spawner.queue[1]
	var fish := FishItem.create(GameState.get_species("bocachico"), 1.0, 100.0)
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
	# 3b. La pescadería abierta, con clientes en la fila: la tarjeta también sale ahí.
	GameState.game_active = false
	GameState.new_game()
	var prop := GameState.get_property("local_esperanza")
	prop["owned"] = true
	prop["completed"] = true
	prop["furniture"] = Moderator.SHOP_FURNITURE.duplicate(true)
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "shop"
	GameState.reputation = 4.5
	var shop: Node = load(GameState.get_location_scene_path()).instantiate()
	shop.set("change_scene_on_zone_change", false)
	shop.set("autosave", false)
	add_child(shop)
	await _frames(40)
	var spawner := shop.get("shop") as CustomerSpawner
	if spawner:
		spawner.auto_spawn = false
		for i in 3:
			var sc := spawner.spawn_passerby(true, ["habitual", "chef", "sancocho"][i])
			spawner.add_to_queue(sc, FishOrder.new(["mojarra", "bocachico", "cachama"][i], FishOrder.Prep.FILLET), 1 + i % 2)
		await _frames(60)
		_save("3b_pescaderia_fila")
	shop.queue_free()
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
	var pl := plant_site.player
	var view: PlantLineView = plant_site.line_views[0]
	# 4a. Antes de la primera caja, lejos: la flecha dorada sobre la estación que hay que trabajar.
	var target := plant_site.get_objective_target()
	if target:
		pl.global_position = target.global_position + Vector3(6.0, 0.0, 4.0)
		pl.look_at(Vector3(target.global_position.x, pl.global_position.y, target.global_position.z), Vector3.UP)
		pl.head.rotation = Vector3(deg_to_rad(-12.0), 0, 0)
	plant_site._on_objective_tick()
	await _frames(30)
	_save("4_finca_flecha_primera_caja")
	# 4b. Con operarios y trabajo acumulado en la estación que marca el paso: el aviso dice "No da abasto".
	for st: Plant.Station in p.lines[0].stations:
		if not st.machine:
			st.operator = true
	var slow := p.slow_station(0)
	if slow >= 0:
		var tray: Dictionary = p.lines[0].stations[0].queue[0].duplicate(true) if not p.lines[0].stations[0].queue.is_empty() else {}
		for k in 3:
			p.lines[0].stations[slow].queue.append(tray.duplicate(true))
		var station: Node3D = view.stations[slow]
		pl.global_position = station.global_position + station.global_transform.basis.z * 1.6
		pl.look_at(Vector3(station.global_position.x, pl.global_position.y, station.global_position.z), Vector3.UP)
		pl.head.rotation = Vector3(deg_to_rad(-25.0), 0, 0)
	await _frames(30)
	_save("5_finca_no_da_abasto")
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
