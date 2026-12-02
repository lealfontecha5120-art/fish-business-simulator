extends Node
## Herramienta: capturas de la pescadería abierta (con clientes) y de la casa amoblada.
## Uso (necesita pantalla o Xvfb): godot --path . res://tests/capture_shop.tscn -- <carpeta>

const SHOP := [
	{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_large", "x": 1.0, "z": -0.5, "rot": 0},
	{"id": "display_small", "x": -2.0, "z": -0.5, "rot": 0}, {"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0},
	{"id": "register", "x": -1.5, "z": 1.5, "rot": 0}, {"id": "plant", "x": 4.25, "z": 3.25, "rot": 0},
	{"id": "aquarium", "x": 3.5, "z": 2.0, "rot": 0}, {"id": "sign_shop", "x": -3.0, "z": -3.25, "rot": 0},
	{"id": "lamp", "x": 4.25, "z": 0.75, "rot": 0},
]
const HOME := [
	{"id": "bed_double", "x": 3.0, "z": -2.3, "rot": 0}, {"id": "sofa", "x": -2.0, "z": 0.5, "rot": 2},
	{"id": "tv", "x": -2.25, "z": -1.75, "rot": 0}, {"id": "dining_table", "x": 1.0, "z": 1.25, "rot": 0},
	{"id": "stove", "x": -3.5, "z": -2.8, "rot": 0}, {"id": "home_fridge", "x": -2.5, "z": -2.8, "rot": 0},
	{"id": "plant", "x": 3.75, "z": 2.75, "rot": 0}, {"id": "bookshelf", "x": 0.75, "z": -3.0, "rot": 0},
	{"id": "lamp", "x": 4.0, "z": 0.25, "rot": 0}, {"id": "hammock", "x": -2.5, "z": 2.7, "rot": 0},
	{"id": "flag_colombia", "x": 4.0, "z": -0.9, "rot": 0}, {"id": "armchair", "x": 3.0, "z": -0.4, "rot": 2},
	{"id": "palm_large", "x": -4.0, "z": -1.0, "rot": 0},
]

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	GameState.new_game()
	GameState.money = 800.0
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = SHOP.duplicate(true)
	p["floor"] = "floor_white"
	var paint := {}
	for i in ["N1", "N2", "N3", "E1", "E2", "W1", "W2", "S1", "S2"]:
		paint[i] = 1 if i.begins_with("N") else 0
	p["paint"] = paint
	var done := {}
	var l := GameState.get_local("local_esperanza")
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
	var site: RenovationSite = load(l.scene_path).instantiate()
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	for o in site.objects:
		if not o is RenoPaintPanel:
			o.apply_done()
	for s in GameState.get_zone_species():
		for i in 3:
			site.shop_stock.buy_fish(s)
	site.shop.auto_spawn = false
	for i in 4:
		var c := site.shop.spawn_passerby(true, ["habitual", "turista", "restaurantero", "exigente"][i])
		c.position.z -= i * 0.6
	# El aseador con un par de manchas en el piso
	GameState.reputation = 4.0
	GameState.hire_employee("aseador")
	site.refresh_staff()
	site.inspection._add_mess(Vector3(1.4, 0.0, -0.2))
	site.inspection._add_mess(Vector3(-1.2, 0.0, 0.9))
	var player := site.player
	player.global_position = Vector3(-0.5, 0.15, -2.0)
	player.rotation = Vector3(0, deg_to_rad(160.0), 0)
	player.head.rotation = Vector3(deg_to_rad(-12.0), 0, 0)
	for i in 25:
		await get_tree().process_frame
	# Mira hacia el aseador mientras va a limpiar
	var to_cleaner := site.cleaner.global_position - player.global_position
	player.rotation = Vector3(0, atan2(-to_cleaner.x, -to_cleaner.z), 0)
	player.head.rotation = Vector3(deg_to_rad(-18.0), 0, 0)
	for i in 3:
		await get_tree().process_frame
	_save("tienda_aseador")
	player.rotation = Vector3(0, deg_to_rad(160.0), 0)
	player.head.rotation = Vector3(deg_to_rad(-12.0), 0, 0)
	for i in 270:
		await get_tree().process_frame
	_save("tienda_clientes")
	player.global_position = Vector3(0.5, 0.15, 3.0)
	player.rotation = Vector3(0, deg_to_rad(10.0), 0)
	player.head.rotation = Vector3(deg_to_rad(-10.0), 0, 0)
	for i in 20:
		await get_tree().process_frame
	_save("tienda_desde_puerta")
	site.queue_free()
	await get_tree().process_frame
	# Casa
	var h := GameState.get_property("casa_esperanza")
	h["owned"] = true
	h["completed"] = true
	h["furniture"] = HOME.duplicate(true)
	h["floor"] = "floor_terracotta"
	GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + "casa_esperanza")
	var home: RenovationSite = load(GameState.get_local("casa_esperanza").scene_path).instantiate()
	home.autosave = false
	add_child(home)
	await get_tree().process_frame
	var hp := home.player
	hp.global_position = Vector3(0.2, 0.15, 2.9)
	hp.rotation = Vector3(0, deg_to_rad(-5.0), 0)
	hp.head.rotation = Vector3(deg_to_rad(-12.0), 0, 0)
	for i in 30:
		await get_tree().process_frame
	_save("casa")
	home.build_mode.enter()
	for i in 20:
		await get_tree().process_frame
	_save("casa_construir")
	get_tree().quit()


func _save(shot: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
