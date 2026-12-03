class_name DecorKit
extends RefCounted
## Adornos de las zonas (Paso 3): árboles con copa de varias esferas, bancas con tablas y patas,
## faroles con brazo y farola, botes con casco en punta, cabina con ventanas y borda, bolardos y
## montones de nieve redondeados. Toma los bloques del nodo "Decor" de la escena por su nombre
## (Trunk, Crown, Bench, LampPost, LampHead, Boat, Cabin, Bollard, SnowPile) y cambia su dibujo;
## el choque se queda igual. Se une en mallas por trozos de 24 m.

const CHUNK := 24.0

var counts := {"trees": 0, "palms": 0, "benches": 0, "lamps": 0, "boats": 0, "bollards": 0}
## Cada cuántos árboles va una palma (0 = ninguna): en Floridablanca y Girón, como en las avenidas
## y los parques de Bucaramanga (Paso 5, variedad de la calle). Solo cambia el dibujo.
var palm_every := 0
var _palms := {}
## Cajas donde no debe entrar ninguna copa (el toldo del mayorista): la copa se corre a un lado y
## el tronco se inclina hacia ella (solo el dibujo; el choque del árbol no cambia).
var avoid: Array[AABB] = []
## Corrimiento de la copa de cada árbol (por la x y la z de su tronco).
var _crown_shift := {}
var _cast := {}
var _flat := {}
## Copas de los árboles: con el material que se mece con el viento (Paso 6).
var _foliage := {}
## Botes y sus cabinas: flotan con el material de los botes (Paso 6). Cada bote lleva su fase en
## el alfa del color y su centro en UV2.
var _boats := MeshBuilder.new()
var _boat_blocks: Array[GreyboxBlock] = []
var _rng := RandomNumberGenerator.new()


func decorate(site: Node3D) -> void:
	_rng.seed = 707
	var decor := site.get_node_or_null("Decor")
	if decor == null:
		return
	var tree_index := 0
	for child in decor.get_children():
		var crown := child as GreyboxBlock
		if crown and String(crown.name).begins_with("Crown"):
			var shift := _shift_for(crown)
			_crown_shift[_tree_key(crown.position)] = shift
			# La palma va donde la copa no tiene que correrse (lejos de los toldos).
			if palm_every > 0 and tree_index % palm_every == 0 and shift == Vector3.ZERO:
				_palms[_tree_key(crown.position)] = true
			tree_index += 1
	for child in decor.get_children():
		if child is GreyboxBlock and String(child.name).begins_with("Boat"):
			_boat_blocks.append(child)
	for child in decor.get_children():
		var b := child as GreyboxBlock
		if b == null:
			continue
		var n := String(b.name)
		if n.begins_with("Crown"):
			_crown(b)
		elif n.begins_with("Trunk"):
			_trunk(b)
		elif n.begins_with("Bench"):
			_bench(b)
		elif n.begins_with("LampPost"):
			_lamp_post(b)
		elif n.begins_with("LampHead"):
			_lamp_head(b)
		elif n.begins_with("Boat"):
			_boat(b)
		elif n.begins_with("Cabin"):
			_cabin(b)
		elif n.begins_with("Bollard"):
			_bollard(b)
		elif n.begins_with("SnowPile"):
			_snow_pile(b)
		elif n.begins_with("Mountain"):
			_mountain(b)
		elif n.begins_with("Snow"):
			b.detach_visual()
	var holder := Node3D.new()
	holder.name = "DecorKit"
	site.add_child(holder)
	for key: Vector2i in _cast:
		(_cast[key] as MeshBuilder).commit_to(holder, "Decor_%d_%d" % [key.x, key.y]).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for key: Vector2i in _flat:
		(_flat[key] as MeshBuilder).commit_to(holder, "DecorFlat_%d_%d" % [key.x, key.y]).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not _boats.is_empty():
		_boats.commit_to(holder, "Boats", load("res://art/materials/bote.tres")).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for key: Vector2i in _foliage:
		(_foliage[key] as MeshBuilder).commit_to(holder, "Foliage_%d_%d" % [key.x, key.y], ArtMaterials.foliage()).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func _mb(at: Vector3, casts := true) -> MeshBuilder:
	var key := Vector2i(floori(at.x / CHUNK), floori(at.z / CHUNK))
	var builders := _cast if casts else _flat
	if not builders.has(key):
		builders[key] = MeshBuilder.new()
	return builders[key]


