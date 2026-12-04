class_name CustomerType
extends Resource
## Un tipo de cliente (vecina habitual, regateador, turista...). Un archivo .tres por
## tipo en data/customers/, editable desde el Inspector de Godot.

enum Hat { NONE, CAP, CHEF, SUN_HAT, SCARF }

@export var id := ""
@export var name_key := ""
## Color del cuerpo (modelo provisional) y del sombrero.
@export var color := Color(0.6, 0.6, 0.6)
@export var hat: Hat = Hat.NONE
## Modelos 3D opcionales (por ejemplo de un pack CC0). Si hay, se usa uno al azar en vez
## de la persona hecha con figuras. Deben medir unos 1.7 m y mirar hacia -Z.
@export var model_scenes: Array[PackedScene] = []
@export var hat_color := Color(1, 1, 1)

## Fase 19 (P-02, D-333): desde qué día de la partida llega este tipo de cliente. Los clientes nuevos llegan de a uno en
## los primeros días (antes llegaban los seis el primer día): cada uno trae su manera de comprar, de a una por vez.
@export var first_day := 1
@export_group("Comportamiento")
## Multiplica la paciencia base.
@export var patience_multiplier := 1.0
## Multiplica lo máximo que está dispuesto a pagar.
@export var price_tolerance_multiplier := 1.0
## Multiplica la propina.
@export var tip_multiplier := 1.0
## Probabilidad de cada preparación (entero, limpio, postas, filete). Vacío = la de la zona.
@export var prep_weights: Array[float] = []
## Multiplicador de preferencia por especie (id → multiplicador).
@export var species_preference := {}
## Calidad mínima que acepta (0 fresco, 1 bueno, 2 regular).
@export var min_quality := 2
## Cuántos pescados pide.
@export var quantity_min := 1
@export var quantity_max := 1
## Si pide descuento al recibir el pedido.
@export var haggles := false
## Descuento que pide (0.15 = 15 %).
@export var haggle_discount := 0.15
## Probabilidad de comprar igual si no se le da el descuento.
@export var haggle_accepts_full_price := 0.6
