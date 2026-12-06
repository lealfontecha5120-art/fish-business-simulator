extends Node
## Herramienta (Fase 27): las caras de las personas y el fondo de Girón.
## Saca:
## - 1_retrato_<expresión>.png: cinco personas distintas de cerca (cabeza y hombros) con la misma expresión:
##   neutra, contenta, brava, impaciente, regateando y triste (la de la Fase 27; antes salía como la neutra).
## - 2_fila_barrio.png y 2b_fila_cerca.png: la fila de clientes del barrio desde la vista del jugador (a la
##   distancia de juego), con una persona regateando y dos impacientes.
## - 3_giron_calle.png (la toma de la tienda de Steam) y 3b_giron_fondo.png (el otro extremo de la calle): el fondo.
## Uso (necesita pantalla o Xvfb):
##   godot --path . --resolution 1280x800 res://tests/capturar_fase27.tscn -- <carpeta> [retratos|fila|giron]

## Expresión de la captura → ánimo de la persona (NpcAnimator).
const MOODS := [["neutra", &""], ["contenta", &"happy"], ["brava", &"angry"], ["impaciente", &"impatient"],
	["regateando", &"haggle"], ["triste", &"sad"]]
## Tipos de cliente de los retratos (con gafas, bigote, gafas de sol y sombrero, para ver que la cara no choca).
const STYLES := ["habitual", "exigente", "regateador", "boda", "turista"]

var _out := ""


## Persona que dice su ánimo (como Customer.get_mood).
class MoodBody extends CharacterBody3D:
	var mood: StringName = &""

	func get_mood() -> StringName:
		return mood


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	var only: String = args[1] if args.size() > 1 else ""
	DirAccess.make_dir_recursive_absolute(_out)
	# Los ojos abiertos en todas las capturas (el parpadeo lo revisan las pruebas).
	NpcAnimator.blinking = false
	if only in ["", "retratos"]:
		await _portraits()
	if only in ["", "fila"]:
		await _queue()
	if only in ["", "giron"]:
		await _giron()
	get_tree().quit()


func _portraits() -> void:
	var studio := Node3D.new()
	add_child(studio)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.78, 0.84, 0.88)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72, 0.76, 0.84)
	e.ambient_light_energy = 0.75
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	studio.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.7, 0.45, 0)
	sun.light_color = Color(1.0, 0.95, 0.88)
	sun.shadow_enabled = true
	studio.add_child(sun)
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(20, 10)
	floor_mi.mesh = pm
	studio.add_child(floor_mi)
	var cam := Camera3D.new()
	studio.add_child(cam)
	cam.position = Vector3(0, 1.5, 2.75)
	cam.look_at(Vector3(0, 1.45, 0))
	cam.fov = 44  # Fase 29 (P-88): más abierto, sin cortar brazos en los bordes
	cam.current = true
	for m in MOODS:
		# Las mismas cinco personas, armadas de nuevo para cada expresión (así no les queda en la mano lo de la
		# expresión anterior, como la bolsa de la compra).
		NpcVisuals.look_rng.seed = 20261
		var bodies: Array[MoodBody] = []
		for i in STYLES.size():
			var t := GameState.get_customer_type(STYLES[i])
			var body := MoodBody.new()
			body.position = Vector3((i - (STYLES.size() - 1) * 0.5) * 0.45, 0, 0)
			body.rotation.y = PI + (i - 2) * 0.08
			studio.add_child(body)
			var label := NpcVisuals.build(body, t.color, t.hat, t.hat_color, null, t.id)
			label.visible = false
			body.mood = m[1]
			bodies.append(body)
		# Los gestos de despedida (pagar, el manotazo) duran menos de 2 s: la cara queda en su expresión.
		await get_tree().create_timer(2.6).timeout
		await _frames(2)
		_save("1_retrato_" + m[0])
		for b in bodies:
			b.queue_free()
		await _frames(2)
	studio.queue_free()
	await _frames(3)


func _queue() -> void:
	GameState.game_active = false
	GameState.new_game()
	GameState.weather = GameState.Weather.SUNNY
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site.spawner.auto_spawn = false
	await _frames(30)
	for id in ["bocachico", "mojarra", "cachama", "pargo", "bocachico", "cachama"]:
		site.cart.buy_fish(GameState.get_species(id))
	site.cart.buy_ice()
	GameState.prices_reviewed = true
	for step in ["bought", "prices", "prepared", "sold"]:
		GameState.mark_tutorial(step)
	var types := ["habitual", "regateador", "exigente", "boda", "turista"]
	var species := ["mojarra", "bocachico", "cachama", "pargo", "mojarra"]
	var queue: Array[Customer] = []
	for i in types.size():
		var c := site.spawner.spawn_passerby(true, types[i])
		c.position = Vector3(2.4 + i * 1.2, site.spawner.walk_y, site.spawner.sidewalk_z)
		site.spawner.add_to_queue(c, FishOrder.new(species[i], FishOrder.Prep.WHOLE), 1)
		queue.append(c)
	await _frames(90)
	# El primero regatea; el segundo y el cuarto se están cansando de esperar (impacientes).
	var fish := FishItem.create(GameState.get_species("bocachico"), 1.0, 100.0)
	site.add_child(fish)
	queue[0].start_haggle(fish, 9.5, 7.6, 0.0)
	for k in [1, 3]:
		queue[k].patience = queue[k].max_patience * 0.2
	_look(site.player, Vector3(0, 0.2, 2.6), 180.0, -14.0)
	await get_tree().create_timer(2.0).timeout
	_save("2_fila_barrio")
	# Más cerca: desde el lado de la carretilla, a unos dos metros del primero de la fila.
	var first := queue[0].global_position
	_look(site.player, first + Vector3(-1.7, 0.2 - first.y, -1.2), 235.0, -6.0)
	await get_tree().create_timer(1.0).timeout
	_save("2b_fila_cerca")
	site.queue_free()
	await _frames(5)


func _giron() -> void:
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "giron"
	GameState.weather = GameState.Weather.SUNNY
	GameState.unlocked_zones = ["barrio", "plaza", "giron"] as Array[String]
	var site: WorkSite = load(GameState.get_zone("giron").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site.spawner.auto_spawn = false
	GameState.time_minutes = 8.5 * 60
	await _frames(30)
	var types := ["habitual", "turista", "restaurantero", "exigente", "habitual"]
	var species := GameState.get_zone_species()
	for i in types.size():
		var c := site.spawner.spawn_passerby(true, types[i])
		c.position = Vector3(i * 1.5, site.spawner.walk_y, site.spawner.sidewalk_z)
		site.spawner.add_to_queue(c, FishOrder.new(species[i % species.size()].id, FishOrder.Prep.WHOLE), 1)
	await _frames(60)
	# La toma de la tienda de Steam (steam_giron) y el otro extremo de la calle.
	_look(site.player, Vector3(7.5, 0.2, 2.2), 122.0, 0.0)
	await _frames(30)
	_save("3_giron_calle")
	_look(site.player, Vector3(-6.0, 0.2, 4.5), -70.0, 2.0)
	await _frames(30)
	_save("3b_giron_fondo")
	site.queue_free()
	await _frames(5)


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
