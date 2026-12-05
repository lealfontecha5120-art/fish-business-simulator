class_name PlantSite
extends DaySite
## La finca en Noruega (acto 2, Fase 13): el galpón con la banda de cada línea, el cuarto frío, el patio de carga
## con el camión, la oficina y la cabaña. Mientras corre el día avanza el modelo de la planta (GameState.plant) y
## lo dibuja (PlantLineView). El jugador trabaja las estaciones a mano, ayuda a la máquina con su minijuego, compra
## operarios y mejoras en el tablero de cada línea y abre la línea siguiente en su puerta. Tab abre la oficina (la
## empresa y las pescaderías de Colombia) en vez del mapa de la ciudad.

const LINE_Z: Array[float] = [-1.5, -7.5]
## Dónde está cada línea (Fase 14): las dos del galpón, las dos de la nave (detrás), las dos de la planta con muelle
## (a la izquierda) y las dos del complejo (detrás de la planta).
const LINE_POS: Array[Vector3] = [Vector3(0, 0, -1.5), Vector3(0, 0, -7.5), Vector3(0, 0, -23.5), Vector3(0, 0, -29.5),
	Vector3(-30, 0, -1.5), Vector3(-30, 0, -7.5), Vector3(-30, 0, -23.5), Vector3(-30, 0, -29.5)]
## Fase 14: los edificios de las etapas 2 a 4 y el portón con el precio de cada uno (hasta comprarlo).
var stage_buildings := {}
var stage_gates := {}
## Fase 14: la velocidad del juego en la finca (×1, ×2 o ×3, desde la oficina): apura la planta y el reloj.
var game_speed := 1.0
## La planta con la que se armó la escena (Fase 15: al vender la empresa hay otra y la finca se vuelve a armar).
var _built_for: Plant
## Fase 15: la aurora de la noche polar (y la luz más baja ese tiempo).
var aurora: MeshInstance3D
## Fase 16: el montacargas del surtidor y las gaviotas del muelle.
var forklift: Forklift
var gulls: Birds
var _sun_energy := -1.0
## Cómo estaba el cielo antes de la noche polar (para volver): [brillo del cielo, luz ambiente, luz y color de la neblina].
var _sky_before: Array = []
## La noche polar: cuánto queda del sol, del cielo, de la luz ambiente y de la neblina (que toma un azul de crepúsculo).
## Las naves tienen sus lámparas: adentro se sigue viendo todo.
const POLAR_SUN := 0.3
const POLAR_SKY := 0.08
const POLAR_AMBIENT := 0.45
const POLAR_FOG := 0.12
const POLAR_FOG_COLOR := Color(0.45, 0.55, 0.85)
## Fase 15: los barcos, las jaulas y el barco de carga en el fiordo (se rehacen cuando cambia cuántos hay) y los
## letreros del muelle y de la exportadora (abren la oficina, donde se compran).
var fleet_root: Node3D
var _fleet_counts := Vector3i(-1, -1, -1)
var fleet_spots: Array[PlantSpot] = []
## Fase 14: la vista desde arriba (B en la finca) y su cámara.
var top_camera: Camera3D
var top_view := false
## El camión, estacionado en el patio de carga con la parte de atrás hacia el portón del galpón.
const TRUCK_DOCK := Vector3(16.6, 0, -4.5)
const TRUCK_AWAY := Vector3(48.0, 0, -4.5)
## Segundos que tarda en salir del patio y en volver (el resto del viaje no se ve).
const TRUCK_DRIVE := 3.0
## Si el camión tiene las puertas de atrás abiertas (en el muelle).
var _truck_doors_open := false

var line_views: Array[PlantLineView] = []
var truck: Node3D
var truck_spot: PlantSpot
var office: PlantSpot
var cabin: PlantSpot
var gauge: MachineGauge
var world_parts := {}
## Ventas de hoy que ya se celebraron con su aviso (la primera caja de la partida tiene uno especial).
var _first_sale_announced := false


func _ready() -> void:
	# El jugador empieza cada mañana frente a la recepción de la línea 1, mirando la banda.
	player_spawn = Vector3(-7.6, 0.2, 1.3)
	player_spawn_yaw_degrees = 0.0
	if not GameState.game_active:
		GameState.new_game()
		_start_quick_test_if_editor()
	_claim_location()
	world_parts = FincaBuilder.build(self)
	office = world_parts["office"]
	cabin = world_parts["cabin"]
	office.text_func = func() -> String: return tr("PLANT_PROMPT_OFFICE")
	office.use_func = func() -> void: open_menu("office")
	cabin.text_func = func() -> String: return tr("PROMPT_SLEEP") if GameState.day_running else ""
	cabin.use_func = end_day_early
	for li in GameState.lines_data.size():
		var view := PlantLineView.new()
		view.position = LINE_POS[li] if li < LINE_POS.size() else Vector3(0, 0, -6.0 * li)
		add_child(view)
		view.setup(self, li)
		view.board.text_func = func() -> String: return tr("PLANT_PROMPT_BOARD")
		view.board.use_func = open_board.bind(li)
		view.cold_spot.text_func = _cold_text.bind(li)
		line_views.append(view)
	for st in [2, 3, 4, 5, 6]:
		stage_buildings[st] = FincaBuilder.stage_building(self, st)
		stage_gates[st] = _build_gate(st)
	# Fase 15 (rendimiento): las piezas fijas de los edificios (paredes, pisos, columnas, frentes) en pocas mallas, como
	# en la calle (D-066); los techos quedan aparte (la vista desde arriba los esconde).
	StaticMerger.merge_greybox(self)
	fleet_root = Node3D.new()
	fleet_root.name = "Fleet"
	add_child(fleet_root)
	for st in [5, 6]:
		fleet_spots.append(_build_fleet_spot(st))
	_on_plant_changed()
	_build_truck()
	forklift = Forklift.new()
	add_child(forklift)
	forklift.visible = GameState.plant != null and GameState.plant.forklift
	gulls = Birds.build(self, "finca", player)
	var gauge_layer := CanvasLayer.new()
	gauge_layer.layer = 5
	add_child(gauge_layer)
	gauge = MachineGauge.new()
	gauge_layer.add_child(gauge)
	super._ready()
	GameState.plant_changed.connect(_on_plant_changed)
	_connect_plant()
	_built_for = GameState.plant
	# Fase 15: vender la empresa y la escena del final guardan la partida enseguida (como comprar la finca).
	var summary: DaySummary = menus["summary"]
	(menus["sell"] as SellCompanyMenu).save_now = func() -> void: summary.day_saved = _save_finished_day()
	(menus["ending"] as EndingMenu).save_now = func() -> void: summary.day_saved = _save_finished_day()


