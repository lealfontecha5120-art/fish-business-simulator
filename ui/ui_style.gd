class_name UIStyle
extends RefCounted
## Estilo de la interfaz (colores, letras, tamaños, botones).
## Letras (docs/ESTILO.md 4.3): Baloo 2 en títulos y botones; Nunito en el texto y los números.
## Escala de 5 tamaños a 1920×1080; nada por debajo de 20 en toda la interfaz.

const COLOR_PANEL := Color(0.07, 0.13, 0.19, 0.97)
const COLOR_BUTTON := Color(0.13, 0.24, 0.33)
const COLOR_ACCENT := Color(0.12, 0.62, 0.72)
const COLOR_ACCENT_DARK := Color(0.08, 0.45, 0.53)
const COLOR_TEXT := Color(0.96, 0.97, 0.98)
const COLOR_HIGHLIGHT := Color(0.95, 0.69, 0.2)
## Fase 21 (P-43): botón apagado, más oscuro que uno normal, con su texto gris claro (más de 4,5 a 1 de contraste;
## antes quedaba el gris a media transparencia del tema de Godot, 4,1 a 1).
const COLOR_BUTTON_DISABLED := Color(0.09, 0.16, 0.22)
const COLOR_TEXT_DISABLED := Color(0.68, 0.71, 0.74)
## Fase 21 (P-76): el riel de los deslizadores (más de 3 a 1 contra el panel; antes 1,03 a 1).
const COLOR_SLIDER_RAIL := Color(0.36, 0.46, 0.56)
## Colores de estado con "Colores para daltonismo" (Opciones, Fase 12 Paso 8): azul en vez de verde
## (bien) y naranja en vez de rojo (mal), de la paleta de Okabe e Ito, que se distinguen con cualquier
## tipo de daltonismo. Los estados además llevan ícono, número o texto.
const COLOR_GOOD_CB := Color(0.45, 0.75, 1.0)
const COLOR_BAD_CB := Color(1.0, 0.62, 0.15)

## Escala tipográfica: título, subtítulo, sección, texto y detalle.
const SIZE_TITLE := 48
const SIZE_SUBTITLE := 34
const SIZE_SECTION := 26
const SIZE_TEXT := 22
const SIZE_DETAIL := 20
const SIZES: Array[int] = [SIZE_TITLE, SIZE_SUBTITLE, SIZE_SECTION, SIZE_TEXT, SIZE_DETAIL]
const FONT_TITLE_PATH := "res://assets/fonts/Baloo2[wght].ttf"
const FONT_TEXT_PATH := "res://assets/fonts/Nunito[wght].ttf"

static var _theme: Theme
static var _fonts := {}


## Baloo 2 (títulos, botones y letreros) con el peso pedido (400 a 800).
static func font_title(weight := 700) -> FontVariation:
	return _font(FONT_TITLE_PATH, weight)


## Nunito (texto, números y HUD) con el peso pedido (200 a 1000).
static func font_text(weight := 600) -> FontVariation:
	return _font(FONT_TEXT_PATH, weight)


static func _font(path: String, weight: int) -> FontVariation:
	var key := "%s:%d" % [path, weight]
	if not _fonts.has(key):
		var v := FontVariation.new()
		v.base_font = load(path) as FontFile
		# Las claves son etiquetas OpenType en número ("wght" = peso); con texto no se aplican.
		v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
		_fonts[key] = v
	return _fonts[key]


static func get_theme() -> Theme:
	if _theme == null:
		_theme = _build_theme()
	return _theme


static func _build_theme() -> Theme:
	var t := Theme.new()
	t.default_font = font_text(600)
	t.default_font_size = SIZE_TEXT

	var normal := _box(COLOR_BUTTON)
	var hover := _box(COLOR_ACCENT)
	var pressed := _box(COLOR_ACCENT_DARK)
	var focus := _box(Color(0, 0, 0, 0))
	focus.draw_center = false
	focus.border_color = COLOR_HIGHLIGHT
	focus.set_border_width_all(3)
	for type in ["Button", "OptionButton", "CheckButton"]:
		t.set_stylebox("normal", type, normal)
		t.set_stylebox("hover", type, hover)
		t.set_stylebox("pressed", type, pressed)
		t.set_stylebox("focus", type, focus)
		t.set_color("font_color", type, COLOR_TEXT)
		t.set_color("font_hover_color", type, COLOR_TEXT)
		t.set_color("font_pressed_color", type, COLOR_TEXT)
		t.set_color("font_focus_color", type, COLOR_TEXT)
		t.set_stylebox("disabled", type, _box(COLOR_BUTTON_DISABLED))
		t.set_color("font_disabled_color", type, COLOR_TEXT_DISABLED)
		# Botones de los menús en Nunito gruesa (Baloo 2 a 22 se veía más pequeña que el texto
		# mínimo); los botones grandes (make_button) van en Baloo 2 a tamaño de sección.
		t.set_font("font", type, font_text(800))

	var panel := _box(COLOR_PANEL)
	panel.set_content_margin_all(32)
	panel.set_corner_radius_all(16)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_color("font_color", "Label", COLOR_TEXT)
	var rail := StyleBoxFlat.new()
	rail.bg_color = COLOR_SLIDER_RAIL
	rail.set_corner_radius_all(4)
	rail.content_margin_top = 4
	rail.content_margin_bottom = 4
	var filled := rail.duplicate() as StyleBoxFlat
	filled.bg_color = COLOR_ACCENT
	t.set_stylebox("slider", "HSlider", rail)
	t.set_stylebox("grabber_area", "HSlider", filled)
	t.set_stylebox("grabber_area_highlight", "HSlider", filled)
	return t


