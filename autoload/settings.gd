extends Node
## Opciones del juego (gráficos, controles, idioma).
##
## Es un "autoload": existe siempre y se accede desde cualquier script con `Settings`.
## Guarda las opciones en user://settings.cfg y las aplica al motor.
## También registra las acciones de entrada (teclado, ratón y mando).

signal settings_changed
## Cambió el control con el que se juega (mando o teclado y ratón): las ayudas cambian de botones.
signal input_device_changed(pad: bool)

## true si lo último que se usó fue un mando (las ayudas muestran sus botones).
var using_pad := false

enum Quality { LOW, MEDIUM, HIGH, ULTRA, CUSTOM }
enum WindowMode { WINDOWED, FULLSCREEN, BORDERLESS }

const DEFAULT_SAVE_PATH := "user://settings.cfg"
const SECTION := "settings"

## Opciones del límite de FPS (0 = sin límite). Fase 12, G1: 40 para la Steam Deck y sin 144 (las
## opciones guardadas con la lista de antes se pasan a esta al cargar: ver _migrate_fps_limit).
const FPS_LIMITS: Array[int] = [30, 40, 60, 120, 0]
## La lista de antes (hasta la Fase 12, Paso 4): 30, 60, 120, 144 y sin límite.
const OLD_FPS_LIMITS: Array[int] = [30, 60, 120, 144, 0]
## En pausa y en los menús el juego no pasa de esto (gasta menos y calienta menos) y, con la ventana
## minimizada, casi no dibuja (Fase 12, G1).
const MENU_FPS := 30
## Minimizado: 10 y no menos (G1, ronda 1): con 5, la física (60 pasos por segundo, como mucho 8 por cuadro)
## no alcanzaba y el juego andaba al 67 % mientras la ventana estaba minimizada.
const MINIMIZED_FPS := 10
## Menús y modos que pausan el juego pero se juegan con las manos (el minijuego de precisión, el modo
## construir): con ellos abiertos no se baja a 30 FPS (cambiaría la dificultad del minijuego).
const FULL_FPS_GROUP := "full_fps"

## Claves de traducción de cada nivel de calidad (mismo orden que Quality).
const QUALITY_KEYS: Array[String] = [
	"OPT_QUALITY_LOW", "OPT_QUALITY_MEDIUM", "OPT_QUALITY_HIGH", "OPT_QUALITY_ULTRA", "OPT_QUALITY_CUSTOM",
]

## Cada parte de los gráficos por separado (G8). Con una calidad (Baja a Ultra) cada parte toma el nivel de
## esa calidad; con "Personalizada", el que eligió el jugador en Opciones → Gráficos avanzados.
const GFX_KEYS: Array[String] = ["gfx_shadows", "gfx_people_shadows", "gfx_ao", "gfx_bounce", "gfx_aa", "gfx_glow",
	"gfx_reflections", "gfx_particles", "gfx_fog", "gfx_draw_distance", "gfx_crowd"]
## Nivel de cada parte en Baja, Media, Alta y Ultra.
const GFX_PRESETS := {
	"gfx_shadows": [0, 1, 2, 3],  # sombra del sol: resolución, bordes suaves, cortes y distancia
	"gfx_people_shadows": [0, 1, 2, 3],  # hasta dónde da sombra la gente: 15, 30, 45 m o todas
	"gfx_ao": [0, 1, 2, 3],  # oclusión ambiental: apagada, baja, media, alta (a resolución completa)
	"gfx_bounce": [0, 0, 1, 2],  # luz rebotada: apagada, normal, alta
	"gfx_aa": [0, 1, 2, 2],  # bordes: FXAA, MSAA 2×, MSAA 4×
	"gfx_glow": [0, 1, 1, 1],  # resplandor de lámparas y pantallas
	"gfx_reflections": [0, 1, 1, 1],  # reflejos de los interiores (vidrio y acero)
	"gfx_particles": [0, 1, 1, 2],  # partículas de ambiente: pocas, normales, muchas
	"gfx_fog": [1, 1, 1, 1],  # neblina de distancia: apagada o encendida (parte del ambiente de cada zona)
	"gfx_draw_distance": [0, 1, 1, 2],  # distancia de dibujo del decorado: corta, normal, larga
	"gfx_crowd": [0, 1, 1, 1],  # gente decorativa (los vendedores de fondo; nunca los clientes): poca o toda
}
## Cuántos niveles tiene cada parte.
const GFX_LEVELS := {"gfx_shadows": 4, "gfx_people_shadows": 4, "gfx_ao": 4, "gfx_bounce": 3, "gfx_aa": 3,
	"gfx_glow": 2, "gfx_reflections": 2, "gfx_particles": 3, "gfx_fog": 2, "gfx_draw_distance": 3, "gfx_crowd": 2}
## Distancia de dibujo del decorado: hasta dónde se dibuja lo que tiene un rango de visibilidad (el empedrado,
## las tablas del muelle, los pájaros, las partículas), multiplicado por esto. Las sombras de la gente siguen su propia opción.
const DRAW_DISTANCE_BY_LEVEL: Array[float] = [0.75, 1.0, 1.35]
## Gente decorativa en "poca": qué parte de los vendedores de fondo se ve.
const CROWD_FEW_SHARE := 0.4
## Grupo de la gente decorativa (los vendedores de fondo de la plaza y de los eventos).
const CROWD_GROUP := "decorative_people"

## Valores por defecto. Cualquier opción nueva se agrega aquí.
const DEFAULTS := {
	"quality": Quality.MEDIUM,
	"window_mode": WindowMode.WINDOWED,
	"vsync": true,
	"fps_limit_index": 4,
	# La lista del límite de FPS es la de la Fase 12 G1 (las opciones de antes no tienen esta clave).
	"fps_limits_v2": true,
	# La calidad automática de la primera vez (G1) ya se hizo (o el jugador venía de una versión anterior).
	"auto_quality_done": false,
	"render_scale": 1.0,
	"upscaler": 2,
	"fov": 75.0,
	"mouse_sensitivity": 1.0,
	"invert_y": false,
	"language": "es",
	"show_fps": false,
	"volume_master": 0.8,
	"volume_music": 0.5,
	"volume_sfx": 0.8,
	"ui_scale": 1.0,
	"hold_to_work": true,
	# Gráficos por partes (G8): los de Media. Con una calidad de Baja a Ultra se copian de esa calidad.
	"gfx_shadows": 1,
	"gfx_people_shadows": 1,
	"gfx_ao": 1,
	"gfx_bounce": 0,
	"gfx_aa": 1,
	"gfx_glow": 1,
	"gfx_reflections": 1,
	"gfx_particles": 1,
	"gfx_fog": 1,
	"gfx_draw_distance": 1,
	"gfx_crowd": 1,
	# Accesibilidad (Fase 12, Paso 8): colores que se distinguen con daltonismo (azul y naranja en vez
	# de verde y rojo), menos movimiento y sin destellos, subtítulos de los sonidos importantes y la
	# velocidad de la cámara con el mando.
	"colorblind": false,
	"reduce_motion": false,
	"subtitles": false,
	# Fase 22 (P-60): si ya se ofrecieron los subtítulos al empezar, y su tamaño (1 = como el texto, hasta 1,5).
	"subtitles_asked": false,
	"subtitle_size": 1.0,
	# Fase 22 (P-45): el tamaño de la mira (1 = como siempre, hasta 2).
	"crosshair_size": 1.0,
	# Fase 22 (P-57): correr con una pulsada (y se deja de correr al pararse), en vez de mantener.
	"sprint_toggle": false,
	# Fase 25 (P-41, aspecto 7b): la tarjeta "Fila" con los pedidos y la oferta del regateo también en la interfaz.
	"queue_card": true,
	# Fase 22 (P-61): el brillo de la imagen 3D (1 = como siempre).
	"brightness": 1.0,
	# Fase 22 (P-06): el minijuego de las reparaciones más lento, con la zona más ancha y sin restar al fallar.
	"minigame_assist": false,
	# Fase 18 (P-10): cuánto más duran los avisos para leerlos (1 = lo normal, hasta 2 = el doble).
	"toast_time": 1.0,
	"pad_sensitivity": 1.0,
	# Registro de la sesión para las pruebas con jugadores (Paso 9): -1 sin preguntar, 0 no, 1 sí.
	"session_log": -1,
}

