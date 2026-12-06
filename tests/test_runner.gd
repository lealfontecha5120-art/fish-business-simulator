extends Node
## Pruebas automáticas de la Fase 1.
##
## Ejecutar desde la carpeta del proyecto:
##   godot --headless --path . res://tests/test_runner.tscn
## Termina con código 0 si todo pasa y 1 si algo falla.

const STREET_SCENE := "res://world/zones/barrio.tscn"
const FISH_SCENE := "res://props/fish_placeholder.tscn"
const TRANSLATIONS_CSV := "res://translations/textos.csv"
const TEST_SAVE_PATH := "user://test_partida.json"
const TEST_SAVE_BASE := "user://test_ranura"
const TEST_SETTINGS_PATH := "user://test_settings_runner.cfg"

var _passed := 0
var _failed := 0
## Errores de script durante las pruebas: una prueba que se cae a la mitad no llega a sus "check", y antes el
## total salía limpio igual. Cada uno cuenta como un fallo (revisión del Paso 8, ronda 3).
var _script_errors := ScriptErrorCounter.new()


## Registro del motor que solo cuenta los errores de script; no cuenta los push_error ni los avisos que
## algunas pruebas provocan a propósito (por ejemplo, las de partidas dañadas). El motor puede llamarlo
## desde otro hilo.
class ScriptErrorCounter extends Logger:
	var count := 0
	var _mutex := Mutex.new()

	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_SCRIPT:
			_mutex.lock()
			count += 1
			_mutex.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass


func _ready() -> void:
	_run_all.call_deferred()


func check(condition: bool, description: String) -> void:
	if condition:
		_passed += 1
		print("  OK     ", description)
	else:
		_failed += 1
		printerr("  FALLO  ", description)


