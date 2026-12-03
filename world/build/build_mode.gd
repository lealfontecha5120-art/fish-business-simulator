class_name BuildMode
extends Node3D
## Modo construir (estilo Los Sims 4) dentro de un local propio: cámara aérea libre,
## rejilla de 0.5 m, catálogo de muebles, vista previa (verde = cabe, rojo = no cabe),
## colocar, rotar (R), mover (clic sobre un mueble), vender (X, devuelve 80 %) y pisos.
## Mientras está activo, el reloj del día se detiene.

signal changed
signal exited

const CELL := 0.5
const SELL_BACK := 0.8
const GHOST_OK := Color(0.3, 1.0, 0.45, 0.45)
const GHOST_BAD := Color(1.0, 0.3, 0.3, 0.45)

var site: RenovationSite
var local: LocalData
var active := false
var camera: Camera3D
var cam_target := Vector3.ZERO
var cam_distance := 9.0
var cam_yaw := 0.0
var cam_pitch := -58.0

## Mueble elegido en el catálogo (o el que se está moviendo).
var selected: FurnitureData = null
var ghost: Node3D = null
var ghost_rotation := 0
var ghost_center := Vector2.ZERO
var ghost_valid := false
## Mueble ya colocado que se está moviendo (no se cobra otra vez).
var moving: PlacedFurniture = null
var placed: Array[PlacedFurniture] = []
var message := ""

var ui: BuildModeUI
var _grid: MeshInstance3D
var _furniture_root: Node3D


func setup(p_site: RenovationSite) -> void:
	# Pausa el juego pero se maneja con las manos: no se baja a 30 FPS (Settings.FULL_FPS_GROUP, G1).
	add_to_group(Settings.FULL_FPS_GROUP)
	site = p_site
	local = site.local
	process_mode = Node.PROCESS_MODE_ALWAYS
	_furniture_root = Node3D.new()
	_furniture_root.name = "Furniture"
	site.add_child(_furniture_root)
	camera = Camera3D.new()
	camera.fov = 60.0
	add_child(camera)
	_build_grid()
	ui = BuildModeUI.new()
	ui.build = self
	add_child(ui)
	changed.connect(func() -> void:
		if active:
			ui.refresh())
	cam_target = Vector3((local.room_min.x + local.room_max.x) * 0.5, 0, (local.room_min.y + local.room_max.y) * 0.5)
	_update_camera()


## Coloca los muebles guardados y el piso (sin cobrar).
func load_saved() -> void:
	for p in placed:
		p.queue_free()
	placed.clear()
	for entry: Dictionary in GameState.get_placed_furniture(local.id):
		var f := GameState.get_furniture(str(entry.get("id", "")))
		if f:
			_spawn(f, Vector2(float(entry.get("x", 0.0)), float(entry.get("z", 0.0))), int(entry.get("rot", 0)))
	var floor_data := GameState.get_furniture(str(GameState.get_property(local.id).get("floor", "")))
	if floor_data:
		_paint_floor(floor_data)


func can_build() -> bool:
	return GameState.owns_local(local.id) and GameState.get_property(local.id).completed


# --- Entrar y salir -------------------------------------------------------

## El HUD del día se oculta mientras se construye (el modo construir tiene su propia interfaz).
func _set_hud_visible(v: bool) -> void:
	var hud = site.get("hud") if site else null
	if hud is CanvasLayer:
		# Si el modo foto sigue encendido, el HUD se queda oculto al salir.
		(hud as CanvasLayer).visible = v and not bool(hud.get("photo_mode"))


func enter() -> bool:
	if active or not can_build():
		return false
	active = true
	# Empieza con el control que se estaba usando (mando o ratón).
	using_pad = Settings.using_pad
	camera.current = true
	_grid.visible = true
	_set_ceiling_visible(false)
	site.player.input_enabled = false
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.visible = true
	_set_hud_visible(false)
	ui.refresh()
	changed.emit()
	return true


