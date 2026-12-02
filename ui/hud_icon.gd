class_name HudIcon
extends Control
## Íconos de la interfaz (Paso 7, docs/ESTILO.md, sección 5), dibujados en el proyecto con la
## paleta: dinero, día, reloj, lugar, clima (sol, nubes, lluvia), reputación, energía, ánimo,
## pescado, hielo, temporada, objetivo, renovación y los botones del ratón. Formas simples con un
## borde oscuro, para que se lean sobre cualquier fondo. Cada ícono se dibuja una sola vez en una
## textura del tamaño justo (por tipo y tamaño en pantalla) y después se pinta esa textura: dibujar
## las formas en cada cuadro costaba unas 7 llamadas de dibujo por ícono.
## (Los packs Game Icons y UI Pack de Kenney, CC0, no se pudieron bajar desde el servidor: están en
## la lista de descargas pendientes de docs/fases/FASE_11.md.)

enum Kind { MONEY, DAY, CLOCK, PLACE, SUN, CLOUD, RAIN, STAR, ENERGY, MOOD, FISH, ICE, SEASON, GOAL, RENOVATION, MOUSE_LEFT, MOUSE_RIGHT }

const OUTLINE := Color(0.071, 0.129, 0.184)  # azul noche

## Texturas ya dibujadas: (tipo, píxeles) → textura; y las que se están dibujando.
static var _baked := {}
static var _baking := {}
## true en la copia que se dibuja en la textura (esa dibuja las formas).
var _bake_copy := false
## Píxeles de la textura que dibuja la copia (la copia está en su propio SubViewport, sin la
## escala de la interfaz: no los puede calcular ella).
var _bake_px := 0

@export var kind: Kind = Kind.MONEY:
	set(value):
		kind = value
		queue_redraw()


static func make(p_kind: Kind, size := 30.0) -> HudIcon:
	var icon := HudIcon.new()
	icon.kind = p_kind
	icon.custom_minimum_size = Vector2(size, size)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return icon


func _ready() -> void:
	add_to_group(&"hud_icons")


func _draw() -> void:
	var side := minf(size.x, size.y)
	if side <= 0.0:
		return
	# Píxeles de verdad en pantalla (con la escala de la interfaz).
	if _bake_copy:
		# Llena toda la textura: las formas se dibujan a `side` y se agrandan o achican a sus píxeles.
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * bake_scale(_bake_px, side))
		_draw_shape()
		return
	var ui_scale := get_viewport().get_final_transform().get_scale().x if is_inside_tree() else 1.0
	var px := int(roundf(side * ui_scale))
	var key := Vector2i(int(kind), px)
	if _baked.has(key):
		draw_texture_rect(_baked[key], Rect2((size - Vector2(side, side)) * 0.5, Vector2(side, side)), false)
		return
	_draw_shape()
	if px >= 8 and not _baking.has(key) and is_inside_tree() and DisplayServer.get_name() != "headless":
		_baking[key] = true
		_bake.call_deferred(kind, px, side)


## Escala con la que la copia dibuja sus formas en la textura: de `side` (tamaño del ícono en la
## interfaz) a `px` (píxeles de la textura, con la escala de la interfaz).
static func bake_scale(px: int, side: float) -> float:
	return float(px) / side if side > 0.0 else 1.0


## Dibuja el ícono una vez en una textura (en un SubViewport) y avisa a los íconos para que la usen.
func _bake(p_kind: Kind, px: int, side: float) -> void:
	var tree := get_tree()
	if tree == null:
		return
	var vp := SubViewport.new()
	vp.size = Vector2i(px, px)
	vp.transparent_bg = true
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var copy := HudIcon.new()
	copy._bake_copy = true
	copy._bake_px = px
	copy.kind = p_kind
	copy.size = Vector2(side, side)
	vp.add_child(copy)
	tree.root.add_child(vp)
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	if img == null or img.is_empty():
		return
	_baked[Vector2i(int(p_kind), px)] = ImageTexture.create_from_image(img)
	tree.call_group(&"hud_icons", &"queue_redraw")


