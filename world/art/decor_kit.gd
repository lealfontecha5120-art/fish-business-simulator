class_name DecorKit
extends RefCounted
## Adornos de las zonas (Paso 3): árboles con copa de varias esferas, bancas con tablas y patas,
## faroles con brazo y farola, botes con casco en punta, cabina con ventanas y borda, bolardos y
## montones de nieve redondeados. Toma los bloques del nodo "Decor" de la escena por su nombre
## (Trunk, Crown, Bench, LampPost, LampHead, Boat, Cabin, Bollard, SnowPile) y cambia su dibujo;
## el choque se queda igual. Se une en mallas por trozos de 24 m.

const CHUNK := 24.0

var counts := {"trees": 0, "benches": 0, "lamps": 0, "boats": 0, "bollards": 0}
## Cajas donde no debe entrar ninguna copa (el toldo del mayorista): la copa se corre a un lado y
## el tronco se inclina hacia ella (solo el dibujo; el choque del árbol no cambia).
var avoid: Array[AABB] = []
## Corrimiento de la copa de cada árbol (por la x y la z de su tronco).
var _crown_shift := {}
var _cast := {}
var _flat := {}
var _rng := RandomNumberGenerator.new()


func decorate(site: Node3D) -> void:
	_rng.seed = 707
	var decor := site.get_node_or_null("Decor")
	if decor == null:
		return
	for child in decor.get_children():
		var crown := child as GreyboxBlock
		if crown and String(crown.name).begins_with("Crown"):
			_crown_shift[_tree_key(crown.position)] = _shift_for(crown)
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
	var holder := Node3D.new()
	holder.name = "DecorKit"
	site.add_child(holder)
	for key: Vector2i in _cast:
		(_cast[key] as MeshBuilder).commit_to(holder, "Decor_%d_%d" % [key.x, key.y]).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for key: Vector2i in _flat:
		(_flat[key] as MeshBuilder).commit_to(holder, "DecorFlat_%d_%d" % [key.x, key.y]).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _mb(at: Vector3, casts := true) -> MeshBuilder:
	var key := Vector2i(floori(at.x / CHUNK), floori(at.z / CHUNK))
	var builders := _cast if casts else _flat
	if not builders.has(key):
		builders[key] = MeshBuilder.new()
	return builders[key]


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
	counts.trees += 1
	var shift: Vector3 = _crown_shift.get(_tree_key(b.position), Vector3.ZERO)
	var c := b.position + Vector3(0, b.size.y * 0.5, 0) + shift
	var mb := _mb(c)
	var dark := Palette.color("follaje")
	var light := Palette.color("follaje_claro")
	var r := b.size.x * 0.42
	mb.add_sphere(r, c, dark, Vector3(1.0, 0.85, 1.0), 10, 5)
	for i in 4:
		var a := TAU * (i + _rng.randf()) / 4.0
		var p := c + Vector3(cos(a) * r * 0.55, _rng.randf_range(-0.1, 0.35) * r, sin(a) * r * 0.55)
		mb.add_sphere(r * _rng.randf_range(0.55, 0.7), p, light if i % 2 == 0 else dark.lightened(0.08), Vector3(1.0, 0.85, 1.0), 8, 4)


## Tronco: cilindro un poco más ancho abajo, con dos ramas.
func _trunk(b: GreyboxBlock) -> void:
	b.detach_visual()
	var c := b.position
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
func _boat(b: GreyboxBlock) -> void:
	b.detach_visual()
	counts.boats += 1
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	var mb := _mb(c)
	var hull := b.color
	var body := b.size.x * 0.72
	mb.add_box(Vector3(body, b.size.y, b.size.z), c + Vector3(-b.size.x * 0.14, 0, 0), hull)
	mb.add_prism(Vector3(b.size.z, b.size.x * 0.28, b.size.y), c + Vector3(b.size.x * 0.36, 0, 0), hull, Vector3(PI * 0.5, 0, -PI * 0.5))
	mb.add_box(Vector3(body + 0.04, 0.12, b.size.z + 0.04), c + Vector3(-b.size.x * 0.14, b.size.y * 0.5, 0), Palette.color("madera_clara"))
	mb.add_box(Vector3(body + 0.02, 0.14, b.size.z + 0.02), c + Vector3(-b.size.x * 0.14, b.size.y * 0.1, 0), Palette.color("blanco_nordico"))


## Cabina del bote: ventanas oscuras, techo y mástil.
func _cabin(b: GreyboxBlock) -> void:
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	var mb := _mb(c, false)
	var dark := Palette.color("azul_noche")
	for side: float in [-1.0, 1.0]:
		mb.add_box(Vector3(b.size.x * 0.7, b.size.y * 0.3, 0.02), c + Vector3(0, b.size.y * 0.15, side * (b.size.z * 0.5 + 0.01)), dark)
	mb.add_box(Vector3(b.size.x + 0.12, 0.08, b.size.z + 0.12), c + Vector3(0, b.size.y * 0.5 + 0.04, 0), Palette.color("rojo_falu"))
	mb.add_cylinder(0.04, 2.2, c + Vector3(0, b.size.y * 0.5 + 1.1, 0), Palette.color("madera_clara"))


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
