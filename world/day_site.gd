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
	menus = {"summary": summary, "tools": ToolShopMenu.new(), "map": CityMapMenu.new()}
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
	_on_day_started()
	player.global_position = player_spawn
	player.rotation = Vector3(0, deg_to_rad(player_spawn_yaw_degrees), 0)
	player.velocity = Vector3.ZERO
	var lines: PackedStringArray = [tr("HUD_DAY_START") % [GameState.day, GameState.get_weekday_name(),
		GameState.get_weather_name(), GameState.get_location_name()]]
	if not GameState.is_renovating():
		lines.append_array(GameState.get_news_texts())
	if GameState.quick_test:
		lines.append(tr("QUICK_TEST_NOTE"))
	lines.append_array(GameState.overnight_notes)
	GameState.overnight_notes.clear()
	var season := GameState.active_season()
	if season:
		lines.append(tr("SEASON_TODAY") % [tr(season.name_key), tr(season.description_key)])
	hud.show_toast("\n".join(lines), 5.0)
	Audio.set_location_mood()
	ScreenFade.fade_in()


func _on_day_ended(summary: Dictionary) -> void:
	_collect_day_end(summary)
	menus["summary"].show_summary(summary)


## Pasa al día siguiente con lo elegido en el resumen (zona o "local:<id>").
## Cambia de escena si hoy toca otra ubicación.
func start_next_day(next_choice := "") -> void:
	GameState.advance_day(next_choice)
	if autosave and not GameState.quick_test and not SaveGame.save():
		# La partida de ayer sigue guardada; se le avisa al jugador y se intenta otra vez esta noche.
		GameState.overnight_notes.append(tr("SAVE_FAILED"))
	if not is_current_location() and change_scene_on_zone_change:
		get_tree().change_scene_to_file(GameState.get_location_scene_path())
		return
	_begin_day()


func _process(delta: float) -> void:
	_objective_timer -= delta
	if _objective_timer <= 0.0:
		_objective_timer = 0.3
		hud.set_objective(get_objective_text())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("tablet") and not get_tree().paused:
		open_menu("map")
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not get_tree().paused:
		# Si la ventana perdió el ratón (Alt+Tab), un clic lo vuelve a capturar.
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
