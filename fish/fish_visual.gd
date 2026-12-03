class_name FishVisual
extends RefCounted
## Modelos de los 9 pescados, hechos en el proyecto (ningún pack trae mojarra, bocachico ni bagre).
## Cada especie tiene su silueta: alto del cuerpo, cabeza, cola, aletas, bigotes y dibujo
## (rayas de la caballa, manchas del salmón y del bacalao, puntos del bagre). El color de la
## piel es el de la especie (data/species, color de juego); el resto sale de la paleta.
## Todo va en una sola malla con el color en los vértices (una llamada de dibujo por pescado).
## El pescado entero se arma derecho (la cabeza mira a -X, el lomo a +Y, el centro del cuerpo en
## el origen); FishItem lo acuesta de lado, como en el hielo de una pesquería, para que desde
## arriba se vea la silueta. Las postas y los filetes se arman ya acostados (el corte hacia arriba).

## Ojo y vetas (de la paleta: cal blanca, azul noche, crema y teja).
const EYE_WHITE := Color(0.957, 0.937, 0.902)
const EYE_PUPIL := Color(0.071, 0.129, 0.184)
const FLESH_WHITE := Color(0.957, 0.937, 0.902)
const FLESH_LINE := Color(0.945, 0.867, 0.698)
const FLESH_SALMON := Color(0.933, 0.557, 0.525)
const BLOOD_LINE := Color(0.71, 0.329, 0.227)
const GUT_LINE := Color(0.6, 0.15, 0.15)
const BONE := Color(0.93, 0.9, 0.82)
## Grosor de las aletas (G5: con 6 a 8 mm parecían púas de papel; ahora tienen cuerpo y se pegan al cuerpo).
const FIN := 0.013
const FIN_THIN := 0.01
## Alto de las aletas de arriba respecto a antes (G5: más bajas, menos espinosas).
const DORSAL_SCALE := 0.8

## Forma de cada especie:
## - height / width: alto y grosor del cuerpo (fracción del largo);
## - head: "round", "steep" (frente alta, pargo) o "flat" (ancha y plana, bagre);
## - tail: "fork" (horquilla), "deep_fork", "fan" (abanico) o "square" (ancha, casi recta);
## - dorsal: "single", "double", "triple" o "spiny" (espinas);
## - barbels: bigotes (0, 1 en la barbilla del bacalao, 6 en el bagre);
## - pattern: "plain", "spots", "top_spots", "waves", "dark_top" o "dark_tail";
## - belly: cuánto más claro es el vientre (0 a 1); fins: color de las aletas ("skin", "dark" o "gold");
## - eye: tamaño del ojo (fracción del alto); flesh: color de la carne ("white" o "salmon").
const STYLES := {
	"mojarra": {"height": 0.42, "width": 0.13, "head": "round", "tail": "fan", "dorsal": "spiny", "barbels": 0,
		"pattern": "plain", "belly": 0.35, "fins": "skin", "eye": 0.2, "flesh": "white"},
	"bocachico": {"height": 0.3, "width": 0.12, "head": "round", "tail": "fork", "dorsal": "single", "barbels": 0,
		"pattern": "dark_tail", "belly": 0.5, "fins": "skin", "eye": 0.2, "flesh": "white", "round_mouth": true},
	"cachama": {"height": 0.56, "width": 0.15, "head": "round", "tail": "fork", "dorsal": "single", "barbels": 0,
		"pattern": "dark_top", "belly": 0.4, "fins": "dark", "eye": 0.15, "flesh": "white"},
	"bagre": {"height": 0.2, "width": 0.16, "head": "flat", "tail": "fork", "dorsal": "single", "barbels": 6,
		"pattern": "spots", "belly": 0.45, "fins": "skin", "eye": 0.14, "flesh": "white"},
	"corvina": {"height": 0.27, "width": 0.12, "head": "round", "tail": "fan", "dorsal": "double", "barbels": 0,
		"pattern": "plain", "belly": 0.45, "fins": "gold", "eye": 0.2, "flesh": "white"},
	"pargo": {"height": 0.36, "width": 0.13, "head": "steep", "tail": "fork", "dorsal": "spiny", "barbels": 0,
		"pattern": "plain", "belly": 0.4, "fins": "skin", "eye": 0.26, "flesh": "white"},
	"salmon": {"height": 0.25, "width": 0.13, "head": "round", "tail": "fork", "dorsal": "single", "barbels": 0,
		"pattern": "top_spots", "belly": 0.6, "fins": "skin", "eye": 0.17, "flesh": "salmon", "adipose": true,
		"skin_mix": [Color(0.74, 0.78, 0.82), 0.6]},
	"bacalao": {"height": 0.24, "width": 0.13, "head": "round", "tail": "square", "dorsal": "triple", "barbels": 1,
		"pattern": "spots", "belly": 0.64, "fins": "skin", "eye": 0.18, "flesh": "white", "lateral_line": true},
	"caballa": {"height": 0.22, "width": 0.12, "head": "round", "tail": "deep_fork", "dorsal": "double", "barbels": 0,
		"pattern": "waves", "belly": 0.65, "fins": "skin", "eye": 0.2, "flesh": "white", "finlets": true},
}
const DEFAULT_STYLE := {"height": 0.3, "width": 0.13, "head": "round", "tail": "fork", "dorsal": "single",
	"barbels": 0, "pattern": "plain", "belly": 0.4, "fins": "skin", "eye": 0.2, "flesh": "white"}


