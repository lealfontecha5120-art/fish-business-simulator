class_name GroundWear
extends RefCounted
## Desgaste de los pisos de las zonas (Fase 12, G6; n.º 6 de la lista de G0: el piso ocupaba media pantalla y era
## de un solo color). Sobre cada bloque de "Ground" se dibujan, según el piso:
## - asfalto: parches de reparación, manchas de aceite y grietas (las tapas las pone BackdropKit);
## - andenes, plazas y muelle de piedra: juntas de baldosa, manchas, alguna grieta y hojas;
## - adoquín: las juntas de las piedras;
## - tablas: las juntas de las tablas.
## Todo plano, apenas encima del piso, en UNA malla por zona y sin sombra: una llamada de dibujo, sin choques.

## Cuánto sube cada capa sobre el piso (para que no parpadeen entre ellas ni con el piso). Todo queda por debajo de
## lo pintado (la línea amarilla, a 5 mm; los pasos de cebra y las tapas de BackdropKit, a 6 mm; las juntas del
## pasillo de la plaza, a 3 mm): la pintura va encima del desgaste (revisión de G3 a G8: una grieta cruzaba la línea).
const LIFT := {"joint": 0.001, "patch": 0.0015, "stain": 0.002, "crack": 0.0025, "leaf": 0.004}
## Pisos que ya tienen su dibujo (las baldosas del pasillo de la plaza, las piedras de Girón, las tablas y las losas
## de Noruega): sin juntas encima (se veían dos rejillas o tablas cortadas); solo manchas, grietas y hojas.
const OWN_PATTERN: Array[String] = ["AisleTiles", "Cobbles", "Boardwalk", "Quay"]
## Bloques que no se tocan: el pasto (queda debajo de todo), el agua y las marcas pintadas.
const SKIP_NAMES: Array[String] = ["Grass", "Water", "LaneMark", "LaneLine", "Crosswalk", "Zebra", "QuayEdge"]
const LEAF_COLORS: Array[Color] = [Color(0.4824, 0.3529, 0.2353), Color(0.9098, 0.7137, 0.3529),
	Color(0.3098, 0.6039, 0.2902)]


## Arma el desgaste de `site` y devuelve la malla (o null si no hay piso).
static func build(site: Node3D, seed_value := 0) -> MeshInstance3D:
	var ground := site.get_node_or_null("Ground") as Node3D
	if ground == null:
		return null
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value if seed_value != 0 else hash(String(site.name))
	var mb := MeshBuilder.new()
	for child in ground.get_children():
		var b := child as GreyboxBlock
		if b == null or _skip(b):
			continue
		# Los bloques se apoyan en su posición (la base): la cara de arriba queda en position.y + size.y.
		var top := b.position.y + b.size.y
		var rect := Rect2(b.position.x - b.size.x * 0.5, b.position.z - b.size.z * 0.5, b.size.x, b.size.z)
		var own := _has_own_pattern(b)
		match kind_of(b):
			"asphalt":
				_asphalt(mb, rng, rect, top, b.color)
			"cobble":
				if not own:
					_joints(mb, rect, top, b.color.darkened(0.25), 0.32, 0.32, 0.03)
				_stains(mb, rng, rect, top, b.color, 0.6)
			"wood":
				if not own:
					_joints(mb, rect, top, b.color.darkened(0.35), 0.0, 0.22, 0.02)
				_stains(mb, rng, rect, top, b.color, 0.5)
			_:
				_tiles(mb, rng, rect, top, b.color, not own)
	if mb.is_empty():
		return null
	var mi := mb.commit_to(ground, "GroundWear")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


static func _has_own_pattern(b: GreyboxBlock) -> bool:
	for n in OWN_PATTERN:
		if String(b.name).begins_with(n):
			return true
	return false


static func _skip(b: GreyboxBlock) -> bool:
	for n in SKIP_NAMES:
		if String(b.name).begins_with(n):
			return true
	# Marcas finas pintadas y bloques que no son piso (muy angostos o muy altos).
	return b.size.y > 0.6 or minf(b.size.x, b.size.z) < 1.0 or b.get("custom_material") != null


## Qué piso es, por su nombre y su color.
static func kind_of(b: GreyboxBlock) -> String:
	var n := String(b.name).to_lower()
	if n.contains("cobble") or n.contains("adoq"):
		return "cobble"
	if n.contains("board") or n.contains("plank") or n.contains("muelle"):
		return "wood"
	if n.contains("road") or n.contains("asphalt") or b.color.get_luminance() < 0.3:
		return "asphalt"
	return "tiles"


