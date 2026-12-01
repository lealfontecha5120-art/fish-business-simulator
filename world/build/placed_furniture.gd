class_name PlacedFurniture
extends StaticBody3D
## Un mueble colocado en un local. Choca con el jugador (capa mundo) y se puede
## seleccionar en el modo construir (capa 6, "muebles").

const LAYER_FURNITURE := 32

var data: FurnitureData
## Rotación en pasos de 90° (0..3).
var rotation_steps := 0
## Centro del mueble en el piso (X, Z).
var center := Vector2.ZERO
## Inventario de la pescadería (para sacar pescado de la nevera) y sitio (para dormir).
var stock: ShopStock
var site: Node


static func create(p_data: FurnitureData, p_center: Vector2, p_rotation: int) -> PlacedFurniture:
	var f := PlacedFurniture.new()
	f.data = p_data
	f.center = p_center
	f.rotation_steps = p_rotation
	f.name = "Furniture_%s" % p_data.id
	return f


func _ready() -> void:
	collision_layer = 1 | LAYER_FURNITURE
	collision_mask = 0
	add_child(FurnitureVisual.build(data))
	FurnitureVisual.add_collision(self, data)
	apply_transform()


func apply_transform() -> void:
	position = Vector3(center.x, 0.0, center.y)
	rotation = Vector3(0, -rotation_steps * PI * 0.5, 0)


## Rectángulo que ocupa en el piso (X, Z).
func get_rect() -> Rect2:
	var fp := data.footprint(rotation_steps)
	return Rect2(center - fp * 0.5, fp)


# --- Interacción (nevera de la pescadería, cama de la casa) ------------

func get_interaction_text() -> String:
	if stock and data.functions.has("cold"):
		return tr("PROMPT_FRIDGE") % stock.cold_count()
	if data.rest > 0 and site and GameState.activity_mode == "home":
		return tr("PROMPT_SLEEP")
	if _is_shop_price_board():
		return tr("PROMPT_PRICES")
	return ""


## La pizarra de precios de una pescadería abierta sirve para cambiar los precios.
func _is_shop_price_board() -> bool:
	return data.id == "price_chalk" and GameState.is_shop_open()


func interact(player: Node) -> void:
	if stock and data.functions.has("cold"):
		var spawner := get_tree().get_first_node_in_group(CustomerSpawner.GROUP) as CustomerSpawner
		var order := spawner.get_front_order() if spawner else null
		stock.take_from_cold(player, order.species_id if order else "")
	elif data.rest > 0 and site and GameState.activity_mode == "home" and site.has_method("end_day_early"):
		site.end_day_early()
	elif _is_shop_price_board():
		get_tree().call_group("menu_host", "open_menu", "prices")


## Neveras y vitrinas de la pescadería abierta reciben pescado (para devolver uno que se sacó).
func is_storage() -> bool:
	return stock != null and (data.functions.has("cold") or data.functions.has("display"))


func can_receive(item: PickableItem) -> bool:
	return is_storage() and stock.can_receive(item)


func get_receive_text(item: PickableItem) -> String:
	if not is_storage() or not item is FishItem:
		return ""
	return tr("PROMPT_STORE_FISH_SHOP") if stock.can_receive(item) else tr("SHOP_STORAGE_FULL")


func receive(item: PickableItem) -> bool:
	return can_receive(item) and stock.store_fish(item as FishItem)


func to_dict() -> Dictionary:
	return {"id": data.id, "x": center.x, "z": center.y, "rot": rotation_steps}
