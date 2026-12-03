extends Node
## Herramienta de la fase de arte: capturas de "antes" y "después" de una zona o un interior,
## con varias condiciones de luz y clima, desde vistas fijas (siempre las mismas, para comparar).
## Uso (necesita pantalla o Xvfb):
##   godot --path . --resolution 1280x720 res://tests/capture_estilo.tscn -- <carpeta> <lugar> [condiciones] [vistas]
## lugar: barrio, plaza, giron, floridablanca, noruega (zonas) o local, pescaderia, casa,
##        local_plaza (interiores).
## condiciones (separadas por comas): dia, amanecer, lluvia, noche, manana (8:30) y tarde (13:45).
## Por defecto: dia, amanecer, lluvia y noche en las zonas, y dia,noche en los interiores.
## El juego no tiene noche jugable (la jornada va de 6:00 a 14:00); "noche" pone el reloj a las
## 20:00 para ver cómo se vería la escena fuera de la jornada (menú principal, tráileres).
## Guarda <lugar>_<vista>_<condición>.jpg en la carpeta.

const ZONES: Array[String] = ["barrio", "plaza", "giron", "floridablanca", "noruega"]
const INTERIORS: Array[String] = ["local", "pescaderia", "casa", "local_plaza"]
## Condición → [hora, clima].
const CONDITIONS := {
	"dia": [10.0, GameState.Weather.SUNNY],
	"amanecer": [6.25, GameState.Weather.SUNNY],
	"lluvia": [10.0, GameState.Weather.RAIN],
	"noche": [20.0, GameState.Weather.SUNNY],
	# Media mañana y final de la jornada (la tarde cálida); no van por defecto.
	"manana": [8.5, GameState.Weather.SUNNY],
	"tarde": [13.75, GameState.Weather.SUNNY],
}
## Vistas de las zonas: [nombre, posición, giro Y, inclinación de la cabeza, tercera persona, con interfaz,
## trabajando (opcional: con las manos y la herramienta en la tabla, Fase 12 G0)].
const ZONE_VIEWS := [
	["puesto", Vector3(0, 0.2, 3.3), 180.0, -22.0, false, true],
	# Primera persona trabajando (Fase 12, G0): la tabla con las manos y el escamador, y la carretilla de cerca.
	["tabla", Vector3(-0.42, 0.2, 4.15), 180.0, -42.0, false, true, true],
	["carretilla", Vector3(0.35, 0.2, 3.95), 180.0, -40.0, false, false],
	["mayorista", Vector3(-12, 0.2, 3.5), 0.0, 0.0, false, false],
	["calle", Vector3(-30, 0.2, 2.5), -90.0, 0.0, false, false],
	["tercera", Vector3(-0.5, 0.2, 2.6), 160.0, -12.0, true, false],
]
## Vistas de más de una zona en particular (mismo formato): la iglesia de Girón.
const ZONE_EXTRA_VIEWS := {
	"giron": [["iglesia", Vector3(-21, 0.2, 8.0), 0.0, 9.0, false, false]],
}
## Vistas de los interiores (mismo formato).
const INTERIOR_VIEWS := {
	"local": [
		["entrada", Vector3(0, 0.15, 2.6), 0.0, -12.0, false, false],
		["esquina", Vector3(3.5, 0.15, 2.5), 40.0, -20.0, false, false],
	],
	"pescaderia": [
		["mostrador", Vector3(-0.5, 0.15, -2.0), 160.0, -12.0, false, true],
		# La vitrina grande de cerca, como la ve el cliente (Fase 12, G0).
		["vitrina", Vector3(1.0, 0.15, 0.8), 0.0, -42.0, false, false],
		["puerta", Vector3(0.5, 0.15, 3.0), 10.0, -10.0, false, false],
	],
	"casa": [
		["sala", Vector3(0.2, 0.15, 2.9), -5.0, -12.0, false, false],
		["cocina", Vector3(2.5, 0.15, 2.4), 45.0, -14.0, false, false],
	],
	"local_plaza": [
		["entrada", Vector3(0, 0.15, 2.4), 0.0, -12.0, false, false],
	],
}
## Muebles de la pescadería y de la casa (los mismos de capture_shop.gd).
const SHOP_FURNITURE := [
	{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_large", "x": 1.0, "z": -0.5, "rot": 0},
	{"id": "display_small", "x": -2.0, "z": -0.5, "rot": 0}, {"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0},
	{"id": "register", "x": -1.5, "z": 1.5, "rot": 0}, {"id": "plant", "x": 4.25, "z": 3.25, "rot": 0},
	{"id": "aquarium", "x": 3.5, "z": 2.0, "rot": 0}, {"id": "sign_shop", "x": -3.0, "z": -3.25, "rot": 0},
	{"id": "lamp", "x": 4.25, "z": 0.75, "rot": 0},
]
const HOME_FURNITURE := [
	{"id": "bed_double", "x": 3.0, "z": -2.3, "rot": 0}, {"id": "sofa", "x": -2.0, "z": 0.5, "rot": 2},
	{"id": "tv", "x": -2.25, "z": -1.75, "rot": 0}, {"id": "dining_table", "x": 1.0, "z": 1.25, "rot": 0},
	{"id": "stove", "x": -3.5, "z": -2.8, "rot": 0}, {"id": "home_fridge", "x": -2.5, "z": -2.8, "rot": 0},
	{"id": "plant", "x": 3.75, "z": 2.75, "rot": 0}, {"id": "bookshelf", "x": 0.75, "z": -3.0, "rot": 0},
	{"id": "lamp", "x": 4.0, "z": 0.25, "rot": 0}, {"id": "hammock", "x": -2.5, "z": 2.7, "rot": 0},
	{"id": "flag_colombia", "x": 4.0, "z": -0.9, "rot": 0}, {"id": "armchair", "x": 3.0, "z": -0.4, "rot": 2},
	{"id": "palm_large", "x": -4.0, "z": -1.0, "rot": 0},
]

var _out := ""
var _place := "barrio"
var _site: DaySite


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	_place = args[1] if args.size() > 1 else "barrio"
	var default_conditions := "dia,amanecer,lluvia,noche" if _place in ZONES else "dia,noche"
	var conditions := (args[2] if args.size() > 2 else default_conditions).split(",")
	DirAccess.make_dir_recursive_absolute(_out)
	GameState.game_active = false
	GameState.new_game()
	GameState.money = 2000.0
	GameState.reputation = 4.0
	if _place in ZONES:
		await _setup_zone()
	else:
		await _setup_interior()
	var views: Array = (ZONE_VIEWS + ZONE_EXTRA_VIEWS.get(_place, [])) if _place in ZONES else INTERIOR_VIEWS.get(_place, [])
	# Solo algunas vistas (por ejemplo "mayorista,calle"), para repetir lo que cambió.
	if args.size() > 3 and args[3] != "":
		var only := args[3].split(",")
		views = views.filter(func(v: Array) -> bool: return only.has(v[0]))
	for condition in conditions:
		if not CONDITIONS.has(condition):
			push_error("Condición desconocida: " + condition)
			continue
		_apply_condition(condition)
		for view in views:
			await _shoot(view, condition)
	get_tree().quit()


# --- Preparar la escena ------------------------------------------------------

func _setup_zone() -> void:
	GameState.zone_id = _place
	GameState.unlocked_zones = ["barrio", "plaza", _place] as Array[String]
	var site: WorkSite = load(GameState.get_zone(_place).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	_site = site
	var spawner := site.spawner
	spawner.auto_spawn = false
	var species := GameState.get_zone_species()
	for s in species:
		for i in 2:
			site.cart.buy_fish(s)
	site.cart.buy_ice()
	var types := ["habitual", "restaurantero", "turista", "regateador"]
	for i in types.size():
		var c := spawner.spawn_passerby(true, types[i])
		c.position = Vector3(i * 1.5, spawner.walk_y, spawner.sidewalk_z)
		spawner.add_to_queue(c, FishOrder.new(species[i % species.size()].id, (i % 3) + 1 as FishOrder.Prep))
		c.max_price_per_kg = 100.0
	for i in 6:
		var p := spawner.spawn_passerby(false, "habitual")
		p.position.x = -22.0 + i * 7.0
	var fish: FishItem = site.cart.get_fish()[0]
	site.player.interactor.grab(fish)
	site.player.interactor.give_to(site.board)
	await _settle(40)


func _setup_interior() -> void:
	var local_id := {"local": "local_esperanza", "pescaderia": "local_esperanza", "casa": "casa_esperanza",
		"local_plaza": "local_plaza"}.get(_place, "local_esperanza") as String
	var p := GameState.get_property(local_id)
	p["owned"] = true
	match _place:
		"pescaderia":
			p["completed"] = true
			p["furniture"] = SHOP_FURNITURE.duplicate(true)
			p["floor"] = "floor_white"
			var paint := {}
			for i in ["N1", "N2", "N3", "E1", "E2", "W1", "W2", "S1", "S2"]:
				paint[i] = 1 if i.begins_with("N") else 0
			p["paint"] = paint
			GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + local_id)
		"casa":
			p["completed"] = true
			p["furniture"] = HOME_FURNITURE.duplicate(true)
			p["floor"] = "floor_terracotta"
			GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + local_id)
		_:
			GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + local_id)
	var site: RenovationSite = load(GameState.get_local(local_id).scene_path).instantiate()
	site.autosave = false
	add_child(site)
	_site = site
	await get_tree().process_frame
	if _place == "pescaderia":
		for o in site.objects:
			if not o is RenoPaintPanel:
				o.apply_done()
		for s in GameState.get_zone_species():
			for i in 3:
				site.shop_stock.buy_fish(s)
		site.shop.auto_spawn = false
		for i in 3:
			var c := site.shop.spawn_passerby(true, ["habitual", "turista", "restaurantero"][i])
			c.position.z -= i * 0.6
	await _settle(40)