## Gráficos por calidad (Baja, Media, Alta, Ultra). Baja se queda liviana: sin MSAA, sombra de
## un solo corte y sin efectos caros. Ver docs/fases/FASE_11.md (Paso 8).
const MSAA_BY_QUALITY: Array[Viewport.MSAA] = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X,
	Viewport.MSAA_4X]
const SHADOW_ATLAS_BY_QUALITY: Array[int] = [1024, 4096, 4096, 8192]
const SHADOW_DISTANCE_BY_QUALITY: Array[float] = [40.0, 45.0, 70.0, 110.0]
const SOFT_SHADOWS_BY_QUALITY: Array[RenderingServer.ShadowQuality] = [RenderingServer.SHADOW_QUALITY_HARD,
	RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM,
	RenderingServer.SHADOW_QUALITY_SOFT_HIGH]
## Cuántas partículas de ambiente por calidad (G3), sobre las de siempre (las de Media): en Baja menos de la
## mitad (como la lluvia de antes: 600 gotas de 1400) y en Ultra un poco más (lluvia y flores más tupidas).
## El confeti, los destellos y el polvo al trabajar no cambian: avisan de algo.
const PARTICLES_BY_QUALITY: Array[float] = [0.45, 1.0, 1.0, 1.3]
## Proporción de partículas por nivel de "Partículas" (G8): pocas, normales y muchas.
const PARTICLES_BY_LEVEL: Array[float] = [0.45, 1.0, 1.3]
## Grupo de las partículas que siguen la calidad (con su cantidad de Media en el metadato "base_amount").
const PARTICLE_GROUP := "quality_particles"
## Oclusión ambiental (SSAO) y luz rebotada (SSIL) por calidad (G3): en Media la oclusión es la más liviana
## (casi no se nota la diferencia y es lo que más cuesta en una tarjeta modesta), en Alta las de siempre y en
## Ultra las mejores, a resolución completa (en las demás, a media resolución, donde no se nota).
const SSAO_QUALITY_BY_QUALITY: Array[RenderingServer.EnvironmentSSAOQuality] = [
	RenderingServer.ENV_SSAO_QUALITY_VERY_LOW, RenderingServer.ENV_SSAO_QUALITY_LOW,
	RenderingServer.ENV_SSAO_QUALITY_MEDIUM, RenderingServer.ENV_SSAO_QUALITY_HIGH]
const SSIL_QUALITY_BY_QUALITY: Array[RenderingServer.EnvironmentSSILQuality] = [
	RenderingServer.ENV_SSIL_QUALITY_VERY_LOW, RenderingServer.ENV_SSIL_QUALITY_LOW,
	RenderingServer.ENV_SSIL_QUALITY_MEDIUM, RenderingServer.ENV_SSIL_QUALITY_HIGH]
## Hasta dónde proyecta sombra la gente (metros desde la cámara; 0 = hasta donde llega la sombra del sol).
## Más lejos la sombra de una persona ocupa unos pocos píxeles y cada una cuesta una llamada de dibujo por
## cada corte de la sombra del sol (G3).
const PERSON_SHADOW_RANGE_BY_QUALITY: Array[float] = [15.0, 30.0, 45.0, 0.0]
## Grupo de las cápsulas que dan la sombra de cada persona (NpcVisuals).
const PERSON_SHADOW_GROUP := "person_shadow"
const SHADOW_MODE_BY_QUALITY: Array[DirectionalLight3D.ShadowMode] = [DirectionalLight3D.SHADOW_ORTHOGONAL,
	DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS,
	DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS]

## Cómo se agranda la imagen 3D cuando la escala de resolución es menor que 100 % (Paso 8): básico,
## AMD FSR 1 o AMD FSR 2 (el más nítido; solo en Forward+, el renderizador normal del juego). Con la
## escala al 100 % no se agranda nada.
enum Upscaler { BILINEAR, FSR1, FSR2 }
const UPSCALER_KEYS: Array[String] = ["OPT_UPSCALER_BILINEAR", "OPT_UPSCALER_FSR1", "OPT_UPSCALER_FSR2"]

## Pantallas de este ancho o menos (Steam Deck, portátiles pequeños) empiezan con el texto más grande.
const SMALL_SCREEN_WIDTH := 1440

## Límites válidos para las opciones numéricas: [mínimo, máximo].
const RANGES := {
	"quality": [0, 4],
	"gfx_shadows": [0, 3],
	"gfx_people_shadows": [0, 3],
	"gfx_ao": [0, 3],
	"gfx_bounce": [0, 2],
	"gfx_aa": [0, 2],
	"gfx_glow": [0, 1],
	"gfx_reflections": [0, 1],
	"gfx_particles": [0, 2],
	"gfx_fog": [0, 1],
	"gfx_draw_distance": [0, 2],
	"gfx_crowd": [0, 1],
	"window_mode": [0, 2],
	"fps_limit_index": [0, 4],
	"render_scale": [0.5, 1.0],
	"upscaler": [0, 2],
	"fov": [60.0, 100.0],
	"mouse_sensitivity": [0.1, 3.0],
	"volume_master": [0.0, 1.0],
	"volume_music": [0.0, 1.0],
	"volume_sfx": [0.0, 1.0],
	"ui_scale": [0.85, 1.4],
	"pad_sensitivity": [0.3, 3.0],
	"toast_time": [1.0, 2.0],
	"subtitle_size": [1.0, 1.5],
	"crosshair_size": [1.0, 2.0],
	"brightness": [0.8, 1.6],
	"session_log": [-1, 1],
}

const CONTROLS_SECTION := "controls"
## Acciones que el jugador puede reasignar (teclado y ratón; el mando no cambia).
## Fase 22 (P-35): mirar con el teclado (de fábrica I, J, K y L) también se reasigna.
const REBINDABLE_ACTIONS: Array[String] = ["move_forward", "move_back", "move_left", "move_right",
	"look_up", "look_down", "look_left", "look_right", "jump", "sprint", "interact", "throw", "offer_extra", "toggle_camera", "tablet", "build_mode", "toggle_help"]

## Teclas reasignadas: acción → [evento serializado]. Las que no están usan las de fábrica.
var bindings := {}

const LANGUAGES: Array[String] = ["es", "en"]