## En la finca no hay mapa de la ciudad: no se viaja ni se compran locales en Colombia (revisión ronda 2).
func open_menu(menu_name: String) -> void:
	if menu_name == "map":
		return
	super.open_menu(menu_name)


func _exit_tree() -> void:
	super._exit_tree()
	# La velocidad del juego es solo de la finca (Fase 14).
	GameState.time_speed = 1.0
	if GameState.plant and GameState.plant.sold.is_connected(_on_sold):
		GameState.plant.sold.disconnect(_on_sold)


## Abierta directamente (desde el editor o una prueba) sin estar en el acto 2: una finca nueva.
func _claim_location() -> void:
	if not GameState.is_plant():
		GameState.enter_plant_directly()


func is_current_location() -> bool:
	# Fase 15: si se vendió la empresa, la finca se vuelve a armar (la planta es otra).
	return GameState.is_plant() and (_built_for == null or GameState.plant == _built_for)


func _create_menus() -> Dictionary:
	return {"board": PlantBoardMenu.new(), "office": PlantOfficeMenu.new(), "door": PlantDoorMenu.new(),
		"stage": PlantStageMenu.new(), "notebook": PlantNotebookMenu.new(), "sell": SellCompanyMenu.new(), "ending": EndingMenu.new()}


func _connect_plant() -> void:
	if GameState.plant and not GameState.plant.sold.is_connected(_on_sold):
		GameState.plant.sold.connect(_on_sold)
	# Fase 15: el sonido y el vapor de cada máquina al terminar una bandeja.
	if GameState.plant and not GameState.plant.tray_done.is_connected(_on_tray_done):
		GameState.plant.tray_done.connect(_on_tray_done)


func _on_tray_done(li: int, si: int) -> void:
	if li >= 0 and li < line_views.size() and si == line_views[li].data.machine_station:
		line_views[li].on_machine_done()


func _prepare_day() -> void:
	_connect_plant()
	for view in line_views:
		view.refresh()
	_update_truck(0.0)


func _on_day_started() -> void:
	# El día empieza en primera persona aunque el anterior terminara mirando desde arriba.
	_set_top_view(false)
	var p := GameState.plant
	_first_sale_announced = p.boxes_made_total() > 0
	_apply_season_look()
	# Fase 15: con rutas de exportación, el barco de carga zarpa en la mañana.
	if not p.routes.is_empty():
		Audio.play("ship_horn", -14.0, 0.0)
	apply_game_speed()


## Los avisos de la mañana de la finca, después del aviso general del día (que borra los de ayer; revisión ronda 1 de
## la Fase 15: antes salían primero y ese aviso los borraba, también la bienvenida del primer día).
func _after_morning_toast() -> void:
	var p := GameState.plant
	if p.boxes_made_total() == 0:
		# El primer día en la finca (o hasta la primera caja): qué es esto y qué hacer.
		hud.show_toast(tr("PLANT_WELCOME"), 7.0, true)
	# Fase 14: el pedido y la inspección de hoy se anuncian en la mañana.
	if not p.contract.is_empty():
		var cname := tr(p.lines[int(p.contract["line"])].data.name_key)
		if str(p.contract.get("kind", "")) == "star":
			hud.show_toast(tr("MORNING_PLANT_STAR") % [int(p.contract["need"]), cname], 5.0)
		else:
			hud.show_toast(tr("MORNING_PLANT_CONTRACT") % [int(p.contract["need"]), cname], 5.0)
	if p.inspection_today:
		hud.show_toast(tr("MORNING_PLANT_INSPECTION"), 5.0)


## Fase 14: la velocidad del juego en la finca (×1, ×2 o ×3, desde la oficina; accesibilidad). Solo apura la planta
## y el reloj (revisión ronda 1: con Engine.time_scale también iban más rápido la cámara, el jugador, los avisos, la
## aguja del minijuego y la pausa del resumen).
func apply_game_speed() -> void:
	game_speed = float(clampi(int(GameState.company.get("speed", 1)), 1, 3))
	GameState.time_speed = game_speed


