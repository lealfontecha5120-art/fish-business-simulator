extends Node
## Herramienta (Fase 12, Paso 5): capturas del ritmo nuevo: la lista de misiones con las metas cercanas, el
## resumen del día con la próxima meta y la segunda pescadería, en el local de la plaza.
## Uso (necesita pantalla o Xvfb): godot --path . --fixed-fps 30 --resolution 1600x900 res://tests/capture_ritmo.tscn -- <carpeta>

const PLAZA_SHOP := [{"id": "fridge", "x": 3.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 1.0, "z": -0.5, "rot": 0},
	{"id": "steel_table", "x": -1.0, "z": -2.0, "rot": 0}, {"id": "register", "x": -2.5, "z": 1.0, "rot": 0},
	{"id": "sink", "x": -3.0, "z": -2.0, "rot": 0}]

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	GameState.new_game()
	GameState.day = 44
	GameState.money = 640.0
	GameState.reputation = 5.0
	GameState.unlocked_zones.append_array(["plaza", "giron"] as Array[String])
	for id in ["local_esperanza", "casa_esperanza"]:
		var p := GameState.get_property(id)
		p["owned"] = true
		p["completed"] = true
	GameState.get_property("local_esperanza")["furniture"] = [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0},
		{"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0}, {"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0},
		{"id": "register", "x": -1.5, "z": 1.5, "rot": 0}]
	for e in ["aseador", "ayudante", "repartidor"]:
		GameState.hire_employee(e)
	# 9 mejoras compradas (la misión "Equipo profesional" ya se cumplió).
	var levels := {ToolData.Category.KNIFE: 3, ToolData.Category.UNIFORM: 3, ToolData.Category.SCALER: 2,
		ToolData.Category.SCALE: 2, ToolData.Category.COOLER: 2, ToolData.Category.CLEANING: 2, ToolData.Category.REPAIR: 2}
	for c in levels:
		GameState.tool_levels[c] = levels[c]
	GameState.money = 640.0
	GameState.lifetime = {"fish_sold": 1900, "served": 1540, "napas": 60, "shop_days": 24, "deliveries": 73,
		"assistant_served": 420, "inspections_passed": 4, "tools_count": 9}
	GameState.missions_done.assign(["first_sales", "reputation_3", "first_tool", "napas", "plaza", "regulars", "first_local",
		"renovated", "shop_days", "first_hire", "two_employees", "deliveries", "pro_tools", "giron", "inspections", "home",
		"assistant", "served_400"])
	# 1. Las misiones en la pausa: las cumplidas y las que siguen (metas cercanas entre las compras grandes).
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
	var site: RenovationSite = load(GameState.get_local("local_esperanza").scene_path).instantiate()
	site.autosave = false
	add_child(site)
	for i in 30:
		await get_tree().process_frame
	var pause := site.get_node("PauseMenu")
	pause.open()
	pause._open_goals()
	for i in 15:
		await get_tree().process_frame
	# Hasta las misiones que siguen: las dos últimas cumplidas y las próximas metas.
	var next_title := tr(GameState.next_mission().title_key)
	for scroll: ScrollContainer in pause.find_children("*", "ScrollContainer", true, false):
		if not scroll.is_visible_in_tree():
			continue
		for label: Label in scroll.find_children("*", "Label", true, false):
			if label.text.begins_with(next_title):
				scroll.scroll_vertical = int(label.position.y) - 130
				break
	for i in 10:
		await get_tree().process_frame
	_save("1_misiones")
	pause._close_options()
	pause.resume()
	# 2. El resumen del día: la próxima misión con su avance y su premio (después de un rato de trabajo: el
	# ayudante atiende en el mostrador).
	for s in GameState.get_zone_species():
		for i in 3:
			site.shop_stock.buy_fish(s)
	Engine.time_scale = 6.0
	while GameState.time_minutes < 12.0 * 60:
		await get_tree().process_frame
	Engine.time_scale = 1.0
	GameState.advance_minutes(24 * 60)
	for i in 15:
		await get_tree().process_frame
	_save("2_resumen_proxima_meta")
	site.menus["summary"].close()
	get_tree().paused = false  # como al pasar al día siguiente desde el resumen
	remove_child(site)
	site.queue_free()
	await get_tree().process_frame
	# 3. La segunda pescadería, en el local de la plaza (tiene más gente que la del barrio).
	var plaza := GameState.get_property("local_plaza")
	plaza["owned"] = true
	plaza["completed"] = true
	plaza["furniture"] = PLAZA_SHOP.duplicate(true)
	GameState.missions_done.append_array(["floridablanca", "deliveries_more", "regulars_1800", "second_shop"])
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_plaza")
	site = load(GameState.get_local("local_plaza").scene_path).instantiate()
	site.autosave = false
	add_child(site)
	for i in 20:
		await get_tree().process_frame
	GameState.time_minutes = 9.0 * 60
	for s in GameState.get_zone_species():
		for i in 2:
			site.shop_stock.buy_fish(s)
	site.shop.auto_spawn = false
	for i in 3:
		site.shop.spawn_passerby(true, ["habitual", "turista", "restaurantero"][i])
	for i in 240:
		await get_tree().process_frame
	_look(site.player, Vector3(2.6, 0.15, 2.2), Vector3(-1.5, 0.9, -1.0))
	for i in 20:
		await get_tree().process_frame
	_save("3_pescaderia_plaza")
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
