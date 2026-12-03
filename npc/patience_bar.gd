class_name PatienceBar
extends Node3D
## Barrita de paciencia bajo el globo de un cliente (G5): en vez de "Paciencia 88 %", una barra que se acorta
## y pasa de verde a rojo. Mira siempre a la cámara, se ve a través de las cosas (como el globo), se desvanece de
## muy cerca y se esconde en el modo foto. Es solo dibujo.

const WIDTH_PX := 100
const HEIGHT_PX := 9
## Metros por píxel: la barra mide 30 × 2,7 cm.
const PIXEL := 0.003
const FULL := Color(0.357, 0.749, 0.416)  # verde bien de la paleta
const EMPTY := Color(0.878, 0.353, 0.31)  # rojo alerta

static var _texture: ImageTexture

var _back: Sprite3D
var _fill: Sprite3D
var value := -1.0


static func _shared_texture() -> ImageTexture:
	if _texture == null:
		var img := Image.create(WIDTH_PX, HEIGHT_PX, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_texture = ImageTexture.create_from_image(img)
	return _texture


func _ready() -> void:
	_back = _sprite(Color(0.071, 0.129, 0.184, 0.85), 0)
	_back.region_rect = Rect2(0, 0, WIDTH_PX, HEIGHT_PX)
	_fill = _sprite(FULL, 1)
	set_value(1.0)


func _sprite(color: Color, priority: int) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = _shared_texture()
	s.pixel_size = PIXEL
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.no_depth_test = true
	s.shaded = false
	s.double_sided = true
	s.render_priority = priority
	s.modulate = color
	s.region_enabled = true
	s.centered = false
	# El borde izquierdo queda fijo: la barra se acorta hacia la izquierda.
	s.offset = Vector2(-WIDTH_PX * 0.5, 0)
	s.visibility_range_begin = NpcVisuals.BUBBLE_NEAR
	s.visibility_range_begin_margin = 0.4
	s.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	s.add_to_group(NpcVisuals.BUBBLE_GROUP)
	s.visible = get_tree().get_nodes_in_group("photo_mode_on").is_empty() if is_inside_tree() else true
	add_child(s)
	return s


## Paciencia de 0 a 1.
func set_value(p: float) -> void:
	p = clampf(p, 0.0, 1.0)
	if is_equal_approx(p, value) or _fill == null:
		return
	value = p
	_fill.region_rect = Rect2(0, 0, maxf(1.0, round(WIDTH_PX * p)), HEIGHT_PX)
	# Con colores para daltonismo (Paso 8), naranja y azul en vez de rojo y verde.
	_fill.modulate = UIStyle.bad(EMPTY).lerp(UIStyle.good(FULL), p)
