class_name FishCart
extends StaticBody3D
## La carretilla: guarda el pescado (con hielo) y recibe las compras del mayorista.
## Se le puede poner pescado o bloques de hielo mirándola con algo en la mano.

const GROUP := "fish_cart"
## Posiciones del exhibidor: columnas (X) y filas (Z) por capa; las capas se apilan.
const SLOT_X := [0.22, 0.58]
const SLOT_Z := [-0.28, 0.0, 0.28]
const SLOT_BASE_Y := 0.95
const SLOT_LAYER_HEIGHT := 0.1
## Altura de la cama de hielo (fish_cart.tscn, IceBed): ahí se acuestan los pescados (solo dibujo).
const ICE_TOP_Y := 0.88
## Nodos con el modelo de cada vehículo (nivel 1, 2 y 3).
const VEHICLE_NODES := ["VehicleCart", "VehicleTricycle", "VehicleStall"]

@onready var status_label: Label3D = get_node_or_null("StatusLabel")

var capacity := 12
## Hielo en la carretilla, de 0 a 100 %.
var ice_level := 0.0
## Hielo picado de la cama de hielo (CartVisual, G5) y si ya se buscó.
var _chunks: Node3D
var _chunks_checked := false
## Limones para dar ñapa al regatear.
var lemons := 0
var _slots: Array = []


func _ready() -> void:
	add_to_group(GROUP)
	GameState.tool_bought.connect(func(_tool: ToolData) -> void: refresh_vehicle())
	refresh_vehicle()


## Ajusta la capacidad y el modelo al vehículo que tiene el jugador.
func refresh_vehicle() -> void:
	var new_capacity := GameState.cart_capacity()
	if new_capacity > _slots.size():
		_slots.resize(new_capacity)
	capacity = maxi(new_capacity, _slots.size() - _slots.count(null))
	var level := GameState.get_active_tool(ToolData.Category.VEHICLE).level
	for i in VEHICLE_NODES.size():
		var node := get_node_or_null(VEHICLE_NODES[i]) as Node3D
		if node:
			node.visible = i + 1 == level
			# Los vehículos que no se usan tampoco chocan (Fase 12, Paso 2, revisión 3: la pared invisible del
			# puesto quedaba entre la carretilla y la acera, tapaba a los clientes y no se les podía entregar).
			for shape: CollisionShape3D in node.find_children("*", "CollisionShape3D", true, false):
				shape.disabled = not node.visible
	_update_label()


func _process(delta: float) -> void:
	var hours := GameState.game_hours_per_second() * delta
	if hours > 0.0 and ice_level > 0.0:
		var melt := GameState.balance.ice_melt_per_hour * GameState.ice_melt_multiplier() * GameState.tool_effect("ice_melt")
		ice_level = maxf(ice_level - melt * hours, 0.0)
	var cooled := ice_level > 0.0
	for fish in _slots:
		if fish:
			fish.cooled = cooled
	# El hielo picado se ve mientras queda hielo (G5, solo dibujo).
	if not _chunks_checked:
		_chunks_checked = true
		_chunks = get_node_or_null("IceChunks") as Node3D
	if _chunks and _chunks.visible != cooled:
		_chunks.visible = cooled
	_update_label()


# --- Inventario -----------------------------------------------------------

func get_fish() -> Array[FishItem]:
	var result: Array[FishItem] = []
	for fish in _slots:
		if fish:
			result.append(fish)
	return result


func free_slots() -> int:
	var used := _slots.size() - _slots.count(null)
	return maxi(capacity - used, 0)


func stock_of(species_id: String) -> int:
	var n := 0
	for fish in _slots:
		if fish and fish.species.id == species_id:
			n += 1
	return n


## Guarda un pescado en el primer espacio libre. Devuelve false si está llena.
func store_fish(fish: FishItem) -> bool:
	var index := _slots.find(null)
	if index == -1 or free_slots() == 0:
		return false
	_slots[index] = fish
	if fish.get_parent() == null:
		add_child(fish)
	elif fish.get_parent() != self:
		fish.reparent(self)
	fish.freeze = true
	fish.linear_velocity = Vector3.ZERO
	fish.angular_velocity = Vector3.ZERO
	fish.position = _slot_position(index)
	fish.rotation = Vector3.ZERO
	fish.set_rest_height(_rest_height(index), _rest_yaw(index), _rest_offset(index))
	fish.cooled = ice_level > 0.0
	_refresh_rest(_above_index(index))
	if not fish.grabbed.is_connected(_on_fish_grabbed):
		fish.grabbed.connect(_on_fish_grabbed.bind(fish))
	_update_label()
	return true