static func style_of(species_id: String) -> Dictionary:
	return STYLES.get(species_id, DEFAULT_STYLE)


## Pescado entero (con o sin escamas: la diferencia la pone el material) y, si está limpio,
## la marca del corte en el vientre.
static func build_whole(mb: MeshBuilder, species: FishSpecies, gutted: bool) -> void:
	var st := style_of(species.id)
	var l := species.length_m
	var h: float = l * float(st.height)
	var w: float = l * float(st.width)
	var skin := species.color
	# Piel plateada en el salmón (G5): con su color de juego entero parecía carne, no piel; la carne rosada
	# se ve en las postas y los filetes.
	if st.has("skin_mix"):
		skin = skin.lerp(st.skin_mix[0], float(st.skin_mix[1]))
	var belly := skin.lerp(Color(0.95, 0.94, 0.9), float(st.belly))
	var back := skin.darkened(0.22)
	var fins := _fin_color(st, skin)
	# Cuerpo: tronco, lomo más oscuro y vientre más claro (contrasombra, como los peces de verdad).
	mb.add_sphere(1.0, Vector3.ZERO, skin, Vector3(l * 0.4, h * 0.5, w * 0.5), 16, 8)
	mb.add_sphere(1.0, Vector3(l * 0.02, h * 0.16, 0), back, Vector3(l * 0.37, h * 0.36, w * 0.44), 14, 7)
	mb.add_sphere(1.0, Vector3(-l * 0.02, -h * 0.17, 0), belly, Vector3(l * 0.35, h * 0.34, w * 0.47), 14, 7)
	if st.pattern == "dark_top":
		mb.add_sphere(1.0, Vector3(l * 0.02, h * 0.24, 0), skin.darkened(0.45), Vector3(l * 0.33, h * 0.27, w * 0.4), 14, 7)
	# Pedúnculo de la cola (el tronco se afina antes de la cola).
	mb.add_sphere(1.0, Vector3(l * 0.33, 0, 0), skin, Vector3(l * 0.17, h * 0.2, w * 0.3), 10, 5)
	_head(mb, st, l, h, w, skin, belly)
	_tail(mb, st, l, h, fins)
	_dorsal(mb, st, l, h, fins)
	# Aleta anal, pectorales y pélvicas. Las de los lados van pegadas al cuerpo: con el pescado
	# acostado, las de arriba quedaban paradas como espinas.
	mb.add_prism(Vector3(l * 0.14, h * 0.2, FIN), Vector3(l * 0.18, -h * 0.47, 0), fins, Vector3(0, 0, PI), 0.25)
	var pectoral_z := skin_depth(-l * 0.2, -h * 0.1, l, h, w) + 0.002
	var pelvic_z := skin_depth(-l * 0.05, -h * 0.4, l, h, w) + 0.002
	for side in [-1.0, 1.0]:
		mb.add_prism(Vector3(l * 0.11, h * 0.2, FIN_THIN), Vector3(-l * 0.2, -h * 0.1, side * pectoral_z),
			fins, Vector3(side * 0.12, 0, PI * 0.5 + 0.4), 0.3)
		mb.add_prism(Vector3(l * 0.07, h * 0.16, FIN_THIN), Vector3(-l * 0.05, -h * 0.45, side * pelvic_z),
			fins, Vector3(side * 0.1, 0, PI * 0.55), 0.3)
	_pattern(mb, st, l, h, w, skin)
	_gills(mb, st, l, h, w, skin)
	_eyes(mb, st, l, h, w)
	if int(st.barbels) > 0:
		_barbels(mb, int(st.barbels), l, h, w, skin.darkened(0.3))
	if gutted:
		# Corte del vientre: una franja roja a lo largo de la panza (se ve desde arriba).
		mb.add_box(Vector3(l * 0.4, h * 0.05, w * 0.72), Vector3(-l * 0.05, -h * 0.42, 0), GUT_LINE)