func exit() -> void:
	if not active:
		return
	cancel()
	active = false
	camera.current = false
	_set_ceiling_visible(true)
	site.player.use_own_camera()
	site.player.input_enabled = true
	_grid.visible = false
	ui.visible = false
	_set_hud_visible(true)
	get_tree().paused = false
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	changed.emit()
	exited.emit()


# --- Catálogo y vista previa --------------------------------------------

func select_item(f: FurnitureData) -> void:
	cancel()
	if f.is_floor():
		apply_floor(f)
		return
	if GameState.reputation + 0.0001 < f.required_reputation:
		_say(tr("BUILD_NEEDS_REPUTATION") % f.required_reputation)
		return
	selected = f
	ghost_rotation = 0
	_make_ghost()
	set_ghost_center(Vector2(cam_target.x, cam_target.z))


func _make_ghost() -> void:
	if ghost:
		ghost.queue_free()
	ghost = FurnitureVisual.build(selected)
	add_child(ghost)


## Ubica la vista previa ajustada a la rejilla y revisa si cabe.
func set_ghost_center(world_xz: Vector2) -> void:
	if selected == null:
		return
	var fp := selected.footprint(ghost_rotation)
	var corner := ((world_xz - fp * 0.5) / CELL).round() * CELL
	ghost_center = corner + fp * 0.5
	ghost_valid = can_place(selected, ghost_center, ghost_rotation, moving)
	if ghost:
		ghost.position = Vector3(ghost_center.x, 0.01, ghost_center.y)
		ghost.rotation = Vector3(0, -ghost_rotation * PI * 0.5, 0)
		FurnitureVisual.tint(ghost, GHOST_OK if ghost_valid else GHOST_BAD)


func rotate_ghost() -> void:
	if selected:
		ghost_rotation = (ghost_rotation + 1) % 4
		set_ghost_center(ghost_center)
		Audio.play("rotate", -4.0)


## ¿Cabe este mueble aquí? (dentro del local, sin tapar la puerta ni otros muebles).
func can_place(f: FurnitureData, center: Vector2, rot: int, ignore: PlacedFurniture = null) -> bool:
	var fp := f.footprint(rot)
	var rect := Rect2(center - fp * 0.5, fp)
	var room := Rect2(local.room_min, local.room_max - local.room_min)
	if not room.grow(0.001).encloses(rect):
		return false
	for area in local.blocked_areas:
		if area.intersects(rect):
			return false
	for p in placed:
		if p != ignore and p.get_rect().intersects(rect):
			return false
	return true


## Coloca la vista previa: compra el mueble nuevo o termina de mover uno existente.
func place() -> bool:
	if selected == null or not ghost_valid:
		_say(tr("BUILD_CANT_PLACE"))
		return false
	if moving:
		moving.center = ghost_center
		moving.rotation_steps = ghost_rotation
		moving.apply_transform()
		moving.visible = true
		moving.collision_layer = 1 | PlacedFurniture.LAYER_FURNITURE
		moving = null
		_clear_ghost()
		_save()
		Audio.play("place", -4.0)
		return true
	if not GameState.spend(selected.price, "furniture"):
		_say(tr("NOT_ENOUGH_MONEY"))
		return false
	_spawn(selected, ghost_center, ghost_rotation)
	_save()
	Audio.play("place", -4.0)
	# Sigue con el mismo mueble elegido, para poner varios seguidos.
	set_ghost_center(ghost_center)
	return true


func pick_up(p: PlacedFurniture) -> void:
	cancel()
	moving = p
	selected = p.data
	ghost_rotation = p.rotation_steps
	p.visible = false
	p.collision_layer = 0
	_make_ghost()
	set_ghost_center(p.center)
	Audio.play("grab", -8.0)


## Deja de colocar o de mover (el mueble movido vuelve a su lugar).
func cancel() -> void:
	if moving:
		moving.visible = true
		moving.collision_layer = 1 | PlacedFurniture.LAYER_FURNITURE
		moving = null
	_clear_ghost()


func _clear_ghost() -> void:
	selected = null
	if ghost:
		ghost.queue_free()
		ghost = null
	changed.emit()


