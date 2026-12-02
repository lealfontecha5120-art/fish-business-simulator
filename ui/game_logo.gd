class_name GameLogo
extends Control
## Logo del juego para el menú principal (Paso 7, docs/ESTILO.md, sección 5): el emblema del ícono (el
## pescado dorado sobre el azul del mar, con esquinas redondeadas) y el nombre en Baloo 2 muy
## gruesa, crema con borde azul noche y una sombra suave; "SIMULATOR" va en una cinta naranja.
## Se dibuja (no son etiquetas): el nombre del juego no se traduce.

const TITLE := "FISH BUSINESS"
const SUBTITLE := "SIMULATOR"
const SEA := Color(0.1216, 0.4353, 0.5451)  # azul del ícono
const GOLD := Color(0.949, 0.6941, 0.2039)  # pescado del ícono
const CREAM := Color(0.9451, 0.8667, 0.698)
const NIGHT := Color(0.071, 0.129, 0.184)


func _init() -> void:
	custom_minimum_size = Vector2(560, 150)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var h := size.y
	# Emblema.
	var e := Rect2(Vector2(0, (h - 128.0) * 0.5), Vector2(128, 128))
	draw_style_box(_rounded(SEA, 26, 6), e)
	var c := e.get_center() + Vector2(-6, 0)
	var body := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		body.append(c + Vector2(cos(a) * 36.0, sin(a) * 22.0))
	draw_colored_polygon(body, GOLD)
	var tail := PackedVector2Array([c + Vector2(30, 0), c + Vector2(58, -24), c + Vector2(58, 24)])
	draw_colored_polygon(tail, GOLD)
	# Borde suavizado del mismo color (los polígonos solos salen dentados).
	body.append(body[0])
	draw_polyline(body, GOLD, 1.6, true)
	tail.append(tail[0])
	draw_polyline(tail, GOLD, 1.6, true)
	draw_circle(c + Vector2(-18, -6), 5.5, NIGHT)
	draw_arc(c + Vector2(-4, 0), 18, -0.9, 0.9, 12, GOLD.darkened(0.2), 4.0, true)
	# Nombre.
	var font := UIStyle.font_title(800)
	var x := e.end.x + 22.0
	var title_size := 64
	var y := h * 0.5 + 6.0
	_outlined(font, Vector2(x, y), TITLE, title_size)
	# Cinta de "SIMULATOR".
	var sub_size := 30
	var sw := font.get_string_size(SUBTITLE, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_size).x
	var band := Rect2(Vector2(x + 4.0, y + 12.0), Vector2(sw + 34.0, 42.0))
	draw_style_box(_rounded(Color(0.949, 0.549, 0.1569), 21, 4), band)
	draw_string(font, Vector2(band.position.x + 17.0, band.position.y + 31.0), SUBTITLE, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_size, NIGHT)


## Texto con borde grueso y sombra (como un letrero pintado).
func _outlined(font: Font, at: Vector2, text: String, font_size: int) -> void:
	draw_string_outline(font, at + Vector2(3, 5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 12, Color(0, 0, 0, 0.35))
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 12, NIGHT)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, CREAM)


func _rounded(color: Color, radius: int, shadow: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	box.shadow_color = Color(0, 0, 0, 0.3)
	box.shadow_size = shadow
	box.shadow_offset = Vector2(0, 3)
	return box
