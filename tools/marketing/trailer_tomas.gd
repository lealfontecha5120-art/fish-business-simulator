extends Node
## Herramienta (Fase 12, rehecha en la Fase 20, P-17): las tomas del tráiler, grabadas con el modo Movie Maker de Godot
## (--write-movie). Cada toma arma un lugar del juego como en una partida (clientes, empleados, pescado en la tabla,
## la finca con sus ocho líneas) y es de una de estas clases:
## - "cine": una cámara de cine va de un punto a otro con arranque y frenada suaves, sin interfaz ni globos;
## - "ojos": jugando de verdad, por los ojos del jugador y con el HUD: las manos trabajan (escamar, la banda de la
##   finca), se vende y la plata sube en el HUD, se camina por la pescadería o la exportadora;
## - "arriba": la vista desde arriba de la finca (la del juego, con el HUD), acercándose despacio;
## - "construir": el modo construir con su interfaz, poniendo muebles.
## El guion y el montaje están en docs/TRAILER.md; tools/marketing/grabar_trailer.sh graba todas las tomas (las de
## interfaz, en español y en inglés) y arma el tráiler. El idioma de la interfaz sale de captura_idioma=es|en.
## Los primeros cuadros de cada toma (WARMUP_FRAMES) son para que el lugar se arme (la gente llega, se limpian los
## avisos de la mañana): el montaje los corta.
## Uso (necesita pantalla o Xvfb):
##   godot --path . --write-movie <archivo>.avi --fixed-fps 30 --resolution 1920x1080 \
##       res://tools/marketing/trailer_tomas.tscn -- <toma> [cuadros <carpeta>] [foto <0-100> <archivo.png>]
## Con "cuadros <carpeta>" guarda además cuadros en PNG (principio, mitad y final del movimiento y los de "fotos" de la
## toma), iguales a los del video: sirven de capturas para la tienda. Con "foto <porcentaje> <archivo>" guarda solo ese
## cuadro y termina ahí (sin --write-movie: para las capturas y para revisar un encuadre rápido).

const WARMUP_FRAMES := 60
const FPS := 30
## El HUD, para dejar oculta la ayuda de teclas en todas las tomas.
const HUD_SCRIPT := preload("res://ui/hud.gd")

