class_name ShopStock
extends FishCart
## Inventario de la pescadería propia: el pescado se guarda en las vitrinas (se ve) y en
## las neveras (adentro). Todo está refrigerado: no necesita hielo. Usa la misma lógica
## de la carretilla (comprar, guardar, sacar), con otra capacidad y otras posiciones.

## Pescados por cada punto de "exhibición" y de "refrigeración" de los muebles.
const PER_DISPLAY := 6
const PER_COLD := 8

## Posiciones (globales) de cada espacio y cuántos son de vitrina (el resto, nevera).
var points: Array[Vector3] = []
var display_slots := 0
## Distancia de cada espacio a su superficie (solo dibujo; ver FishCart._rest_height).
var _rests: Array[float] = []
## Espacio de debajo de cada espacio en las vitrinas de dos capas (-1 si va sobre el hielo).
var _below: Array[int] = []


## Calcula los espacios según los muebles colocados en el local.
func setup_from(placed: Array[PlacedFurniture]) -> void:
	points.clear()
	_rests.clear()
	_below.clear()
	var cold_points: Array[Vector3] = []
	for p in placed:
		var display := int(p.data.functions.get("display", 0))
		var cold := int(p.data.functions.get("cold", 0))
		var basis := Basis(Vector3.UP, -p.rotation_steps * PI * 0.5)
		var fp := p.data.footprint(0)
		for i in display * PER_DISPLAY:
			var col := i % 3
			var row := (i / 3) % 2
			var local := Vector3((col - 1) * fp.x * 0.3, p.data.height * 0.55 + 0.08 + (i / 6) * 0.1, (row - 0.5) * fp.y * 0.4)
			# La segunda capa (de 6 en 6) va encima de la primera (se apoya en sus pescados).
			_below.append(points.size() - PER_DISPLAY if i >= PER_DISPLAY else -1)
			points.append(Vector3(p.center.x, 0, p.center.y) + basis * local)
			# La bandeja de hielo de la vitrina queda a 0.595 del alto (FurnitureVisual, GLASS_CASE).
			_rests.append(0.08 - p.data.height * 0.045)
		for i in cold * PER_COLD:
			var local := Vector3(((i % 4) - 1.5) * fp.x * 0.18, 0.3 + (i / 4) * 0.25, 0.0)
			cold_points.append(Vector3(p.center.x, 0, p.center.y) + basis * local)
	display_slots = points.size()
	points.append_array(cold_points)
	for i in cold_points.size():
		_rests.append(0.06)
		_below.append(-1)
	refresh_vehicle()


func refresh_vehicle() -> void:
	if _slots.size() < points.size():
		_slots.resize(points.size())
	capacity = maxi(points.size(), _slots.size() - _slots.count(null))
	_update_label()


func _process(delta: float) -> void:
	ice_level = 100.0
	for fish in _slots:
		if fish:
			fish.cooled = true
	_mark_timer -= delta
	if _mark_timer <= 0.0:
		_mark_timer = 0.2
		mark_wanted_fish()


## Fase 22 (P-75): en las vitrinas, como en la carretilla (P-11), brilla el pescado que sirve para el pedido de quien
## está primero (y no el dañado).
var _mark_timer := 0.0


func mark_wanted_fish() -> void:
	var spawner := get_tree().get_first_node_in_group(CustomerSpawner.GROUP) as CustomerSpawner if is_inside_tree() else null
	var order := spawner.get_front_order() if spawner and GameState.day_running else null
	for i in mini(display_slots, _slots.size()):
		var fish: FishItem = _slots[i]
		if fish and is_instance_valid(fish):
			fish.set_highlight(order != null and fish.is_compatible_with(order) and fish.get_quality() != Economy.Quality.BAD)


func _slot_position(index: int) -> Vector3:
	if points.is_empty():
		return Vector3.ZERO
	if index < points.size():
		return points[index] - global_position
	# Por si acaso (no debería pasar): encima del último espacio, nunca en el piso del centro.
	return points[index % points.size()] - global_position + Vector3(0, 0.12 * (index / points.size()), 0)


func _base_rest(index: int) -> float:
	return _rests[index] if index < _rests.size() else 0.06


func _below_index(index: int) -> int:
	return _below[index] if index < _below.size() else -1


func _above_index(index: int) -> int:
	return _below.find(index) if index >= 0 else -1


## En las vitrinas la capa de arriba se corre 6 cm hacia el fondo: así asoma el lomo del pescado de
## abajo (sin correrse lo tapaba entero; revisión del Paso 2).
func _rest_offset(index: int) -> Vector3:
	return Vector3(0, 0, -0.06) if _below_index(index) >= 0 else Vector3.ZERO


## En las vitrinas todos miran al mismo lado (ordenados).
func _rest_yaw(_index: int) -> float:
	return 0.0


## Espacios para pescado que da un mueble (vitrinas y neveras).
static func slots_of(f: FurnitureData) -> int:
	return int(f.functions.get("display", 0)) * PER_DISPLAY + int(f.functions.get("cold", 0)) * PER_COLD


## Compra con precio de distribuidor (más barato que en la calle).
func buy_fish(species: FishSpecies) -> BuyResult:
	if free_slots() == 0:
		return BuyResult.NO_SPACE
	var weight := snappedf(randf_range(species.min_weight_kg, species.max_weight_kg), 0.01)
	var price := GameState.get_wholesale_price(species.id) * (1.0 - GameState.balance.shop_wholesale_discount)
	var cost := snappedf(weight * price, 0.01)
	if not GameState.spend(cost, "fish_cost"):
		return BuyResult.NO_MONEY
	store_fish(FishItem.create(species, weight, randf_range(94.0, 100.0)))
	GameState.mark_tutorial("bought")
	return BuyResult.OK


func buy_ice() -> BuyResult:
	return BuyResult.FULL_ICE


func can_receive(item: PickableItem) -> bool:
	return item is FishItem and free_slots() > 0


## En la pescadería no hay carretilla: el pescado se guarda en las neveras y vitrinas (revisión 3 del Paso 2).
func get_receive_text(item: PickableItem) -> String:
	if item is FishItem:
		return tr("PROMPT_STORE_FISH_SHOP") if free_slots() > 0 else tr("SHOP_STORAGE_FULL")
	return ""


## Saca de la nevera un pescado (de la especie del pedido actual si hay) y lo da al jugador.
func take_from_cold(player: Node, species_id := "") -> bool:
	var chosen: FishItem = null
	for i in range(display_slots, _slots.size()):
		var fish: FishItem = _slots[i]
		if fish and (chosen == null or (species_id != "" and fish.species.id == species_id and chosen.species.id != species_id)):
			chosen = fish
	if chosen == null:
		return false
	player.interactor.grab(chosen)
	return true


func cold_count() -> int:
	var n := 0
	for i in range(display_slots, _slots.size()):
		if _slots[i]:
			n += 1
	return n


func get_status_text() -> String:
	return tr("SHOP_STOCK_STATUS") % [capacity - free_slots(), capacity]
