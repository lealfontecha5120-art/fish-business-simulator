class_name RenovationSite
extends DaySite
## Escena de un local en renovación (estilo House Flipper). Registra los objetos de
## la renovación, guarda el avance en GameState, paga las recompensas por tarea,
## toma las fotos de antes y después, y maneja los colores de pintura y el minijuego.

const GROUP := "renovation_site"
const PAINT_COLORS: Array[Color] = [
	Color(0.9569, 0.9373, 0.902), Color(0.5569, 0.7725, 0.902), Color(0.6196, 0.8353, 0.7216),
	Color(0.9608, 0.7725, 0.2588), Color(0.8784, 0.5412, 0.3686), Color(0.9059, 0.6471, 0.7216),
]
const PAINT_COLOR_KEYS: Array[String] = ["COLOR_BONE", "COLOR_SKY", "COLOR_MINT", "COLOR_YELLOW",
	"COLOR_TERRACOTTA", "COLOR_PINK"]
const PHOTO_DIR := "user://fotos/"
## Las fotos de una prueba rápida (F6 en el editor) o del modo moderador van aparte: nunca pisan las de la partida del
## jugador (revisión del modo moderador: al entrar a un local se tomaba la foto de "antes" sobre la suya).
const TEST_PHOTO_DIR := "user://fotos_prueba/"

@export var local_id := "local_esperanza"

var local: LocalData
var paint_color_index := 0
var build_mode: BuildMode
## Solo con la pescadería abierta: inventario (vitrinas y neveras) y clientes.
var shop_stock: ShopStock
var shop: ShopManager
var assistant: ShopAssistant
var delivery_desk: DeliveryDesk
var cleaner: ShopCleaner
var inspection: ShopInspection
## Fase 12, Paso 6: los eventos que llegan como clientes (matrimonio e influenciadora), también en la pescadería.
var shop_events: EventDirector
## Celda junto a la mesa de preparación (donde se trabaja), o null.
var prep_spot: Variant = null
## Mesa de preparación donde está la tabla (el ayudante trabaja a su lado).
var _prep_furniture: PlacedFurniture
var objects: Array[RenoObject] = []
var _completion_announced := false


func _ready() -> void:
	# Los domicilios a medio entregar se cobran antes del resumen (así el libro de cuentas los incluye).
	GameState.day_closing.connect(_on_day_closing)
	add_to_group(GROUP)
	super._ready()
	_match_door_to_wall()
	_apply_interior_look()


## El dintel y las jambas de la puerta llevan el material de la pared del frente (S1): se ven
## como parte de la pared y cambian de color cuando se pinta (no hay un marco de otro color).
func _match_door_to_wall() -> void:
	var wall := get_node_or_null("Walls/S1") as RenoPaintPanel
	if wall == null:
		return
	for path in ["Room/Lintel", "Room/DoorJambL", "Room/DoorJambR"]:
		var block := get_node_or_null(path) as GreyboxBlock
		if block and block.get_mesh_instance():
			block.get_mesh_instance().material_override = wall._material
	# Los postes de las esquinas llevan el material de la pared más cercana: entre dos paredes no
	# se ve un punto de otro color.
	var walls := get_node_or_null("Walls")
	var room := get_node_or_null("Room")
	if walls == null or room == null:
		return
	for child in room.get_children():
		var post := child as GreyboxBlock
		if post == null or not String(post.name).begins_with("Corner") or post.get_mesh_instance() == null:
			continue
		var best: RenoPaintPanel = null
		var best_d := INF
		for w in walls.get_children():
			var panel := w as RenoPaintPanel
			if panel and panel.position.distance_to(post.position + Vector3(0, 1.5, 0)) < best_d:
				best_d = panel.position.distance_to(post.position + Vector3(0, 1.5, 0))
				best = panel
		if best:
			post.get_mesh_instance().material_override = best._material


