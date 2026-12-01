extends Control
## Menú principal: Continuar (si hay partida guardada), Nueva partida, Opciones, Salir.

var _continue_button: Button
var _new_button: Button
var _menu_root: Control
var _confirm_root: Control
var _confirm_no: Button
var _options: OptionsMenu
var credits: CreditsPage


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Audio.play_music("cumbia")
	Audio.play_ambience("")
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UIStyle.get_theme()

	var background := ColorRect.new()
	background.color = Color(0.11, 0.37, 0.48)
	background.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(background)

	_menu_root = Control.new()
	_menu_root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_menu_root)

	var column := UIStyle.make_centered_panel(_menu_root, 560.0)
	var title := UIStyle.make_title("Fish Business Simulator", 48)
	title.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	column.add_child(title)
	var subtitle := UIStyle.make_title("MENU_SUBTITLE", 22)
	subtitle.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(subtitle)

	_continue_button = _add_button(column, "MENU_CONTINUE", _on_continue)
	_continue_button.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_new_button = _add_button(column, "MENU_NEW_GAME", _on_new_game)
	_add_button(column, "MENU_OPTIONS", _open_options)
	_add_button(column, "MENU_CREDITS", _open_credits)
	_add_button(column, "MENU_QUIT", func() -> void:
		Settings.flush()
		get_tree().quit())

	var version := Label.new()
	version.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	version.text = "v%s" % ProjectSettings.get_setting("application/config/version", "")
	if GameState.is_demo():
		version.text = tr("DEMO_TAG") + "  " + version.text
	version.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
	version.offset_left = -240
	version.offset_top = -48
	version.offset_right = -20
	version.offset_bottom = -16
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(version)

	_build_confirm()

	_options = OptionsMenu.new()
	_options.visible = false
	_options.closed.connect(_close_options)
	add_child(_options)
	credits = CreditsPage.new()
	credits.visible = false
	credits.closed.connect(func() -> void:
		credits.visible = false
		_menu_root.visible = true
		_refresh())
	add_child(credits)
	_refresh()


func _add_button(column: VBoxContainer, key: String, action: Callable) -> Button:
	var b := UIStyle.make_button(key)
	b.size_flags_horizontal = SIZE_SHRINK_CENTER
	b.pressed.connect(action)
	column.add_child(b)
	return b


func _build_confirm() -> void:
	_confirm_root = Control.new()
	_confirm_root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_confirm_root.visible = false
	add_child(_confirm_root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.5)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_confirm_root.add_child(dim)
	var column := UIStyle.make_centered_panel(_confirm_root, 620.0)
	var text := UIStyle.make_title("MENU_CONFIRM_NEW", 24)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(text)
	_add_button(column, "MENU_CONFIRM_YES", _start_new_game)
	_confirm_no = _add_button(column, "MENU_CONFIRM_NO", _cancel_new_game)


func _cancel_new_game() -> void:
	_confirm_root.visible = false
	_menu_root.visible = true
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	# Esc o B en la pregunta de "Nueva partida" es "No".
	if _confirm_root.visible and event.is_action_pressed("ui_cancel"):
		_cancel_new_game()
		get_viewport().set_input_as_handled()


## Actualiza el botón Continuar según la partida guardada.
func _refresh() -> void:
	var data := SaveGame.read()
	_continue_button.visible = not data.is_empty()
	if not data.is_empty():
		_continue_button.text = tr("MENU_CONTINUE_DAY") % int(data.get("day", 1))
		_continue_button.grab_focus.call_deferred()
	else:
		_new_button.grab_focus.call_deferred()


func _on_continue() -> void:
	if SaveGame.load_into_game():
		# Al lugar de hoy: la zona, o el local / la pescadería / la casa si eso se eligió al dormir.
		get_tree().change_scene_to_file(GameState.get_location_scene_path())
	else:
		_continue_button.text = tr("MENU_SAVE_BROKEN")
		_continue_button.disabled = true


func _on_new_game() -> void:
	if SaveGame.exists():
		_menu_root.visible = false
		_confirm_root.visible = true
		# "No" tiene el foco para no borrar la partida por accidente.
		_confirm_no.grab_focus.call_deferred()
	else:
		_start_new_game()


func _start_new_game() -> void:
	GameState.new_game()
	SaveGame.save()
	get_tree().change_scene_to_file(GameState.get_zone().scene_path)


func _open_credits() -> void:
	_menu_root.visible = false
	credits.visible = true


func _open_options() -> void:
	_menu_root.visible = false
	_options.visible = true


func _close_options() -> void:
	_options.visible = false
	_menu_root.visible = true
	_refresh()
