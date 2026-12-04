class_name PlantSite
extends DaySite
## La finca en Noruega (acto 2, Fase 13): el galpón con la banda de cada línea, el cuarto frío, el patio de carga
## con el camión, la oficina y la cabaña. Mientras corre el día avanza el modelo de la planta (GameState.plant) y
## lo dibuja (PlantLineView). El jugador trabaja las estaciones a mano, ayuda a la máquina con su minijuego, compra
## operarios y mejoras en el tablero de cada línea y abre la línea siguiente en su puerta. Tab abre la oficina (la
## empresa y las pescaderías de Colombia) en vez del mapa de la ciudad.

const LINE_Z: Array[float] = [-1.5, -7.5]
## El camión, estacionado en el patio de carga con la parte de atrás hacia el portón del galpón.
const TRUCK_DOCK := Vector3(16.6, 0, -4.5)
const TRUCK_AWAY := Vector3(48.0, 0, -4.5)
## Segundos que tarda en salir del patio y en volver (el resto del viaje no se ve).
const TRUCK_DRIVE := 3.0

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
		view.position = Vector3(0, 0, LINE_Z[li] if li < LINE_Z.size() else LINE_Z[0] - 6.0 * li)
		add_child(view)
		view.setup(self, li)
		view.board.text_func = func() -> String: return tr("PLANT_PROMPT_BOARD")
		view.board.use_func = open_board.bind(li)
		view.cold_spot.text_func = _cold_text.bind(li)
		line_views.append(view)
	_on_plant_changed()
	_build_truck()
	var gauge_layer := CanvasLayer.new()
	gauge_layer.layer = 5
	add_child(gauge_layer)
	gauge = MachineGauge.new()
	gauge_layer.add_child(gauge)
	super._ready()
	GameState.plant_changed.connect(_on_plant_changed)
	_connect_plant()


## En la finca no hay mapa de la ciudad: no se viaja ni se compran locales en Colombia (revisión ronda 2).
func open_menu(menu_name: String) -> void:
	if menu_name == "map":
		return
	super.open_menu(menu_name)


func _exit_tree() -> void:
	super._exit_tree()
	if GameState.plant and GameState.plant.sold.is_connected(_on_sold):
		GameState.plant.sold.disconnect(_on_sold)


## Abierta directamente (desde el editor o una prueba) sin estar en el acto 2: una finca nueva.
func _claim_location() -> void:
	if not GameState.is_plant():
		GameState.enter_plant_directly()


func is_current_location() -> bool:
	return GameState.is_plant()


func _create_menus() -> Dictionary:
	return {"board": PlantBoardMenu.new(), "office": PlantOfficeMenu.new(), "door": PlantDoorMenu.new()}


func _connect_plant() -> void:
	if GameState.plant and not GameState.plant.sold.is_connected(_on_sold):
		GameState.plant.sold.connect(_on_sold)


func _prepare_day() -> void:
	_connect_plant()
	for view in line_views:
		view.refresh()
	_update_truck(0.0)


func _on_day_started() -> void:
	if GameState.plant.boxes_made_total() == 0:
		# El primer día en la finca (o hasta la primera caja): qué es esto y qué hacer.
		hud.show_toast(tr("PLANT_WELCOME"), 7.0, true)
	_first_sale_announced = GameState.plant.boxes_made_total() > 0


func _physics_process(delta: float) -> void:
	if GameState.day_running and GameState.plant:
		GameState.plant.tick(delta)
	# Si por algo cae por debajo del piso, vuelve a la recepción (no se pierde el día).
	if player and player.global_position.y < -3.0:
		player.global_position = player_spawn
		player.velocity = Vector3.ZERO


func _process(delta: float) -> void:
	super._process(delta)
	_update_truck(delta)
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
	for view in line_views:
		view.refresh()
		if view.door:
			view.door.text_func = _door_text.bind(view.line)
			view.door.use_func = open_door.bind(view.line)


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
func manual_multiplier() -> float:
	return maxf(GameState.tool_effect("cut_speed"), 1.0) * GameState.work_speed_multiplier()


func on_manual_tray_done(station: PlantStation) -> void:
	Audio.play("place", -6.0)
	var st: Plant.Station = GameState.plant.lines[station.line].stations[station.index]
	if not bool(st.get_meta("announced", false)) and GameState.plant.operators_in(station.line) == 0 \
			and GameState.plant.boxes_made_total() > 0:
		# Ya sabe hacerla: se puede enseñar a un operario (una vez por estación, al empezar).
		st.set_meta("announced", true)
		hud.show_toast(tr("PLANT_LEARNED") % station.station_name(), 3.0)


func machine_gauge_in_zone() -> bool:
	return gauge != null and gauge.in_zone()


func on_machine_hit(station: PlantStation) -> void:
	Audio.play("done", -2.0)
	hud.show_toast(tr("PLANT_MACHINE_HIT"), 1.5, false, true)
	MoneyPopup.spawn(self, station.global_position + Vector3(0, 2.2, 0.4), "+10 %", UIStyle.good(Palette.color("verde_bien")))


func on_machine_miss(_station: PlantStation) -> void:
	Audio.play("click", -8.0)
	hud.show_toast(tr("PLANT_MACHINE_MISS"), 1.2, false, true)


func _on_sold(amount: float, boxes: int) -> void:
	if not is_inside_tree() or amount <= 0.0:
		return
	Audio.play("register", -3.0)
	MoneyPopup.spawn(self, truck.global_position + Vector3(0, 3.4, 0), "+" + GameState.format_money(amount),
		UIStyle.good(Palette.color("verde_bien")))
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
	TruckVisual.apply(truck)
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
		open_menu("office")
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)
