class_name StreetProps
extends RefCounted
## Objetos de la calle del barrio (docs/ESTILO.md 4, paso 2): postes de concreto con cables de
## luz, motos estacionadas (Kenney, CC0), materas con matas, cajas de fruta y árboles.
## Todo se une en mallas por trozos de 24 m. Los postes y los árboles chocan con el jugador.
## Nada se pone en el carril por donde caminan los clientes ni frente a la carretilla.

const CHUNK := 24.0
const MOTORBIKE := "res://assets/kenney/vehicle-motorcycle.res"

## Piezas agregadas (para las pruebas).
var counts := {"poles": 0, "cables": 0, "motorbikes": 0, "plants": 0, "crates": 0, "trees": 0}
var _builders := {}
## Los cables van aparte: no proyectan sombra (su sombra en la calle parecía una raya pintada).
var _cables := MeshBuilder.new()
## Copas de los árboles: con el material que se mece con el viento (Paso 6).
## Copas (se mecen con el viento), en trozos de CHUNK metros: lo que no se ve no se dibuja.
var _foliage := {}
## Flores que caen de los guayacanes (Paso 6).
var _petals: Array[Vector3] = []
var _collision: StaticBody3D
var _rng := RandomNumberGenerator.new()


## `layout` describe la calle: postes (x por lado), motos, árboles y zonas libres.
## Claves: "poles_south", "poles_north" (x), "curb_z" (z del borde de la acera, positivo),
## "bikes" ([x, z, giro]), "trees" ([x, z]), "keep_clear" (Rect2 en x/z donde no va nada).
func build(site: Node3D, layout: Dictionary) -> void:
	_rng.seed = 707
	_collision = StaticBody3D.new()
	_collision.name = "StreetPropsCollision"
	site.add_child(_collision)
	var curb: float = layout.get("curb_z", 4.3)
	var south: Array = layout.get("poles_south", [])
	var north: Array = layout.get("poles_north", [])
	var tops := {}
	for x: float in south:
		tops[Vector2(x, curb)] = _pole(Vector3(x, 0.15, curb), 1.0)
	for x: float in north:
		tops[Vector2(x, -curb)] = _pole(Vector3(x, 0.15, -curb), -1.0)
	# Cables a lo largo de cada acera, entre postes vecinos.
	for side_poles in [south, north]:
		var z := curb if side_poles == south else -curb
		var xs: Array = side_poles.duplicate()
		xs.sort()
		for i in xs.size() - 1:
			var a: Array = tops[Vector2(xs[i], z)]
			var b: Array = tops[Vector2(xs[i + 1], z)]
			for k in a.size():
				_cable(a[k], b[k], 0.35 + 0.08 * k)
	# Algunos cables cruzan la calle (de un poste al poste más cercano del otro lado).
	for x: float in south:
		if _rng.randf() < 0.6 and not north.is_empty():
			var nx: float = north[0]
			for cand: float in north:
				if absf(cand - x) < absf(nx - x):
					nx = cand
			_cable(tops[Vector2(x, curb)][0], tops[Vector2(nx, -curb)][0], 0.8)
	for bike: Array in layout.get("bikes", []):
		_motorbike(Vector3(bike[0], 0.0, bike[1]), float(bike[2]))
	for t: Array in layout.get("trees", []):
		_tree(Vector3(t[0], 0.15, t[1]))
	for p: Array in layout.get("plants", []):
		_plant(Vector3(p[0], 0.15, p[1]), int(p[2]) if p.size() > 2 else 0)
	for c: Array in layout.get("crates", []):
		_crates(Vector3(c[0], 0.15, c[1]), float(c[2]) if c.size() > 2 else 0.0)
	var holder := Node3D.new()
	holder.name = "StreetProps"
	site.add_child(holder)
	for key: Vector2i in _builders:
		var mi := (_builders[key] as MeshBuilder).commit_to(holder, "Props_%d_%d" % [key.x, key.y])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if not _cables.is_empty():
		_cables.commit_to(holder, "Cables").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for key: Vector2i in _foliage:
		(_foliage[key] as MeshBuilder).commit_to(holder, "Foliage_%d_%d" % [key.x, key.y], ArtMaterials.foliage()).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for i in _petals.size():
		var petals := AmbientFx.petals(_petals[i], 1.1)
		petals.name = "Petals%d" % i
		holder.add_child(petals)


func _mb(at: Vector3) -> MeshBuilder:
	var key := Vector2i(floori(at.x / CHUNK), floori(at.z / CHUNK))
	if not _builders.has(key):
		_builders[key] = MeshBuilder.new()
	return _builders[key]


func _solid(size: Vector3, pos: Vector3) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = pos
	_collision.add_child(shape)