## Las tomas, en el orden del tráiler. Cámara (o los ojos del jugador): desde `from` mirando a `look_from`, hasta `to`
## mirando a `look_to`, en `seconds` segundos (más uno de margen para los fundidos del montaje y los clips). Con
## "rel": las posiciones van relativas a la tabla ("board") o a la primera estación de la línea 1 ("station").
## "fotos": porcentajes del movimiento que se guardan como capturas con "cuadros".
const TAKES := {
	"barrio": {"seconds": 5.0, "kind": "cine", "place": "barrio", "from": Vector3(6.5, 5.5, -3.0),
		"look_from": Vector3(0, 1.2, 6.5), "to": Vector3(3.4, 2.2, 1.2), "look_to": Vector3(-0.2, 1.1, 5.4)},
	# Las manos en la tabla, por los ojos del vendedor: escamar, eviscerar y cortar, con las escamas que saltan.
	"tabla": {"seconds": 6.0, "kind": "ojos", "place": "barrio", "rel": "board",
		"from": Vector3(0.3, 1.5, -0.95), "look_from": Vector3(0.0, 0.05, 0.05),
		"to": Vector3(-0.1, 1.45, -0.75), "look_to": Vector3(0.0, 0.0, 0.0), "fotos": [40]},
	# Detrás de la carretilla: el regateo con su aviso, la ñapa y dos ventas con la plata que sube en el HUD.
	"venta": {"seconds": 6.0, "kind": "ojos", "place": "barrio", "warmup": 150,
		"from": Vector3(-0.3, 1.78, 3.3), "look_from": Vector3(1.5, 1.55, 6.6),
		"to": Vector3(0.1, 1.78, 3.35), "look_to": Vector3(0.9, 1.55, 6.6), "fotos": [40]},
	# Por el pasillo de la plaza, bajo el cielo (más arriba la cámara cruzaba los techos de los puestos).
	"plaza": {"seconds": 4.5, "kind": "cine", "place": "plaza", "from": Vector3(10.0, 3.6, 1.2),
		"look_from": Vector3(2.0, 1.4, 7.0), "to": Vector3(4.5, 3.0, 1.0), "look_to": Vector3(-0.5, 1.2, 6.5)},
	# El local antes y después, con el mismo movimiento; por encima de las cabezas de los clientes.
	"renovacion": {"seconds": 4.0, "kind": "cine", "place": "local_esperanza", "from": Vector3(2.4, 2.45, 2.7),
		"look_from": Vector3(-1.2, 0.6, -2.0), "to": Vector3(-1.8, 2.4, 2.7), "look_to": Vector3(1.2, 0.6, -2.0)},
	"reformado": {"seconds": 4.0, "kind": "cine", "place": "local_esperanza_abierto", "from": Vector3(2.4, 2.45, 2.7),
		"look_from": Vector3(-1.2, 0.6, -2.0), "to": Vector3(-1.8, 2.4, 2.7), "look_to": Vector3(1.2, 0.6, -2.0)},
	# El modo construir con su interfaz: tres muebles puestos uno tras otro, la cámara girando despacio.
	"construir": {"seconds": 4.5, "kind": "construir", "place": "local_esperanza_vacio", "fotos": [70]},
	# Por los ojos del dueño en la pescadería de la plaza: el ayudante, el aseador, los clientes y el HUD.
	# Sin el letrero del teléfono, que la pared cortaba ("fono") arriba a la izquierda, junto al texto del montaje.
	# Sin avisos (Fase 28): el de la inspección aprobada y el del logro "¡Abierto!" salían arriba, donde va el texto.
	"pescaderia": {"sin_avisos": true, "seconds": 3.6, "kind": "ojos", "place": "local_plaza", "letreros_cerca": 2.5,
		"from": Vector3(3.6, 1.65, 2.9), "look_from": Vector3(-1.4, 0.9, -1.6), "to": Vector3(2.6, 1.65, 3.1),
		"look_to": Vector3(-2.4, 0.9, -0.8), "fotos": [50]},
	"feria": {"seconds": 4.0, "kind": "cine", "place": "feria", "from": Vector3(-5.5, 1.8, 1.5),
		"look_from": Vector3(0, 2.8, 8), "to": Vector3(-3.0, 1.6, 2.0), "look_to": Vector3(1, 2.6, 8)},
	# "Después, cruce el océano": la llegada a la finca desde el aire, bajando hacia la planta con el fiordo, el
	# carguero y las montañas detrás (Fase 28, P-83: antes era el puerto de Noruega del primer acto, con la pizarra de
	# precios en español también en el tráiler en inglés). Los letreros de las naves van en el idioma de la interfaz, así
	# que esta toma de cine se graba en los dos idiomas (tools/marketing/grabar_trailer.sh).
	"noruega": {"seconds": 3.5, "kind": "cine", "place": "finca", "from": Vector3(42.0, 21.0, 31.0),
		"look_from": Vector3(-10.0, 1.0, -30.0), "to": Vector3(29.0, 10.0, 17.0), "look_to": Vector3(-15.0, 3.0, -39.0)},
	# El primer día en la finca: la banda trabajada a mano (las manos con el escamador, las chispas, la bandeja).
	# Sin los letreros de la estación ("Recepción y pesaje", "Sin operario"): quedaban debajo del texto del montaje.
	"banda": {"seconds": 4.8, "kind": "ojos", "place": "finca_inicio", "rel": "station", "letreros_cerca": 3.5,
		"from": Vector3(-1.5, 1.9, 1.5), "look_from": Vector3(0.0, 0.95, 0.0),
		"to": Vector3(-0.9, 1.85, 1.35), "look_to": Vector3(0.0, 0.9, 0.0), "fotos": [50]},
	# Las ocho líneas desde arriba, cada una con su color, la cámara bajando despacio.
	"lineas": {"sin_avisos": true, "seconds": 4.0, "kind": "arriba", "place": "finca", "from": Vector3(-14.0, 54.0, 14.0),
		"look_from": Vector3(-14.0, 0.0, -14.0), "to": Vector3(-14.0, 44.0, 9.0), "look_to": Vector3(-14.0, 0.0, -14.5),
		"fotos": [60]},
	# Caminando por la exportadora llena, con el HUD.
	"exportadora": {"sin_avisos": true, "seconds": 3.6, "kind": "ojos", "place": "finca", "from": Vector3(26.0, 1.7, -19.0),
		"look_from": Vector3(23.0, 1.0, -36.0), "to": Vector3(27.5, 1.7, -24.5), "look_to": Vector3(31.0, 1.0, -36.0),
		"fotos": [60]},
	# Más alta, sobre los barcos y las jaulas (Fase 23: antes iba hacia el letrero del muelle, que tapaba los barcos al
	# final y decía en español "La flota y la acuicultura" también en el tráiler en inglés).
	"muelle": {"seconds": 4.2, "kind": "cine", "place": "finca", "from": Vector3(-4.0, 6.5, -46.5),
		"look_from": Vector3(-18.0, 0.5, -71.0), "to": Vector3(-9.5, 5.8, -49.0), "look_to": Vector3(-24.0, 0.5, -72.0),
		"fotos": [50]},
	# Empieza mirando un poco más arriba (Fase 23: abajo a la izquierda asomaba cortado el letrero del muelle).
	"aurora": {"seconds": 3.6, "kind": "cine", "place": "finca_noche", "from": Vector3(-6.0, 7.4, -44.5),
		"look_from": Vector3(-27.0, 11.0, -80.0), "to": Vector3(-9.0, 6.8, -47.0), "look_to": Vector3(-25.0, 11.0, -80.0)},
	# Para las capturas de la tienda (no van en el tráiler): lugares de la calle con el HUD, quietos.
	"foto_feria": {"seconds": 1.0, "kind": "ojos", "place": "feria", "warmup": 120, "third": true,
		"from": Vector3(-3.3, 1.6, 2.6), "look_from": Vector3(0.6, 1.9, 8.0), "to": Vector3(-3.3, 1.6, 2.6),
		"look_to": Vector3(0.6, 1.9, 8.0)},
	# Por el pasillo de la plaza, a lo largo de los puestos, con el vendedor en tercera persona y la fila a la izquierda
	# (Fase 28, P-83: mirando hacia el puesto del jugador, su letrero "PESCADERÍA" salía partido en dos y cortado por
	# la viga del toldo; desde aquí el puesto queda detrás de la cámara). Fase 29: la mirada un poco más arriba (el
	# letrero "HARDWARE STORE" salía cortado por el borde de arriba).
	"foto_plaza": {"seconds": 1.0, "kind": "ojos", "place": "plaza", "warmup": 120, "third": true,
		"from": Vector3(6.0, 1.8, 3.2), "look_from": Vector3(-20.0, 1.6, 3.2), "to": Vector3(6.0, 1.8, 3.2),
		"look_to": Vector3(-20.0, 1.6, 3.2)},
	# El regateo en Girón (Fase 28, P-83): por los ojos del vendedor, el cliente que regatea de cerca (la cara con su
	# gesto y el globo "¿Me lo deja en…?") y la fila, con la calle colonial y el pueblo del fondo. Reemplaza al regateo
	# en la carretilla del barrio (tres de las diez capturas eran la carretilla).
	"foto_giron": {"seconds": 1.0, "kind": "ojos", "place": "giron", "warmup": 120,
		"from": Vector3(-0.8, 1.55, 4.0), "look_from": Vector3(2.6, 1.5, 7.1), "to": Vector3(-0.8, 1.55, 4.0),
		"look_to": Vector3(2.6, 1.5, 7.1)},
	# Un poco girada a la derecha (Fase 23: el letrero "LISTA DE TAREAS" quedaba cortado en el borde); el después
	# (foto_reformado) va con la misma cámara.
	"foto_renovacion": {"seconds": 1.0, "kind": "ojos", "place": "local_esperanza", "from": Vector3(-3.7, 1.75, -2.8),
		"look_from": Vector3(0.65, 0.7, 2.4), "to": Vector3(-3.7, 1.75, -2.8), "look_to": Vector3(0.65, 0.7, 2.4)},
	"foto_muelle": {"seconds": 1.0, "kind": "ojos", "place": "finca", "sin_avisos": true, "from": Vector3(-4.5, 3.4, -42.5),
		"look_from": Vector3(-24.0, 0.6, -66.0), "to": Vector3(-4.5, 3.4, -42.5), "look_to": Vector3(-24.0, 0.6, -66.0)},
	"foto_pescaderia": {"seconds": 1.0, "kind": "ojos", "place": "local_plaza", "warmup": 150,
		"from": Vector3(-3.3, 1.7, 2.7), "look_from": Vector3(1.2, 0.9, -1.8), "to": Vector3(-3.3, 1.7, 2.7),
		"look_to": Vector3(1.2, 0.9, -1.8)},
	# El segundo acto con la planta produciendo, a la altura de los ojos, y la noche polar con la aurora.
	# Sin los letreros de las estaciones más cercanas (Fase 23: salían enormes y encima de los de la línea de atrás).
	# Fase 28 (P-83, "se ve plana"): por el pasillo entre las dos líneas de la nave, a lo largo: las bandas, las
	# máquinas y los operarios se alejan hacia el fondo, con la nieve por el lado abierto.
	"foto_planta": {"seconds": 1.0, "kind": "ojos", "place": "finca", "sin_avisos": true, "letreros_cerca": 5.5,
		"from": Vector3(-21.0, 2.7, -4.5), "look_from": Vector3(-40.0, -2.5, -2.0), "to": Vector3(-21.0, 2.7, -4.5),
		"look_to": Vector3(-40.0, -2.5, -2.0)},
	"foto_aurora": {"seconds": 1.0, "kind": "ojos", "place": "finca_noche", "sin_avisos": true,
		"from": Vector3(-6.5, 7.2, -47.0), "look_from": Vector3(-20.0, 10.0, -82.0), "to": Vector3(-6.5, 7.2, -47.0),
		"look_to": Vector3(-20.0, 10.0, -82.0)},
	# Sin el letrero del ayudante, que quedaba delante de la ventana y no se leía (Fase 23).
	"foto_reformado": {"seconds": 1.0, "kind": "ojos", "warmup": 300, "place": "local_esperanza_abierto",
		"letreros_cerca": 4.0, "from": Vector3(-3.7, 1.75, -2.8),
		"look_from": Vector3(0.65, 0.7, 2.4), "to": Vector3(-3.7, 1.75, -2.8), "look_to": Vector3(0.65, 0.7, 2.4)},
}

