extends Node
## Herramienta (Fase 12, Paso 6): capturas de la variedad nueva: Semana Santa en la plaza (familias que
## compran para la semana y piden más), la quincena (aviso de la mañana) y la organizadora de un matrimonio en
## la pescadería.
## Uso (necesita pantalla o Xvfb): godot --path . --fixed-fps 30 --resolution 1600x900 res://tests/capture_variedad.tscn -- <carpeta>

const SHOP := [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
	{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.5, "rot": 0}]

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	# 1. Semana Santa en la plaza: la fila con familias que compran para la semana (piden varios pescados).
	GameState.new_game()
	GameState.zone_id = "plaza"
	GameState.unlocked_zones = ["barrio", "plaza"] as Array[String]
	GameState.weather = GameState.Weather.SUNNY
	GameState.reputation = 4.5
	GameState.prices_reviewed = true
	GameState.tutorial = {"bought": true, "prices": true, "prepared": true, "sold": true, "day_done": true}
	GameState.day = _first_day_of("semana_santa")
	var site: WorkSite = load(GameState.get_zone("plaza").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	GameState.time_minutes = 8.0 * 60
	for id in ["bocachico", "bocachico", "bagre", "bagre", "mojarra", "cachama", "bocachico", "bagre"]:
		site.cart.buy_fish(GameState.get_species(id))
	site.cart.buy_ice()
	for t in ["semanal", "sancocho", "semanal"]:
		var c := site.spawner.spawn_passerby(true, t)
		c.position = Vector3(site.cart.global_position.x + 3.0, site.spawner.walk_y, site.spawner.sidewalk_z)
	for i in 420:
		await get_tree().process_frame
	# Desde detrás de la carretilla, como el vendedor: la fila de frente con sus pedidos.
	var cart_pos := site.cart.global_position
	_look(site.player, Vector3(cart_pos.x + 0.9, 0.15, cart_pos.z - 1.3), Vector3(cart_pos.x - 0.3, 1.2, cart_pos.z + 1.6))
	site.hud.clear_toasts()
	for i in 20:
		await get_tree().process_frame
	_save("1_semana_santa_familias")
	remove_child(site)
	site.queue_free()
	await get_tree().process_frame
	# 2. La quincena: el aviso de la mañana (día de pago: más gente).
	GameState.new_game()
	GameState.zone_id = "barrio"
	GameState.weather = GameState.Weather.SUNNY
	GameState.tutorial = {"bought": true, "prices": true, "prepared": true, "sold": true, "day_done": true}
	GameState.day = _first_day_of("quincena")
	site = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 60:
		await get_tree().process_frame
	_save("2_quincena")
	remove_child(site)
	site.queue_free()
	await get_tree().process_frame
	# 3. En la pescadería también llega la organizadora de un matrimonio (y pide por el teléfono lo que falte).
	GameState.new_game()
	GameState.money = 900.0
	GameState.reputation = 5.0
	GameState.day = 23
	GameState.tutorial = {"bought": true, "prices": true, "prepared": true, "sold": true, "day_done": true}
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = SHOP.duplicate(true)
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
	var shop_site: RenovationSite = load(GameState.get_local("local_esperanza").scene_path).instantiate()
	shop_site.autosave = false
	add_child(shop_site)
	await get_tree().process_frame
	for o in shop_site.objects:
		if not o is RenoPaintPanel:
			o.apply_done()
	GameState.time_minutes = 9.0 * 60
	for s in GameState.get_zone_species():
		for i in 2:
			shop_site.shop_stock.buy_fish(s)
	shop_site.shop.auto_spawn = false
	shop_site.shop.spawn_passerby(true, "habitual")
	shop_site.shop_events.fire("wedding")
	for i in 300:
		await get_tree().process_frame
	# Cerca de la fila (a unos 2,4 m), para que se lea el pedido del matrimonio.
	var front := Vector3(-1.5, 0.15, 1.8)
	for c in shop_site.shop.queue:
		if c.ctype and c.ctype.id == "boda":
			front = c.global_position
	var from := front + (Vector3(1.2, 0.15, -1.6) - front).normalized() * 2.4
	_look(shop_site.player, Vector3(from.x, 0.15, from.z), front + Vector3(0, 1.1, 0))
	shop_site.hud.clear_toasts()
	for i in 20:
		await get_tree().process_frame
	_save("3_matrimonio_pescaderia")
	get_tree().quit()


func _first_day_of(season_id: String) -> int:
	for d in range(1, 200):
		var s := GameState.active_season(d, "colombia")
		if s and s.id == season_id:
			return d
	return 1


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