## Malla de las hojas del trozo (con el material que se mece con el viento, Paso 6).
func _foliage_mb(at: Vector3) -> MeshBuilder:
	var key := Vector2i(floori(at.x / CHUNK), floori(at.z / CHUNK))
	if not _foliage.has(key):
		_foliage[key] = MeshBuilder.new()
	return _foliage[key]


static func _tree_key(p: Vector3) -> Vector2i:
	return Vector2i(roundi(p.x * 10.0), roundi(p.z * 10.0))


## Cuánto hay que correr la copa para que no entre en las cajas de `avoid` (hacia el lado de su
## centro que queda más cerca del borde).
func _shift_for(b: GreyboxBlock) -> Vector3:
	var box := AABB(b.position - Vector3(b.size.x * 0.5, 0, b.size.z * 0.5), b.size)
	for a in avoid:
		if not box.intersects(a):
			continue
		var c := b.position
		var left := c.x - a.position.x + b.size.x * 0.5
		var right := a.end.x - c.x + b.size.x * 0.5
		return Vector3(-left - 0.1, 0, 0) if left < right else Vector3(right + 0.1, 0, 0)
	return Vector3.ZERO


## Copa del árbol: cinco esferas de dos verdes (en el mismo espacio del bloque, o corrida a un lado
## si ahí estorba).
func _crown(b: GreyboxBlock) -> void:
	b.detach_visual()
	if _palms.has(_tree_key(b.position)):
		_palm_crown(b)
		return
	counts.trees += 1
	var shift: Vector3 = _crown_shift.get(_tree_key(b.position), Vector3.ZERO)
	var c := b.position + Vector3(0, b.size.y * 0.5, 0) + shift
	var mb := _foliage_mb(c)
	var dark := Palette.color("follaje")
	var light := Palette.color("follaje_claro")
	var r := b.size.x * 0.42
	# G6 (n.º 15 de G0: "los árboles son bolas"): un corazón más chico y oscuro y siete grupos de hojas
	# alrededor, separados (dejan huecos), en dos verdes, con la cara de abajo más oscura; las ramas del tronco
	# se ven por los huecos.
	mb.add_sphere(r * 0.72, c, dark.darkened(0.12), Vector3(1.0, 0.8, 1.0), 8, 4)
	for i in 7:
		var a := TAU * (i + _rng.randf_range(-0.2, 0.2)) / 7.0
		var lift := _rng.randf_range(-0.25, 0.4) if i < 6 else 0.55
		var spread := r * (0.78 if i < 6 else 0.1)
		var p := c + Vector3(cos(a) * spread, lift * r, sin(a) * spread)
		var cluster := r * _rng.randf_range(0.42, 0.58)
		var tone := light if i % 2 == 0 else dark.lightened(0.06)
		mb.add_sphere(cluster, p, tone, Vector3(1.0, 0.78, 1.0), 7, 4)
		# La parte de abajo del grupo, en sombra.
		mb.add_sphere(cluster * 0.82, p - Vector3(0, cluster * 0.28, 0), tone.darkened(0.22), Vector3(1.0, 0.6, 1.0), 7, 3)


## Tronco: cilindro un poco más ancho abajo, con dos ramas.
func _trunk(b: GreyboxBlock) -> void:
	b.detach_visual()
	var c := b.position
	if _palms.has(_tree_key(c)):
		_palm_trunk(b)
		return
	var mb := _mb(c)
	var bark := Palette.color("madera_oscura")
	mb.add_cone(b.size.x * 0.32, b.size.x * 0.5, b.size.y, c + Vector3(0, b.size.y * 0.5, 0), bark)
	var shift: Vector3 = _crown_shift.get(_tree_key(c), Vector3.ZERO)
	if shift != Vector3.ZERO:
		# La copa va corrida: una rama gruesa sube hacia ella (y ninguna hacia el otro lado).
		var top := c + Vector3(0, b.size.y * 0.75, 0)
		var target := c + shift + Vector3(0, b.size.y * 1.05, 0)
		var along := target - top
		mb.add_cylinder(b.size.x * 0.2, along.length(), top + along * 0.5, bark,
			Basis(Quaternion(Vector3.UP, along.normalized())).get_euler())
		return
	for side: float in [-1.0, 1.0]:
		mb.add_cylinder(b.size.x * 0.16, b.size.y * 0.3, c + Vector3(side * 0.18, b.size.y * 0.82, 0), bark, Vector3(0, 0, -side * 0.6))