var save_path := DEFAULT_SAVE_PATH
## Acciones cuya tecla guardada se descartó al abrir porque ahora es fija: se avisa una vez, en la mañana.
var dropped_keys: Array[String] = []
var values := DEFAULTS.duplicate()
## Tope de FPS que manda sobre todo lo demás mientras se mide (prueba de rendimiento, calidad
## automática): -1 = ninguno, 0 = sin límite.
var fps_cap_override := -1
## Se está midiendo (begin_measuring): sin tope de FPS y sin sincronización vertical.
var measuring := false
## Las herramientas de capturas y los robots (use_tool_defaults): las capturas muestran lo que ve el jugador, sin el
## botón del modo moderador del menú (P-72, Fase 23), que solo existe en la versión de depuración.
var tool_mode := false
## El nivel Steam Deck se acaba de poner (la primera vez en la Deck): el menú principal lo avisa una vez.
var deck_preset_applied := false
## El tope de FPS de la opción (0 = sin límite); el que se aplica depende de si hay pausa o menús.
var _user_max_fps := 0

var _save_timer: Timer


func _ready() -> void:
	# Sigue escuchando el control con el que se juega también en los menús (juego en pausa).
	process_mode = Node.PROCESS_MODE_ALWAYS
	ensure_input_actions()
	_save_timer = Timer.new()
	_save_timer.one_shot = true
	_save_timer.wait_time = 0.5
	# Las opciones también se cambian desde la pausa: el temporizador debe correr con el juego pausado.
	_save_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	_save_timer.timeout.connect(save_now)
	add_child(_save_timer)
	load_settings()
	apply_all()


func _process(_delta: float) -> void:
	var wanted := effective_max_fps(_user_max_fps, _menu_or_pause(), _window_minimized(), fps_cap_override)
	if Engine.max_fps != wanted:
		Engine.max_fps = wanted


## En pausa o en un menú, salvo con algo abierto que se juega con las manos (FULL_FPS_GROUP).
func _menu_or_pause() -> bool:
	if not (get_tree().paused or _in_menu_screen()):
		return false
	for node in get_tree().get_nodes_in_group(FULL_FPS_GROUP):
		if node.get("active") == true or (node is CanvasItem and (node as CanvasItem).is_visible_in_tree()):
			return false
	return true


## Para medir (la Prueba de rendimiento y la calidad automática): sin tope de FPS y sin sincronización
## vertical, así se mide lo que da el PC y no lo que deja la pantalla (con 60 Hz nunca pasaría de 60).
func begin_measuring() -> void:
	measuring = true
	fps_cap_override = 0
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


## Vuelve el tope y la sincronización vertical de las opciones.
func end_measuring() -> void:
	measuring = false
	fps_cap_override = -1
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_ENABLED if get_value("vsync") else DisplayServer.VSYNC_DISABLED)


## El tope de FPS que se aplica: el de la opción; en pausa y en los menús, 30 como mucho; con la ventana
## minimizada, casi nada; y mientras se mide, el de la medición.
static func effective_max_fps(user_cap: int, menu_or_pause: bool, minimized: bool, override := -1) -> int:
	if override >= 0:
		return override
	if minimized:
		return MINIMIZED_FPS
	if menu_or_pause:
		return MENU_FPS if user_cap == 0 else mini(user_cap, MENU_FPS)
	return user_cap


## La escena es un menú (el menú principal o los créditos): se dibuja a 30 FPS como la pausa.
func _in_menu_screen() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.is_in_group("menu_screen")


func _window_minimized() -> bool:
	return DisplayServer.get_name() != "headless" \
		and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED


func _notification(what: int) -> void:
	# Guardar al cerrar la ventana (o al salir con el botón Salir) por si quedó un cambio pendiente.
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE:
		flush()


## Guarda ya si hay un cambio esperando (se llama antes de salir del juego).
func flush() -> void:
	if _save_timer and not _save_timer.is_stopped():
		_save_timer.stop()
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
	# Elegir una calidad (Baja a Ultra) pone cada parte en su nivel: "Personalizada" empieza desde ahí.
	if key == "quality":
		_sync_gfx_to_preset()
	# Cambiar una parte a mano deja la calidad en "Personalizada" (si no coincide con la calidad elegida).
	elif key in GFX_KEYS and int(values["quality"]) != Quality.CUSTOM \
			and int(values[key]) != int(GFX_PRESETS[key][int(values["quality"])]):
		values["quality"] = Quality.CUSTOM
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
	for action: String in bindings:
		cfg.set_value(CONTROLS_SECTION, action, bindings[action])
	var err := cfg.save(save_path)
	if err != OK:
		push_warning("No se pudieron guardar las opciones (%s)" % error_string(err))


func load_settings() -> void:
	values = DEFAULTS.duplicate()
	dropped_keys.clear()
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		# Primera vez: los valores por defecto, ajustados a la pantalla y al idioma del sistema
		# (sin pantalla, como en las pruebas automáticas, se quedan los de fábrica).
		if DisplayServer.get_name() != "headless":
			apply_first_run_defaults(DisplayServer.screen_get_size().x, OS.get_locale_language())
		return
	bindings.clear()
	if cfg.has_section(CONTROLS_SECTION):
		for action in cfg.get_section_keys(CONTROLS_SECTION):
			var data: Variant = cfg.get_value(CONTROLS_SECTION, action)
			# Una tecla guardada por una versión anterior que ahora es fija (por ejemplo, la Z, que desde la
			# Fase 12 deshace en el modo construir) se descarta: esa acción vuelve a su tecla de fábrica.
			if REBINDABLE_ACTIONS.has(action) and data is Dictionary:
				if fixed_key_owner(action, data) == "":
					bindings[action] = data
				else:
					dropped_keys.append(action)
	_apply_bindings()
	for key: String in DEFAULTS:
		if cfg.has_section_key(SECTION, key):
			values[key] = _sanitize(key, cfg.get_value(SECTION, key))
	_migrate_fps_limit(cfg)
	# Las opciones de antes de G8 no tienen las partes: toman las de su calidad.
	_sync_gfx_to_preset()
	# Quien ya jugaba eligió su calidad: la calidad automática es solo para la primera vez.
	if not cfg.has_section_key(SECTION, "auto_quality_done"):
		values["auto_quality_done"] = true
	# Fase 22 (P-60): a quien ya jugaba (ya respondió la pregunta del registro) no se le ofrecen los subtítulos; a un
	# jugador nuevo, sí, aunque sus opciones se hayan guardado antes de ir a jugar (jurado de accesibilidad, ronda 1).
	if not cfg.has_section_key(SECTION, "subtitles_asked"):
		values["subtitles_asked"] = int(values["session_log"]) >= 0
	# Se guarda sin la tecla descartada: el aviso sale una sola vez.
	if not dropped_keys.is_empty():
		save_now()


## Las opciones guardadas antes de la Fase 12 G1 tienen el índice de la lista de antes (30, 60, 120, 144 y
## sin límite): se pasa al mismo tope en la lista nueva (144 queda sin límite, que con la sincronización
## vertical encendida es lo mismo en un monitor de 144 Hz).
func _migrate_fps_limit(cfg: ConfigFile) -> void:
	if cfg.has_section_key(SECTION, "fps_limits_v2") or not cfg.has_section_key(SECTION, "fps_limit_index"):
		return
	values["fps_limit_index"] = migrated_fps_index(int(cfg.get_value(SECTION, "fps_limit_index")))
	values["fps_limits_v2"] = true


static func migrated_fps_index(old_index: int) -> int:
	var old_fps := OLD_FPS_LIMITS[clampi(old_index, 0, OLD_FPS_LIMITS.size() - 1)]
	var new_index := FPS_LIMITS.find(old_fps)
	return new_index if new_index >= 0 else FPS_LIMITS.find(0)


