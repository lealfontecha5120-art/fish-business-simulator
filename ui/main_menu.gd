extends Control
## Menú principal: Jugar, Opciones, Salir.

const GAME_SCENE := "res://world/test_street.tscn"

var _play_button: Button
var _menu_root: Control
var _options: OptionsMenu


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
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

	_play_button = UIStyle.make_button("MENU_PLAY")
	_play_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	_play_button.pressed.connect(_on_play)
	column.add_child(_play_button)
	var options_button := UIStyle.make_button("MENU_OPTIONS")
	options_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	options_button.pressed.connect(_open_options)
	column.add_child(options_button)
	var quit_button := UIStyle.make_button("MENU_QUIT")
	quit_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	quit_button.pressed.connect(func() -> void: get_tree().quit())
	column.add_child(quit_button)

	var version := Label.new()
	version.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	version.text = "v%s" % ProjectSettings.get_setting("application/config/version", "")
	version.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
	version.offset_left = -240
	version.offset_top = -48
	version.offset_right = -20
	version.offset_bottom = -16
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(version)

	_options = OptionsMenu.new()
	_options.visible = false
	_options.closed.connect(_close_options)
	add_child(_options)

	_play_button.grab_focus.call_deferred()


func _on_play() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)


func _open_options() -> void:
	_menu_root.visible = false
	_options.visible = true


func _close_options() -> void:
	_options.visible = false
	_menu_root.visible = true
	_play_button.grab_focus.call_deferred()