## Luz de los interiores (Paso 4): fondo de día detrás de las ventanas (no negro), tono AgX, luz de
## día que entra por cada ventana, lámparas con bombillo y pantalla, y una sonda de reflejos para
## el vidrio y el acero (desde la calidad Media).
func _apply_interior_look() -> void:
	var world_env := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env and world_env.environment:
		var env := world_env.environment.duplicate() as Environment
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.7, 0.8, 0.9)
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		env.tonemap_exposure = 1.1
		env.tonemap_white = 4.0
		env.adjustment_enabled = true
		env.adjustment_saturation = 1.12
		env.adjustment_contrast = 1.05
		env.glow_hdr_threshold = 1.2
		env.glow_intensity = 0.5
		env.set_meta(&"zone_look", true)
		world_env.environment = env
	var ceiling := get_node_or_null("Room/Ceiling") as GreyboxBlock
	# Luz de día que entra por las ventanas.
	var windows: Array[Node3D] = []
	for node in find_children("Window*", "", true, false):
		if node is Node3D and (node is GreyboxBlock or node is RenoObject):
			windows.append(node as Node3D)
	# El vidrio de las ventanas brilla un poco con el color del cielo: es lo más claro del cuarto y
	# se lee como luz de día (sin brillo parecían paneles azules pintados). El vidrio roto del local
	# abandonado no: brilla cuando se cambia (RenoObject.apply_done).
	for w in windows:
		var glass: StandardMaterial3D = null
		if w is RenoObject:
			if (w as RenoObject).done:
				glass = (w as RenoObject)._material
		elif w is GreyboxBlock and (w as GreyboxBlock).get_mesh_instance():
			var mi := (w as GreyboxBlock).get_mesh_instance()
			glass = StandardMaterial3D.new()
			glass.albedo_color = (w as GreyboxBlock).color
			mi.material_override = glass
		if glass:
			RenoObject.glow_glass(glass)
	_dress_windows(windows)
	if local and local.kind == "shop" and bool(GameState.get_property(local_id).get("completed", false)):
		_tile_walls()
	for w in windows:
		var light := OmniLight3D.new()
		light.name = "Daylight"
		var inward := Vector3.ZERO
		if ceiling:
			inward = (Vector3(ceiling.position.x, w.position.y, ceiling.position.z) - w.position).normalized()
		light.position = w.position + inward * 0.9 + Vector3(0, 0.2, 0)
		light.light_color = Color(0.86, 0.92, 1.0)
		light.light_energy = 0.55
		light.omni_range = 4.0
		light.shadow_enabled = false
		w.get_parent().add_child(light)
	# Lámparas: cable, pantalla y bombillo que brilla, colgando del techo. Van dentro del techo:
	# en el modo construir se esconden con él (si no, flotaban en el aire).
	var top := ceiling.position.y if ceiling else 3.0
	var lamp_parent: Node3D = ceiling if ceiling else self
	var mb := MeshBuilder.new()
	var bulbs := MeshBuilder.new()
	for node in get_children():
		var lamp := node as OmniLight3D
		if lamp == null or not String(lamp.name).begins_with("Lamp"):
			continue
		var p := lamp.position
		mb.add_cylinder(0.008, top - p.y - 0.12, Vector3(p.x, (top + p.y + 0.12) * 0.5, p.z), Palette.color("hierro"))
		mb.add_cone(0.05, 0.22, 0.16, p + Vector3(0, 0.1, 0), Palette.color("verde_colonial"))
		bulbs.add_sphere(0.06, p, Color(1.0, 0.95, 0.85), Vector3.ONE, 10, 5)
	if not mb.is_empty():
		var fixtures := mb.commit_to(lamp_parent, "LampFixtures")
		fixtures.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fixtures.global_transform = global_transform
		var glow := StandardMaterial3D.new()
		glow.vertex_color_use_as_albedo = true
		glow.emission_enabled = true
		glow.emission = Color(1.0, 0.9, 0.7)
		glow.emission_energy_multiplier = 2.5
		var lit := bulbs.commit_to(lamp_parent, "LampBulbs", glow)
		lit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lit.global_transform = global_transform
	# Luz suave bajo el techo: el techo y lo alto de las paredes no quedan grises.
	if ceiling:
		var fill := OmniLight3D.new()
		fill.name = "CeilingFill"
		fill.light_color = Color(1.0, 0.96, 0.9)
		fill.light_energy = 0.35
		fill.omni_range = maxf(ceiling.size.x, ceiling.size.z) * 0.75
		fill.shadow_enabled = false
		lamp_parent.add_child(fill)
		fill.global_position = to_global(Vector3(ceiling.position.x, top - 0.35, ceiling.position.z))
	# Sonda de reflejos del cuarto (vidrio de las vitrinas, acero de las mesas).
	if ceiling:
		var probe := ReflectionProbe.new()
		probe.name = "RoomReflections"
		probe.size = Vector3(ceiling.size.x, top, ceiling.size.z)
		probe.position = Vector3(ceiling.position.x, top * 0.5, ceiling.position.z)
		probe.box_projection = true
		probe.interior = true
		probe.intensity = 0.7
		probe.update_mode = ReflectionProbe.UPDATE_ONCE
		probe.add_to_group("reflection_probe")
		probe.visible = Settings.reflections_on()
		add_child(probe)
	# El ambiente del interior se arma después de aplicar la calidad del día: se vuelve a aplicar
	# para que tenga su oclusión (Media) y su luz rebotada (Alta) desde que se abre.
	Settings.apply_world_quality()


## Zócalo de azulejo y afiches en la pescadería (G5 y G7; n.º 8 de G0: parecía una caja blanca vacía): hasta
## 1,2 m de alto, azulejo blanco con juntas grises y una franja turquesa arriba, en cada tramo de pared (no en la
## puerta), y dos afiches de pescado en la pared del fondo. Una malla, solo dibujo.
const TILE_HEIGHT := 1.2
const TILE_SIZE := 0.2


