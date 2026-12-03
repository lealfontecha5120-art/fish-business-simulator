class_name LocalData
extends Resource
## Un local (propiedad) que se puede comprar, renovar y quedarse o vender.
## Un archivo .tres por local en data/locals/, editable desde el Inspector de Godot.

## Tareas de renovación en orden (la lista del tablero) y su clave de texto.
const TASKS: Array[String] = ["trash", "dirt", "tile", "crack", "window", "pipe", "electric", "paint"]
const TASK_KEYS := {
	"trash": "RENO_TASK_TRASH", "dirt": "RENO_TASK_DIRT", "tile": "RENO_TASK_TILE",
	"crack": "RENO_TASK_CRACK", "window": "RENO_TASK_WINDOW", "pipe": "RENO_TASK_PIPE",
	"electric": "RENO_TASK_ELECTRIC", "paint": "RENO_TASK_PAINT",
}

@export var id := ""
@export var name_key := ""
## Nombre cuando ya está renovado (opcional; si está vacío se usa name_key).
@export var renovated_name_key := ""
@export var description_key := ""
## Escena interior del local (renovación).
@export_file("*.tscn") var scene_path := ""
## Zona donde está el local.
@export var zone_id := "barrio"
## Tipo de propiedad: local para pescadería o casa para vivir.
@export_enum("shop", "home") var kind := "shop"
## Servicios (agua, luz) por cada día que la pescadería está abierta.
@export var utilities_per_day := 4.0
## Punto de la puerta por donde entran los clientes (X, Z).
@export var entrance := Vector2(0, 3.6)
## Estado al comprarlo: abandonado (hay que renovarlo) o listo para amoblar.
@export_enum("abandoned", "ready") var condition := "abandoned"
## Si no está vacío, se necesita el permiso de esa zona para comprarlo.
@export var requires_zone_permit := ""
## Si no está vacío, primero hay que tener ese otro local arreglado (Fase 12, Paso 5: el local listo de la
## plaza es para la segunda pescadería, no un atajo para saltarse la renovación del primero).
@export var requires_completed_local := ""
@export var size_m2 := 80.0
## Posición del lote en el mapa de la ciudad (0..1 en cada eje).
@export var map_position := Vector2(0.3, 0.5)
@export var price := 450.0
@export var required_reputation := 3.0
## Lo que vale renovado (si se vende).
@export var renovated_value := 950.0
@export_group("Interior (modo construir)")
## Rectángulo del piso donde se puede amoblar (X, Z en metros): mínimo y máximo.
@export var room_min := Vector2(-4.8, -3.8)
@export var room_max := Vector2(4.8, 3.8)
## Zonas que no se pueden ocupar (puerta, mostrador viejo, lavaplatos...): Rect2 en X, Z.
@export var blocked_areas: Array[Rect2] = []
## Funciones que el local ya trae (por ejemplo, un lavaplatos): {"sink": 1}.
@export var built_in := {}

@export_group("Renovación")
## Cuántos objetos tiene cada tarea en la escena (lo revisan las pruebas automáticas).
@export var task_counts := {}
## Costo de materiales por objeto (vidrio, baldosa, pintura...).
@export var material_costs := {}
## Pago al completar cada tarea completa (como en House Flipper).
@export var task_rewards := {}
## Segundos manteniendo clic para cada objeto (antes de mejoras).
@export var task_seconds := {}


func total_objects() -> int:
	var total := 0
	for t in TASKS:
		total += int(task_counts.get(t, 0))
	return total


func total_material_cost() -> float:
	var total := 0.0
	for t in TASKS:
		total += float(material_costs.get(t, 0.0)) * int(task_counts.get(t, 0))
	return total