## Poste de concreto de 8 m con cruceta y aisladores. Devuelve los puntos de amarre de los cables.
func _pole(base: Vector3, facing: float) -> Array:
	counts.poles += 1
	var mb := _mb(base)
	var concrete := Palette.color("acera")
	var pole := CylinderMesh.new()
	pole.top_radius = 0.09
	pole.bottom_radius = 0.14
	pole.height = 8.0
	pole.radial_segments = 8
	mb.add(pole, Transform3D(Basis.IDENTITY, base + Vector3(0, 4.0, 0)), concrete)
	_solid(Vector3(0.28, 3.0, 0.28), base + Vector3(0, 1.5, 0))
	# Cruceta a lo largo de la calle, con tres aisladores.
	mb.add_box(Vector3(1.6, 0.1, 0.1), base + Vector3(0, 7.5, 0), concrete.darkened(0.1))
	var points := []
	for i in 3:
		var p := base + Vector3(-0.65 + 0.65 * i, 7.62, 0)
		# Aisladores de porcelana (el turquesa de la interfaz se guarda para lo que se puede usar).
		mb.add_cylinder(0.035, 0.14, p, Palette.color("blanco_hueso"), Vector3.ZERO, Vector3.ONE, ArtMaterials.Kind.VARNISH)
		points.append(p + Vector3(0, 0.07, 0))
	# Transformador en algunos postes.
	if _rng.randf() < 0.35:
		mb.add_cylinder(0.25, 0.7, base + Vector3(0, 6.6, -0.32 * facing), Palette.color("zinc"), Vector3.ZERO, Vector3.ONE,
			ArtMaterials.Kind.STEEL)
	# Número del poste y franja pintada (como los postes de la ciudad).
	mb.add_box(Vector3(0.3, 0.3, 0.02), base + Vector3(0, 2.2, 0.14 * -facing), Palette.color("ocre"))
	return points


## Cable que cuelga entre dos puntos (catenaria aproximada en 6 tramos).
func _cable(a: Vector3, b: Vector3, sag: float) -> void:
	counts.cables += 1
	var mb := _cables
	var color := Palette.color("hierro")
	var segments := 6
	var prev := a
	for i in range(1, segments + 1):
		var t := float(i) / segments
		var p := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		var d := p - prev
		var box := BoxMesh.new()
		box.size = Vector3(0.018, 0.018, d.length())
		var basis := Basis.looking_at(d.normalized(), Vector3.UP if absf(d.normalized().y) < 0.99 else Vector3.RIGHT)
		mb.add(box, Transform3D(basis, (prev + p) * 0.5), color)
		prev = p


## Moto estacionada (modelo de Kenney convertido a la paleta).
func _motorbike(pos: Vector3, yaw: float) -> void:
	var mesh := load(MOTORBIKE) as ArrayMesh
	if mesh == null:
		return
	counts.motorbikes += 1
	var mb := _mb(pos)
	var aabb := mesh.get_aabb()
	var xform := Transform3D(Basis(Vector3.UP, yaw), pos) * Transform3D(Basis.IDENTITY, Vector3(0, -aabb.position.y, 0))
	mb.add_mesh(mesh, xform)
	# Choque de la moto (caja del tamaño del modelo).
	var size := aabb.size
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.transform = Transform3D(Basis(Vector3.UP, yaw), pos + Vector3(0, size.y * 0.5, 0))
	_collision.add_child(shape)


## Matera de barro con mata (redonda o alargada, como las de las puertas del barrio).
func _plant(pos: Vector3, kind: int) -> void:
	counts.plants += 1
	var mb := _mb(pos)
	var pot := Palette.color("terracota")
	mb.add_cylinder(0.2, 0.36, pos + Vector3(0, 0.18, 0), pot, Vector3.ZERO, Vector3(1, 1, 1))
	mb.add_cylinder(0.23, 0.06, pos + Vector3(0, 0.36, 0), pot.darkened(0.1))
	var leaf := Palette.color("follaje")
	var light := Palette.color("follaje_claro")
	if kind % 2 == 0:
		mb.add_sphere(0.32, pos + Vector3(0, 0.66, 0), leaf, Vector3(1, 0.85, 1), 10, 6)
		mb.add_sphere(0.2, pos + Vector3(0.12, 0.86, 0.06), light, Vector3.ONE, 8, 4)
	else:
		# Mata de hojas largas (lengua de suegra): varias hojas verticales.
		for i in 6:
			var ang := TAU * i / 6.0
			mb.add_box(Vector3(0.07, 0.62, 0.02), pos + Vector3(cos(ang) * 0.07, 0.68, sin(ang) * 0.07), leaf if i % 2 == 0 else light,
				Vector3(0.18 * sin(ang), ang, 0.18 * cos(ang)))


