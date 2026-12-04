extends Node
## Herramienta (Fase 12, Paso 10): las tomas del tráiler, grabadas con el modo Movie Maker de Godot
## (--write-movie). Cada toma arma un lugar del juego como en una partida (clientes, empleados, pescado en la
## tabla), sin interfaz ni globos de texto, y mueve una cámara de cine de un punto a otro con un arranque y
## una frenada suaves. El guion y el montaje están en docs/TRAILER.md; tools/marketing/grabar_trailer.sh
## graba todas las tomas y arma el borrador del tráiler.
## Los primeros WARMUP_FRAMES cuadros son para que el lugar se arme (la gente llega, la tabla empieza): el
## montaje los corta.
## Uso (necesita pantalla o Xvfb):
##   godot --path . --write-movie <archivo>.avi --fixed-fps 30 --resolution 1920x1080 \
##       res://tools/marketing/trailer_tomas.tscn -- <toma>
## Con "-- <toma> cuadros <carpeta>" guarda además tres cuadros en PNG (principio, mitad y final del movimiento),
## iguales a los del video: sirven para revisar el encuadre sin grabar (sin --write-movie) y, a 1920×1080, como
## capturas para la tienda.

const WARMUP_FRAMES := 60
const FPS := 30

## Las tomas, en el orden del tráiler. Cámara: desde `from` mirando a `look_from`, hasta `to` mirando a
## `look_to`, en `seconds` segundos (más uno de margen para los fundidos del montaje).
const TAKES := {
	"barrio": {"seconds": 5.0, "from": Vector3(6.5, 5.5, -3.0), "look_from": Vector3(0, 1.2, 6.5),
		"to": Vector3(3.4, 2.2, 1.2), "look_to": Vector3(-0.2, 1.1, 5.4)},
	"mayorista": {"seconds": 3.0, "from": Vector3(-6.5, 1.7, 2.2), "look_from": Vector3(-12, 1.2, -1.6),
		"to": Vector3(-8.8, 1.6, 1.4), "look_to": Vector3(-12.5, 1.2, -1.6)},
	"tabla": {"seconds": 5.0, "from": Vector3(-0.05, 1.45, 4.55), "look_from": Vector3(-0.42, 1.0, 5.0),
		"to": Vector3(-0.75, 1.42, 4.55), "look_to": Vector3(-0.42, 1.0, 5.02)},
	# Desde detrás de la carretilla, como el vendedor: las caras de la fila y el dinero que sube.
	"clientes": {"seconds": 4.0, "from": Vector3(2.2, 1.55, 3.6), "look_from": Vector3(0.2, 1.3, 6.4),
		"to": Vector3(1.0, 1.5, 3.7), "look_to": Vector3(-0.6, 1.3, 6.4)},
	# Por el pasillo de la plaza, bajo el cielo (más arriba la cámara cruzaba los techos de los puestos).
	"plaza": {"seconds": 4.0, "from": Vector3(10.0, 3.6, 1.2), "look_from": Vector3(2.0, 1.4, 7.0),
		"to": Vector3(4.5, 3.0, 1.0), "look_to": Vector3(-0.5, 1.2, 6.5)},
	# El local antes y después, con el mismo movimiento; por encima de las cabezas de los clientes.
	"renovacion": {"seconds": 4.0, "from": Vector3(2.4, 2.45, 2.7), "look_from": Vector3(-1.2, 0.6, -2.0),
		"to": Vector3(-1.8, 2.4, 2.7), "look_to": Vector3(1.2, 0.6, -2.0)},
	"reformado": {"seconds": 4.0, "from": Vector3(2.4, 2.45, 2.7), "look_from": Vector3(-1.2, 0.6, -2.0),
		"to": Vector3(-1.8, 2.4, 2.7), "look_to": Vector3(1.2, 0.6, -2.0)},
	# Desde la esquina de la derecha, lejos de la puerta (por ahí entran los clientes).
	"pescaderia": {"seconds": 5.0, "from": Vector3(3.3, 2.3, 2.3), "look_from": Vector3(-1.6, 0.9, -1.4),
		"to": Vector3(2.5, 2.2, 2.5), "look_to": Vector3(-2.6, 0.9, -0.6)},
	"giron": {"seconds": 2.5, "from": Vector3(7.5, 2.2, 1.0), "look_from": Vector3(0, 2.5, 10),
		"to": Vector3(5.5, 2.0, 1.8), "look_to": Vector3(-1, 2.4, 10)},
	"floridablanca": {"seconds": 2.5, "from": Vector3(7.5, 2.2, 1.0), "look_from": Vector3(0, 2.5, 10),
		"to": Vector3(5.5, 2.0, 1.8), "look_to": Vector3(-1, 2.4, 10)},
	"noruega": {"seconds": 3.0, "from": Vector3(8.0, 3.0, 0.0), "look_from": Vector3(0, 2.0, 10),
		"to": Vector3(4.5, 2.4, 1.0), "look_to": Vector3(-1, 2.0, 10)},
	"feria": {"seconds": 3.0, "from": Vector3(-5.5, 1.8, 1.5), "look_from": Vector3(0, 2.8, 8),
		"to": Vector3(-3.0, 1.6, 2.0), "look_to": Vector3(1, 2.6, 8)},
}

