class_name FurnitureData
extends Resource
## Un mueble del catálogo del modo construir (vitrina, nevera, caja, planta...).
## Un archivo .tres por mueble en data/furniture/, editable desde el Inspector de Godot.

enum Category { COLD, DISPLAY, PREP, REGISTER, DECOR, SIGNS, BUILD, FLOOR, BED, LIVING, KITCHEN }
## Forma del modelo provisional.
enum Shape { BOX, COUNTER, GLASS_CASE, FRIDGE, CHEST, PLANT, SIGN, WALL, DOOR, TANK, LAMP, BENCH, REGISTER, SINK, FLOOR, BED, SOFA, TV,
	FLAG, HAMMOCK }

const CATEGORY_KEYS: Array[String] = ["FURNCAT_COLD", "FURNCAT_DISPLAY", "FURNCAT_PREP", "FURNCAT_REGISTER",
	"FURNCAT_DECOR", "FURNCAT_SIGNS", "FURNCAT_BUILD", "FURNCAT_FLOOR", "FURNCAT_BED", "FURNCAT_LIVING", "FURNCAT_KITCHEN"]
## Categorías que se ven en el modo construir de cada tipo de propiedad.
const SHOP_CATEGORIES: Array[int] = [Category.COLD, Category.DISPLAY, Category.PREP, Category.REGISTER,
	Category.DECOR, Category.SIGNS, Category.BUILD, Category.FLOOR]
const HOME_CATEGORIES: Array[int] = [Category.BED, Category.LIVING, Category.KITCHEN, Category.DECOR,
	Category.BUILD, Category.FLOOR]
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
@export var color := Color(0.7255, 0.702, 0.6588)
@export var accent_color := Color(0.1176, 0.6157, 0.7098)
## Material base del cuerpo (ArtMaterials.Kind: mate, barniz, vidrio o acero).
@export var finish := ArtMaterials.Kind.MATTE
## La cubierta es de hielo (mesa de hielo): usa el material del hielo en vez del color de acento.
@export var icy_top := false
## Funciones para abrir la pescadería: {"display": 1, "cold": 1, ...}.
@export var functions := {}
## Puntos de atractivo (decoración, letreros, acuario...).
@export var decor_points := 0
## Solo casa: descanso (cama) y comodidad (sofá, televisor, cocina...).
@export var rest := 0
@export var comfort := 0
## Solo pisos: color del piso al aplicarlo a todo el local (precio por m²).
@export var floor_color := Color(0.7255, 0.702, 0.6588)
## Modelo 3D opcional (por ejemplo de un pack CC0). Si hay, se usa en vez de las figuras.
@export var model_scene: PackedScene
## Tamaño real del modelo en metros (ancho, alto, fondo) para ajustarlo a su espacio.
## En (0, 0, 0) se usa tal cual.
@export var model_size := Vector3.ZERO


func is_floor() -> bool:
	return category == Category.FLOOR


## Tamaño real en metros (X, Z) según la rotación (0..3 = 0°, 90°, 180°, 270°).
func footprint(rotation_steps: int) -> Vector2:
	var size := Vector2(cells.x, cells.y) * 0.5
	return Vector2(size.y, size.x) if rotation_steps % 2 == 1 else size


## Precio de aplicar un piso a un local (por m²).
func floor_price(area_m2: float) -> float:
	return snappedf(price * area_m2, 1.0)
