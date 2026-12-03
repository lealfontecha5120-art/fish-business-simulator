extends Node
## Herramienta (Fase 12, Paso 3): capturas de la respuesta del trabajo diario.
## 1. un paso terminado en la tabla (chispitas y saltito); 2. empacado, con el peso;
## 3. la mejor venta del día; 4. el minijuego de precisión con un acierto (puntos ● ○ ○).
## Uso (necesita pantalla o Xvfb): godot --path . --fixed-fps 30 res://tests/capture_trabajo.tscn -- <carpeta>

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	GameState.game_active = false
	GameState.new_game()
	GameState.weather = GameState.Weather.SUNNY
	GameState.mark_tutorial("sold")
	GameState.prices_reviewed = true
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site.spawner.auto_spawn = false
	var player := site.player
	await _frames(30)
	for id in ["bocachico", "mojarra", "cachama"]:
		site.cart.buy_fish(GameState.get_species(id))
	site.cart.buy_ice()
	var c := site.spawner.spawn_passerby(true, "habitual")
	c.position = Vector3(0.6, site.spawner.walk_y, site.spawner.sidewalk_z)
	site.spawner.add_to_queue(c, FishOrder.new("bocachico", FishOrder.Prep.CLEAN))
	var fish: FishItem = site.cart.get_fish().filter(func(f: FishItem) -> bool: return f.species.id == "bocachico")[0]
	player.interactor.grab(fish)
	player.interactor.give_to(site.board)
	_look(player, Vector3(0, 0.2, 3.2), 180.0, -30.0)
	await _frames(20)
	# 1. Escamado: chispitas plateadas y saltito.
	site.board.work(site.board.step_duration(FishOrder.Step.SCALE) * 1.01)
	await _frames(4)
	_save("1_paso_terminado")
	# 2. Eviscerado y empacado: se ve cuánto pesa.
	site.board.work(site.board.step_duration(FishOrder.Step.GUT) * 1.01)
	await _frames(10)
	site.board.work(site.board.step_duration(FishOrder.Step.PACK) * 1.01)
	await _frames(8)
	_save("2_empacado_peso")
	# 3. La mejor venta del día (después de tres ventas chicas).
	for amount in [2.0, 2.5, 1.8]:
		site.cart.buy_fish(GameState.get_species("mojarra"))
		site.spawner._sell_fish(site.spawner.spawn_passerby(true), site.cart.get_fish()[0], amount, 0.0)
	await _frames(40)
	_look(player, Vector3(1.0, 0.2, 2.2), 172.0, 12.0)
	site.cart.buy_fish(GameState.get_species("bocachico"))
	site.hud.clear_toasts()  # los avisos de las ventas chicas van en fila: que se vea el de la mejor venta
	site.spawner._sell_fish(c, site.cart.get_fish()[0], 9.5, 0.8)
	await _frames(8)
	_save("3_mejor_venta")
	remove_child(site)
	site.queue_free()
	# 4. Minijuego de la tubería en el local, con un acierto.
	GameState.new_game()
	GameState.money = 2000.0
	var local: RenovationSite = load("res://world/renovation/local_esperanza.tscn").instantiate()
	local.autosave = false
	add_child(local)
	await _frames(30)
	(local.get_node("Mess/Pipe") as RenoObject).interact(local.player)
	var game: TimingMinigame = local.menus["minigame"]
	await _frames(4)
	game.press(game.zone_center)
	await _frames(4)
	_save("4_minijuego")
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
