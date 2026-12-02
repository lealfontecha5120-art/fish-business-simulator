extends CanvasLayer
## Interfaz en pantalla durante el juego: mira, mensajes de interacción,
## contador de FPS, avisos temporales y ayuda de controles.

const FPS_REFRESH_SECONDS := 0.25

var _crosshair: Label
var _prompt: Label
var _fps: Label
var _toast: Label
var _help: Label
var _status: Label
var _objective: Label
var _cart_label: Label
var _tutorial: Label
var _fps_timer := 0.0
var _status_timer := 0.0
var _toast_time_left := 0.0


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_crosshair = _make_label(root, "•", UIStyle.SIZE_SECTION)
	_crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_crosshair.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

	_prompt = _make_label(root, "", UIStyle.SIZE_SECTION)
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.offset_top = -220
	_prompt.offset_bottom = -170
	_prompt.offset_left = -600
	_prompt.offset_right = 600
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_toast = _make_label(root, "", UIStyle.SIZE_SECTION)
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast.offset_top = 40
	_toast.offset_bottom = 90
	_toast.offset_left = -700
	_toast.offset_right = 700
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate = UIStyle.COLOR_HIGHLIGHT

	_fps = _make_label(root, "", UIStyle.SIZE_DETAIL)
	_fps.position = Vector2(20, 16)
	_fps.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

	# Abajo a la izquierda, de arriba abajo: la guía del primer día y la ayuda de teclas. Arriba de
	# la pantalla quedan los globos de los clientes de la fila (ahí la guía se les montaba).
	var bottom_left := VBoxContainer.new()
	bottom_left.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	bottom_left.offset_left = 20
	bottom_left.offset_bottom = -16
	bottom_left.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_left.add_theme_constant_override("separation", 14)
	root.add_child(bottom_left)
	_tutorial = _make_label(bottom_left, "", UIStyle.SIZE_TEXT)
	_tutorial.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_tutorial.modulate = UIStyle.COLOR_HIGHLIGHT
	_help = _make_label(bottom_left, "", UIStyle.SIZE_DETAIL)
	_help.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

	# Estado y objetivo van apilados arriba a la derecha: el objetivo siempre queda
	# debajo del estado (aunque este tenga más líneas) y crecen hacia la izquierda.
	var top_right := VBoxContainer.new()
	top_right.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	top_right.offset_left = -640
	top_right.offset_right = -24
	top_right.offset_top = 16
	top_right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	top_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_right.add_theme_constant_override("separation", 10)
	root.add_child(top_right)

	_status = _make_label(top_right, "", UIStyle.SIZE_SECTION)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

	_objective = _make_label(top_right, "", UIStyle.SIZE_TEXT)
	_objective.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective.modulate = UIStyle.COLOR_HIGHLIGHT
	_objective.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

	_cart_label = _make_label(root, "", UIStyle.SIZE_TEXT)
	_cart_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_cart_label.offset_left = -620
	_cart_label.offset_right = -24
	_cart_label.offset_top = -60
	_cart_label.offset_bottom = -20
	_cart_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_cart_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_cart_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED


	GameState.notify.connect(func(text: String) -> void: show_toast(text, 2.5))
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
	_toast.text = Settings.key_text(text)
	_toast.visible = true
	_toast_time_left = seconds


func is_help_visible() -> bool:
	return _help.visible


func _refresh() -> void:
	_fps.visible = bool(Settings.get_value("show_fps"))
	_help.text = get_help_text()
	_update_fps_text()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("photo_mode"):
		set_photo_mode(not photo_mode)
	elif event.is_action_pressed("toggle_fps"):
		Settings.set_value("show_fps", not Settings.get_value("show_fps"))
	elif event.is_action_pressed("toggle_help"):
		_help.visible = not _help.visible


## Modo foto (F10): oculta toda la interfaz para tomar capturas limpias (F12 las guarda).
var photo_mode := false


