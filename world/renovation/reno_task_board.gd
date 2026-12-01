class_name RenoTaskBoard
extends StaticBody3D
## Tablero en la pared del local: abre la lista de tareas de la renovación.


func get_interaction_text() -> String:
	return tr("PROMPT_RENO_BOARD")


func interact(_player: Node) -> void:
	get_tree().call_group("menu_host", "open_menu", "reno_board")