## Fase 14: lleva al jugador frente al tablero de una línea (desde la oficina: la planta es grande).
func go_to_line(li: int) -> void:
	if li < 0 or li >= line_views.size() or not line_views[li].visible:
		return
	_set_top_view(false)
	var view := line_views[li]
	# Frente al tablero, mirándolo (revisión ronda 1: quedaba a 2,3 m con el tablero a un costado), como al empezar el día.
	player.global_position = view.board.global_position + Vector3(0, 0.2, 1.6)
	player.rotation.y = 0.0
	player.head.rotation.x = 0.0
	player.velocity = Vector3.ZERO


## Fase 14: la vista desde arriba (B): una cámara alta que mira la planta; otra vez B vuelve.
func toggle_top_view() -> void:
	_set_top_view(not top_view)


func _set_top_view(on: bool) -> void:
	if on == top_view:
		return
	top_view = on
	if top_camera == null:
		top_camera = Camera3D.new()
		top_camera.name = "TopCamera"
		add_child(top_camera)
		top_camera.fov = 60.0
	if on:
		# Cómo volver (revisión ronda 1: nada lo decía y con el mando la cruceta arriba la activa sin querer).
		# Revisión ronda 2: sale de inmediato (no espera detrás de otros avisos). Ronda 3: si hay uno importante en
		# pantalla, sale justo después (no se pierde). El HUD pone la tecla o el botón al mostrarlo.
		if hud:
			hud.show_toast(tr("TOP_VIEW_HINT"), 6.0, false, true, true)
		# Sin los techos: desde arriba se ven las líneas por dentro (revisión de las capturas de la Fase 14).
		for roof in find_children("Roof*", "GreyboxBlock", true, false):
			var mi := (roof as GreyboxBlock).get_mesh_instance()
			if mi:
				mi.layers = FincaBuilder.ROOF_LAYER
		top_camera.cull_mask = 0xFFFFF & ~FincaBuilder.ROOF_LAYER
		top_camera.global_position = Vector3(-14.0, 48.0, 12.0)
		top_camera.look_at(Vector3(-14.0, 0.0, -14.0), Vector3.FORWARD)
		top_camera.current = true
		player.input_enabled = false
	else:
		top_camera.current = false
		player.input_enabled = true
		player.use_own_camera()
		# El aviso de cómo volver ya no hace falta; los demás avisos siguen en su fila.
		if hud:
			hud.dismiss_toast(tr("TOP_VIEW_HINT"))


func _physics_process(delta: float) -> void:
	if GameState.day_running and GameState.plant:
		GameState.plant.tick(delta * game_speed)
	# Si por algo cae por debajo del piso, vuelve a la recepción (no se pierde el día).
	if player and player.global_position.y < -3.0:
		player.global_position = player_spawn
		player.velocity = Vector3.ZERO


func _process(delta: float) -> void:
	super._process(delta)
	_update_truck(delta)
	# Fase 16: el montacargas del surtidor anda con el día (y con la velocidad del juego).
	if forklift:
		forklift.visible = GameState.plant != null and GameState.plant.forklift
		if forklift.visible:
			# Trabaja mientras hay cajas para subir (el camión carga o algún cuarto frío tiene) y solo va a los cuartos
			# fríos de las líneas abiertas.
			var p := GameState.plant
			forklift.work = p.truck_state == Plant.Truck.LOADING or p._cold_boxes() > 0
			for li in forklift.lines_open.size():
				forklift.lines_open[li] = li < p.lines.size() and p.lines[li].open and line_views[li].visible
		if GameState.day_running:
			forklift.update(delta * game_speed, player)
	_update_gauge()


# --- El tablero, la puerta, la oficina y la cabaña ------------------------------------

func open_board(li: int) -> void:
	(menus["board"] as PlantBoardMenu).open_for(li)


func open_door(li: int) -> void:
	(menus["door"] as PlantDoorMenu).open_for(li)


## Termina el día antes de tiempo (la cabaña).
func end_day_early() -> void:
	if GameState.day_running:
		GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)


func _on_plant_changed() -> void:
	var stage := GameState.plant.stage if GameState.plant else 1
	for st: int in stage_gates:
		var gate: PlantSpot = stage_gates[st]
		var bought: bool = stage >= st
		_gate_label(st)
		gate.visible = not bought
		gate.collision_layer = 0 if bought else (PlantLineView.LAYER_WORLD | PlantLineView.LAYER_USABLE)
	# Fase 20 (D-342): lo de adentro de la exportadora (cajas, contenedores, gente y luces) se ve cuando se compra.
	var export_contents := (stage_buildings[6] as Node3D).get_node_or_null("Contents") as Node3D if stage_buildings.has(6) else null
	if export_contents:
		export_contents.visible = stage >= 6
	# Fase 15: los letreros del muelle y de la exportadora se usan cuando su etapa está comprada.
	for i in fleet_spots.size():
		var on := stage >= 5 + i
		fleet_spots[i].visible = on
		fleet_spots[i].collision_layer = PlantLineView.LAYER_USABLE if on else 0
	_update_fleet()
	for view in line_views:
		# Las líneas de una etapa que todavía no se compró no se ven (solo su edificio cerrado).
		view.visible = view.data.stage <= stage
		view.refresh()
		if not view.visible:
			view.disable_all()
		if view.door:
			view.door.text_func = _door_text.bind(view.line)
			view.door.use_func = open_door.bind(view.line)