func _draw_shape() -> void:
	var s := minf(size.x, size.y)
	var c := size * 0.5
	var w := maxf(1.5, s * 0.07)  # grosor del borde
	match kind:
		Kind.MONEY:
			_disc(c, s * 0.44, Palette.color("dorado_moneda"), w)
			draw_arc(c, s * 0.3, 0.0, TAU, 24, Palette.color("ocre").darkened(0.15), w * 0.8, true)
			_text(c, "$", s * 0.5, OUTLINE)
		Kind.DAY:
			var r := Rect2(c - Vector2(s * 0.4, s * 0.36), Vector2(s * 0.8, s * 0.76))
			draw_rect(r, Palette.color("cal_blanca"))
			draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.3)), Palette.color("coral"))
			draw_rect(r, OUTLINE, false, w)
			for i in 2:
				var x := r.position.x + r.size.x * (0.3 + 0.4 * i)
				draw_line(Vector2(x, r.position.y - s * 0.08), Vector2(x, r.position.y + s * 0.1), OUTLINE, w)
			for i in 3:
				for j in 2:
					draw_rect(Rect2(r.position + Vector2(r.size.x * (0.18 + 0.27 * i), r.size.y * (0.45 + 0.25 * j)),
						Vector2(s * 0.1, s * 0.08)), OUTLINE)
		Kind.CLOCK:
			_disc(c, s * 0.44, Palette.color("cal_blanca"), w)
			draw_line(c, c + Vector2(0, -s * 0.28), OUTLINE, w)
			draw_line(c, c + Vector2(s * 0.2, s * 0.06), OUTLINE, w)
			draw_circle(c, w * 0.8, OUTLINE)
		Kind.PLACE:
			var top := c + Vector2(0, -s * 0.12)
			var pts := PackedVector2Array()
			for i in 17:
				var a := PI * 0.85 + (PI * 1.3) * i / 16.0
				pts.append(top + Vector2(cos(a), sin(a)) * s * 0.3)
			pts.append(c + Vector2(0, s * 0.45))
			draw_colored_polygon(pts, Palette.color("coral"))
			pts.append(pts[0])
			draw_polyline(pts, OUTLINE, w, true)
			draw_circle(top, s * 0.11, Palette.color("cal_blanca"))
		Kind.SUN:
			for i in 8:
				var a := TAU * i / 8.0
				draw_line(c + Vector2(cos(a), sin(a)) * s * 0.3, c + Vector2(cos(a), sin(a)) * s * 0.47,
					Palette.color("ocre").darkened(0.1), w * 1.2)
			_disc(c, s * 0.25, Palette.color("dorado_moneda"), w)
		Kind.CLOUD:
			_cloud(c + Vector2(0, s * 0.05), s, Palette.color("cal_blanca"), w)
		Kind.RAIN:
			_cloud(c + Vector2(0, -s * 0.1), s * 0.9, Palette.color("acera"), w)
			for i in 3:
				var x := c.x + (i - 1) * s * 0.22
				draw_line(Vector2(x, c.y + s * 0.18), Vector2(x - s * 0.06, c.y + s * 0.42), Palette.color("azul_cielo"), w * 1.3)
		Kind.STAR:
			var pts := PackedVector2Array()
			for i in 10:
				var a := -PI * 0.5 + TAU * i / 10.0
				var r := s * (0.46 if i % 2 == 0 else 0.2)
				pts.append(c + Vector2(cos(a), sin(a)) * r + Vector2(0, s * 0.03))
			draw_colored_polygon(pts, Palette.color("dorado_moneda"))
			pts.append(pts[0])
			draw_polyline(pts, OUTLINE, w, true)
		Kind.ENERGY:
			# Rayo ancho (delgado se perdía a 720p).
			var pts := PackedVector2Array([c + Vector2(s * 0.12, -s * 0.46), c + Vector2(-s * 0.34, s * 0.08),
				c + Vector2(-s * 0.04, s * 0.08), c + Vector2(-s * 0.14, s * 0.46), c + Vector2(s * 0.34, -s * 0.1),
				c + Vector2(s * 0.04, -s * 0.1)])
			draw_colored_polygon(pts, Palette.color("dorado_moneda"))
			pts.append(pts[0])
			draw_polyline(pts, OUTLINE, w, true)
		Kind.MOOD:
			_disc(c, s * 0.44, Palette.color("ocre"), w)
			draw_circle(c + Vector2(-s * 0.14, -s * 0.1), s * 0.06, OUTLINE)
			draw_circle(c + Vector2(s * 0.14, -s * 0.1), s * 0.06, OUTLINE)
			draw_arc(c + Vector2(0, s * 0.02), s * 0.22, 0.35, PI - 0.35, 12, OUTLINE, w, true)
		Kind.FISH:
			# El pescado del ícono del juego: cuerpo dorado, cola y ojo.
			var body := PackedVector2Array()
			for i in 20:
				var a := TAU * i / 20.0
				body.append(c + Vector2(cos(a) * s * 0.3 - s * 0.08, sin(a) * s * 0.19))
			draw_colored_polygon(body, Palette.color("naranja_pez"))
			var tail := PackedVector2Array([c + Vector2(s * 0.18, 0), c + Vector2(s * 0.46, -s * 0.22), c + Vector2(s * 0.46, s * 0.22)])
			draw_colored_polygon(tail, Palette.color("naranja_pez"))
			body.append(body[0])
			draw_polyline(body, OUTLINE, w, true)
			tail.append(tail[0])
			draw_polyline(tail, OUTLINE, w, true)
			draw_circle(c + Vector2(-s * 0.24, -s * 0.04), s * 0.05, OUTLINE)
		Kind.ICE:
			# Cubo de hielo: tres caras de azules claros.
			var t := c + Vector2(0, -s * 0.42)
			var l := c + Vector2(-s * 0.38, -s * 0.2)
			var r := c + Vector2(s * 0.38, -s * 0.2)
			var m := c + Vector2(0, 0.0)
			var bl := c + Vector2(-s * 0.38, s * 0.24)
			var br := c + Vector2(s * 0.38, s * 0.24)
			var b := c + Vector2(0, s * 0.44)
			draw_colored_polygon(PackedVector2Array([t, r, m, l]), Color(0.86, 0.95, 1.0))
			draw_colored_polygon(PackedVector2Array([l, m, b, bl]), Palette.color("azul_cielo").lightened(0.25))
			draw_colored_polygon(PackedVector2Array([m, r, br, b]), Palette.color("azul_cielo"))
			draw_polyline(PackedVector2Array([t, r, br, b, bl, l, t]), OUTLINE, w, true)
			draw_polyline(PackedVector2Array([l, m, r]), OUTLINE, w * 0.7, true)
			draw_line(m, b, OUTLINE, w * 0.7)
		Kind.SEASON:
			draw_line(c + Vector2(-s * 0.3, -s * 0.44), c + Vector2(-s * 0.3, s * 0.46), OUTLINE, w)
			var flag := PackedVector2Array([c + Vector2(-s * 0.28, -s * 0.42), c + Vector2(s * 0.42, -s * 0.24),
				c + Vector2(-s * 0.28, -s * 0.04)])
			draw_colored_polygon(flag, Palette.color("coral"))
			flag.append(flag[0])
			draw_polyline(flag, OUTLINE, w, true)
		Kind.GOAL:
			# Diana: lo que hay que hacer ahora.
			_disc(c, s * 0.44, Palette.color("cal_blanca"), w)
			draw_circle(c, s * 0.29, Palette.color("coral"))
			draw_circle(c, s * 0.16, Palette.color("cal_blanca"))
			draw_circle(c, s * 0.07, Palette.color("coral"))
		Kind.MOUSE_LEFT, Kind.MOUSE_RIGHT:
			# Ratón con el botón que se usa resaltado.
			var body := Rect2(c - Vector2(s * 0.26, s * 0.42), Vector2(s * 0.52, s * 0.84))
			var box := StyleBoxFlat.new()
			box.bg_color = Palette.color("cal_blanca")
			box.set_corner_radius_all(int(s * 0.26))
			box.border_color = OUTLINE
			box.set_border_width_all(int(maxf(1.0, w)))
			box.anti_aliasing = true
			draw_style_box(box, body)
			var half := Rect2(body.position + Vector2(w, w), Vector2(body.size.x * 0.5 - w, body.size.y * 0.42 - w))
			if kind == Kind.MOUSE_RIGHT:
				half.position.x = c.x
			var hl := StyleBoxFlat.new()
			hl.bg_color = Palette.color("dorado_moneda")
			if kind == Kind.MOUSE_LEFT:
				hl.corner_radius_top_left = int(s * 0.22)
			else:
				hl.corner_radius_top_right = int(s * 0.22)
			draw_style_box(hl, half)
			draw_line(Vector2(c.x, body.position.y), Vector2(c.x, body.position.y + body.size.y * 0.42), OUTLINE, w * 0.8)
			draw_line(Vector2(body.position.x, body.position.y + body.size.y * 0.42),
				Vector2(body.end.x, body.position.y + body.size.y * 0.42), OUTLINE, w * 0.8)
		Kind.RENOVATION:
			# Martillo.
			draw_line(c + Vector2(-s * 0.3, s * 0.4), c + Vector2(s * 0.12, -s * 0.12), Palette.color("madera_clara"), w * 2.2)
			var head := PackedVector2Array([c + Vector2(-s * 0.06, -s * 0.38), c + Vector2(s * 0.42, s * 0.02),
				c + Vector2(s * 0.3, s * 0.16), c + Vector2(-s * 0.18, -s * 0.24)])
			draw_colored_polygon(head, Palette.color("zinc"))
			head.append(head[0])
			draw_polyline(head, OUTLINE, w, true)


