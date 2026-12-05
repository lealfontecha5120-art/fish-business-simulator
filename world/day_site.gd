class_name DaySite
extends Node3D
## Base de las escenas donde transcurre un día de juego: zonas de venta (WorkSite) y
## locales en renovación (RenovationSite). Maneja el jugador, el HUD, los menús comunes
## (resumen del día y ferretería), el inicio y fin del día, el guardado y el cambio de escena.

@export var player_spawn := Vector3(0, 0.2, 2.8)
@export var player_spawn_yaw_degrees := 180.0
## Si es false, al cambiar de ubicación no se cambia de escena (lo usan las pruebas).
@export var change_scene_on_zone_change := true
## Si es true, se guarda la partida cada noche (las pruebas lo apagan).
@export var autosave := true

@onready var player: Player = $Player
@onready var hud: CanvasLayer = $HUD

var menus := {}
var _objective_timer := 0.0


func _ready() -> void:
	add_to_group(&"day_site")
	add_to_group("menu_host")
	# Letreros, indicaciones y globos con los tamaños de texto 3D (docs/ESTILO.md 4.3).
	ArtText.apply_tree(self)
	_build_menus()
	GameState.day_ended.connect(_on_day_ended)
	if not GameState.game_active:
		GameState.new_game()
		_start_quick_test_if_editor()
	_claim_location()
	Settings.apply_world_quality()
	hud.bind_player(player)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_begin_day()


## Escena abierta con F6 desde el editor (no desde el menú): prueba rápida con dinero
## de prueba y sin guardar. Nunca pasa en el juego exportado ni en las pruebas automáticas.
func _start_quick_test_if_editor() -> void:
	if DisplayServer.get_name() == "headless" or not OS.has_feature("editor"):
		return
	GameState.quick_test = true
	GameState.money = GameState.balance.quick_test_money
	GameState.reputation = GameState.balance.quick_test_reputation


func _exit_tree() -> void:
	GameState.day_running = false


# --- Para las subclases -----------------------------------------------

## Le dice a GameState que hoy se está en esta escena (si se abrió directamente).
func _claim_location() -> void:
	pass


## ¿Esta escena es la ubicación de hoy según GameState?
func is_current_location() -> bool:
	return true


## Menús propios de la escena (además del resumen y la ferretería).
func _create_menus() -> Dictionary:
	return {}


## Antes de empezar el día (cargar carretilla, limpiar clientes...).
func _prepare_day() -> void:
	pass


## Después de empezar el día (clima, avisos...).
func _on_day_started() -> void:
	pass


## Después del aviso de la mañana: los avisos propios del lugar (la finca: la bienvenida, el pedido y la inspección).
## Van aquí porque el aviso de la mañana borra los de ayer (revisión ronda 1 de la Fase 15: también borraba esos).
func _after_morning_toast() -> void:
	pass


## Al terminar el día, antes de mostrar el resumen (guardar estado, agregar datos al resumen).
func _collect_day_end(_summary: Dictionary) -> void:
	pass


## Pista de qué hacer ahora.
func get_objective_text() -> String:
	return ""


# --- Menús -------------------------------------------------------------

func _build_menus() -> void:
	# Van en una capa propia, agregada al final para recibir Esc antes que la pausa.
	var layer := CanvasLayer.new()
	layer.layer = 8
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	var summary := DaySummary.new()
	summary.next_day_requested.connect(start_next_day)
	summary.retry_save = _save_finished_day
	# La finca en Noruega (Fase 13): se ofrece desde el resumen de la noche; al comprarla se guarda enseguida.
	var finca := FincaOfferMenu.new()
	finca.save_now = func() -> void: summary.day_saved = _save_finished_day()
	menus = {"summary": summary, "tools": ToolShopMenu.new(), "map": CityMapMenu.new(), "finca": finca}
	menus.merge(_create_menus())
	for m: GameMenu in menus.values():
		layer.add_child(m)


func open_menu(menu_name: String) -> void:
	if menus.has(menu_name):
		menus[menu_name].open()