func _tile_walls() -> void:
	var walls := get_node_or_null("Walls")
	if walls == null:
		return
	var mb := MeshBuilder.new()
	var white := Palette.color("cal_blanca")
	var joint := Palette.color("zinc").lightened(0.25)
	var trim := Palette.color("turquesa")
	var back_wall_z := 0.0
	for node in walls.get_children():
		var panel := node as RenoPaintPanel
		if panel == null:
			continue
		var c := to_local(panel.global_position)
		var size: Vector3 = panel.size
		var along_x := size.x >= size.z
		var length := size.x if along_x else size.z
		# Cara de adentro: hacia el centro del cuarto.
		var inward := Vector3(0, 0, -signf(c.z)) if along_x else Vector3(-signf(c.x), 0, 0)
		var face := c + inward * ((size.z if along_x else size.x) * 0.5 + 0.006)
		var u := Vector3.RIGHT if along_x else Vector3.BACK
		var rot := Vector3(0, 0, 0) if along_x else Vector3(0, PI * 0.5, 0)
		var base := Vector3(face.x, 0.0, face.z)
		mb.add_box(Vector3(length, TILE_HEIGHT, 0.008), base + Vector3(0, TILE_HEIGHT * 0.5, 0), white, rot)
		mb.add_box(Vector3(length, 0.07, 0.016), base + Vector3(0, TILE_HEIGHT + 0.035, 0) + inward * 0.004, trim, rot)
		var rows := int(TILE_HEIGHT / TILE_SIZE)
		for r in range(1, rows):
			mb.add_box(Vector3(length, 0.008, 0.01), base + Vector3(0, r * TILE_SIZE, 0) + inward * 0.002, joint, rot)
		var cols := int(length / TILE_SIZE)
		for k in range(1, cols):
			mb.add_box(Vector3(0.008, TILE_HEIGHT, 0.01), base + u * (-length * 0.5 + k * TILE_SIZE) + Vector3(0, TILE_HEIGHT * 0.5, 0)
				+ inward * 0.002, joint, rot)
		if along_x and c.z < back_wall_z:
			back_wall_z = c.z
			mb.set_meta(&"back_face", face.z)
	# Dos afiches en la pared del fondo: marco, fondo de color y un pescado.
	if mb.has_meta(&"back_face"):
		var z := float(mb.get_meta(&"back_face")) + 0.01
		var colors: Array[Color] = [Palette.color("azul_cielo"), Palette.color("coral")]
		var fish: Array[Color] = [Palette.color("naranja_pez"), Palette.color("azul_anil")]
		for i in 2:
			var x := -2.2 + i * 4.4
			mb.add_box(Vector3(0.74, 0.54, 0.02), Vector3(x, 1.95, z), Palette.color("madera_oscura"))
			mb.add_box(Vector3(0.66, 0.46, 0.02), Vector3(x, 1.95, z + 0.006), colors[i])
			mb.add_sphere(1.0, Vector3(x - 0.04, 1.95, z + 0.018), fish[i], Vector3(0.2, 0.09, 0.006), 10, 4)
			mb.add_prism(Vector3(0.12, 0.14, 0.006), Vector3(x + 0.21, 1.95, z + 0.018), fish[i], Vector3(0, 0, -PI * 0.5))
			mb.add_sphere(0.016, Vector3(x - 0.17, 1.97, z + 0.022), white, Vector3.ONE, 6, 3)
	if not mb.is_empty():
		var tiles := mb.commit_to(self, "WallTiles")
		tiles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Marco, travesaños, alféizar y dos reflejos en el vidrio de cada ventana (G7): antes eran rectángulos