## Fase 15: cómo se ve la temporada de hoy: en la noche polar, menos luz y la aurora sobre el fiordo.
func _apply_season_look() -> void:
	var polar := GameState.plant != null and str(GameState.plant.season.get("id", "")) == "plant_noche_polar"
	var sun := get_tree().get_first_node_in_group("sun") as DirectionalLight3D
	if sun:
		if _sun_energy < 0.0:
			_sun_energy = sun.light_energy
		sun.light_energy = _sun_energy * (POLAR_SUN if polar else 1.0)
	# El cielo, la neblina y la luz ambiente también bajan (si no, la aurora se pierde en un cielo claro de día). La
	# neblina tapa el cielo a lo lejos: es ella la que da el azul oscuro del crepúsculo polar.
	var env_node := get_tree().get_first_node_in_group("world_environment") as WorldEnvironment
	if env_node and env_node.environment:
		if _sky_before.is_empty():
			# Una copia propia: el ambiente de la escena se comparte entre cargas y no debe quedar oscuro después.
			env_node.environment = env_node.environment.duplicate()
			var e0 := env_node.environment
			_sky_before = [e0.background_energy_multiplier, e0.ambient_light_energy, e0.fog_light_energy, e0.fog_light_color]
		var env := env_node.environment
		env.background_energy_multiplier = float(_sky_before[0]) * (POLAR_SKY if polar else 1.0)
		env.ambient_light_energy = float(_sky_before[1]) * (POLAR_AMBIENT if polar else 1.0)
		env.fog_light_energy = float(_sky_before[2]) * (POLAR_FOG if polar else 1.0)
		env.fog_light_color = POLAR_FOG_COLOR if polar else (_sky_before[3] as Color)
	if polar and aurora == null:
		# Fase 20 (D-342): cortinas que se pliegan (2 cintas en calidad baja, 3 en las demás) en vez de un plano borroso.
		aurora = MeshInstance3D.new()
		aurora.name = "Aurora"
		aurora.mesh = FincaArt.aurora_mesh(2 if Settings.gfx("gfx_particles") == 0 else 3)
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://world/tycoon/aurora.gdshader")
		aurora.material_override = mat
		aurora.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Los pliegues se mueven en el sombreador: la caja de la malla se agranda para que no se corte al moverse.
		aurora.extra_cull_margin = 12.0
		aurora.position = Vector3(-10.0, 74.0, -200.0)
		add_child(aurora)
	if aurora:
		(aurora.material_override as ShaderMaterial).set_shader_parameter("speed", UIStyle.motion_scale())
	if aurora:
		aurora.visible = polar


## Fase 15: los barcos, las jaulas y el barco de carga, según lo comprado.
func _update_fleet() -> void:
	var p := GameState.plant
	if p == null or fleet_root == null:
		return
	var counts := Vector3i(p.boats, p.cages, 1 if not p.routes.is_empty() else 0)
	if counts == _fleet_counts:
		return
	_fleet_counts = counts
	for child in fleet_root.get_children():
		fleet_root.remove_child(child)
		child.queue_free()
	var boat_spots := [Vector3(-21, 0, -61), Vector3(-13, 0, -61), Vector3(-21, 0, -69), Vector3(-13, 0, -69)]
	for i in mini(p.boats, boat_spots.size()):
		FincaBuilder.boat(fleet_root, i).position = boat_spots[i]
	var cage_spots := [Vector3(-44, 0, -64), Vector3(-35, 0, -64), Vector3(-44, 0, -74), Vector3(-35, 0, -74)]
	for i in mini(p.cages, cage_spots.size()):
		FincaBuilder.cage(fleet_root, i).position = cage_spots[i]
	if counts.z > 0:
		var ship := FincaBuilder.cargo_ship(fleet_root)
		ship.position = Vector3(2, 0, -63)
		ship.rotation.y = PI * 0.5
	for n in fleet_root.find_children("*", "GeometryInstance3D", true, false):
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Fase 15: el letrero del muelle (la flota) o de la exportadora: dice qué se compra ahí y abre la oficina.
func _build_fleet_spot(st: int) -> PlantSpot:
	var r: Rect2 = FincaBuilder.STAGE_RECTS[st]
	var spot := PlantSpot.new()
	spot.name = "FleetSpot%d" % st
	spot.kind = "office"
	spot.position = Vector3(r.get_center().x - 3.0, 0, r.end.y - 1.0) if st == 5 else Vector3(r.get_center().x, 0, r.position.y + 2.0)
	spot.collision_layer = PlantLineView.LAYER_USABLE
	spot.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.4, 2.2, 0.4)
	shape.shape = box
	shape.position = Vector3(0, 1.1, 0)
	spot.add_child(shape)
	# Fase 20 (D-342): un tablero más grande, con marco dorado y letras de indicación (antes no se leían).
	var mb := MeshBuilder.new()
	mb.add_box(Vector3(2.4, 1.1, 0.1), Vector3(0, 1.65, 0), Palette.color("azul_noche"))
	for dy in [-0.57, 0.57]:
		mb.add_box(Vector3(2.5, 0.06, 0.12), Vector3(0, 1.65 + dy, 0), Palette.color("dorado_moneda"))
	for dx in [-0.6, 0.6]:
		mb.add_box(Vector3(0.1, 1.2, 0.1), Vector3(dx, 0.6, 0), Palette.color("hierro"))
	mb.commit_to(spot, "Model")
	var label := Label3D.new()
	label.name = "Label"
	label.text = "STAGE_FLOTA" if st == 5 else "STAGE_EXPORT"
	label.position = Vector3(0, 1.65, 0.08)
	ArtText.apply(label, ArtText.Size.HINT, 2.2)
	spot.add_child(label)
	add_child(spot)
	spot.text_func = func() -> String: return tr("PLANT_PROMPT_FLEET")
	spot.use_func = func() -> void: open_menu("office")
	return spot


