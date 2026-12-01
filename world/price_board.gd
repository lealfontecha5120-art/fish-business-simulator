class_name PriceBoard
extends StaticBody3D
## Pizarra de precios junto a la carretilla. Muestra los precios y,
## al usarla (E), abre el menú para cambiarlos.

@onready var label: Label3D = $Label

var _refresh_timer := 0.0


func _process(delta: float) -> void:
	_refresh_timer -= delta
	if _refresh_timer <= 0.0:
		_refresh_timer = 0.5
		_update_label()


func get_interaction_text() -> String:
	return tr("PROMPT_PRICES")


func interact(_player: Node) -> void:
	get_tree().call_group("menu_host", "open_menu", "prices")


func _update_label() -> void:
	var lines: PackedStringArray = [tr("PRICES_BOARD_TITLE")]
	for s in GameState.get_zone_species():
		lines.append("%s  %s/kg" % [tr(s.name_key), GameState.format_money(GameState.get_sell_price(s.id))])
	label.text = "\n".join(lines)