## celestes planos que parecían calcomanías. Todo en dos mallas por cuarto (madera y reflejos).
func _dress_windows(windows: Array[Node3D]) -> void:
	var wood := MeshBuilder.new()
	var shine := MeshBuilder.new()
	var room_center := Vector3.ZERO
	var ceiling := get_node_or_null("Room/Ceiling") as Node3D
	if ceiling:
		room_center = to_local(ceiling.global_position)
	var frame_color := Palette.color("madera_clara")
	for w in windows:
		var size: Vector3 = w.get("size") if w.get("size") is Vector3 else Vector3.ZERO
		if size == Vector3.ZERO:
			continue
		var c := to_local(w.global_position)
		# La ventana es delgada en X o en Z: ese es el lado de la pared.
		var along_x := size.x >= size.z
		var width := size.x if along_x else size.z
		var height := size.y
		var u := Vector3.RIGHT if along_x else Vector3.BACK
		var n := Vector3.BACK if along_x else Vector3.RIGHT
		var to_room := room_center - c
		if (to_room.z if along_x else to_room.x) < 0.0:
			n = -n
		var basis := Basis(u, Vector3.UP, n)
		if basis.determinant() < 0.0:
			u = -u
			basis = Basis(u, Vector3.UP, n)
		var rot := basis.get_euler()
		var t := 0.07  # grueso del marco
		var d := 0.1  # cuánto sale de la pared hacia el cuarto
		for side: float in [-1.0, 1.0]:
			wood.add_box(Vector3(width + 2.0 * t, t, d), c + Vector3.UP * side * (height + t) * 0.5 + n * d * 0.4, frame_color, rot)
			wood.add_box(Vector3(t, height, d), c + u * side * (width + t) * 0.5 + n * d * 0.4, frame_color, rot)
		# Travesaños en cruz (cuatro vidrios) y el alféizar.
		wood.add_box(Vector3(0.035, height, 0.035), c + n * 0.03, frame_color, rot)
		wood.add_box(Vector3(width, 0.035, 0.035), c + n * 0.03, frame_color, rot)
		wood.add_box(Vector3(width + 0.24, 0.05, 0.2), c - Vector3.UP * (height * 0.5 + t + 0.025) + n * 0.1,
			frame_color.darkened(0.12), rot)
		# Dos reflejos diagonales, claros, en los vidrios de la izquierda.
		for k in 2:
			var stripe := Vector3(0.05 if k == 0 else 0.03, height * (0.32 if k == 0 else 0.22), 0.004)
			var at := c + u * (-width * (0.3 if k == 0 else 0.19)) + Vector3.UP * height * 0.12 + n * 0.022
			shine.add_box(stripe, at, Color(1, 1, 1), (basis * Basis(Vector3.BACK, 0.62)).get_euler())
	if not wood.is_empty():
		var frames := wood.commit_to(self, "WindowFrames")
		frames.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not shine.is_empty():
		var glow := StandardMaterial3D.new()
		glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		glow.albedo_color = Color(0.95, 0.98, 1.0)
		var lit := shine.commit_to(self, "WindowShine", glow)
		lit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _claim_location() -> void:
	local = GameState.get_local(local_id)
	if not GameState.owns_local(local_id):
		# Escena abierta directamente (F6 o pruebas): el local se da por comprado
		# (igual que al comprarlo: si viene listo, queda listo para amoblar).
		var p := GameState.get_property(local_id)
		p["owned"] = true
		if local.condition == "ready":
			p["completed"] = true
	if GameState.activity != local_id or GameState.activity_mode == "":
		GameState.activity_mode = "home" if local.kind == "home" else "renovate"
	GameState.activity = local_id
	if GameState.is_shop_open():
		GameState.zone_id = local.zone_id


func is_current_location() -> bool:
	# Si cambia de pescadería abierta a amoblar (o al revés), la escena se vuelve a cargar.
	return GameState.activity == local_id and GameState.is_shop_open() == (shop_stock != null)


func _create_menus() -> Dictionary:
	return {"reno_board": RenovationBoardMenu.new(), "minigame": TimingMinigame.new(), "wholesale": WholesaleMenu.new(),
		"prices": PriceMenu.new(), "staff": StaffMenu.new()}


func _prepare_day() -> void:
	if build_mode == null:
		build_mode = BuildMode.new()
		build_mode.name = "BuildMode"
		add_child(build_mode)
		build_mode.setup(self)
		build_mode.exited.connect(_on_build_exited)
	if objects.is_empty():
		for node in get_tree().get_nodes_in_group("reno_object"):
			if is_ancestor_of(node):
				var o := node as RenoObject
				o.site = self
				objects.append(o)
	var paint: Dictionary = GameState.get_property(local_id).get("paint", {})
	# Un local terminado se ve terminado aunque su lista de tareas no lo diga (el modo moderador abre la pescadería
	# sin pasar por la obra; en una partida normal, terminado ya quiere decir todo hecho y pintado).
	var completed := bool(GameState.get_property(local_id).get("completed", false))
	for o in objects:
		if completed or GameState.is_task_object_done(local_id, o.task, o.get_object_id()):
			o.apply_done()
		if o is RenoPaintPanel and paint.has(o.get_object_id()):
			(o as RenoPaintPanel).set_paint(int(paint[o.get_object_id()]))
		elif o is RenoPaintPanel and completed:
			(o as RenoPaintPanel).set_paint(0)
	_completion_announced = GameState.get_property(local_id).completed
	_update_cobwebs()
	# Los muebles y el piso van al final, para que el piso nuevo también pinte las baldosas.
	build_mode.load_saved()
	for p in build_mode.placed:
		p.site = self
	if GameState.is_shop_open():
		_setup_shop()
	elif shop_stock:
		_teardown_shop()


# --- Pescadería abierta ---------------------------------------------------

