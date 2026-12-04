class_name PerformanceTest
extends Node
## Prueba de rendimiento (Fase 12, G1): un recorrido fijo de cámara de 30 s por cada lugar (el barrio, la
## plaza llena, Girón, Noruega con lluvia, la pescadería con clientes y, desde la Fase 14, la finca con las ocho
## líneas andando), siempre igual, y un informe con
## los FPS de promedio, el 1 % más lento, el peor cuadro y los tirones (cuadros de más de 50 ms), con la
## tarjeta de video, el controlador, la resolución, la calidad, la escala y el método de escalado.
## El informe se guarda en user://rendimiento/ y se puede copiar para pegarlo en el chat.
## Se abre desde Opciones (en el menú principal) o con `-- --benchmark` en la línea de comandos (Godot
## reserva `--benchmark` para sí mismo; ver D-222). No toca la partida ni las opciones del jugador.

signal finished(report: String)

const MAIN_MENU_SCENE := "res://ui/main_menu.tscn"
const SCENE_PATH := "res://ui/performance_test.tscn"
const REPORT_DIR := "user://rendimiento"
const TOUR_SECONDS := 30.0
## Un cuadro de más de esto es un tirón (la meta: ninguno al entrar a una zona ni al aparecer un efecto).
const HITCH_MS := 50.0
## Cuadros después de cargar que no cuentan (la escena termina de acomodarse).
const SETTLE_FRAMES := 2
## Muebles de la pescadería del recorrido (los mismos de las capturas).
const SHOP_FURNITURE := [
	{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_large", "x": 1.0, "z": -0.5, "rot": 0},
	{"id": "display_small", "x": -2.0, "z": -0.5, "rot": 0}, {"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0},
	{"id": "register", "x": -1.5, "z": 1.5, "rot": 0}, {"id": "plant", "x": 4.25, "z": 3.25, "rot": 0},
	{"id": "aquarium", "x": 3.5, "z": 2.0, "rot": 0}, {"id": "sign_shop", "x": -3.0, "z": -3.25, "rot": 0},
	{"id": "lamp", "x": 4.25, "z": 0.75, "rot": 0},
]
## Recorrido por la calle de una zona: [segundo, posición, giro, inclinación de la cabeza]. Todas las zonas
## tienen la calle a lo largo de X y la carretilla en (0, 0, 5).
const STREET_PATH := [
	[0.0, Vector3(-30, 0.2, 2.5), -90.0, 0.0],
	[12.0, Vector3(-10, 0.2, 2.5), -90.0, -3.0],
	[22.0, Vector3(-2, 0.2, 2.8), -150.0, -8.0],
	[30.0, Vector3(0, 0.2, 3.3), -180.0, -22.0],
]
const GIRON_PATH := [
	[0.0, Vector3(-30, 0.2, 2.5), -90.0, 0.0],
	[10.0, Vector3(-21, 0.2, 4.0), -30.0, 5.0],
	[18.0, Vector3(-21, 0.2, 8.0), 0.0, 9.0],
	[30.0, Vector3(0, 0.2, 3.3), -180.0, -22.0],
]
const SHOP_PATH := [
	[0.0, Vector3(0.5, 0.15, 3.0), 10.0, -10.0],
	[9.0, Vector3(1.0, 0.15, 0.9), 0.0, -30.0],
	[16.0, Vector3(-0.7, 0.15, 0.9), 20.0, -15.0],
	[23.0, Vector3(-0.7, 0.15, -1.8), 160.0, -12.0],
	[30.0, Vector3(2.5, 0.15, 2.2), -60.0, -10.0],
]
## La finca llena (Fase 14): entra al galpón, cruza hacia la planta con muelle y mira el complejo.
const FINCA_PATH := [
	[0.0, Vector3(0.0, 0.2, 5.0), 0.0, -8.0],
	[8.0, Vector3(-4.0, 0.2, -4.5), 50.0, -10.0],
	[16.0, Vector3(-14.0, 0.2, -3.0), 90.0, -6.0],
	[24.0, Vector3(-24.0, 0.2, 3.0), 120.0, -8.0],
	[30.0, Vector3(-32.0, 0.2, -14.0), 170.0, -6.0],
]
## Los seis recorridos: [clave del nombre, lugar, clima, gente en la calle, camino].
const TOURS := [
	["PERF_PLACE_BARRIO", "barrio", "sunny", 14, STREET_PATH],
	["PERF_PLACE_PLAZA", "plaza", "sunny", 30, STREET_PATH],
	["PERF_PLACE_GIRON", "giron", "sunny", 14, GIRON_PATH],
	["PERF_PLACE_NORUEGA", "noruega", "rain", 12, STREET_PATH],
	["PERF_PLACE_SHOP", "pescaderia", "sunny", 4, SHOP_PATH],
	["PERF_PLACE_FINCA", "finca", "sunny", 0, FINCA_PATH],
]

## P-51 (Fase 20): en la demo no se recorre la finca (el segundo acto no está en la demo).
static func tours() -> Array:
	return TOURS.filter(func(t: Array) -> bool: return not (GameState.is_demo() and t[1] == "finca"))


## Segundos de cada recorrido (las pruebas automáticas usan menos).
var tour_seconds := TOUR_SECONDS
## Si se abrió desde la línea de comandos (al terminar, el informe también sale por la consola).
var from_cmdline := false
## Al cancelar vuelve al menú principal (las pruebas automáticas lo apagan: cambiar de escena las quitaría).
var exit_to_menu := true
## Resultados de cada recorrido: {name, avg, low, worst_ms, hitches, frames, load_s}.
var results: Array[Dictionary] = []
var report_text := ""
var report_path := ""

var _overlay: Label
var _cancelled := false
var _site: Node
var _report_panel: Control
var _guard: InputGuard
## Tapa la vista mientras se arma cada lugar (la muestra del precalentado no se ve flotando).
var _cover: ColorRect
static var _cmdline_handled := false


## Al terminar la prueba pedida desde la línea de comandos, cerrar el juego (lo usa `tools/medir_mi_pc.bat`).
static func quit_when_done() -> bool:
	return OS.get_cmdline_args().has("--salir-al-terminar") or OS.get_cmdline_user_args().has("--salir-al-terminar")


## Se pidió la prueba desde la línea de comandos (`-- --benchmark` o `--prueba-rendimiento`), una vez.
static func requested_from_cmdline() -> bool:
	if _cmdline_handled:
		return false
	return OS.get_cmdline_user_args().has("--benchmark") or OS.get_cmdline_args().has("--prueba-rendimiento")


static func mark_cmdline_handled() -> void:
	_cmdline_handled = true


func _ready() -> void:
	from_cmdline = OS.get_cmdline_user_args().has("--benchmark") or OS.get_cmdline_args().has("--prueba-rendimiento")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Sin tope de FPS ni sincronización vertical: se mide lo que da el PC (G1, ronda 1).
	Settings.begin_measuring()
	# Lo que se toca llega primero aquí (ver InputGuard): Esc o B cancelan y nada más llega al juego.
	_guard = InputGuard.new()
	_guard.test = self
	get_tree().root.add_child.call_deferred(_guard)
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	_cover = ColorRect.new()
	_cover.color = Color(UIStyle.COLOR_PANEL, 1.0)
	_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cover.visible = false
	layer.add_child(_cover)
	_overlay = Label.new()
	_overlay.theme = UIStyle.get_theme()
	_overlay.position = Vector2(24, 20)
	_overlay.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
	_overlay.add_theme_color_override("font_outline_color", UIStyle.COLOR_PANEL)
	_overlay.add_theme_constant_override("outline_size", 8)
	_overlay.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	layer.add_child(_overlay)
	_run.call_deferred()


## Cancela la prueba (Esc o B): termina el recorrido de ahora y vuelve al menú principal.
func cancel() -> void:
	if _report_panel == null:
		_cancelled = true


## Pase lo que pase (termina, se cancela o se sale por otro lado), el juego queda como estaba: sin pausa,
## con el tope de FPS y la sincronización vertical de las opciones, el ratón visible y nada guardado.
func _exit_tree() -> void:
	_restore()


func _restore() -> void:
	Settings.end_measuring()
	if is_instance_valid(_guard):
		_guard.queue_free()
	_guard = null
	if is_inside_tree():
		get_tree().paused = false
	GameState.quick_test = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _run() -> void:
	for i in tours().size():
		if _cancelled:
			break
		await _run_tour(i)
	_cleanup_site()
	GameState.new_game()
	GameState.game_active = false
	_restore()
	if _cancelled:
		if exit_to_menu:
			get_tree().change_scene_to_file(MAIN_MENU_SCENE)
		return
	var info := system_info()
	info["tour_seconds"] = tour_seconds
	report_text = build_report(results, info)
	report_path = save_report(report_text)
	if from_cmdline:
		print(report_text)
	finished.emit(report_text)
	# P-31 (Fase 20): `tools/medir_mi_pc.bat` abre el juego con `--salir-al-terminar` y copia el informe guardado.
	if from_cmdline and quit_when_done():
		get_tree().quit()
		return
	_show_report()


func _run_tour(index: int) -> void:
	var tour: Array = tours()[index]
	var name_key: String = tour[0]
	var place: String = tour[1]
	_cleanup_site()
	seed(1234 + index)
	GameState.game_active = false
	GameState.new_game()
	GameState.quick_test = true  # nada se guarda
	GameState.money = 2000.0
	GameState.reputation = 4.0
	GameState.weather = GameState.Weather.RAIN if tour[2] == "rain" else GameState.Weather.SUNNY
	_overlay.text = tr("PERF_RUNNING") % [tr(name_key), index + 1, tours().size()]
	# Se entra como en el juego (G2): la escena se carga en segundo plano y, ya armada, se dibuja unos
	# cuadros con la muestra de lo que sale después (así no se cuentan tirones que el juego no tiene).
	var start := Time.get_ticks_usec()
	_cover.visible = true
	var scene_path := _prepare_place(place)
	var packed := await LoadingScreen.load_in_background(get_tree(), scene_path)
	_site = (packed if packed else load(scene_path) as PackedScene).instantiate()
	_configure(_site)
	add_child(_site)
	for i in SETTLE_FRAMES:
		await get_tree().process_frame
	# Siempre a media mañana y con el clima del recorrido (el día empieza a las 6:00).
	GameState.time_minutes = 10.0 * 60.0
	GameState.weather = GameState.Weather.RAIN if tour[2] == "rain" else GameState.Weather.SUNNY
	var cycle := _site.get_node_or_null("DayCycle")
	if cycle and cycle.has_method("apply_weather"):
		cycle.apply_weather()
	_prepare(_site, place, int(tour[3]))
	await LoadingScreen.warm_up(get_tree(), _site)
	var load_s := float(Time.get_ticks_usec() - start) / 1000000.0
	var player: Player = _site.get("player")
	if player:
		player.input_enabled = false
		player.set_third_person(false)
	var hud: Node = _site.get("hud")
	if hud and hud.has_method("clear_toasts"):
		hud.clear_toasts()
	# La ayuda de teclas del lugar ("Esc: pausa") no sirve aquí: arriba dice "Esc: cancelar".
	if hud and hud.has_method("hide_key_help"):
		hud.hide_key_help()
	_cover.visible = false
	var path: Array = tour[4]
	var frames: Array = []
	var elapsed := 0.0
	var last := Time.get_ticks_usec()
	while elapsed < tour_seconds and not _cancelled:
		# Nada pausa la medición (por ejemplo, un menú que se abriera solo).
		if get_tree().paused:
			get_tree().paused = false
		if player:
			_place_camera(player, path, elapsed / tour_seconds * TOUR_SECONDS)
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var dt := (now - last) / 1000.0
		last = now
		frames.append(dt)
		elapsed += dt / 1000.0
		_overlay.text = tr("PERF_RUNNING_TIME") % [tr(name_key), index + 1, tours().size(), int(tour_seconds - elapsed)]
	var stats := AutoQuality.fps_stats(frames)
	stats["name"] = name_key
	stats["hitches"] = frames.filter(func(v: float) -> bool: return v > HITCH_MS).size()
	stats["frames"] = frames.size()
	stats["load_s"] = load_s
	results.append(stats)


## Deja el juego listo para entrar a `place` y devuelve la ruta de su escena.
func _prepare_place(place: String) -> String:
	if place == "finca":
		return prepare_full_finca()
	if place != "pescaderia":
		GameState.zone_id = place
		GameState.unlocked_zones = ["barrio", "plaza", place] as Array[String]
		return GameState.get_zone(place).scene_path
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = SHOP_FURNITURE.duplicate(true)
	p["floor"] = "floor_white"
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
	GameState.weather = GameState.Weather.SUNNY
	return GameState.get_local("local_esperanza").scene_path


## La finca llena (Fase 14): las cuatro etapas, las ocho líneas abiertas con todos sus operarios y un minuto de planta
## andando (bandejas en todas las bandas y cajas en los cuartos fríos). Devuelve la escena de la finca.
static func prepare_full_finca() -> String:
	GameState.enter_plant_directly()
	var p := GameState.plant
	p.stage = GameState.plant_balance.stage_prices.size()
	for li in p.lines.size():
		p.open_line(li)
		for si in p.lines[li].stations.size():
			p.lines[li].stations[si].learned = true
			p.hire(li, si)
	# Fase 16: con el surtidor (su montacargas anda por el patio).
	p.forklift = true
	# Fase 15: con la flota, las jaulas y las tres rutas (sus barcos se ven en el fiordo).
	p.boats = GameState.plant_balance.boat_max
	p.cages = GameState.plant_balance.cage_max
	for r: Dictionary in Plant.ROUTES:
		p.routes[r["id"]] = 0
	for i in 600:
		p.tick(0.1)
	return GameState.PLANT_SCENE


## Sin guardar ni cambiar de escena.
static func _configure(site: Node) -> void:
	if site is PlantSite:
		(site as PlantSite).change_scene_on_zone_change = false
		(site as PlantSite).autosave = false
	elif site is WorkSite:
		(site as WorkSite).change_scene_on_zone_change = false
		(site as WorkSite).autosave = false
	elif site is RenovationSite:
		(site as RenovationSite).autosave = false


## Gente y pescado, siempre igual (con la misma semilla).
func _prepare(site: Node, place: String, people: int) -> void:
	if site is WorkSite:
		var spawner: CustomerSpawner = (site as WorkSite).spawner
		for s in GameState.get_zone_species():
			for i in 2:
				(site as WorkSite).cart.buy_fish(s)
		(site as WorkSite).cart.buy_ice()
		for i in people:
			var c := spawner.spawn_passerby(i < 6, "habitual")
			c.position.x = randf_range(-25.0, 15.0)
		return
	var shop := site as RenovationSite
	if place == "pescaderia" and shop:
		for s in GameState.get_zone_species():
			for i in 3:
				shop.shop_stock.buy_fish(s)
		for i in people:
			var c := shop.shop.spawn_passerby(true, ["habitual", "turista", "restaurantero", "habitual"][i % 4])
			c.position.z -= i * 0.6


## Pone la cámara de primera persona en el camino (interpolando entre los puntos).
static func _place_camera(player: Player, path: Array, t: float) -> void:
	var i := 0
	while i < path.size() - 2 and t > float(path[i + 1][0]):
		i += 1
	var a: Array = path[i]
	var b: Array = path[mini(i + 1, path.size() - 1)]
	var span := maxf(0.001, float(b[0]) - float(a[0]))
	var k := clampf((t - float(a[0])) / span, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)  # suave al llegar y al salir de cada punto
	player.global_position = (a[1] as Vector3).lerp(b[1], k)
	player.velocity = Vector3.ZERO
	player.rotation = Vector3(0, deg_to_rad(lerpf(float(a[2]), float(b[2]), k)), 0)
	player.head.rotation = Vector3(deg_to_rad(lerpf(float(a[3]), float(b[3]), k)), 0, 0)


func _cleanup_site() -> void:
	if _site and is_instance_valid(_site):
		remove_child(_site)
		_site.queue_free()
	_site = null


# --- Informe -----------------------------------------------------------------

## Datos del PC y de las opciones para el informe.
static func system_info() -> Dictionary:
	var vp_size := Vector2i(DisplayServer.window_get_size()) if DisplayServer.get_name() != "headless" else Vector2i(1280, 720)
	var render_scale := float(Settings.get_value("render_scale"))
	var method := RenderingServer.get_current_rendering_method()
	var driver := OS.get_video_adapter_driver_info()
	return {
		"version": str(ProjectSettings.get_setting("application/config/version", "")),
		"gpu": RenderingServer.get_video_adapter_name(),
		"vendor": RenderingServer.get_video_adapter_vendor(),
		"api": RenderingServer.get_video_adapter_api_version(),
		"driver": " ".join(driver) if not driver.is_empty() else "",
		"cpu": "%s · %d" % [OS.get_processor_name(), OS.get_processor_count()],
		"os": "%s %s" % [OS.get_name(), OS.get_version()],
		"method": method,
		"resolution": "%d×%d" % [vp_size.x, vp_size.y],
		"render_resolution": "%d×%d" % [roundi(vp_size.x * render_scale), roundi(vp_size.y * render_scale)],
		"scale": render_scale,
		"upscaler": int(Settings.get_value("upscaler")),
		"scaling_mode": int(Settings.scaling_mode(render_scale, int(Settings.get_value("upscaler")), method)),
		"quality": int(Settings.get_value("quality")),
		"vsync": bool(Settings.get_value("vsync")),
		"fps_limit": Settings.FPS_LIMITS[int(Settings.get_value("fps_limit_index"))],
		"steam_deck": Settings.is_steam_deck(),
		"date": Time.get_datetime_string_from_system(false, true),
	}


## Lo que se mide puede bajar de la meta por el ruido de la medición (un cuadro tarde, una pantalla de
## 59,94 Hz): hasta un 2 % por debajo todavía cumple.
const GOAL_TOLERANCE := 0.98

## Formatos de respaldo (en inglés, para quien recibe el informe) si una traducción trae mal los "%".
const FALLBACK_FORMATS := {
	"PERF_REPORT_TITLE": "Performance test · version %s · %s",
	"PERF_REPORT_GPU": "GPU: %s (%s) · API %s · driver %s",
	"PERF_REPORT_CPU": "CPU: %s threads · system: %s",
	"PERF_REPORT_SETTINGS": "Settings: %s · resolution %s (3D %s, scale %d%%, upscaling: %s) · quality %s · VSync: %s · FPS limit: %s",
	"PERF_REPORT_HEADER": "Results (%d s per place):",
	"PERF_REPORT_ROW": "%s: %.1f FPS average · 1%% low %.1f · worst frame %.1f ms · stutters %d · load %.2f s",
	"PERF_REPORT_TOTAL": "Total: %.1f FPS average · 1%% low %.1f · worst frame %.1f ms · stutters %d",
	"PERF_GOAL_PC": "Goal: %.0f FPS average, 1%% low above %.0f and no stutters.",
	"PERF_GOAL_DECK": "Steam Deck goal: a steady %.0f FPS (1%% low above %.0f) and no stutters.",
	"PERF_GOAL_LOW": "Low quality goal: %.0f FPS average and 1%% low above %.0f.",
}


## Traduce `key` y le pone `args`. Si la traducción no tiene los mismos "%" que `args` (un error al traducir),
## usa el formato de respaldo: el informe nunca sale vacío (G1, ronda 1).
static func format_line(key: String, args: Array) -> String:
	var text := TranslationServer.translate(key)
	if placeholder_count(text) != args.size():
		text = FALLBACK_FORMATS.get(key, "")
		if placeholder_count(text) != args.size():
			text = key + " %s".repeat(args.size())
	return text % args


## Cuántos valores pide un texto con "%" (sin contar "%%").
static func placeholder_count(text: String) -> int:
	var re := RegEx.create_from_string("%[-+ 0#]*[0-9]*(?:\\.[0-9]+)?([sdifxXcvo%])")
	var n := 0
	for m in re.search_all(text):
		if m.get_string(1) != "%":
			n += 1
	return n


## El texto del informe (en el idioma del juego), listo para pegar.
static func build_report(rows: Array, info: Dictionary) -> String:
	var tr_ := func(k: String) -> String: return TranslationServer.translate(k)
	var lines: PackedStringArray = []
	lines.append(format_line("PERF_REPORT_TITLE", [info.version, info.date]))
	lines.append(format_line("PERF_REPORT_GPU", [info.gpu, info.vendor, info.api,
		info.driver if info.driver != "" else "—"]))
	lines.append(format_line("PERF_REPORT_CPU", [info.cpu, info.os]))
	var scaling: String = tr_.call("PERF_SCALING_NONE")
	if float(info.scale) < 0.999:
		scaling = tr_.call(["PERF_SCALING_BILINEAR", "PERF_SCALING_FSR1", "PERF_SCALING_FSR2"][
			{Viewport.SCALING_3D_MODE_BILINEAR: 0, Viewport.SCALING_3D_MODE_FSR: 1, Viewport.SCALING_3D_MODE_FSR2: 2}.get(int(info.scaling_mode), 0)])
	lines.append(format_line("PERF_REPORT_SETTINGS", [
		{"forward_plus": "Forward+ (Vulkan)", "mobile": "Mobile", "gl_compatibility": "OpenGL"}.get(info.method, info.method),
		info.resolution, info.render_resolution, roundi(float(info.scale) * 100.0), scaling,
		tr_.call(Settings.QUALITY_KEYS[clampi(int(info.quality), 0, Settings.QUALITY_KEYS.size() - 1)]) + (" · Steam Deck" if info.steam_deck else ""),
		tr_.call("PERF_YES") if info.vsync else tr_.call("PERF_NO"),
		tr_.call("OPT_UNLIMITED") if int(info.fps_limit) == 0 else str(info.fps_limit)]))
	lines.append(tr_.call("PERF_REPORT_MEASURED"))
	lines.append("")
	lines.append(format_line("PERF_REPORT_HEADER", [int(info.get("tour_seconds", TOUR_SECONDS))]))
	var total_frames := 0
	var total_ms := 0.0
	var worst_low := INF
	var worst_ms := 0.0
	var hitches := 0
	for r: Dictionary in rows:
		lines.append(format_line("PERF_REPORT_ROW", [tr_.call(r.name), r.avg, r.low, r.worst_ms, int(r.hitches), r.load_s]))
		total_frames += int(r.frames)
		total_ms += 1000.0 * float(r.frames) / maxf(float(r.avg), 0.001)
		worst_low = minf(worst_low, float(r.low))
		worst_ms = maxf(worst_ms, float(r.worst_ms))
		hitches += int(r.hitches)
	if rows.is_empty():
		return "\n".join(lines)
	var avg := 1000.0 * total_frames / maxf(total_ms, 0.001)
	lines.append(format_line("PERF_REPORT_TOTAL", [avg, worst_low, worst_ms, hitches]))
	lines.append("")
	var goal := goal_for(int(info.quality), bool(info.steam_deck))
	lines.append(format_line(goal.key, [goal.avg, goal.low]))
	lines.append(tr_.call("PERF_GOAL_MET") if meets_goal(goal, avg, worst_low, hitches) else tr_.call("PERF_GOAL_NOT_MET"))
	return "\n".join(lines)


## ¿Cumple la meta? Con el margen de GOAL_TOLERANCE para el promedio y el 1 % más lento.
static func meets_goal(goal: Dictionary, avg: float, low: float, hitches: int) -> bool:
	return avg >= float(goal.avg) * GOAL_TOLERANCE and low >= float(goal.low) * GOAL_TOLERANCE \
		and (int(goal.hitches) < 0 or hitches <= int(goal.hitches))


## La meta que corresponde a las opciones (docs/arte/medir_fps.md).
static func goal_for(quality: int, steam_deck: bool) -> Dictionary:
	if steam_deck:
		return {"key": "PERF_GOAL_DECK", "avg": 40.0, "low": 36.0, "hitches": 0}
	if quality == Settings.Quality.LOW:
		return {"key": "PERF_GOAL_LOW", "avg": 30.0, "low": 25.0, "hitches": -1}
	return {"key": "PERF_GOAL_PC", "avg": 60.0, "low": 45.0, "hitches": 0}


## Guarda el informe en user://rendimiento/prueba_<fecha>.txt y devuelve la ruta ("" si no se pudo).
static func save_report(text: String) -> String:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(REPORT_DIR))
	var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var path := "%s/prueba_%s.txt" % [REPORT_DIR, stamp]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_string(text + "\n")
	f.close()
	return path


func _show_report() -> void:
	_overlay.text = ""
	_cover.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var panel := PerformanceReportPanel.new()
	panel.report_text = report_text
	panel.report_path = report_path
	panel.back_pressed.connect(func() -> void: get_tree().change_scene_to_file(MAIN_MENU_SCENE))
	_report_panel = panel
	add_child(panel)


## Recibe lo que se toca antes que nadie mientras corre la prueba (va de último en la raíz: Godot reparte la
## entrada de atrás hacia adelante). Esc o B cancelan; nada más llega al juego (ni la pausa, ni el mapa, ni el
## modo construir), así no cambia lo que se mide. Con el informe en pantalla ya no hace nada.
class InputGuard extends Node:
	var test: PerformanceTest

	func _ready() -> void:
		name = "PruebaRendimientoEntrada"
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _input(event: InputEvent) -> void:
		if test == null or not is_instance_valid(test) or test._report_panel != null:
			return
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
			test.cancel()
		get_viewport().set_input_as_handled()