static func _fin_color(st: Dictionary, skin: Color) -> Color:
	match st.fins:
		"dark":
			return skin.darkened(0.55)
		"gold":
			return skin.lerp(Color(0.91, 0.714, 0.353), 0.4)  # ocre de la paleta
	return skin.darkened(0.12)


static func _head(mb: MeshBuilder, st: Dictionary, l: float, h: float, w: float, skin: Color, belly: Color) -> void:
	match st.head:
		"steep":
			# Frente alta y hocico en punta (pargo).
			mb.add_sphere(1.0, Vector3(-l * 0.26, h * 0.08, 0), skin, Vector3(l * 0.17, h * 0.42, w * 0.46), 12, 6)
			mb.add_sphere(1.0, Vector3(-l * 0.37, -h * 0.1, 0), skin.lerp(belly, 0.35), Vector3(l * 0.08, h * 0.14, w * 0.3), 10, 5)
		"flat":
			# Cabeza ancha y aplanada (bagre).
			mb.add_sphere(1.0, Vector3(-l * 0.32, -h * 0.05, 0), skin, Vector3(l * 0.16, h * 0.42, w * 0.62), 12, 6)
		_:
			mb.add_sphere(1.0, Vector3(-l * 0.3, 0, 0), skin, Vector3(l * 0.14, h * 0.36, w * 0.44), 12, 6)
	if st.get("round_mouth", false):
		# Boca redonda de chupar (bocachico).
		mb.add_cylinder(h * 0.08, l * 0.03, Vector3(-l * 0.44, -h * 0.03, 0), skin.darkened(0.3), Vector3(0, 0, PI * 0.5))


static func _tail(mb: MeshBuilder, st: Dictionary, l: float, h: float, fins: Color) -> void:
	var x := l * 0.47
	if st.tail == "fan":
		# Abanico (mojarra, corvina): un disco aplanado.
		mb.add_sphere(1.0, Vector3(x, 0, 0), fins, Vector3(l * 0.1, h * 0.38, FIN * 0.5), 12, 6)
		return
	# Dos lóbulos en triángulo: horquilla, horquilla honda o casi recta (bacalao).
	var spread: float = {"fork": 0.48, "deep_fork": 0.62, "square": 0.2}.get(st.tail, 0.48)
	var tall: float = h * float({"fork": 0.52, "deep_fork": 0.62, "square": 0.4}.get(st.tail, 0.52))
	var size := Vector3(l * (0.17 if st.tail == "square" else 0.14), tall, FIN)
	for side in [-1.0, 1.0]:
		var rot := Vector3(0, 0, -PI * 0.5 + side * spread)
		var ltr := 0.0 if side > 0 else 1.0
		var center := Vector3(x, side * tall * 0.32, 0)
		mb.add_prism(size, center, fins, rot, ltr)
		if st.pattern == "dark_tail":
			# Puntas oscuras (bocachico): el mismo triángulo, más pequeño, en la punta del lóbulo.
			var basis := Basis.from_euler(rot)
			var apex := center + basis * Vector3((ltr - 0.5) * size.x, size.y * 0.5, 0)
			var tip := Vector3(size.x * 0.45, size.y * 0.45, FIN + 0.003)
			mb.add_prism(tip, apex - basis * Vector3((ltr - 0.5) * tip.x, tip.y * 0.5, 0), fins.darkened(0.55), rot, ltr)


