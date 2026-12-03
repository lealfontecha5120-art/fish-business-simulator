extends Node
## Herramienta (Fase 12, bloque de gráficos, G0): cuánto tarda en cargar un lugar y qué tan parejo va
## al entrar y en sus primeros 60 s de juego. Mide lo que no depende del PC.
##
## Con ventana (Xvfb en el servidor):
## - tiempo de carga: desde que se pide la escena hasta el segundo cuadro dibujado (en el servidor sin
##   tarjeta de video es más lento que en un PC, pero sirve para comparar antes y después);
## - compilaciones de sombreadores al cargar, al entrar y durante los 60 s: las que se hacen "al dibujar"
##   son las que en un PC dan un tirón la primera vez que aparece un material, una partícula o un efecto;
## - memoria de video, nodos y objetos al final.
## Los 60 s de juego pasan a 8x (450 cuadros, porque en el servidor dibujar es lento): así la gente llega,
## compra y se va como en un día normal.
##
## Sin ventana (--headless) no se dibuja nada, así que el tiempo de cada cuadro es solo la CPU del juego
## (proceso + física: scripts, gente, animación y física). Los 60 s van a velocidad normal (3600 cuadros):
## promedio, el 1 % más lento, el peor y cuántos pasan de 50 ms. También los monitores de Performance de
## proceso y física, que en Godot guardan el máximo de cada segundo. Esa es la cifra de CPU que se compara
## entre pasos (con ventana, en el servidor el cuadro incluye el dibujo por software).
##
## Uso (un lugar por proceso, para medir la carga en frío):
##   godot --path . --resolution 1280x720 --fixed-fps 60 res://tests/medir_carga.tscn -- <lugar> [calidad]
##   godot --headless --path . --fixed-fps 60 res://tests/medir_carga.tscn -- <lugar> [calidad]
## lugar: barrio, plaza, giron, floridablanca, noruega, local, pescaderia, casa o local_plaza.
## calidad: bajo, medio, alto o ultra (por defecto medio).