func _slot_position(index: int) -> Vector3:
	var per_layer := SLOT_X.size() * SLOT_Z.size()
	var in_layer := index % per_layer
	var layer := index / per_layer
	return Vector3(SLOT_X[in_layer % SLOT_X.size()], SLOT_BASE_Y + layer * SLOT_LAYER_HEIGHT,
		SLOT_Z[in_layer / SLOT_X.size()])


## Distancia del centro de un espacio a la superficie donde se acuesta el pescado: el hielo o,
## en la capa de arriba, la cara de arriba del pescado de abajo (su grueso real: con una altura
## fija se atravesaban). Solo mueve el dibujo, no el choque.
func _rest_height(index: int) -> float:
	var below := _below_index(index)
	if below < 0:
		return _base_rest(index)
	var slot_y := _slot_position(index).y
	var below_y := _slot_position(below).y
	var under := _slots[below] as FishItem if below < _slots.size() else null
	if under == null or not is_instance_valid(under):
		# Sin pescado debajo, baja hasta donde estaría el de abajo.
		return slot_y - below_y + _base_rest(below)
	return slot_y - (below_y - under.rest_height + under.visual_thickness() + 0.004)


## Distancia al hielo de un espacio de la capa de abajo. La segunda columna queda un poco más
## alta: sus colas se montan sobre las de la primera (no se cruzan).
func _base_rest(index: int) -> float:
	var per_layer := SLOT_X.size() * SLOT_Z.size()
	var lift := 0.025 if (index % per_layer) % SLOT_X.size() == 1 else 0.0
	return SLOT_BASE_Y - ICE_TOP_Y - lift


## Espacio que queda justo debajo (-1 si va sobre el hielo) y justo encima (-1 si no hay).
func _below_index(index: int) -> int:
	var per_layer := SLOT_X.size() * SLOT_Z.size()
	return index - per_layer if index >= per_layer else -1


func _above_index(index: int) -> int:
	var per_layer := SLOT_X.size() * SLOT_Z.size()
	return index + per_layer if index + per_layer < _slots.size() else -1


## La capa de arriba se corre unos centímetros para que se vea el pescado de abajo. Solo dibujo.
func _rest_offset(index: int) -> Vector3:
	var per_layer := SLOT_X.size() * SLOT_Z.size()
	if index < per_layer:
		return Vector3.ZERO
	var row := (index % per_layer) / SLOT_X.size()
	return Vector3(0, 0, -0.07 if row == SLOT_Z.size() - 1 else 0.07)


## Vuelve a apoyar el dibujo del pescado de un espacio (cuando cambia el de abajo).
func _refresh_rest(index: int) -> void:
	if index < 0 or index >= _slots.size():
		return
	var f := _slots[index] as FishItem
	if f and is_instance_valid(f):
		f.set_rest_height(_rest_height(index), _rest_yaw(index), _rest_offset(index))


## Giro del dibujo en la carretilla: cada columna mira a un lado (las colas quedan al centro) y
## cada pescado un poco torcido, como en un puesto de verdad.
func _rest_yaw(index: int) -> float:
	var per_layer := SLOT_X.size() * SLOT_Z.size()
	var in_layer := index % per_layer
	var tilt := [0.12, -0.08, 0.1][(in_layer / SLOT_X.size()) % 3] as float
	if index >= per_layer:
		tilt = -tilt
	return (PI if in_layer % SLOT_X.size() == 1 else 0.0) + tilt


func _on_fish_grabbed(fish: FishItem) -> void:
	remove_fish(fish)
	# Al sacarlo de la carretilla pasa a ser parte del mundo (no de la carretilla).
	var world := get_parent()
	if world and fish.get_parent() == self:
		fish.reparent(world)


func remove_fish(fish: FishItem) -> void:
	var index := _slots.find(fish)
	if index != -1:
		_slots[index] = null
	fish.cooled = false
	fish.set_rest_height(-1.0)
	if index != -1:
		_refresh_rest(_above_index(index))
	if fish.grabbed.is_connected(_on_fish_grabbed):
		fish.grabbed.disconnect(_on_fish_grabbed)
	_update_label()


# --- Compras (las usa el mayorista) --------------------------------------

enum BuyResult { OK, NO_SPACE, NO_MONEY, FULL_ICE }