static func _dorsal(mb: MeshBuilder, st: Dictionary, l: float, h: float, fins: Color) -> void:
	var top := h * 0.44
	h *= DORSAL_SCALE
	match st.dorsal:
		"spiny":
			# Aleta de espinas (mojarra, pargo): membrana baja y puntas en serrucho hacia atrás.
			var span := l * 0.44
			var x0 := -l * 0.21
			mb.add_box(Vector3(span, h * 0.1, FIN), Vector3(x0 + span * 0.5, top + h * 0.03, 0), fins)
			for i in 6:
				var sx := x0 + span * (float(i) + 0.5) / 6.0
				var tall := h * (0.3 if i < 4 else 0.24)
				mb.add_prism(Vector3(span / 6.0 * 1.35, tall, FIN), Vector3(sx, top + tall * 0.5 - h * 0.02, 0), fins,
					Vector3.ZERO, 0.85)
		"double":
			mb.add_prism(Vector3(l * 0.18, h * 0.32, FIN), Vector3(-l * 0.1, top + h * 0.13, 0), fins, Vector3.ZERO, 0.3)
			mb.add_prism(Vector3(l * 0.16, h * 0.22, FIN), Vector3(l * 0.12, top + h * 0.06, 0), fins, Vector3.ZERO, 0.3)
		"triple":
			for i in 3:
				mb.add_prism(Vector3(l * 0.12, h * 0.26, FIN), Vector3(-l * 0.14 + l * 0.14 * i, top + h * 0.09, 0),
					fins, Vector3.ZERO, 0.4)
		_:
			mb.add_prism(Vector3(l * 0.24, h * 0.36, FIN), Vector3(-l * 0.04, top + h * 0.14, 0), fins, Vector3.ZERO, 0.25)
	if st.get("adipose", false):
		# Aletita adiposa del salmón, entre la dorsal y la cola.
		mb.add_sphere(1.0, Vector3(l * 0.26, h * 0.42, 0), fins, Vector3(l * 0.03, h * 0.07, 0.006), 8, 4)
	if st.get("finlets", false):
		# Pínulas de la caballa, arriba y abajo antes de la cola.
		for i in 4:
			for side in [-1.0, 1.0]:
				mb.add_prism(Vector3(l * 0.025, h * 0.1, 0.005), Vector3(l * (0.24 + 0.04 * i), side * h * 0.27, 0), fins,
					Vector3(0, 0, 0.0 if side > 0 else PI))