## El aviso de las teclas guardadas que se descartaron por ser fijas ("" si no hay). Sale una vez, en el aviso
## de la mañana (revisión del Paso 7: antes volvían a la de fábrica sin decir nada).
func dropped_keys_note() -> String:
	if dropped_keys.is_empty():
		return ""
	var names: PackedStringArray = []
	for action in dropped_keys:
		names.append(tr("ACTION_" + action.to_upper()))
	return tr("CONTROLS_FIXED_RESET") % ", ".join(names)


## Valores de la primera vez: el idioma del sistema (español o inglés) y, en pantallas
## pequeñas como la de la Steam Deck (1280×800), pantalla completa y el texto al 120 %.
## En la Steam Deck, además, su propio nivel de gráficos (G1).
func apply_first_run_defaults(screen_width: int, os_language: String) -> void:
	values["language"] = "es" if os_language == "es" else "en"
	if screen_width > 0 and screen_width <= SMALL_SCREEN_WIDTH:
		values["ui_scale"] = 1.2
		values["window_mode"] = WindowMode.BORDERLESS
	if is_steam_deck():
		apply_steam_deck_preset()


## Steam pone SteamDeck=1 al abrir el juego en la Steam Deck.
static func is_steam_deck() -> bool:
	return OS.get_environment("SteamDeck") == "1"


## Nivel "Steam Deck" (G1): calidad Media dibujada al 75 % y agrandada con AMD FSR 1 hasta los 1280×800 de
## la pantalla, con tope de 40 FPS (la Deck puede poner su pantalla a 40 Hz y así van parejos) y la
## sincronización vertical encendida. Cuenta como la calidad automática de la primera vez.
func apply_steam_deck_preset() -> void:
	deck_preset_applied = true
	values["quality"] = Quality.MEDIUM
	_sync_gfx_to_preset()
	values["render_scale"] = 0.75
	values["upscaler"] = Upscaler.FSR1
	values["fps_limit_index"] = FPS_LIMITS.find(40)
	values["vsync"] = true
	values["window_mode"] = WindowMode.BORDERLESS
	values["auto_quality_done"] = true


## Para las herramientas (capturas, robot, medición de rendimiento): español, interfaz al
## 100 % y en ventana, sin tocar los archivos del jugador (opciones, partidas y logros aparte).
func use_tool_defaults() -> void:
	save_path = "user://herramientas_opciones.cfg"
	tool_mode = true
	values = DEFAULTS.duplicate()
	values["auto_quality_done"] = true
	values["subtitles_asked"] = true
	values["language"] = "es"
	# Para revisar otras pantallas: captura_interfaz=1.2 (texto al 120 %) y captura_idioma=en (en minúsculas: en mayúsculas parecerían claves de traducción).
	if OS.has_environment("captura_interfaz"):
		values["ui_scale"] = _sanitize("ui_scale", float(OS.get_environment("captura_interfaz")))
	if OS.get_environment("captura_idioma") in ["es", "en"]:
		values["language"] = OS.get_environment("captura_idioma")
	bindings.clear()
	SaveGame.base = "user://herramientas_partida"
	SaveGame.select_slot(1)
	GameState.achievements_path = "user://herramientas_logros.json"
	GameState._load_achievements()
	_apply_bindings()
	apply_all()


# --- Aplicar opciones al motor --------------------------------------------

func apply_all() -> void:
	if not is_inside_tree():
		return
	TranslationServer.set_locale(str(get_value("language")))
	get_tree().root.content_scale_factor = float(get_value("ui_scale"))
	_apply_window()
	apply_world_quality()


func _apply_window() -> void:
	_user_max_fps = FPS_LIMITS[int(get_value("fps_limit_index"))]
	if is_inside_tree():
		Engine.max_fps = effective_max_fps(_user_max_fps, _menu_or_pause(), _window_minimized(), fps_cap_override)
	if DisplayServer.get_name() == "headless":
		return
	var wanted := window_mode_for(int(get_value("window_mode")), DisplayServer.window_get_mode())
	# Solo se cambia si hace falta: así mover un deslizador no parpadea ni restaura una ventana maximizada.
	if wanted != DisplayServer.window_get_mode():
		DisplayServer.window_set_mode(wanted)
	# Mientras se mide, sin sincronización vertical (ver begin_measuring).
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if get_value("vsync") and not measuring else DisplayServer.VSYNC_DISABLED)


## El modo de ventana que corresponde a la opción. En "ventana", una ventana maximizada o
## minimizada se deja como está.
static func window_mode_for(option: int, current: DisplayServer.WindowMode) -> DisplayServer.WindowMode:
	match option:
		WindowMode.FULLSCREEN:
			return DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
		WindowMode.BORDERLESS:
			return DisplayServer.WINDOW_MODE_FULLSCREEN
	if current in [DisplayServer.WINDOW_MODE_MAXIMIZED, DisplayServer.WINDOW_MODE_MINIMIZED, DisplayServer.WINDOW_MODE_WINDOWED]:
		return current
	return DisplayServer.WINDOW_MODE_WINDOWED


## Con una calidad de Baja a Ultra, cada parte de los gráficos toma el nivel de esa calidad.
func _sync_gfx_to_preset() -> void:
	var q := int(values.get("quality", Quality.MEDIUM))
	if q < 0 or q >= Quality.CUSTOM:
		return
	for k in GFX_KEYS:
		values[k] = int(GFX_PRESETS[k][q])


## Nivel de una parte de los gráficos (G8): el de la calidad elegida o, en "Personalizada", el del jugador.
func gfx(key: String) -> int:
	var q := int(get_value("quality"))
	if q >= 0 and q < Quality.CUSTOM:
		return int(GFX_PRESETS[key][q])
	return clampi(int(get_value(key)), 0, int(GFX_LEVELS[key]) - 1)


## Proporción de partículas de ambiente (ver PARTICLES_BY_LEVEL).
## Fase 22 (P-59): con "Menos movimiento" las partículas de ambiente (lluvia, polvo, vapor del hielo) son un tercio.
func particle_ratio() -> float:
	return PARTICLES_BY_LEVEL[gfx("gfx_particles")] * (CALM_PARTICLES if bool(get_value("reduce_motion")) else 1.0)


## Cuánto quedan las partículas con "Menos movimiento" (Fase 22, P-59).
const CALM_PARTICLES := 0.35


## Cantidad de partículas para `base` (la de Media) con la proporción `ratio` (al menos 1).
static func scaled_amount(base: int, ratio: float) -> int:
	return maxi(1, roundi(base * ratio))


## Marca unas partículas para que sigan la calidad: `base` es su cantidad en Media.
func follow_quality(p: CPUParticles3D, base: int) -> void:
	p.set_meta(&"base_amount", base)
	p.add_to_group(PARTICLE_GROUP)
	p.amount = scaled_amount(base, particle_ratio())


## Hasta dónde proyecta sombra la gente con la calidad actual (0 = sin límite).
func person_shadow_range() -> float:
	return PERSON_SHADOW_RANGE_BY_QUALITY[gfx("gfx_people_shadows")]


## Marca la cápsula de sombra de una persona para que siga la calidad.
func follow_person_shadow(shadow: GeometryInstance3D) -> void:
	shadow.add_to_group(PERSON_SHADOW_GROUP)
	shadow.visibility_range_end = person_shadow_range()
	shadow.visibility_range_end_margin = 2.0


