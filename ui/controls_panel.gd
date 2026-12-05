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
	column.add_child(UIStyle.make_title("CONTROLS_TITLE", UIStyle.SIZE_SUBTITLE))
	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.add_theme_constant_override("h_separation", 24)
	_grid.add_theme_constant_override("v_separation", 6)
	column.add_child(_grid)
	# Fase 22 (P-69): las teclas fijas del modo construir, a la vista (antes no salían en ninguna parte).
	var build_keys := Label.new()
	build_keys.name = "BuildKeys"
	build_keys.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	build_keys.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	build_keys.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	build_keys.custom_minimum_size.x = 820
	column.add_child(build_keys)
	visibility_changed.connect(func() -> void:
		if visible:
			build_keys.text = build_keys_text())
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
			refresh()
			_focus_first_change.call_deferred())


## "Modo construir (teclas fijas): Rotar mueble: R · Vender mueble: X / Supr · …".
static func build_keys_text() -> String:
	var parts: PackedStringArray = []
	for action in Settings.BUILD_FIXED_ACTIONS:
		var keys := Settings.get_bindings_text(action)
		if keys != "":
			parts.append("%s: %s" % [TranslationServer.translate("ACTION_" + action.to_upper()), keys])
	return TranslationServer.translate("CONTROLS_BUILD_FIXED") % " · ".join(parts)


func _focus_first_change() -> void:
	# Se llama un instante después de abrir: si en ese tiempo se cerró o cambió la escena, no hace nada.
	var c := UIStyle.first_focusable(_grid)
	if c and is_visible_in_tree():
		c.grab_focus()


func refresh() -> void:
	# Al rehacer la lista, el foco vuelve al botón "Cambiar" de la misma acción (teclado y mando).
	var focus := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	var focused_action := str(focus.get_meta("action", "")) if focus and _grid.is_ancestor_of(focus) else ""
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	var first: Button = null
	var refocus: Button = null
	for action in Settings.REBINDABLE_ACTIONS:
		var name_label := Label.new()
		name_label.text = "ACTION_" + action.to_upper()
		name_label.custom_minimum_size.x = 380
		_grid.add_child(name_label)
		var key_label := Label.new()
		key_label.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		# Todas las teclas de la acción, por ejemplo "E / Clic izquierdo".
		key_label.text = tr("CONTROLS_PRESS_KEY") if _waiting_for == action else Settings.get_bindings_text(action)
		key_label.custom_minimum_size.x = 300
		key_label.modulate = UIStyle.COLOR_HIGHLIGHT if _waiting_for == action else Color.WHITE
		_grid.add_child(key_label)
		var change := Button.new()
		change.text = "CONTROLS_CHANGE"
		change.custom_minimum_size = Vector2(160, 40)
		change.pressed.connect(start_listening.bind(action))
		change.set_meta("action", action)
		_grid.add_child(change)
		if first == null:
			first = change
		if action == focused_action:
			refocus = change
	if refocus and refocus.is_inside_tree():
		refocus.grab_focus()
	elif visible and is_inside_tree() and get_viewport().gui_get_focus_owner() == null and first:
		UIStyle.focus_later(first)


func start_listening(action: String) -> void:
	_waiting_for = action
	_message.text = tr("CONTROLS_PRESS_KEY_FOR") % tr("ACTION_" + action.to_upper())
	refresh()


## Recibe la tecla nueva mientras espera (Esc cancela).
func try_assign(event: InputEvent) -> bool:
	if _waiting_for == "":
		return false
	# Esc (o B en el mando) cancela; el mando no se reasigna.
	if (event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_ESCAPE) \
			or (event is InputEventJoypadButton and event.is_action_pressed("ui_cancel")):
		_waiting_for = ""
		_message.text = tr("CONTROLS_CANCELLED")
		refresh()
		return true
	if not (event is InputEventKey or event is InputEventMouseButton) or not event.is_pressed():
		return false
	# La rueda del ratón sirve para desplazar el panel, no para asignarla.
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index in [MOUSE_BUTTON_WHEEL_UP,
			MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
		return false
	var action := _waiting_for
	var conflict := Settings.binding_conflict(action, event)
	if conflict != "":
		# Si la usa una tecla fija (la pausa o una del modo construir), no se puede "cambiar esa primero".
		var text_key := "CONTROLS_CONFLICT" if Settings.REBINDABLE_ACTIONS.has(conflict) else "CONTROLS_CONFLICT_FIXED"
		_message.text = tr(text_key) % tr("ACTION_" + conflict.to_upper())
	elif Settings.rebind(action, event):
		_message.text = tr("CONTROLS_DONE") % [tr("ACTION_" + action.to_upper()), Settings.get_binding_text(action, false)]
	_waiting_for = ""
	refresh.call_deferred()
	return true


func _input(event: InputEvent) -> void:
	if is_visible_in_tree() and _waiting_for != "" and try_assign(event):
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and _waiting_for == "" and event.is_action_pressed("ui_cancel"):
		closed.emit()
		get_viewport().set_input_as_handled()
