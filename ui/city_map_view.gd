class_name CityMapView
extends Control
## Dibujo del mapa de la ciudad (estilo Los Sims 4): barrios, río, calles y zonas bloqueadas.
## Los lotes son botones que agrega CityMapMenu encima del dibujo.

## El lote elegido (lo pone CityMapMenu): se marca con un anillo, no con otro color.
var selected_rect := Rect2()

## [clave del nombre, rectángulo relativo (0..1), color, zona (id de data/zones)]
## Una zona sin permiso se dibuja gris y dice qué necesita.
const AREAS := [
	["MAP_AREA_ESPERANZA", Rect2(0.06, 0.22, 0.34, 0.36), Color(0.98, 0.84, 0.55), "barrio"],
	["MAP_AREA_PLAZA", Rect2(0.47, 0.28, 0.3, 0.34), Color(0.92, 0.62, 0.48), "plaza"],
	["MAP_AREA_GIRON", Rect2(0.08, 0.7, 0.3, 0.24), Color(0.95, 0.9, 0.78), "giron"],
	["MAP_AREA_FLORIDA", Rect2(0.55, 0.72, 0.36, 0.22), Color(0.75, 0.82, 0.9), "floridablanca"],
	["MAP_AREA_NORWAY", Rect2(0.7, 0.02, 0.28, 0.14), Color(0.7, 0.8, 0.95), "noruega"],
]


static func is_area_locked(area: Array) -> bool:
	return not GameState.is_zone_unlocked(area[3])


func _draw() -> void:
	var s := size
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.55, 0.72, 0.48))
	# Río
	var river := PackedVector2Array()
	for i in 21:
		var t := i / 20.0
		river.append(Vector2(t * s.x, s.y * (0.64 + 0.04 * sin(t * TAU * 1.3))))
	draw_polyline(river, Color(0.35, 0.6, 0.85), 18.0, true)
	# Calles principales
	var street := Color(0.85, 0.85, 0.82)
	draw_line(Vector2(0, s.y * 0.18), Vector2(s.x, s.y * 0.18), street, 10.0)
	draw_line(Vector2(s.x * 0.43, 0), Vector2(s.x * 0.43, s.y), street, 10.0)
	draw_line(Vector2(0, s.y * 0.46), Vector2(s.x * 0.8, s.y * 0.46), street, 6.0)
	var font := get_theme_default_font()
	for area in AREAS:
		var rect: Rect2 = area[1]
		var r := Rect2(rect.position * s, rect.size * s)
		var locked := is_area_locked(area)
		var color: Color = area[2]
		draw_rect(r, color.lerp(Color(0.62, 0.62, 0.62), 0.7) if locked else color)
		draw_rect(r, Color(0.3, 0.25, 0.2), false, 2.0)
		var label := tr(area[0])
		var zone := GameState.get_zone(area[3])
		if locked and zone and zone.id == area[3]:
			label += "\n" + tr("MAP_UNLOCK_INFO") % [zone.unlock_reputation, GameState.format_money(zone.unlock_cost)]
		draw_multiline_string(font, r.position + Vector2(10, 28), label, HORIZONTAL_ALIGNMENT_LEFT,
			r.size.x - 20, 20, -1, Color(0.15, 0.12, 0.1))
	# Anillo del lote elegido: oscuro por fuera y blanco por dentro, para que se vea sobre cualquier barrio y
	# con cualquier color del lote (el botón va encima y lo deja alrededor).
	if selected_rect.has_area():
		var ring := selected_rect.grow(8.0)
		draw_rect(ring, Color(0.1, 0.08, 0.06), false, 6.0)
		draw_rect(ring.grow(-2.0), Color.WHITE, false, 3.0)