## Un día de "Amoblar" o "Renovar" después de un día de pescadería en el mismo local: se quitan
## clientes, inventario, teléfono, empleados, domicilios e inspección (el inventario ya quedó
## guardado al cerrar el día anterior).
func _teardown_shop() -> void:
	for node: Node in [shop, shop_stock, assistant, delivery_desk, cleaner, inspection, get_node_or_null("Phone")]:
		if node and is_instance_valid(node):
			node.queue_free()
	shop = null
	shop_stock = null
	assistant = null
	delivery_desk = null
	cleaner = null
	inspection = null
	_prep_furniture = null
	prep_spot = null
	(menus["wholesale"] as WholesaleMenu).cart = null
	for p in build_mode.placed:
		p.stock = null

func _setup_shop() -> void:
	if shop_stock == null:
		shop_stock = ShopStock.new()
		shop_stock.name = "ShopStock"
		add_child(shop_stock)
		shop_stock.add_child(CuttingBoard.create_standalone())
		var phone := ShopPhone.create()
		add_child(phone)
		var board_node := get_node_or_null("TaskBoard") as Node3D
		if board_node:
			phone.global_position = board_node.global_position + Vector3(1.3, 0, 0)
		shop = ShopManager.new()
		shop.name = "ShopManager"
		add_child(shop)
		shop.setup(self, shop_stock)
		(menus["wholesale"] as WholesaleMenu).cart = shop_stock
		inspection = ShopInspection.new()
		inspection.name = "ShopInspection"
		add_child(inspection)
		inspection.setup(self, shop, shop_stock)
		shop_events = EventDirector.new()
		shop_events.name = "ShopEvents"
		shop_events.spawner = shop
		shop_events.cart = shop_stock
		add_child(shop_events)
		(shop_stock.get_node("CuttingBoard") as CuttingBoard).step_done.connect(_on_prep_step)
	shop.clear_all()
	_refresh_shop_layout(GameState.get_property(local_id).get("stock", {}))
	inspection.start_day(GameState.get_property(local_id).get("messes", []))
	refresh_staff()


## Escamar o eviscerar en el local puede ensuciar el piso junto a la mesa.
func _on_prep_step(step: int) -> void:
	if inspection:
		var near: Vector3 = prep_spot if prep_spot != null else player.global_position
		inspection.on_prep_step(step, near)


func _on_assistant_prepared(steps: Array) -> void:
	for step in steps:
		_on_prep_step(step)


## Coloca la tabla sobre la primera mesa de preparación, calcula los espacios del inventario
## y la rejilla para caminar. Se llama al empezar el día y al salir del modo construir.
func _refresh_shop_layout(stock_state: Dictionary) -> void:
	var board := shop_stock.get_node("CuttingBoard") as CuttingBoard
	_prep_furniture = null
	for p in build_mode.placed:
		p.stock = shop_stock
		if p.data.functions.has("prep") and p.data.shape == FurnitureData.Shape.COUNTER:
			board.global_position = Vector3(p.center.x, p.data.height, p.center.y)
			board.rotation = Vector3(0, -p.rotation_steps * PI * 0.5, 0)
			_prep_furniture = p
	shop_stock.setup_from(build_mode.placed)
	shop_stock.import_state(stock_state)
	# Si ya no hay mesa de preparación, el pescado de la tabla vuelve al inventario (o al piso,
	# donde se puede recoger, si no cabe). Si hay mesa, se queda en la tabla.
	if _prep_furniture == null and board.fish:
		var leftover := board.take_fish()
		if not shop_stock.store_fish(leftover):
			leftover.collision_layer = 4
			leftover.freeze = false
			leftover.global_position = player.global_position + Vector3(0, 1.0, 0)
	shop.rebuild_grid()
	prep_spot = shop._spot_next_to(_prep_furniture) if _prep_furniture else null
	_place_assistant()
	if cleaner:
		cleaner.home = _cleaner_home()
		cleaner.return_home()


