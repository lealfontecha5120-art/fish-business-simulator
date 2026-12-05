class_name OptionsMenu
extends Control
## Menú de opciones (gráficos, controles, idioma). Se usa en el menú principal
## y en el menú de pausa. Cada cambio se aplica y se guarda al instante.

signal closed
## Se pidió la Prueba de rendimiento (solo desde el menú principal: en medio de una partida no se ofrece).
signal performance_test_requested

## Mostrar el botón de la Prueba de rendimiento (lo pone el menú principal antes de agregar el menú).
var allow_performance_test := false

## Por debajo de este ancho (interfaz grande o ventana angosta) las opciones van en una columna.
const WIDE_LAYOUT_WIDTH := 1600.0

## "" es Opciones; "access" es la página Accesibilidad (Fase 12, Paso 8), que se abre desde Opciones:
## tamaño del texto, mantener pulsado, colores para daltonismo, menos movimiento y subtítulos.
var page := ""

var _first_control: Control
## Cada control vuelve a leer su opción al abrir el menú (G1, ronda 1: después de la calidad automática,
## Opciones mostraba la calidad de antes).
var _refreshers: Array[Callable] = []
var _controls: ControlsPanel
## Gráficos avanzados (G8): cada parte de los gráficos por separado.
var _graphics: GraphicsPanel
var _graphics_button: Button
var _access: OptionsMenu
var _grid: GridContainer
var _panel: Control
## Ayuda corta de la opción de pantalla enfocada o señalada (G8). Solo con la vista ancha (un PC a 1080p con el
## texto normal): con una opción por fila (la Steam Deck, o el texto grande) no cabe una línea más y queda el globo
## del ratón.
var _help: Label
var _controls_button: Button
var _access_button: Button
## "Modo de ventana": a la derecha de "Más…" en la vista ancha (con el mando y las flechas).
var _window_mode_box: Control
## Margen a cada lado del panel con la vista ancha: si no cabe con él, va con una opción por fila.
const WIDE_EDGE_MARGIN := 20.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UIStyle.get_theme()
	mouse_filter = MOUSE_FILTER_STOP
	process_mode = PROCESS_MODE_ALWAYS

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)

	var column := UIStyle.make_centered_panel(self, 1560.0)
	_panel = column.get_parent() as Control
	column.add_child(UIStyle.make_title("OPT_ACCESS_TITLE" if page == "access" else "OPT_TITLE", UIStyle.SIZE_SUBTITLE))

	var grid := GridContainer.new()
	_grid = grid
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 28)
	grid.add_theme_constant_override("v_separation", 10)
	column.add_child(grid)
	if page == "access":
		_build_access_page(grid, column)
		return

	var quality_items: Array[String] = []
	quality_items.assign(Settings.QUALITY_KEYS)
	_add_option(grid, "OPT_QUALITY", "quality", quality_items)
	# Gráficos avanzados (G8): un botón corto al lado de la calidad (en la fila de botones de abajo ya no cabía en
	# la Steam Deck con Accesibilidad y la Prueba de rendimiento).
	var quality_box := grid.get_child(grid.get_child_count() - 1) as OptionButton
	var quality_row := HBoxContainer.new()
	quality_row.add_theme_constant_override("separation", 8)
	quality_row.custom_minimum_size.x = quality_box.custom_minimum_size.x
	grid.remove_child(quality_box)
	quality_box.custom_minimum_size.x = 0
	quality_box.size_flags_horizontal = SIZE_EXPAND_FILL
	quality_row.add_child(quality_box)
	var graphics := Button.new()
	graphics.name = "GraphicsButton"
	graphics.text = "OPT_GFX_MORE"
	graphics.tooltip_text = "OPT_GFX_OPEN_HINT"
	graphics.pressed.connect(func() -> void: _graphics.visible = true)
	_graphics_button = graphics
	quality_row.add_child(graphics)
	grid.add_child(quality_row)
	_hint(quality_box, "OPT_QUALITY_HINT")
	_hint(graphics, "OPT_GFX_OPEN_HINT")
	# Con el mando y las flechas: derecha desde la calidad va a "Más…" y de ahí izquierda vuelve (la búsqueda
	# automática del foco se lo saltaba con una opción por fila, como en la Steam Deck).
	(func() -> void:
		if is_instance_valid(quality_box) and is_instance_valid(graphics):
			quality_box.focus_neighbor_right = quality_box.get_path_to(graphics)
			graphics.focus_neighbor_left = graphics.get_path_to(quality_box)).call_deferred()
	_add_option(grid, "OPT_WINDOW_MODE", "window_mode",
		["OPT_WINDOWED", "OPT_FULLSCREEN", "OPT_BORDERLESS"])
	_window_mode_box = grid.get_child(grid.get_child_count() - 1) as Control
	_hint(_window_mode_box, "OPT_WINDOW_MODE_HINT")
	_add_check(grid, "OPT_VSYNC", "vsync")
	_hint(grid.get_child(grid.get_child_count() - 1), "OPT_VSYNC_HINT")
	_add_option(grid, "OPT_FPS_LIMIT", "fps_limit_index",
		["30", "40", "60", "120", "OPT_UNLIMITED"])
	_hint(grid.get_child(grid.get_child_count() - 1), "OPT_FPS_LIMIT_HINT")
	_add_slider(grid, "OPT_RENDER_SCALE", "render_scale", 0.5, 1.0, 0.05, "FMT_PERCENT", 100.0)
	_hint(grid.get_child(grid.get_child_count() - 1), "OPT_RENDER_SCALE_HINT")
	var upscalers: Array[String] = []
	upscalers.assign(Settings.UPSCALER_KEYS)
	_add_option(grid, "OPT_UPSCALER", "upscaler", upscalers)
	# Solo hace algo con la escala por debajo de 100 % y en Forward+: si no, queda apagada.
	var upscaler := grid.get_child(grid.get_child_count() - 1) as OptionButton
	_hint(upscaler, "OPT_UPSCALER_HINT")
	var update_upscaler := func() -> void:
		if is_instance_valid(upscaler):
			upscaler.disabled = float(Settings.get_value("render_scale")) >= 0.999 \
				or RenderingServer.get_current_rendering_method() == "gl_compatibility"
	update_upscaler.call()
	Settings.settings_changed.connect(update_upscaler)
	upscaler.tree_exiting.connect(func() -> void:
		if Settings.settings_changed.is_connected(update_upscaler):
			Settings.settings_changed.disconnect(update_upscaler))
	_add_slider(grid, "OPT_FOV", "fov", 60.0, 100.0, 1.0, "%d°")
	_hint(grid.get_child(grid.get_child_count() - 1), "OPT_FOV_HINT")
	_add_slider(grid, "OPT_SENSITIVITY", "mouse_sensitivity", 0.1, 3.0, 0.1, "%.1f")
	_add_slider(grid, "OPT_PAD_SENSITIVITY", "pad_sensitivity", 0.3, 3.0, 0.1, "%.1f")
	_add_check(grid, "OPT_INVERT_Y", "invert_y")
	_add_option(grid, "OPT_LANGUAGE", "language", ["LANG_ES", "LANG_EN"], ["es", "en"])
	_add_check(grid, "OPT_SHOW_FPS", "show_fps")
	_add_slider(grid, "OPT_VOLUME_MASTER", "volume_master", 0.0, 1.0, 0.05, "FMT_PERCENT", 100.0)
	_add_slider(grid, "OPT_VOLUME_MUSIC", "volume_music", 0.0, 1.0, 0.05, "FMT_PERCENT", 100.0)
	_add_slider(grid, "OPT_VOLUME_SFX", "volume_sfx", 0.0, 1.0, 0.05, "FMT_PERCENT", 100.0)
	# Registro de la sesión para las pruebas con jugadores (Paso 9): solo en el PC, nunca se envía.
	_add_label(grid, "OPT_SESSION_LOG")
	var log_check := CheckButton.new()
	log_check.button_pressed = int(Settings.get_value("session_log")) == 1
	log_check.toggled.connect(func(on: bool) -> void: Settings.set_value("session_log", 1 if on else 0))
	grid.add_child(log_check)

	_help = Label.new()
	_help.name = "Help"
	_help.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	_help.modulate = Color(1, 1, 1, 0.85)
	_help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_help.custom_minimum_size.y = 56.0
	_help.text = "OPT_QUALITY_HINT"
	column.add_child(_help)

	# Cambiar teclas, Accesibilidad y, desde el menú principal, la Prueba de rendimiento (G1), lado a lado: así
	# Opciones sigue cabiendo en la Steam Deck al 120 %. Gráficos avanzados (G8) va junto a la calidad.
	var buttons := HBoxContainer.new()
	buttons.name = "Buttons"
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	column.add_child(buttons)
	var controls := UIStyle.make_button("OPT_CONTROLS")
	controls.pressed.connect(func() -> void: _controls.visible = true)
	_controls_button = controls
	buttons.add_child(controls)
	var access := UIStyle.make_button("OPT_ACCESS")
	access.pressed.connect(func() -> void: _access.visible = true)
	_access_button = access
	buttons.add_child(access)
	if allow_performance_test:
		var perf := UIStyle.make_button("OPT_PERF_TEST")
		perf.name = "PerformanceTestButton"
		perf.size_flags_horizontal = SIZE_SHRINK_CENTER
		perf.tooltip_text = "OPT_PERF_TEST_HINT"
		perf.pressed.connect(func() -> void: performance_test_requested.emit())
		buttons.add_child(perf)

	var back := UIStyle.make_button("MENU_BACK")
	back.size_flags_horizontal = SIZE_SHRINK_CENTER
	back.pressed.connect(func() -> void: closed.emit())
	column.add_child(back)

	visibility_changed.connect(_on_visibility_changed)
	resized.connect(_fit_layout)
	_fit_layout()
	_controls = ControlsPanel.new()
	_controls.visible = false
	_controls.closed.connect(func() -> void:
		_controls.visible = false
		UIStyle.focus_later(_controls_button))
	add_child(_controls)
	_graphics = GraphicsPanel.new()
	_graphics.visible = false
	_graphics.closed.connect(func() -> void:
		_graphics.visible = false
		# La calidad pudo quedar en "Personalizada": la lista de Opciones lo muestra.
		refresh_values()
		UIStyle.focus_later(_graphics_button))
	add_child(_graphics)
	_access = OptionsMenu.new()
	_access.page = "access"
	_access.visible = false
	_access.closed.connect(func() -> void:
		_access.visible = false
		UIStyle.focus_later(_access_button))
	add_child(_access)
	# Fase 21 (P-54): con una ventana encima (teclas, gráficos, accesibilidad), la de Opciones se esconde: antes se
	# veían las dos capas de texto, una sobre otra.
	for sub: Control in [_controls, _graphics, _access]:
		sub.visibility_changed.connect(func() -> void:
			_panel.visible = not (_controls.visible or _graphics.visible or _access.visible))