const SHOP_FURNITURE := [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
	{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.5, "rot": 0}]
const PLAZA_FURNITURE := [{"id": "fridge", "x": 3.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 1.0, "z": -0.5, "rot": 0},
	{"id": "steel_table", "x": -1.0, "z": -2.0, "rot": 0}, {"id": "register", "x": -2.5, "z": 1.0, "rot": 0},
	{"id": "sink", "x": -3.0, "z": -2.0, "rot": 0}]

## Dónde se para el vendedor (z): pegado a la carretilla, del lado de la calle.
const VENDOR_Z := 4.0

## Ventas de la toma de los clientes: cuadro (después del arranque) → dinero.
const SALES := {25: 12.40, 70: 8.75, 110: 21.30}

var _take := {}
var _name := ""
var _site: Node
var _camera: Camera3D
var _frame := 0
var _preview_dir := ""


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	Settings.set_value("quality", Settings.Quality.ULTRA)
	var args := OS.get_cmdline_user_args()
	_name = args[0] if args.size() > 0 else "barrio"
	if not TAKES.has(_name):
		push_error("Toma desconocida: %s (hay: %s)" % [_name, ", ".join(TAKES.keys())])
		get_tree().quit(1)
		return
	if args.size() > 2 and args[1] == "cuadros":
		_preview_dir = args[2]
	_take = TAKES[_name]
	GameState.game_active = false
	GameState.new_game()
	for step in GameState.tutorial:
		GameState.tutorial[step] = true
	GameState.hints_seen.assign(GameState.HINT_IDS)
	GameState.hints_seen.append_array(CustomerSpawner.NEW_TYPE_HINTS.map(func(t: String) -> String: return "ctype_" + t))
	GameState.weather = GameState.Weather.SUNNY
	GameState.money = 2000.0
	GameState.reputation = 4.8
	for c in ToolData.Category.values():
		GameState.tool_levels[c] = 2
	# La carretilla del principio en las tomas del barrio y el puesto en la plaza (en las otras zonas, el triciclo).
	match _name:
		"barrio", "mayorista", "tabla", "clientes":
			GameState.tool_levels[ToolData.Category.VEHICLE] = 1
		"plaza":
			GameState.tool_levels[ToolData.Category.VEHICLE] = 3
	match _name:
		"barrio", "tabla", "clientes":
			await _street("barrio")
			if _name == "clientes":
				# La pizarra de precios queda justo delante de esta cámara y tapaba las caras de la fila.
				(_site.get("cart") as Node).get_node("PriceBoard").visible = false
		"mayorista":
			await _street("barrio", "", 2)
		"plaza":
			await _street("plaza", "", 5, 16)
		"giron", "floridablanca", "noruega":
			await _street(_name, "", 3, 10)
		"feria":
			await _street("barrio", "feria_bucaramanga", 4, 12)
		"renovacion":
			await _local("local_esperanza", false)
		"reformado":
			await _local("local_esperanza", true)
		"pescaderia":
			await _local("local_plaza", true)
	_camera = Camera3D.new()
	_camera.fov = 55.0
	_site.add_child(_camera)
	_camera.make_current()
	_place_camera(0.0)


