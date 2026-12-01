extends Node
## Opciones del juego (gráficos, controles, idioma).
##
## Es un "autoload": existe siempre y se accede desde cualquier script con `Settings`.
## Guarda las opciones en user://settings.cfg y las aplica al motor.
## También registra las acciones de entrada (teclado, ratón y mando).

signal settings_changed

enum Quality { LOW, MEDIUM, HIGH, ULTRA }
enum WindowMode { WINDOWED, FULLSCREEN, BORDERLESS }

const DEFAULT_SAVE_PATH := "user://settings.cfg"
const SECTION := "settings"

## Opciones del límite de FPS (0 = sin límite).
const FPS_LIMITS: Array[int] = [30, 60, 120, 144, 0]

## Claves de traducción de cada nivel de calidad (mismo orden que Quality).
const QUALITY_KEYS: Array[String] = [
	"OPT_QUALITY_LOW", "OPT_QUALITY_MEDIUM", "OPT_QUALITY_HIGH", "OPT_QUALITY_ULTRA",
]

## Valores por defecto. Cualquier opción nueva se agrega aquí.
const DEFAULTS := {
	"quality": Quality.MEDIUM,
	"window_mode": WindowMode.WINDOWED,
	"vsync": true,
	"fps_limit_index": 4,
	"render_scale": 1.0,
	"fov": 75.0,
	"mouse_sensitivity": 1.0,
	"invert_y": false,
	"language": "es",
	"show_fps": true,
}

## Límites válidos para las opciones numéricas: [mínimo, máximo].
const RANGES := {
	"quality": [0, 3],
	"window_mode": [0, 2],
	"fps_limit_index": [0, 4],
	"render_scale": [0.5, 1.0],
	"fov": [60.0, 100.0],
	"mouse_sensitivity": [0.1, 3.0],
}

const LANGUAGES: Array[String] = ["es", "en"]

var save_path := DEFAULT_SAVE_PATH
var values := DEFAULTS.duplicate()

var _save_timer: Timer


func _ready() -> void:
	ensure_input_actions()
	_save_timer = Timer.new()
	_save_timer.one_shot = true
	_save_timer.wait_time = 0.5
	_save_timer.timeout.connect(save_now)
	add_child(_save_timer)
	load_settings()
	apply_all()


func _notification(what: int) -> void:
	# Guardar al cerrar la ventana por si quedó un cambio pendiente.
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _save_timer and not _save_timer.is_stopped():
		save_now()


# --- Lectura y escritura ---------------------------------------------------

func get_value(key: String) -> Variant:
	return values.get(key, DEFAULTS.get(key))


## Cambia una opción, la aplica y la guarda (con un pequeño retraso para no
## escribir el archivo en cada movimiento de un deslizador).
func set_value(key: String, value: Variant) -> void:
	if not DEFAULTS.has(key):
		push_warning("Opción desconocida: %s" % key)
		return
	values[key] = _sanitize(key, value)
	apply_all()
	_request_save()
	settings_changed.emit()


func _sanitize(key: String, value: Variant) -> Variant:
	var default: Variant = DEFAULTS[key]
	match typeof(default):
		TYPE_BOOL:
			return bool(value)
		TYPE_INT:
			var r: Array = RANGES.get(key, [-2147483648, 2147483647])
			return clampi(int(value), int(r[0]), int(r[1]))
		TYPE_FLOAT:
			var r: Array = RANGES.get(key, [-INF, INF])
			return clampf(float(value), float(r[0]), float(r[1]))
		TYPE_STRING:
			if key == "language" and not LANGUAGES.has(str(value)):
				return default
			return str(value)
	return default


func _request_save() -> void:
	if _save_timer and _save_timer.is_inside_tree():
		_save_timer.start()
	else:
		save_now()


func save_now() -> void:
	var cfg := ConfigFile.new()
	for key: String in values:
		cfg.set_value(SECTION, key, values[key])
	var err := cfg.save(save_path)
	if err != OK:
		push_warning("No se pudieron guardar las opciones (%s)" % error_string(err))


func load_settings() -> void:
	values = DEFAULTS.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		return  # Primera vez: se usan los valores por defecto.
	for key: String in DEFAULTS:
		if cfg.has_section_key(SECTION, key):
			values[key] = _sanitize(key, cfg.get_value(SECTION, key))


# --- Aplicar opciones al motor --------------------------------------------

func apply_all() -> void:
	if not is_inside_tree():
		return
	TranslationServer.set_locale(str(get_value("language")))
	_apply_window()
	apply_world_quality()


