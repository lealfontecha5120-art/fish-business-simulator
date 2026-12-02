class_name GironKit
extends RefCounted
## Kit de Girón (centro histórico, Paso 3, docs/ESTILO.md): casas blancas de cal con techos de teja
## de barro (tejas de media caña en filas) y aleros con canecillos de madera, ventanas de madera con
## barrotes torneados, balcones con baranda, portones de madera con tableros, y la iglesia con su
## campanario, arcos y cruz. Reconoce cada pieza de la escena por su forma y su color (techos,
## ventanas, balcones, portones) y cambia su dibujo: el choque de cada bloque se queda igual.
## Se une en mallas por trozos de 24 m: techos, aleros y balcones proyectan sombra; lo demás no.

const CHUNK := 24.0
## Mitad de la calle empedrada: las casas con z menor miran hacia +Z.
const STREET_Z := 9.5

var counts := {"roofs": 0, "windows": 0, "balconies": 0, "doors": 0, "towers": 0}
var _cast := {}
var _flat := {}
var _rng := RandomNumberGenerator.new()
var _big: Array[GreyboxBlock] = []


func decorate(site: Node3D) -> void:
	_rng.seed = 1631
	var buildings := site.get_node_or_null("Buildings")
	if buildings == null:
		return
	var wood := Palette.color("madera_oscura")
	var teja := Palette.color("teja")
	# Bloques grandes (casas, iglesia): una puerta que queda dentro de otro no se dibuja (el portón
	# de la iglesia, tapado por las casas, asomaba por una rendija de 20 cm).
	_big.clear()
	for child in buildings.get_children():
		var big := child as GreyboxBlock
		if big and big.size.y >= 4.0 and big.size.x >= 4.0 and big.size.z >= 3.0:
			_big.append(big)
	for child in buildings.get_children():
		var b := child as GreyboxBlock
		if b == null:
			continue
		var s := b.size
		var is_wood := _same(b.color, wood)
		var is_teja := _same(b.color, teja)
		if is_teja and is_equal_approx(s.y, 0.35):
			_roof(b)
		elif is_teja and s.x < 3.0 and s.y > 1.0:
			_tower_top(b)
		elif is_wood and _near(s, Vector3(1, 1.3, 0.08)):
			_window(b)
		elif is_wood and _near(s, Vector3(1.6, 0.12, 0.9)):
			_balcony(b)
		elif is_wood and s.y >= 2.0 and s.z <= 0.12:
			_door(b)
		elif s.y > 9.0 and s.x < 3.0:
			_tower(b)
	# Remate de la fachada de la iglesia entre los campanarios (como en las iglesias coloniales), con
	# el nombre en una placa pintada: antes el nombre flotaba encima del techo, las torres lo
	# cortaban y, más abajo, lo tapaban los techos de las casas.
	var church_sign := site.get_node_or_null("Decor/ZoneSign") as Label3D
	if church_sign:
		var at := church_sign.position
		var host: GreyboxBlock = null
		for big in _big:
			var front := big.position.z + big.size.z * 0.5
			if absf(front - at.z) < 0.3 and absf(big.position.x - at.x) < big.size.x * 0.5:
				host = big
		var top := host.position.y + host.size.y if host else at.y - 0.75
		var face := host.position.z + host.size.z * 0.5 if host else at.z - 0.06
		var wall := _mb(at, true)
		var white := Palette.color("cal_blanca")
		wall.add_box(Vector3(3.6, 1.6, 0.35), Vector3(at.x, top + 0.8, face - 0.175), white)
		var pediment := PrismMesh.new()
		pediment.size = Vector3(3.9, 0.6, 0.35)
		wall.add(pediment, Transform3D(Basis.IDENTITY, Vector3(at.x, top + 1.9, face - 0.175)), white)
		wall.add_box(Vector3(3.9, 0.1, 0.42), Vector3(at.x, top + 1.62, face - 0.17), Palette.color("ocre"))
		var plaque := _mb(at, false)
		plaque.add_box(Vector3(3.3, 1.05, 0.03), at + Vector3(0, 0, -0.035), Palette.color("crema"))
		for dy: float in [-0.55, 0.55]:
			plaque.add_box(Vector3(3.4, 0.07, 0.05), at + Vector3(0, dy, -0.03), Palette.color("ocre"))
	var holder := Node3D.new()
	holder.name = "GironKit"
	site.add_child(holder)
	var ground := site.get_node_or_null("Ground")
	if ground and ground.get_node_or_null("Cobbles"):
		_cobbles(ground.get_node("Cobbles") as GreyboxBlock, holder)
	for key: Vector2i in _cast:
		var mi := (_cast[key] as MeshBuilder).commit_to(holder, "Roofs_%d_%d" % [key.x, key.y])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for key: Vector2i in _flat:
		var mi := (_flat[key] as MeshBuilder).commit_to(holder, "Details_%d_%d" % [key.x, key.y])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## ¿El bloque `b` queda dentro de otro bloque grande que no es su pared (tapado por otra casa)?
