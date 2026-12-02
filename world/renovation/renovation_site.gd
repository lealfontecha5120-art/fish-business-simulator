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
	for o in objects:
		if GameState.is_task_object_done(local_id, o.task, o.get_object_id()):
			o.apply_done()
		if o is RenoPaintPanel and paint.has(o.get_object_id()):
			(o as RenoPaintPanel).set_paint(int(paint[o.get_object_id()]))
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
	var wants_assistant := GameState.has_employee_role(EmployeeData.Role.ASSISTANT)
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
	var wants_courier := GameState.has_employee_role(EmployeeData.Role.COURIER)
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
	var wants_cleaner := GameState.has_employee_role(EmployeeData.Role.CLEANER)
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
	hud.show_toast(tr("RENO_COLOR_SELECTED") % tr(PAINT_COLOR_KEYS[paint_color_index]), 1.5)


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
		return tr("GOAL_SHOP_DELIVERY") % delivery_desk.order_text(delivery_desk.most_urgent())
	if inspection and not inspection.get_messes().is_empty():
		# Con aseador no hace falta que el jugador limpie.
		if cleaner:
			return tr("GOAL_SHOP_CLEANER") % inspection.get_messes().size()
		return tr("GOAL_SHOP_CLEAN") % inspection.get_messes().size()
	return tr("GOAL_SHOP_WAIT")


# --- Fotos de antes y después -------------------------------------

func photo_path(kind: String) -> String:
	return PHOTO_DIR + "%s_%s.png" % [local_id, kind]


## Toma una foto del local desde el punto $PhotoSpot y la guarda en user://fotos/.
func capture_photo(kind: String) -> void:
	if DisplayServer.get_name() == "headless" or not has_node("PhotoSpot"):
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PHOTO_DIR))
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
			hud.show_toast(tr("BUILD_NOT_YET"), 2.5)
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)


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