## Fase 14: el portón de un edificio que todavía no se compró, con su nombre y su precio.
func _build_gate(st: int) -> PlantSpot:
	var r: Rect2 = FincaBuilder.STAGE_RECTS[st]
	var gate := PlantSpot.new()
	gate.name = "Gate%d" % st
	gate.kind = "stage"
	gate.line = st
	gate.position = Vector3(r.get_center().x, 0, r.end.y)
	gate.collision_layer = PlantLineView.LAYER_WORLD | PlantLineView.LAYER_USABLE
	gate.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(r.size.x, FincaBuilder.SHED_MAX.y, 0.3)
	shape.shape = box
	shape.position = Vector3(0, FincaBuilder.SHED_MAX.y * 0.5, 0)
	gate.add_child(shape)
	var mb := MeshBuilder.new()
	mb.add_box(Vector3(r.size.x, FincaBuilder.SHED_MAX.y - 0.5, 0.12), Vector3(0, (FincaBuilder.SHED_MAX.y - 0.5) * 0.5, 0), Palette.color("zinc"), Vector3.ZERO, ArtMaterials.Kind.STEEL)
	for i in 8:
		mb.add_box(Vector3(r.size.x, 0.05, 0.14), Vector3(0, 0.6 + i * 0.65, 0.01), Palette.color("hierro"))
	mb.commit_to(gate, "Model")
	var label := Label3D.new()
	label.name = "Label"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.position = Vector3(0, 2.6, 0.12)
	ArtText.apply(label, ArtText.Size.HINT, 6.0)
	gate.add_child(label)
	add_child(gate)
	gate.text_func = _gate_text.bind(st)
	gate.use_func = open_stage.bind(st)
	return gate


## El letrero del portón: el nombre y el precio, a la vista desde lejos (revisión ronda 1: se llenaba solo al
## apuntarle de cerca).
func _gate_label(st: int) -> void:
	var p := GameState.plant
	if p == null or not stage_gates.has(st):
		return
	var label := (stage_gates[st] as PlantSpot).get_node("Label") as Label3D
	label.text = "%s · %s" % [FincaBuilder.stage_name(st), GameState.format_money(p.stage_price(st))]


func _gate_text(st: int) -> String:
	var p := GameState.plant
	_gate_label(st)
	if p.stage + 1 != st:
		return tr("PLANT_PROMPT_STAGE_LATER") % [FincaBuilder.stage_name(st), FincaBuilder.stage_name(p.stage + 1, true)]
	# Revisión ronda 1 de la Fase 15: la etapa que sigue, pero con líneas de la etapa de ahora todavía cerradas.
	if p.next_stage() != st and p.next_door() >= 0:
		return tr("PLANT_PROMPT_STAGE_LINES") % [FincaBuilder.stage_name(st), p.next_door() + 1]
	return tr("PLANT_PROMPT_STAGE") % [FincaBuilder.stage_name(st, true), GameState.format_money(p.stage_price(st))]


func open_stage(st: int) -> void:
	(menus["stage"] as PlantStageMenu).open_for(st)


func _door_text(li: int) -> String:
	var p := GameState.plant
	var data: LineData = p.lines[li].data
	if p.next_door() != li:
		return tr("PLANT_PROMPT_DOOR_LATER") % [li + 1, tr(data.name_key), p.next_door() + 1]
	return tr("PLANT_PROMPT_DOOR") % [li + 1, tr(data.name_key), GameState.format_money(data.door_cost())]


func _cold_text(li: int) -> String:
	var p := GameState.plant
	return tr("PLANT_PROMPT_COLD") % [p.lines[li].cold.size(), p.cold_capacity(li)] if p.lines[li].open else ""


# --- Trabajo a mano, la máquina y las ventas ------------------------------------------

## Cuánto más rápido trabaja a mano el jugador: su cuchillo y el cansancio (D-270).
## Fase 19 (P-13): las estaciones de limpiar el pescado, donde también sirve el escamador del primer acto.
const SCALER_STATIONS: Array[String] = ["ST_RECEPTION", "ST_WASHING", "ST_GRADING"]


## Qué tan rápido se trabaja a mano en una estación: con el cuchillo en todas y, en las de limpiar el pescado, con el
## escamador si es mejor (D-263 prometía que los dos servían en la banda y el escamador no hacía nada).
func manual_multiplier(station_key := "") -> float:
	var speed := GameState.tool_effect("cut_speed")
	if station_key in SCALER_STATIONS:
		speed = maxf(speed, GameState.tool_effect("scale_speed"))
	return maxf(speed, 1.0) * GameState.work_speed_multiplier()


## Fase 19 (aspecto 3): el sonido y el color de cada estación al trabajarla a mano (antes no sonaba nada ni saltaba
## nada mientras se trabajaba). Las que no están aquí suenan a cuchillo. Un tercer sonido se turna con el primero
## (Fase 21: eviscerar a mano sonaba cada toma de "gut" 7 veces por minuto).
const STATION_FEEL := {
	"ST_RECEPTION": ["scale", Color(0.75, 0.85, 0.95)], "ST_WASHING": ["scrub", Color(0.7, 0.88, 1.0)],
	"ST_GRADING": ["scale", Color(1.0, 0.85, 0.4)], "ST_TANKS": ["scrub", Color(0.7, 0.88, 1.0)],
	"ST_GUTTING": ["gut", Color(0.85, 0.3, 0.3), "chop"], "ST_CUTTING": ["chop", Color(0.95, 0.75, 0.7)],
	"ST_FILLETING": ["chop", Color(0.95, 0.8, 0.75)], "ST_SPLITTING": ["chop", Color(0.95, 0.8, 0.75)],
	"ST_LEGS": ["chop", Color(0.95, 0.55, 0.45)], "ST_XRAY": ["place", Color(0.6, 0.9, 1.0)],
	"ST_FREEZING": ["ice", Color(0.85, 0.95, 1.0)], "ST_PACKING": ["pack", Color(1.0, 1.0, 1.0)],
}


