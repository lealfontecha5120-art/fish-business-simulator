extends Node
## Herramienta: dibuja el logo del juego (ui/game_logo.gd) en una imagen PNG con fondo
## transparente, para las cápsulas de Steam (tools/marketing/capsulas.py).
## Uso (con pantalla o Xvfb): godot --path . res://tools/marketing/render_logo.tscn -- <archivo.png> [escala] [forma]
## Formas: "menu" (la del menú principal, con el emblema en su cuadro azul), "ancho" (en una línea, el pescado sin
## cuadro y el nombre más grande) y "alto" (FISH / BUSINESS / SIMULATOR en tres pisos, para que el nombre se lea con
## la cápsula chica). Fase 20 (P-18): el cuadro azul del emblema hacía que el logo pareciera de juego de celular, y
## en una línea las letras quedaban chicas en las cápsulas.

const BASE := Vector2i(600, 160)
const SIZES := {"menu": Vector2i(600, 160), "ancho": Vector2i(760, 170), "alto": Vector2i(680, 340)}


## El logo de las cápsulas: el mismo pescado dorado y las mismas letras, sin el cuadro del ícono.
class CapsuleLogo extends GameLogo:
	var layout := "ancho"

	func _draw() -> void:
		var font := UIStyle.font_title(800)
		if layout == "alto":
			_draw_tall(font)
		else:
			_draw_wide(font)

	func _draw_wide(font: Font) -> void:
		var title_size := 84
		var tw := font.get_string_size(TITLE, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x
		var fish_w := 132.0
		var x0 := (size.x - (fish_w + 18.0 + tw)) * 0.5
		_fish(Vector2(x0 + 62.0, 62.0), 1.15)
		var x := x0 + fish_w + 18.0
		_bold(font, Vector2(x, 92.0), TITLE, title_size)
		_ribbon(font, Vector2(x + tw - 4.0, 106.0), 34, true)

	func _draw_tall(font: Font) -> void:
		var big := 104
		var fish_w := 150.0
		var w1 := font.get_string_size("FISH", HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
		var x1 := (size.x - (fish_w + 10.0 + w1)) * 0.5
		_fish(Vector2(x1 + 70.0, 72.0), 1.35)
		_bold(font, Vector2(x1 + fish_w + 18.0, 110.0), "FISH", big)
		var w2 := font.get_string_size("BUSINESS", HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
		_bold(font, Vector2((size.x - w2) * 0.5, 212.0), "BUSINESS", big)
		_ribbon(font, Vector2(size.x * 0.5, 236.0), 42, false)

	## Como GameLogo._outlined, con el borde y la sombra en proporción a la letra (con la letra grande, el borde de
	## siempre quedaba delgado y el nombre se perdía sobre la escena).
	func _bold(font: Font, at: Vector2, text: String, font_size: int) -> void:
		var outline := roundi(font_size * 0.2)
		draw_string_outline(font, at + Vector2(0, font_size * 0.09), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, outline,
			Color(0, 0, 0, 0.45))
		draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, outline, NIGHT)
		draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, CREAM)

	## La cinta naranja de "SIMULATOR": con `right`, `at` es su borde derecho; si no, su centro.
	func _ribbon(font: Font, at: Vector2, font_size: int, right: bool) -> void:
		var sw := font.get_string_size(SUBTITLE, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var band_size := Vector2(sw + font_size * 1.2, font_size * 1.45)
		var pos := Vector2(at.x - band_size.x if right else at.x - band_size.x * 0.5, at.y)
		var band := Rect2(pos, band_size)
		var border := StyleBoxFlat.new()
		border.bg_color = NIGHT
		border.set_corner_radius_all(int(band_size.y * 0.5) + 4)
		draw_style_box(border, band.grow(4.0))
		draw_style_box(_rounded(Color(0.949, 0.549, 0.1569), int(band_size.y * 0.5), 4), band)
		draw_string(font, Vector2(band.position.x + font_size * 0.6, band.position.y + font_size * 1.05), SUBTITLE,
			HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, NIGHT)

	## El pescado dorado del ícono, con borde azul noche (sin el cuadro), centrado en `c`.
	func _fish(c: Vector2, s: float) -> void:
		draw_set_transform(c, 0.0, Vector2(s, s))
		var o := Vector2(-6, 0)
		var body := PackedVector2Array()
		for i in 40:
			var a := TAU * i / 40.0
			body.append(o + Vector2(cos(a) * 40.0, sin(a) * 25.0))
		var tail := PackedVector2Array([o + Vector2(32, 0), o + Vector2(64, -27), o + Vector2(64, 27)])
		for poly: PackedVector2Array in [tail, body]:
			var closed := poly.duplicate()
			closed.append(poly[0])
			draw_polyline(closed, NIGHT, 11.0, true)
		draw_colored_polygon(tail, GOLD)
		draw_colored_polygon(body, GOLD)
		draw_circle(o + Vector2(-20, -7), 6.0, NIGHT)
		draw_arc(o + Vector2(-4, 0), 20, -0.9, 0.9, 14, GOLD.darkened(0.25), 4.5, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://logo.png"
	var scale := float(args[1]) if args.size() > 1 else 3.0
	var layout: String = args[2] if args.size() > 2 and SIZES.has(args[2]) else "menu"
	var base: Vector2i = SIZES[layout]
	var vp := SubViewport.new()
	vp.transparent_bg = true
	vp.size = Vector2i(Vector2(base) * scale)
	# La interfaz se dibuja a su tamaño de siempre y se agranda con la letra nítida.
	vp.size_2d_override = base
	vp.size_2d_override_stretch = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var logo: GameLogo
	if layout == "menu":
		logo = GameLogo.new()
	else:
		logo = CapsuleLogo.new()
		(logo as CapsuleLogo).layout = layout
	logo.position = Vector2(8, 4)
	logo.size = Vector2(base) - Vector2(16, 8)
	vp.add_child(logo)
	for i in 4:
		await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(out)
	print("Logo: ", out)
	get_tree().quit()