## Aplica la calidad gráfica a la escena actual. Las escenas 3D llaman a esto
## al cargar. Busca el sol en el grupo "sun" y el ambiente en "world_environment".
func apply_world_quality() -> void:
	if not is_inside_tree():
		return
	var shadow_range := person_shadow_range()
	for node in get_tree().get_nodes_in_group(PERSON_SHADOW_GROUP):
		(node as GeometryInstance3D).visibility_range_end = shadow_range
	var ratio := particle_ratio()
	for node in get_tree().get_nodes_in_group(PARTICLE_GROUP):
		var p := node as CPUParticles3D
		if p and p.has_meta(&"base_amount"):
			var amount := scaled_amount(int(p.get_meta(&"base_amount")), ratio)
			if p.amount != amount:
				p.amount = amount
	var shadows := gfx("gfx_shadows")
	var aa := gfx("gfx_aa")
	var ao := gfx("gfx_ao")
	var bounce := gfx("gfx_bounce")
	var vp := get_viewport()
	var method := RenderingServer.get_current_rendering_method()
	var render_scale := float(get_value("render_scale"))
	vp.scaling_3d_scale = render_scale
	vp.scaling_3d_mode = scaling_mode(render_scale, int(get_value("upscaler")), method)
	vp.fsr_sharpness = 0.25
	var fsr2 := vp.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2
	# Bordes: FXAA en Baja (casi gratis); MSAA desde Media (más nítido que TAA y sin estelas
	# en lo que se mueve). FXAA no existe en el renderizador "Compatibility". Con FSR 2 no hace
	# falta ninguno (FSR 2 suaviza los bordes él mismo).
	vp.msaa_3d = Viewport.MSAA_DISABLED if fsr2 else [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][aa]
	if method != "gl_compatibility":
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if aa == 0 and not fsr2 \
			else Viewport.SCREEN_SPACE_AA_DISABLED
	# Sombras sin escalones: más resolución, bordes suaves y 4 cortes desde Media, con menos
	# distancia (lo lejano casi no se nota y así cada píxel de sombra cubre menos).
	RenderingServer.directional_shadow_atlas_set_size(SHADOW_ATLAS_BY_QUALITY[shadows], true)
	RenderingServer.directional_soft_shadow_filter_set_quality(SOFT_SHADOWS_BY_QUALITY[shadows])

	for node in get_tree().get_nodes_in_group("sun"):
		var sun := node as DirectionalLight3D
		if sun == null:
			continue
		sun.shadow_enabled = true
		# Cortes de la sombra del sol (G3): cada cosa que proyecta sombra se dibuja otra vez por cada corte en
		# el que cae. En Media, 2 cortes (el primero, de 9 m, deja nítido el puesto y la fila); desde Alta, 4.
		sun.directional_shadow_mode = SHADOW_MODE_BY_QUALITY[shadows]
		sun.directional_shadow_split_1 = 0.2 if shadows == Quality.MEDIUM else 0.1
		sun.directional_shadow_max_distance = SHADOW_DISTANCE_BY_QUALITY[shadows]
		sun.directional_shadow_blend_splits = shadows >= Quality.MEDIUM
		sun.shadow_blur = 1.0 if shadows >= Quality.MEDIUM else 0.0

	# Oclusión por nivel (baja, media o alta; la alta a resolución completa) y luz rebotada (normal a media
	# resolución, alta completa).
	RenderingServer.environment_set_ssao_quality(SSAO_QUALITY_BY_QUALITY[ao], ao < 3, 0.5, 2, 50.0, 300.0)
	RenderingServer.environment_set_ssil_quality(SSIL_QUALITY_BY_QUALITY[2 if bounce <= 1 else 3], bounce <= 1,
		0.5, 4, 50.0, 300.0)
	for node in get_tree().get_nodes_in_group("world_environment"):
		var world_env := node as WorldEnvironment
		if world_env == null or world_env.environment == null:
			continue
		# Oclusión ambiental: desde el nivel medio en todas; el bajo, en las zonas con ambiente nuevo (ZoneLook).
		var look := world_env.environment.has_meta(&"zone_look")
		world_env.environment.ssao_enabled = ao >= 2 or (look and ao >= 1)
		# Luz rebotada de pantalla (SSIL): cuesta más que la oclusión.
		world_env.environment.ssil_enabled = look and bounce >= 1
		world_env.environment.glow_enabled = gfx("gfx_glow") == 1
		world_env.environment.sdfgi_enabled = false
		# Fase 22 (P-61): el brillo de Opciones (las noches quedaban oscuras para quien ve poco). Las escenas ponen su
		# saturación y su contraste; el brillo es solo de esta opción.
		world_env.environment.adjustment_enabled = true
		world_env.environment.adjustment_brightness = float(get_value("brightness"))
	# Sondas de reflejo de los interiores (vidrio y acero de la pescadería).
	for node in get_tree().get_nodes_in_group("reflection_probe"):
		(node as ReflectionProbe).visible = reflections_on()
	# Neblina de distancia (G8): parte del ambiente de las zonas; se puede apagar en Personalizada.
	for node in get_tree().get_nodes_in_group("world_environment"):
		var we := node as WorldEnvironment
		if we and we.environment and we.environment.has_meta(&"zone_look"):
			we.environment.fog_enabled = fog_on()
	_apply_draw_distance()
	_apply_crowd()


## ¿Va la neblina de distancia? (G8)
func fog_on() -> bool:
	return gfx("gfx_fog") == 1


## Distancia de dibujo (G8): cada pieza con rango de visibilidad guarda el suyo la primera vez y se le aplica
## el multiplicador. Las sombras de la gente no (tienen su opción) ni lo que no tiene rango.
func _apply_draw_distance(root: Node = null) -> void:
	var scene := root if root else get_tree().current_scene
	if scene == null:
		return
	var mult := DRAW_DISTANCE_BY_LEVEL[gfx("gfx_draw_distance")]
	for node in scene.find_children("*", "GeometryInstance3D", true, false):
		var g := node as GeometryInstance3D
		if g.is_in_group(PERSON_SHADOW_GROUP):
			continue
		if not g.has_meta(&"vis_end_base"):
			if g.visibility_range_end <= 0.0:
				continue
			g.set_meta(&"vis_end_base", g.visibility_range_end)
		g.visibility_range_end = float(g.get_meta(&"vis_end_base")) * mult


## La distancia de dibujo y la gente decorativa sobre lo que un lugar arma después de aplicar la calidad (los
## vendedores de fondo, los kits con rango de visibilidad, los pájaros). WorkSite la llama al terminar de armarse
## (revisión de G3 a G8: elegidas antes de entrar, no se aplicaban hasta cambiar otra opción).
func apply_scene_parts(root: Node) -> void:
	_apply_draw_distance(root)
	_apply_crowd()


## Gente decorativa (G8): con "poca" se ve solo una parte de los vendedores de fondo (siempre los mismos).
func _apply_crowd() -> void:
	var people := get_tree().get_nodes_in_group(CROWD_GROUP)
	var few := gfx("gfx_crowd") == 0
	for i in people.size():
		var person := people[i] as Node3D
		if person:
			person.visible = not few or fmod(float(i) * CROWD_FEW_SHARE, 1.0) < CROWD_FEW_SHARE


## ¿Van los reflejos de los interiores? (G8)
func reflections_on() -> bool:
	return gfx("gfx_reflections") == 1