## Altura de la cabeza de la palma sobre el piso (más alta que los árboles).
const PALM_HEAD := 5.2


## Tronco de palma: delgado, un poco inclinado y con anillos (el choque es el del tronco del árbol).
func _palm_trunk(b: GreyboxBlock) -> void:
	var c := b.position
	var mb := _mb(c)
	var bark := Palette.color("tierra")
	var lean := Vector3(0.18, 0, 0.06)
	var steps := 6
	for i in steps:
		var t0 := float(i) / steps
		var t1 := float(i + 1) / steps
		# Se curva hacia el final (la inclinación crece con la altura).
		var a := c + Vector3(0, PALM_HEAD * t0, 0) + lean * t0 * t0
		var z := c + Vector3(0, PALM_HEAD * t1, 0) + lean * t1 * t1
		var along := z - a
		mb.add_cone(lerpf(0.11, 0.08, t1), lerpf(0.14, 0.11, t0), along.length(), a + along * 0.5, bark,
			Basis(Quaternion(Vector3.UP, along.normalized())).get_euler())
		mb.add_cylinder(lerpf(0.15, 0.12, t1), 0.05, z, bark.darkened(0.25))


## Cabeza de la palma: ocho hojas largas que se doblan hacia abajo, en tres tramos cada una, y
## unos cocos.
func _palm_crown(b: GreyboxBlock) -> void:
	counts.palms += 1
	var head := Vector3(b.position.x, 0, b.position.z) + Vector3(0.18, PALM_HEAD, 0.06)
	# Las hojas se mecen con el viento (Paso 6); los cocos van con el tronco.
	var mb := _foliage_mb(head)
	var greens := [Palette.color("follaje"), Palette.color("follaje_claro"), Palette.color("follaje").lightened(0.06)]
	var pitches := [0.45, -0.05, -0.6]
	var lengths := [0.8, 0.75, 0.6]
	var widths := [0.38, 0.3, 0.14]
	for k in 8:
		var yaw := TAU * k / 8.0 + _rng.randf_range(-0.2, 0.2)
		var d := Vector3(cos(yaw), 0, sin(yaw))
		var side := d.cross(Vector3.UP).normalized()
		var p := head
		var color: Color = greens[k % 3]
		for j in 3:
			var pitch: float = pitches[j] + _rng.randf_range(-0.12, 0.12)
			var dir := (d * cos(pitch) + Vector3.UP * sin(pitch)).normalized()
			var length: float = lengths[j]
			var up := dir.cross(side).normalized()
			var leaf := BoxMesh.new()
			leaf.size = Vector3(widths[j], 0.025, length)
			mb.add(leaf, Transform3D(Basis(side, up, dir), p + dir * length * 0.5), color)
			p += dir * length
	var nuts := _mb(head)
	nuts.add_sphere(0.2, head, Palette.color("tierra").darkened(0.1), Vector3(1.0, 0.8, 1.0), 8, 4)
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		nuts.add_sphere(0.1, head + Vector3(cos(a) * 0.18, -0.18, sin(a) * 0.18), Palette.color("madera_clara"), Vector3.ONE, 6, 3)


## Banca de tablas con patas de hierro y espaldar.
func _bench(b: GreyboxBlock) -> void:
	b.detach_visual()
	counts.benches += 1
	var c := b.position
	var mb := _mb(c)
	var wood := Palette.color("madera_clara")
	var iron := Palette.color("hierro")
	for i in 3:
		mb.add_box(Vector3(b.size.x, 0.04, b.size.z / 3.0 - 0.02), c + Vector3(0, b.size.y - 0.02, -b.size.z * 0.33 + i * b.size.z * 0.33), wood)
	for side: float in [-1.0, 1.0]:
		var x := side * (b.size.x * 0.5 - 0.12)
		mb.add_box(Vector3(0.06, b.size.y - 0.04, b.size.z * 0.9), c + Vector3(x, (b.size.y - 0.04) * 0.5, 0), iron)
		mb.add_box(Vector3(0.06, 0.45, 0.06), c + Vector3(x, b.size.y + 0.2, b.size.z * 0.42), iron)
	for k in 2:
		mb.add_box(Vector3(b.size.x, 0.1, 0.03), c + Vector3(0, b.size.y + 0.18 + k * 0.17, b.size.z * 0.45), wood)