## Un lugar de la calle: la carretilla con pescado y hielo, el vendedor detrás, clientes en la fila y gente
## que pasa. En la toma de la tabla, el pescado se prepara mientras se graba.
func _street(zone: String, season_id := "", customers := 4, walkers := 8) -> void:
	GameState.zone_id = zone
	GameState.unlocked_zones = ["barrio", "plaza", zone] as Array[String]
	for season in GameState.seasons:
		if season.id == season_id:
			GameState.day = season.start_day
	var site: WorkSite = load(GameState.get_zone(zone).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	_site = site
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	GameState.time_minutes = 8.0 * 60
	for s in GameState.get_zone_species():
		for i in 3:
			site.cart.buy_fish(s)
	site.cart.buy_ice()
	var types := ["habitual", "turista", "restaurantero", "exigente", "habitual"]
	var species := GameState.get_zone_species()
	for i in customers:
		var c := site.spawner.spawn_passerby(true, types[i % types.size()])
		c.position = Vector3(i * 1.5, site.spawner.walk_y, site.spawner.sidewalk_z)
		site.spawner.add_to_queue(c, FishOrder.new(species[i % species.size()].id, (i % 3 + 1) as FishOrder.Prep))
		c.max_price_per_kg = 100.0
	for i in walkers:
		var w := site.spawner.spawn_passerby(false, "")
		w.position.x = randf_range(-25.0, 25.0)
	var fish: FishItem = site.cart.get_fish()[0]
	site.player.interactor.grab(fish)
	site.player.interactor.give_to(site.board)
	# El vendedor detrás de la carretilla, frente a la tabla (en tercera persona se ve su cuerpo).
	site.player.global_position = Vector3(site.board.global_position.x, site.player_spawn.y, VENDOR_Z)
	site.player.rotation = Vector3(0, deg_to_rad(site.player_spawn_yaw_degrees), 0)
	site.player.set_third_person(true)
	# Sin el contorno de lo que mira el jugador (sale solo mientras puede usarlo).
	site.player.input_enabled = false
	_hide_interface()


## Un local: sin arreglar (basura, baldosas rotas, paredes sucias) o arreglado y abierto como pescadería,
## con el ayudante, el aseador y el domiciliario y clientes adentro.
func _local(id: String, open_shop: bool) -> void:
	var p := GameState.get_property(id)
	p["owned"] = true
	p["completed"] = open_shop
	if id == "local_plaza":
		var first := GameState.get_property("local_esperanza")
		first["owned"] = true
		first["completed"] = true
	if open_shop:
		p["furniture"] = (PLAZA_FURNITURE if id == "local_plaza" else SHOP_FURNITURE).duplicate(true)
		for e in ["aseador", "ayudante", "repartidor"]:
			GameState.hire_employee(e)
		GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + id)
	else:
		GameState.activity = id
		GameState.activity_mode = "renovate"
	var site: Node = load(GameState.get_local(id).scene_path).instantiate()
	site.set("autosave", false)
	add_child(site)
	_site = site
	for i in 3:
		await get_tree().process_frame
	GameState.time_minutes = 9.0 * 60
	if open_shop:
		# Arreglado como lo deja el jugador: la basura, las baldosas, los vidrios y lo demás, listo, y las
		# paredes pintadas de verde menta.
		var objects: Variant = site.get("objects")
		site.set("paint_color_index", 2)
		for o in (objects if objects is Array else []):
			if o is RenoPaintPanel:
				while o.needs_work():
					o.work(0.5)
			elif o.has_method("finish"):
				o.finish()
		for s in GameState.get_zone_species():
			for i in 2:
				site.shop_stock.buy_fish(s)
		site.shop.auto_spawn = false
		for i in 3:
			site.shop.spawn_passerby(true, ["habitual", "turista", "restaurantero"][i])
	# El jugador, fuera de la imagen.
	var player: Node3D = site.get("player")
	if player:
		player.global_position = Vector3(0, 0.15, 3.4)
	_hide_interface()


func _hide_interface() -> void:
	var hud: CanvasLayer = _site.get("hud")
	if hud:
		hud.visible = false
	ScreenFade.fade_in(0.01)


func _process(_delta: float) -> void:
	if _camera == null:
		return
	# Sin globos de texto (las ventas "+$" sí se ven) y sin la interfaz.
	for node in get_tree().get_nodes_in_group(NpcVisuals.BUBBLE_GROUP):
		if not node is MoneyPopup:
			(node as Node3D).visible = false
	_frame += 1
	var t := float(_frame - WARMUP_FRAMES) / (float(_take.seconds + 1.0) * FPS)
	_place_camera(clampf(t, 0.0, 1.0))
	if _name == "tabla" and _frame > WARMUP_FRAMES / 2:
		# Escamar, eviscerar y cortar; sin empacar (en la bolsa el pescado casi no se ve).
		var board: CuttingBoard = _site.get("board")
		if board.fish and board.get_current_step() != FishOrder.Step.PACK:
			board.work(1.0 / FPS)
	# Ventas en la toma de los clientes: el dinero sube sobre la carretilla.
	if _name == "clientes" and SALES.has(_frame - WARMUP_FRAMES):
		MoneyPopup.spawn(_site, Vector3(randf_range(-0.6, 0.4), 1.55, 5.6), "+" + GameState.format_money(SALES[_frame - WARMUP_FRAMES]))
	var total := int((_take.seconds + 1.0) * FPS)
	if _preview_dir != "":
		# El cuadro que se ve ahora es el que se dibujó en el cuadro anterior.
		for percent in [0, 50, 100]:
			if _frame - 1 == WARMUP_FRAMES + total * percent / 100:
				get_viewport().get_texture().get_image().save_png(_preview_dir.path_join("%s_%d.png" % [_name, percent]))
	if _frame >= WARMUP_FRAMES + total + 1:
		if _preview_dir != "":
			print("Cuadros: ", _name)
		get_tree().quit()


## La cámara en el punto `t` (0 a 1) del movimiento, con arranque y frenada suaves.
func _place_camera(t: float) -> void:
	var e := smoothstep(0.0, 1.0, t)
	var pos: Vector3 = (_take.from as Vector3).lerp(_take.to, e)
	var look: Vector3 = (_take.look_from as Vector3).lerp(_take.look_to, e)
	_camera.global_position = pos
	_camera.look_at(look, Vector3.UP)