func _station_feel(station: PlantStation) -> Array:
	return STATION_FEEL.get(station.station_key(), ["chop", Color(0.9, 0.9, 0.9)])


## Un golpe de trabajo a mano: su sonido, unas chispitas del color de lo que se hace y la bandeja que salta.
var _work_ticks := 0


func on_manual_work_tick(station: PlantStation) -> void:
	var feel := _station_feel(station)
	_work_ticks += 1
	Audio.play(str(feel[2] if feel.size() > 2 and _work_ticks % 2 == 0 else feel[0]), -9.0)
	# Pocas y chicas: cada golpe es un detalle; la tanda grande es la del final (jurado de sensación, ronda 2).
	AmbientFx.sparkle_at(self, station.global_position + Vector3(0, 1.05, 0), feel[1], 3, 1.2)
	if station.line < line_views.size():
		line_views[station.line].bump_station(station.index)


## Chispitas de la finca: más grandes que las de la tabla (aquí se trabaja a metro y medio, no a medio metro).
func _burst(at: Vector3, color: Color, amount: int) -> CPUParticles3D:
	return AmbientFx.sparkle_at(self, at, color, amount, 2.0)


func on_manual_tray_done(station: PlantStation) -> void:
	# Fase 19 (aspecto 3): la bandeja terminada salta y suelta chispitas; la caja empacada suena a empaque y brilla
	# dorada (antes solo sonaba "place").
	# Jurado de sensación (Fase 19): terminar suena y se ve distinto de cada golpe de trabajo. Suena el "listo" de la
	# tabla del primer acto, más agudo en cada estación de la banda (como cada paso de la tabla), y salen más chispas y
	# más claras; la caja empacada suena a empaque y a "listo".
	var packed := station.station_key() == "ST_PACKING"
	if packed:
		Audio.play("pack", -3.0)
	Audio.play("done" if packed else "step", -5.0, 0.02, 0.05, 1.0 + 0.08 * station.index)
	var color: Color = Palette.color("dorado_moneda") if packed else (_station_feel(station)[1] as Color).lerp(Color.WHITE, 0.45)
	# El "terminado": más alto, más grande y dorado en el borde, distinto de las chispitas de cada golpe.
	AmbientFx.sparkle_at(self, station.global_position + Vector3(0, 1.3, 0), color, 22 if packed else 18, 2.2)
	if not packed:
		AmbientFx.sparkle_at(self, station.global_position + Vector3(0, 1.3, 0), Palette.color("dorado_moneda"), 8, 2.2)
	if station.line < line_views.size():
		line_views[station.line].bump_station(station.index, 1.6)
		# La caja empacada desaparece de la banda: lo que salta es el letrero del cuarto frío, adonde llega.
		if packed:
			line_views[station.line].pop_cold_room()
	var st: Plant.Station = GameState.plant.lines[station.line].stations[station.index]
	if not bool(st.get_meta("announced", false)) and GameState.plant.operators_in(station.line) == 0 \
			and GameState.plant.boxes_made_total() > 0:
		# Ya sabe hacerla: se puede enseñar a un operario (una vez por estación, al empezar).
		st.set_meta("announced", true)
		hud.show_toast(tr("PLANT_LEARNED") % station.station_name(), 3.0)


func machine_gauge_in_zone() -> bool:
	return gauge != null and gauge.in_zone()


func on_machine_hit(station: PlantStation) -> void:
	# Fase 21: su propio golpe mecánico, con 7 tomas (antes el "listo" de la tabla: con ocho líneas, cada toma del
	# "listo" sonaba 12 veces por minuto).
	Audio.play("machine", -2.0)
	# Fase 19 (aspecto 3): el acierto brilla en la máquina, encima de la tapa (antes solo salía vapor en las líneas de
	# vapor).
	var view: PlantLineView = line_views[station.line] if station.line < line_views.size() else null
	var at := view.to_global(view.machine_fx_point()) if view else station.global_position + Vector3(0, 2.0, 0)
	_burst(at, Palette.color("dorado_moneda"), 16)
	hud.show_toast(tr("PLANT_MACHINE_HIT"), 1.5, false, true)
	MoneyPopup.spawn(self, station.global_position + Vector3(0, 2.2, 0.4), "+10 %", UIStyle.good(Palette.color("verde_bien")))


func on_machine_miss(_station: PlantStation) -> void:
	Audio.play("click", -8.0)
	hud.show_toast(tr("PLANT_MACHINE_MISS"), 1.2, false, true)


