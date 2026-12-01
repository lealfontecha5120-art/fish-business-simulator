class_name FurnitureData
extends Resource
## Un mueble del catálogo del modo construir (vitrina, nevera, caja, planta...).
## Un archivo .tres por mueble en data/furniture/, editable desde el Inspector de Godot.

enum Category { COLD, DISPLAY, PREP, REGISTER, DECOR, SIGNS, BUILD, FLOOR }
## Forma del modelo provisional.
enum Shape { BOX, COUNTER, GLASS_CASE, FRIDGE, CHEST, PLANT, SIGN, WALL, DOOR, TANK, LAMP, BENCH, REGISTER, SINK, FLOOR }

const CATEGORY_KEYS: Array[String] = ["FURNCAT_COLD", "FURNCAT_DISPLAY", "FURNCAT_PREP", "FURNCAT_REGISTER",
	"FURNCAT_DECOR", "FURNCAT_SIGNS", "FURNCAT_BUILD", "FURNCAT_FLOOR"]
## Funciones que cuentan para "lista para abrir la pescadería".
const FUNCTION_KEYS := {"cold": "FURNFUNC_COLD", "display": "FURNFUNC_DISPLAY", "prep": "FURNFUNC_PREP",
	"register": "FURNFUNC_REGISTER", "sink": "FURNFUNC_SINK"}

@export var id := ""
@export var name_key := ""
@export var category: Category = Category.DECOR
@export var price := 50.0
@export var required_reputation := 0.0
## Tamaño en casillas de la rejilla (cada casilla mide 0.5 m).
@export var cells := Vector2i(2, 1)
@export var height := 1.0
@export var shape: Shape = Shape.BOX
@export var color := Color(0.8, 0.8, 0.8)
@export var accent_color := Color(0.3, 0.6, 0.8)
## Funciones para abrir la pescadería: {"display": 1, "cold": 1, ...}.
@export var functions := {}
## Puntos de atractivo (decoración, letreros, acuario...).
@export var decor_points := 0
## Solo pisos: color del piso al aplicarlo a todo el local (precio por m²).
@export var floor_color := Color(0.8, 0.74, 0.64)


func is_floor() -> bool:
	return category == Category.FLOOR


## Tamaño real en metros (X, Z) según la rotación (0..3 = 0°, 90°, 180°, 270°).
func footprint(rotation_steps: int) -> Vector2:
	var size := Vector2(cells.x, cells.y) * 0.5
	return Vector2(size.y, size.x) if rotation_steps % 2 == 1 else size


## Precio de aplicar un piso a un local (por m²).
func floor_price(area_m2: float) -> float:
	return snappedf(price * area_m2, 1.0)