static func _pattern(mb: MeshBuilder, st: Dictionary, l: float, h: float, w: float, skin: Color) -> void:
	var dark := skin.darkened(0.45)
	for side in [-1.0, 1.0]:
		match st.pattern:
			"spots":
				# Puntos oscuros en los costados (bagre rayado, bacalao).
				for i in 9:
					var sx := -l * 0.22 + l * 0.065 * i
					var sy := h * (0.18 if i % 2 == 0 else -0.02)
					_skin_spot(mb, Vector2(sx, sy), side, l, h, w, l * 0.018, dark)
			"top_spots":
				# Manchitas negras en el lomo (salmón).
				for i in 10:
					var sx := -l * 0.24 + l * 0.055 * i
					_skin_spot(mb, Vector2(sx, h * (0.26 + 0.06 * (i % 2))), side, l, h, w, l * 0.008, dark)
			"waves":
				# Rayas onduladas oscuras en el lomo (caballa), cada una en tres tramos sobre la piel.
				for i in 8:
					var sx := -l * 0.2 + l * 0.06 * i
					var pts: Array[Vector2] = [Vector2(sx, h * 0.36), Vector2(sx + l * 0.02, h * 0.25),
						Vector2(sx - l * 0.004, h * 0.14), Vector2(sx + l * 0.016, h * 0.04)]
					for k in 3:
						_skin_stroke(mb, pts[k], pts[k + 1], side, l, h, w, l * 0.012, dark)
		if st.get("lateral_line", false):
			# Línea lateral clara de la cabeza a la cola, en tramos que siguen la piel.
			for k in 8:
				var x0 := -l * 0.3 + l * 0.075 * k
				_skin_stroke(mb, Vector2(x0, h * 0.06), Vector2(x0 + l * 0.075, h * 0.06), side, l, h, w, h * 0.02,
					skin.lightened(0.45))


## Partes del cuerpo (elipsoides: centro x, y y radios x, y, z), las mismas de build_whole.
static func _body_parts(l: float, h: float, w: float) -> Array:
	return [
		[0.0, 0.0, l * 0.4, h * 0.5, w * 0.5],
		[l * 0.02, h * 0.16, l * 0.37, h * 0.36, w * 0.44],
		[-l * 0.02, -h * 0.17, l * 0.35, h * 0.34, w * 0.47],
		[l * 0.33, 0.0, l * 0.17, h * 0.2, w * 0.3],
	]


## Hondura de la piel en (x, y): cuánto sale el cuerpo hacia el lado (+Z) en ese punto (0 si el
## punto cae fuera del cuerpo). Sirve para pegar aletas, manchas y rayas a la piel.
static func skin_depth(x: float, y: float, l: float, h: float, w: float) -> float:
	return float(_skin_point(x, y, l, h, w)[0])


## [hondura, normal] de la piel en (x, y), del lado +Z.
static func _skin_point(x: float, y: float, l: float, h: float, w: float) -> Array:
	var best := 0.0
	var normal := Vector3(0, 0, 1)
	for part: Array in _body_parts(l, h, w):
		var dx: float = (x - float(part[0])) / float(part[2])
		var dy: float = (y - float(part[1])) / float(part[3])
		var t := 1.0 - dx * dx - dy * dy
		if t <= 0.0:
			continue
		var z: float = float(part[4]) * sqrt(t)
		if z > best:
			best = z
			normal = Vector3(dx / float(part[2]), dy / float(part[3]), z / (float(part[4]) * float(part[4]))).normalized()
	return [best, normal]


## Mancha redonda y plana pegada a la piel en (x, y), del lado `side`.
static func _skin_spot(mb: MeshBuilder, at: Vector2, side: float, l: float, h: float, w: float, radius: float,
		color: Color) -> void:
	var sp := _skin_point(at.x, at.y, l, h, w)
	var depth: float = sp[0]
	if depth <= 0.0:
		return
	var n: Vector3 = sp[1]
	n.z *= side
	var spot := SphereMesh.new()
	spot.radius = 1.0
	spot.height = 2.0
	spot.radial_segments = 6
	spot.rings = 3
	var basis := Basis(Quaternion(Vector3(0, 0, 1), n)) * Basis.from_scale(Vector3(radius, radius, 0.002))
	mb.add(spot, Transform3D(basis, Vector3(at.x, at.y, side * (depth + 0.0005))), color)


