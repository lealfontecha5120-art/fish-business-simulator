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
## Desde G2 carga como el juego (LoadingScreen): la escena en segundo plano, se arma y se dibuja unos
## cuadros con la muestra de lo que sale después (Warmup). "directo" carga como antes de G2 (todo de una vez,
## sin precalentar), para comparar. En los dos dice el cuadro congelado más largo mientras carga (con la
## carga en segundo plano la ventana sigue respondiendo; solo se congela al armar la escena).
##
## Uso (un lugar por proceso, para medir la carga en frío):
##   godot --path . --resolution 1280x720 --fixed-fps 60 res://tests/medir_carga.tscn -- <lugar> [calidad] [directo]
##   godot --headless --path . --fixed-fps 60 res://tests/medir_carga.tscn -- <lugar> [calidad] [directo]
## Con medir_que_compila=1 en el entorno, además dice qué apareció cada vez que se compila algo jugando.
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

## Con la variable de entorno medir_que_compila=1 (G2): cada vez que se compila algo mientras se juega, dice
## qué nodos aparecieron en los últimos cuadros (para saber qué falta en el precalentado).
var _diag := OS.get_environment("medir_que_compila") != ""
var _recent: Array = []  # [cuadro, texto] de los nodos que aparecieron hace poco
var _last_draw := -1
var _last_surface := -1
var _frame_index := 0
## Lo que se dibujaba en el cuadro anterior (para decir qué se dibuja por primera vez cuando algo compila):
## cada malla visible en la pantalla con su material, y lo nuevo de los últimos cuadros.
var _drawn_before := {}
var _seen_looks := {}
var _new_looks: Array = []  # [cuadro, texto]


func _on_node_added(n: Node) -> void:
	if n is VisualInstance3D or n is CanvasItem:
		var parent := n.get_parent()
		_recent.append([_frame_index, "%s:%s<%s" % [n.name, n.get_class(), parent.name if parent else ""]])


## Tiempo real de cada cuadro (ms) y los monitores de proceso y física (ms) en ese cuadro.
var _frame_ms: Array[float] = []
var _monitor_ms: Array[float] = []
## Cuadros mientras carga (ms): el más largo es lo que la ventana se congela.
var _load_frames: Array[float] = []
var _last_frame_us := 0


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	seed(11)
	var args := OS.get_cmdline_user_args()
	var place: String = args[0] if args.size() > 0 else "barrio"
	var quality := maxi(QUALITY_NAMES.find(args[1] if args.size() > 1 else "medio"), 0)
	var direct := args.size() > 2 and args[2] == "directo"
	var headless := DisplayServer.get_name() == "headless"
	Settings.values["quality"] = quality
	GameState.game_active = false
	GameState.new_game()
	GameState.money = 2000.0
	GameState.reputation = 4.0
	GameState.weather = GameState.Weather.SUNNY
	await get_tree().process_frame
	var before := _pipelines()
	get_tree().process_frame.connect(_on_load_frame)
	var start := Time.get_ticks_usec()
	var path := _prepare_place(place)
	var site: Node
	if direct:
		site = load(path).instantiate()
	else:
		var packed: PackedScene = await LoadingScreen.load_in_background(get_tree(), path)
		site = packed.instantiate()
	_configure(site, place)
	add_child(site)
	await get_tree().process_frame
	await get_tree().process_frame
	if not direct:
		await LoadingScreen.warm_up(get_tree(), site)
	var load_s := float(Time.get_ticks_usec() - start) / 1000000.0
	get_tree().process_frame.disconnect(_on_load_frame)
	var frozen: float = _load_frames.max() if not _load_frames.is_empty() else 0.0
	var mode := "directo" if direct else "pantalla de carga"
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
		print("CARGA %s sin dibujo (%s, %s): carga %.2f s (congelado más largo %.0f ms) · al entrar: CPU máx %.1f ms, cuadros de más de %d ms %d · 60 s: CPU %.2f ms por cuadro (1 %% más lento %.1f, máx %.1f), cuadros de más de %d ms %d · monitores proceso + física %.1f ms (máximo de cada segundo) · nodos %d · objetos %d" % [
			place, QUALITY_NAMES[quality], mode, load_s, frozen, entry.max, int(SLOW_FRAME_MS), entry.slow, window.avg,
			window.p99, window.max, int(SLOW_FRAME_MS), window.slow, window.monitor, get_tree().get_node_count(),
			int(Performance.get_monitor(Performance.OBJECT_COUNT))])
	else:
		print("CARGA %s (%s, %s, %s, %s): carga %.2f s (congelado más largo %.0f ms) · compilaciones al cargar %s · al entrar %s · en los 60 s %s · memoria de video %.0f MB (texturas %.0f) · nodos %d · objetos %d" % [
			place, QUALITY_NAMES[quality], mode, RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(),
			load_s, frozen, _diff(before, after_load), _diff(after_load, after_entry), _diff(after_entry, after_window),
			Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
			Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
			get_tree().get_node_count(), int(Performance.get_monitor(Performance.OBJECT_COUNT))])
	get_tree().quit()


func _on_load_frame() -> void:
	var now := Time.get_ticks_usec()
	if _last_frame_us > 0:
		_load_frames.append((now - _last_frame_us) / 1000.0)
	_last_frame_us = now