## Crea o quita a los empleados según quién está contratado (pescadería abierta).
func refresh_staff() -> void:
	if not GameState.is_shop_open() or shop_stock == null:
		return
	# Fase 18: solo el que vino hoy (al que no se pudo pagar no viene).
	var wants_assistant := GameState.has_working_role(EmployeeData.Role.ASSISTANT)
	if wants_assistant and assistant == null:
		assistant = ShopAssistant.new()
		assistant.name = "Assistant"
		for id in GameState.employees:
			var e := GameState.get_employee(id)
			if e.role == EmployeeData.Role.ASSISTANT:
				assistant.data = e
		assistant.manager = shop
		assistant.stock = shop_stock
		assistant.board = shop_stock.get_node("CuttingBoard") as CuttingBoard
		assistant.player = player
		assistant.fish_prepared.connect(_on_assistant_prepared)
		add_child(assistant)
		_place_assistant()
	elif not wants_assistant and assistant:
		assistant.put_away()
		assistant.queue_free()
		assistant = null
	var wants_courier := GameState.has_working_role(EmployeeData.Role.COURIER)
	if wants_courier and delivery_desk == null:
		delivery_desk = DeliveryDesk.create()
		delivery_desk.stock = shop_stock
		add_child(delivery_desk)
		var board_node := get_node_or_null("TaskBoard") as Node3D
		if board_node:
			# Debajo del tablero, pegada a la pared (mirando hacia adentro del local).
			var inward := -board_node.global_transform.basis.z
			if inward.dot(Vector3(-board_node.global_position.x, 0, -board_node.global_position.z)) < 0.0:
				inward = -inward
			delivery_desk.global_position = Vector3(board_node.global_position.x, 0.0, board_node.global_position.z) \
				+ Vector3(inward.x, 0, inward.z).normalized() * 0.4
	elif not wants_courier and delivery_desk:
		delivery_desk.queue_free()
		delivery_desk = null
	var wants_cleaner := GameState.has_working_role(EmployeeData.Role.CLEANER)
	if wants_cleaner and cleaner == null:
		cleaner = ShopCleaner.new()
		cleaner.name = "Cleaner"
		for id in GameState.employees:
			var e := GameState.get_employee(id)
			if e.role == EmployeeData.Role.CLEANER:
				cleaner.data = e
		cleaner.manager = shop
		cleaner.inspection = inspection
		add_child(cleaner)
		cleaner.home = _cleaner_home()
		cleaner.global_position = cleaner.home
	elif not wants_cleaner and cleaner:
		cleaner.queue_free()
		cleaner = null


## Donde espera el aseador: una casilla libre un poco hacia adentro desde la puerta.
func _cleaner_home() -> Vector3:
	var room_center := Vector3((local.room_min.x + local.room_max.x) * 0.5, 0.0, (local.room_min.y + local.room_max.y) * 0.5)
	var inward := room_center - Vector3(shop.entrance.x, 0.0, shop.entrance.z)
	for dist in [1.4, 1.0, 1.8, 2.4, 0.6]:
		var spot: Vector3 = Vector3(shop.entrance.x, 0.0, shop.entrance.z) + inward.normalized() * dist
		for side in [0.0, 0.8, -0.8, 1.6, -1.6]:
			var p: Vector3 = spot + inward.normalized().cross(Vector3.UP) * side
			if not shop.grid.is_point_solid(shop.cell_of(p)):
				return shop.world_of(shop.cell_of(p))
	return Vector3(shop.entrance.x, 0.0, shop.entrance.z)


## El ayudante se para junto a la mesa de preparación (en una celda por donde se puede caminar).
func _place_assistant() -> void:
	if assistant == null:
		return
	var spot: Variant = prep_spot
	if spot == null:
		spot = shop.register_spot if shop.register_spot != null else Vector3(local.entrance.x, 0, local.entrance.y)
	assistant.position = Vector3((spot as Vector3).x, 0.0, (spot as Vector3).z)
	var board := shop_stock.get_node("CuttingBoard") as Node3D
	var look := Vector3(board.global_position.x, 0.0, board.global_position.z)
	if look.distance_to(assistant.position) > 0.05:
		assistant.look_at(look, Vector3.UP)


func _on_build_exited() -> void:
	if shop_stock:
		_refresh_shop_layout(shop_stock.export_state())


## Termina el día antes de tiempo (dormir en la cama de la casa o desde el tablero).
func end_day_early() -> void:
	if GameState.day_running:
		GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)


func _on_day_started() -> void:
	if not GameState.get_property(local_id).has("photo_before"):
		capture_photo.call_deferred("before")
	# Fase 18: los sueldos se pagaron al empezar el día; el que no se pudo pagar no viene hoy.
	if GameState.is_shop_open() and shop_stock:
		refresh_staff()


func _on_day_closing() -> void:
	if delivery_desk and is_current_location():
		delivery_desk.settle_day_end()


func _collect_day_end(summary: Dictionary) -> void:
	summary["renovation"] = GameState.renovation_progress(local_id)
	if shop_stock:
		if assistant:
			assistant.put_away()
		var held := player.interactor.held_item
		if held:
			player.interactor.drop()
			if held is FishItem and not shop_stock.store_fish(held):
				held.queue_free()
		var board := shop_stock.get_node("CuttingBoard") as CuttingBoard
		var on_board := board.take_fish()
		if on_board and not shop_stock.store_fish(on_board):
			on_board.queue_free()
		GameState.get_property(local_id)["stock"] = shop_stock.export_state()
		if inspection:
			GameState.get_property(local_id)["messes"] = inspection.export_messes()
		summary["leftover"] = shop_stock.get_fish().size()
		summary["leftover_value"] = Economy.stock_value(shop_stock.get_fish())


