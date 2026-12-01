extends Node
## Herramienta: toma capturas de la calle y de los menús para revisar cómo se ven.
## Uso (necesita pantalla o Xvfb):
##   godot --path . res://tests/capture_screenshots.tscn -- <carpeta_salida>

const VIEWS := [
	# [nombre, posición, giro Y (grados), inclinación cabeza, tercera persona]
	["carretilla_1p", Vector3(0, 0.2, 3.3), 180.0, -28.0, false],
	["carretilla_3p", Vector3(-0.5, 0.2, 2.6), 160.0, -15.0, true],
	["clientes", Vector3(-4, 0.2, 2.6), -125.0, -8.0, false],
	["mayorista", Vector3(-12, 0.2, 4.0), 0.0, 5.0, false],
	["calle", Vector3(-30, 0.2, 0), -90.0, 0.0, false],
]

var _out_dir := ""


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_out_dir = args[0] if args.size() > 0 else OS.get_user_data_dir()
	var street: Node3D = load("res://world/test_street.tscn").instantiate()
	add_child(street)
	var player: Player = street.get_node("Player")
	var cart: FishCart = street.get_node("Cart")
	var board: CuttingBoard = street.get_node("Cart/CuttingBoard")
	var spawner: CustomerSpawner = street.get_node("CustomerSpawner")
	spawner.auto_spawn = false
	for s in GameState.species:
		for i in 2:
			cart.buy_fish(s)
	cart.buy_ice()
	for i in 3:
		var c := spawner.spawn_passerby(true)
		c.position = Vector3(i * 1.1, 0.15, 6.4)
		spawner.add_to_queue(c, FishOrder.new(GameState.species[i].id, i + 1 as FishOrder.Prep))
		c.max_price_per_kg = 100.0
	var fish: FishItem = cart.get_fish()[0]
	player.interactor.grab(fish)
	player.interactor.give_to(board)
	board.work(GameState.balance.time_scale * 0.6)
	for i in 30:
		await get_tree().process_frame
	for view in VIEWS:
		player.global_position = view[1]
		player.rotation = Vector3(0, deg_to_rad(view[2]), 0)
		player.head.rotation = Vector3(deg_to_rad(view[3]), 0, 0)
		player.set_third_person(view[4])
		for i in 20:
			await get_tree().process_frame
		_save(view[0])
	for menu_name in ["wholesale", "prices"]:
		street.open_menu(menu_name)
		for i in 10:
			await get_tree().process_frame
		_save("menu_" + menu_name)
		street.menus[menu_name].close()
	GameState.advance_minutes(24 * 60)
	for i in 10:
		await get_tree().process_frame
	_save("resumen")
	get_tree().quit()


func _save(shot_name: String) -> void:
	var path := _out_dir.path_join("%s.png" % shot_name)
	get_viewport().get_texture().get_image().save_png(path)
	print("Captura: ", path)
