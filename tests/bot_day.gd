extends Node
## Herramienta de balance: un "jugador robot" juega días completos en la calle.
## Compra, pone precios de referencia, prepara y entrega pedidos, con un retraso
## por pedido que imita a un jugador humano.
## Uso (rápido, sin ventana):
##   godot --headless --fixed-fps 60 --path . res://tests/bot_day.tscn -- <días> <segundos_por_pedido>

var days := 2
## Segundos que tarda el robot en mover cada pescado (caminar, mirar, etc.).
var handling_seconds := 4.0
var street: Node3D
var cart: FishCart
var board: CuttingBoard
var spawner: CustomerSpawner
var player: Player
var _busy := 0.0
var _results: Array = []


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		days = int(args[0])
	if args.size() > 1:
		handling_seconds = float(args[1])
	street = load("res://world/test_street.tscn").instantiate()
	add_child(street)
	cart = street.get_node("Cart")
	board = street.get_node("Cart/CuttingBoard")
	spawner = street.get_node("CustomerSpawner")
	player = street.get_node("Player")
	GameState.day_ended.connect(_on_day_ended)


func _on_day_ended(summary: Dictionary) -> void:
	_results.append(summary)
	print("Día %d: ventas %s, gastos %s, ganancia %s, atendidos %d, perdidos %d, caro %d, dañado %d, reputación %.2f, dinero %s" % [
		summary.day, GameState.format_money(summary.income), GameState.format_money(summary.expenses),
		GameState.format_money(summary.profit), summary.served, summary.lost, summary.too_expensive,
		summary.bad_fish, summary.reputation, GameState.format_money(summary.money)])
	if _results.size() >= days:
		get_tree().quit()
		return
	street.menus["summary"].close()
	street.start_next_day()


func _process(delta: float) -> void:
	if not GameState.day_running or get_tree().paused:
		return
	_busy -= delta
	if _busy > 0.0:
		return
	_restock()
	if board.fish and board.needs_work():
		board.work(delta)
		return
	var order := spawner.get_front_order()
	if board.fish and order and board.fish.is_ready_for(order):
		board.interact(player)
		player.interactor.give_to(spawner.queue[0])
		_busy = handling_seconds
		return
	if board.fish and (order == null or not board.fish.is_compatible_with(order)):
		board.secondary_interact(player)
		player.interactor.give_to(cart)
		_busy = handling_seconds * 0.5
		return
	if board.fish == null and order:
		for fish in cart.get_fish():
			if fish.is_compatible_with(order):
				player.interactor.grab(fish)
				player.interactor.give_to(board)
				_busy = handling_seconds
				return


## Compra cuando queda poco pescado, según la demanda del barrio.
func _restock() -> void:
	if cart.ice_level < 30.0:
		cart.buy_ice()
	if cart.get_fish().size() > 3 or GameState.get_hour() > 12.5:
		return
	var weights := GameState.species.map(func(s: FishSpecies) -> float: return s.demand_weight)
	for i in cart.free_slots():
		var s: FishSpecies = GameState.species[Economy.weighted_index(weights)]
		if cart.buy_fish(s) != FishCart.BuyResult.OK:
			break
	_busy = handling_seconds * 3.0  # ir y volver del mayorista