## Farol: poste de hierro con base, brazo curvo y farola.
func _lamp_post(b: GreyboxBlock) -> void:
	b.detach_visual()
	counts.lamps += 1
	var c := b.position
	var mb := _mb(c)
	var iron := Palette.color("hierro")
	mb.add_cone(0.06, 0.1, 0.5, c + Vector3(0, 0.25, 0), iron)
	mb.add_cylinder(0.05, b.size.y, c + Vector3(0, b.size.y * 0.5, 0), iron)
	mb.add_sphere(0.08, c + Vector3(0, b.size.y, 0), iron, Vector3.ONE, 8, 4)


func _lamp_head(b: GreyboxBlock) -> void:
	b.detach_visual()
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	var mb := _mb(c)
	var iron := Palette.color("hierro")
	mb.add_box(Vector3(0.06, 0.06, b.size.z), c + Vector3(0, 0.12, 0), iron)
	mb.add_cone(0.08, b.size.x * 0.55, 0.16, c, iron)
	mb.add_cylinder(b.size.x * 0.4, 0.03, c - Vector3(0, 0.08, 0), Palette.color("crema"))


## Bote: casco con proa en punta, borda de madera y franja.
## Pone el constructor de botes listo para el bote `boat` (fase y centro) y lo devuelve.
func _boat_mb(boat: GreyboxBlock) -> MeshBuilder:
	_boats.uv2 = Vector2(boat.position.x, boat.position.z)
	return _boats


## Fase del bote (0 a 1) que va en el alfa del color.
static func _phase(boat: GreyboxBlock) -> float:
	return fposmod(boat.position.x * 0.137 + boat.position.z * 0.071, 1.0)


func _boat(b: GreyboxBlock) -> void:
	b.detach_visual()
	counts.boats += 1
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	var mb := _boat_mb(b)
	var a := _phase(b)
	var hull := _with_alpha(b.color, a)
	var body := b.size.x * 0.72
	mb.add_box(Vector3(body, b.size.y, b.size.z), c + Vector3(-b.size.x * 0.14, 0, 0), hull)
	mb.add_prism(Vector3(b.size.z, b.size.x * 0.28, b.size.y), c + Vector3(b.size.x * 0.36, 0, 0), hull, Vector3(PI * 0.5, 0, -PI * 0.5))
	mb.add_box(Vector3(body + 0.04, 0.12, b.size.z + 0.04), c + Vector3(-b.size.x * 0.14, b.size.y * 0.5, 0),
		_with_alpha(Palette.color("madera_clara"), a))
	mb.add_box(Vector3(body + 0.02, 0.14, b.size.z + 0.02), c + Vector3(-b.size.x * 0.14, b.size.y * 0.1, 0),
		_with_alpha(Palette.color("blanco_nordico"), a))


## Cabina del bote: caja, ventanas oscuras, techo y mástil. Flota con su bote (el más cercano).
func _cabin(b: GreyboxBlock) -> void:
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	var boat := _nearest_boat(b.position)
	var mb := _mb(c, false)
	var a := 1.0
	if boat:
		b.detach_visual()
		mb = _boat_mb(boat)
		a = _phase(boat)
		mb.add_box(b.size, c, _with_alpha(b.color, a))
	var dark := _with_alpha(Palette.color("azul_noche"), a)
	for side: float in [-1.0, 1.0]:
		mb.add_box(Vector3(b.size.x * 0.7, b.size.y * 0.3, 0.02), c + Vector3(0, b.size.y * 0.15, side * (b.size.z * 0.5 + 0.01)), dark)
	mb.add_box(Vector3(b.size.x + 0.12, 0.08, b.size.z + 0.12), c + Vector3(0, b.size.y * 0.5 + 0.04, 0), _with_alpha(Palette.color("rojo_falu"), a))
	mb.add_cylinder(0.04, 2.2, c + Vector3(0, b.size.y * 0.5 + 1.1, 0), _with_alpha(Palette.color("madera_clara"), a))


