class_name FishCart
extends StaticBody3D
## La carretilla: guarda el pescado (con hielo) y recibe las compras del mayorista.
## Se le puede poner pescado o bloques de hielo mirándola con algo en la mano.

const GROUP := "fish_cart"
## Columnas (a lo largo de X) y capas apiladas del exhibidor.
const SLOT_COLUMNS := 4
const SLOT_X := [0.14, 0.31, 0.48, 0.65]
const SLOT_BASE_Y := 0.95
const SLOT_LAYER_HEIGHT := 0.1

@onready var status_label: Label3D = $StatusLabel

var capacity := 12
## Hielo en la carretilla, de 0 a 100 %.
var ice_level := 0.0
var _slots: Array = []


func _ready() -> void:
	add_to_group(GROUP)
	capacity = GameState.balance.cart_capacity
	_slots.resize(capacity)
	_update_label()


func _process(delta: float) -> void:
	var hours := GameState.game_hours_per_second() * delta
	if hours > 0.0 and ice_level > 0.0:
		var melt := GameState.balance.ice_melt_per_hour * GameState.ice_melt_multiplier()
		ice_level = maxf(ice_level - melt * hours, 0.0)
	var cooled := ice_level > 0.0
	for fish in _slots:
		if fish:
			fish.cooled = cooled
	_update_label()


# --- Inventario -----------------------------------------------------------

func get_fish() -> Array[FishItem]:
	var result: Array[FishItem] = []
	for fish in _slots:
		if fish:
			result.append(fish)
	return result


func free_slots() -> int:
	return _slots.count(null)


func stock_of(species_id: String) -> int:
	var n := 0
	for fish in _slots:
		if fish and fish.species.id == species_id:
			n += 1
	return n


## Guarda un pescado en el primer espacio libre. Devuelve false si está llena.
func store_fish(fish: FishItem) -> bool:
	var index := _slots.find(null)
	if index == -1:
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
	fish.rotation = Vector3(0, PI * 0.5, 0)
	fish.cooled = ice_level > 0.0
	if not fish.grabbed.is_connected(_on_fish_grabbed):
		fish.grabbed.connect(_on_fish_grabbed.bind(fish))
	_update_label()
	return true


func _slot_position(index: int) -> Vector3:
	var column := index % SLOT_COLUMNS
	var layer := index / SLOT_COLUMNS
	return Vector3(SLOT_X[column], SLOT_BASE_Y + layer * SLOT_LAYER_HEIGHT, 0.0)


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
	if fish.grabbed.is_connected(_on_fish_grabbed):
		fish.grabbed.disconnect(_on_fish_grabbed)
	_update_label()


# --- Compras (las usa el mayorista) --------------------------------------

enum BuyResult { OK, NO_SPACE, NO_MONEY, FULL_ICE }


## Compra un pescado al precio de hoy y lo deja en la carretilla.
func buy_fish(species: FishSpecies) -> BuyResult:
	if free_slots() == 0:
		return BuyResult.NO_SPACE
	var weight := snappedf(randf_range(species.min_weight_kg, species.max_weight_kg), 0.01)
	var cost := snappedf(weight * GameState.get_wholesale_price(species.id), 0.01)
	if not GameState.spend(cost, "fish_cost"):
		return BuyResult.NO_MONEY
	store_fish(FishItem.create(species, weight, randf_range(92.0, 100.0)))
	return BuyResult.OK


func buy_ice() -> BuyResult:
	if ice_level >= 100.0:
		return BuyResult.FULL_ICE
	if not GameState.spend(GameState.balance.ice_bag_price, "ice_cost"):
		return BuyResult.NO_MONEY
	add_ice(GameState.balance.ice_per_bag)
	return BuyResult.OK


func add_ice(amount: float) -> void:
	ice_level = clampf(ice_level + amount, 0.0, 100.0)
	_update_label()


# --- Guardar entre días ------------------------------------------------

func export_state() -> Dictionary:
	var fish_data := []
	for fish in get_fish():
		fish_data.append(fish.to_dict())
	return {"ice": ice_level, "fish": fish_data}


## Reemplaza el contenido de la carretilla por el guardado.
func import_state(state: Dictionary) -> void:
	for fish in get_fish():
		remove_fish(fish)
		fish.queue_free()
	ice_level = clampf(float(state.get("ice", 0.0)), 0.0, 100.0)
	for data: Dictionary in state.get("fish", []):
		var fish := FishItem.from_dict(data)
		if fish == null or not store_fish(fish):
			break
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
	return tr("CART_STATUS") % [capacity - free_slots(), capacity, ice_level]


func _update_label() -> void:
	if status_label:
		status_label.text = tr("CART_STATUS") % [capacity - free_slots(), capacity, ice_level]