func _on_sold(amount: float, boxes: int) -> void:
	# Un día delegado vende con el resumen abierto (en pausa): sin cartelitos, avisos ni caja registradora, que se
	# juntaban para el día siguiente (revisión ronda 2 de la Fase 15). Lo vendido sale en el resumen.
	if not is_inside_tree() or amount <= 0.0 or get_tree().paused or GameState.is_delegating():
		return
	Audio.play("register", -3.0)
	var popup := MoneyPopup.spawn(self, truck.global_position + Vector3(0, 4.6, 0), "+" + GameState.format_money(amount),
		UIStyle.good(Palette.color("verde_bien")))
	if popup:
		# Jurado de sensación (ronda 2): se ve desde lejos (el camión está a varios metros).
		popup.font_size = roundi(popup.font_size * 3.0)
		popup.outline_size = roundi(popup.outline_size * 2.5)
	# Fase 19 (aspecto 3): monedas que brillan sobre el camión al cobrar (antes, sin partícula).
	# Las monedas, sobre el techo y debajo de la cifra (encima la tapaban).
	AmbientFx.sparkle_at(self, truck.global_position + Vector3(0, 3.7, 0), Palette.color("dorado_moneda"), 30, 3.2)
	if not _first_sale_announced:
		_first_sale_announced = true
		Audio.play("fanfare", -6.0)
		hud.show_toast(tr("PLANT_FIRST_SALE") % GameState.format_money(amount), 4.0, true)
	elif GameState.day_running:
		hud.show_toast(tr("PLANT_TRUCK_LEFT") % [boxes, GameState.format_money(amount)], 2.0)


# --- El camión ------------------------------------------------------------------------

func _build_truck() -> void:
	truck = Node3D.new()
	truck.name = "Truck"
	truck.position = TRUCK_DOCK
	truck.rotation.y = PI
	add_child(truck)
	# Con las puertas de atrás que se abren en el muelle (el montacargas sube las tarimas por ahí).
	TruckVisual.apply(truck, true)
	truck_spot = PlantSpot.new()
	truck_spot.name = "TruckSpot"
	truck_spot.kind = "truck"
	truck_spot.collision_layer = PlantLineView.LAYER_WORLD | PlantLineView.LAYER_USABLE
	truck_spot.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(5.2, 2.8, 2.0)
	shape.shape = box
	shape.position = Vector3(-0.3, 1.4, 0)
	truck_spot.add_child(shape)
	truck.add_child(truck_spot)
	truck_spot.text_func = _truck_text


func _truck_text() -> String:
	var p := GameState.plant
	match p.truck_state:
		Plant.Truck.AWAY:
			return tr("PLANT_PROMPT_TRUCK_AWAY") % ceili(p.truck_timer)
		Plant.Truck.LOADING:
			return tr("PLANT_PROMPT_TRUCK_LOADING")
	return tr("PLANT_PROMPT_TRUCK_WAITING")


## El camión sale del patio y vuelve según el modelo: se ve salir y llegar; el resto del viaje no está.
func _update_truck(_delta: float) -> void:
	if truck == null or GameState.plant == null:
		return
	var p := GameState.plant
	var pos := TRUCK_DOCK
	if p.truck_state == Plant.Truck.AWAY:
		var trip := p.truck_trip_seconds()
		var gone := trip - p.truck_timer
		if gone < TRUCK_DRIVE:
			pos = TRUCK_DOCK.lerp(TRUCK_AWAY, smoothstep(0.0, 1.0, gone / TRUCK_DRIVE))
		elif p.truck_timer < TRUCK_DRIVE:
			pos = TRUCK_AWAY.lerp(TRUCK_DOCK, smoothstep(0.0, 1.0, 1.0 - p.truck_timer / TRUCK_DRIVE))
		else:
			pos = TRUCK_AWAY
	truck.position = pos
	truck.visible = pos.distance_to(TRUCK_AWAY) > 0.5
	# Fase 16 (revisiones rondas 1 y 2): abre las puertas de atrás ya quieto en el muelle y las cierra al alejarse un
	# metro (más que lo que entran las horquillas). El montacargas sube tarimas solo con el camión quieto en el muelle.
	var dist := pos.distance_to(TRUCK_DOCK)
	if not _truck_doors_open and dist < 0.01 and p.truck_state != Plant.Truck.AWAY:
		_truck_doors_open = true
	elif _truck_doors_open and dist > 1.0:
		_truck_doors_open = false
	TruckVisual.set_doors_open(truck, _truck_doors_open)
	if forklift:
		forklift.truck_ready = truck.visible and pos.distance_to(TRUCK_DOCK) < 0.01 and p.truck_state != Plant.Truck.AWAY


# --- El minijuego de la máquina -----------------------------------------------------------

func _update_gauge() -> void:
	if gauge == null:
		return
	var focused: Object = player.interactor.focused if player and player.interactor else null
	var show: bool = focused is PlantStation and (focused as PlantStation).machine and GameState.day_running \
		and GameState.plant.machine_ready((focused as PlantStation).line) and not hud.photo_mode
	gauge.set_active(show)


# --- Qué hacer ahora -----------------------------------------------------------------------

func get_objective_text() -> String:
	var goal := _objective()
	return str(goal.get("text", ""))


## Fase 25 (P-80, jurado de la Fase 22): hasta la primera caja, la flecha dorada señala enseguida la estación que hay
## que trabajar a mano (la máquina ya tenía su borde; la estación no tenía nada).
func guide_without_waiting() -> bool:
	return GameState.plant != null and GameState.plant.boxes_made_total() == 0


func get_objective_target() -> Node3D:
	return _objective().get("target") as Node3D