## Se llama al contratar o despedir empleados (solo los locales tienen empleados).
func refresh_staff() -> void:
	pass


func open_property_menu(local_id: String) -> void:
	if menus.has("property"):
		(menus["property"] as PropertyMenu).open_for(local_id)


func is_any_menu_open() -> bool:
	for m: GameMenu in menus.values():
		if m.visible:
			return true
	return false


# --- Jornada -------------------------------------------------------------

func _begin_day() -> void:
	_prepare_day()
	GameState.start_day()
	_reset_lost()
	_on_day_started()
	player.global_position = player_spawn
	player.rotation = Vector3(0, deg_to_rad(player_spawn_yaw_degrees), 0)
	player.velocity = Vector3.ZERO
	var lines: PackedStringArray = [tr("HUD_DAY_START") % [GameState.day, GameState.get_weekday_name(),
		GameState.get_weather_name(), GameState.get_location_name()]]
	if not GameState.is_renovating():
		lines.append_array(GameState.get_news_texts())
	if GameState.moderator:
		lines.append(tr("MOD_DAY_NOTE"))
	elif GameState.quick_test:
		lines.append(tr("QUICK_TEST_NOTE"))
	lines.append_array(GameState.overnight_notes)
	GameState.overnight_notes.clear()
	var keys_note := Settings.dropped_keys_note()
	if keys_note != "":
		lines.append(keys_note)
		Settings.dropped_keys.clear()
	var season := GameState.active_season()
	# En la finca, active_season da las temporadas de la planta (Fase 15, D-298; las de la calle no se anuncian ahí).
	if season:
		lines.append(tr("SEASON_TODAY") % [tr(season.name_key), tr(season.description_key)])
	if GameState.is_demo_over():
		lines.append(tr("DEMO_LAST_DAY"))
	# Los avisos de ayer ya no sirven: el aviso de la mañana sale primero.
	hud.clear_toasts()
	hud.show_toast("\n".join(lines), 5.0)
	_after_morning_toast()
	Audio.set_location_mood()
	ScreenFade.fade_in()


func _on_day_ended(summary: Dictionary) -> void:
	_collect_day_end(summary)
	menus["summary"].day_saved = _save_finished_day()
	menus["summary"].show_summary(summary)


## Fase 12, Paso 7: el día se guarda apenas termina (antes solo al pasar al día siguiente desde el resumen:
## si el juego se cerraba en el resumen, se perdía el día). Esa partida lleva la marca day_finished: al
## abrirla se sigue en el día siguiente, en el mismo lugar. El último día de la demo también se guarda así:
## con el juego completo se sigue en el día 8 (la demo no abre esa partida; revisión del Paso 10).
## Devuelve false solo si se intentó guardar y no se pudo.
func _save_finished_day() -> bool:
	if not autosave or GameState.quick_test:
		return true
	GameState.day_finished = true
	var ok := SaveGame.save()
	GameState.day_finished = false
	if not ok:
		# La partida de ayer sigue guardada; al pasar al día siguiente se intenta otra vez (y, si vuelve a
		# fallar, se le avisa al jugador en la mañana).
		push_warning("No se pudo guardar al terminar el día %d" % GameState.day)
	return ok


## Pasa al día siguiente con lo elegido en el resumen (zona o "local:<id>").
## Cambia de escena si hoy toca otra ubicación.
func start_next_day(next_choice := "") -> void:
	GameState.advance_day(next_choice)
	if autosave and not GameState.quick_test and not SaveGame.save():
		# La partida de ayer sigue guardada; se le avisa al jugador y se intenta otra vez esta noche.
		GameState.overnight_notes.append(tr("SAVE_FAILED"))
	if not is_current_location() and change_scene_on_zone_change:
		LoadingScreen.change_scene(get_tree(), GameState.get_location_scene_path())
		return
	_begin_day()


func _process(delta: float) -> void:
	_objective_timer -= delta
	if _objective_timer <= 0.0:
		_objective_timer = 0.3
		_on_objective_tick()