func _hidden_inside(b: GreyboxBlock) -> bool:
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	for big in _big:
		var box := AABB(big.position - Vector3(big.size.x * 0.5, 0, big.size.z * 0.5), big.size)
		# La pared propia de la puerta queda justo detrás: se mira un poco más adentro del frente.
		if box.grow(-0.15).has_point(c):
			return true
	return false


static func _same(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) < 0.03


static func _near(a: Vector3, b: Vector3) -> bool:
	return (a - b).length() < 0.02


func _mb(at: Vector3, casts: bool) -> MeshBuilder:
	var key := Vector2i(floori(at.x / CHUNK), floori(at.z / CHUNK))
	var builders := _cast if casts else _flat
	if not builders.has(key):
		builders[key] = MeshBuilder.new()
	return builders[key]


static func _facing(z: float) -> float:
	return 1.0 if z < STREET_Z else -1.0


## Techo de teja de barro a un agua hacia la calle: placa inclinada, filas de tejas de media caña,
## cumbrera, alero con canecillos de madera.
func _roof(b: GreyboxBlock) -> void:
	b.detach_visual()
	counts.roofs += 1
	var f := _facing(b.position.z)
	var teja := Palette.color("teja")
	var back_z := b.position.z - f * b.size.z * 0.5
	var front_z := b.position.z + f * (b.size.z * 0.5 + 0.1)
	var low := b.position.y + 0.1
	var high := b.position.y + 1.1
	var depth := Vector2(absf(front_z - back_z), high - low).length()
	var slope := atan2(high - low, absf(front_z - back_z)) * f
	var c := Vector3(b.position.x, (low + high) * 0.5, (front_z + back_z) * 0.5)
	var mb := _mb(c, true)
	mb.add_box(Vector3(b.size.x + 0.1, 0.08, depth), c, teja.darkened(0.15), Vector3(slope, 0, 0))
	# Tejas de media caña en filas (cilindros acostados en el sentido de la caída).
	# Cada teja va medio hundida en la placa, a lo largo de la caída (normal de la placa hacia afuera).
	var normal := Vector3(0, cos(slope), sin(slope))
	var n := int(b.size.x / 0.22)
	for i in n:
		var x := b.position.x - b.size.x * 0.5 + 0.11 + i * 0.22
		var tint := teja.lightened(0.06) if i % 3 == 0 else (teja.darkened(0.05) if i % 3 == 1 else teja)
		mb.add_cylinder(0.07, depth, Vector3(x, c.y, c.z) + normal * 0.05, tint, Vector3(PI * 0.5 + slope, 0, 0))
	# Cumbrera arriba, contra la parte de atrás.
	mb.add_cylinder(0.11, b.size.x + 0.1, Vector3(b.position.x, high + 0.05, back_z + f * 0.1), teja.darkened(0.1), Vector3(0, 0, PI * 0.5))
	# Alero: tabla del borde y canecillos de madera debajo, cada 0,6 m.
	var wood := Palette.color("madera_oscura")
	mb.add_box(Vector3(b.size.x + 0.1, 0.1, 0.06), Vector3(b.position.x, low - 0.02, front_z), wood)
	var k := 0.3
	while k < b.size.x:
		var x := b.position.x - b.size.x * 0.5 + k
		mb.add_box(Vector3(0.08, 0.1, 0.5), Vector3(x, low - 0.1, front_z - f * 0.22), wood)
		k += 0.6


