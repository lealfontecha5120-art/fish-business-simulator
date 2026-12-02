extends Node
## Herramienta: capturas de la Fase 8 (empleados, domicilios, inspector, menús nuevos y mapa).
## Uso (necesita pantalla o Xvfb): godot --path . res://tests/capture_fase8.tscn -- <carpeta>

const SHOP := [
	{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_large", "x": 1.0, "z": -0.5, "rot": 0},
	{"id": "display_small", "x": -2.0, "z": -0.5, "rot": 0}, {"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0},
	{"id": "register", "x": -1.5, "z": 1.5, "rot": 0}, {"id": "plant", "x": 4.25, "z": 3.25, "rot": 0},
	{"id": "aquarium", "x": 3.5, "z": 2.0, "rot": 0}, {"id": "sign_shop", "x": -3.0, "z": -3.25, "rot": 0},
]

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	GameState.new_game()
	GameState.money = 1500.0
	GameState.reputation = 4.4
	GameState.unlocked_zones.append_array(["plaza", "giron"] as Array[String])
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = SHOP.duplicate(true)
	p["floor"] = "floor_white"
	p["messes"] = [[0.2, -1.6], [1.4, -1.9], [-0.6, -2.2]]
	GameState.hire_employee("ayudante")
	GameState.hire_employee("repartidor")
	GameState.lifetime = {"fish_sold": 140, "napas": 12, "shop_days": 2, "deliveries": 4}
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
	var site: RenovationSite = load(GameState.get_local("local_esperanza").scene_path).instantiate()
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	for o in site.objects:
		if not o is RenoPaintPanel:
			o.apply_done()
	GameState.time_minutes = 9.0 * 60
	for s in GameState.get_zone_species():
		for i in 3:
			site.shop_stock.buy_fish(s)
	site.shop.auto_spawn = false
	site.delivery_desk.auto_orders = false
	site.delivery_desk.new_order(0)
	site.delivery_desk.new_order(1)
	for i in 3:
		var c := site.shop.spawn_passerby(true, ["habitual", "turista", "exigente"][i])
		c.position.z -= i * 0.6
	var player := site.player
	for i in 240:
		await get_tree().process_frame
	_look(player, Vector3(-1.2, 0.15, 0.4), Vector3(1.0, 1.0, -3.0))
	for i in 20:
		await get_tree().process_frame
	_save("tienda_ayudante")
	_look(player, Vector3(-1.4, 0.15, 1.2), Vector3(-3.3, 0.8, 3.8))
	for i in 20:
		await get_tree().process_frame
	_save("domicilios")
	site.inspection.minute = GameState.time_minutes
	site.inspection.score = -1
	for i in 60:
		await get_tree().process_frame
	_look(player, Vector3(1.5, 0.15, -2.5), Vector3(0.0, 1.0, 3.0))
	for i in 20:
		await get_tree().process_frame
	_save("inspector")
	site.open_menu("staff")
	for i in 10:
		await get_tree().process_frame
	_save("menu_empleados")
	site.menus["staff"].close()
	var pause := site.get_node("PauseMenu")
	pause.open()
	for i in 10:
		await get_tree().process_frame
	_save("pausa")
	pause._open_goals()
	for i in 10:
		await get_tree().process_frame
	_save("misiones_logros")
	pause._close_options()
	pause.resume()
	site.open_menu("map")
	for i in 10:
		await get_tree().process_frame
	_save("mapa")
	site.menus["map"].close()
	GameState.advance_minutes(24 * 60)
	for i in 10:
		await get_tree().process_frame
	_save("resumen_tienda")
	get_tree().quit()


## Pone al jugador en `from` mirando hacia `target`.
func _look(player: Player, from: Vector3, target: Vector3) -> void:
	player.global_position = from
	var d := target - player.head.global_position
	player.rotation = Vector3(0, atan2(-d.x, -d.z), 0)
	var eye := player.head.global_position
	var flat := Vector2(target.x - eye.x, target.z - eye.z).length()
	player.head.rotation = Vector3(atan2(target.y - eye.y, flat), 0, 0)
	player.set_third_person(false)


func _save(shot: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
