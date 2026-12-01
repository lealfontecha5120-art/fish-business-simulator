class_name ZoneData
extends Resource
## Datos de una zona de venta (barrio, plaza de mercado...). Un archivo .tres por zona
## en data/zones/, editable desde el Inspector de Godot.

@export var id := ""
@export var name_key := ""
## Descripción corta para el menú de zonas.
@export var description_key := ""
## Escena 3D de la zona.
@export_file("*.tscn") var scene_path := ""
## Orden en los menús (menor primero).
@export var order := 0
## Región: define qué especies hay ("colombia" o "norway").
@export var region := "colombia"
## Multiplica lo rápido que se daña el pescado por el clima de la región (frío = menos de 1).
@export var climate_decay := 1.0

@export_group("Clientes")
## Personas que pasan en una hora de juego.
@export var passersby_per_hour := 10.0
## Probabilidad de que alguien que pasa quiera comprar.
@export var base_interest := 0.6
## Peso de cada tipo de cliente (id del tipo → peso relativo).
@export var customer_weights := {}
## Multiplicador de demanda por especie (id → multiplicador). Las que falten valen 1.
@export var species_demand := {}
## Afluencia extra los sábados y domingos.
@export var weekend_multiplier := 1.0
## Probabilidad diaria de que llegue un bus de turistas.
@export var tourist_bus_chance := 0.0

@export_group("Precios y costos")
## Multiplica el precio de referencia (lo que la gente de la zona considera justo).
@export var price_level := 1.0
## Costo diario de trabajar aquí (permiso de calle o arriendo del puesto).
@export var daily_cost := 2.0

@export_group("Desbloqueo")
@export var unlock_reputation := 0.0
## Pago único para obtener el permiso de la zona.
@export var unlock_cost := 0.0