## Modo de escalado de la imagen 3D: nada al 100 %; si no, el elegido (FSR 2 solo en Forward+,
## FSR 1 también en Mobile; el renderizador "Compatibility" solo tiene el básico).
static func scaling_mode(render_scale: float, upscaler: int, method: String) -> Viewport.Scaling3DMode:
	if render_scale >= 0.999 or method == "gl_compatibility":
		return Viewport.SCALING_3D_MODE_BILINEAR
	if upscaler == Upscaler.FSR2 and method == "forward_plus":
		return Viewport.SCALING_3D_MODE_FSR2
	if upscaler >= Upscaler.FSR1:
		return Viewport.SCALING_3D_MODE_FSR
	return Viewport.SCALING_3D_MODE_BILINEAR


# --- Acciones de entrada ---------------------------------------------------

## Registra las acciones de control. Solo agrega eventos a acciones nuevas,
## así en el futuro se podrán reasignar teclas sin duplicados.
func ensure_input_actions() -> void:
	_action("move_forward", [_key(KEY_W), _key(KEY_UP), _axis(JOY_AXIS_LEFT_Y, -1.0)])
	_action("move_back", [_key(KEY_S), _key(KEY_DOWN), _axis(JOY_AXIS_LEFT_Y, 1.0)])
	_action("move_left", [_key(KEY_A), _key(KEY_LEFT), _axis(JOY_AXIS_LEFT_X, -1.0)])
	_action("move_right", [_key(KEY_D), _key(KEY_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0)])
	# Fase 22 (P-35): mirar con el teclado, para quien juega sin ratón ni mando (antes no se podía apuntar).
	_action("look_up", [_key(KEY_I), _axis(JOY_AXIS_RIGHT_Y, -1.0)])
	_action("look_down", [_key(KEY_K), _axis(JOY_AXIS_RIGHT_Y, 1.0)])
	_action("look_left", [_key(KEY_J), _axis(JOY_AXIS_RIGHT_X, -1.0)])
	_action("look_right", [_key(KEY_L), _axis(JOY_AXIS_RIGHT_X, 1.0)])
	_action("jump", [_key(KEY_SPACE), _joy(JOY_BUTTON_A)])
	_action("sprint", [_key(KEY_SHIFT), _joy(JOY_BUTTON_LEFT_STICK)])
	_action("interact", [_key(KEY_E), _mouse(MOUSE_BUTTON_LEFT), _joy(JOY_BUTTON_X)])
	_action("throw", [_mouse(MOUSE_BUTTON_RIGHT), _joy(JOY_BUTTON_RIGHT_SHOULDER)])
	_action("offer_extra", [_key(KEY_R), _joy(JOY_BUTTON_B)])
	_action("tablet", [_key(KEY_TAB), _joy(JOY_BUTTON_BACK)])
	_action("build_mode", [_key(KEY_B), _joy(JOY_BUTTON_DPAD_UP)])
	_action("build_rotate", [_key(KEY_R), _joy(JOY_BUTTON_Y)])
	_action("build_sell", [_key(KEY_X), _key(KEY_DELETE), _joy(JOY_BUTTON_X)])
	# Fase 12, Paso 7: deshacer en el modo construir (Z, también con Ctrl, o el gatillo izquierdo).
	_action("build_undo", [_key(KEY_Z), _axis(JOY_AXIS_TRIGGER_LEFT, 1.0)])
	_action("camera_left", [_key(KEY_Q), _joy(JOY_BUTTON_LEFT_SHOULDER)])
	_action("camera_right", [_key(KEY_E), _joy(JOY_BUTTON_RIGHT_SHOULDER)])
	# Modo construir con mando: A coloca, B cancela, cruceta elige mueble y categoría. Paso 7: también con
	# el teclado solo (sin ratón): Enter coloca, Retroceso cancela, coma y punto eligen mueble y Re Pág y
	# Av Pág la categoría.
	_action("build_place", [_joy(JOY_BUTTON_A), _key(KEY_ENTER), _key(KEY_KP_ENTER)])
	_action("build_cancel", [_joy(JOY_BUTTON_B), _key(KEY_BACKSPACE)])
	_action("build_prev_item", [_joy(JOY_BUTTON_DPAD_LEFT), _key(KEY_COMMA)])
	_action("build_next_item", [_joy(JOY_BUTTON_DPAD_RIGHT), _key(KEY_PERIOD)])
	_action("build_prev_category", [_joy(JOY_BUTTON_DPAD_UP), _key(KEY_PAGEUP)])
	_action("build_next_category", [_joy(JOY_BUTTON_DPAD_DOWN), _key(KEY_PAGEDOWN)])
	_action("toggle_camera", [_key(KEY_V), _joy(JOY_BUTTON_Y)])
	_action("pause", [_key(KEY_ESCAPE), _joy(JOY_BUTTON_START)])
	_action("toggle_help", [_key(KEY_F1), _joy(JOY_BUTTON_DPAD_DOWN)])
	_action("toggle_fps", [_key(KEY_F3)])
	_action("stress_test", [_key(KEY_F4)])
	_action("photo_mode", [_key(KEY_F10)])
	_action("screenshot", [_key(KEY_F12)])
	_action("bug_report", [_key(KEY_F8)])
	# Los menús de Godot no traen botones de mando para aceptar y volver: A acepta, B vuelve.
	_add_event_if_missing("ui_accept", _joy(JOY_BUTTON_A))
	_add_event_if_missing("ui_cancel", _joy(JOY_BUTTON_B))


func _add_event_if_missing(action: StringName, ev: InputEvent) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.5)
	for existing in InputMap.action_get_events(action):
		if existing.is_match(ev):
			return
	InputMap.action_add_event(action, ev)


# --- Reasignar teclas --------------------------------------------------------

## Convierte una tecla o botón del ratón en datos para guardar ({} si no sirve).
static func event_to_dict(ev: InputEvent) -> Dictionary:
	if ev is InputEventKey:
		var k := ev as InputEventKey
		var code := k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode
		return {"type": "key", "code": int(code)}
	if ev is InputEventMouseButton:
		return {"type": "mouse", "button": int((ev as InputEventMouseButton).button_index)}
	return {}


static func dict_to_event(data: Dictionary) -> InputEvent:
	match str(data.get("type", "")):
		"key":
			var ev := InputEventKey.new()
			ev.physical_keycode = int(data.get("code", 0)) as Key
			return ev
		"mouse":
			var ev := InputEventMouseButton.new()
			ev.button_index = int(data.get("button", 1)) as MouseButton
			return ev
	return null


## Todas las teclas y botones del ratón de una acción, por ejemplo "E / Clic izquierdo".
func get_bindings_text(action: String) -> String:
	var parts: PackedStringArray = []
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey or ev is InputEventMouseButton:
			parts.append(_event_text(ev))
	return " / ".join(parts) if not parts.is_empty() else "—"


## Con "mantener clic" apagado, los textos dicen "Haga clic" en vez de "Mantenga clic".
const HOLD_TEXT_REPLACEMENTS := [
	["{hold}", "{tap}"], ["{hold_lc}", "{tap_lc}"],
	["Mantenga clic", "Haga clic"], ["mantenga clic", "haga clic"],
	["Hold left click", "Left click"], ["Hold click", "Click"], ["hold click", "click"],
]


func adapt_hold_text(text: String) -> String:
	if get_value("hold_to_work"):
		return text
	for pair in HOLD_TEXT_REPLACEMENTS:
		text = text.replace(pair[0], pair[1])
	return text