const ZONES: Array[String] = ["barrio", "plaza", "giron", "floridablanca", "noruega"]
const QUALITY_NAMES: Array[String] = ["bajo", "medio", "alto", "ultra"]
## Cuadros a velocidad normal justo después de entrar (2 s de juego), y después el resto de los 60 s.
const ENTRY_FRAMES := 120
const WINDOW_SECONDS := 60.0
const WINDOWED_TIME_SCALE := 8.0
const SLOW_FRAME_MS := 50.0
const PIPELINE_MONITORS := {
	"al dibujar": Performance.PIPELINE_COMPILATIONS_DRAW,
	"al preparar la escena": Performance.PIPELINE_COMPILATIONS_SURFACE,
	"al cargar mallas": Performance.PIPELINE_COMPILATIONS_MESH,
	"de la interfaz": Performance.PIPELINE_COMPILATIONS_CANVAS,
}
## Los mismos muebles de la pescadería y de la casa que en las capturas (tests/capture_estilo.gd).
const SHOP_FURNITURE := [
	{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_large", "x": 1.0, "z": -0.5, "rot": 0},
	{"id": "display_small", "x": -2.0, "z": -0.5, "rot": 0}, {"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0},
	{"id": "register", "x": -1.5, "z": 1.5, "rot": 0}, {"id": "plant", "x": 4.25, "z": 3.25, "rot": 0},
	{"id": "aquarium", "x": 3.5, "z": 2.0, "rot": 0}, {"id": "sign_shop", "x": -3.0, "z": -3.25, "rot": 0},
	{"id": "lamp", "x": 4.25, "z": 0.75, "rot": 0},
]
const HOME_FURNITURE := [
	{"id": "bed_double", "x": 3.0, "z": -2.3, "rot": 0}, {"id": "sofa", "x": -2.0, "z": 0.5, "rot": 2},
	{"id": "tv", "x": -2.25, "z": -1.75, "rot": 0}, {"id": "dining_table", "x": 1.0, "z": 1.25, "rot": 0},
	{"id": "stove", "x": -3.5, "z": -2.8, "rot": 0}, {"id": "home_fridge", "x": -2.5, "z": -2.8, "rot": 0},
	{"id": "plant", "x": 3.75, "z": 2.75, "rot": 0}, {"id": "bookshelf", "x": 0.75, "z": -3.0, "rot": 0},
	{"id": "lamp", "x": 4.0, "z": 0.25, "rot": 0},
]

## Tiempo real de cada cuadro (ms) y los monitores de proceso y física (ms) en ese cuadro.
var _frame_ms: Array[float] = []
var _monitor_ms: Array[float] = []


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	seed(11)
	var args := OS.get_cmdline_user_args()
	var place: String = args[0] if args.size() > 0 else "barrio"
	var quality := maxi(QUALITY_NAMES.find(args[1] if args.size() > 1 else "medio"), 0)
	var headless := DisplayServer.get_name() == "headless"
	Settings.values["quality"] = quality
	GameState.game_active = false
	GameState.new_game()
	GameState.money = 2000.0
	GameState.reputation = 4.0
	GameState.weather = GameState.Weather.SUNNY
	await get_tree().process_frame
	var before := _pipelines()
	var start := Time.get_ticks_usec()
	var site := _load_place(place)
	add_child(site)
	await get_tree().process_frame
	await get_tree().process_frame
	var load_s := float(Time.get_ticks_usec() - start) / 1000000.0
	var after_load := _pipelines()
	# Entrada: 2 s a velocidad normal (la gente aparece, los efectos empiezan).
	await _sample(ENTRY_FRAMES)
	var after_entry := _pipelines()
	var entry := _stats()
	_frame_ms.clear()
	_monitor_ms.clear()
	var scale := 1.0 if headless else WINDOWED_TIME_SCALE
	Engine.time_scale = scale
	await _sample(int((WINDOW_SECONDS - ENTRY_FRAMES / 60.0) * 60.0 / scale))
	Engine.time_scale = 1.0
	var after_window := _pipelines()
	var window := _stats()
	if headless:
		print("CARGA %s sin dibujo (%s): carga %.2f s · al entrar: CPU máx %.1f ms, cuadros de más de %d ms %d · 60 s: CPU %.2f ms por cuadro (1 %% más lento %.1f, máx %.1f), cuadros de más de %d ms %d · monitores proceso + física %.1f ms (máximo de cada segundo) · nodos %d · objetos %d" % [
			place, QUALITY_NAMES[quality], load_s, entry.max, int(SLOW_FRAME_MS), entry.slow, window.avg,
			window.p99, window.max, int(SLOW_FRAME_MS), window.slow, window.monitor, get_tree().get_node_count(),
			int(Performance.get_monitor(Performance.OBJECT_COUNT))])
	else:
		print("CARGA %s (%s, %s, %s): carga %.2f s · compilaciones al cargar %s · al entrar %s · en los 60 s %s · memoria de video %.0f MB (texturas %.0f) · nodos %d · objetos %d" % [
			place, QUALITY_NAMES[quality], RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(),
			load_s, _diff(before, after_load), _diff(after_load, after_entry), _diff(after_entry, after_window),
			Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
			Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
			get_tree().get_node_count(), int(Performance.get_monitor(Performance.OBJECT_COUNT))])
	get_tree().quit()


func _load_place(place: String) -> Node:
	if place in ZONES:
		GameState.zone_id = place
		GameState.unlocked_zones = ["barrio", "plaza", place] as Array[String]
		var site: WorkSite = load(GameState.get_zone(place).scene_path).instantiate()
		site.change_scene_on_zone_change = false
		site.autosave = false
		return site
	var local_id := {"local": "local_esperanza", "pescaderia": "local_esperanza", "casa": "casa_esperanza",
		"local_plaza": "local_plaza"}.get(place, "local_esperanza") as String
	var p := GameState.get_property(local_id)
	p["owned"] = true
	match place:
		"pescaderia":
			p["completed"] = true
			p["furniture"] = SHOP_FURNITURE.duplicate(true)
			p["floor"] = "floor_white"
			GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + local_id)
		"casa":
			p["completed"] = true
			p["furniture"] = HOME_FURNITURE.duplicate(true)
			p["floor"] = "floor_terracotta"
			GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + local_id)
		_:
			GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + local_id)
	var site: RenovationSite = load(GameState.get_local(local_id).scene_path).instantiate()
	site.autosave = false
	if place == "pescaderia":
		# Pescado en las vitrinas desde el primer cuadro, para que la gente compre.
		site.ready.connect(func() -> void:
			for s in GameState.get_zone_species():
				for i in 3:
					site.shop_stock.buy_fish(s), CONNECT_ONE_SHOT)
	return site


func _sample(frames: int) -> void:
	var last := Time.get_ticks_usec()
	for i in frames:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		_frame_ms.append((now - last) / 1000.0)
		last = now
		_monitor_ms.append((Performance.get_monitor(Performance.TIME_PROCESS) + Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0)


## Promedio, el 1 % más lento, el máximo y cuántos pasan de SLOW_FRAME_MS (tiempo real de cada cuadro),
## y el promedio de los monitores.
func _stats() -> Dictionary:
	var sorted := _frame_ms.duplicate()
	sorted.sort()
	var total := 0.0
	for v in sorted:
		total += v
	var monitors := 0.0
	for v in _monitor_ms:
		monitors += v
	var n := maxi(1, sorted.size())
	return {
		"avg": total / n,
		"p99": sorted[clampi(int(ceil(n * 0.99)) - 1, 0, n - 1)] if not sorted.is_empty() else 0.0,
		"max": sorted.back() if not sorted.is_empty() else 0.0,
		"slow": sorted.filter(func(v: float) -> bool: return v > SLOW_FRAME_MS).size(),
		"monitor": monitors / maxi(1, _monitor_ms.size()),
	}


func _pipelines() -> Dictionary:
	var out := {}
	for k in PIPELINE_MONITORS:
		out[k] = int(Performance.get_monitor(PIPELINE_MONITORS[k]))
	return out


func _diff(a: Dictionary, b: Dictionary) -> String:
	var parts: PackedStringArray = []
	for k in PIPELINE_MONITORS:
		parts.append("%s %d" % [k, b[k] - a[k]])
	return "(" + ", ".join(parts) + ")"
