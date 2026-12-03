class_name GraphicsPanel
extends Control
## Gráficos avanzados (Fase 12, G8): cada parte de los gráficos por separado. Abajo, una ayuda dice qué hace y
## cuánto pesa la parte enfocada (con el ratón encima o con el mando). Se abre desde Opciones. Cada cambio se
## aplica al instante (sin reiniciar) y deja la calidad en "Personalizada"; elegir Baja, Media, Alta o Ultra en
## Opciones vuelve a poner cada parte en el nivel de esa calidad. La escala, el método de escalado, el límite de
## FPS, la sincronización vertical y el campo de visión están en Opciones.

signal closed

## [opción, clave del nombre, claves de cada nivel] en el orden en que se muestran.
const ROWS := [
	["gfx_shadows", "OPT_GFX_SHADOWS", ["OPT_QUALITY_LOW", "OPT_QUALITY_MEDIUM", "OPT_QUALITY_HIGH", "OPT_QUALITY_ULTRA"]],
	["gfx_people_shadows", "OPT_GFX_PEOPLE_SHADOWS", ["OPT_GFX_NEAR_15", "OPT_GFX_NEAR_30", "OPT_GFX_NEAR_45", "OPT_GFX_ALL"]],
	["gfx_ao", "OPT_GFX_AO", ["OPT_GFX_OFF", "OPT_QUALITY_LOW", "OPT_QUALITY_MEDIUM", "OPT_QUALITY_HIGH"]],
	["gfx_bounce", "OPT_GFX_BOUNCE", ["OPT_GFX_OFF", "OPT_GFX_NORMAL", "OPT_QUALITY_HIGH"]],
	["gfx_aa", "OPT_GFX_AA", ["FXAA", "MSAA 2×", "MSAA 4×"]],
	["gfx_glow", "OPT_GFX_GLOW", []],
	["gfx_reflections", "OPT_GFX_REFLECTIONS", []],
	["gfx_particles", "OPT_GFX_PARTICLES", ["OPT_GFX_FEW", "OPT_GFX_NORMAL", "OPT_GFX_MANY"]],
	["gfx_fog", "OPT_GFX_FOG", []],
	["gfx_draw_distance", "OPT_GFX_DRAW_DISTANCE", ["OPT_GFX_SHORT", "OPT_GFX_NORMAL", "OPT_GFX_LONG"]],
	["gfx_crowd", "OPT_GFX_CROWD", ["OPT_GFX_FEW_PEOPLE", "OPT_GFX_ALL_PEOPLE"]],
]
## Desde este ancho (de la interfaz) van dos partes por fila; si no, una (y el panel se desplaza).
const WIDE_WIDTH := 1060.0

var _quality_label: Label
var _help: Label
var _grid: GridContainer
var _column: VBoxContainer
var _first: Control
var _back: Button
var _panel: Control
## Para volver a leer cada control al abrir (la calidad pudo cambiar en Opciones).
var _refreshers: Array[Callable] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UIStyle.get_theme()
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	_column = UIStyle.make_centered_panel(self, 1040.0)
	_panel = _column.get_parent() as Control
	_column.add_theme_constant_override("separation", 6)
	_column.add_child(UIStyle.make_title("OPT_GFX_TITLE", UIStyle.SIZE_SUBTITLE))
	_quality_label = Label.new()
	_quality_label.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_quality_label.modulate = UIStyle.COLOR_HIGHLIGHT
	_quality_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quality_label.custom_minimum_size.x = 900
	_column.add_child(_quality_label)
	_grid = GridContainer.new()
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 6)
	_column.add_child(_grid)
	for row: Array in ROWS:
		_add_row(row[0], row[1], row[2])
	# La ayuda de la parte enfocada: siempre del alto de tres líneas, así el panel no salta.
	_help = Label.new()
	_help.name = "Help"
	_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_help.custom_minimum_size = Vector2(900, 84)
	_help.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	_help.modulate = Color(1, 1, 1, 0.85)
	_help.text = str(ROWS[0][1]) + "_HINT"
	_column.add_child(_help)
	_back = UIStyle.make_button("MENU_BACK")
	_back.size_flags_horizontal = SIZE_SHRINK_CENTER
	_back.pressed.connect(func() -> void: closed.emit())
	_column.add_child(_back)
	visibility_changed.connect(func() -> void:
		if visible:
			refresh()
			UIStyle.focus_later(_first))
	resized.connect(_fit_layout)
	_fit_layout()
	Settings.settings_changed.connect(_update_quality_label)
	tree_exiting.connect(func() -> void:
		if Settings.settings_changed.is_connected(_update_quality_label):
			Settings.settings_changed.disconnect(_update_quality_label))
	refresh()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		closed.emit()
		get_viewport().set_input_as_handled()


## Dos partes por fila si caben (la Steam Deck con el texto al 120 % entra); si no, una por fila.
func _fit_layout() -> void:
	if _grid == null or not is_inside_tree():
		return
	var wide := get_viewport_rect().size.x >= WIDE_WIDTH
	_grid.columns = 4 if wide else 2
	_panel.custom_minimum_size.x = 1040.0 if wide else 760.0
	_help.custom_minimum_size.x = 900.0 if wide else 700.0
	_quality_label.custom_minimum_size.x = _help.custom_minimum_size.x


## Pone cada control con el nivel que se usa ahora (el de la calidad o el elegido a mano).
func refresh() -> void:
	for r in _refreshers:
		r.call()
	_update_quality_label()


func _update_quality_label() -> void:
	if _quality_label == null:
		return
	var q := int(Settings.get_value("quality"))
	_quality_label.text = tr("OPT_GFX_QUALITY_NOW") % tr(Settings.QUALITY_KEYS[clampi(q, 0, Settings.QUALITY_KEYS.size() - 1)])


func _add_row(setting: String, label_key: String, items: Array) -> void:
	var label := Label.new()
	label.text = label_key
	label.custom_minimum_size.x = 250
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_grid.add_child(label)
	var control: Control
	if items.is_empty():
		var check := CheckButton.new()
		check.name = setting
		check.toggled.connect(func(on: bool) -> void:
			Settings.set_value(setting, 1 if on else 0))
		_refreshers.append(func() -> void: check.set_pressed_no_signal(Settings.gfx(setting) == 1))
		control = check
	else:
		var ob := OptionButton.new()
		ob.name = setting
		ob.custom_minimum_size.x = 230
		ob.clip_text = true
		for k: String in items:
			ob.add_item(k)
		ob.item_selected.connect(func(index: int) -> void: Settings.set_value(setting, index))
		_refreshers.append(func() -> void: ob.selected = Settings.gfx(setting))
		control = ob
	control.tooltip_text = label_key + "_HINT"
	_grid.add_child(control)
	if _first == null:
		_first = control
	# Qué hace y cuánto pesa: en la ayuda de abajo al enfocarla (también con mando, sin el globo de ayuda).
	var show_help := func() -> void: _help.text = label_key + "_HINT"
	control.focus_entered.connect(show_help)
	control.mouse_entered.connect(show_help)