# --- Objetos -----------------------------------------------------------

func on_object_done(o: RenoObject) -> void:
	_update_cobwebs()
	var reward := GameState.mark_task_object_done(local_id, o.task, o.get_object_id())
	if reward > 0.0:
		GameState.report(tr("RENO_TASK_DONE") % [tr(LocalData.TASK_KEYS[o.task]), GameState.format_money(reward)])
	_check_completion()


func on_panel_painted(panel: RenoPaintPanel, first_time: bool) -> void:
	var p := GameState.get_property(local_id)
	var paint: Dictionary = p.get("paint", {})
	paint[panel.get_object_id()] = panel.color_index
	p["paint"] = paint
	if first_time:
		panel.apply_done()
		on_object_done(panel)


var _cobwebs: MeshInstance3D


## Telarañas en las esquinas altas del local mientras quede suciedad por limpiar (Paso 3).
func _update_cobwebs() -> void:
	var dirty := not bool(GameState.get_property(local_id).get("completed", false)) \
		and objects.any(func(o: RenoObject) -> bool: return o.task == "dirt" and not o.done)
	if dirty and _cobwebs == null:
		_cobwebs = _build_cobwebs()
	if _cobwebs:
		_cobwebs.visible = dirty


func _build_cobwebs() -> MeshInstance3D:
	var ceiling := get_node_or_null("Room/Ceiling") as GreyboxBlock
	if ceiling == null:
		return null
	var mb := MeshBuilder.new()
	var hx := ceiling.size.x * 0.5 - 0.25
	var hz := ceiling.size.z * 0.5 - 0.25
	var y := ceiling.position.y - 0.03
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var corner := Vector3(ceiling.position.x + sx * hx, y, ceiling.position.z + sz * hz)
			var a := corner + Vector3(-sx * 0.7, -0.12, 0)
			var b := corner + Vector3(0, -0.12, -sz * 0.7)
			var low := corner + Vector3(-sx * 0.12, -0.6, -sz * 0.12)
			var ends: Array[Vector3] = [a, a.lerp(low, 0.5), low, b.lerp(low, 0.5), b]
			for e in ends:
				_thread(mb, corner, e)
			for t: float in [0.4, 0.75]:
				for i in ends.size() - 1:
					_thread(mb, corner.lerp(ends[i], t), corner.lerp(ends[i + 1], t))
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.93, 0.93, 0.9, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var mi := mb.commit_to(self, "Cobwebs", mat)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Polvo que flota en el aire del local sucio (se va con las telarañas, Paso 6).
	mi.add_child(AmbientFx.dust(Vector3(ceiling.position.x, ceiling.position.y * 0.5, ceiling.position.z),
		Vector3(hx, ceiling.position.y * 0.4, hz)))
	return mi


