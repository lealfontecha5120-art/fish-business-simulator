class_name BackdropKit
extends RefCounted
## Profundidad de las zonas (Paso 5, docs/ESTILO.md): los cerros de Bucaramanga en crestas
## continuas alrededor de la zona, siluetas bajas de ciudad al fondo de cada calle, y en Noruega
## montañas con nieve y el agua del fiordo hasta la otra orilla. Todo lo lejano va en una sola malla
## sin sombra con el material de bruma (art/materials/cerros.gdshader): no usa la luz ni la neblina
## de la escena, se aclara con la distancia hacia el color de la neblina y el ciclo del día lo tiñe
## (DayCycle.tint_backdrop). En Girón (Fase 27, P-44) el fondo de cada calle es un pueblo colonial: casas blancas
## con techo de teja a dos aguas, aleros, puertas y ventanas, árboles, una torre de iglesia y casitas subiendo por
## el primer cerro (antes eran cajas lisas). Como el material no usa la luz, el sol y la sombra van pintados en
## los colores (la cara del techo que mira a la calle más clara, los lados más oscuros). También las marcas del piso: pasos de cebra y tapas de alcantarilla
## del barrio, baldosas del pasillo de la plaza, el bordillo del empedrado de Girón y las losas del
## muelle de Noruega.

const SEED := 9
const HAZE_SHADER := preload("res://art/materials/cerros.gdshader")
## Capas de cerros, de la más cercana a la más lejana: color, mezcla hacia el siguiente color,
## distancia al centro de la zona (m) y altura máxima (m).
const HILL_LAYERS := [
	["follaje", "verde_colonial", 0.85, 150.0, 30.0],
	["follaje", "roca", 0.45, 215.0, 48.0],
	["roca", "azul_cielo", 0.25, 300.0, 72.0],
]

var counts := {"hills": 0, "silhouettes": 0, "marks": 0, "roofs": 0, "towers": 0, "trees": 0}
## Crestas del primer cerro a cada lado de la zona (desde, hasta, hacia atrás, cumbres): Girón pone casitas en
## sus laderas.
var _near_ridges: Array = []
var _rng := RandomNumberGenerator.new()