const SHOP_FURNITURE := [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
	{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.5, "rot": 0}]
const PLAZA_FURNITURE := [{"id": "fridge", "x": 3.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 1.0, "z": -0.5, "rot": 0},
	{"id": "steel_table", "x": -1.0, "z": -2.0, "rot": 0}, {"id": "register", "x": -2.5, "z": 1.0, "rot": 0},
	{"id": "sink", "x": -3.0, "z": -2.0, "rot": 0}]
## El modo construir: (cuadro en que se elige, cuadro en que se pone, mueble, desde, hasta, giro).
const BUILD_STEPS := [
	[0, 40, "display_large", Vector2(3.5, 2.5), Vector2(0.0, -0.5), 0],
	[55, 95, "fridge", Vector2(1.0, 2.0), Vector2(4.0, -2.0), 0],
	[110, 150, "steel_table", Vector2(0.5, 2.5), Vector2(1.5, -3.0), 0],
	[160, 195, "plant", Vector2(1.5, 2.5), Vector2(4.25, 3.25), 0],
]

## Dónde se para el vendedor (z): pegado a la carretilla, del lado de la calle.
const VENDOR_Z := 4.0
## Altura de los ojos sobre los pies del jugador.
const EYE := 1.6

## Ventas en las tomas de cine de la calle: cuadro (después del arranque) → dinero (el "+$" sube sobre la carretilla).
const CINE_SALES := {25: 12.40, 70: 8.75, 110: 21.30}