static func _asphalt(mb: MeshBuilder, rng: RandomNumberGenerator, rect: Rect2, top: float, base: Color) -> void:
	var area := rect.get_area()
	# Parches de reparación (un poco más oscuros o más claros), rectángulos de 1 a 3 m.
	for i in int(area / 30.0):
		var size := Vector3(rng.randf_range(1.0, 3.0), 0.002, rng.randf_range(0.8, 2.2))
		size.z = minf(size.z, rect.size.y - 0.2)
		var at := _point(rng, rect, Vector2(size.x, size.z))
		# Sutiles: de lejos se leen como parches, no como cuadros pintados.
		var c := base.darkened(0.08) if rng.randf() < 0.65 else base.lightened(0.04)
		mb.add_flat_quad(Vector3(at.x, top + LIFT.patch, at.y), Vector2(size.x, size.z), rng.randf_range(-0.08, 0.08), c)
	# Manchas de aceite: óvalos oscuros.
	for i in int(area / 22.0):
		var at := _point(rng, rect, Vector2(1.5, 1.5))
		var r := rng.randf_range(0.25, 0.7)
		mb.add_flat_disc(Vector3(at.x, top + LIFT.stain, at.y), r, base.darkened(0.35), rng.randf_range(0.5, 0.9),
			rng.randf() * PI)
	# Grietas: trazos finos quebrados.
	for i in int(area / 35.0):
		_crack(mb, rng, _point(rng, rect, Vector2(2.0, 2.0)), top + LIFT.crack, base.darkened(0.4))


## Andenes, plazas y muelles de piedra: juntas de baldosa, manchas, grietas y hojas.
static func _tiles(mb: MeshBuilder, rng: RandomNumberGenerator, rect: Rect2, top: float, base: Color, joints := true) -> void:
	if joints:
		_joints(mb, rect, top, base.darkened(0.14), 1.0, 1.0, 0.025)
	_stains(mb, rng, rect, top, base, 1.0)
	var area := rect.get_area()
	for i in int(area / 60.0):
		_crack(mb, rng, _point(rng, rect, Vector2(1.5, 1.5)), top + LIFT.crack, base.darkened(0.3))
	# Hojas sueltas.
	for i in int(area / 8.0):
		var at := _point(rng, rect, Vector2(0.4, 0.4))
		mb.add_flat_quad(Vector3(at.x, top + LIFT.leaf, at.y), Vector2(0.1, 0.055), rng.randf() * TAU,
			LEAF_COLORS[rng.randi() % LEAF_COLORS.size()])


## Manchas suaves, un poco más oscuras que el piso (`amount` = cuántas, sobre lo normal).
static func _stains(mb: MeshBuilder, rng: RandomNumberGenerator, rect: Rect2, top: float, base: Color, amount: float) -> void:
	for i in int(rect.get_area() / 18.0 * amount):
		var at := _point(rng, rect, Vector2(1.6, 1.6))
		var r := rng.randf_range(0.3, 0.8)
		var c := base.darkened(rng.randf_range(0.08, 0.16))
		mb.add_flat_disc(Vector3(at.x, top + LIFT.stain, at.y), r, c, rng.randf_range(0.45, 0.85), rng.randf() * PI)


## Juntas en cuadrícula: cada `step_x` m a lo largo de X (0 = ninguna) y cada `step_z` m a lo largo de Z.
static func _joints(mb: MeshBuilder, rect: Rect2, top: float, color: Color, step_x: float, step_z: float, width: float) -> void:
	var y := top + LIFT.joint
	if step_z > 0.0:
		var z := rect.position.y + step_z
		while z < rect.end.y - step_z * 0.5:
			mb.add_flat_rect(Vector3(rect.get_center().x, y, z), Vector2(rect.size.x, width), color)
			z += step_z
	if step_x > 0.0:
		var x := rect.position.x + step_x
		while x < rect.end.x - step_x * 0.5:
			mb.add_flat_rect(Vector3(x, y, rect.get_center().y), Vector2(width, rect.size.y), color)
			x += step_x


static func _crack(mb: MeshBuilder, rng: RandomNumberGenerator, at: Vector2, y: float, color: Color) -> void:
	var p := at
	var angle := rng.randf() * TAU
	for k in rng.randi_range(2, 4):
		var length := rng.randf_range(0.25, 0.6)
		var dir := Vector2(cos(angle), sin(angle))
		var mid := p + dir * length * 0.5
		# El giro de add_flat_quad es el de Y (como rotation.y): -angle deja el trazo a lo largo de `dir`.
		mb.add_flat_quad(Vector3(mid.x, y, mid.y), Vector2(length, 0.022), -angle, color)
		p += dir * length
		angle += rng.randf_range(-0.7, 0.7)


## Un punto dentro de `rect`, dejando `margin` (ancho y largo de lo que se pone) adentro.
static func _point(rng: RandomNumberGenerator, rect: Rect2, margin: Vector2) -> Vector2:
	var half := margin * 0.5
	return Vector2(rng.randf_range(rect.position.x + half.x, maxf(rect.end.x - half.x, rect.position.x + half.x)),
		rng.randf_range(rect.position.y + half.y, maxf(rect.end.y - half.y, rect.position.y + half.y)))
