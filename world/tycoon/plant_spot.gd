class_name PlantSpot
extends StaticBody3D
## Algo que se usa en la finca (Fase 13): el tablero de una línea, la puerta de la línea siguiente, la oficina,
## la cabaña (dormir), el cuarto frío y el camión (estos dos solo dicen cómo van). El texto y lo que pasa al usarlo
## los pone la finca (PlantSite) con dos funciones.

## Qué es: "board", "door", "office", "cabin", "cold" o "truck".
var kind := ""
## La línea (para el tablero, la puerta y el cuarto frío).
var line := 0
var text_func: Callable
var use_func: Callable


func get_interaction_text() -> String:
	return text_func.call() if text_func.is_valid() else ""


func interact(_player: Node) -> void:
	if use_func.is_valid():
		use_func.call()
