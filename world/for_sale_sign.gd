class_name ForSaleSign
extends StaticBody3D
## Fachada de un local abandonado con letrero "SE VENDE". Al usarla (E) se abre la
## ficha del local para comprarlo. Cuando ya es del jugador, muestra el avance.

@export var local_id := "local_esperanza"

@onready var _status: Label3D = get_node_or_null("Status")

var _refresh := 0.0
## Segunda línea del letrero, más pequeña: el precio o el avance ("SE VENDE" arriba y "$450.00"
## abajo). Así el letrero cabe en la fachada.
var _second: Label3D


func _ready() -> void:
	if _status == null:
		return
	var facade := get_node_or_null("Facade") as GreyboxBlock
	var width := facade.size.x - 0.4 if facade else -1.0
	ArtText.apply(_status, ArtText.Size.SIGN, width)
	_status.set_meta(&"art_text_done", true)
	_status.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_second = Label3D.new()
	_second.name = "SecondLine"
	_second.billboard = _status.billboard
	_second.modulate = _status.modulate
	_second.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_status.add_child(_second)
	ArtText.apply(_second, ArtText.Size.HINT, width)
	_second.set_meta(&"art_text_done", true)
	_second.position = Vector3(0, -(ArtText.CAP_HEIGHT[ArtText.Size.SIGN] * 0.5 + 0.1
		+ ArtText.CAP_HEIGHT[ArtText.Size.HINT] * 0.75), 0)


func _process(delta: float) -> void:
	_refresh -= delta
	if _refresh <= 0.0 and _status:
		_refresh = 0.5
		var lines := _status_text().split(" · ", true, 1)
		_status.text = lines[0]
		_second.text = lines[1] if lines.size() > 1 else ""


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
