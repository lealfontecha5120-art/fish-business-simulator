extends Node
## Herramienta (Fase 19): capturas en secuencia de cada acción del trabajo, para el jurado de "sensación de juego".
## De cada acción: el cuadro de antes y los cuadros 1, 4 y 10 después (a 30 cuadros por segundo: 0,03, 0,13 y 0,33 s).
## Las que se hacen manteniendo pulsado (escamar, trabajar una estación) repiten el trabajo en cada cuadro.
## Uso (necesita pantalla o Xvfb): godot --path . --fixed-fps 30 --resolution 1280x720 res://tests/capturar_fase19.tscn
## -- <carpeta>

const FRAMES := [1, 4, 10]
var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(_out)
	await _act1()
	await _act2()
	get_tree().quit()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _grab(shot: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)


## Una acción de una vez (cobrar, terminar un paso): el cuadro de antes y los de después.
func _seq(shot: String, action: Callable) -> void:
	await _grab(shot + "_00_antes")
	action.call()
	var done := 0
	for f: int in FRAMES:
		await _frames(f - done)
		done = f
		await _grab("%s_%02d" % [shot, f])


## Una acción que se hace manteniendo pulsado: el trabajo se repite en cada cuadro.
func _seq_hold(shot: String, work: Callable) -> void:
	await _grab(shot + "_00_antes")
	var done := 0
	for f: int in FRAMES:
		while done < f:
			work.call()
			await get_tree().process_frame
			done += 1
		await _grab("%s_%02d" % [shot, f])


func _look_player(player: Player, at: Vector3, yaw: float, pitch: float) -> void:
	player.global_position = at
	player.rotation = Vector3(0, deg_to_rad(yaw), 0)
	player.head.rotation = Vector3(deg_to_rad(pitch), 0, 0)


func _act1() -> void:
	GameState.game_active = false
	GameState.new_game()
	GameState.weather = GameState.Weather.SUNNY
	GameState.mark_tutorial("sold")
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site.spawner.auto_spawn = false
	await _frames(30)
	site.hud.visible = false
	var board: CuttingBoard = site.board
	site.cart.buy_fish(GameState.get_species("bocachico"))
	var c: Customer = site.spawner.spawn_passerby(true, "habitual")
	c.position = Vector3(2.4, site.spawner.walk_y, site.spawner.sidewalk_z)
	site.spawner.add_to_queue(c, FishOrder.new("bocachico", FishOrder.Prep.CLEAN))
	var fish: FishItem = site.cart.get_fish()[0]
	site.player.interactor.grab(fish)
	site.player.interactor.give_to(board)
	var bp := board.global_position
	_look_from(site.player, bp + Vector3(0.0, 1.45, 1.35), bp + Vector3(0, 0.05, 0))
	await _frames(20)
	await _seq_hold("1_escamar", func() -> void: board.work(1.0 / 30.0))
	await _seq("2_paso_terminado", func() -> void:
		board.work(board.step_duration(board.get_current_step()) * 1.01))
	while board.needs_work():
		board.work(board.step_duration(board.get_current_step()) * 1.01)
	await _frames(15)
	# El pescado listo se saca de la tabla sin dejarlo en la mano (la venta lo borra).
	var ready := board.fish
	board.secondary_interact(site.player)
	site.player.interactor.drop()
	_look_player(site.player, Vector3(0.6, 0.2, 2.6), 160.0, -14.0)
	await _frames(10)
	await _seq("3_cobrar", func() -> void: site.spawner._sell_fish(c, ready, 2.5, 0.25))
	var trash := site.get_node_or_null("TrashCan") as TrashCan
	if trash:
		var spoiled := FishItem.create(GameState.get_species("mojarra"), 0.5, 5.0)
		site.add_child(spoiled)
		var tp := trash.global_position
		_look_from(site.player, tp + Vector3(0.0, 1.8, 2.3), tp + Vector3(0, 0.6, 0))
		await _frames(10)
		# Se agarra justo antes de botarlo (el jurado: al mover al jugador más de 2,5 m, el pescado se soltaba solo y
		# en las capturas no pasaba nada).
		await _seq("4_botar", func() -> void:
			site.player.interactor.grab(spoiled)
			site.player.interactor.give_to(trash))
	get_tree().paused = false
	site.queue_free()
	await _frames(5)


func _look_from(player: Player, from: Vector3, at: Vector3) -> void:
	get_tree().paused = false
	player.global_position = from - Vector3(0, 1.6, 0)
	var dir := (at - from).normalized()
	player.rotation.y = atan2(-dir.x, -dir.z)
	player.head.rotation.x = asin(clampf(dir.y, -1.0, 1.0))


func _act2() -> void:
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	GameState.money = 40.0
	GameState.quick_test = true
	var site: PlantSite = load(GameState.PLANT_SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await _frames(40)
	site.hud.visible = false
	var v0: PlantLineView = site.line_views[0]
	var station: PlantStation = v0.stations[0]
	var at := station.global_position
	_look_from(site.player, at + Vector3(0.0, 1.7, 1.3), at + Vector3(0, 1.0, 0))
	await _frames(15)
	await _seq_hold("5_finca_trabajar_a_mano", func() -> void: station.work(1.0 / 30.0))
	await _seq("6_finca_bandeja_terminada", func() -> void: site.on_manual_tray_done(station))
	var packing: PlantStation = v0.stations[4]
	var pat := packing.global_position
	# Que se vean la estación de empaque y el letrero del cuarto frío, que es lo que salta (el jurado no lo veía).
	var cold: Vector3 = v0.cold_label.global_position if v0.cold_label else pat
	var mid := (pat + cold) * 0.5
	_look_from(site.player, mid + Vector3(0.0, 2.2, 3.6), mid + Vector3(0, 0.9, 0))
	await _frames(15)
	await _seq("7_finca_empacar_caja", func() -> void: site.on_manual_tray_done(packing))
	var machine: PlantStation = v0.stations[v0.data.machine_station]
	var mat := machine.global_position
	_look_from(site.player, mat + Vector3(0.0, 1.9, 2.0), mat + Vector3(0, 1.6, 0))
	await _frames(15)
	v0._last_machine_fx = 0
	await _seq("8_finca_maquina_termina", func() -> void: v0.on_machine_done())
	await _frames(15)
	await _seq("9_finca_minijuego_acierto", func() -> void: site.on_machine_hit(machine))
	var truck_at := site.truck.global_position
	_look_from(site.player, truck_at + Vector3(-3.5, 2.4, 3.5), truck_at + Vector3(0, 2.2, 0))
	await _frames(15)
	await _seq("10_finca_camion_paga", func() -> void: site._on_sold(1876.95, 92))
	get_tree().paused = false
	site.queue_free()
	await _frames(5)