## Trazo recto y plano pegado a la piel, de `a` a `b` (x, y), del lado `side`.
static func _skin_stroke(mb: MeshBuilder, a: Vector2, b: Vector2, side: float, l: float, h: float, w: float,
		width: float, color: Color) -> void:
	var mid := (a + b) * 0.5
	var sp := _skin_point(mid.x, mid.y, l, h, w)
	var depth: float = sp[0]
	if depth <= 0.0:
		return
	var n: Vector3 = sp[1]
	n.z *= side
	var along := Vector3(b.x - a.x, b.y - a.y, side * (skin_depth(b.x, b.y, l, h, w) - skin_depth(a.x, a.y, l, h, w)))
	var y_axis := along.normalized()
	var z_axis := (n - y_axis * n.dot(y_axis)).normalized()
	var x_axis := y_axis.cross(z_axis)
	var box := BoxMesh.new()
	box.size = Vector3(width, along.length() + width * 0.5, 0.003)
	mb.add(box, Transform3D(Basis(x_axis, y_axis, z_axis), Vector3(mid.x, mid.y, side * (depth + 0.0005))), color)


## Agallas (G5): el borde del opérculo detrás de la cabeza, un arco más oscuro que la piel con una línea
## roja por dentro, y la boca (una línea oscura en la punta). Así se lee "pescado fresco" de cerca.
static func _gills(mb: MeshBuilder, st: Dictionary, l: float, h: float, w: float, skin: Color) -> void:
	var edge := skin.darkened(0.3)
	var red := Color(0.71, 0.23, 0.2)
	var x0 := -l * (0.2 if st.head != "flat" else 0.18)
	var arc: Array[Vector2] = [Vector2(x0 - l * 0.035, h * 0.24), Vector2(x0, h * 0.1), Vector2(x0 + l * 0.008, -h * 0.06),
		Vector2(x0 - l * 0.02, -h * 0.24)]
	for side in [-1.0, 1.0]:
		for k in 3:
			_skin_stroke(mb, arc[k], arc[k + 1], side, l, h, w, h * 0.035, edge)
			# La línea roja, un poco más adelante (hacia la cabeza).
			_skin_stroke(mb, arc[k] + Vector2(-l * 0.012, 0), arc[k + 1] + Vector2(-l * 0.012, 0), side, l, h, w,
				h * 0.016, red)
	# Boca: una línea oscura corta en la punta (no en el bocachico, que tiene boca redonda).
	if not st.get("round_mouth", false):
		var mouth_x := -l * (0.43 if st.head != "flat" else 0.46)
		var mouth_y := -h * (0.06 if st.head != "steep" else 0.12)
		mb.add_box(Vector3(l * 0.045, h * 0.025, w * 0.5), Vector3(mouth_x, mouth_y, 0), skin.darkened(0.55))


static func _eyes(mb: MeshBuilder, st: Dictionary, l: float, h: float, w: float) -> void:
	var r := h * float(st.eye) * 0.5
	var x := -l * (0.34 if st.head != "flat" else 0.37)
	var y := h * (0.12 if st.head != "flat" else 0.06)
	var side_z := w * (0.42 if st.head != "flat" else 0.6)
	for side in [-1.0, 1.0]:
		var eye := Vector3(x, y, side * side_z)
		mb.add_sphere(r, eye, EYE_WHITE, Vector3.ONE, 8, 4)
		mb.add_sphere(r * 0.55, eye + Vector3(-r * 0.15, 0, side * r * 0.62), EYE_PUPIL, Vector3.ONE, 6, 3)
		# Brillo del ojo (G5): un punto claro sobre la pupila, el ojo se ve fresco y mojado.
		mb.add_sphere(r * 0.16, eye + Vector3(-r * 0.3, r * 0.22, side * r * 0.98), EYE_WHITE.lightened(0.3), Vector3.ONE, 6, 3)


