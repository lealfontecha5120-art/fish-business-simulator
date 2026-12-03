class_name MachineGauge
extends Control
## El minijuego de la máquina de cada línea (Fase 13): mientras se mira la máquina con una bandeja adentro, una
## aguja va y viene sobre una barra; pulsar cuando está en la zona verde termina la bandeja al momento y le suma
## +10 % a la caja. Fallar no quita nada (D-270). Es como el de las reparaciones, pero de un solo acierto y sin
## pausar el juego.

const BAR_SIZE := Vector2(380, 26)
## Ancho de la zona verde (fracción de la barra) y vueltas por segundo de la aguja.
const ZONE_WIDTH := 0.22
const SPEED := 0.85
## Margen a cada lado de la zona (media aguja), como en el minijuego de las reparaciones.
const GRACE := 4.0 / 380.0

var needle := 0.0
var _direction := 1.0
var _bar: ColorRect
var _zone: ColorRect
var _needle: ColorRect
var _check: Label


func _ready() -> void:
	# Abajo al centro, encima de la indicación de qué hacer.
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = -BAR_SIZE.x * 0.5
	offset_right = BAR_SIZE.x * 0.5
	offset_top = -300.0
	offset_bottom = -300.0 + BAR_SIZE.y + 12.0
	mouse_filter = MOUSE_FILTER_IGNORE
	_bar = ColorRect.new()
	_bar.color = Color(0.07, 0.13, 0.19, 0.85)
	_bar.size = BAR_SIZE
	_bar.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_bar)
	_zone = ColorRect.new()
	_zone.color = UIStyle.good(Color(0.3, 0.8, 0.4, 0.9))
	_zone.size = Vector2(BAR_SIZE.x * ZONE_WIDTH, BAR_SIZE.y)
	_zone.position = Vector2(BAR_SIZE.x * (0.5 - ZONE_WIDTH * 0.5), 0)
	_zone.mouse_filter = MOUSE_FILTER_IGNORE
	_bar.add_child(_zone)
	# Una marca en la zona además del color (daltonismo): el visto bueno.
	_check = Label.new()
	_check.text = "✓"
	_check.add_theme_font_size_override("font_size", 20)
	_check.position = _zone.position + Vector2(_zone.size.x * 0.5 - 7, -1)
	_check.mouse_filter = MOUSE_FILTER_IGNORE
	_bar.add_child(_check)
	_needle = ColorRect.new()
	_needle.color = Color(0.98, 0.97, 0.94)
	_needle.size = Vector2(8, BAR_SIZE.y + 12)
	_needle.mouse_filter = MOUSE_FILTER_IGNORE
	_bar.add_child(_needle)
	visible = false


func set_active(active: bool) -> void:
	if active and not visible:
		needle = 0.0
		_direction = 1.0
	visible = active


func in_zone() -> bool:
	return visible and absf(needle - 0.5) <= ZONE_WIDTH * 0.5 + GRACE


func _process(delta: float) -> void:
	if not visible:
		return
	needle += _direction * SPEED * delta * 2.0
	if needle >= 1.0:
		needle = 1.0
		_direction = -1.0
	elif needle <= 0.0:
		needle = 0.0
		_direction = 1.0
	_needle.position = Vector2(needle * BAR_SIZE.x - 4.0, -6.0)