# --- Condiciones y vistas ------------------------------------------------------

## Pone la hora y el clima de la condición. El reloj queda quieto para que todas las vistas
## de la condición tengan la misma luz.
func _apply_condition(condition: String) -> void:
	var c: Array = CONDITIONS[condition]
	GameState.day_running = false
	GameState.time_minutes = float(c[0]) * 60.0
	GameState.weather = c[1]
	var cycle := _site.get_node_or_null("DayCycle") as DayCycle
	if cycle:
		cycle.apply_weather()


func _shoot(view: Array, condition: String) -> void:
	var player := _site.player
	player.global_position = view[1]
	player.velocity = Vector3.ZERO
	player.rotation = Vector3(0, deg_to_rad(view[2]), 0)
	player.head.rotation = Vector3(deg_to_rad(view[3]), 0, 0)
	player.set_third_person(view[4])
	var hud := _site.hud
	if hud.has_method("set_photo_mode"):
		hud.set_photo_mode(not view[5])
	# Trabajando: las manos salen con la herramienta del paso (como con el modo de un clic).
	var working: bool = view.size() > 6 and view[6]
	if working and "board" in _site:
		player.interactor.auto_work_target = _site.board
	await _settle(14)
	# Los avisos del inicio del día no tapan la captura.
	if view[5]:
		hud.clear_toasts()
	await _settle(3)
	var path := _out.path_join("%s_%s_%s.jpg" % [_place, view[0], condition])
	get_viewport().get_texture().get_image().save_jpg(path, 0.85)
	if working:
		player.interactor.auto_work_target = null
	# Llamadas de dibujo de la vista (sirven para medir lugares que no tienen benchmark, como
	# los interiores amoblados).
	print("Captura: %s (llamadas de dibujo %d)" % [path,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))])


func _settle(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame
