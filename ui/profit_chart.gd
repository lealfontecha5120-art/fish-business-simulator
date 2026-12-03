class_name ProfitChart
extends Control
## Gráfica de barras de la ganancia por día (verde si ganó, rojo si perdió), para el libro
## de cuentas. Se dibuja con figuras simples, sin texturas.

const COLOR_GAIN := Color(0.42, 0.85, 0.5)
const COLOR_LOSS := Color(0.95, 0.42, 0.38)
const COLOR_AXIS := Color(1, 1, 1, 0.35)
const LABEL_SIZE := UIStyle.SIZE_DETAIL

## Ganancia de cada día, del más viejo al más nuevo.
var values: Array[float] = []
## Texto bajo cada barra (por ejemplo, "D12").
var labels: Array[String] = []


func set_data(new_values: Array[float], new_labels: Array[String]) -> void:
	values = new_values
	labels = new_labels
	queue_redraw()


func _top() -> float:
	return float(LABEL_SIZE) + 6.0


func _bottom() -> float:
	return size.y - float(LABEL_SIZE) - 8.0


## La mayor ganancia y la mayor pérdida (en positivo) de los días mostrados.
func _extremes() -> Vector2:
	var max_gain := 0.0
	var max_loss := 0.0
	for v in values:
		max_gain = maxf(max_gain, v)
		max_loss = maxf(max_loss, -v)
	return Vector2(max_gain, max_loss)


## Altura de la línea del cero: abajo si todo es ganancia, arriba si todo es pérdida,
## en proporción si hay de las dos.
func zero_y() -> float:
	var e := _extremes()
	if e.x + e.y <= 0.0:
		return _bottom()
	return _top() + (_bottom() - _top()) * e.x / (e.x + e.y)


## Rectángulo de la barra `i` (en coordenadas de la gráfica). Lo usan _draw y las pruebas.
func bar_rect(i: int) -> Rect2:
	var e := _extremes()
	var span := _bottom() - _top()
	var slot := size.x / float(maxi(values.size(), 1))
	var width := maxf(slot * 0.62, 2.0)
	var x := slot * float(i) + (slot - width) * 0.5
	var h := absf(values[i]) / (e.x + e.y) * span if e.x + e.y > 0.0 else 0.0
	if values[i] >= 0.0:
		return Rect2(x, zero_y() - h, width, h)
	return Rect2(x, zero_y(), width, h)


func _draw() -> void:
	if values.is_empty():
		return
	var font := get_theme_default_font()
	var slot := size.x / float(values.size())
	for i in values.size():
		draw_rect(bar_rect(i), UIStyle.good(COLOR_GAIN) if values[i] >= 0.0 else UIStyle.bad(COLOR_LOSS))
		if i < labels.size():
			draw_string(font, Vector2(slot * i, size.y - 4.0), labels[i], HORIZONTAL_ALIGNMENT_CENTER, slot,
				LABEL_SIZE, Color(1, 1, 1, 0.8))
	draw_line(Vector2(0, zero_y()), Vector2(size.x, zero_y()), COLOR_AXIS, 2.0)