static func _thread(mb: MeshBuilder, from: Vector3, to: Vector3) -> void:
	var d := to - from
	var box := BoxMesh.new()
	box.size = Vector3(0.006, 0.006, d.length())
	var up := Vector3.UP if absf(d.normalized().dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	mb.add(box, Transform3D(Basis.looking_at(d.normalized(), up), (from + to) * 0.5), Color.WHITE)


func _check_completion() -> void:
	if _completion_announced or GameState.renovation_progress(local_id) < 1.0:
		return
	_completion_announced = true
	GameState.report(tr("RENO_COMPLETE"))
	capture_photo.call_deferred("after")


## Una pared se puede pintar cuando sus manchas y grietas ya están arregladas.
func is_panel_clean(panel_id: String) -> bool:
	for o in objects:
		if o.panel_id == panel_id and not o is RenoPaintPanel and not o.done:
			return false
	return true


func cycle_paint_color(step: int) -> void:
	paint_color_index = wrapi(paint_color_index + step, 0, PAINT_COLORS.size())
	hud.show_toast(tr("RENO_COLOR_SELECTED") % tr(PAINT_COLOR_KEYS[paint_color_index]), 1.5, false, true)


func open_minigame(o: RenoObject) -> void:
	(menus["minigame"] as TimingMinigame).start_for(o)


## Cuántos objetos de cada tarea hay en la escena (para revisar contra LocalData).
func count_objects_by_task() -> Dictionary:
	var counts := {}
	for o in objects:
		counts[o.task] = int(counts.get(o.task, 0)) + 1
	return counts


func remaining_of(task: String) -> int:
	var n := 0
	for o in objects:
		if o.task == task and not o.done:
			n += 1
	return n


func _shop_objective() -> String:
	if not shop.is_open():
		return tr("GOAL_SHOP_NO_ROUTE")
	if shop.get_haggling_customer():
		return tr("GOAL_HAGGLE")
	var front := shop.get_front_customer()
	if front and front.staff_claimed:
		return tr("GOAL_SHOP_ASSISTANT")
	var board := shop_stock.get_node("CuttingBoard") as CuttingBoard
	var order := shop.get_front_order()
	if board.fish:
		if board.needs_work():
			return tr("GOAL_WORK")
		if order and board.fish.is_ready_for(order):
			return tr("GOAL_TAKE_READY")
	var held := player.interactor.held_item
	if held is FishItem and order and (held as FishItem).is_ready_for(order):
		return tr("GOAL_DELIVER_SHOP")
	if shop_stock.get_fish().is_empty() and board.fish == null:
		return tr("GOAL_SHOP_CALL")
	if order:
		return tr("GOAL_SHOP_ORDER") % order.get_text(self)
	if delivery_desk and not delivery_desk.orders.is_empty():
		# El domicilio que ya está preparando el ayudante no se le pide al jugador (Paso 7).
		var helping: Dictionary = assistant.delivery if assistant else {}
		var next := delivery_desk.most_urgent(helping)
		if next.is_empty():
			return tr("GOAL_SHOP_ASSISTANT_DELIVERY") % delivery_desk.order_text(helping)
		return tr("GOAL_SHOP_DELIVERY") % delivery_desk.order_text(next)
	if inspection and not inspection.get_messes().is_empty():
		# Con aseador no hace falta que el jugador limpie.
		if cleaner:
			return tr("GOAL_SHOP_CLEANER") % inspection.get_messes().size()
		return tr("GOAL_SHOP_CLEAN") % inspection.get_messes().size()
	return tr("GOAL_SHOP_WAIT")


# --- Fotos de antes y después -------------------------------------

func photo_path(kind: String) -> String:
	return photo_dir() + "%s_%s.png" % [local_id, kind]


## La carpeta de las fotos: la de siempre o, en una prueba rápida o el modo moderador, una aparte.
static func photo_dir() -> String:
	return TEST_PHOTO_DIR if GameState.quick_test else PHOTO_DIR


## Toma una foto del local desde el punto $PhotoSpot y la guarda en user://fotos/.
func capture_photo(kind: String) -> void:
	if DisplayServer.get_name() == "headless" or not has_node("PhotoSpot"):
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(photo_dir()))
	var viewport := SubViewport.new()
	viewport.size = Vector2i(640, 360)
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	var camera := Camera3D.new()
	viewport.add_child(camera)
	add_child(viewport)
	camera.global_transform = ($PhotoSpot as Node3D).global_transform
	camera.fov = 70.0
	camera.cull_mask &= ~Player.BODY_VISUAL_LAYER  # sin el jugador en la foto
	camera.current = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	if image and not image.is_empty():
		image.save_png(photo_path(kind))
		GameState.get_property(local_id)["photo_" + kind] = photo_path(kind)
	viewport.queue_free()


static func load_photo(path: String) -> Texture2D:
	if path == "" or not FileAccess.file_exists(path):
		return null
	var image := Image.load_from_file(path)
	return ImageTexture.create_from_image(image) if image else null


# --- Pistas -------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("build_mode") and build_mode and not build_mode.active:
		if build_mode.can_build():
			build_mode.enter()
		else:
			hud.show_toast(tr("BUILD_NOT_YET"), 2.5, false, true)
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)


## En la pescadería también se explica la primera vez que se daña un pescado (revisión 2 del Paso 2:
## solo la calle lo explicaba).
func _on_objective_tick() -> void:
	super._on_objective_tick()
	if shop_stock and GameState.day_running \
			and shop_stock.get_fish().any(func(f: FishItem) -> bool: return f.get_quality() == Economy.Quality.BAD):
		GameState.hint_once("spoiled")


func get_objective_text() -> String:
	if shop:
		return _shop_objective()
	var p := GameState.get_property(local_id)
	if local.kind == "home":
		return tr("GOAL_HOME_BED") if not GameState.home_has_bed(local_id) else tr("GOAL_HOME")
	if p.completed and p.owned:
		var r := GameState.shop_readiness(local_id)
		if r.ready:
			return tr("GOAL_SHOP_READY")
		var missing: PackedStringArray = []
		for fn in ["cold", "display", "prep", "register", "sink"]:
			if int(r[fn]) < 1:
				missing.append(tr(FurnitureData.FUNCTION_KEYS[fn]))
		return tr("GOAL_BUILD") % ", ".join(missing)
	if p.completed:
		return tr("GOAL_RENO_COMPLETE")
	for task in LocalData.TASKS:
		var left := remaining_of(task)
		if left > 0:
			var total := int(local.task_counts.get(task, 0))
			var text := tr("GOAL_RENO_NEXT") % [tr(LocalData.TASK_KEYS[task]), total - left, total]
			if task == "paint":
				text += "\n" + tr("GOAL_RENO_PAINT_HINT")
			return text
	return ""