func _build_access_page(grid: GridContainer, column: VBoxContainer) -> void:
	_add_slider(grid, "OPT_UI_SCALE", "ui_scale", 0.85, 1.4, 0.05, "FMT_PERCENT", 100.0)
	_add_check(grid, "OPT_HOLD_TO_WORK", "hold_to_work")
	_add_check(grid, "OPT_SPRINT_TOGGLE", "sprint_toggle")
	_add_check(grid, "OPT_MINIGAME_ASSIST", "minigame_assist")
	_add_check(grid, "OPT_COLORBLIND", "colorblind")
	_add_check(grid, "OPT_REDUCE_MOTION", "reduce_motion")
	_add_check(grid, "OPT_SUBTITLES", "subtitles")
	_add_check(grid, "OPT_QUEUE_CARD", "queue_card")
	_add_slider(grid, "OPT_SUBTITLE_SIZE", "subtitle_size", 1.0, 1.5, 0.25, "FMT_PERCENT", 100.0)
	_add_slider(grid, "OPT_CROSSHAIR_SIZE", "crosshair_size", 1.0, 2.0, 0.25, "FMT_PERCENT", 100.0)
	_add_slider(grid, "OPT_BRIGHTNESS", "brightness", 0.8, 1.6, 0.1, "FMT_PERCENT", 100.0)
	_add_slider(grid, "OPT_TOAST_TIME", "toast_time", 1.0, 2.0, 0.25, "FMT_PERCENT", 100.0)
	var note := Label.new()
	note.text = "OPT_ACCESS_NOTE"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 700
	note.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	column.add_child(note)
	var back := UIStyle.make_button("MENU_BACK")
	back.size_flags_horizontal = SIZE_SHRINK_CENTER
	back.pressed.connect(func() -> void: closed.emit())
	column.add_child(back)
	visibility_changed.connect(_on_visibility_changed)
	resized.connect(_fit_layout)
	_fit_layout()


