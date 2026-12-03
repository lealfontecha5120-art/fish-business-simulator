extends Node
## Pruebas automáticas de la Fase 6 (mapa de la ciudad y modo construir).

const LOCAL := "local_esperanza"
const PLAZA_LOCAL := "local_plaza"

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	_test_data()
	_test_readiness_and_purchase()
	await _test_scene_plaza_local()
	await _test_build_mode()
	await _test_map()
	GameState.day_running = false
	get_tree().paused = false


func _test_data() -> void:
	print("-- Fase 6: catálogo de muebles")
	check(GameState.furniture.size() >= 20, "el catálogo tiene %d muebles y pisos" % GameState.furniture.size())
	var categories := {}
	for f in GameState.furniture:
		categories[f.category] = true
		check(f.price > 0.0 and (f.is_floor() or (f.cells.x > 0 and f.cells.y > 0)), "%s: precio y tamaño válidos" % f.id)
	check(categories.size() == FurnitureData.Category.size(), "hay muebles en todas las categorías")
	for fn in ["cold", "display", "prep", "register", "sink"]:
		var exists := GameState.furniture.any(func(f: FurnitureData) -> bool: return f.functions.has(fn))
		check(exists, "hay al menos un mueble que da: %s" % tr(FurnitureData.FUNCTION_KEYS[fn]))
	var display := GameState.get_furniture("display_small")
	check(display.footprint(0) == Vector2(2, 1) and display.footprint(1) == Vector2(1, 2), "al rotar 90° el mueble cambia de orientación")


func _test_readiness_and_purchase() -> void:
	print("-- Fase 6: lista para abrir y compra de un local listo")
	GameState.new_game()
	GameState.get_property(LOCAL)["owned"] = true
	var r := GameState.shop_readiness(LOCAL)
	check(not r.ready and r.sink == 1, "el local de La Esperanza ya trae lavaplatos, pero le falta todo lo demás")
	GameState.get_property(LOCAL)["furniture"] = [
		{"id": "fridge", "x": 0, "z": 0, "rot": 0}, {"id": "display_small", "x": 2, "z": 0, "rot": 0},
		{"id": "steel_table", "x": -2, "z": 0, "rot": 0}, {"id": "register", "x": 0, "z": 2, "rot": 0},
		{"id": "plant", "x": 3, "z": 2, "rot": 0}]
	r = GameState.shop_readiness(LOCAL)
	check(r.ready and r.decor >= 3, "con nevera, vitrina, mesa y caja queda lista para abrir")
	var l := GameState.get_local(PLAZA_LOCAL)
	GameState.money = 5000.0
	GameState.reputation = 5.0
	check(GameState.local_purchase_problem(PLAZA_LOCAL) == "LOCAL_NEEDS_ZONE", "el local de la plaza pide el permiso de la plaza")
	GameState.unlocked_zones.append("plaza")
	check(GameState.local_purchase_problem(PLAZA_LOCAL) == "LOCAL_NEEDS_FIRST_LOCAL",
		"el local listo de la plaza es la segunda pescadería: pide primero arreglar el de La Esperanza")
	GameState.get_property(LOCAL)["completed"] = true
	check(GameState.buy_local(PLAZA_LOCAL) and GameState.get_property(PLAZA_LOCAL).completed
		and is_equal_approx(GameState.renovation_progress(PLAZA_LOCAL), 1.0), "un local 'listo' no necesita renovación")
	check(GameState.estimated_customers_per_hour(PLAZA_LOCAL) > GameState.estimated_customers_per_hour(LOCAL),
		"en la plaza se estiman más clientes que en el barrio")
	# Fase 12, Paso 5: los dos cuestan $400, pero el de la plaza es más chico (y no hay que arreglarlo).
	check(l.price / l.size_m2 > GameState.get_local(LOCAL).price / GameState.get_local(LOCAL).size_m2,
		"el local listo cuesta más por metro cuadrado que el abandonado")


