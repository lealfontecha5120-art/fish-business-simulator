extends "res://tools/marketing/trailer_tomas.gd"
## Herramienta (Fase 20, P-18): las escenas de las cápsulas de Steam, armadas a propósito (no son capturas sueltas):
## - "calle": la carretilla en primer plano llena de pescado sobre hielo, el vendedor detrás, la fila de clientes y la
##   plata que sube ("+$"), con cielo y fachadas arriba para el logo;
## - "finca": el segundo acto en la noche polar: el muelle con la grúa y la flota, el fiordo y la aurora;
## - "heroe": la calle a lo ancho, para el fondo de la biblioteca (3840×1240, sin texto).
## tools/marketing/capsulas.py las recorta y les pone el logo (tools/marketing/render_logo.tscn).
## Uso (necesita pantalla o Xvfb):
##   godot --path . --resolution 2560x1440 res://tools/marketing/capture_capsula.tscn -- <escena> <archivo.png>
##   (el fondo de la biblioteca, "heroe", a 3840x1240)
##       [x y z mirar_x mirar_y mirar_z campo_de_visión]   (los números, para probar otro encuadre)

const SHOTS := {
	"calle": {"place": "barrio", "cam": Vector3(-2.9, 2.3, 6.3), "look": Vector3(0.6, 0.85, 4.9), "fov": 50.0},
	"finca": {"place": "finca_noche", "cam": Vector3(-8.0, 7.0, -46.0), "look": Vector3(-26.0, 10.0, -80.0), "fov": 58.0},
	"heroe": {"place": "barrio", "cam": Vector3(-6.2, 2.5, 5.9), "look": Vector3(2.0, 1.25, 5.3), "fov": 32.0,
		"popups": false},
}
## Cuadros para que la escena se arme (la fila llega a la carretilla) antes de la foto.
const SETTLE := 150
## Ventas que suben un poco antes de la foto: (cuadros antes de la foto, dónde (-1: sobre la carretilla; un número:
## sobre ese cliente de la fila; un punto: ahí), dinero, altura). Más bajas que en el juego para que entren en el
## encuadre.
## (Sin la de $21,30 sobre la fila: en la cápsula principal quedaba a medias detrás del logo, jurado de la Fase 20.)
const POPUPS := [[4, Vector3(1.75, 0.0, 6.25), 12.40, 1.82], [2, -1, 8.75, 1.5]]

var _shot := {}
var _file := ""
var _count := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Settings.use_tool_defaults()
	Settings.set_value("quality", Settings.Quality.ULTRA)
	var args := OS.get_cmdline_user_args()
	var shot_name := args[0] if args.size() > 0 else "calle"
	_file = args[1] if args.size() > 1 else OS.get_user_data_dir().path_join(shot_name + ".png")
	if not SHOTS.has(shot_name):
		push_error("Escena desconocida: %s (hay: %s)" % [shot_name, ", ".join(SHOTS.keys())])
		get_tree().quit(1)
		return
	_shot = (SHOTS[shot_name] as Dictionary).duplicate()
	if args.size() >= 9:
		_shot.cam = Vector3(float(args[2]), float(args[3]), float(args[4]))
		_shot.look = Vector3(float(args[5]), float(args[6]), float(args[7]))
		_shot.fov = float(args[8])
	await setup_place(str(_shot.place))
	var hud: CanvasLayer = _site.get("hud")
	if hud:
		hud.visible = false
	if _site is WorkSite:
		# El vendedor detrás de la carretilla, mirando a la fila; la pizarra de precios fuera (tapaba la carretilla).
		var site := _site as WorkSite
		site.player.set_third_person(true)
		(site.get("cart") as Node).get_node("PriceBoard").visible = false
		# La caneca de basura quedaba en primer plano en el encuadre ancho.
		var trash := site.get_node_or_null("TrashCan") as Node3D
		if trash:
			trash.visible = false
	if _site is PlantSite:
		# Sin los letreros de estado ni sus íconos, que van en el aire (como en las capturas de la finca).
		for label in _site.find_children("*", "Label3D", true, false):
			if label.get_parent() is PlantStation or label.has_meta(&"floating"):
				label.visible = false
		for view: PlantLineView in (_site as PlantSite).line_views:
			for icon in view.station_icons:
				if icon:
					icon.layers = 0
	var cam := Camera3D.new()
	cam.fov = float(_shot.fov)
	_site.add_child(cam)
	cam.make_current()
	cam.global_position = _shot.cam
	cam.look_at(_shot.look, Vector3.UP)
	ScreenFade.fade_in(0.01)


func _process(_delta: float) -> void:
	if _site == null or _shot.is_empty():
		return
	# Sin globos de texto (las ventas "+$" sí se ven), como en las tomas de cine.
	for node in get_tree().get_nodes_in_group(NpcVisuals.BUBBLE_GROUP):
		if not node is MoneyPopup:
			(node as Node3D).visible = false
	_count += 1
	# Nadie pasa pegado a la cámara (una cabeza cortada abajo en el encuadre ancho).
	var cam := get_viewport().get_camera_3d()
	if _site is WorkSite and cam:
		for c in (_site as WorkSite).spawner.customers:
			if is_instance_valid(c) and c.global_position.distance_to(cam.global_position) < 3.0:
				c.visible = false
	if _site is WorkSite:
		# La tabla trabajando (escamas en el aire) y las ventas que suben sobre la fila.
		var board: CuttingBoard = _site.get("board")
		if board.fish and board.get_current_step() == FishOrder.Step.SCALE:
			board.work(1.0 / FPS * 0.15)
		for p: Array in (POPUPS if bool(_shot.get("popups", true)) else []):
			if _count == SETTLE - int(p[0]):
				var at := (_site.get("cart") as Node3D).global_position + Vector3(0.5, 0, 0)
				if p[1] is Vector3:
					at = p[1]
				elif int(p[1]) >= 0 and int(p[1]) < _queue.size():
					at = _queue[int(p[1])].global_position
				var popup := MoneyPopup.spawn(_site, at + Vector3(0, float(p[3]), 0),
					"+" + GameState.format_money(float(p[2])))
				if popup:
					popup.font_size = roundi(popup.font_size * 1.5)
					popup.outline_size = roundi(popup.outline_size * 1.5)
		# El vendedor atiende al primero de la fila (de frente a la cámara parecía posar).
		# Solo el cuerpo (girar al jugador entero lo hace "mirar" al cliente y lo marca con el borde dorado).
		if _count >= SETTLE - 6 and not _queue.is_empty() and is_instance_valid(_queue[0]):
			var body: Node3D = (_site.get("player") as Node).get_node("Person")
			var to: Vector3 = _queue[0].global_position - body.global_position
			body.global_rotation = Vector3(0, atan2(-to.x, -to.z), 0)
	if _count == SETTLE + 1:
		get_viewport().get_texture().get_image().save_png(_file)
		print("Cápsula: ", _file)
		get_tree().quit()
