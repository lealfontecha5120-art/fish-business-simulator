class_name Wholesaler
extends StaticBody3D
## Camión del mayorista. Al usarlo (E) se abre el menú de compras.
## Lo comprado lo lleva el ayudante directo a la carretilla.


func get_interaction_text() -> String:
	return tr("PROMPT_WHOLESALE")


func interact(_player: Node) -> void:
	get_tree().call_group("menu_host", "open_menu", "wholesale")
