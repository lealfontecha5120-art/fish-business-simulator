extends Node
## Herramienta (Fase 12, G2): ¿cuánto cuesta la primera vez que aparece cada efecto? En el barrio, ya
## acomodado, hace salir uno por uno lo que aparece mientras se juega (el primer pescado, un cliente, los
## destellos, el confeti, el dinero que sube, la flecha dorada, el contorno de lo que se mira, las manos con
## la herramienta y la lluvia) frente a la cámara, y cuenta las compilaciones de sombreadores que se hacen
## al dibujarlo (en un PC, cada una es un tirón la primera vez) y el cuadro más lento de los que siguen.
## Desde G2 entra al lugar como el juego (LoadingScreen: carga en segundo plano y precalentado con Warmup);
## con "directo" entra como antes de G2 (sin precalentar), para comparar.
## Uso (con pantalla o Xvfb):
##   godot --path . --resolution 1280x720 --fixed-fps 60 res://tests/medir_efectos.tscn -- [lugar] [calidad] [directo]

const QUALITY_NAMES: Array[String] = ["bajo", "medio", "alto", "ultra"]
const FRAMES_AFTER := 6

var _site: WorkSite


func _ready() -> void:
	Settings.use_tool_defaults()
	seed(11)
	var args := OS.get_cmdline_user_args()
	var place: String = args[0] if args.size() > 0 else "barrio"
	Settings.values["quality"] = maxi(QUALITY_NAMES.find(args[1] if args.size() > 1 else "medio"), 0)
	var direct := args.size() > 2 and args[2] == "directo"
	GameState.game_active = false
	GameState.new_game()
	GameState.money = 2000.0
	GameState.weather = GameState.Weather.SUNNY
	GameState.zone_id = place
	var path := GameState.get_zone(place).scene_path
	if direct:
		_site = load(path).instantiate()
	else:
		var packed: PackedScene = await LoadingScreen.load_in_background(get_tree(), path)
		_site = packed.instantiate()
	_site.change_scene_on_zone_change = false
	_site.autosave = false
	add_child(_site)
	_site.spawner.auto_spawn = false
	if not direct:
		await get_tree().process_frame
		await get_tree().process_frame
		await LoadingScreen.warm_up(get_tree(), _site)
	var player := _site.player
	player.input_enabled = false
	player.global_position = Vector3(0, 0.2, 3.3)
	player.rotation = Vector3(0, PI, 0)
	player.head.rotation = Vector3(deg_to_rad(-22.0), 0, 0)
	# Que la escena se acomode: lo de la entrada ya se cuenta en tests/medir_carga.tscn.
	for i in 150:
		await get_tree().process_frame
	var cam := player.get_active_camera()
	var front := cam.global_position - cam.global_basis.z * 2.0
	var results: PackedStringArray = []
	results.append(await _measure_turn(player))
	results.append(await _measure("pescado", func() -> void:
		_site.cart.buy_fish(GameState.get_species("mojarra"))
		_site.cart.buy_fish(GameState.get_species("bagre"))))
	results.append(await _measure("cliente", func() -> void:
		var c := _site.spawner.spawn_passerby(true, "restaurantero")
		c.global_position = front + Vector3(0.8, -1.6, 0.0)))
	results.append(await _measure("destellos", func() -> void:
		var p := AmbientFx.sparkle(Color.WHITE)
		_site.add_child(p)
		p.global_position = front))
	results.append(await _measure("confeti", func() -> void:
		var p := AmbientFx.confetti()
		_site.add_child(p)
		p.global_position = front))
	results.append(await _measure("dinero", func() -> void:
		MoneyPopup.spawn(_site, front, "+$4.96")))
	results.append(await _measure("flecha", func() -> void:
		var arrow := GuideArrow.new()
		_site.add_child(arrow)
		arrow.point_at(_site.cart)))
	results.append(await _measure("contorno", func() -> void:
		player.interactor.outline.set_target(_site.cart)))
	results.append(await _measure("manos", func() -> void:
		var fish: FishItem = _site.cart.get_fish()[0]
		player.interactor.grab(fish)
		player.interactor.give_to(_site.board)
		player.head.rotation = Vector3(deg_to_rad(-40.0), 0, 0)
		player.global_position = Vector3(-0.42, 0.2, 4.15)
		player.interactor.auto_work_target = _site.board))
	results.append(await _measure("lluvia", func() -> void:
		GameState.weather = GameState.Weather.RAIN
		var cycle := _site.get_node_or_null("DayCycle")
		if cycle:
			cycle.apply_weather()))
	var total := 0
	for line in results:
		total += int(line.get_slice("al dibujar ", 1).get_slice(",", 0))
	print("EFECTOS %s (%s, %s, %s): %s · en total al dibujar %d" % [place, QUALITY_NAMES[int(Settings.values["quality"])],
		"directo" if direct else "pantalla de carga", RenderingServer.get_current_rendering_method(), " · ".join(results), total])
	get_tree().quit()


## Una vuelta entera mirando alrededor (12 cuadros de 30°): lo de la escena que no se veía desde la entrada.
func _measure_turn(player: Player) -> String:
	var draw := int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW))
	var surface := int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE))
	var worst := 0.0
	var last := Time.get_ticks_usec()
	var yaw := player.rotation.y
	for i in 12:
		player.rotation.y = yaw + deg_to_rad(30.0 * (i + 1))
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		worst = maxf(worst, (now - last) / 1000.0)
		last = now
	return "vuelta (al dibujar %d, al preparar %d, cuadro más lento %.0f ms)" % [
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW)) - draw,
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE)) - surface, worst]


func _measure(name: String, spawn: Callable) -> String:
	var draw := int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW))
	var surface := int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE))
	spawn.call()
	var worst := 0.0
	var last := Time.get_ticks_usec()
	for i in FRAMES_AFTER:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		worst = maxf(worst, (now - last) / 1000.0)
		last = now
	return "%s (al dibujar %d, al preparar %d, cuadro más lento %.0f ms)" % [name,
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW)) - draw,
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE)) - surface, worst]
