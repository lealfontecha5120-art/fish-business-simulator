extends Node
## Herramienta (Fase 12, Paso 2): capturas de la primera hora en el barrio, el día 1.
## 1. el comienzo (objetivo con el avance de la guía y la ayuda de teclas completa);
## 2. la flecha dorada sobre el mayorista cuando el jugador no avanza;
## 3. la primera venta (confeti y aviso);
## 4. una explicación de la primera vez (a un cliente le pareció caro);
## 5. el día 2 con la ayuda recogida; 6. "Cómo jugar" con "Su primer día".
## (La flecha en la plaza, bajo el techo del mercado: tests/capture_flecha_plaza.tscn.)
## Uso (necesita pantalla o Xvfb): godot --path . --fixed-fps 30 res://tests/capture_primera_hora.tscn -- <carpeta>

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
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
	# 1. Comienzo: mirando la carretilla, sin pescado.
	_look(player, Vector3(0, 0.2, 3.3), 180.0, -14.0)
	await _frames(20)
	_save("1_comienzo")
	# 2. Perdido: de espaldas al mayorista unos segundos; la flecha lo señala.
	for i in int(DaySite.LOST_SECONDS_DAY1 / 0.3) + 2:
		site._on_objective_tick()
	var wholesaler: Node3D = site.get_node("Wholesaler")
	_look(player, Vector3(-4, 0.2, 4.6), _yaw_to(Vector3(-4, 0, 4.6), wholesaler.global_position), 2.0)
	await _frames(20)
	_save("2_flecha_mayorista")
	# 3. Primera venta: el primer cliente compra un bocachico entero.
	for id in ["bocachico", "mojarra", "cachama", "bocachico"]:
		site.cart.buy_fish(GameState.get_species(id))
	site.cart.buy_ice()
	GameState.prices_reviewed = true
	GameState.mark_tutorial("prices")
	var c := site.spawner.spawn_passerby(true, "habitual")
	c.position = Vector3(2.4, site.spawner.walk_y, site.spawner.sidewalk_z)
	site.spawner.add_to_queue(c, FishOrder.new("bocachico", FishOrder.Prep.WHOLE))
	# Del lado del jugador, con el cliente a la derecha de la sombrilla (así no lo tapa).
	_look(player, Vector3(1.0, 0.2, 2.2), 172.0, 9.0)
	await _frames(20)
	var fish: FishItem = site.cart.get_fish().filter(func(f: FishItem) -> bool: return f.species.id == "bocachico")[0]
	fish.add_step(FishOrder.Step.PACK)
	GameState.mark_tutorial("prepared")
	site.spawner._sell_fish(c, fish, 2.95, 0.3)
	# Con --fixed-fps 30: unos 0,4 s después de la venta, cuando el confeti está arriba.
	await _frames(12)
	_save("3_primera_venta")
	# 4. Explicación de la primera vez: a un cliente le pareció caro.
	await get_tree().create_timer(6.5).timeout
	GameState.hint_once("too_expensive")
	await _frames(10)
	_save("4_explicacion_caro")
	# 5. Día 2: la ayuda de teclas recogida.
	GameState.day = 2
	GameState.tutorial = {"bought": true, "prices": true, "prepared": true, "sold": true, "day_done": true}
	GameState.day_started.emit(2)
	await get_tree().create_timer(6.5).timeout
	_look(player, Vector3(0, 0.2, 3.3), 180.0, -14.0)
	await _frames(20)
	_save("5_dia2_ayuda_recogida")
	# 6. Cómo jugar.
	var pause: Node = site.get_node("PauseMenu")
	pause.open()
	pause._open_how_to()
	await _frames(12)
	_save("6_como_jugar")
	get_tree().quit()


func _look(player: Player, at: Vector3, yaw: float, pitch: float) -> void:
	player.global_position = at
	player.rotation = Vector3(0, deg_to_rad(yaw), 0)
	player.head.rotation = Vector3(deg_to_rad(pitch), 0, 0)


## Giro (grados) para mirar desde `from` hacia `to` (la cámara mira hacia -Z).
func _yaw_to(from: Vector3, to: Vector3) -> float:
	var d := to - from
	return rad_to_deg(atan2(-d.x, -d.z))


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _save(shot: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