## Vende un mueble colocado (devuelve el 80 % de su precio).
func sell(p: PlacedFurniture) -> float:
	if p == null or not placed.has(p):
		return 0.0
	# Una nevera o vitrina con pescado: solo se vende si el pescado cabe en las demás.
	if ShopStock.slots_of(p.data) > 0:
		var room := 0
		for other in placed:
			if other != p:
				room += ShopStock.slots_of(other.data)
		if stored_fish_count() > room:
			_say(tr("BUILD_EMPTY_STORAGE_FIRST"))
			return 0.0
	var refund := snappedf(p.data.price * SELL_BACK, 0.01)
	GameState.earn(refund, "furniture_sold")
	placed.erase(p)
	if moving == p:
		moving = null
		_clear_ghost()
	p.queue_free()
	_save()
	Audio.play("coins", -2.0)
	_say(tr("BUILD_SOLD") % [tr(p.data.name_key), GameState.format_money(refund)])
	return refund


func apply_floor(f: FurnitureData) -> bool:
	var area := (local.room_max.x - local.room_min.x) * (local.room_max.y - local.room_min.y)
	var cost := f.floor_price(area)
	if str(GameState.get_property(local.id).get("floor", "")) == f.id:
		_say(tr("BUILD_FLOOR_SAME"))
		return false
	if not GameState.spend(cost, "furniture"):
		_say(tr("NOT_ENOUGH_MONEY"))
		return false
	GameState.get_property(local.id)["floor"] = f.id
	_paint_floor(f)
	_say(tr("BUILD_FLOOR_DONE") % [tr(f.name_key), GameState.format_money(cost)])
	changed.emit()
	return true


func _paint_floor(f: FurnitureData) -> void:
	var floor_node := site.get_node_or_null("Room/Floor") as GreyboxBlock
	if floor_node:
		floor_node.color = f.floor_color
	# Las baldosas cambiadas en la renovación toman el color del piso nuevo.
	for o in site.objects:
		if o.task == "tile" and o.done:
			o.done_color = f.floor_color
			o.apply_done()


func _spawn(f: FurnitureData, center: Vector2, rot: int) -> PlacedFurniture:
	var p := PlacedFurniture.create(f, center, rot)
	p.site = site
	_furniture_root.add_child(p)
	placed.append(p)
	return p


func _save() -> void:
	var list := []
	for p in placed:
		list.append(p.to_dict())
	GameState.get_property(local.id)["furniture"] = list
	changed.emit()


func _say(text: String) -> void:
	message = text
	changed.emit()


# --- Cámara y ratón ---------------------------------------------------

func _update_camera() -> void:
	var yaw := deg_to_rad(cam_yaw)
	var pitch := deg_to_rad(cam_pitch)
	var offset := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)) * cam_distance
	camera.global_position = cam_target + offset
	camera.look_at(cam_target, Vector3.UP)


## true cuando se está usando el mando: el mueble se coloca en el centro de la pantalla.
var using_pad := false


## Punto del piso en el centro de la pantalla (cursor del mando).
func center_screen() -> Vector2:
	return get_viewport().get_visible_rect().size * 0.5


func _process(delta: float) -> void:
	if not active:
		return
	if using_pad and selected:
		var point: Variant = floor_point_at(center_screen())
		if point != null:
			set_ghost_center(Vector2(point.x, point.z))
	var move := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if move != Vector2.ZERO:
		var yaw := deg_to_rad(cam_yaw)
		var right := Vector3(cos(yaw), 0, -sin(yaw))
		var forward := Vector3(-sin(yaw), 0, -cos(yaw))
		cam_target += (right * move.x - forward * move.y) * 6.0 * delta
		cam_target.x = clampf(cam_target.x, local.room_min.x, local.room_max.x)
		cam_target.z = clampf(cam_target.z, local.room_min.y, local.room_max.y)
	_update_camera()


## Punto del piso bajo el ratón (o null si no apunta al piso).
func floor_point_at(screen_pos: Vector2) -> Variant:
	var origin := camera.project_ray_origin(screen_pos)
	var dir := camera.project_ray_normal(screen_pos)
	var hit: Variant = Plane(Vector3.UP, 0.0).intersects_ray(origin, dir)
	return hit