## Ventana de madera con marco, postigo oscuro detrás y barrotes torneados.
func _window(b: GreyboxBlock) -> void:
	b.detach_visual()
	counts.windows += 1
	var f := _facing(b.position.z)
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	var mb := _mb(c, false)
	var wood := Palette.color("madera_oscura")
	mb.add_box(Vector3(b.size.x, b.size.y, 0.03), c, Palette.color("azul_noche"))
	mb.add_box(Vector3(b.size.x + 0.16, 0.08, 0.1), c + Vector3(0, b.size.y * 0.5 + 0.04, f * 0.03), wood)
	mb.add_box(Vector3(b.size.x + 0.2, 0.07, 0.16), c + Vector3(0, -b.size.y * 0.5 - 0.03, f * 0.06), wood)
	for side: float in [-1.0, 1.0]:
		mb.add_box(Vector3(0.08, b.size.y + 0.1, 0.1), c + Vector3(side * (b.size.x * 0.5 + 0.04), 0, f * 0.03), wood)
	# Barrotes torneados de madera clara.
	var light := Palette.color("madera_clara")
	for i in 6:
		var x := -b.size.x * 0.5 + 0.12 + i * (b.size.x - 0.24) / 5.0
		mb.add_cylinder(0.022, b.size.y - 0.04, c + Vector3(x, 0, f * 0.08), light)
		mb.add_sphere(0.032, c + Vector3(x, 0, f * 0.08), light, Vector3.ONE, 6, 3)
	mb.add_box(Vector3(b.size.x, 0.04, 0.05), c + Vector3(0, b.size.y * 0.25, f * 0.08), light)


## Balcón de madera: piso, baranda con balaustres y dos canecillos debajo.
func _balcony(b: GreyboxBlock) -> void:
	b.detach_visual()
	counts.balconies += 1
	var f := _facing(b.position.z)
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	var mb := _mb(c, true)
	var wood := Palette.color("madera_oscura")
	var light := Palette.color("madera_clara")
	mb.add_box(b.size, c, wood)
	var front := c + Vector3(0, 0, f * (b.size.z * 0.5 - 0.04))
	mb.add_box(Vector3(b.size.x, 0.06, 0.08), front + Vector3(0, 0.95, 0), wood)
	mb.add_box(Vector3(b.size.x, 0.04, 0.06), front + Vector3(0, 0.12, 0), wood)
	for side: float in [-1.0, 1.0]:
		var sc := c + Vector3(side * (b.size.x * 0.5 - 0.03), 0.5, 0)
		mb.add_box(Vector3(0.05, 0.95, b.size.z), sc, wood)
	var n := 9
	for i in n:
		var x := -b.size.x * 0.5 + 0.12 + i * (b.size.x - 0.24) / float(n - 1)
		mb.add_cylinder(0.022, 0.8, front + Vector3(x, 0.53, 0), light)
		mb.add_sphere(0.03, front + Vector3(x, 0.5, 0), light, Vector3.ONE, 6, 3)
	for side: float in [-1.0, 1.0]:
		mb.add_prism(Vector3(0.1, 0.35, b.size.z * 0.8), c + Vector3(side * b.size.x * 0.35, -0.24, -f * 0.05), wood,
			Vector3(PI, 0, 0), 0.5 + 0.5 * f)


## Portón de madera de dos hojas con tableros, marco y umbral de piedra.
func _door(b: GreyboxBlock) -> void:
	b.detach_visual()
	if _hidden_inside(b):
		return
	counts.doors += 1
	var f := _facing(b.position.z)
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	var mb := _mb(c, false)
	var wood := Palette.color("madera_oscura")
	var panel := wood.lightened(0.1)
	mb.add_box(Vector3(b.size.x, b.size.y, 0.06), c, wood)
	var leaves := 2 if b.size.x >= 1.2 else 1
	var lw := b.size.x / leaves
	for l in leaves:
		var lx := -b.size.x * 0.5 + lw * (l + 0.5)
		for row in 3:
			var py := -b.size.y * 0.5 + b.size.y * (0.2 + row * 0.3)
			mb.add_box(Vector3(lw - 0.24, b.size.y * 0.22, 0.03), c + Vector3(lx, py, f * 0.04), panel)
		# Clavos de hierro.
		for row in 3:
			mb.add_sphere(0.02, c + Vector3(lx + (lw * 0.3 if l == 0 else -lw * 0.3), -b.size.y * 0.1 + row * 0.25, f * 0.05),
				Palette.color("hierro"), Vector3.ONE, 6, 3)
	mb.add_box(Vector3(0.04, b.size.y, 0.05), c + Vector3(0, 0, f * 0.05), wood.darkened(0.2))
	for side: float in [-1.0, 1.0]:
		mb.add_box(Vector3(0.14, b.size.y + 0.14, 0.12), c + Vector3(side * (b.size.x * 0.5 + 0.07), 0.07, f * 0.02), Palette.color("madera_oscura").darkened(0.1))
	mb.add_box(Vector3(b.size.x + 0.42, 0.14, 0.12), c + Vector3(0, b.size.y * 0.5 + 0.07, f * 0.02), wood.darkened(0.1))
	mb.add_box(Vector3(b.size.x + 0.3, 0.06, 0.35), Vector3(c.x, 0.03, c.z + f * 0.15), Palette.color("acera"))


