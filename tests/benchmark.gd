extends Node
## Herramienta de rendimiento: la plaza (o otra zona) con 30 personas y la carretilla llena;
## mide por cuadro las llamadas de dibujo (y las de las sombras), los objetos dibujados, el
## tiempo de los scripts y los FPS. Desde el G0 de la Fase 12 también los monitores de proceso y física
## (en Godot guardan el máximo de cada segundo; en el servidor incluyen el dibujo por software, así que la
## CPU del juego sola se mide sin dibujo con tests/medir_carga.tscn), la memoria de video, los objetos del
## motor y las compilaciones de sombreadores al dibujar mientras se mide (cada una es un tirón en el PC
## la primera vez).
## Las llamadas de dibujo no dependen del PC: sirven para comparar antes y después de cada
## cambio. Los FPS sí dependen del PC (en un servidor sin tarjeta de video no dicen nada del
## juego real: hay que medirlos con F3 en el PC del jugador, ver docs/fases/FASE_11.md).
##
## Uso (con pantalla o Xvfb; --fixed-fps 60 hace que el tiempo de juego no dependa del PC):
##   godot --path . --fixed-fps 60 res://tests/benchmark.tscn -- [zona] [personas] [calidad] [escena]
## calidad: bajo, medio, alto o ultra (por defecto medio).
## escena:
## - "calle" (por defecto): el tiempo pasa a 8x, como en la medición de la Fase 9 (la del
##   "380"), hecha en un PC lento: la gente camina y parte se va de la calle.
## - "llena": el tiempo pasa normal y las 30 personas siguen a la vista (el peor caso).
## G3: con la variable de entorno medir_aa=ninguno|fxaa|msaa2|msaa4|taa (y medir_escala=0.75 con FSR 2 si se
## quiere) se cambia solo el suavizado de bordes, para comparar lo que cuesta cada uno en el servidor (el dibujo
## por software cuesta parecido a una tarjeta lenta: sirve para comparar entre ellos, no para saber los FPS).

const PEOPLE := 30
const WARMUP_FRAMES := 300
const SAMPLE_FRAMES := 120
const QUALITY_NAMES: Array[String] = ["bajo", "medio", "alto", "ultra"]
## Tiempo de juego por cuadro en la escena "calle": el de la medición de la Fase 9 (a ~4 FPS
## Godot hace 8 pasos de física por cuadro, el máximo).
const STREET_TIME_SCALE := 8.0


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	# Siempre la misma gente en los mismos lugares: así dos mediciones se pueden comparar.
	seed(11)
	var args := OS.get_cmdline_user_args()
	var zone: String = args[0] if args.size() > 0 else "plaza"
	var people: int = int(args[1]) if args.size() > 1 else PEOPLE
	var quality := maxi(QUALITY_NAMES.find(args[2] if args.size() > 2 else "medio"), 0)
	var scene_mode: String = args[3] if args.size() > 3 else "calle"
	Settings.values["quality"] = quality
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
	# La semilla otra vez justo antes de la gente: las partículas de la zona también usan el azar.
	seed(11)
	for i in people:
		var c := site.spawner.spawn_passerby(i < 6, "habitual")
		c.position.x = randf_range(-20.0, 20.0)
	var player := site.player
	player.global_position = Vector3(-3.0, 0.2, 2.0)
	player.rotation = Vector3(0, deg_to_rad(-120.0), 0)
	var aa := _apply_aa_override()
	Engine.time_scale = STREET_TIME_SCALE if scene_mode == "calle" else 1.0
	# Calentamiento: las primeras imágenes compilan sombreadores y letras (no cuentan).
	for i in WARMUP_FRAMES:
		await get_tree().process_frame
	var draw_calls := 0.0
	var shadow_calls := 0.0
	var canvas_calls := 0.0
	var objects := 0.0
	var primitives := 0.0
	var process_ms := 0.0
	var physics_ms := 0.0
	var cpu_max := 0.0
	var draw_pipelines := int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW))
	var start_usec := Time.get_ticks_usec()
	var vp := get_viewport()
	for i in SAMPLE_FRAMES:
		await get_tree().process_frame
		draw_calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		shadow_calls += vp.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
		# Las de la interfaz (2D) también cuentan en el total: se anotan aparte.
		canvas_calls += vp.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
		objects += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		primitives += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		var proc := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		var phys := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		process_ms += proc
		physics_ms += phys
		cpu_max = maxf(cpu_max, proc + phys)
	var seconds := float(Time.get_ticks_usec() - start_usec) / 1000000.0
	Engine.time_scale = 1.0
	print("RENDIMIENTO %s %s%s (%s, %s, %s): llamadas de dibujo %.0f · de sombras %.0f · objetos %.0f · triángulos %.0f · scripts %.2f ms por cuadro · FPS %.1f · nodos %d · de interfaz %.0f · monitores proceso + física %.1f ms (física %.1f; máximo de cada segundo, incluye el dibujo en el servidor; peor %.1f) · memoria de video %.0f MB · objetos del motor %d · compilaciones al dibujar %d" % [
		zone, scene_mode, (" bordes " + aa) if aa != "" else "", QUALITY_NAMES[quality], RenderingServer.get_current_rendering_method(),
		RenderingServer.get_video_adapter_name(), draw_calls / SAMPLE_FRAMES, shadow_calls / SAMPLE_FRAMES,
		objects / SAMPLE_FRAMES, primitives / SAMPLE_FRAMES, process_ms / SAMPLE_FRAMES, SAMPLE_FRAMES / seconds,
		get_tree().get_node_count(), canvas_calls / SAMPLE_FRAMES, (process_ms + physics_ms) / SAMPLE_FRAMES,
		physics_ms / SAMPLE_FRAMES, cpu_max, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW)) - draw_pipelines])
	get_tree().quit()


## Suavizado de bordes pedido con medir_aa (G3); devuelve su nombre ("" si no se pidió).
func _apply_aa_override() -> String:
	var aa := OS.get_environment("medir_aa")
	if aa == "":
		return ""
	var vp := get_viewport()
	vp.msaa_3d = Viewport.MSAA_DISABLED
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	vp.use_taa = false
	match aa:
		"fxaa":
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		"msaa2":
			vp.msaa_3d = Viewport.MSAA_2X
		"msaa4":
			vp.msaa_3d = Viewport.MSAA_4X
		"taa":
			vp.use_taa = true
	if OS.get_environment("medir_escala") != "":
		vp.scaling_3d_scale = float(OS.get_environment("medir_escala"))
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
		vp.msaa_3d = Viewport.MSAA_DISABLED
		aa += " fsr2 %s" % OS.get_environment("medir_escala")
	return aa