func _on_visibility_changed() -> void:
	if not visible and _controls:
		# Si se cierran las opciones (por ejemplo con Start), el panel de teclas también.
		_controls.visible = false
	if not visible and _graphics:
		_graphics.visible = false
	if not visible and _access:
		_access.visible = false
	if visible:
		refresh_values()
		_fit_layout()
		UIStyle.appear(self)
	if visible and _first_control:
		UIStyle.focus_later(_first_control)


## Pone cada control con el valor guardado de su opción (sin volver a guardarla).
func refresh_values() -> void:
	for r in _refreshers:
		r.call()


## Dos pares de opciones por fila si caben; si no (por ejemplo, con la interfaz al 140 %),
## una opción por fila para que no quede nada fuera de la pantalla.
func _fit_layout() -> void:
	if _grid == null or not is_inside_tree():
		return
	# La vista ancha solo si cabe de verdad: se mide con sus textos (en español o en inglés) en vez de suponer un
	# ancho (revisión de G3 a G8, ronda 2: a 1080p con el texto al 115 % quedaban 1670 de ancho, la vista ancha
	# mide unos 1700 y se salía, con una barra para desplazarse a lo ancho). Con margen: a 1280×800 con el texto
	# al 120 % (la Steam Deck) el ancho sale 1600 o 1599,9999 según el redondeo, y siempre va una opción por fila.
	_set_columns(false)
	var wide_width := _panel.get_combined_minimum_size().x + 2.0 * WIDE_EDGE_MARGIN
	var narrow := get_viewport_rect().size.x < maxf(WIDE_LAYOUT_WIDTH, wide_width) + 0.5
	if narrow:
		_set_columns(true)
	if _help:
		_help.visible = not narrow
	# Derecha desde "Más…": en la vista ancha, "Modo de ventana" (la opción de al lado); con una opción por fila no
	# hay nada a la derecha y el foco se queda (antes saltaba a los botones de abajo).
	if _graphics_button and is_instance_valid(_window_mode_box):
		_graphics_button.focus_neighbor_right = NodePath(".") if narrow else _graphics_button.get_path_to(_window_mode_box)
	_set_side_neighbors(narrow)


