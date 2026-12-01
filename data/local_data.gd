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
@export var description_key := ""
## Escena interior del local (renovación).
@export_file("*.tscn") var scene_path := ""
## Zona donde está el local.
@export var zone_id := "barrio"
@export var price := 450.0
@export var required_reputation := 3.0
## Lo que vale renovado (si se vende).
@export var renovated_value := 950.0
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