func furniture_at(screen_pos: Vector2) -> PlacedFurniture:
	var origin := camera.project_ray_origin(screen_pos)
	var to := origin + camera.project_ray_normal(screen_pos) * 50.0
	var query := PhysicsRayQueryParameters3D.create(origin, to, PlacedFurniture.LAYER_FURNITURE)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.get("collider") as PlacedFurniture if not hit.is_empty() else null


func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	var was_pad := using_pad
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.3):
		using_pad = true
	elif event is InputEventMouseMotion and (event as InputEventMouseMotion).screen_relative.length() > Settings.MOUSE_SWITCH_PIXELS:
		using_pad = false
	if was_pad != using_pad:
		ui.refresh()
	# Mando: elegir mueble y categoría con la cruceta (antes que "salir", que usa la misma flecha).
	if event.is_action_pressed("build_prev_item") or event.is_action_pressed("build_next_item"):
		ui.cycle_item(1 if event.is_action_pressed("build_next_item") else -1)
	elif event.is_action_pressed("build_prev_category") or event.is_action_pressed("build_next_category"):
		ui.cycle_category(1 if event.is_action_pressed("build_next_category") else -1)
	elif event.is_action_pressed("build_place"):
		if selected:
			place()
		else:
			var p := furniture_at(center_screen())
			if p:
				pick_up(p)
	elif event.is_action_pressed("build_cancel"):
		cancel()
	elif event is InputEventMouseMotion:
		var point: Variant = floor_point_at((event as InputEventMouseMotion).position)
		if point != null:
			set_ghost_center(Vector2(point.x, point.z))
	elif event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		match mb.button_index:
			MOUSE_BUTTON_LEFT:
				if selected:
					place()
				else:
					var p := furniture_at(mb.position)
					if p:
						pick_up(p)
			MOUSE_BUTTON_RIGHT:
				cancel()
			MOUSE_BUTTON_WHEEL_UP:
				cam_distance = maxf(cam_distance - 0.6, 3.5)
			MOUSE_BUTTON_WHEEL_DOWN:
				cam_distance = minf(cam_distance + 0.6, 16.0)
	elif event.is_action_pressed("build_rotate"):
		rotate_ghost()
	elif event.is_action_pressed("camera_left"):
		cam_yaw -= 45.0
	elif event.is_action_pressed("camera_right"):
		cam_yaw += 45.0
	elif event.is_action_pressed("build_sell"):
		if moving:
			sell(moving)
		else:
			sell(furniture_at(center_screen() if using_pad else get_viewport().get_mouse_position()))
	elif event.is_action_pressed("build_mode") or event.is_action_pressed("pause"):
		exit()
	else:
		return
	get_viewport().set_input_as_handled()


## Pescado guardado en las neveras y vitrinas de este local (abierto o guardado del último día).
func stored_fish_count() -> int:
	if site.shop_stock:
		return site.shop_stock.get_fish().size()
	return (GameState.get_property(local.id).get("stock", {}).get("fish", []) as Array).size()


## Como en Los Sims: el techo se oculta mientras se construye.
func _set_ceiling_visible(show: bool) -> void:
	var ceiling := site.get_node_or_null("Room/Ceiling") as Node3D
	if ceiling:
		ceiling.visible = show


# --- Rejilla -------------------------------------------------------------

func _build_grid() -> void:
	var mesh := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1, 1, 1, 0.35)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	var y := 0.015
	var x := local.room_min.x
	while x <= local.room_max.x + 0.001:
		mesh.surface_add_vertex(Vector3(x, y, local.room_min.y))
		mesh.surface_add_vertex(Vector3(x, y, local.room_max.y))
		x += CELL
	var z := local.room_min.y
	while z <= local.room_max.y + 0.001:
		mesh.surface_add_vertex(Vector3(local.room_min.x, y, z))
		mesh.surface_add_vertex(Vector3(local.room_max.x, y, z))
		z += CELL
	mesh.surface_end()
	_grid = MeshInstance3D.new()
	_grid.mesh = mesh
	_grid.visible = false
	add_child(_grid)