## Con otro idioma los textos cambian de ancho: se vuelve a medir si cabe a lo ancho (revisión de G3 a G8, ronda 3:
## al pasar de inglés a español con Opciones abierto, con el texto al 115 %, la vista ancha se salía de la pantalla).
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_inside_tree() and _grid:
		_refit_later()


## Los textos traducidos toman su ancho nuevo al dibujarse: se mide dos cuadros después.
func _refit_later() -> void:
	for i in 2:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	_fit_layout()


## Izquierda y derecha con las flechas o la cruceta no sacan el foco de la lista hacia los botones de abajo (revisión
## de G3 a G8, ronda 3: desde "Modo de ventana" o, con una opción por fila, desde casi todas, iban a "Prueba de
## rendimiento" o a "Accesibilidad"). Con una opción por fila el foco se queda; en la vista ancha va a la opción de al
## lado en la misma fila. Los deslizadores usan izquierda y derecha para su valor; la calidad y "Más…" ya tienen los
## suyos.
func _set_side_neighbors(narrow: bool) -> void:
	var items: Array[Control] = []
	for i in range(1, _grid.get_child_count(), 2):
		items.append(_focus_target(_grid.get_child(i) as Control))
	for i in items.size():
		var c := items[i]
		if c == null or c is Slider or c == _graphics_button:
			continue
		var left: Control = c
		var right: Control = c
		if not narrow and i % 2 == 0 and i + 1 < items.size() and items[i + 1] != null:
			right = items[i + 1]
		elif not narrow and i % 2 == 1 and items[i - 1] != null:
			# A la izquierda de "Modo de ventana" está "Más…" (al lado de la calidad).
			left = _graphics_button if _graphics_button and items[i - 1].get_parent() == _graphics_button.get_parent() else items[i - 1]
		if _graphics_button and c.get_parent() == _graphics_button.get_parent():
			# La calidad: a la derecha va "Más…" (lo pone _ready).
			c.focus_neighbor_left = NodePath(".")
			continue
		c.focus_neighbor_left = c.get_path_to(left)
		c.focus_neighbor_right = c.get_path_to(right)


## El control de una fila de la lista que toma el foco (en la fila de un deslizador, el deslizador; en la de la
## calidad, la lista de la calidad).
func _focus_target(control: Control) -> Control:
	if control == null:
		return null
	if control.focus_mode != FOCUS_NONE and not (control is Container):
		return control
	for child in control.get_children():
		if child is Slider or child is OptionButton or child is BaseButton:
			return child as Control
	return null


## Cuatro columnas (dos opciones por fila) o dos (una opción por fila, filas un poco más juntas para que todo
## quepa en la Steam Deck al 120 %).
func _set_columns(narrow: bool) -> void:
	_grid.columns = 2 if narrow else 4
	_panel.custom_minimum_size.x = 860.0 if narrow else 1560.0
	_grid.add_theme_constant_override("v_separation", 7 if narrow else 10)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and not (_controls and _controls.visible) and not (_access and _access.visible) \
			and not (_graphics and _graphics.visible) and event.is_action_pressed("ui_cancel"):
		closed.emit()
		get_viewport().set_input_as_handled()


