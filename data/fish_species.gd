class_name FishSpecies
extends Resource
## Datos de una especie de pescado. Cada especie es un archivo .tres en data/species/
## que se puede editar desde el Inspector de Godot sin programar.

## Identificador único (sin espacios), por ejemplo "mojarra".
@export var id := ""
## Clave de traducción del nombre (ver translations/textos.csv).
@export var name_key := ""
## Región donde se consigue y se vende ("colombia" o "norway"). Debe coincidir con la de la zona.
@export var region := "colombia"
## Precio base de compra en el mayorista, en US$ por kilo.
@export var wholesale_price_per_kg := 3.0
## Precio de referencia de venta en el barrio, en US$ por kilo.
@export var reference_price_per_kg := 5.0
## Peso mínimo y máximo de cada pescado, en kilos.
@export var min_weight_kg := 0.4
@export var max_weight_kg := 0.7
## Multiplica la velocidad a la que se daña (1 = normal, más alto = se daña más rápido).
@export var decay_multiplier := 1.0
## Probabilidad relativa de que un cliente del barrio pida esta especie.
@export var demand_weight := 1.0
## Color del modelo provisional.
@export var color := Color(0.7, 0.7, 0.75)
## Largo del modelo provisional, en metros.
@export var length_m := 0.4
## Modelo 3D opcional del pescado entero (por ejemplo de un pack CC0). Debe medir 1 m de
## largo y mirar hacia -X; se escala al largo de la especie. Si no hay, se dibuja con figuras.
@export var model_scene: PackedScene


func average_weight() -> float:
	return (min_weight_kg + max_weight_kg) * 0.5
