class_name PlantDoorMenu
extends GameMenu
## La puerta de una línea cerrada (Fase 13): qué trae (su máquina y cuánto deja cada caja) y su precio. Las
## puertas van en orden: solo se abre la línea siguiente.

var line := 1
var _title: Label
var _text: Label
var _open: Button
var _message: Label


func _init() -> void:
	panel_width = 760.0


func open_for(li: int) -> void:
	line = li
	_message.text = ""
	open()


func _build(column: VBoxContainer) -> void:
	_title = UIStyle.make_title("", UIStyle.SIZE_SUBTITLE)
	_title.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	column.add_child(_title)
	_text = make_label("", 0, false)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = 640
	column.add_child(_text)
	_message = make_label("", 0, false)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(_message)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	column.add_child(row)
	_open = UIStyle.make_button("")
	_open.name = "Open"
	_open.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_open.pressed.connect(_on_open)
	row.add_child(_open)
	var cancel := UIStyle.make_button("MENU_BACK")
	cancel.name = "Back"
	cancel.pressed.connect(close)
	row.add_child(cancel)
	_first_focus = cancel


func refresh() -> void:
	var p := GameState.plant
	if p == null:
		return
	var data: LineData = p.lines[line].data
	_title.text = tr("DOOR_TITLE") % [line + 1, tr(data.name_key)]
	_text.text = tr("DOOR_TEXT") % [tr(data.machine_key), GameState.format_money(data.base_profit)]
	var cost := data.door_cost()
	_open.text = tr("DOOR_OPEN") % GameState.format_money(cost)
	_open.disabled = p.next_door() != line or not GameState.can_afford(cost)
	if p.next_door() != line and p.next_door() >= 0:
		_message.text = tr("PLANT_PROMPT_DOOR_LATER") % [line + 1, tr(data.name_key), p.next_door() + 1]
	elif not GameState.can_afford(cost):
		_message.text = tr("NOT_ENOUGH_MONEY")
	if not _open.disabled:
		_first_focus = _open


func _on_open() -> void:
	if GameState.open_plant_line(line):
		Audio.play("fanfare", -4.0)
		var site := get_tree().get_first_node_in_group("menu_host")
		var text := tr("PLANT_LINE_OPENED") % [line + 1, tr(GameState.plant.lines[line].data.name_key)]
		if site and site.get("hud"):
			site.hud.show_toast(text, 4.0, true)
		close()
	else:
		refresh()