var _take := {}
var _name := ""
var _site: Node
var _camera: Camera3D
var _frame := 0
var _warmup := WARMUP_FRAMES
var _preview_dir := ""
var _photo_percent := -1
var _photo_file := ""
var _origin := Vector3.ZERO
var _queue: Array[Customer] = []
## true cuando el lugar ya está armado y la cámara elegida (mientras se arma, _process no mueve nada).
var _ready_done := false


func _ready() -> void:
	# Sigue andando con el juego en pausa (el modo construir pausa el árbol).
	process_mode = Node.PROCESS_MODE_ALWAYS
	Settings.use_tool_defaults()  # español (o captura_idioma), interfaz al 100 %, sin tocar los archivos del jugador
	# En Ultra; con tomas_rapidas=1, en Alta (en un servidor sin tarjeta de video, Ultra tarda el doble).
	Settings.set_value("quality", Settings.Quality.HIGH if OS.get_environment("tomas_rapidas") == "1" else Settings.Quality.ULTRA)
	# Sin la música del lugar (el montaje pone la cumbia encima); los sonidos y el ambiente sí se graban.
	Settings.set_value("volume_music", 0.0)
	var args := OS.get_cmdline_user_args()
	_name = args[0] if args.size() > 0 else "barrio"
	if not TAKES.has(_name):
		push_error("Toma desconocida: %s (hay: %s)" % [_name, ", ".join(TAKES.keys())])
		get_tree().quit(1)
		return
	var i := 1
	while i < args.size():
		if args[i] == "cuadros" and i + 1 < args.size():
			_preview_dir = args[i + 1]
			i += 2
		elif args[i] == "foto" and i + 2 < args.size():
			_photo_percent = int(args[i + 1])
			_photo_file = args[i + 2]
			i += 3
		else:
			i += 1
	_take = TAKES[_name]
	_warmup = int(_take.get("warmup", WARMUP_FRAMES))
	await setup_place(str(_take.place))
	match str(_take.get("rel", "")):
		"board":
			_origin = (_site.get("board") as Node3D).global_position
		"station":
			_origin = ((_site as PlantSite).line_views[0].stations[0] as Node3D).global_position
	if _name in ["venta", "foto_giron"]:
		# La pizarra de precios queda justo delante de los ojos del vendedor y tapaba la fila.
		(_site.get("cart") as Node).get_node("PriceBoard").visible = false
		# Y el letrero de la carretilla (pescado, hielo y limones) quedaba cortado en el borde de arriba.
		var status: Variant = (_site.get("cart") as Node).get("status_label")
		if status is Label3D:
			(status as Label3D).visible = false
		if _name == "foto_giron":
			# Y el avance de la tabla ("Pedido: … / Escamar 0 %"), que quedaba debajo de la tarjeta de la fila.
			for label in (_site.get("board") as Node).find_children("*", "Label3D", true, false):
				(label as Label3D).visible = false
	match str(_take.kind):
		"cine":
			_hide_interface()
			_camera = Camera3D.new()
			_camera.fov = 55.0
			_site.add_child(_camera)
			_camera.make_current()
		"ojos":
			var player: Player = _site.get("player")
			player.set_third_person(bool(_take.get("third", false)))
			player.use_own_camera()
			if bool(_take.get("third", false)):
				# En tercera persona la cámara queda lejos del jugador: las indicaciones de lo que tiene cerca ("E:
				# herramientas") salían enormes delante de la cámara.
				for label in _site.find_children("Hint", "Label3D", true, false):
					(label as Label3D).visible = false
				# Y los letreros de la carretilla y de la caneca, que tapaban el letrero del puesto (Fase 23).
				for label in _site.find_children("*", "Label3D", true, false):
					if label.get_parent() is TrashCan:
						(label as Label3D).visible = false
				var cart: Variant = _site.get("cart")
				if cart is Node and (cart as Node).get("status_label") is Label3D:
					((cart as Node).get("status_label") as Label3D).visible = false
		"arriba":
			(_site as PlantSite).toggle_top_view()
			_camera = (_site as PlantSite).top_camera
		"construir":
			var build: BuildMode = _site.get("build_mode")
			build.enter()
			build.message = ""
			_camera = null
	_place_camera(0.0)
	_ready_done = true


