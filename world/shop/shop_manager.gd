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
## Por cada vitrina, todas las casillas libres a su alrededor a las que se llega desde la puerta (la primera
## es la de browse_spots). G4: así dos clientes miran la misma vitrina o dos vitrinas vecinas sin pararse uno
## encima del otro.
var browse_rings: Array = []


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
	browse_rings.clear()
	for p in site.build_mode.placed:
		if p.data.functions.has("register") and register_spot == null:
			register_spot = _spot_next_to(p)
			register_center = Vector3(p.center.x, 0.0, p.center.y)
		elif p.data.functions.has("display"):
			var ring := _ring_cells(p)
			if not ring.is_empty():
				browse_spots.append(ring[0])
				browse_rings.append(ring)


## Las casillas libres junto a un mueble a las que se llega desde la puerta, de la más cercana caminando a la
## más lejana.
func _ring_cells(p: PlacedFurniture) -> Array[Vector3]:
	var ring := p.get_rect().grow(CELL)
	var start := cell_of(entrance)
	var found: Array = []
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var cell := Vector2i(x, y)
			var w := world_of(cell)
			if grid.is_point_solid(cell) or not ring.has_point(Vector2(w.x, w.z)):
				continue
			var path := grid.get_id_path(start, cell)
			if not path.is_empty():
				found.append([path.size(), found.size(), w])
	# Empates en el orden de la rejilla: la primera es la misma de siempre (_spot_next_to).
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var cells: Array[Vector3] = []
	for f in found:
		cells.append(f[2])
	return cells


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


func is_shop() -> bool:
	return true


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
	var spot: Vector3 = _free_browse_spot(c)
	c.browse_spot = spot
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
	var spots := queue_spots(queue.size())
	for i in queue.size():
		var target: Vector3 = spots[i]
		var c := queue[i]
		if c.queue_target.distance_to(target) > 0.01:
			c.queue_target = target
			if c is ShopCustomer:
				(c as ShopCustomer).set_path(path_between(c.position, target))


# --- Separación entre clientes (G4) -----------------------------------------
# Antes el segundo de la fila quedaba a una casilla (0,5 m) del primero, y con una fila corta varios se
# amontonaban en la última casilla; y dos clientes podían mirar la misma vitrina desde el mismo sitio.
# Se veía un cuerpo con dos cabezas. Ahora nadie se para a menos de STAND_GAP de otro.

## Distancia mínima entre dos clientes parados (en la fila o mirando una vitrina).
const STAND_GAP := 0.9


## Dónde se para cada puesto de la fila: el primero en la caja (como siempre) y los demás hacia la puerta, a
## STAND_GAP o más del anterior; si la línea no alcanza, en las casillas libres más cercanas a su final.
func queue_spots(count: int) -> Array[Vector3]:
	var spots: Array[Vector3] = []
	if register_spot == null or count <= 0:
		return spots
	var line := path_between(entrance, register_spot)
	line.reverse()
	for p in line:
		if spots.size() >= count:
			break
		var point := Vector3(p.x, walk_y, p.z)
		if _far_from_all(point, spots):
			spots.append(point)
	if spots.size() < count:
		spots.append_array(_free_spots_near(spots.back(), spots, count - spots.size()))
	while spots.size() < count:
		spots.append(spots.back())  # sin espacio (local lleno de muebles): como antes
	return spots


## Un sitio frente a una vitrina a STAND_GAP o más de los demás clientes (o el más lejos de ellos); sin
## vitrinas, la caja.
func _free_browse_spot(c: Customer) -> Vector3:
	if browse_rings.is_empty():
		return register_spot
	var taken: Array[Vector3] = []
	for other in customers:
		if other != c and is_instance_valid(other) and other is ShopCustomer \
				and (other as ShopCustomer).shop_state in [ShopCustomer.ShopState.ENTERING, ShopCustomer.ShopState.BROWSING]:
			taken.append((other as ShopCustomer).browse_spot)
	for q in queue:
		taken.append(q.queue_target)
	var rings := browse_rings.duplicate()
	rings.shuffle()
	var best: Vector3 = rings[0][0]
	var best_gap := -1.0
	for ring: Array in rings:
		for spot: Vector3 in ring:
			var gap := INF
			for t in taken:
				gap = minf(gap, Vector2(spot.x - t.x, spot.z - t.z).length())
			if gap >= STAND_GAP:
				return spot
			if gap > best_gap:
				best_gap = gap
				best = spot
	return best


func _far_from_all(point: Vector3, others: Array[Vector3]) -> bool:
	for o in others:
		if Vector2(point.x - o.x, point.z - o.z).length() < STAND_GAP - 0.01:
			return false
	return true


## Hasta `count` casillas libres cerca de `origin` (por orden de cercanía caminando), a STAND_GAP o más de
## `taken`, de las vitrinas y de la puerta.
func _free_spots_near(origin: Vector3, taken: Array[Vector3], count: int) -> Array[Vector3]:
	var found: Array[Vector3] = []
	var avoid: Array[Vector3] = taken.duplicate()
	avoid.append_array(browse_spots)
	avoid.append(register_spot)
	var door := cell_of(entrance)
	var start := cell_of(origin)
	var seen := {start: true}
	var frontier: Array[Vector2i] = [start]
	var steps := 0
	while not frontier.is_empty() and found.size() < count and steps < 400:
		var cell: Vector2i = frontier.pop_front()
		steps += 1
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var next := cell + d
			if seen.has(next) or not grid.region.has_point(next) or grid.is_point_solid(next):
				continue
			seen[next] = true
			frontier.append(next)
			var w := world_of(next)
			var point := Vector3(w.x, walk_y, w.z)
			if next != door and _far_from_all(point, avoid):
				found.append(point)
				avoid.append(point)
				if found.size() >= count:
					break
	return found
