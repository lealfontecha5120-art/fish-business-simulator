extends Node
## Herramienta: toma capturas de una zona y de sus menús para revisar cómo se ven.
## Uso (necesita pantalla o Xvfb):
##   godot --path . res://tests/capture_screenshots.tscn -- <carpeta_salida> [barrio|plaza|giron|floridablanca|noruega] [soleado|nublado|lluvia]

const VIEWS := [
	# [nombre, posición, giro Y (grados), inclinación cabeza, tercera persona]
	["carretilla", Vector3(0, 0.2, 3.3), 180.0, -22.0, false],
	["carretilla_3p", Vector3(-0.5, 0.2, 2.6), 160.0, -12.0, true],
	["clientes", Vector3(-4, 0.2, 2.6), -125.0, -6.0, false],
	["mayorista", Vector3(-12, 0.2, 3.5), 0.0, 0.0, false],
	["vista_larga", Vector3(-30, 0.2, 2.5), -90.0, 0.0, false],
	["local_en_venta", Vector3(-24, 0.2, -2.6), 0.0, 6.0, false],
]

var _out_dir := ""
var _zone := "barrio"


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out_dir = args[0] if args.size() > 0 else OS.get_user_data_dir()
	_zone = args[1] if args.size() > 1 else "barrio"
	var weather: int = {"soleado": 0, "nublado": 1, "lluvia": 2}.get(args[2] if args.size() > 2 else "soleado", 0)
	GameState.game_active = false
	GameState.new_game()
	GameState.weather = weather
	GameState.zone_id = _zone
	GameState.unlocked_zones = ["barrio", "plaza", _zone] as Array[String]
	var site: WorkSite = load(GameState.get_zone(_zone).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	add_child(site)
	var player := site.player
	var cart := site.cart
	var spawner := site.spawner
	spawner.auto_spawn = false
	GameState.money = 200.0
	GameState.time_minutes = 9.5 * 60
	var zone_species := GameState.get_zone_species()
	for s in zone_species:
		for i in 2:
			cart.buy_fish(s)
	cart.buy_ice()
	var types := ["habitual", "restaurantero", "turista"]
	for i in 3:
		var c := spawner.spawn_passerby(true, types[i])
		c.position = Vector3(i * 1.5, spawner.walk_y, spawner.sidewalk_z)
		spawner.add_to_queue(c, FishOrder.new(zone_species[i % zone_species.size()].id, i + 1 as FishOrder.Prep), 2 if i == 1 else 1)
		c.max_price_per_kg = 100.0
	var haggler := spawner.spawn_passerby(true, "regateador")
	haggler.position = Vector3(4.5, spawner.walk_y, spawner.sidewalk_z)
	spawner.add_to_queue(haggler, FishOrder.new(zone_species[0].id, FishOrder.Prep.WHOLE))
	haggler.max_price_per_kg = 100.0
	var hf := FishItem.create(zone_species[0], zone_species[0].average_weight(), 95.0)
	site.add_child(hf)
	hf.add_step(FishOrder.Step.PACK)
	player.interactor.grab(hf)
	player.interactor.give_to(haggler)
	var fish: FishItem = cart.get_fish()[0]
	player.interactor.grab(fish)
	player.interactor.give_to(site.board)
	site.board.work(GameState.balance.time_scale * 0.6)
	var thief := site.events.spawn_thief()
	thief.position = Vector3(-3, spawner.walk_y, spawner.sidewalk_z - 0.3)
	thief.steal()
	thief.state = Thief.State.FLEEING
	for i in 40:
		await get_tree().process_frame
	for view in VIEWS:
		player.global_position = view[1]
		player.rotation = Vector3(0, deg_to_rad(view[2]), 0)
		player.head.rotation = Vector3(deg_to_rad(view[3]), 0, 0)
		player.set_third_person(view[4])
		for i in 20:
			await get_tree().process_frame
		_save(view[0])
	# Ferretería y su menú
	var shop: Node3D = site.get_node("ToolShop")
	player.global_position = shop.global_position + Vector3(0, 0.2, 3.4)
	player.rotation = Vector3.ZERO
	player.head.rotation = Vector3(deg_to_rad(5.0), 0, 0)
	player.set_third_person(false)
	for i in 20:
		await get_tree().process_frame
	_save("ferreteria")
	site.open_menu("tools")
	for i in 10:
		await get_tree().process_frame
	_save("menu_ferreteria")
	site.menus["tools"].close()
	# Vehículo mejorado (triciclo en el barrio, puesto fijo en la plaza)
	GameState.money = 2000.0
	GameState.reputation = 5.0
	GameState.buy_tool(ToolData.Category.VEHICLE)
	if _zone == "plaza":
		GameState.buy_tool(ToolData.Category.VEHICLE)
	cart.refresh_vehicle()
	player.global_position = Vector3(-2.8, 0.2, 1.4)
	player.rotation = Vector3(0, deg_to_rad(-142.0), 0)
	player.head.rotation = Vector3(deg_to_rad(-10.0), 0, 0)
	for i in 20:
		await get_tree().process_frame
	_save("vehiculo_mejorado")
	site.open_menu("wholesale")
	for i in 10:
		await get_tree().process_frame
	_save("menu_mayorista")
	site.menus["wholesale"].close()
	GameState.next_market_news = [{"type": "deal", "species": "bagre"}]
	GameState.reputation = 3.6
	GameState.advance_minutes(24 * 60)
	for i in 10:
		await get_tree().process_frame
	_save("resumen")
	get_tree().quit()


func _save(shot_name: String) -> void:
	var path := _out_dir.path_join("%s_%s.png" % [_zone, shot_name])
	get_viewport().get_texture().get_image().save_png(path)
	print("Captura: ", path)
