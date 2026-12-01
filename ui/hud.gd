extends CanvasLayer
## Interfaz en pantalla durante el juego: mira, mensajes de interacción,
## contador de FPS, avisos temporales y ayuda de controles.

const FPS_REFRESH_SECONDS := 0.25
const HELP_KEYS: Array[String] = ["HELP_MOVE", "HELP_CAMERA", "HELP_INTERACT", "HELP_SYSTEM"]

var _crosshair: Label
var _prompt: Label
var _fps: Label
var _toast: Label
var _help: Label
var _fps_timer := 0.0
var _toast_time_left := 0.0


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_crosshair = _make_label(root, "•", 30)
	_crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_crosshair.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

	_prompt = _make_label(root, "", 26)
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.offset_top = -220
	_prompt.offset_bottom = -170
	_prompt.offset_left = -600
	_prompt.offset_right = 600
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_toast = _make_label(root, "", 28)
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast.offset_top = 40
	_toast.offset_bottom = 90
	_toast.offset_left = -700
	_toast.offset_right = 700
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate = UIStyle.COLOR_HIGHLIGHT

	_fps = _make_label(root, "", 20)
	_fps.position = Vector2(20, 16)
	_fps.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

	_help = _make_label(root, "", 20)
	_help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_help.offset_top = -150
	_help.offset_left = 20
	_help.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_help.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

	Settings.settings_changed.connect(_refresh)
	_refresh()


func _make_label(parent: Control, text: String, font_size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	parent.add_child(l)
	return l


func bind_player(player: Player) -> void:
	player.interactor.prompt_changed.connect(_on_prompt_changed)
	player.camera_mode_changed.connect(_on_camera_mode_changed)


func _on_prompt_changed(text: String) -> void:
	_prompt.text = text


func _on_camera_mode_changed(third_person: bool) -> void:
	show_toast(tr("HUD_CAMERA_THIRD") if third_person else tr("HUD_CAMERA_FIRST"))


func show_toast(text: String, seconds := 2.0) -> void:
	_toast.text = text
	_toast.visible = true
	_toast_time_left = seconds


func is_help_visible() -> bool:
	return _help.visible


func _refresh() -> void:
	_fps.visible = bool(Settings.get_value("show_fps"))
	var lines: PackedStringArray = []
	for key in HELP_KEYS:
		lines.append(tr(key))
	_help.text = "\n".join(lines)
	_update_fps_text()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fps"):
		Settings.set_value("show_fps", not Settings.get_value("show_fps"))
	elif event.is_action_pressed("toggle_help"):
		_help.visible = not _help.visible


func _process(delta: float) -> void:
	if _toast_time_left > 0.0:
		_toast_time_left -= delta
		if _toast_time_left <= 0.0:
			_toast.visible = false
	if _fps.visible:
		_fps_timer -= delta
		if _fps_timer <= 0.0:
			_fps_timer = FPS_REFRESH_SECONDS
			_update_fps_text()


## Muestra FPS, milisegundos por cuadro, la tarjeta gráfica y la calidad.
## Pídale al equipo que copie estos datos en sus reportes.
func _update_fps_text() -> void:
	var fps := Engine.get_frames_per_second()
	var ms := 1000.0 / maxf(fps, 1.0)
	var gpu := RenderingServer.get_video_adapter_name()
	var quality_key: String = Settings.QUALITY_KEYS[int(Settings.get_value("quality"))]
	_fps.text = "%d FPS  (%.1f ms)\n%s\n%s: %s" % [fps, ms, gpu, tr("OPT_QUALITY"), tr(quality_key)]