## Arma un lugar como en una partida: el estado del juego, la escena y la gente. Lo usan también las cápsulas
## (tools/marketing/capture_capsula.gd).
func setup_place(place: String) -> void:
	GameState.game_active = false
	GameState.new_game()
	# Sin la ayuda de teclas ("F1: ver los controles"), ni siquiera recogida: el HUD la vuelve a mostrar al empezar el
	# día y con la primera venta (Fase 23: salía en las capturas de la venta y de la tabla). El modo 2 es el de F1
	# "oculta", el mismo que puede elegir el jugador; va después de new_game(), que lo vuelve a poner como de fábrica.
	HUD_SCRIPT.help_mode = 2
	for step in GameState.tutorial:
		GameState.tutorial[step] = true
	GameState.hints_seen.assign(GameState.HINT_IDS)
	GameState.hints_seen.append_array(CustomerSpawner.NEW_TYPE_HINTS.map(func(t: String) -> String: return "ctype_" + t))
	GameState.weather = GameState.Weather.SUNNY
	GameState.money = 2000.0
	GameState.reputation = 4.8
	for c in ToolData.Category.values():
		GameState.tool_levels[c] = 2
	# La carretilla del principio en el barrio y el puesto en la plaza (en las otras zonas, el triciclo).
	# Un día cualquiera de la segunda semana (el primer día el HUD lleva la ayuda de teclas completa).
	GameState.day = 12
	# Con ánimo y días que cambian de un lugar a otro (el jurado veía "Ánimo 40 %" y el mismo día en todas).
	GameState.mood = 82.0
	match place:
		"plaza", "feria":
			GameState.day = 19
			GameState.mood = 88.0
		"local_esperanza", "local_esperanza_abierto", "local_esperanza_vacio", "local_plaza":
			GameState.day = 26
			GameState.mood = 76.0
	match place:
		"barrio":
			# El principio: la carretilla y las herramientas viejas (la tabla tarda lo que dura la toma).
			for c in ToolData.Category.values():
				GameState.tool_levels[c] = 1
			GameState.money = 184.5
		"plaza":
			GameState.tool_levels[ToolData.Category.VEHICLE] = 3
	match place:
		"barrio":
			await _street("barrio", "", 5, 8)
		"plaza":
			await _street("plaza", "", 5, 16)
		"giron", "floridablanca", "noruega":
			await _street(place, "", 3, 10)
		"feria":
			await _street("barrio", "feria_bucaramanga", 4, 12)
		"local_esperanza":
			await _local("local_esperanza", false)
		"local_esperanza_abierto":
			await _local("local_esperanza", true)
		"local_esperanza_vacio":
			await _local("local_esperanza", true, false)
		"local_plaza":
			await _local("local_plaza", true)
		"finca_inicio":
			await _finca(false)
		"finca", "finca_noche":
			await _finca(true, place == "finca_noche")