## Compra un paquete de limones para la ñapa.
func buy_lemons() -> BuyResult:
	var b := GameState.balance
	if not GameState.spend(b.lemon_pack_price, "ice_cost"):
		return BuyResult.NO_MONEY
	lemons += b.lemon_pack_size
	_update_label()
	return BuyResult.OK


## Usa un limón para una ñapa. Devuelve false si no hay.
func use_lemon() -> bool:
	if lemons <= 0:
		return false
	lemons -= 1
	_update_label()
	return true


## Compra un pescado al precio de hoy y lo deja en la carretilla.
func buy_fish(species: FishSpecies) -> BuyResult:
	if free_slots() == 0:
		return BuyResult.NO_SPACE
	var weight := snappedf(randf_range(species.min_weight_kg, species.max_weight_kg), 0.01)
	var cost := snappedf(weight * GameState.get_wholesale_price(species.id), 0.01)
	if not GameState.spend(cost, "fish_cost"):
		return BuyResult.NO_MONEY
	store_fish(FishItem.create(species, weight, randf_range(92.0, 100.0)))
	GameState.mark_tutorial("bought")
	Audio.play("slap", -8.0, 0.1, 0.12)
	return BuyResult.OK


func buy_ice() -> BuyResult:
	if ice_level >= 100.0:
		return BuyResult.FULL_ICE
	if not GameState.spend(GameState.balance.ice_bag_price, "ice_cost"):
		return BuyResult.NO_MONEY
	add_ice(GameState.balance.ice_per_bag)
	Audio.play("ice", -2.0)
	return BuyResult.OK


func add_ice(amount: float) -> void:
	ice_level = clampf(ice_level + amount, 0.0, 100.0)
	_update_label()
	# Hielo nuevo: unas chispitas blancas sobre la carretilla (Fase 12, Paso 3).
	if amount > 0.0 and is_inside_tree():
		var burst := AmbientFx.sparkle(Color(0.88, 0.96, 1.0), 12)
		AmbientFx.start_at(self, burst, to_global(Vector3(0, 1.0, 0)))


# --- Guardar entre días ------------------------------------------------

func export_state() -> Dictionary:
	var fish_data := []
	for fish in get_fish():
		fish_data.append(fish.to_dict())
	return {"ice": ice_level, "fish": fish_data, "lemons": lemons}


## Reemplaza el contenido de la carretilla por el guardado.
func import_state(state: Dictionary) -> void:
	for fish in get_fish():
		remove_fish(fish)
		fish.queue_free()
	ice_level = clampf(float(state.get("ice", 0.0)), 0.0, 100.0)
	lemons = maxi(int(state.get("lemons", 0)), 0)
	# Si trae más pescado del que cabe hoy (por ejemplo, del puesto fijo de la plaza a otra zona),
	# se queda con todo: nunca se pierde pescado pagado.
	var saved: Array = state.get("fish", [])
	if saved.size() > _slots.size():
		_slots.resize(saved.size())
	capacity = maxi(capacity, saved.size())
	for data: Dictionary in saved:
		var fish := FishItem.from_dict(data)
		if fish == null:
			continue  # una especie que ya no existe no borra el resto
		if not store_fish(fish):
			fish.queue_free()
	_update_label()


# --- Recibir objetos de la mano del jugador -----------------------------

func can_receive(item: PickableItem) -> bool:
	if item is FishItem:
		return free_slots() > 0
	return item.item_name_key == "ITEM_ICE"


func get_receive_text(item: PickableItem) -> String:
	if item is FishItem:
		return tr("PROMPT_STORE_FISH") if free_slots() > 0 else tr("CART_FULL")
	if item.item_name_key == "ITEM_ICE":
		return tr("PROMPT_ADD_ICE")
	return ""


## Devuelve true si la carretilla se quedó con el objeto.
func receive(item: PickableItem) -> bool:
	if not can_receive(item):
		return false
	if item is FishItem:
		item.is_held = false
		item.gravity_scale = 1.0
		return store_fish(item)
	add_ice(GameState.balance.ice_per_bag)
	item.queue_free()
	return true


func get_interaction_text() -> String:
	return get_status_text()


func get_status_text() -> String:
	var text := tr("CART_STATUS") % [capacity - free_slots(), capacity, ice_level]
	if lemons > 0:
		text += " · " + tr("CART_LEMONS") % lemons
	return text


func _update_label() -> void:
	if status_label:
		status_label.text = get_status_text()