## Contraste WCAG entre dos colores (1 a 21).
static func contrast(a: Color, b: Color) -> float:
	var lum := func(c: Color) -> float:
		var ch := func(v: float) -> float: return v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4)
		return 0.2126 * ch.call(c.r) + 0.7152 * ch.call(c.g) + 0.0722 * ch.call(c.b)
	var la: float = lum.call(a)
	var lb: float = lum.call(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


static func _box(c: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = c
	box.set_corner_radius_all(8)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	return box


## Botón grande de menú. `text_key` es una clave de traducción.
static func make_button(text_key: String) -> Button:
	var b := Button.new()
	b.text = text_key
	b.custom_minimum_size = Vector2(340, 56)
	b.add_theme_font_override("font", font_title(700))
	b.add_theme_font_size_override("font_size", SIZE_SECTION)
	return b


## Entrada suave de un menú (aparece en 0,14 s), igual que los menús de la calle.
static func appear(control: Control) -> void:
	if not control.is_inside_tree():
		return
	control.modulate.a = 0.0
	var t := control.create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_property(control, "modulate:a", 1.0, 0.14)


## Título centrado. Desde el tamaño de sección va en Baloo 2; más pequeño, en Nunito.
static func make_title(text_key: String, font_size := SIZE_SUBTITLE) -> Label:
	var l := Label.new()
	l.text = text_key
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_font_override("font", font_title(700) if font_size >= SIZE_SECTION else font_text(700))
	return l


## Contenedor centrado en pantalla con un panel y una columna vertical dentro.
## Devuelve la columna (VBoxContainer) para agregarle contenido.
## Si el panel no cabe (por ejemplo, con la interfaz grande en Opciones), se puede desplazar
## con la rueda o las barras, y sigue solo al botón que tiene el foco (teclado y mando).
static func make_centered_panel(parent: Control, min_width := 480.0) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = "PanelScroll"
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.follow_focus = true
	parent.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(min_width, 0)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)
	return column


static func colorblind() -> bool:
	return bool(Settings.get_value("colorblind"))


## Un verde de estado ("bien", "cabe", "ganancia"): con colores para daltonismo pasa a azul (con el
## mismo alfa); si no, queda igual.
static func good(normal: Color) -> Color:
	return Color(COLOR_GOOD_CB, normal.a) if colorblind() else normal


## Un rojo de estado ("mal", "no cabe", "pérdida"): con colores para daltonismo pasa a naranja.
static func bad(normal: Color) -> Color:
	return Color(COLOR_BAD_CB, normal.a) if colorblind() else normal


## Los textos que nombran los colores de estado ("verde: precio justo") tienen una versión `_CB` con los
## colores para daltonismo (azul y naranja). Da la clave que toca ahora (la de siempre si no hay versión).
static func color_key(key: String) -> String:
	var cb_key := key + "_CB"
	if colorblind() and String(TranslationServer.translate(cb_key)) != cb_key:
		return cb_key
	return key


## Menos movimiento y sin destellos (Opciones): sin flecha que flota, sin rebote de los menús y sin
## el destello del minijuego.
static func reduce_motion() -> bool:
	return bool(Settings.get_value("reduce_motion"))


## Fase 19 (jurado de sensación): cuánto se mueven los saltos del trabajo (tapas, bandejas, letreros): con "menos
## movimiento", un tercio.
static func motion_scale() -> float:
	return 0.35 if reduce_motion() else 1.0


## Le da el foco a `control` un instante después (cuando ya está armado el menú), solo si sigue en
## pantalla: si en ese tiempo se cerró el menú o cambió la escena, no hace nada (antes era un error).
static func focus_later(control: Control) -> void:
	(func() -> void:
		if is_instance_valid(control) and control.is_inside_tree() and control.is_visible_in_tree():
			control.grab_focus()).call_deferred()


## El primer control visible que puede recibir el foco dentro de `root` (o null).
static func first_focusable(root: Node) -> Control:
	for child in root.get_children():
		var c := child as Control
		if c == null or not c.is_visible_in_tree() or c.is_queued_for_deletion():
			continue
		if c.focus_mode == Control.FOCUS_ALL and not c is ScrollContainer \
				and not (c is BaseButton and (c as BaseButton).disabled):
			return c
		var inner := first_focusable(c)
		if inner:
			return inner
	return null


## Av Pág, Re Pág, Inicio y Fin desplazan una lista larga con teclado (Fase 15, revisión ronda 1: en la oficina las
## filas sin botón no se alcanzaban con el foco). Devuelve true si la tecla se usó.
static func scroll_with_page_keys(scroll: ScrollContainer, event: InputEvent, page := 220) -> bool:
	if scroll == null or not event is InputEventKey or not (event as InputEventKey).pressed:
		return false
	var step := 0
	match (event as InputEventKey).keycode:
		KEY_PAGEDOWN:
			step = page
		KEY_PAGEUP:
			step = -page
		KEY_END:
			step = 100000
		KEY_HOME:
			step = -100000
	if step == 0:
		return false
	scroll.scroll_vertical += step
	return true


## Desplaza una lista larga con el stick derecho del mando (y con la cruceta, el stick
## izquierdo o las flechas si `with_dpad`), para las páginas que solo tienen texto.
static func scroll_with_gamepad(scroll: ScrollContainer, delta: float, with_dpad := false) -> void:
	var axis := Input.get_axis("look_up", "look_down")
	if with_dpad:
		axis += Input.get_axis("ui_up", "ui_down")
	if absf(axis) > 0.15:
		scroll.scroll_vertical += int(clampf(axis, -1.0, 1.0) * 900.0 * delta)