## Pila de cajas de fruta de madera.
func _crates(pos: Vector3, yaw: float) -> void:
	counts.crates += 1
	var mb := _mb(pos)
	var wood := Palette.color("madera_clara")
	var basis := Basis(Vector3.UP, yaw)
	var fruits := [Palette.color("coral"), Palette.color("follaje_claro"), Palette.color("teja"), Palette.color("ocre")]
	for i in 3:
		# Dos cajas abajo y una encima, apoyada sobre las dos (la fruta gira con su caja).
		var p := pos + basis * Vector3(0.25, 0.14 + 0.27 * (i / 2), -0.2 + 0.42 * (i % 2) if i < 2 else 0.01)
		mb.add_box(Vector3(0.5, 0.26, 0.38), p, wood, basis.get_euler())
		mb.add_box(Vector3(0.46, 0.06, 0.34), p + Vector3(0, 0.12, 0), fruits[i % fruits.size()], basis.get_euler())
	_solid(Vector3(0.6, 0.6, 0.9), pos + Vector3(0, 0.3, 0))


## Árbol de la calle (guayacán amarillo) en su alcorque: tronco con tres ramas abiertas y una copa
## ancha y plana de muchas esferas pequeñas de flor (con pocas grandes parecía un racimo de panes).
## La copa es más larga a lo largo de la calle que hacia las casas (no toca los balcones).
func _tree(pos: Vector3) -> void:
	counts.trees += 1
	var mb := _mb(pos)
	var wood := Palette.color("madera_oscura")
	mb.add_box(Vector3(1.0, 0.12, 1.0), pos + Vector3(0, 0.02, 0), Palette.color("tierra"))
	mb.add_cylinder(0.12, 2.5, pos + Vector3(0, 1.25, 0), wood)
	for i in 3:
		var ang := TAU * (i + 0.2) / 3.0
		var dir := Vector3(cos(ang) * 0.75, 1.0, sin(ang) * 0.45).normalized()
		var from := pos + Vector3(0, 2.35, 0)
		mb.add_cylinder(0.06, 1.0, from + dir * 0.5, wood, Basis(Quaternion(Vector3.UP, dir)).get_euler())
	var rng := RandomNumberGenerator.new()
	rng.seed = int(absf(pos.x) * 31.0 + absf(pos.z) * 17.0) + 5
	var bloom := Palette.color("ocre")
	var leaf := Palette.color("follaje")
	# Hojas por dentro (tapadas) y alrededor muchas esferas pequeñas de flor en una cúpula baja y
	# ancha, también por debajo del borde (el guayacán florecido casi no tiene hojas).
	_foliage_mb(pos).add_sphere(1.0, pos + Vector3(0, 3.45, 0), leaf, Vector3(0.75, 0.18, 0.5), 10, 4)
	var shades: Array[Color] = [bloom.lightened(0.1), bloom, bloom.darkened(0.08), bloom.lightened(0.03)]
	# G6 (n.º 15 de G0: parecía un racimo de crispetas): menos racimos de flor y más grandes, aplanados, con
	# huecos entre ellos y unas flores sueltas alrededor.
	for i in 30:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf())
		var at := Vector3(cos(a) * r * 1.45, 3.25 + (1.0 - r * r) * 0.42 + rng.randf_range(-0.08, 0.08), sin(a) * r * 1.0)
		var shade := shades[i % 4]
		if i % 7 == 3:
			shade = leaf.lightened(0.1)
		var size := rng.randf_range(0.2, 0.3)
		_foliage_mb(pos).add_sphere(size, pos + at, shade, Vector3(1.0, 0.7, 1.0), 6, 3)
		_foliage_mb(pos).add_sphere(size * 0.8, pos + at - Vector3(0, size * 0.25, 0), shade.darkened(0.18), Vector3(1.0, 0.5, 1.0), 6, 2)
	for i in 14:
		var a := rng.randf() * TAU
		var at := Vector3(cos(a) * rng.randf_range(1.5, 1.8), rng.randf_range(2.9, 3.5), sin(a) * rng.randf_range(1.05, 1.3))
		_foliage_mb(pos).add_sphere(0.07, pos + at, shades[i % 4], Vector3.ONE, 5, 2)
	_petals.append(pos + Vector3(0, 2.9, 0))
	_solid(Vector3(0.3, 2.4, 0.3), pos + Vector3(0, 1.2, 0))


func _foliage_mb(at: Vector3) -> MeshBuilder:
	var key := Vector2i(floori(at.x / CHUNK), floori(at.z / CHUNK))
	if not _foliage.has(key):
		_foliage[key] = MeshBuilder.new()
	return _foliage[key]
