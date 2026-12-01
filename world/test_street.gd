extends Node3D
## Calle del barrio (greybox). Coordina el día de trabajo:
## jugador, carretilla, clientes, menús (mayorista, precios, resumen) y objetivos.

const PLAYER_SPAWN := Vector3(0, 0.2, 2.8)

@onready var player: Player = $Player
@onready var hud: CanvasLayer = $HUD
@onready var stress_test: StressTest = $StressTest
@onready var cart: FishCart = $Cart
@onready var board: CuttingBoard = $Cart/CuttingBoard
@onready var spawner: CustomerSpawner = $CustomerSpawner

var menus := {}
var _objective_timer := 0.0


func _ready() -> void:
	add_to_group("menu_host")
	_build_menus()
	GameState.day_ended.connect(_on_day_ended)
	GameState.new_game()
	Settings.apply_world_quality()
	hud.bind_player(player)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.show_toast(tr("HUD_WELCOME"), 5.0)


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
	menus = {"wholesale": wholesale, "prices": prices, "summary": summary}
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


func _on_day_ended(summary: Dictionary) -> void:
	if player.interactor.held_item:
		player.interactor.drop()
	summary["leftover"] = cart.get_fish().size()
	menus["summary"].show_summary(summary)


func start_next_day() -> void:
	cart.apply_overnight()
	spawner.clear_all()
	GameState.next_day()
	_check_rescue_loan()
	player.global_position = PLAYER_SPAWN
	player.velocity = Vector3.ZERO
	hud.show_toast(tr("HUD_NEW_DAY") % GameState.day, 3.0)


## Si el jugador quedó sin dinero ni pescado, un vecino le presta para no quedar atascado.
func _check_rescue_loan() -> void:
	var cheapest := INF
	for s in GameState.species:
		cheapest = minf(cheapest, GameState.get_wholesale_price(s.id) * s.max_weight_kg)
	if cart.get_fish().is_empty() and not GameState.can_afford(cheapest):
		GameState.earn(GameState.balance.rescue_loan, "loan")
		GameState.report(tr("HUD_RESCUE_LOAN") % GameState.format_money(GameState.balance.rescue_loan))


func _process(delta: float) -> void:
	_objective_timer -= delta
	if _objective_timer <= 0.0:
		_objective_timer = 0.3
		hud.set_objective(get_objective_text())


## Pista de qué hacer ahora (tutorial suave para la prueba de diversión).
func get_objective_text() -> String:
	var held := player.interactor.held_item
	var order := spawner.get_front_order()
	if board.fish:
		if board.needs_work():
			return tr("GOAL_WORK")
		if order and board.fish.is_ready_for(order):
			return tr("GOAL_TAKE_READY")
	if held is FishItem and order and (held as FishItem).is_ready_for(order):
		return tr("GOAL_DELIVER")
	if cart.get_fish().is_empty() and board.fish == null and not held is FishItem:
		return tr("GOAL_BUY")
	if not GameState.prices_reviewed:
		return tr("GOAL_PRICES")
	if cart.ice_level <= 0.0 and not cart.get_fish().is_empty():
		return tr("GOAL_ICE")
	if order:
		return tr("GOAL_PUT_ON_BOARD") % order.get_text(self)
	return tr("GOAL_WAIT")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("stress_test"):
		toggle_stress_test()
	elif event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not get_tree().paused:
		# Si la ventana perdió el ratón (Alt+Tab), un clic lo vuelve a capturar.
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func toggle_stress_test() -> void:
	stress_test.toggle()
	if stress_test.active:
		hud.show_toast(tr("HUD_STRESS_ON") % stress_test.count, 3.0)
	else:
		hud.show_toast(tr("HUD_STRESS_OFF"), 2.0)
