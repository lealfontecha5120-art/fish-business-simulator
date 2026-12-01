class_name ShopManager
extends CustomerSpawner
## Clientes de la pescadería propia. Llegan por la puerta según la zona del local, la hora,
## el día, el clima, la reputación y el atractivo (decoración). Caminan por una rejilla de
## 0.5 m (AStarGrid2D) esquivando los muebles: miran una vitrina, deciden, hacen fila en
## la caja y salen. La venta, el regateo y la ñapa son los mismos de la calle.

const CELL := 0.5

var site: RenovationSite
var local: LocalData
var grid := AStarGrid2D.new()
var entrance := Vector3.ZERO
var register_spot: Variant = null
## Centro de la caja registradora (los clientes de la fila la miran).
var register_center: Variant = null
var browse_spots: Array[Vector3] = []


func setup(p_site: RenovationSite, stock: ShopStock) -> void:
	site = p_site
	local = site.local
	cart = stock
	walk_y = 0.0
	entrance = Vector3(local.entrance.x, 0.0, local.entrance.y)
	rebuild_grid()


# --- Rejilla para caminar -----------------------------------------------
# Alineada con la rejilla del modo construir (múltiplos de 0.5 m), así siempre queda una
# casilla libre exactamente al lado de cada mueble.

func _origin() -> Vector2:
	return (local.room_min / CELL).floor() * CELL


func _cells() -> Vector2i:
	var size := (local.room_max - _origin()) / CELL
	return Vector2i(int(ceil(size.x)), int(ceil(size.y)))


func cell_of(world: Vector3) -> Vector2i:
	var c := ((Vector2(world.x, world.z) - _origin()) / CELL).floor()
	var max_cell := _cells() - Vector2i.ONE
	return Vector2i(clampi(int(c.x), 0, max_cell.x), clampi(int(c.y), 0, max_cell.y))


func world_of(cell: Vector2i) -> Vector3:
	var p := _origin() + (Vector2(cell) + Vector2(0.5, 0.5)) * CELL
	return Vector3(p.x, 0.0, p.y)


## Recalcula qué casillas están ocupadas y dónde se paran los clientes (caja y vitrinas).
func rebuild_grid() -> void:
	grid = AStarGrid2D.new()
	grid.region = Rect2i(Vector2i.ZERO, _cells())
	grid.cell_size = Vector2.ONE
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	var entrance_xz := Vector2(entrance.x, entrance.z)
	var solids: Array[Rect2] = []
	for area in local.blocked_areas:
		if not area.has_point(entrance_xz):
			solids.append(area)
	for p in site.build_mode.placed:
		solids.append(p.get_rect().grow(0.1))
	var room := Rect2(local.room_min, local.room_max - local.room_min)
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var w := world_of(Vector2i(x, y))
			if not room.has_point(Vector2(w.x, w.z)):
				grid.set_point_solid(Vector2i(x, y), true)
				continue
			for r in solids:
				if r.has_point(Vector2(w.x, w.z)):
					grid.set_point_solid(Vector2i(x, y), true)
					break
	register_spot = null
	register_center = null
	browse_spots.clear()
	for p in site.build_mode.placed:
		if p.data.functions.has("register") and register_spot == null:
			register_spot = _spot_next_to(p)
			register_center = Vector3(p.center.x, 0.0, p.center.y)
		elif p.data.functions.has("display"):
			var spot: Variant = _spot_next_to(p)
			if spot != null:
				browse_spots.append(spot)


## La casilla libre junto a un mueble más fácil de alcanzar desde la puerta (o null).
func _spot_next_to(p: PlacedFurniture) -> Variant:
	var ring := p.get_rect().grow(CELL)
	var best: Variant = null
	var best_len := INF
	var start := cell_of(entrance)
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var cell := Vector2i(x, y)
			var w := world_of(cell)
			if grid.is_point_solid(cell) or not ring.has_point(Vector2(w.x, w.z)):
				continue
			var path := grid.get_id_path(start, cell)
			if not path.is_empty() and path.size() < best_len:
				best_len = path.size()
				best = w
	return best


func is_open() -> bool:
	return register_spot != null


func path_between(from: Vector3, to: Vector3) -> PackedVector3Array:
	var result := PackedVector3Array()
	var cells := grid.get_id_path(cell_of(from), cell_of(to))
	for i in range(1, cells.size()):
		result.append(world_of(cells[i]))
	result.append(Vector3(to.x, walk_y, to.z))
	return result


func path_to_exit(from: Vector3) -> PackedVector3Array:
	var result := path_between(from, entrance)
	result.append(entrance + Vector3(0, 0, 0.6))
	return result


# --- Llegada de clientes -------------------------------------------------

## Clientes por segundo real que entran ahora mismo al local.
func customers_per_second() -> float:
	var z := GameState.get_zone(local.zone_id)
	var decor := float(GameState.shop_readiness(local.id).decor)
	return z.passersby_per_hour * z.base_interest * (1.0 + decor * GameState.balance.shop_attraction_per_point) \
		* GameState.hour_flow_multiplier() * GameState.reputation_flow_multiplier() \
		* GameState.calendar_flow_multiplier() / GameState.balance.real_seconds_per_game_hour


func _process(delta: float) -> void:
	if not GameState.day_running or not auto_spawn or not is_open():
		return
	if randf() < customers_per_second() * delta:
		spawn_passerby()


func spawn_passerby(force_buyer := false, type_id := "", _direction := 0.0) -> Customer:
	var c := ShopCustomer.new()
	c.manager = self
	c.spawner = self
	c.ctype = GameState.get_customer_type(type_id) if type_id != "" else pick_customer_type()
	c.speed = GameState.balance.customer_speed * randf_range(0.85, 1.15)
	c.wants_to_buy = force_buyer or randf() < GameState.balance.shop_interest
	c.position = entrance + Vector3(0, 0, 0.4)
	var spot: Vector3 = browse_spots.pick_random() if not browse_spots.is_empty() else register_spot
	c.set_path(path_between(c.position, spot))
	c.browse_seconds = randf_range(1.5, 3.5)
	c.left_street.connect(_on_customer_left_street)
	add_child(c)
	customers.append(c)
	return c


func on_customer_decide(c: Customer) -> void:
	super.on_customer_decide(c)
	if not queue.has(c):
		c.leave(c._say_key)


func price_tolerance_bonus() -> float:
	var b := GameState.balance
	return b.shop_price_tolerance + float(GameState.shop_readiness(local.id).decor) * b.shop_price_tolerance_per_decor


func add_to_queue(c: Customer, order: FishOrder, quantity := 1) -> void:
	super.add_to_queue(c, order, quantity)
	c.max_patience *= GameState.balance.shop_patience
	c.patience = c.max_patience


## La fila sigue el camino de la puerta a la caja: el primero junto a la caja.
func _update_queue_targets() -> void:
	if register_spot == null:
		return
	var line := path_between(entrance, register_spot)
	line.reverse()
	for i in queue.size():
		var target: Vector3 = line[mini(i * 2, line.size() - 1)]
		var c := queue[i]
		if c.queue_target.distance_to(target) > 0.01:
			c.queue_target = target
			if c is ShopCustomer:
				(c as ShopCustomer).set_path(path_between(c.position, target))
