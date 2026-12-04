class_name LineData
extends Resource
## Una línea de la planta del segundo acto (Fase 13): la especie, sus cinco estaciones en orden (una es la máquina
## propia de la especie, que trabaja sola), la ganancia por caja y la puerta para abrirla. Cada línea es un archivo
## .tres en data/lines/ (en orden por `order`). Los números son provisionales (docs/fases/FASE_13.md, 3.9).

@export var id := ""
## Orden en la planta (1 = la primera línea, abierta desde el principio).
@export var order := 1
## Nombre de la línea, por ejemplo "Caballa en lata".
@export var name_key := ""
## La especie que procesa (para el nombre y el dibujo de los pescados en las bandejas).
@export var species: FishSpecies
## Nombre de la máquina propia (por ejemplo "Enlatadora") y de su mejora ("Selladora más rápida").
@export var machine_key := ""
@export var machine_upgrade_key := ""
## Qué hacer en el minijuego de la máquina (por ejemplo "Sella la lata cuando la aguja esté en verde").
@export var minigame_key := ""
## Nombre de cada estación, en orden (la de la máquina va en `machine_station`).
@export var station_keys: PackedStringArray = []
## Segundos por bandeja de cada estación a 1× (un operario o la máquina sin mejoras).
@export var station_seconds: PackedFloat32Array = []
@export var machine_station := 3
## Ganancia por caja sin mejoras, en dólares (el costo del pescado ya está descontado).
@export var base_profit := 6.0
## Precio de la puerta, en cajas de esta línea (0 = abierta desde el principio).
@export var door_boxes := 0
## Pescados dibujados en cada bandeja.
@export var tray_fish := 4
## Colores provisionales (en gris primero): la máquina y el producto (latas, frascos...).
@export var machine_color := Color(0.55, 0.58, 0.62)
@export var product_color := Color(0.75, 0.75, 0.78)
## Etapa de la empresa donde está la línea (Fase 14): 1 = el galpón de la finca, 2 = la nave, 3 = la planta con
## muelle, 4 = el complejo industrial. La línea no se puede abrir hasta comprar su etapa.
@export var stage := 1
## Subproducto (Fase 14): esta parte de lo que paga cada caja va al tanque de subproductos (aceite de hígado, huevas,
## piel, harina), que se vende solo cada noche. 0 = sin subproducto.
@export var byproduct_share := 0.0
@export var byproduct_key := ""
## Fase 15: una especie de cría (trucha y salmón: las jaulas del fiordo); las demás son de pesca (los barcos).
@export var farmed := false


func station_count() -> int:
	return station_keys.size()


func door_cost() -> float:
	return door_boxes * base_profit
