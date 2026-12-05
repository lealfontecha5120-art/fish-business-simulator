class_name PropertyMenu
extends GameMenu
## Ficha de un local en venta: precio, valor después de renovar, requisitos y compra.

var local_id := ""

var _title: Label
var _body: Label
var _buy: Button
var _message: Label


func _init() -> void:
	panel_width = 760.0


func _build(column: VBoxContainer) -> void:
	_title = make_label("", 0, false)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", UIStyle.SIZE_SUBTITLE)
	_title.add_theme_font_override("font", UIStyle.font_title(700))  # títulos en Baloo 2
	column.add_child(_title)
	_body = make_label("", 0, false)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_body)
	_message = make_label("", 0, false)
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_message)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	column.add_child(row)
	_buy = UIStyle.make_button("")
	_buy.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_buy.pressed.connect(_on_buy)
	row.add_child(_buy)
	var close_button := UIStyle.make_button("MENU_CLOSE")
	close_button.pressed.connect(close)
	row.add_child(close_button)
	_first_focus = _buy


func open_for(id: String) -> void:
	local_id = id
	_message.text = ""
	open()


func refresh() -> void:
	var l := GameState.get_local(local_id)
	if l == null:
		return
	var p := GameState.get_property(local_id)
	_title.text = tr(l.name_key)
	var lines: PackedStringArray = [tr(l.description_key), "",
		tr("LOCAL_PRICE") % GameState.format_money(l.price) + "    " + tr("LOCAL_YOUR_MONEY") % GameState.format_money(GameState.money),
		tr("LOCAL_MATERIALS") % GameState.format_money(l.total_material_cost()),
		tr("LOCAL_SALE_VALUE" if l.condition == "ready" else "LOCAL_VALUE") % GameState.format_money(GameState.sale_value(l.id)),
		tr("LOCAL_REQUIRES") % l.required_reputation, "",
		tr("LOCAL_HOW_TO")]
	_body.text = "\n".join(lines)
	var problem := GameState.local_purchase_problem(local_id)
	if p.owned:
		_buy.text = tr("LOCAL_OWNED_PROGRESS") % int(GameState.renovation_progress(local_id) * 100)
		_buy.disabled = true
	elif p.sold:
		_buy.text = tr("LOCAL_SIGN_SOLD")
		_buy.disabled = true
	else:
		_buy.text = tr("LOCAL_BUY") % GameState.format_money(l.price)
		_buy.disabled = problem != ""
		if problem == "DEMO_LOCKED":
			_message.text = tr("DEMO_LOCKED")
		elif problem == "LOCAL_NEEDS_REPUTATION":
			_message.text = tr("LOCAL_NEEDS_REPUTATION") % l.required_reputation
		elif problem == "LOCAL_NEEDS_FIRST_LOCAL":
			_message.text = tr("LOCAL_NEEDS_FIRST_LOCAL") % tr(GameState.get_local(l.requires_completed_local).name_key)
		elif problem == "NOT_ENOUGH_MONEY":
			_message.text = tr("NOT_ENOUGH_MONEY")


func _on_buy() -> void:
	if GameState.buy_local(local_id):
		_message.text = tr("LOCAL_BOUGHT")
	refresh()
