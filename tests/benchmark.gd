extends Node
## Herramienta de rendimiento: una escena llena (plaza con 30 personas y la carretilla llena)
## y mide por cuadro las llamadas de dibujo, los objetos dibujados y el tiempo de los scripts.
## Las llamadas de dibujo no dependen del PC: sirven para comparar antes y después de optimizar.
## Uso (con pantalla o Xvfb): godot --path . res://tests/benchmark.tscn -- [zona] [personas]

const PEOPLE := 30
const SAMPLE_FRAMES := 120


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	var zone: String = args[0] if args.size() > 0 else "plaza"
	var people: int = int(args[1]) if args.size() > 1 else PEOPLE
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = zone
	GameState.weather = GameState.Weather.SUNNY
	GameState.money = 2000.0
	var site: WorkSite = load(GameState.get_zone(zone).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	for s in GameState.get_zone_species():
		for i in 3:
			site.cart.buy_fish(s)
	for i in people:
		var c := site.spawner.spawn_passerby(i < 6, "habitual")
		c.position.x = randf_range(-20.0, 20.0)
	var player := site.player
	player.global_position = Vector3(-3.0, 0.2, 2.0)
	player.rotation = Vector3(0, deg_to_rad(-120.0), 0)
	# Calentamiento: las primeras imágenes compilan sombreadores y letras (no cuentan).
	for i in 300:
		await get_tree().process_frame
	var draw_calls := 0.0
	var objects := 0.0
	var primitives := 0.0
	var process_ms := 0.0
	for i in SAMPLE_FRAMES:
		await get_tree().process_frame
		draw_calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		objects += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		primitives += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		process_ms += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	print("RENDIMIENTO %s: llamadas de dibujo %.0f · objetos %.0f · triángulos %.0f · scripts %.2f ms por cuadro · nodos %d" % [
		zone, draw_calls / SAMPLE_FRAMES, objects / SAMPLE_FRAMES, primitives / SAMPLE_FRAMES,
		process_ms / SAMPLE_FRAMES, get_tree().get_node_count()])
	get_tree().quit()