func _event_text(ev: InputEvent) -> String:
	if ev is InputEventKey:
		var k := ev as InputEventKey
		var code := k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode
		# El nombre según la distribución del teclado del jugador (por ejemplo, la Ñ del teclado español).
		if k.physical_keycode != KEY_NONE and DisplayServer.get_name() != "headless":
			var label := DisplayServer.keyboard_get_label_from_physical(k.physical_keycode)
			if label != KEY_NONE:
				code = label
		var key_name := OS.get_keycode_string(code)
		# Algunas teclas tienen nombre en español (por ejemplo "Space" → "Espacio").
		var translation_key := "KEYNAME_" + key_name.to_upper().replace(" ", "_")
		var translated := tr(translation_key)
		return translated if translated != translation_key else key_name
	match (ev as InputEventMouseButton).button_index:
		MOUSE_BUTTON_LEFT:
			return tr("KEY_MOUSE_LEFT")
		MOUSE_BUTTON_RIGHT:
			return tr("KEY_MOUSE_RIGHT")
		MOUSE_BUTTON_MIDDLE:
			return tr("KEY_MOUSE_MIDDLE")
	return tr("KEY_MOUSE_OTHER") % int((ev as InputEventMouseButton).button_index)


## Texto de la tecla principal (teclado o ratón) de una acción, por ejemplo "E" o "Clic izquierdo".
func get_binding_text(action: String, allow_pad := true) -> String:
	if allow_pad and using_pad:
		var pad := get_pad_text(action)
		if pad != "":
			return pad
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey or ev is InputEventMouseButton:
			return _event_text(ev)
	return "—"


## Teclas fijas que no se pueden usar para otra acción (pausa, FPS, prueba de carga, foto, captura).
const RESERVED_ACTIONS: Array[String] = ["pause", "toggle_fps", "stress_test", "photo_mode", "screenshot", "bug_report"]


## Teclas fijas del modo construir (rotar, vender, girar la cámara) y las acciones reasignables
## que también funcionan ahí (salir y mover la cámara): no pueden compartir tecla.
const BUILD_FIXED_ACTIONS: Array[String] = ["build_rotate", "build_sell", "build_undo", "camera_left", "camera_right",
	"build_place", "build_cancel", "build_prev_item", "build_next_item", "build_prev_category", "build_next_category"]
const BUILD_MODE_ACTIONS: Array[String] = ["build_mode", "move_forward", "move_back", "move_left", "move_right"]


## Otra acción reasignable (o una tecla fija) que ya usa esa tecla, o "".
## Las teclas extra de fábrica de otra acción (por ejemplo, la flecha arriba de "avanzar")
## no cuentan: se le quitan a esa acción al reasignar.
func binding_conflict(action: String, ev: InputEvent) -> String:
	var wanted := event_to_dict(ev)
	for other in REBINDABLE_ACTIONS:
		if other != action and _primary_dict(other) == wanted:
			return other
	return fixed_key_owner(action, wanted)


## La acción de tecla fija (pausa, F3... y, para las acciones que también funcionan en el modo construir, las
## de ese modo) que ya usa esa tecla, o "". Esas no se pueden cambiar.
func fixed_key_owner(action: String, wanted: Dictionary) -> String:
	var fixed: Array = RESERVED_ACTIONS.duplicate()
	if BUILD_MODE_ACTIONS.has(action):
		fixed += BUILD_FIXED_ACTIONS
	for other in fixed:
		if not InputMap.has_action(other):
			continue
		for existing in InputMap.action_get_events(other):
			if event_to_dict(existing) == wanted:
				return other
	return ""


## La tecla principal (teclado o ratón) de una acción, como datos ({} si no tiene).
func _primary_dict(action: String) -> Dictionary:
	if not InputMap.has_action(action):
		return {}
	for existing in InputMap.action_get_events(action):
		if existing is InputEventKey or existing is InputEventMouseButton:
			return event_to_dict(existing)
	return {}


## Cambia la tecla o botón del ratón de una acción (el mando se mantiene). Devuelve false si no se pudo.
func rebind(action: String, ev: InputEvent) -> bool:
	if not REBINDABLE_ACTIONS.has(action) or event_to_dict(ev).is_empty() or binding_conflict(action, ev) != "":
		return false
	bindings[action] = event_to_dict(ev)
	_apply_bindings()
	_request_save()
	settings_changed.emit()
	return true


## Vuelve a las teclas de fábrica.
func reset_bindings() -> void:
	bindings.clear()
	for action in REBINDABLE_ACTIONS:
		if InputMap.has_action(action):
			InputMap.erase_action(action)
	ensure_input_actions()
	_request_save()
	settings_changed.emit()


## Arma las teclas siempre desde las de fábrica: primero cambia la tecla principal de cada
## acción reasignada y después le quita esas teclas a las demás. Así el resultado es el mismo
## durante la partida y al volver a abrir el juego, sin importar en qué orden se cambiaron.
func _apply_bindings() -> void:
	for action in REBINDABLE_ACTIONS:
		if InputMap.has_action(action):
			InputMap.erase_action(action)
	ensure_input_actions()
	for action: String in bindings:
		_replace_primary(action)
	for action: String in bindings:
		_take_from_others(action)


## Cambia la tecla principal (la de fábrica) de la acción. Las demás se mantienen (por
## ejemplo, "usar" sigue funcionando con el clic izquierdo aunque se cambie la E), igual que el mando.
func _replace_primary(action: String) -> void:
	var ev := dict_to_event(bindings[action])
	if ev == null or not InputMap.has_action(action):
		return
	var keep: Array[InputEvent] = []
	var replaced := false
	for existing in InputMap.action_get_events(action):
		if existing is InputEventKey or existing is InputEventMouseButton:
			InputMap.action_erase_event(action, existing)
			if not replaced:
				replaced = true
			elif event_to_dict(existing) != event_to_dict(ev):
				keep.append(existing)
	InputMap.action_add_event(action, ev)
	for k in keep:
		InputMap.action_add_event(action, k)


## Si la tecla de la acción era una tecla extra de otra acción, ahora es solo de esta.
func _take_from_others(action: String) -> void:
	var wanted := bindings[action] as Dictionary
	for other in REBINDABLE_ACTIONS:
		if other == action or not InputMap.has_action(other):
			continue
		for existing in InputMap.action_get_events(other):
			if (existing is InputEventKey or existing is InputEventMouseButton) and event_to_dict(existing) == wanted:
				InputMap.action_erase_event(other, existing)


## Cambia las marcas {acción} de un texto por su tecla actual, por ejemplo "{interact}: soltar" → "E: soltar"
## (con mando, "X: soltar"). También {hold} ("Mantenga clic" o "Mantenga X"), {tap} ("Haga clic" o
## "Pulse X"), {right_click} ("Clic derecho" o "RB") y sus versiones en minúscula (_lc).
## Los botones del mando que no son de una acción reasignable van con {pad_lb}, {pad_rb}, {pad_lt},
## {pad_rt}, {pad_back} y {pad_start}: siempre el nombre del botón ("RB", o "R1" en la Steam Deck).
## `force_keyboard`: siempre las teclas (por ejemplo, la página "Cómo jugar", que explica ambos).
func key_text(text: String, force_keyboard := false) -> String:
	if not "{" in text:
		return text
	var pad := using_pad and not force_keyboard
	for action in REBINDABLE_ACTIONS:
		var token := "{" + action + "}"
		if token in text:
			text = text.replace(token, get_binding_text(action, not force_keyboard))
	if "{" in text:
		var work := get_pad_text("interact") if pad else ""
		var right := get_pad_text("throw") if pad else ""
		var words := {
			"{hold}": tr("TOKEN_HOLD_PAD") % work if pad else tr("TOKEN_HOLD"),
			"{hold_lc}": tr("TOKEN_HOLD_PAD_LC") % work if pad else tr("TOKEN_HOLD_LC"),
			"{tap}": tr("TOKEN_TAP_PAD") % work if pad else tr("TOKEN_TAP"),
			"{tap_lc}": tr("TOKEN_TAP_PAD_LC") % work if pad else tr("TOKEN_TAP_LC"),
			"{right_click}": right if pad else _throw_text(false),
			"{right_click_lc}": right if pad else _throw_text(true),
		}
		for token: String in PAD_TOKENS:
			words[token] = pad_name(PAD_TOKENS[token])
		for token: String in words:
			text = text.replace(token, words[token])
	return text