## Un lugar de la calle: la carretilla con pescado y hielo, el vendedor detrás, clientes en la fila (uno que regatea
## adelante) y gente que pasa.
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
	# Sin los eventos de la calle del día (Fase 28: en la venta en inglés llegó el ladrón y su aviso "Someone
	# suspicious is near the cart…" salía arriba a la izquierda, donde va el texto del montaje).
	for ev: Dictionary in GameState.street_events:
		ev["fired"] = true
	GameState.time_minutes = 8.0 * 60
	for s in GameState.get_zone_species():
		for i in 3:
			site.cart.buy_fish(s)
	site.cart.buy_ice()
	site.cart.buy_lemons()
	var types := ["regateador", "habitual", "turista", "restaurantero", "exigente", "habitual"]
	var species := GameState.get_zone_species()
	_queue.clear()
	for i in customers:
		var c := site.spawner.spawn_passerby(true, types[i % types.size()])
		c.position = Vector3(i * 1.5, site.spawner.walk_y, site.spawner.sidewalk_z)
		site.spawner.add_to_queue(c, FishOrder.new(species[i % species.size()].id, ((i + 2) % 3 + 1) as FishOrder.Prep))
		c.max_price_per_kg = 100.0
		_queue.append(c)
	# La gente que pasa, de los tipos de todos los días: un matrimonio o una influenciadora llegaban con su aviso grande
	# arriba y tapaban la toma (Fase 23, en una de las capturas de la venta).
	var walker_types := ["habitual", "turista", "restaurantero", "exigente", "chef", "sancocho", "semanal"]
	for i in walkers:
		var w := site.spawner.spawn_passerby(false, walker_types.pick_random())
		w.position.x = randf_range(-25.0, 25.0)
	var fish: FishItem = site.cart.get_fish()[0]
	site.player.interactor.grab(fish)
	site.player.interactor.give_to(site.board)
	# El vendedor detrás de la carretilla, frente a la tabla (en tercera persona se ve su cuerpo).
	site.player.global_position = Vector3(site.board.global_position.x, site.player_spawn.y, VENDOR_Z)
	site.player.rotation = Vector3(0, deg_to_rad(site.player_spawn_yaw_degrees), 0)
	site.player.set_third_person(true)


## Un local: sin arreglar (basura, baldosas rotas, paredes sucias) o arreglado y abierto como pescadería, con el
## ayudante, el aseador y el domiciliario y clientes adentro. `furnished` = false: arreglado pero sin muebles (para el
## modo construir).
func _local(id: String, open_shop: bool, furnished := true) -> void:
	var p := GameState.get_property(id)
	p["owned"] = true
	p["completed"] = open_shop
	if id == "local_plaza":
		var first := GameState.get_property("local_esperanza")
		first["owned"] = true
		first["completed"] = true
	GameState.money = 3480.0
	if open_shop and furnished:
		p["furniture"] = (PLAZA_FURNITURE if id == "local_plaza" else SHOP_FURNITURE).duplicate(true)
		for e in ["aseador", "ayudante", "repartidor"]:
			GameState.hire_employee(e)
		GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + id)
		GameState.weather = GameState.Weather.SUNNY
		# Al pasar el día el ánimo y la energía bajaban ("Ánimo 40 %" en la captura del local abierto, Fase 23).
		GameState.mood = 78.0
		GameState.energy = 96.0
	elif not open_shop:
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
	if open_shop and furnished:
		for s in GameState.get_zone_species():
			for i in 2:
				site.shop_stock.buy_fish(s)
		site.shop.auto_spawn = false
		for i in 3:
			site.shop.spawn_passerby(true, ["habitual", "turista", "restaurantero"][i])
	# El jugador, fuera de la imagen (en las tomas por sus ojos, la cámara lo pone en su sitio).
	var player: Node3D = site.get("player")
	if player:
		player.global_position = Vector3(0, 0.15, 3.4)