func _apply_window() -> void:
	Engine.max_fps = FPS_LIMITS[int(get_value("fps_limit_index"))]
	if DisplayServer.get_name() == "headless":
		return
	match int(get_value("window_mode")):
		WindowMode.WINDOWED:
			if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		WindowMode.FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		WindowMode.BORDERLESS:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if get_value("vsync") else DisplayServer.VSYNC_DISABLED)


## Aplica la calidad gráfica a la escena actual. Las escenas 3D llaman a esto
## al cargar. Busca el sol en el grupo "sun" y el ambiente en "world_environment".
func apply_world_quality() -> void:
	if not is_inside_tree():
		return
	var q := int(get_value("quality"))
	var vp := get_viewport()
	vp.scaling_3d_scale = float(get_value("render_scale"))
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	# FXAA no existe en el renderizador "Compatibility" (respaldo para GPU antiguas).
	if RenderingServer.get_current_rendering_method() != "gl_compatibility":
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q <= Quality.MEDIUM \
			else Viewport.SCREEN_SPACE_AA_DISABLED
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096, 4096][q], true)

	for node in get_tree().get_nodes_in_group("sun"):
		var sun := node as DirectionalLight3D
		if sun == null:
			continue
		sun.shadow_enabled = true
		sun.directional_shadow_mode = [
			DirectionalLight3D.SHADOW_ORTHOGONAL,
			DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS,
			DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS,
			DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS,
		][q]
		sun.directional_shadow_max_distance = [40.0, 60.0, 100.0, 150.0][q]

	for node in get_tree().get_nodes_in_group("world_environment"):
		var world_env := node as WorldEnvironment
		if world_env == null or world_env.environment == null:
			continue
		world_env.environment.ssao_enabled = q >= Quality.HIGH
		world_env.environment.glow_enabled = q >= Quality.MEDIUM
		world_env.environment.sdfgi_enabled = false


# --- Acciones de entrada ---------------------------------------------------

## Registra las acciones de control. Solo agrega eventos a acciones nuevas,
## así en el futuro se podrán reasignar teclas sin duplicados.
func ensure_input_actions() -> void:
	_action("move_forward", [_key(KEY_W), _key(KEY_UP), _axis(JOY_AXIS_LEFT_Y, -1.0)])
	_action("move_back", [_key(KEY_S), _key(KEY_DOWN), _axis(JOY_AXIS_LEFT_Y, 1.0)])
	_action("move_left", [_key(KEY_A), _key(KEY_LEFT), _axis(JOY_AXIS_LEFT_X, -1.0)])
	_action("move_right", [_key(KEY_D), _key(KEY_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0)])
	_action("look_up", [_axis(JOY_AXIS_RIGHT_Y, -1.0)])
	_action("look_down", [_axis(JOY_AXIS_RIGHT_Y, 1.0)])
	_action("look_left", [_axis(JOY_AXIS_RIGHT_X, -1.0)])
	_action("look_right", [_axis(JOY_AXIS_RIGHT_X, 1.0)])
	_action("jump", [_key(KEY_SPACE), _joy(JOY_BUTTON_A)])
	_action("sprint", [_key(KEY_SHIFT), _joy(JOY_BUTTON_LEFT_STICK)])
	_action("interact", [_key(KEY_E), _mouse(MOUSE_BUTTON_LEFT), _joy(JOY_BUTTON_X)])
	_action("throw", [_mouse(MOUSE_BUTTON_RIGHT), _joy(JOY_BUTTON_RIGHT_SHOULDER)])
	_action("offer_extra", [_key(KEY_R), _joy(JOY_BUTTON_B)])
	_action("tablet", [_key(KEY_TAB), _joy(JOY_BUTTON_BACK)])
	_action("build_mode", [_key(KEY_B)])
	_action("build_rotate", [_key(KEY_R)])
	_action("build_sell", [_key(KEY_X), _key(KEY_DELETE)])
	_action("camera_left", [_key(KEY_Q)])
	_action("camera_right", [_key(KEY_E)])
	_action("toggle_camera", [_key(KEY_V), _joy(JOY_BUTTON_Y)])
	_action("pause", [_key(KEY_ESCAPE), _joy(JOY_BUTTON_START)])
	_action("toggle_help", [_key(KEY_F1)])
	_action("toggle_fps", [_key(KEY_F3)])
	_action("stress_test", [_key(KEY_F4)])


func _action(action: StringName, events: Array[InputEvent]) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, 0.2)
	for ev in events:
		InputMap.action_add_event(action, ev)


func _key(keycode: Key) -> InputEvent:
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	return ev


func _mouse(button: MouseButton) -> InputEvent:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	return ev


func _joy(button: JoyButton) -> InputEvent:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	return ev


func _axis(axis: JoyAxis, direction: float) -> InputEvent:
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = direction
	return ev