func _load(path: String) -> RenovationSite:
	var site: RenovationSite = load(path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 20:
		await get_tree().physics_frame
	return site


func _test_scene_plaza_local() -> void:
	print("-- Fase 6: el local de la plaza")
	GameState.game_active = true
	var site := await _load(GameState.get_local(PLAZA_LOCAL).scene_path)
	check(site.player.is_on_floor() and site.objects.is_empty(), "el local listo se abre sin tareas de renovación")
	check(site.build_mode.can_build(), "en un local listo se puede entrar al modo construir")
	site.queue_free()
	await get_tree().process_frame


func _test_build_mode() -> void:
	print("-- Fase 6: modo construir")
	GameState.game_active = false
	var site := await _load(GameState.get_local(LOCAL).scene_path)
	var build := site.build_mode
	check(not build.can_build() and not build.enter(), "sin terminar la renovación no se puede construir")
	GameState.get_property(LOCAL)["completed"] = true
	GameState.money = 3000.0
	check(build.enter() and build.active and get_tree().paused and build.camera.current, "B entra al modo construir (cámara aérea y reloj detenido)")
	check(not (site.get_node("Room/Ceiling") as Node3D).visible, "en el modo construir se oculta el techo")

	build.select_item(GameState.get_furniture("display_small"))
	build.set_ghost_center(Vector2(1.03, -1.12))
	check(is_equal_approx(fmod(build.ghost_center.x - 1.0, 0.5), 0.0) and build.ghost_valid, "la vista previa se ajusta a la rejilla y cabe")
	var money := GameState.money
	var display_price := GameState.get_furniture("display_small").price
	check(build.place() and build.placed.size() == 1 and is_equal_approx(GameState.money, money - display_price),
		"colocar la vitrina pequeña cobra su precio ($%.0f)" % display_price)
	build.set_ghost_center(Vector2(1.0, -1.0))
	check(not build.ghost_valid and not build.place(), "no se puede poner un mueble encima de otro")
	build.set_ghost_center(Vector2(0.0, 3.6))
	check(not build.ghost_valid, "no se puede tapar la puerta")
	build.set_ghost_center(Vector2(9.0, 0.0))
	check(not build.ghost_valid, "no se puede poner fuera del local")
	build.rotate_ghost()
	check(build.ghost_rotation == 1 and Audio.played.back() == "rotate", "R rota el mueble (y suena)")
	build.cancel()
	check(build.selected == null and build.ghost == null, "clic derecho cancela")

	var vitrina: PlacedFurniture = build.placed[0]
	build.pick_up(vitrina)
	check(Audio.played.back() == "grab", "levantar un mueble para moverlo suena")
	build.set_ghost_center(Vector2(2.5, 1.5))
	check(build.place() and vitrina.center.is_equal_approx(build.ghost_center) and is_equal_approx(GameState.money, money - display_price),
		"mover un mueble no cobra otra vez")
	for item in [["fridge", Vector2(-1.5, -3.0)], ["steel_table", Vector2(1.0, -3.0)], ["register", Vector2(2.5, 2.5)]]:
		build.select_item(GameState.get_furniture(item[0]))
		build.set_ghost_center(item[1])
		check(build.place(), "colocar %s" % tr(GameState.get_furniture(item[0]).name_key))
	build.cancel()
	check(GameState.shop_readiness(LOCAL).ready, "la pescadería queda lista para abrir")
	# Fase 12, Paso 7: lo recién comprado se devuelve completo; al salir y volver a entrar, ya cuenta como usado.
	build.exit()
	check(build.enter(), "se puede volver a entrar al modo construir")
	var refund := build.sell(build.placed.back())
	check(is_equal_approx(refund, 90.0 * BuildMode.SELL_BACK) and not GameState.shop_readiness(LOCAL).ready,
		"vender la caja (comprada antes de entrar) devuelve el 80 % y ya no está lista")
	money = GameState.money
	check(build.apply_floor(GameState.get_furniture("floor_blue")) and GameState.money < money
		and (site.get_node("Room/Floor") as GreyboxBlock).color == GameState.get_furniture("floor_blue").floor_color,
		"cambiar el piso de todo el local")
	check(GameState.get_placed_furniture(LOCAL).size() == 3 and GameState.get_property(LOCAL).floor == "floor_blue",
		"los muebles y el piso quedan guardados")
	build.exit()
	check(not build.active and not get_tree().paused and site.player.input_enabled, "B sale del modo construir")

	# Recargar: los muebles vuelven a aparecer donde estaban
	var saved := GameState.to_save_dict()
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()
	GameState.from_save_dict(JSON.parse_string(JSON.stringify(saved)))
	GameState.game_active = true
	var site2 := await _load(GameState.get_local(LOCAL).scene_path)
	check(site2.build_mode.placed.size() == 3, "al cargar la partida los 3 muebles siguen ahí")
	check((site2.get_node("Room/Floor") as GreyboxBlock).color == GameState.get_furniture("floor_blue").floor_color,
		"al cargar, el piso sigue siendo azul")
	site2.queue_free()
	await get_tree().process_frame


func _test_map() -> void:
	print("-- Fase 6: mapa de la ciudad")
	GameState.game_active = false
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site.spawner.auto_spawn = false
	await get_tree().process_frame
	site.open_menu("map")
	var map: CityMapMenu = site.menus["map"]
	check(map.visible and map._map.get_child_count() == GameState.locals.size(), "el mapa muestra un punto por cada local")
	map.select(PLAZA_LOCAL)
	check(map._card_body.text.contains(tr("MAP_CONDITION_READY")) and map._buy.disabled, "la ficha del local de la plaza dice que está listo y pide permiso")
	map.select(LOCAL)
	GameState.money = 1000.0
	GameState.reputation = 3.5
	map.refresh()
	map._on_buy()
	check(GameState.owns_local(LOCAL), "comprar el local desde el mapa")
	GameState.advance_minutes(24 * 60)
	var summary: DaySummary = site.menus["summary"]
	site.open_menu("map")
	map.close()
	check(summary.visible and get_tree().paused, "cerrar el mapa encima del resumen deja el resumen abierto y en pausa")
	summary.close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
