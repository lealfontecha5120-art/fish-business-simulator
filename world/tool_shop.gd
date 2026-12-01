class_name ToolShop
extends StaticBody3D
## Ferretería: al usarla (E) se abre el menú de herramientas y mejoras.


func get_interaction_text() -> String:
	return tr("PROMPT_TOOL_SHOP")


func interact(_player: Node) -> void:
	get_tree().call_group("menu_host", "open_menu", "tools")