func build(site: Node3D, zone: String) -> void:
	_rng.seed = SEED + zone.hash()
	var far := MeshBuilder.new()
	var marks := MeshBuilder.new()
	if zone == "noruega":
		_fjord(far)
	else:
		_hills(far)
		if zone == "giron":
			_colonial_town(far)
		else:
			_city(far, zone)
	_floor_marks(marks, site, zone)
	var holder := Node3D.new()
	holder.name = "Backdrop"
	site.add_child(holder)
	if not far.is_empty():
		var mi := far.commit_to(holder, "Far")
		var mat := ShaderMaterial.new()
		mat.shader = HAZE_SHADER
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if zone == "giron":
			# Girón (Fase 27): menos bruma, para que el pueblo del fondo no quede lavado (los cerros siguen más claros
			# que la calle).
			mat.set_shader_parameter("haze_max", 0.5)
			mat.set_shader_parameter("base_haze", 0.05)
			# Fase 29 (P-87): y más cálida (crema): la azulada llevaba la teja al malva y las ventanas al gris lila.
			mat.set_shader_parameter("haze_tint", Color(1.07, 0.98, 0.88))
		if zone == "noruega":
			_far_water(site, holder)
		# El color de la bruma lo pone el ciclo del día (hora y clima de hoy).
		var cycle := site.get_node_or_null("DayCycle")
		if cycle and cycle.has_method("tint_backdrop"):
			cycle.tint_backdrop()
	if not marks.is_empty():
		var mm := marks.commit_to(holder, "FloorMarks")
		mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Cerros en capas a los cuatro lados de la zona: cada capa es una cresta continua (lomas, no picos
## sueltos), más lejos, más alta y más gris que la anterior.
func _hills(mb: MeshBuilder) -> void:
	for layer in HILL_LAYERS:
		var color := Palette.color(layer[0]).lerp(Palette.color(layer[1]), layer[2])
		var dist: float = layer[3] + _rng.randf_range(-8.0, 8.0)
		var height: float = layer[4]
		_ridge(mb, Vector3(-430, 0, -dist), Vector3(430, 0, -dist), Vector3.FORWARD, height, color)
		_ridge(mb, Vector3(-430, 0, dist), Vector3(430, 0, dist), Vector3.BACK, height, color)
		_ridge(mb, Vector3(dist, 0, -330), Vector3(dist, 0, 330), Vector3.RIGHT, height, color)
		_ridge(mb, Vector3(-dist, 0, -330), Vector3(-dist, 0, 330), Vector3.LEFT, height, color)


## Una cresta: la línea de arriba sube y baja suave (tres ondas de largo distinto) y la ladera se
## inclina hacia atrás (`back`), como las lomas que rodean Bucaramanga.
func _ridge(mb: MeshBuilder, from: Vector3, to: Vector3, back: Vector3, height: float, color: Color) -> void:
	var length := from.distance_to(to)
	var steps := maxi(2, int(length / 10.0))
	var phase := Vector3(_rng.randf() * TAU, _rng.randf() * TAU, _rng.randf() * TAU)
	var tops := PackedVector3Array()
	var bottoms := PackedVector3Array()
	for i in steps + 1:
		var t := float(i) / steps
		var foot := from.lerp(to, t)
		var s := t * length
		var h := height * (0.62 + 0.24 * sin(s * 0.012 + phase.x) + 0.1 * sin(s * 0.031 + phase.y) + 0.04 * sin(s * 0.083 + phase.z))
		bottoms.append(foot + Vector3(0, -2.0, 0))
		tops.append(foot + back * h * 1.4 + Vector3(0, h, 0))
	mb.add_strip(tops, bottoms, color, color)
	counts.hills += 1
	if is_equal_approx(height, HILL_LAYERS[0][4]):
		_near_ridges.append([from, to, back, tops])


## Siluetas de ciudad al fondo de cada calle (este y oeste): bloques bajos entre la calle y los
## cerros (más altos en Floridablanca, que tiene edificios).
func _city(mb: MeshBuilder, zone: String) -> void:
	var tall := zone == "floridablanca"
	for side: float in [-1.0, 1.0]:
		var z := -45.0
		while z < 45.0:
			var w := _rng.randf_range(6.0, 14.0)
			var h := _rng.randf_range(5.0, 11.0) * (2.0 if tall and _rng.randf() < 0.5 else 1.0)
			var x := side * _rng.randf_range(100.0, 125.0)
			var tone := Palette.color("acera").lerp(Palette.color("azul_cielo"), _rng.randf_range(0.2, 0.4))
			mb.add_box(Vector3(10.0, h, w), Vector3(x, h * 0.5 - 1.0, z + w * 0.5), tone)
			_windows(mb, x - side * 5.05, z, w, h, tone)
			counts.silhouettes += 1
			z += w + _rng.randf_range(0.5, 3.0)


## Girón (Fase 27): un pueblo colonial al fondo de cada extremo de la calle (este y oeste). Una fila de casas
## blancas de uno y dos pisos, otra detrás un poco más arriba, árboles entre ellas, la torre de una iglesia a cada
## lado y casitas sueltas en la ladera del primer cerro.
func _colonial_town(mb: MeshBuilder) -> void:
	var slope := Palette.color("follaje").lerp(Palette.color("tierra"), 0.45)
	for side: float in [-1.0, 1.0]:
		# La loma donde suben las casas de atrás (de la calle hasta el pie del primer cerro).
		_quad(mb, Vector3(side * 108.0, -1.0, -70.0), Vector3(side * 108.0, -1.0, 70.0), Vector3(side * 152.0, 15.0, 70.0),
			Vector3(side * 152.0, 15.0, -70.0), slope)
		for row in 2:
			var z := -48.0 + _rng.randf_range(0.0, 4.0)
			var x0 := side * (100.0 if row == 0 else 128.0)
			while z < 48.0:
				var w := _rng.randf_range(7.0, 13.0)
				var h := _rng.randf_range(4.5, 6.0) * (1.7 if _rng.randf() < 0.5 else 1.0)
				var depth := _rng.randf_range(8.0, 11.0)
				var x := x0 + side * _rng.randf_range(0.0, 6.0)
				# Las de atrás se sientan en la loma (más arriba cuanto más lejos).
				var base := 0.0 if row == 0 else (absf(x) - 108.0) / 44.0 * 16.0 - 1.5
				var at := Vector3(x, base - 1.0, z + w * 0.5)
				_colonial_house(mb, at, Vector3(depth, h, w), side, _rng.randf() < 0.35)
				z += w + _rng.randf_range(0.3, 1.5)
				# Un árbol de vez en cuando entre las casas.
				if _rng.randf() < 0.3:
					_tree(mb, Vector3(at.x - side * (depth * 0.5 + 1.5), base - 1.0, z - 0.5), _rng.randf_range(2.2, 3.2))
		# La torre de la iglesia cerca del eje de la calle (al oeste se ve en la toma de la tienda; al este, al fondo).
		_church_tower(mb, Vector3(side * 114.0, -1.0, (-18.0 if side > 0.0 else 26.0) + _rng.randf_range(-4.0, 4.0)), side)
	# Casitas en la ladera del primer cerro (este y oeste), con la misma forma y más pequeñas de lejos.
	for ridge: Array in _near_ridges:
		var back: Vector3 = ridge[2]
		if absf(back.x) < 0.5:
			continue
		var tops: PackedVector3Array = ridge[3]
		var from: Vector3 = ridge[0]
		for i in tops.size():
			var foot := Vector3(from.x, -2.0, tops[i].z)
			if absf(foot.z) > 120.0 or _rng.randf() < 0.45:
				continue
			var f := _rng.randf_range(0.08, 0.4)
			var at := foot.lerp(tops[i], f)
			_colonial_house(mb, at + Vector3(0, -0.5, 0), Vector3(7.0, 4.5, _rng.randf_range(6.0, 9.0)), signf(back.x),
				_rng.randf() < 0.4)


## Un árbol como los de la calle: tronco y copa de tres bolas en dos verdes (cálidos: la bruma los enfría).
func _tree(mb: MeshBuilder, foot: Vector3, r: float) -> void:
	mb.add_cylinder(r * 0.12, r * 1.4, foot + Vector3(0, r * 0.7, 0), Palette.color("madera_oscura"))
	var leaf := Palette.color("follaje").lerp(Palette.color("ocre"), 0.18)
	var light := Palette.color("follaje_claro").lerp(Palette.color("ocre"), 0.15)
	mb.add_sphere(r, foot + Vector3(0, r * 1.9, 0), leaf, Vector3(1.0, 0.85, 1.0), 8, 4)
	mb.add_sphere(r * 0.7, foot + Vector3(r * 0.6, r * 2.3, r * 0.3), light, Vector3(1.0, 0.85, 1.0), 8, 4)
	mb.add_sphere(r * 0.65, foot + Vector3(-r * 0.55, r * 2.2, -r * 0.35), light.darkened(0.08), Vector3(1.0, 0.85, 1.0), 8, 4)
	counts.trees += 1


## Una casa de Girón: paredes de cal (la fachada que mira a la calle más clara que los lados), techo de teja a dos
## aguas con alero, la sombra debajo del alero, la puerta y unas ventanas. `side` dice hacia dónde queda (la
## fachada mira hacia el centro de la zona). Con `gable`, el caballete va hacia la calle y se ve el hastial
## (la punta de la pared); si no, se ve el faldón del techo.
func _colonial_house(mb: MeshBuilder, at: Vector3, size: Vector3, side: float, gable: bool) -> void:
	var lit := Palette.color("cal_blanca").lerp(Palette.color("crema"), _rng.randf_range(0.0, 0.35))
	var shade := lit.darkened(0.2).lerp(Palette.color("azul_cielo"), 0.1)
	# Teja más naranja y viva que la de la calle: la bruma (azulada) y el tono la llevan hacia el malva (jurado, rondas
	# 1 y 2); así, de lejos, queda del naranja de la teja de la calle.
	var teja := Palette.color("teja").lerp(Palette.color("ocre"), _rng.randf_range(0.3, 0.45))
	teja = Color.from_hsv(teja.h, minf(teja.s * 1.5, 1.0), teja.v * 0.85)
	var face := at.x - side * size.x * 0.5
	var c := at + Vector3(0, size.y * 0.5, 0)
	mb.add_box(size, c, shade)
	# Fachada (más clara) y zócalo (de color, como las casas de la calle).
	mb.add_box(Vector3(0.12, size.y, size.z), Vector3(face - side * 0.06, c.y, c.z), lit)
	mb.add_box(Vector3(0.14, 0.9, size.z), Vector3(face - side * 0.07, at.y + 0.45 + 1.0, c.z),
		Palette.color("verde_colonial") if _rng.randf() < 0.6 else Palette.color("ocre"))
	var top := at.y + size.y
	var over := 0.6
	var rise := (size.z if gable else size.x) * 0.28
	var front := face - side * over
	var back := at.x + side * (size.x * 0.5 + over)
	var z0 := at.z - size.z * 0.5 - over
	var z1 := at.z + size.z * 0.5 + over
	if gable:
		# Caballete hacia la calle: el hastial (triángulo de pared) da a la calle y los faldones a los lados.
		var ridge_y := top + rise
		var apex_f := Vector3(face - side * 0.07, ridge_y - 0.1, at.z)
		mb.add_triangle(Vector3(face - side * 0.07, top, at.z - size.z * 0.5), Vector3(face - side * 0.07, top, at.z + size.z * 0.5),
			apex_f, lit, Vector3(-side, 0, 0))
		for e: float in [-1.0, 1.0]:
			var ez := z0 if e < 0.0 else z1
			var color := teja if e < 0.0 else teja.darkened(0.25)
			_quad(mb, Vector3(front, top - 0.15, ez), Vector3(back, top - 0.15, ez), Vector3(back, ridge_y, at.z),
				Vector3(front, ridge_y, at.z), color)
		# Borde del alero en la punta (la teja de canto).
		mb.add_beam(Vector3(front, top - 0.15, z0), Vector3(front, ridge_y, at.z), 0.3, teja.darkened(0.15))
		mb.add_beam(Vector3(front, ridge_y, at.z), Vector3(front, top - 0.15, z1), 0.3, teja.darkened(0.15))
		# Canecillos del alero: la sombra bajo el borde de la teja.
		mb.add_box(Vector3(0.14, 0.3, size.z), Vector3(face - side * 0.08, top - 0.15, c.z), lit.darkened(0.3))
	else:
		# Caballete a lo largo de la calle: se ve el faldón que mira a la calle (al sol) y el de atrás asoma.
		var ridge_y := top + rise
		var ridge_x := at.x
		_quad(mb, Vector3(front, top - 0.15, z0), Vector3(front, top - 0.15, z1), Vector3(ridge_x, ridge_y, z1),
			Vector3(ridge_x, ridge_y, z0), teja.lightened(0.08))
		_quad(mb, Vector3(back, top - 0.15, z0), Vector3(back, top - 0.15, z1), Vector3(ridge_x, ridge_y, z1),
			Vector3(ridge_x, ridge_y, z0), teja.darkened(0.3))
		for ez: float in [at.z - size.z * 0.5, at.z + size.z * 0.5]:
			mb.add_triangle(Vector3(face, top, ez), Vector3(at.x + side * size.x * 0.5, top, ez), Vector3(ridge_x, ridge_y - 0.1, ez),
				shade, Vector3(0, 0, signf(ez - at.z)))
		# El alero: el borde de madera de los canecillos (oscuro) que sale bajo la teja, y su sombra en la fachada.
		mb.add_box(Vector3(0.14, 0.45, size.z), Vector3(face - side * 0.08, top - 0.25, c.z), lit.darkened(0.3))
		mb.add_box(Vector3(over, 0.22, size.z + 2.0 * over), Vector3(face - side * over * 0.5, top - 0.2, c.z), Palette.color("madera_oscura"))
	counts.roofs += 1
	counts.silhouettes += 1
	# Puerta y ventanas de madera (marcadas: de noche se encienden las ventanas).
	var wood := Palette.color("madera_oscura")
	var x := face - side * 0.14
	var door_z := at.z + _rng.randf_range(-0.25, 0.25) * size.z
	mb.add_box(Vector3(0.1, 2.3, 1.4), Vector3(x, at.y + 1.15 + 1.0, door_z), wood)
	var floors := 2 if size.y > 7.0 else 1
	for f in floors:
		var y := at.y + 1.0 + (2.6 if floors == 1 else 1.9 + f * 3.3)
		for k in int(size.z / 3.2):
			var wz := at.z - size.z * 0.5 + 1.6 + k * 3.2
			if f == 0 and absf(wz - door_z) < 1.4:
				continue
			# Fase 29 (P-87): de lejos (unos 100 m, 8 px por metro) la ventana es más grande y más oscura, y el marco y
			# el balcón más gruesos: antes medían 1 o 2 px y la ventana salía como una mancha gris lila.
			var pane := wood.darkened(0.45)
			mb.add_box(Vector3(0.1, 1.6, 1.15), Vector3(x, y, wz), Color(pane.r, pane.g, pane.b, 0.5))
			# Marco de madera que sale de la pared (la reja volada de las ventanas de Girón), con su tejadito.
			var frame_wood := Palette.color("madera_clara").darkened(0.2)
			mb.add_box(Vector3(0.35, 1.8, 0.26), Vector3(x - side * 0.17, y, wz - 0.7), frame_wood)
			mb.add_box(Vector3(0.35, 1.8, 0.26), Vector3(x - side * 0.17, y, wz + 0.7), frame_wood)
			mb.add_box(Vector3(0.45, 0.26, 1.66), Vector3(x - side * 0.2, y - 0.9, wz), frame_wood)
			mb.add_box(Vector3(0.5, 0.22, 1.8), Vector3(x - side * 0.22, y + 0.95, wz), teja.darkened(0.1))
			# En el segundo piso, balcón de madera con baranda (como los de la calle).
			if f == 1 and k % 2 == 0:
				mb.add_box(Vector3(1.1, 0.3, 2.0), Vector3(x - side * 0.55, y - 0.9, wz), wood)
				mb.add_box(Vector3(0.2, 1.0, 2.0), Vector3(x - side * 1.05, y - 0.3, wz), wood.lightened(0.1))
				mb.add_box(Vector3(1.1, 0.2, 2.2), Vector3(x - side * 0.55, y + 1.15, wz), teja.darkened(0.1))


## Torre de iglesia de Girón: torre blanca con cornisas, el campanario con sus arcos oscuros, un techo de teja en
## punta y la cruz.
func _church_tower(mb: MeshBuilder, at: Vector3, side: float) -> void:
	var lit := Palette.color("cal_blanca")
	var shade := lit.darkened(0.18)
	var face := at.x - side * 2.2
	mb.add_box(Vector3(4.4, 15.0, 4.4), at + Vector3(0, 7.5, 0), shade)
	mb.add_box(Vector3(0.1, 15.0, 4.4), Vector3(face - side * 0.05, at.y + 7.5, at.z), lit)
	for y: float in [6.0, 11.0, 15.0]:
		mb.add_box(Vector3(4.9, 0.35, 4.9), at + Vector3(0, y, 0), Palette.color("crema"))
	for k in 2:
		mb.add_box(Vector3(0.12, 2.2, 1.0), Vector3(face - side * 0.12, at.y + 12.6, at.z - 0.9 + k * 1.8), Palette.color("azul_noche"))
	var teja := Palette.color("teja")
	mb.add_cone(0.0, 3.2, 3.6, at + Vector3(0, 17.0, 0), teja, Vector3(0, PI * 0.25, 0), Vector3(1.0, 1.0, 1.0))
	mb.add_box(Vector3(0.25, 1.6, 0.25), at + Vector3(0, 19.4, 0), Palette.color("hierro"))
	mb.add_box(Vector3(0.25, 0.25, 0.9), at + Vector3(0, 19.7, 0), Palette.color("hierro"))
	counts.towers += 1
	counts.silhouettes += 1


## Un cuadrilátero plano (dos triángulos) de a → b → c → d.
func _quad(mb: MeshBuilder, a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	var n := (b - a).cross(d - a)
	mb.add_triangle(a, b, c, color, n)
	mb.add_triangle(a, c, d, color, n)


## Ventanas de una silueta (G6), en la cara que mira a la calle (en `face_x`): una de cada tres, por pisos de
## 3 m. Van marcadas (alfa 0,5) para que el sombreador de los cerros las encienda de noche.
func _windows(mb: MeshBuilder, face_x: float, z0: float, width: float, height: float, tone: Color) -> void:
	var marked := Color(tone.r, tone.g, tone.b, 0.5)
	var floors := int((height - 2.0) / 3.0)
	var cols := int(width / 2.4)
	for f in floors:
		for c in cols:
			if _rng.randf() > 0.34:
				continue
			mb.add_box(Vector3(0.1, 1.1, 1.0), Vector3(face_x, 1.0 + f * 3.0, z0 + 1.2 + c * 2.4), marked)


## Noruega: montañas con nieve detrás de las casas, al final del muelle y en la otra orilla.
func _fjord(mb: MeshBuilder) -> void:
	var rock := Palette.color("roca")
	var snow := Palette.color("blanco_nordico")
	# Picos al final del muelle (este y oeste), para que se vean a lo largo de la zona.
	for side: float in [-1.0, 1.0]:
		var z := -200.0
		while z < 260.0:
			var w := _rng.randf_range(50.0, 100.0)
			var h := 70.0 * _rng.randf_range(0.6, 1.0)
			var c := Vector3(side * _rng.randf_range(170.0, 230.0), 0, z)
			mb.add_cone(0.0, w * 0.5, h, c + Vector3(0, h * 0.5 - 1.0, 0), rock)
			# La nieve es un poco más ancha y alta que la punta de roca (si coinciden, parpadean).
			mb.add_cone(0.0, w * 0.5 * 0.34, h * 0.32, c + Vector3(0, h * 0.85 - 1.0, 0), snow)
			counts.hills += 1
			z += w * 0.8
	for row in [[-120.0, 60.0], [-190.0, 95.0], [160.0, 55.0], [230.0, 85.0]]:
		var z: float = row[0]
		var height: float = row[1]
		var x := -400.0
		while x < 400.0:
			var w := _rng.randf_range(50.0, 110.0)
			var h := height * _rng.randf_range(0.6, 1.0)
			var c := Vector3(x + w * 0.5, 0, z + _rng.randf_range(-15.0, 15.0))
			mb.add_cone(0.0, w * 0.55, h, c + Vector3(0, h * 0.5 - 1.0, 0), rock, Vector3.ZERO, Vector3(1.0, 1.0, 0.6))
			# Gorro de nieve en la punta.
			mb.add_cone(0.0, w * 0.55 * 0.36, h * 0.34, c + Vector3(0, h - h * 0.16 - 1.0 + h * 0.01, 0), snow,
				Vector3.ZERO, Vector3(1.0, 1.0, 0.62))
			counts.hills += 1
			x += w * 0.75


## El agua del fiordo sigue hasta el pie de las montañas de la otra orilla, con el mismo material de
## olas que el agua cercana (si no, se veía una costura recta entre las dos); la neblina de la escena
## la aclara con la distancia.
func _far_water(site: Node3D, holder: Node3D) -> void:
	var water := site.get_node_or_null("Ground/Water") as GreyboxBlock
	if water == null:
		return
	var near_edge := water.position.z + water.size.z * 0.5 - 1.0
	var plane := PlaneMesh.new()
	plane.size = Vector2(840.0, 320.0 - near_edge)
	plane.subdivide_width = 120
	plane.subdivide_depth = 40
	var mi := MeshInstance3D.new()
	mi.name = "FarWater"
	mi.mesh = plane
	var waves := ArtMaterials.waves()
	mi.material_override = waves if waves else water.custom_material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(mi)
	mi.position = Vector3(0, water.position.y + water.size.y - 0.01, near_edge + plane.size.y * 0.5)


## Marcas del piso de cada zona.
func _floor_marks(mb: MeshBuilder, site: Node3D, zone: String) -> void:
	var ground := site.get_node_or_null("Ground")
	if ground == null:
		return
	var white := Palette.color("cal_blanca")
	var dark := Palette.color("asfalto").darkened(0.25)
	match zone:
		"barrio", "floridablanca":
			var road := ground.get_node_or_null("Road") as GreyboxBlock
			if road:
				var top := road.position.y + road.size.y + 0.006
				# Pasos de cebra solo en el barrio, en los huecos entre los trazos del eje (cada 8 m) y
				# lejos del camión y de las motos. En Floridablanca la línea amarilla es continua y no
				# hay andén al sur, así que no van.
				if zone == "barrio":
					for cx: float in [-24.0, 8.0]:
						for i in 8:
							var z := road.position.z - road.size.z * 0.5 + 0.5 + i * (road.size.z - 1.0) / 7.0
							mb.add_flat_rect(Vector3(cx, top, z), Vector2(2.6, 0.38), white)
						counts.marks += 1
				for cx: float in [-38.0, -16.0, 6.0, 38.0]:
					mb.add_cylinder(0.35, 0.01, Vector3(cx, top, road.position.z + road.size.z * 0.25), dark)
					counts.marks += 1
		"plaza":
			var aisle := ground.get_node_or_null("AisleTiles") as GreyboxBlock
			if aisle:
				var top := aisle.position.y + aisle.size.y + 0.003
				# Baldosas de 1 m en el pasillo: juntas planas, anchas y suaves (las finas parpadean de
				# lejos y las de caja salían oscuras según el ángulo).
				var line := aisle.color.darkened(0.1)
				var x0 := aisle.position.x - aisle.size.x * 0.5
				var z0 := aisle.position.z - aisle.size.z * 0.5
				for i in range(1, int(aisle.size.x)):
					mb.add_flat_rect(Vector3(x0 + i, top, aisle.position.z), Vector2(0.05, aisle.size.z), line)
				for k in range(1, int(aisle.size.z) + 1):
					mb.add_flat_rect(Vector3(aisle.position.x, top + 0.0005, z0 + k), Vector2(aisle.size.x, 0.05), line)
				counts.marks += 1
		"giron":
			# Las piedras del empedrado ya las pone el kit de Girón (D-148); aquí solo va el bordillo
			# de piedra clara entre el andén y la calle.
			var cobbles := ground.get_node_or_null("Cobbles") as GreyboxBlock
			if cobbles:
				var top := cobbles.position.y + cobbles.size.y + 0.004
				var z0 := cobbles.position.z - cobbles.size.z * 0.5
				mb.add_box(Vector3(cobbles.size.x, 0.06, 0.25), Vector3(cobbles.position.x, top + 0.02, z0), Palette.color("acera"))
				counts.marks += 1
		"noruega":
			var quay := ground.get_node_or_null("Quay") as GreyboxBlock
			if quay:
				var top := quay.position.y + quay.size.y + 0.004
				# Losas de 1,5 m: juntas anchas y suaves (las de 3 cm se deshacían a media distancia).
				var line := quay.color.darkened(0.08)
				var x0 := quay.position.x - quay.size.x * 0.5
				var n := int(quay.size.x / 1.5)
				for i in range(1, n):
					mb.add_flat_rect(Vector3(x0 + i * 1.5, top, quay.position.z), Vector2(0.08, quay.size.z), line)
				for k in range(1, 4):
					mb.add_flat_rect(Vector3(quay.position.x, top + 0.0005, quay.position.z - quay.size.z * 0.5 + k * quay.size.z / 4.0),
						Vector2(quay.size.x, 0.08), line)
				counts.marks += 1
