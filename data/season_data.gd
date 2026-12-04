class_name SeasonData
extends Resource
## Una temporada o fiesta del calendario (Semana Santa, Feria de Bucaramanga, temporada del
## bacalao en Noruega...). Se repite cada `cycle_days` días. Un .tres por temporada en data/seasons/.

@export var id := ""
@export var name_key := ""
@export var description_key := ""
## Región donde se celebra ("colombia" o "norway").
@export var region := "colombia"
## Se repite cada tantos días, empieza el día `start_day` (el primero es el día 1) y dura `duration_days`.
@export var cycle_days := 42
@export var start_day := 36
@export var duration_days := 7
## Multiplica la gente que pasa y entra a comprar.
@export var demand_multiplier := 1.0
## Multiplica la probabilidad del bus de turistas.
@export var tourist_bus_multiplier := 1.0
## Multiplica cuánto están dispuestos a pagar los clientes.
@export var price_tolerance_multiplier := 1.0
## Multiplica los precios del mayorista (todas las especies).
@export var wholesale_multiplier := 1.0
## Multiplicadores por especie: cuánto la piden (id → multiplicador) y su precio en el mayorista.
@export var species_demand := {}
@export var species_wholesale := {}
## Si dos temporadas caen el mismo día, gana la de mayor prioridad (las fiestas, antes que la quincena).
@export var priority := 0
## Fase 12, Paso 6 (que la temporada cambie cómo se juega): multiplica a quién llega (tipo de cliente → ×), la
## probabilidad de cada evento del día ("thief", "wedding", "influencer", "rival", "inspection" → ×) y cuántos
## pescados más pide cada cliente (las familias de Semana Santa compran para varios días).
@export var customer_weights := {}
@export var event_chances := {}
@export var quantity_bonus := 0
## Decoración de la calle mientras dura: "" (ninguna), "bunting" (banderines) o
## "fish_racks" (secaderos de pescado). Ver world/season_decor.gd.
@export var decor := ""
## Colores de los banderines (se repiten en orden).
@export var decor_colors: Array[Color] = []
## Fase 15 (las temporadas de la planta, región "plant"): cuánto más paga cada línea (id de la línea → ×) y cuánto
## más rápido van los camiones.
@export var line_price := {}
@export var truck_speed := 1.0


## ¿Está activa ese día?
func is_active_on(day: int) -> bool:
	if day < start_day or cycle_days <= 0:
		return false
	return (day - start_day) % cycle_days < duration_days
