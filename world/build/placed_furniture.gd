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


func to_dict() -> Dictionary:
	return {"id": data.id, "x": center.x, "z": center.y, "rot": rotation_steps}