func _nearest_boat(at: Vector3) -> GreyboxBlock:
	var best: GreyboxBlock = null
	for boat in _boat_blocks:
		if absf(boat.position.z - at.z) < boat.size.z and absf(boat.position.x - at.x) < boat.size.x * 0.5:
			if best == null or boat.position.distance_to(at) < best.position.distance_to(at):
				best = boat
	return best


static func _with_alpha(color: Color, a: float) -> Color:
	return Color(color.r, color.g, color.b, a)


## Bolardo del muelle: cilindro con cabeza ancha.
func _bollard(b: GreyboxBlock) -> void:
	b.detach_visual()
	counts.bollards += 1
	var c := b.position
	var mb := _mb(c, false)
	var iron := b.color
	mb.add_cylinder(b.size.x * 0.4, b.size.y * 0.8, c + Vector3(0, b.size.y * 0.4, 0), iron)
	mb.add_cylinder(b.size.x * 0.55, b.size.y * 0.2, c + Vector3(0, b.size.y * 0.9, 0), iron.lightened(0.1))


## Montón de nieve: dos o tres lomas redondeadas.
func _snow_pile(b: GreyboxBlock) -> void:
	b.detach_visual()
	var c := b.position
	var mb := _mb(c, false)
	var snow := Palette.color("blanco_nordico")
	mb.add_sphere(1.0, c, snow, Vector3(b.size.x * 0.5, b.size.y * 2.0, b.size.z * 0.5), 12, 4)
	mb.add_sphere(1.0, c + Vector3(b.size.x * 0.25, 0, 0.1), snow.darkened(0.04), Vector3(b.size.x * 0.3, b.size.y * 2.6, b.size.z * 0.35), 10, 4)


## Montaña: pico de roca con faldas y gorro de nieve (en el mismo espacio que el bloque).
## Un cerro de pocas caras (7), un poco torcido; devuelve dónde quedó la punta.
func _faceted_cone(mb: MeshBuilder, width: float, height: float, base: Vector3, color: Color, depth: float,
		lean: Vector3, rng: RandomNumberGenerator) -> Vector3:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = width
	cone.height = height
	cone.radial_segments = 7
	cone.rings = 1
	var xform := Transform3D(Basis.from_euler(lean + Vector3(0, rng.randf() * TAU, 0)).scaled(Vector3(1.0, 1.0, depth)),
		base + Vector3(0, height * 0.5, 0))
	mb.add(cone, xform, color)
	return xform * Vector3(0, height * 0.5, 0)


func _mountain(b: GreyboxBlock) -> void:
	b.detach_visual()
	var c := b.position
	var mb := _mb(c, false)
	var rock := Palette.color("roca")
	# G6 (n.º 11 de G0: una fila de conos casi iguales): cada montaña con su alto, su ancho, la punta corrida
	# y pocas caras (se ve tallada), y a veces un segundo pico; la nieve solo en las altas.
	var rng := RandomNumberGenerator.new()
	rng.seed = int(absf(c.x) * 13.0 + absf(c.z) * 7.0) + 11
	var h := b.size.y * 1.25 * rng.randf_range(0.75, 1.25)
	var w := b.size.x * 0.6 * rng.randf_range(0.85, 1.2)
	var depth := b.size.z / b.size.x
	var lean := Vector3(rng.randf_range(-0.18, 0.18), 0, 0)
	var peak := _faceted_cone(mb, w, h, c, rock, depth, lean, rng)
	if h > b.size.y * 1.15:
		mb.add_cone(0.0, w * 0.33, h * 0.3, peak - Vector3(0, h * 0.13, 0), Palette.color("blanco_nordico"), lean,
			Vector3(1.0, 1.0, depth))
	if rng.randf() < 0.6:
		var side := 1.0 if rng.randf() < 0.5 else -1.0
		var h2 := h * rng.randf_range(0.45, 0.7)
		_faceted_cone(mb, w * 0.6, h2, c + Vector3(side * w * 0.65, 0, 2.0), rock.darkened(0.1), 0.6, -lean * 0.5, rng)