func _disc(center: Vector2, radius: float, color: Color, outline: float) -> void:
	draw_circle(center, radius, color)
	draw_arc(center, radius, 0.0, TAU, 32, OUTLINE, outline, true)


func _cloud(center: Vector2, s: float, color: Color, outline: float) -> void:
	var parts := [[Vector2(-s * 0.2, s * 0.06), s * 0.2], [Vector2(s * 0.02, -s * 0.06), s * 0.25], [Vector2(s * 0.24, s * 0.08), s * 0.18]]
	for p: Array in parts:
		draw_circle(center + p[0], p[1] + outline, OUTLINE)
	for p: Array in parts:
		draw_circle(center + p[0], p[1], color)
	draw_rect(Rect2(center + Vector2(-s * 0.2, s * 0.08), Vector2(s * 0.44, s * 0.18)), color)
	draw_line(center + Vector2(-s * 0.22, s * 0.26 + outline * 0.5), center + Vector2(s * 0.26, s * 0.26 + outline * 0.5), OUTLINE, outline)


func _text(center: Vector2, text: String, font_size: float, color: Color) -> void:
	var font := UIStyle.font_title(800)
	var fs := int(font_size)
	var ts := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	draw_string(font, center + Vector2(-ts.x * 0.5, ts.y * 0.32), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)