## Lo que hay que usar para cumplir el objetivo, o null (la flecha dorada lo señala si el jugador se
## pierde). Cada lugar dice el suyo.
func get_objective_target() -> Node3D:
	return null


## Segundos con el mismo objetivo sin cumplirlo; desde LOST_SECONDS (el día 1, LOST_SECONDS_DAY1) la
## flecha dorada señala qué usar, si el jugador está lejos de eso (Fase 12, Paso 2).
const LOST_SECONDS := 25.0
const LOST_SECONDS_DAY1 := 8.0
## A esta distancia o menos del objetivo, la flecha no hace falta.
const ARRIVED_DISTANCE := 3.0
## La flecha sale como mucho estos segundos seguidos. Sobre una misma cosa sale cada vez después de
## esperar más (el triple, el quíntuple) y como mucho ARROW_TIMES veces al día: quien decide no hacer
## algo (por ejemplo, no comprar hielo) no tiene la flecha encima todo el día. Se cuenta por cosa y no
## por objetivo (revisión 2: cada cliente cambiaba el objetivo y la cuenta volvía a cero).
const ARROW_SECONDS := 12.0
const ARROW_TIMES := 3
var _lost_seconds := 0.0
var _last_objective := ""
## Veces que la flecha salió hoy sobre cada cosa (id del nodo → veces).
var _arrow_times := {}
## Segundos que lleva vista la flecha esta vez (no cuenta el modo foto, donde no se ve).
var _arrow_seconds := 0.0
var guide_arrow: GuideArrow


func _on_objective_tick() -> void:
	var text := get_objective_text()
	hud.set_objective(text)
	SessionLog.objective(text)
	if text != _last_objective:
		_lost_seconds = 0.0
	else:
		_lost_seconds += 0.3
	_last_objective = text
	if guide_arrow == null:
		guide_arrow = GuideArrow.new()
		add_child(guide_arrow)
	var target := get_objective_target() if GameState.day_running else null
	if target and not is_instance_valid(target):
		target = null
	var times := arrow_times_for(target)
	var wait := (LOST_SECONDS_DAY1 if GameState.day <= 1 else LOST_SECONDS) * (1 + 2 * times)
	var far := target != null and player and player.global_position.distance_to(target.global_position) > ARRIVED_DISTANCE
	var show := far and times < ARROW_TIMES and _lost_seconds >= wait and _arrow_seconds < ARROW_SECONDS
	# Fase 25 (P-80): donde el lugar lo pide (la finca hasta la primera caja), la flecha señala ya lo que hay que
	# usar, sin esperar a que el jugador parezca perdido.
	if guide_without_waiting():
		show = far
	var shown_on := guide_arrow.get_target()
	if shown_on and (not show or shown_on != target):
		# Se fue (llegó, pasó el rato o cambió el objetivo): la próxima vez sobre esa cosa espera más.
		if is_instance_valid(shown_on):
			_arrow_times[shown_on.get_instance_id()] = arrow_times_for(shown_on) + 1
		_lost_seconds = 0.0
		_arrow_seconds = 0.0
		show = false
	guide_arrow.point_at(target if show else null)
	if show and shown_on == null:
		SessionLog.arrow(target)
	if guide_arrow.visible:
		_arrow_seconds += 0.3


## Si la flecha dorada señala el objetivo enseguida, sin esperar (lo cambia cada lugar).
func guide_without_waiting() -> bool:
	return false


func arrow_times_for(target: Node3D) -> int:
	return int(_arrow_times.get(target.get_instance_id(), 0)) if target else 0


## Al empezar cada día la flecha vuelve a contar desde cero.
func _reset_lost() -> void:
	_lost_seconds = 0.0
	_arrow_times.clear()
	_arrow_seconds = 0.0
	_last_objective = ""
	if guide_arrow:
		guide_arrow.point_at(null)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("tablet") and not get_tree().paused:
		open_menu("map")
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not get_tree().paused:
		# Si la ventana perdió el ratón (Alt+Tab), un clic lo vuelve a capturar.
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