## La finca de Noruega: el primer día (la línea 1 sola, para trabajarla a mano) o llena (las cuatro etapas y las ocho
## líneas con operarios, la flota, las jaulas y la exportadora). `polar`: la noche polar con la aurora.
func _finca(full: bool, polar := false) -> void:
	var p: Plant
	if full:
		PerformanceTest.prepare_full_finca()
		p = GameState.plant
		p.manager = true
		p.brand_level = 3
		GameState.money = 184250.0
		# La temporada del cangrejo real (de día; la noche polar va aparte).
		GameState.day = 89 if polar else 46
		p.season = GameState.plant_season_effects(GameState.day)
	else:
		GameState.enter_plant_directly()
		p = GameState.plant
		GameState.money = 1850.0
	var site: PlantSite = load(GameState.PLANT_SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	_site = site
	for i in 10:
		await get_tree().process_frame
	if polar:
		site._apply_season_look()
	elif full:
		# Menos neblina (desde lejos la finca se veía blanca y lavada).
		var env_node := get_tree().get_first_node_in_group("world_environment") as WorldEnvironment
		if env_node and env_node.environment:
			env_node.environment = env_node.environment.duplicate()
			env_node.environment.fog_density *= 0.3
	if full:
		# La planta produciendo: unos minutos de trabajo antes de grabar, con cajas vendidas y la plata del día en el HUD
		# (el jurado veía "Cajas hoy: 0 · $0.00").
		for i in 2400:
			p.tick(0.25)
		GameState.time_minutes = 11.0 * 60 + 20.0


func _hide_interface() -> void:
	var hud: CanvasLayer = _site.get("hud")
	if hud:
		hud.visible = false


func _process(_delta: float) -> void:
	if _site == null or _take.is_empty() or not _ready_done:
		return
	var kind := str(_take.kind)
	if kind == "cine":
		# Sin globos de texto (las ventas "+$" sí se ven) y sin la interfaz.
		for node in get_tree().get_nodes_in_group(NpcVisuals.BUBBLE_GROUP):
			if not node is MoneyPopup:
				(node as Node3D).visible = false
	_frame += 1
	var f := _frame - _warmup
	if (_name.begins_with("foto_") or _take.has("letreros_cerca")) and f == -2:
		# En las capturas, los letreros pegados a la cámara (el del teléfono) salían enormes y cortados en el borde (y
		# en la banda del tráiler, el de la estación quedaba debajo del texto del montaje).
		var cam := get_viewport().get_camera_3d()
		var near := float(_take.get("letreros_cerca", 2.5))
		for label in _site.find_children("*", "Label3D", true, false):
			if cam and (label as Label3D).global_position.distance_to(cam.global_position) < near:
				(label as Label3D).visible = false
			elif cam and (label as Label3D).billboard == BaseMaterial3D.BILLBOARD_DISABLED \
					and (cam.global_position - (label as Label3D).global_position).dot((label as Label3D).global_basis.z) < 0.0:
				# Los letreros vistos por detrás se leían al revés ("seniqse ed X soyaR" en la planta; Fase 28).
				(label as Label3D).visible = false
			elif label.get_parent() is ShopPhone:
				# El del teléfono queda pegado a la pared y la pared lo cortaba ("Teléf").
				(label as Label3D).visible = false
	if f == -8 or (f > -8 and bool(_take.get("sin_avisos", false))):
		# Los avisos de la mañana (el día, la bienvenida a la finca, cómo salir de la vista de arriba) no van en las
		# tomas: el juego los muestra al empezar.
		var hud: Variant = _site.get("hud")
		if hud and hud.has_method("clear_toasts"):
			hud.clear_toasts()
	if f == -8:
		ScreenFade.fade_in(0.01)
	if f >= -8:
		# Sin la ayuda de teclas ("F1: ver los controles"); el aviso de la misión, solo donde dice lo que se ve hacer.
		var hud2: Variant = _site.get("hud")
		if hud2 and hud2.has_method("hide_key_help"):
			if f == -8:
				hud2.hide_key_help()
			# En las capturas, sin el punto de mira (Fase 28: el reseñador lo veía en el cielo de la 03 y en el centro de
			# la 09). En el tráiler se deja: es lo que ve el jugador.
			var crosshair: Variant = hud2.get("_crosshair")
			if _photo_file != "" and crosshair is Control:
				(crosshair as Control).visible = false
			var card: Variant = hud2.get("_objective_card")
			if card is Control and not (_name in ["tabla", "venta", "banda"]):
				# Transparente (el HUD vuelve a prenderla cuando cambia el texto de la misión).
				(card as Control).modulate.a = 0.0
	var total := int((float(_take.seconds) + 1.0) * FPS)
	_place_camera(clampf(float(f) / float(total), 0.0, 1.0))
	_events(f)
	var percents: Array = [0, 50, 100] + Array(_take.get("fotos", []))
	if _preview_dir != "":
		# El cuadro que se ve ahora es el que se dibujó en el cuadro anterior.
		for percent: int in percents:
			if _frame - 1 == _warmup + total * percent / 100:
				get_viewport().get_texture().get_image().save_png(_preview_dir.path_join("%s_%d.png" % [_name, percent]))
	if _photo_percent >= 0 and _frame - 1 == _warmup + total * _photo_percent / 100:
		get_viewport().get_texture().get_image().save_png(_photo_file)
		print("Foto: ", _photo_file)
		get_tree().quit()
		return
	if _frame >= _warmup + total + 1:
		if _preview_dir != "":
			print("Cuadros: ", _name)
		get_tree().quit()


## Lo que pasa en cada toma mientras se graba (f: cuadros desde el fin del arranque; negativo durante el arranque).
func _events(f: int) -> void:
	match _name:
		"barrio":
			if CINE_SALES.has(f):
				MoneyPopup.spawn(_site, Vector3(randf_range(-0.6, 0.4), 1.55, 5.6), "+" + GameState.format_money(CINE_SALES[f]))
		"tabla":
			# Trabajar con un clic (la opción de accesibilidad): el mismo camino que mantener el clic, con las manos,
			# la herramienta, los sonidos y las escamas. Sin empacar (en la bolsa el pescado casi no se ve).
			var board: CuttingBoard = _site.get("board")
			var player: Player = _site.get("player")
			if f >= 0 and board.fish and board.get_current_step() != FishOrder.Step.PACK:
				player.interactor.auto_work_target = board
			elif board.fish and board.get_current_step() == FishOrder.Step.PACK:
				# Listo: el pescado sale de la tabla y entra el siguiente de la carretilla (la toma no se queda quieta).
				player.interactor.auto_work_target = null
				var ready := board.fish
				board.secondary_interact(player)
				player.interactor.drop()
				ready.queue_free()
				var next := _fish_for(_site as WorkSite, null)
				if next:
					player.interactor.grab(next)
					player.interactor.give_to(board)
		"venta", "foto_giron":
			_sale_events(f)
		"construir":
			_build_events(f)
		"banda":
			# Las manos trabajan la recepción de la línea 1; las estaciones de más adelante avanzan solas (como si las
			# trabajara otro), para que la bandeja nunca se quede esperando lugar.
			var view: PlantLineView = (_site as PlantSite).line_views[0]
			var player: Player = _site.get("player")
			var station: PlantStation = view.stations[0]
			# Y llega pescado a la recepción sin pausa (las manos van más rápido que el camión de pesca).
			if GameState.plant.lines[0].stations[0].queue.size() < 2:
				GameState.plant.lines[0].stations[0].queue.append(GameState.plant._new_tray())
			for si in range(1, view.stations.size()):
				if view.stations[si].needs_work():
					GameState.plant.work(0, si, 3.0 / FPS)
			if f >= -15 and station.needs_work():
				player.interactor.auto_work_target = station


## La toma de la venta: el primero de la fila regatea (sale su globo y el aviso con las teclas), se le da la ñapa y
## paga; después, una venta directa. La plata sube sobre el cliente y en el HUD.
func _sale_events(f: int) -> void:
	var site := _site as WorkSite
	if _queue.size() < 2:
		return
	var first: Customer = _queue[0]
	var second: Customer = _queue[1]
	if f == 10:
		site.spawner.serve(first, _fish_for(site, first))
	elif f == 75:
		site.spawner.resolve_haggle_with_napa(first)
	elif f == 140:
		site.spawner.serve(second, _fish_for(site, second))


func _fish_for(site: WorkSite, c: Customer) -> FishItem:
	var any: FishItem = null
	for fish: FishItem in site.cart.get_fish():
		if fish.get_parent() == site.board:
			continue
		if c and c.order and fish.species.id == c.order.species_id:
			return fish
		if any == null:
			any = fish
	return any


## El modo construir: elegir un mueble, llevarlo a su sitio por la rejilla y ponerlo (con su sonido y la plata que
## baja en la interfaz).
func _build_events(f: int) -> void:
	var build: BuildMode = _site.get("build_mode")
	if build == null or not build.active:
		return
	for step: Array in BUILD_STEPS:
		var pick: int = step[0]
		var put: int = step[1]
		if f == pick:
			build.select_item(GameState.get_furniture(str(step[2])))
			build.ghost_rotation = int(step[5])
		if f >= pick and f < put and build.selected:
			var t := smoothstep(0.0, 1.0, float(f - pick) / float(put - pick - 8))
			build.set_ghost_center((step[3] as Vector2).lerp(step[4], minf(t, 1.0)))
		if f == put:
			build.set_ghost_center(step[4])
			build.place()
			build.cancel()
	build.message = ""
	# La tarjeta de arriba, sin el renglón del mensaje (aquí siempre vacío) y de su alto justo: con el renglón vacío y el
	# alto que tomó al abrir, le sobraba un tercio en blanco (Fase 23, la captura del modo construir).
	var ui: Variant = build.get("ui")
	if ui:
		var message: Variant = ui.get("_message")
		var panel: Variant = ui.get("_top_panel")
		if message is Label and panel is Control:
			(message as Label).visible = false
			(panel as Control).reset_size()


## La cámara (o los ojos del jugador) en el punto `t` (0 a 1) del movimiento, con arranque y frenada suaves.
func _place_camera(t: float) -> void:
	var e := smoothstep(0.0, 1.0, t)
	match str(_take.kind):
		"construir":
			var build: BuildMode = _site.get("build_mode")
			build.cam_yaw = lerpf(-28.0, 12.0, e)
			build.cam_pitch = -56.0
			build.cam_distance = lerpf(10.5, 9.2, e)
			build._update_camera()
			return
	var pos: Vector3 = _origin + (_take.from as Vector3).lerp(_take.to, e)
	var look: Vector3 = _origin + (_take.look_from as Vector3).lerp(_take.look_to, e)
	match str(_take.kind):
		"cine":
			_camera.global_position = pos
			_camera.look_at(look, Vector3.UP)
		"arriba":
			_camera.global_position = pos
			_camera.look_at(look, Vector3.FORWARD)
		"ojos":
			var player: Player = _site.get("player")
			player.velocity = Vector3.ZERO
			var dir := (look - pos).normalized()
			if bool(_take.get("third", false)):
				# En tercera persona la cámara va detrás: `from` es donde está el jugador.
				player.global_position = Vector3(pos.x, pos.y - EYE, pos.z)
			else:
				player.global_position = pos - Vector3(0, EYE, 0)
			player.rotation = Vector3(0, atan2(-dir.x, -dir.z), 0)
			player.head.rotation = Vector3(asin(clampf(dir.y, -1.0, 1.0)), 0, 0)
