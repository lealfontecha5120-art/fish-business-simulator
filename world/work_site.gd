class_name WorkSite
extends Node3D
## Escena de una zona de venta (barrio, plaza...). Coordina la jornada: jugador,
## carretilla, clientes, eventos, clima, menús (mayorista, precios, resumen) y pistas.

## Zona de esta escena (id de data/zones/*.tres).
@export var zone_id := "barrio"
@export var player_spawn := Vector3(0, 0.2, 2.8)
@export var player_spawn_yaw_degrees := 180.0
## Si es false, al cambiar de zona no se cambia de escena (lo usan las pruebas).
@export var change_scene_on_zone_change := true
## Si es true, se guarda la partida cada noche (las pruebas lo apagan).
@export var autosave := true

@onready var player: Player = $Player
@onready var hud: CanvasLayer = $HUD
@onready var cart: FishCart = $Cart
@onready var board: CuttingBoard = $Cart/CuttingBoard
@onready var spawner: CustomerSpawner = $CustomerSpawner
@onready var events: EventDirector = $EventDirector
@onready var day_cycle: DayCycle = $DayCycle
@onready var stress_test: StressTest = get_node_or_null("StressTest")

var menus := {}
var _objective_timer := 0.0


func _ready() -> void:
	add_to_group("menu_host")
	_build_menus()
	GameState.day_ended.connect(_on_day_ended)
	if not GameState.game_active:
		GameState.new_game()
	if GameState.zone_id != zone_id:
		# Escena abierta directamente (F6 o pruebas): se trabaja en esta zona.
		if not GameState.unlocked_zones.has(zone_id):
			GameState.unlocked_zones.append(zone_id)
		GameState.zone_id = zone_id
	Settings.apply_world_quality()
	hud.bind_player(player)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_begin_day()


func _exit_tree() -> void:
	GameState.day_running = false


func _build_menus() -> void:
	# Van en una capa propia, agregada al final para recibir Esc antes que la pausa.
	var layer := CanvasLayer.new()
	layer.layer = 8
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	var wholesale := WholesaleMenu.new()
	wholesale.cart = cart
	var prices := PriceMenu.new()
	var summary := DaySummary.new()
	summary.next_day_requested.connect(start_next_day)
	var tools := ToolShopMenu.new()
	menus = {"wholesale": wholesale, "prices": prices, "summary": summary, "tools": tools}
	for m: GameMenu in menus.values():
		layer.add_child(m)


func open_menu(menu_name: String) -> void:
	if menus.has(menu_name):
		menus[menu_name].open()


func is_any_menu_open() -> bool:
	for m: GameMenu in menus.values():
		if m.visible:
			return true
	return false


# --- Jornada -------------------------------------------------------------

func _begin_day() -> void:
	spawner.clear_all()
	events.clear_all()
	var leftover := board.take_fish()
	if leftover:
		leftover.queue_free()
	cart.import_state(GameState.cart_state)
	cart.refresh_vehicle()
	GameState.start_day()
	day_cycle.apply_weather()
	player.global_position = player_spawn
	player.rotation = Vector3(0, deg_to_rad(player_spawn_yaw_degrees), 0)
	player.velocity = Vector3.ZERO
	var lines: PackedStringArray = [tr("HUD_DAY_START") % [GameState.day, GameState.get_weekday_name(),
		GameState.get_weather_name(), tr(GameState.get_zone().name_key)]]
	lines.append_array(GameState.get_news_texts())
	hud.show_toast("\n".join(lines), 5.0)


func _on_day_ended(summary: Dictionary) -> void:
	# Lo que quedó en la mano o en la tabla vuelve a la carretilla si cabe.
	var held := player.interactor.held_item
	if held:
		player.interactor.drop()
		if held is FishItem and not cart.store_fish(held):
			held.queue_free()
	var on_board := board.take_fish()
	if on_board and not cart.store_fish(on_board):
		on_board.queue_free()
	GameState.cart_state = cart.export_state()
	summary["leftover"] = cart.get_fish().size()
	menus["summary"].show_summary(summary)


## Pasa al día siguiente en la zona elegida (cambia de escena si es otra zona).
func start_next_day(next_zone_id := "") -> void:
	GameState.advance_day(next_zone_id)
	if autosave:
		SaveGame.save()
	if GameState.zone_id != zone_id and change_scene_on_zone_change:
		get_tree().change_scene_to_file(GameState.get_zone().scene_path)
		return
	_begin_day()


# --- Pistas -------------------------------------------------------------

func _process(delta: float) -> void:
	_objective_timer -= delta
	if _objective_timer <= 0.0:
		_objective_timer = 0.3
		hud.set_objective(get_objective_text())


## Pista de qué hacer ahora (tutorial suave).
func get_objective_text() -> String:
	for npc in events.npcs:
		if npc is Thief and (npc as Thief).stolen:
			return tr("GOAL_CATCH_THIEF")
	if spawner.get_haggling_customer():
		return tr("GOAL_HAGGLE")
	var held := player.interactor.held_item
	var order := spawner.get_front_order()
	if board.fish:
		if board.needs_work():
			return tr("GOAL_WORK")
		if order and board.fish.is_ready_for(order):
			return tr("GOAL_TAKE_READY")
	if held is FishItem:
		var fish := held as FishItem
		if fish.get_quality() == Economy.Quality.BAD:
			return tr("GOAL_TRASH")
		if order and fish.is_ready_for(order):
			return tr("GOAL_DELIVER")
	if cart.get_fish().is_empty() and board.fish == null and not held is FishItem:
		return tr("GOAL_BUY")
	if not GameState.prices_reviewed:
		return tr("GOAL_PRICES")
	for fish in cart.get_fish():
		if fish.get_quality() == Economy.Quality.BAD:
			return tr("GOAL_TRASH")
	if cart.ice_level <= 0.0 and not cart.get_fish().is_empty():
		return tr("GOAL_ICE")
	if order:
		return tr("GOAL_PUT_ON_BOARD") % order.get_text(self)
	return tr("GOAL_WAIT")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("stress_test") and stress_test:
		toggle_stress_test()
	elif event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not get_tree().paused:
		# Si la ventana perdió el ratón (Alt+Tab), un clic lo vuelve a capturar.
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Para las pruebas: ¿hay neblina (lluvia)?
func world_environment_fog() -> bool:
	var env := ($WorldEnvironment as WorldEnvironment).environment
	return env.fog_enabled


func toggle_stress_test() -> void:
	stress_test.toggle()
	if stress_test.active:
		hud.show_toast(tr("HUD_STRESS_ON") % stress_test.count, 3.0)
	else:
		hud.show_toast(tr("HUD_STRESS_OFF"), 2.0)