static func _barbels(mb: MeshBuilder, count: int, l: float, h: float, w: float, color: Color) -> void:
	if count == 1:
		# Un bigote en la barbilla (bacalao).
		mb.add_cylinder(0.003, l * 0.08, Vector3(-l * 0.42, -h * 0.32, 0), color, Vector3(0, 0, 0.5))
		return
	# Bagre: dos largos y cuatro cortos en la barbilla, caídos hacia atrás y pegados a la cabeza (G5: antes
	# salían hacia los lados y parecían patas de insecto). Más gruesos en la base.
	var snout := Vector3(-l * 0.46, -h * 0.05, 0)
	for side in [-1.0, 1.0]:
		var long_len := l * 0.22
		var dir := Vector3(0.9, -0.3, side * 0.28).normalized()
		mb.add_cone(0.0018, 0.0055, long_len, snout + dir * long_len * 0.5 + Vector3(0, 0, side * w * 0.32), color,
			_along(dir))
		for k in 2:
			var short_len := l * 0.08
			var d2 := Vector3(0.55, -0.8, side * (0.15 + 0.15 * k)).normalized()
			mb.add_cone(0.0015, 0.004, short_len, snout + Vector3(l * 0.03 * k, -h * 0.25, side * w * 0.15) + d2 * short_len * 0.5,
				color, _along(d2))


## Giro que pone el eje de un cilindro (Y) a lo largo de `dir`.
static func _along(dir: Vector3) -> Vector3:
	return Basis(Quaternion(Vector3.UP, dir.normalized())).get_euler()


## Grosor de una posta (2 a 3 cm, según el tamaño del pescado).
static func steak_thickness(species: FishSpecies) -> float:
	return clampf(species.length_m * 0.045, 0.02, 0.035)


## Medio grosor del pescado entero acostado de lado (de su centro a la superficie).
static func half_width(species: FishSpecies) -> float:
	return species.length_m * float(style_of(species.id).width) * 0.5


## Tres postas acostadas con la cara del corte hacia arriba: borde de piel, carne, espina en el
## centro, vetas en anillos y la carne oscura de los lados. El lomo mira a -Z.
static func build_steaks(mb: MeshBuilder, species: FishSpecies) -> void:
	var st := style_of(species.id)
	var l := species.length_m
	var h: float = l * float(st.height) * 0.9
	var w: float = l * float(st.width) * 1.05
	var t := steak_thickness(species)
	var salmon: bool = st.flesh == "salmon"
	var flesh := FLESH_SALMON if salmon else FLESH_WHITE
	var line := FLESH_WHITE if salmon else FLESH_LINE
	for i in 3:
		var c := Vector3((i - 1) * l * 0.22, 0, 0)
		var top := t * 0.5 + 0.002
		mb.add_cylinder(0.5, t, c, species.color, Vector3.ZERO, Vector3(w, 1.0, h))
		mb.add_cylinder(0.5, t + 0.004, c, flesh, Vector3.ZERO, Vector3(w * 0.86, 1.0, h * 0.9))
		# Espina en el centro, un poco hacia el lomo, con la cruz de la carne: la línea al lomo,
		# la de la panza y la que cruza de lado a lado.
		var spine := c + Vector3(0, top, -h * 0.08)
		for k in 2:
			var s := 0.36 + 0.3 * k
			_ring(mb, spine + Vector3(0, 0.0006, 0), Vector3(w * 0.86 * s, 1.0, h * 0.86 * s), line)
		mb.add_cylinder(0.5, 0.004, spine + Vector3(0, 0.001, 0), BONE, Vector3.ZERO, Vector3(w * 0.2, 1.0, w * 0.2))
		mb.add_box(Vector3(w * 0.05, 0.003, h * 0.36), spine + Vector3(0, 0.001, -h * 0.19), BONE)
		mb.add_box(Vector3(w * 0.035, 0.003, h * 0.4), spine + Vector3(0, 0.001, h * 0.22), line)
		mb.add_box(Vector3(w * 0.8, 0.003, h * 0.025), spine + Vector3(0, 0.001, 0), line)
		# Carne oscura pegada a la piel, a cada lado (la línea de sangre).
		for side in [-1.0, 1.0]:
			mb.add_box(Vector3(w * 0.09, 0.003, h * 0.09), spine + Vector3(side * w * 0.37, 0.0015, 0), BLOOD_LINE)