## Deja el estado del juego listo para entrar a `place` y devuelve la ruta de su escena.
func _prepare_place(place: String) -> String:
	if place in ZONES:
		GameState.zone_id = place
		GameState.unlocked_zones = ["barrio", "plaza", place] as Array[String]
		return GameState.get_zone(place).scene_path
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
	return GameState.get_local(local_id).scene_path


## Clave de lo que hace falta preparar para dibujar un material: su sombreador o, en los de Godot, las
## opciones que cambian el sombreador.
static func _material_key(m: Material) -> String:
	if m == null:
		return "-"
	if m is ShaderMaterial:
		var sh := (m as ShaderMaterial).shader
		return "shader:%s" % (sh.resource_path if sh and sh.resource_path != "" else str(sh.get_instance_id() if sh else 0))
	if m is BaseMaterial3D:
		var b := m as BaseMaterial3D
		return "std:t%d s%d v%d a%d e%d c%d n%d b%d r%d" % [b.transparency, b.shading_mode, int(b.vertex_color_use_as_albedo),
			int(b.albedo_texture != null), int(b.emission_enabled), b.cull_mode, int(b.no_depth_test), b.billboard_mode,
			int(b.rim_enabled)]
	return m.get_class()


## Lo que se dibuja ahora en la pantalla: {instancia: "nodo (clase) <padre> malla|material"}, y anota en
## _new_looks las combinaciones de malla y material que no se habían dibujado antes.
func _drawn_now() -> Dictionary:
	var out := {}
	var cam := get_viewport().get_camera_3d()
	for n in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if not g.is_visible_in_tree():
			continue
		var on_screen := cam == null or cam.is_position_in_frustum(g.global_transform * g.get_aabb().get_center())
		var mesh: Mesh = null
		if g is MeshInstance3D:
			mesh = (g as MeshInstance3D).mesh
		elif g is CPUParticles3D:
			mesh = (g as CPUParticles3D).mesh
		elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh:
			mesh = (g as MultiMeshInstance3D).multimesh.mesh
		var mats: Array[String] = []
		if g.material_override:
			mats.append(_material_key(g.material_override))
		elif mesh:
			for i in mesh.get_surface_count():
				var m: Material = (g as MeshInstance3D).get_active_material(i) if g is MeshInstance3D else mesh.surface_get_material(i)
				mats.append(_material_key(m))
		var fmt := ""
		if mesh is ArrayMesh and (mesh as ArrayMesh).get_surface_count() > 0:
			fmt = str((mesh as ArrayMesh).surface_get_format(0) & 0xFFFF)
		var look := "%s fmt%s %s sh%d" % [g.get_class(), fmt, ",".join(mats), g.cast_shadow]
		out[g.get_instance_id()] = look
		var where := "%s:%s<%s%s" % [g.name, g.get_class(), g.get_parent().name if g.get_parent() else "", "" if on_screen else " (fuera de la pantalla)"]
		if not _seen_looks.has(look):
			_seen_looks[look] = true
			_new_looks.append([_frame_index, "NUEVO %s [%s]" % [where, look]])
		elif _drawn_before.get(g.get_instance_id(), look) != look:
			_new_looks.append([_frame_index, "CAMBIA %s [%s]" % [where, look]])
		elif not _drawn_before.has(g.get_instance_id()) and _frame_index > 2:
			_new_looks.append([_frame_index, "APARECE %s [%s]" % [where, look]])
	return out


## Lo que se le cambia a la escena antes de entrar (sin guardar ni cambiar de escena).
func _configure(node: Node, place: String) -> void:
	if node is WorkSite:
		(node as WorkSite).change_scene_on_zone_change = false
		(node as WorkSite).autosave = false
		return
	var site := node as RenovationSite
	site.autosave = false
	if place == "pescaderia":
		# Pescado en las vitrinas desde el primer cuadro, para que la gente compre.
		site.ready.connect(func() -> void:
			for s in GameState.get_zone_species():
				for i in 3:
					site.shop_stock.buy_fish(s), CONNECT_ONE_SHOT)


func _sample(frames: int) -> void:
	var last := Time.get_ticks_usec()
	if _diag and not get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.connect(_on_node_added)
	for i in frames:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		_frame_ms.append((now - last) / 1000.0)
		last = now
		_monitor_ms.append((Performance.get_monitor(Performance.TIME_PROCESS) + Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0)
		if _diag:
			_frame_index += 1
			_drawn_before = _drawn_now()
			var draw := int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW))
			var surface := int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE))
			if _last_draw >= 0 and (draw != _last_draw or surface != _last_surface):
				var names: Array[String] = []
				for r: Array in _recent:
					if int(r[0]) >= _frame_index - 3 and names.size() < 14:
						names.append(str(r[1]))
				var looks: Array[String] = []
				for r: Array in _new_looks:
					if int(r[0]) >= _frame_index - 3 and looks.size() < 14:
						looks.append(str(r[1]))
				print("COMPILA cuadro %d: al dibujar +%d, al preparar +%d · apareció: %s · se dibuja por primera vez: %s" % [
					_frame_index, draw - _last_draw, surface - _last_surface, ", ".join(names), " | ".join(looks)])
			_last_draw = draw
			_last_surface = surface
			_recent = _recent.filter(func(r: Array) -> bool: return int(r[0]) >= _frame_index - 3)
			_new_looks = _new_looks.filter(func(r: Array) -> bool: return int(r[0]) >= _frame_index - 3)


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
