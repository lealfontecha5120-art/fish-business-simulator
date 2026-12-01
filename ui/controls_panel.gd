class_name ControlsPanel
extends Control
## Cambiar teclas (desde Opciones): pulse "Cambiar" y luego la tecla o botón del ratón nuevo.
## El mando no cambia. Si la tecla ya la usa otra acción, se avisa y no se cambia.

signal closed

var _grid: GridContainer
var _message: Label
var _waiting_for := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UIStyle.get_theme()
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	var column := UIStyle.make_centered_panel(self, 900.0)
	column.add_child(UIStyle.make_title("CONTROLS_TITLE", 34))
	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.add_theme_constant_override("h_separation", 24)
	_grid.add_theme_constant_override("v_separation", 6)
	column.add_child(_grid)
	_message = Label.new()
	_message.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_message)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	column.add_child(row)
	var reset := UIStyle.make_button("CONTROLS_RESET")
	reset.pressed.connect(func() -> void:
		Settings.reset_bindings()
		_message.text = tr("CONTROLS_RESET_DONE")
		refresh())
	row.add_child(reset)
	var back := UIStyle.make_button("MENU_BACK")
	back.pressed.connect(func() -> void: closed.emit())
	row.add_child(back)
	visibility_changed.connect(func() -> void:
		if visible:
			_waiting_for = ""
			_message.text = tr("CONTROLS_HELP")
			refresh())


func refresh() -> void:
	for child in _grid.get_children():
		child.queue_free()
	for action in Settings.REBINDABLE_ACTIONS:
		var name_label := Label.new()
		name_label.text = "ACTION_" + action.to_upper()
		name_label.custom_minimum_size.x = 380
		_grid.add_child(name_label)
		var key_label := Label.new()
		key_label.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		key_label.text = tr("CONTROLS_PRESS_KEY") if _waiting_for == action else Settings.get_binding_text(action)
		key_label.custom_minimum_size.x = 220
		key_label.modulate = UIStyle.COLOR_HIGHLIGHT if _waiting_for == action else Color.WHITE
		_grid.add_child(key_label)
		var change := Button.new()
		change.text = "CONTROLS_CHANGE"
		change.custom_minimum_size = Vector2(160, 40)
		change.pressed.connect(start_listening.bind(action))
		_grid.add_child(change)


func start_listening(action: String) -> void:
	_waiting_for = action
	_message.text = tr("CONTROLS_PRESS_KEY_FOR") % tr("ACTION_" + action.to_upper())
	refresh()


## Recibe la tecla nueva mientras espera (Esc cancela).
func try_assign(event: InputEvent) -> bool:
	if _waiting_for == "":
		return false
	if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_ESCAPE:
		_waiting_for = ""
		_message.text = tr("CONTROLS_CANCELLED")
		refresh()
		return true
	if not (event is InputEventKey or event is InputEventMouseButton) or not event.is_pressed():
		return false
	var action := _waiting_for
	var conflict := Settings.binding_conflict(action, event)
	if conflict != "":
		_message.text = tr("CONTROLS_CONFLICT") % tr("ACTION_" + conflict.to_upper())
	elif Settings.rebind(action, event):
		_message.text = tr("CONTROLS_DONE") % [tr("ACTION_" + action.to_upper()), Settings.get_binding_text(action)]
	_waiting_for = ""
	refresh.call_deferred()
	return true


func _input(event: InputEvent) -> void:
	if visible and _waiting_for != "" and try_assign(event):
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if visible and _waiting_for == "" and event.is_action_pressed("ui_cancel"):
		closed.emit()
		get_viewport().set_input_as_handled()
