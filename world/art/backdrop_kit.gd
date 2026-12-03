class_name BackdropKit
extends RefCounted
## Profundidad de las zonas (Paso 5, docs/ESTILO.md): los cerros de Bucaramanga en crestas
## continuas alrededor de la zona, siluetas bajas de ciudad al fondo de cada calle, y en Noruega
## montañas con nieve y el agua del fiordo hasta la otra orilla. Todo lo lejano va en una sola malla
## sin sombra con el material de bruma (art/materials/cerros.gdshader): no usa la luz ni la neblina
## de la escena, se aclara con la distancia hacia el color de la neblina y el ciclo del día lo tiñe
## (DayCycle.tint_backdrop). También las marcas del piso: pasos de cebra y tapas de alcantarilla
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

var counts := {"hills": 0, "silhouettes": 0, "marks": 0}
var _rng := RandomNumberGenerator.new()


func build(site: Node3D, zone: String) -> void:
	_rng.seed = SEED + zone.hash()
	var far := MeshBuilder.new()
	var marks := MeshBuilder.new()
	if zone == "noruega":
		_fjord(far)
	else:
		_hills(far)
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