## Ayuda corta de una opción (G8): globo del ratón y, con la vista ancha, la línea de abajo al enfocarla o señalarla.
## `control` puede ser la fila de un deslizador (se usa el deslizador).
func _hint(control: Control, key: String) -> void:
	var target := control
	for child in control.get_children():
		if child is Slider:
			target = child
	target.tooltip_text = key
	var show_help := func() -> void:
		if is_instance_valid(_help):
			_help.text = key
	target.focus_entered.connect(show_help)
	target.mouse_entered.connect(show_help)


func _add_label(grid: GridContainer, key: String) -> void:
	var label := Label.new()
	label.text = key
	label.custom_minimum_size.x = 380
	grid.add_child(label)


func _remember_first(control: Control) -> void:
	if _first_control == null:
		_first_control = control


## Lista desplegable. Si se pasan `values`, la opción guarda ese valor;
## si no, guarda el índice elegido.
func _add_option(grid: GridContainer, label_key: String, setting: String,
		item_keys: Array, values: Array = []) -> void:
	_add_label(grid, label_key)
	var ob := OptionButton.new()
	ob.custom_minimum_size.x = 340
	# El texto de la lista no ensancha la columna (si no, Opciones se salía de la pantalla).
	ob.clip_text = true
	for k: String in item_keys:
		ob.add_item(k)
	var current: Variant = Settings.get_value(setting)
	ob.selected = values.find(current) if not values.is_empty() else int(current)
	ob.item_selected.connect(func(index: int) -> void:
		Settings.set_value(setting, values[index] if not values.is_empty() else index))
	grid.add_child(ob)
	_remember_first(ob)
	# `selected` no avisa (item_selected solo sale cuando lo cambia el jugador): no se vuelve a guardar.
	_refreshers.append(func() -> void:
		var now: Variant = Settings.get_value(setting)
		ob.selected = values.find(now) if not values.is_empty() else int(now))


func _add_check(grid: GridContainer, label_key: String, setting: String) -> void:
	_add_label(grid, label_key)
	var check := CheckButton.new()
	check.button_pressed = bool(Settings.get_value(setting))
	check.toggled.connect(func(on: bool) -> void: Settings.set_value(setting, on))
	grid.add_child(check)
	_remember_first(check)
	_refreshers.append(func() -> void: check.set_pressed_no_signal(bool(Settings.get_value(setting))))


## Deslizador con su valor a la derecha. `display_mult` permite mostrar,
## por ejemplo, 0.75 como "75 %". `fmt` puede ser una clave de los textos (Fase 22: "FMT_PERCENT" dice
## "75 %" en español y "75%" en inglés; un "%d %%" fijo se cambia por esa clave).
func _add_slider(grid: GridContainer, label_key: String, setting: String,
		min_value: float, max_value: float, step: float, fmt: String,
		display_mult := 1.0) -> void:
	_add_label(grid, label_key)
	if fmt == "%d %%":
		fmt = "FMT_PERCENT"
	var row := HBoxContainer.new()
	row.custom_minimum_size.x = 340
	var slider := HSlider.new()
	slider.min_value = min_value
	slider.max_value = max_value
	slider.step = step
	slider.value = float(Settings.get_value(setting))
	slider.size_flags_horizontal = SIZE_EXPAND_FILL
	slider.size_flags_vertical = SIZE_SHRINK_CENTER
	# La rueda del ratón desplaza el panel (con la interfaz grande), no cambia el valor.
	slider.scrollable = false
	var value_label := Label.new()
	value_label.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	value_label.custom_minimum_size.x = 80
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.text = tr(fmt) % (slider.value * display_mult)
	# El tamaño de la interfaz se aplica al soltar el deslizador (si no, todo cambia de tamaño
	# bajo el ratón mientras se arrastra). Con teclado o mando se aplica al momento.
	var dragging := [false]
	slider.drag_started.connect(func() -> void: dragging[0] = true)
	slider.drag_ended.connect(func(_changed: bool) -> void:
		dragging[0] = false
		Settings.set_value(setting, slider.value))
	slider.value_changed.connect(func(v: float) -> void:
		value_label.text = tr(fmt) % (v * display_mult)
		if not (setting == "ui_scale" and dragging[0]):
			Settings.set_value(setting, v))
	row.add_child(slider)
	row.add_child(value_label)
	grid.add_child(row)
	_remember_first(slider)
	_refreshers.append(func() -> void:
		slider.set_value_no_signal(float(Settings.get_value(setting)))
		value_label.text = tr(fmt) % (slider.value * display_mult))