## Anillo fino y plano (vetas de una posta), en el plano XZ.
static func _ring(mb: MeshBuilder, pos: Vector3, scale: Vector3, color: Color) -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = 0.44
	torus.outer_radius = 0.5
	torus.rings = 20
	torus.ring_segments = 3
	mb.add(torus, Transform3D(Basis.from_scale(Vector3(scale.x, 0.05, scale.z)), pos), color)


## Dos filetes: carne arriba, piel abajo y vetas en chevrón (blancas en el salmón). Cada filete es
## una gota que se afina de la cabeza (-X) a la cola, con una franja de piel del color de la
## especie en el borde del lomo (antes eran óvalos iguales que parecían pan).
static func build_fillets(mb: MeshBuilder, species: FishSpecies) -> void:
	var st := style_of(species.id)
	var l := species.length_m
	var r := l * float(st.height) * 0.45
	var salmon: bool = st.flesh == "salmon"
	var flesh := FLESH_SALMON if salmon else FLESH_WHITE
	var line := FLESH_WHITE if salmon else FLESH_LINE
	for i in 2:
		var z := (i - 0.5) * r * 1.7
		# El lomo de cada filete mira hacia afuera.
		var back := -1.0 if i == 0 else 1.0
		mb.add_mesh(_fillet_mesh(l, r, flesh, species.color, back), Transform3D(Basis.IDENTITY, Vector3(0, 0, z)))
		# Vetas: más cortas hacia la cola, a ras de la carne.
		for k in 6:
			var t := 0.16 + 0.13 * k
			var hw := _fillet_width(t) * r * 0.8
			var x := lerpf(-l * 0.42, l * 0.42, t)
			var y := FILLET_BASE + FILLET_THICK * sqrt(1.0 - 0.24 * 0.24) * sqrt(hw / (r * 0.8)) - 0.0008
			for side in [-1.0, 1.0]:
				mb.add_box(Vector3(0.004, 0.003, hw * 0.65), Vector3(x, y, z + side * hw * 0.24), line,
					Vector3(0, -side * 0.45, 0))


## Altura del fondo del filete y grueso de la carne en el centro (2,4 cm).
const FILLET_BASE := -0.02
const FILLET_THICK := 0.024


## Malla de un filete: contorno de gota (punta redonda en la cabeza, se afina hacia la cola),
## carne abombada arriba y piel plana abajo. Del lado del lomo (`back`, +1 o -1) el borde de la
## carne muestra la piel.
static func _fillet_mesh(l: float, r: float, flesh: Color, skin: Color, back: float) -> ArrayMesh:
	var nx := 16
	var nz := 8
	var wide := r * 0.8
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for layer in 2:
		var top := layer == 0
		var base := layer * (nx + 1) * (nz + 1)
		for i in nx + 1:
			var t := float(i) / nx
			var hw := _fillet_width(t) * wide
			for j in nz + 1:
				var u := lerpf(-1.0, 1.0, float(j) / nz)
				var y := FILLET_BASE
				var color := skin
				if top:
					y += FILLET_THICK * sqrt(maxf(0.0, 1.0 - u * u)) * sqrt(hw / wide)
					color = skin if u * back > 0.75 else flesh
				st.set_color(color)
				st.add_vertex(Vector3(lerpf(-l * 0.42, l * 0.42, t), y, u * hw))
		for i in nx:
			for j in nz:
				var a := base + i * (nz + 1) + j
				var b := a + nz + 1
				if top:
					for index in [a, b, a + 1, a + 1, b, b + 1]:
						st.add_index(index)
				else:
					for index in [a, a + 1, b, a + 1, b + 1, b]:
						st.add_index(index)
	st.generate_normals()
	return st.commit()


## Ancho del filete (de 0 a 1) a lo largo, de la cabeza (t = 0) a la cola (t = 1): punta redonda
## en la cabeza y se afina hasta la cola.
static func _fillet_width(t: float) -> float:
	if t < 0.28:
		var d := (0.28 - t) / 0.28
		return sqrt(maxf(0.0, 1.0 - d * d))
	return lerpf(1.0, 0.16, (t - 0.28) / 0.72)