func set_photo_mode(enabled: bool) -> void:
	photo_mode = enabled
	visible = not enabled
	# También se ocultan los globos de texto de clientes y empleados.
	get_tree().call_group(NpcVisuals.BUBBLE_GROUP, "set_visible", not enabled)
	if enabled:
		add_to_group("photo_mode_on")
	elif is_in_group("photo_mode_on"):
		remove_from_group("photo_mode_on")
	if not enabled:
		show_toast(tr("HUD_PHOTO_MODE_OFF"), 2.0)


## Texto de "qué hacer ahora" (lo calcula la calle).
func set_objective(text: String) -> void:
	_objective.text = Settings.key_text(Settings.adapt_hold_text(text))


## Ayuda en pantalla con las teclas que el jugador tiene ahora (cambian en Opciones).
func get_help_text() -> String:
	# Con mando, la ayuda muestra sus botones (los del mando no se reasignan).
	if Settings.using_pad:
		return Settings.key_text(Settings.adapt_hold_text(tr("HELP_PAD")))
	var b := func(action: String) -> String: return Settings.get_binding_text(action, false)
	var move: Array[String] = [b.call("move_forward"), b.call("move_left"), b.call("move_back"), b.call("move_right")]
	var move_text := "".join(move) if move.all(func(k: String) -> bool: return k.length() == 1) else "/".join(move)
	return "\n".join([
		tr("HELP_MOVE") % [move_text, b.call("sprint"), b.call("jump")],
		tr("HELP_CAMERA") % b.call("toggle_camera"),
		tr("HELP_INTERACT") % [Settings.get_bindings_text("interact"), b.call("throw"), b.call("offer_extra")],
		tr("HELP_SYSTEM") % [b.call("tablet"), b.call("build_mode"), b.call("toggle_help")],
	])


func get_status_text() -> String:
	return _status.text


const TUTORIAL_STEPS: Array[String] = ["bought", "prices", "prepared", "sold", "day_done"]


## Guía del primer día, compacta: el título con el avance (2/5) y el paso que sigue (se oculta al
## completarla).
func _update_tutorial() -> void:
	var done := 0
	var next := ""
	for step in TUTORIAL_STEPS:
		var ok := bool(GameState.tutorial.get(step, true))
		if ok:
			done += 1
		elif next == "":
			next = tr("TUTORIAL_" + step.to_upper())
	_tutorial.visible = done < TUTORIAL_STEPS.size() and not GameState.is_at_property()
	_tutorial.text = "%s (%d/%d)\n○ %s" % [tr("TUTORIAL_TITLE"), done, TUTORIAL_STEPS.size(), next]


func is_tutorial_visible() -> bool:
	return _tutorial.visible


func _update_status() -> void:
	_update_tutorial()
	_status.text = "%s    %s %d · %s    %s\n%s · %s\n%s %.1f / 5" % [
		GameState.format_money(GameState.money), tr("HUD_DAY"), GameState.day, GameState.get_weekday_name(),
		GameState.format_time(), GameState.get_location_name(), GameState.get_weather_name(),
		tr("HUD_REPUTATION"), GameState.reputation]
	var season := GameState.active_season()
	if season:
		_status.text = _status.text.replace(GameState.get_weather_name(), GameState.get_weather_name() + " · " + tr(season.name_key))
	_status.text += "\n" + tr("HUD_ENERGY_MOOD") % [int(GameState.energy), int(GameState.mood)]
	if GameState.is_tired():
		_status.text += "  " + tr("HUD_TIRED")
	var cart := get_tree().get_first_node_in_group(FishCart.GROUP) as FishCart
	if cart:
		_cart_label.text = cart.get_status_text()
	elif GameState.activity_mode == "renovate":
		_cart_label.text = tr("HUD_RENOVATION") % int(GameState.renovation_progress(GameState.activity) * 100)


func _process(delta: float) -> void:
	_status_timer -= delta
	if _status_timer <= 0.0:
		_status_timer = 0.2
		_update_status()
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
