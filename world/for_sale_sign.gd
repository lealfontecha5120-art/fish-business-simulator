class_name ForSaleSign
extends StaticBody3D
## Fachada de un local abandonado con letrero "SE VENDE". Al usarla (E) se abre la
## ficha del local para comprarlo. Cuando ya es del jugador, muestra el avance.

@export var local_id := "local_esperanza"

@onready var _status: Label3D = get_node_or_null("Status")

var _refresh := 0.0


func _process(delta: float) -> void:
	_refresh -= delta
	if _refresh <= 0.0 and _status:
		_refresh = 0.5
		_status.text = _status_text()


func _status_text() -> String:
	var l := GameState.get_local(local_id)
	if l == null:
		return ""
	var p := GameState.get_property(local_id)
	if p.sold:
		return tr("LOCAL_SIGN_SOLD")
	if p.owned:
		return tr("LOCAL_SIGN_OWNED") % int(GameState.renovation_progress(local_id) * 100)
	return tr("LOCAL_SIGN_FOR_SALE") % GameState.format_money(l.price)


func get_interaction_text() -> String:
	return tr("PROMPT_LOCAL") % _status_text()


func interact(_player: Node) -> void:
	get_tree().call_group("menu_host", "open_property_menu", local_id)