func wait_physics(frames: int) -> void:
	await _wait_physics(frames)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _run_all() -> void:
	# Con argumentos (por ejemplo "-- fase8") solo corren las suites que los contienen.
	var only := OS.get_cmdline_user_args()
	OS.add_logger(_script_errors)
	# Los logros de las pruebas van a un archivo aparte (no tocan los del jugador).
	GameState.achievements_path = "user://test_logros.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.achievements_path))
	GameState._load_achievements()
	# La partida y las opciones de las pruebas también van aparte: correr las pruebas no
	# borra la partida del jugador ni cambia sus opciones. Las pruebas empiezan con las de fábrica.
	SaveGame.base = TEST_SAVE_BASE
	SaveGame.select_slot(1)
	SaveGame.path = TEST_SAVE_PATH
	_remove_test_files()
	Settings.save_path = TEST_SETTINGS_PATH
	Settings.load_settings()
	# Las pruebas se escriben en español (la primera vez el idioma sale del sistema).
	Settings.values["language"] = "es"
	Settings.reset_bindings()
	Settings.apply_all()
	print("== Pruebas automáticas — Fase 1 ==")
	_test_input_actions()
	_test_translations()
	_test_settings()
	if only.is_empty():
		await _test_main_menu()
		await _test_street()
	for suite_path: String in ["res://tests/fase2_tests.gd", "res://tests/fase3_tests.gd", "res://tests/fase4_tests.gd", "res://tests/fase5_tests.gd", "res://tests/fase6_tests.gd", "res://tests/fase7_tests.gd", "res://tests/fase8_tests.gd", "res://tests/fase9_tests.gd", "res://tests/fase10_tests.gd", "res://tests/fase11_tests.gd", "res://tests/fase12_tests.gd", "res://tests/graficos_tests.gd", "res://tests/fase13_tests.gd", "res://tests/fase14_tests.gd", "res://tests/fase15_tests.gd", "res://tests/fase16_tests.gd", "res://tests/fase17_tests.gd", "res://tests/fase18_tests.gd", "res://tests/fase19_tests.gd", "res://tests/fase20_tests.gd", "res://tests/fase21_tests.gd", "res://tests/fase22_tests.gd", "res://tests/fase22_acceso_tests.gd", "res://tests/fase23_tests.gd", "res://tests/fase24_tests.gd", "res://tests/fase25_tests.gd", "res://tests/fase26_tests.gd", "res://tests/fase27_tests.gd", "res://tests/fase28_tests.gd", "res://tests/fase29_tests.gd"]:
		if only.is_empty() or Array(only).any(func(o: String) -> bool: return suite_path.contains(o)):
			await _run_suite(suite_path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.achievements_path))
	Settings.flush()
	_remove_test_files()
	OS.remove_logger(_script_errors)
	if _script_errors.count > 0:
		_failed += _script_errors.count
		printerr("  FALLO  %d errores de script: una prueba se cayó a la mitad (ver \"SCRIPT ERROR\" arriba)" % _script_errors.count)
	print("== Resultado: %d OK, %d fallos ==" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _remove_test_files() -> void:
	var files: Array[String] = [TEST_SAVE_PATH, TEST_SAVE_PATH + ".bak", TEST_SAVE_PATH + ".tmp", SaveGame.backup_path(),
		SaveGame.temp_path(), TEST_SETTINGS_PATH, TEST_SAVE_BASE + ".json", TEST_SAVE_BASE + ".json.bak"]
	for n in range(1, SaveGame.SLOTS + 1):
		files.append(SaveGame.path_for_slot(n))
		files.append(SaveGame.path_for_slot(n) + ".bak")
		files.append(SaveGame.path_for_slot(n) + ".tmp")
	for p: String in files:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


## Ejecuta una suite de pruebas. Si no compila, cuenta como fallo (no se ignora).
func _run_suite(path: String) -> void:
	var script := load(path) as GDScript
	if script == null or not script.can_instantiate():
		check(false, "la suite %s compila sin errores" % path)
		return
	# Cada suite empieza con las ayudas de teclado (las pruebas con mando lo cambian).
	Settings.set_using_pad(false)
	var suite: Node = script.new()
	suite.runner = self
	add_child(suite)
	await suite.run()
	suite.queue_free()


func _test_input_actions() -> void:
	print("-- Controles")
	for action in ["move_forward", "move_back", "move_left", "move_right", "look_up",
			"look_down", "look_left", "look_right", "jump", "sprint", "interact", "throw",
			"toggle_camera", "pause", "toggle_help", "toggle_fps", "stress_test", "offer_extra", "tablet", "build_mode", "build_rotate", "build_sell", "build_undo", "camera_left", "camera_right", "bug_report"]:
		check(InputMap.has_action(action) and not InputMap.action_get_events(action).is_empty(),
			"acción '%s' registrada con al menos un control" % action)


func _test_translations() -> void:
	print("-- Traducciones")
	var file := FileAccess.open(TRANSLATIONS_CSV, FileAccess.READ)
	check(file != null, "existe translations/textos.csv")
	if file == null:
		return
	var header := file.get_csv_line()
	check(Array(header) == ["keys", "es", "en"], "encabezado del CSV es keys,es,en")
	var keys := {}
	var all_filled := true
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < 3 or row[0].is_empty():
			continue
		check(not keys.has(row[0]), "clave no repetida: %s" % row[0])
		keys[row[0]] = true
		if row[1].strip_edges().is_empty() or row[2].strip_edges().is_empty():
			all_filled = false
			printerr("         falta texto para ", row[0])
	check(all_filled, "todas las claves tienen texto en español e inglés")

	# Toda clave usada en el código debe existir en el CSV.
	var regex := RegEx.new()
	regex.compile("\"([A-Z][A-Z0-9]+_[A-Z0-9_]+)\"")
	var missing: Array[String] = []
	for path in _list_files("res://", ["gd", "tscn", "tres"]):
		if path.begins_with("res://tests/"):
			continue
		var text := FileAccess.get_file_as_string(path)
		for m in regex.search_all(text):
			var key := m.get_string(1)
			if not keys.has(key) and not missing.has(key):
				missing.append(key)
	check(missing.is_empty(), "todas las claves usadas en el código existen %s" % str(missing))

	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	check(tr("MENU_PLAY") == "Jugar", "traducción al español funciona (MENU_PLAY = Jugar)")
	TranslationServer.set_locale("en")
	check(tr("MENU_PLAY") == "Play", "traducción al inglés funciona (MENU_PLAY = Play)")
	TranslationServer.set_locale(previous)


func _list_files(dir_path: String, extensions: Array) -> Array[String]:
	var result: Array[String] = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return result
	for sub in dir.get_directories():
		if sub.begins_with("."):
			continue
		result.append_array(_list_files(dir_path.path_join(sub), extensions))
	for f in dir.get_files():
		if extensions.has(f.get_extension()):
			result.append(dir_path.path_join(f))
	return result


func _test_settings() -> void:
	print("-- Opciones (guardar / cargar)")
	var test_path := "user://test_settings.cfg"
	var a: Node = load("res://autoload/settings.gd").new()
	a.save_path = test_path
	a.set_value("quality", 3)
	a.set_value("fov", 90.0)
	a.set_value("language", "en")
	a.set_value("invert_y", true)
	a.save_now()

	var b: Node = load("res://autoload/settings.gd").new()
	b.save_path = test_path
	b.load_settings()
	check(b.get_value("quality") == 3, "la calidad se guarda y se carga")
	check(is_equal_approx(b.get_value("fov"), 90.0), "el campo de visión se guarda y se carga")
	check(b.get_value("language") == "en", "el idioma se guarda y se carga")
	check(b.get_value("invert_y") == true, "invertir eje se guarda y se carga")

	b.set_value("fov", 500.0)
	check(is_equal_approx(b.get_value("fov"), 100.0), "un campo de visión inválido se limita a 100")
	b.set_value("language", "xx")
	check(b.get_value("language") == "es", "un idioma inválido vuelve a español")
	b.set_value("quality", -4)
	check(b.get_value("quality") == 0, "una calidad inválida se limita a Baja")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	a.free()
	b.free()


func _test_main_menu() -> void:
	print("-- Menú principal")
	var menu: Control = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	check(menu.get_child_count() > 0, "el menú principal se construye")
	menu.queue_free()
	await get_tree().process_frame


func _test_street() -> void:
	print("-- Calle de pruebas")
	var street: Node3D = load(STREET_SCENE).instantiate()
	add_child(street)
	await _wait_physics(40)

	var player: Player = street.get_node("Player")
	check(player != null, "el jugador existe en la calle")
	check(player.is_on_floor(), "el jugador cae y queda en el suelo")

	# Cámara 1.ª / 3.ª persona
	check(player.fp_camera.current and not player.third_person, "empieza en primera persona")
	player.toggle_camera()
	check(player.tp_camera.current and player.third_person, "V cambia a tercera persona")
	player.toggle_camera()
	check(player.fp_camera.current, "V vuelve a primera persona")

	# Movimiento: llevar al jugador a una zona libre, mirando hacia -Z (norte).
	player.global_position = Vector3(10, 0.2, 0)
	player.rotation = Vector3.ZERO
	player.head.rotation = Vector3.ZERO
	await _wait_physics(10)
	var start := player.global_position
	Input.action_press("move_forward")
	await _wait_physics(30)
	Input.action_release("move_forward")
	var moved := player.global_position - start
	check(moved.z < -1.0, "W mueve al jugador hacia adelante (%.2f m)" % -moved.z)
	await _wait_physics(20)

	# Interacción: un pescado congelado flotando frente a la cabeza.
	var fish: PickableItem = load(FISH_SCENE).instantiate()
	fish.freeze = true
	street.add_child(fish)
	fish.global_position = player.head.global_position + Vector3(0, 0, -1.5)
	await _wait_physics(5)
	check(player.interactor.focused == fish, "el jugador detecta el pescado que mira")
	check(fish.get_interaction_text() != "", "aparece el mensaje para agarrar")

	player.interactor.try_interact()
	check(player.interactor.held_item == fish and fish.is_held, "E agarra el pescado")
	await _wait_physics(30)
	var distance := fish.global_position.distance_to(player.interactor.get_hold_position())
	check(distance < 0.3, "el pescado sigue la mano del jugador (%.2f m)" % distance)

	player.interactor.try_interact()
	check(player.interactor.held_item == null and not fish.is_held, "E suelta el pescado")
	check(is_equal_approx(fish.gravity_scale, 1.0), "el pescado soltado vuelve a tener gravedad")
	await _wait_physics(60)
	check(fish.global_position.y < player.head.global_position.y - 0.5, "el pescado soltado cae")

	player.interactor.try_interact()  # vuelve a agarrarlo si lo mira (puede no mirarlo ya)
	if player.interactor.held_item == null:
		player.interactor.grab(fish)
	player.interactor.throw()
	check(player.interactor.held_item == null and fish.linear_velocity.length() > 3.0,
		"clic derecho lanza el pescado")

	# Interruptor de luz
	var lamp_light: Light3D = street.get_node("StreetLamp/Light")
	var light_switch: LightSwitch = street.get_node("StreetLamp/Switch")
	check(lamp_light.visible, "la farola empieza encendida")
	light_switch.interact(player)
	check(not lamp_light.visible, "el interruptor apaga la farola")
	light_switch.interact(player)
	check(lamp_light.visible, "el interruptor vuelve a encender la farola")

	# Prueba de rendimiento
	var stress: StressTest = street.get_node("StressTest")
	street.toggle_stress_test()
	check(stress.active and stress.get_walker_count() == stress.count,
		"F4 crea %d peatones" % stress.count)
	await get_tree().process_frame
	street.toggle_stress_test()
	check(not stress.active and stress.get_walker_count() == 0, "F4 de nuevo los quita")

	# Menú de pausa
	var pause_menu := street.get_node("PauseMenu")
	pause_menu.open()
	check(get_tree().paused and pause_menu.is_open(), "Esc abre la pausa y detiene el juego")
	pause_menu.resume()
	check(not get_tree().paused and not pause_menu.is_open(), "Continuar cierra la pausa")

	# Opciones aplicadas al mundo
	Settings.set_value("quality", Settings.Quality.LOW)
	var sun: DirectionalLight3D = street.get_node("Sun")
	check(sun.directional_shadow_mode == DirectionalLight3D.SHADOW_ORTHOGONAL,
		"calidad Baja usa sombras simples")
	Settings.set_value("quality", Settings.Quality.ULTRA)
	check(sun.directional_shadow_mode == DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS,
		"calidad Ultra usa sombras de 4 cortes")
	Settings.load_settings()  # deshacer cambios de prueba sin tocar el archivo
	Settings.apply_all()

	street.queue_free()
	await get_tree().process_frame
