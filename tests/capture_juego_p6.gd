extends Node
## Capturas del Paso 6 dentro del juego (para la revisión): las manos trabajando en la tabla de la
## carretilla, el contorno de lo que se mira (la carretilla y un pescado), un cliente regateando y
## las palomas volando.
## Uso: godot --path . res://tests/capture_juego_p6.tscn -- <carpeta>

var _out := "user://"


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_out = args[0]
	Settings.use_tool_defaults()
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	GameState.weather = GameState.Weather.SUNNY
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	var player := site.player
	var cart := site.cart
	var spawner := site.spawner
	spawner.auto_spawn = false
	GameState.time_minutes = 9.5 * 60
	var species := GameState.get_zone_species()
	for s in species:
		for i in 2:
			cart.buy_fish(s)
	cart.buy_ice()
	# Un cliente regateando con su pescado en la mano.
	var haggler := spawner.spawn_passerby(true, "regateador")
	haggler.position = Vector3(1.5, spawner.walk_y, spawner.sidewalk_z)
	spawner.add_to_queue(haggler, FishOrder.new(species[0].id, FishOrder.Prep.WHOLE))
	haggler.max_price_per_kg = 100.0
	var hf := FishItem.create(species[0], species[0].average_weight(), 95.0)
	site.add_child(hf)
	hf.add_step(FishOrder.Step.PACK)
	player.interactor.grab(hf)
	player.interactor.give_to(haggler)
	# Un pescado en la tabla.
	var fish: FishItem = cart.get_fish()[0]
	player.interactor.grab(fish)
	player.interactor.give_to(site.board)
	for i in 40:
		await get_tree().process_frame
	# El contorno y las manos se ponen a mano (sin ratón no hay a qué mirar ni clic sostenido).
	player.interactor.set_process(false)
	player.interactor.set_physics_process(false)
	var hands := player.fp_camera.get_node("Hands") as FpHands
	hands.set_process(false)
	# 1) Manos con cada herramienta de la tabla, parado junto a la tabla como al trabajar.
	var board_at := site.board.global_position
	_view(player, Vector3(board_at.x, 0.2, board_at.z - 0.75), 180.0, -48.0)
	for t in [FpHands.Tool.SCALER, FpHands.Tool.KNIFE, FpHands.Tool.CLEAVER]:
		hands._set_tool(t)
		hands._shown = 1.0
		hands.visible = true
		for i in 12:
			hands._phase += 0.35
			hands._pose()
			# Al escamar saltan las escamas de verdad (la tabla trabaja mientras se captura).
			if t == FpHands.Tool.SCALER and site.board.fish and site.board.needs_work():
				site.board.work(0.05)
			await get_tree().process_frame
		_save("juego_manos_%s" % FpHands.Tool.keys()[t].to_lower())
	hands.visible = false
	# 2) Contorno en la carretilla y en el pescado de la tabla.
	player.interactor.outline.set_target(cart)
	_view(player, Vector3(1.6, 0.2, 3.4), 150.0, -22.0)
	await _frames(10)
	_save("juego_contorno_carretilla")
	player.interactor.outline.set_target(site.board.fish)
	_view(player, Vector3(board_at.x, 0.2, board_at.z - 0.9), 180.0, -45.0)
	await _frames(10)
	_save("juego_contorno_pescado")
	player.interactor.outline.set_target(null)
	# 3) El cliente regateando, de frente (desde donde mira él) y un poco de lado.
	var front := -haggler.global_basis.z
	front.y = 0.0
	front = front.normalized() if front.length() > 0.01 else Vector3.FORWARD
	var at := haggler.global_position + front * 2.0 + front.cross(Vector3.UP) * 0.6
	at.y = 0.2
	var to := haggler.global_position - at
	_view(player, at, rad_to_deg(atan2(-to.x, -to.z)), -4.0)
	await _frames(20)
	_save("juego_regateo")
	# 4) Las palomas del barrio: suben en vertical y se van a lo largo de la calle.
	_view(player, Vector3(-18.0, 0.2, -1.6), 0.0, -12.0)
	await _frames(20)
	_save("juego_palomas_suelo")
	if site.birds:
		# El vuelo se avanza a mano (pasos de 0,05 s): así la captura no depende de la velocidad del PC.
		site.birds.set_process(false)
		for b in site.birds._birds:
			site.birds._take_off(b, Vector3(-18.0, 0.2, -1.6))
		_view(player, Vector3(-18.0, 0.2, -0.6), 0.0, 24.0)
		for i in 8:
			site.birds._process(0.05)
		await _frames(3)
		_save("juego_palomas_suben")
		for i in 24:
			site.birds._process(0.05)
		await _frames(3)
		_save("juego_palomas_vuelan")
	get_tree().quit()


func _view(player: Player, pos: Vector3, yaw_deg: float, pitch_deg: float) -> void:
	player.global_position = pos
	player.rotation = Vector3(0, deg_to_rad(yaw_deg), 0)
	player.head.rotation = Vector3(deg_to_rad(pitch_deg), 0, 0)
	player.set_third_person(false)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _save(shot: String) -> void:
	var path := _out.path_join("%s.png" % shot)
	get_viewport().get_texture().get_image().save_png(path)
	print("Captura: ", path)