## Torre del campanario: arcos del campanario y cornisas.
func _tower(b: GreyboxBlock) -> void:
	counts.towers += 1
	var top := b.position.y + b.size.y
	var c := Vector3(b.position.x, top - 1.3, b.position.z)
	var mb := _mb(c, false)
	var dark := Palette.color("azul_noche")
	for dir: Vector3 in [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
		var face := c + dir * (b.size.x * 0.5 + 0.01)
		var sz := Vector3(0.9, 1.4, 0.03) if dir.x == 0.0 else Vector3(0.03, 1.4, 0.9)
		mb.add_box(sz, face, dark)
		mb.add_cylinder(0.45, 0.03, face + Vector3(0, 0.7, 0), dark, Vector3(PI * 0.5, 0, 0) if dir.x == 0.0 else Vector3(0, 0, PI * 0.5))
	for y: float in [top - 2.4, top - 0.1]:
		mb.add_box(Vector3(b.size.x + 0.2, 0.15, b.size.z + 0.2), Vector3(c.x, y, c.z), Palette.color("crema"))


## Remate de la torre: tejado en punta y cruz de hierro.
func _tower_top(b: GreyboxBlock) -> void:
	b.detach_visual()
	var c := b.position
	var mb := _mb(c, true)
	var teja := Palette.color("teja")
	mb.add_box(Vector3(b.size.x, 0.2, b.size.z), c + Vector3(0, 0.1, 0), Palette.color("crema"))
	mb.add_cone(0.02, b.size.x * 0.75, b.size.y + 0.6, c + Vector3(0, 0.2 + (b.size.y + 0.6) * 0.5, 0), teja)
	var top := c.y + 0.2 + b.size.y + 0.6
	var iron := Palette.color("hierro")
	mb.add_box(Vector3(0.06, 0.9, 0.06), Vector3(c.x, top + 0.4, c.z), iron)
	mb.add_box(Vector3(0.45, 0.06, 0.06), Vector3(c.x, top + 0.55, c.z), iron)


## Calle empedrada: piedras planas de dos tonos en hiladas trabadas, sobre el bloque liso de la
## calle (que queda debajo como la junta). Una malla por trozo de 24 m que se apaga a lo lejos:
## a 40 m las piedras ya son de pocos píxeles y la calle se ve de su color.
func _cobbles(b: GreyboxBlock, holder: Node3D) -> void:
	var stone := PlaneMesh.new()
	stone.size = Vector2(1.0, 1.0)
	var top := b.position.y + b.size.y + 0.003
	var light := Palette.color("adoquin")
	var dark := Palette.color("roca")
	var x0 := b.position.x - b.size.x * 0.5
	var z0 := b.position.z - b.size.z * 0.5
	var row_h := 0.24
	var rows := int(b.size.z / row_h)
	var builders := {}
	for r in rows:
		var z := z0 + row_h * (r + 0.5)
		var x := x0 + (0.0 if r % 2 == 0 else 0.16)
		while x < x0 + b.size.x - 0.05:
			var w := _rng.randf_range(0.24, 0.36)
			var key := floori(x / CHUNK)
			if not builders.has(key):
				builders[key] = MeshBuilder.new()
			var col := light.lerp(dark, _rng.randf_range(0.0, 0.55))
			var xform := Transform3D(Basis.from_scale(Vector3(w - 0.035, 1.0, row_h - 0.035)), Vector3(x + w * 0.5, top, z))
			(builders[key] as MeshBuilder).add(stone, xform, col)
			x += w
	for key: int in builders:
		var mi := (builders[key] as MeshBuilder).commit_to(holder, "Cobbles_%d" % key)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 40.0
		mi.visibility_range_end_margin = 8.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		counts["cobbles"] = int(counts.get("cobbles", 0)) + 1