## Textos que son teclas o botones de verdad, para dibujarlos como tecla en los avisos: texto →
## "key", "mouse_left" o "mouse_right". Incluye las teclas de todas las acciones (las del jugador si
## las cambió), los botones del mando y el "clic" de "Mantenga clic" o "Haga clic".
func key_names() -> Dictionary:
	var out := {}
	for action: String in REBINDABLE_ACTIONS + RESERVED_ACTIONS + BUILD_FIXED_ACTIONS:
		if not InputMap.has_action(action):
			continue
		for t: String in [get_binding_text(action, false), get_pad_text(action)]:
			if t != "" and t != "—":
				out[t] = "key"
	for t: String in [tr("KEY_MOUSE_LEFT"), tr("TOKEN_HOLD").get_slice(" ", tr("TOKEN_HOLD").get_slice_count(" ") - 1),
			tr("TOKEN_TAP").get_slice(" ", tr("TOKEN_TAP").get_slice_count(" ") - 1)]:
		out[t] = "mouse_left"
	for t: String in [tr("KEY_MOUSE_RIGHT"), tr("TOKEN_RIGHT_CLICK_LC")]:
		out[t] = "mouse_right"
	return out


## Tecla de "lanzar / no" para los textos: "Clic derecho" (o "clic derecho" en medio de
## una frase) si es la de fábrica, o la tecla que haya puesto el jugador.
func _throw_text(lowercase: bool) -> String:
	var text := get_binding_text("throw", false)
	if text == tr("KEY_MOUSE_RIGHT") and lowercase:
		return tr("TOKEN_RIGHT_CLICK_LC")
	return text


# --- Mando o teclado -------------------------------------------------------------

## Movimiento del ratón (en píxeles de la pantalla) que cambia las ayudas al teclado.
## Un roce del panel táctil de la Steam Deck no las cambia.
const MOUSE_SWITCH_PIXELS := 14.0

## Nombre de cada botón del mando (como en un mando de Xbox; en la Steam Deck, con sus nombres).
const PAD_BUTTON_KEYS := {
	JOY_BUTTON_A: "PAD_A", JOY_BUTTON_B: "PAD_B", JOY_BUTTON_X: "PAD_X", JOY_BUTTON_Y: "PAD_Y",
	JOY_BUTTON_LEFT_SHOULDER: "PAD_LB", JOY_BUTTON_RIGHT_SHOULDER: "PAD_RB",
	JOY_BUTTON_BACK: "PAD_BACK", JOY_BUTTON_START: "PAD_START",
	JOY_BUTTON_LEFT_STICK: "PAD_L3", JOY_BUTTON_RIGHT_STICK: "PAD_R3",
	JOY_BUTTON_DPAD_UP: "PAD_DPAD_UP", JOY_BUTTON_DPAD_DOWN: "PAD_DPAD_DOWN",
	JOY_BUTTON_DPAD_LEFT: "PAD_DPAD_LEFT", JOY_BUTTON_DPAD_RIGHT: "PAD_DPAD_RIGHT",
}


## En la Steam Deck los gatillos, los botones de arriba y los de en medio se llaman distinto que en un
## mando de Xbox (L1 y no LB, el botón ☰ y no Start). Steam pone SteamDeck=1 al abrir el juego ahí.
const DECK_BUTTON_KEYS := {
	"PAD_LB": "PAD_DECK_L1", "PAD_RB": "PAD_DECK_R1", "PAD_LT": "PAD_DECK_L2", "PAD_RT": "PAD_DECK_R2",
	"PAD_BACK": "PAD_DECK_VIEW", "PAD_START": "PAD_DECK_MENU",
}
var on_steam_deck := OS.get_environment("SteamDeck") == "1"
## Marcas de los textos de ayuda que nombran un botón del mando (ver key_text).
const PAD_TOKENS := {
	"{pad_lb}": "PAD_LB", "{pad_rb}": "PAD_RB", "{pad_lt}": "PAD_LT", "{pad_rt}": "PAD_RT",
	"{pad_back}": "PAD_BACK", "{pad_start}": "PAD_START",
}


## El nombre de un botón del mando (con el de la Steam Deck si el juego corre en ella).
func pad_name(key: String) -> String:
	return tr(DECK_BUTTON_KEYS.get(key, key) if on_steam_deck else key)


## El botón (o stick) del mando de una acción, por ejemplo "X" o "Stick izquierdo" ("" si no tiene).
func get_pad_text(action: String) -> String:
	if not InputMap.has_action(action):
		return ""
	for ev in InputMap.action_get_events(action):
		if ev is InputEventJoypadButton:
			var key: String = PAD_BUTTON_KEYS.get((ev as InputEventJoypadButton).button_index, "")
			if key != "":
				return pad_name(key)
	for ev in InputMap.action_get_events(action):
		if ev is InputEventJoypadMotion:
			var axis := (ev as InputEventJoypadMotion).axis
			if axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
				return tr("PAD_LEFT_STICK")
			if axis in [JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]:
				return tr("PAD_RIGHT_STICK")
			if axis == JOY_AXIS_TRIGGER_LEFT:
				return pad_name("PAD_LT")
			if axis == JOY_AXIS_TRIGGER_RIGHT:
				return pad_name("PAD_RT")
	return ""


## Cambia entre ayudas de mando y de teclado (avisa solo si cambió).
func set_using_pad(pad: bool) -> void:
	if pad == using_pad:
		return
	using_pad = pad
	input_device_changed.emit(pad)
	# Los textos que ya escuchan los cambios de opciones (ayuda, letreros) se actualizan también.
	settings_changed.emit()


## Lo último que se tocó decide las ayudas: un botón o stick del mando, o una tecla o el ratón.
func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.is_pressed():
		set_using_pad(true)
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.5:
		set_using_pad(true)
	elif (event is InputEventKey or (event is InputEventMouseButton and not on_steam_deck)) and event.is_pressed():
		# En la Steam Deck, un toque en la pantalla o un clic del panel táctil llegan como clic de ratón: solo una tecla
		# cambia las ayudas a teclado (jurado de accesibilidad de la Fase 21, A10).
		set_using_pad(false)
	elif event is InputEventMouseMotion and (event as InputEventMouseMotion).screen_relative.length() > MOUSE_SWITCH_PIXELS \
			and not on_steam_deck:
		# Fase 21 (P-55): en la Steam Deck el panel táctil mueve el ratón: solo una tecla o un clic cambian las ayudas a
		# teclado (antes, rozar el panel las cambiaba).
		set_using_pad(false)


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