## Lo que conviene hacer ahora y dónde: primero la primera caja a mano, estación por estación; después contratar
## operarios, ayudar donde no da abasto, mejorar y abrir la línea siguiente.
func _objective() -> Dictionary:
	var p := GameState.plant
	if p == null or not GameState.day_running:
		return {}
	var line1 := line_views[0]
	if p.boxes_made_total() == 0 and p.lines[0].cold.is_empty() and p.truck_boxes.is_empty():
		for si in range(p.lines[0].stations.size() - 1, -1, -1):
			var st: Plant.Station = p.lines[0].stations[si]
			if st.busy() or (si == 0 and not st.queue.is_empty()):
				if st.machine:
					return {"text": tr("OBJ_PLANT_MACHINE") % tr(p.lines[0].data.machine_key), "target": line1.stations[si]}
				return {"text": _work_text(tr(p.lines[0].data.station_keys[si])), "target": line1.stations[si]}
			if not st.queue.is_empty():
				return {"text": _work_text(tr(p.lines[0].data.station_keys[si])), "target": line1.stations[si]}
	if p.boxes_waiting() > 0 and int(GameState.lifetime_value("boxes_sold")) == 0:
		return {"text": tr("OBJ_PLANT_TRUCK"), "target": truck_spot}
	for li in p.lines.size():
		if not p.lines[li].open:
			continue
		var missing := p.unstaffed_station(li)
		if missing >= 0:
			var station_name := tr(p.lines[li].data.station_keys[missing])
			var cost := p.hire_cost(li)
			if p.hire_problem(li, missing) == "" and GameState.can_afford(cost):
				return {"text": tr("OBJ_PLANT_HIRE") % [station_name, GameState.format_money(cost)], "target": line_views[li].board}
			return {"text": _work_text(station_name), "target": line_views[li].stations[missing]}
	for li in p.lines.size():
		if p.lines[li].open and p.cold_full(li):
			return {"text": tr("OBJ_PLANT_COLD_FULL"), "target": line_views[li].board}
	var cheapest := _cheapest_upgrade()
	if not cheapest.is_empty():
		return {"text": tr("OBJ_PLANT_UPGRADE") % [cheapest["name"], GameState.format_money(cheapest["cost"])],
			"target": line_views[cheapest["line"]].board}
	var door := p.next_door()
	var next_stage := p.next_stage()
	if door < 0 and next_stage > 0 and stage_gates.has(next_stage):
		var stage_name := FincaBuilder.stage_name(next_stage, true)
		if GameState.can_afford(p.stage_price(next_stage)):
			# Las etapas 5 y 6 no traen líneas nuevas (Fase 15).
			var key := "OBJ_PLANT_STAGE" if next_stage <= 4 else "OBJ_PLANT_STAGE_NEXT"
			return {"text": tr(key) % [stage_name, GameState.format_money(p.stage_price(next_stage))], "target": stage_gates[next_stage]}
		return {"text": tr("OBJ_PLANT_SAVE_STAGE") % [GameState.format_money(p.stage_price(next_stage)), stage_name], "target": null}
	if door >= 0:
		var data: LineData = p.lines[door].data
		if GameState.can_afford(data.door_cost()):
			return {"text": tr("OBJ_PLANT_DOOR") % [door + 1, tr(data.name_key), GameState.format_money(data.door_cost())],
				"target": line_views[door].door}
		return {"text": tr("OBJ_PLANT_SAVE_DOOR") % [GameState.format_money(data.door_cost()), door + 1, tr(data.name_key)],
			"target": null}
	for li in p.lines.size():
		var slow := p.slow_station(li)
		if slow >= 0:
			return {"text": tr("OBJ_PLANT_SLOW") % tr(p.lines[li].data.station_keys[slow]), "target": null}
	return {"text": tr("OBJ_PLANT_RUNNING"), "target": null}


func _work_text(station_name: String) -> String:
	return Settings.key_text(Settings.adapt_hold_text(tr("OBJ_PLANT_WORK") % station_name))


## La mejora más barata que alcanza ahora, en cualquier línea abierta: {"line", "name", "cost"} o {}.
func _cheapest_upgrade() -> Dictionary:
	var p := GameState.plant
	var best := {}
	for li in p.lines.size():
		if not p.lines[li].open:
			continue
		for kind in Plant.UPGRADES:
			if p.is_maxed(li, kind):
				continue
			var cost := p.upgrade_cost(li, kind)
			if GameState.can_afford(cost) and (best.is_empty() or cost < float(best["cost"])):
				best = {"line": li, "name": PlantBoardMenu.upgrade_name(li, kind), "cost": cost}
	if not p.trucks_maxed() and GameState.can_afford(p.trucks_cost()) and (best.is_empty() or p.trucks_cost() < float(best["cost"])):
		best = {"line": 0, "name": tr("UPG_TRUCKS"), "cost": p.trucks_cost()}
	return best


func _unhandled_input(event: InputEvent) -> void:
	# Tab abre la oficina (la empresa) en vez del mapa de la ciudad: en la finca no se viaja.
	if event.is_action_pressed("tablet") and not get_tree().paused:
		_set_top_view(false)
		open_menu("office")
		get_viewport().set_input_as_handled()
		return
	# B (el modo construir, que aquí no hay) es la vista desde arriba (Fase 14).
	if event.is_action_pressed("build_mode") and not get_tree().paused:
		toggle_top_view()
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)


func _notification(what: int) -> void:
	# Al cambiar el idioma, los letreros de los portones también (llevan el nombre y el precio armados).
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_inside_tree():
		for st: int in stage_gates:
			_gate_label(st)
