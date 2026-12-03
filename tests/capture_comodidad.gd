extends Node
## Herramienta (Fase 12, Paso 7): capturas de la comodidad nueva: "Repetir el último pedido" en el mayorista,
## el modo construir con el teclado solo y lo que se deshizo, la orden del ayudante en Empleados y el
## domiciliario que dice qué hace mientras el ayudante prepara un domicilio.
## Uso (necesita pantalla o Xvfb): godot --path . --fixed-fps 30 --resolution 1600x900 res://tests/capture_comodidad.tscn -- <carpeta>

const SHOP := [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
	{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.5, "rot": 0}]
const DONE_TUTORIAL := {"bought": true, "prices": true, "prepared": true, "sold": true, "day_done": true}

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	# 1. El mayorista ofrece repetir el pedido de ayer (y se compra con un botón).
	GameState.new_game()
	GameState.day = 4
	GameState.money = 160.0
	GameState.weather = GameState.Weather.SUNNY
	GameState.tutorial = DONE_TUTORIAL.duplicate()
	GameState.prices_reviewed = true
	GameState.last_order = {"mojarra": 6, "bagre": 4, "ice": 2, "lemons": 1}
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 30:
		await get_tree().process_frame
	site.spawner.auto_spawn = false
	site.open_menu("wholesale")
	for i in 10:
		await get_tree().process_frame
	site.menus["wholesale"]._on_repeat()
	for i in 10:
		await get_tree().process_frame
	_save("1_mayorista_repetir")
	site.menus["wholesale"].close()
	get_tree().paused = false
	remove_child(site)
	site.queue_free()
	await get_tree().process_frame
	# 2. Modo construir con el teclado solo: la ayuda dice las teclas y se deshace una compra sin perder plata.
	GameState.new_game()
	GameState.money = 900.0
	GameState.tutorial = DONE_TUTORIAL.duplicate()
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = SHOP.slice(0, 3)
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "renovate"
	var reno: RenovationSite = load(GameState.get_local("local_esperanza").scene_path).instantiate()
	reno.change_scene_on_zone_change = false
	reno.autosave = false
	add_child(reno)
	for i in 30:
		await get_tree().process_frame
	for o in reno.objects:
		if not o is RenoPaintPanel:
			o.apply_done()
	var build := reno.build_mode
	build.enter()
	for i in 10:
		await get_tree().process_frame
	# Con el punto se elige el primer mueble (la nevera); se compra, se deshace y se pasa al siguiente.
	var key := InputEventKey.new()
	key.keycode = KEY_PERIOD
	key.physical_keycode = KEY_PERIOD
	key.pressed = true
	build._unhandled_input(key)
	build.set_ghost_center(Vector2(-1.5, 1.5))
	build.place()
	build.undo()
	build._unhandled_input(key)
	build._unhandled_input(key)
	for i in 30:
		await get_tree().process_frame
	_save("2_construir_teclado_deshacer")
	build.exit()
	remove_child(reno)
	reno.queue_free()
	await get_tree().process_frame
	# 3 y 4. Pescadería con ayudante y domiciliario: la orden del ayudante y el domiciliario que dice qué hace.
	GameState.new_game()
	GameState.money = 900.0
	GameState.reputation = 4.6
	GameState.day = 26
	GameState.tutorial = DONE_TUTORIAL.duplicate()
	for m in GameState.missions:
		GameState.missions_done.append(m.id)
	p = GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = SHOP.duplicate(true)
	GameState.hire_employee("ayudante")
	GameState.hire_employee("repartidor")
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
	var shop_site: RenovationSite = load(GameState.get_local("local_esperanza").scene_path).instantiate()
	shop_site.change_scene_on_zone_change = false
	shop_site.autosave = false
	add_child(shop_site)
	for i in 30:
		await get_tree().process_frame
	for o in shop_site.objects:
		if not o is RenoPaintPanel:
			o.apply_done()
	GameState.time_minutes = 10.0 * 60
	shop_site.shop.auto_spawn = false
	var desk := shop_site.delivery_desk
	desk.auto_orders = false
	for s in GameState.get_zone_species():
		shop_site.shop_stock.buy_fish(s)
	shop_site.open_menu("staff")
	for i in 20:
		await get_tree().process_frame
	_save("3_empleados_ordenes")
	shop_site.menus["staff"].close()
	get_tree().paused = false
	for o in [{"species": "mojarra", "prep": FishOrder.Prep.CLEAN}, {"species": "bagre", "prep": FishOrder.Prep.WHOLE}]:
		desk.orders.append({"species": o.species, "prep": o.prep, "delivered": 0, "paid": 0.0, "restaurant": false,
			"quantity": 1, "minutes_left": 90.0})
	desk.orders_changed.emit()
	shop_site.assistant.try_start()
	for i in 20:
		await get_tree().process_frame
	# Desde adentro del local, mirando la canasta de domicilios (con el domiciliario al lado).
	var inward := Vector3(-desk.global_position.x, 0.0, 0.6 - desk.global_position.z).normalized()
	var side := Vector3(inward.z, 0.0, -inward.x)
	var from := desk.global_position + inward * 3.4 + side * 0.8
	_look(shop_site.player, Vector3(from.x, 0.0, from.z), desk.global_position + Vector3(0, 1.3, 0))
	for i in 110:
		await get_tree().process_frame
	_save("4_ayudante_domicilio")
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
