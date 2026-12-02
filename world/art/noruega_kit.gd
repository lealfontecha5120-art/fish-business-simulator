class_name NoruegaKit
extends RefCounted
## Kit de Noruega (puerto de Bergvik, Paso 3, docs/ESTILO.md): casas de madera rojo falu, ocre y
## blanco con tablas verticales, esquineros blancos y base de piedra; techos a dos aguas oscuros con
## el frontón hacia el muelle; ventanas blancas con cruz; puertas de madera con marco; el muelle de
## tablas; y la lonja (FISKEHALLEN) con su tablado. Reconoce las piezas de la escena por su forma y
## color, y cambia su dibujo: el choque de cada bloque se queda igual.

const CHUNK := 24.0
## Largo de los trozos de tablas del muelle (se apagan uno por uno a lo lejos).
const PLANK_CHUNK := 6.0
const STREET_Z := 3.0

var counts := {"houses": 0, "roofs": 0, "windows": 0, "doors": 0, "planks": 0}
var _cast := {}
var _flat := {}
## Tablas del muelle: aparte, porque se apagan a 30 m (a lo lejos hacían ondas).
var _planks := {}
## Color de cada casa (por su x), para pintar el frontón del mismo color.
var _house_colors := {}
## Punta de las chimeneas (de ahí sale humo, Paso 6).
var _chimneys: Array[Vector3] = []


func decorate(site: Node3D) -> void:
	var buildings := site.get_node_or_null("Buildings")
	if buildings:
		var roofs := []
		for child in buildings.get_children():
			var b := child as GreyboxBlock
			if b == null:
				continue
			var s := b.size
			var n := String(b.name)
			# Los nodos de la escena llevan un número al final (FishHall121, FishHallRoof122).
			if n.begins_with("FishHallRoof"):
				_hall_roof(b)
			elif n.begins_with("FishHall"):
				_cladding(b, b.color)
			elif _same(b.color, Palette.color("hierro")) and s.y >= 0.7 and s.y <= 1.5 and s.z > 4.0:
				roofs.append(b)
			elif _near(s, Vector3(0.9, 1.2, 0.06)):
				_window(b)
			elif _near(s, Vector3(0.9, 2.1, 0.06)):
				_door(b)
			elif s.y >= 5.0 and s.z >= 4.5:
				_house(b)
		_roofs(roofs)
	var ground := site.get_node_or_null("Ground")
	if ground:
		var boardwalk := ground.get_node_or_null("Boardwalk") as GreyboxBlock
		if boardwalk:
			_boardwalk(boardwalk)
		var water := ground.get_node_or_null("Water") as GreyboxBlock
		if water:
			_water(water, site)
	var holder := Node3D.new()
	holder.name = "NoruegaKit"
	site.add_child(holder)
	for i in _chimneys.size():
		var smoke := AmbientFx.smoke(_chimneys[i] + Vector3(0, 0.25, 0))
		smoke.name = "Smoke%d" % i
		holder.add_child(smoke)
	for key: Vector2i in _cast:
		(_cast[key] as MeshBuilder).commit_to(holder, "Houses_%d_%d" % [key.x, key.y]).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for key: Vector2i in _flat:
		(_flat[key] as MeshBuilder).commit_to(holder, "Details_%d_%d" % [key.x, key.y]).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for key: int in _planks:
		var mi := (_planks[key] as MeshBuilder).commit_to(holder, "Planks_%d" % key)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 18.0
		mi.visibility_range_end_margin = 6.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF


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


## Casa de madera: tablas verticales en el frente, esquineros blancos y base de piedra.
func _house(b: GreyboxBlock) -> void:
	counts.houses += 1
	_house_colors[snappedf(b.position.x, 0.01)] = b.color
	_cladding(b, b.color)
	var f := _facing(b.position.z)
	var front_z := b.position.z + f * (b.size.z * 0.5 + 0.02)
	var mb := _mb(Vector3(b.position.x, 0, front_z), false)
	var white := Palette.color("blanco_nordico")
	for side: float in [-1.0, 1.0]:
		var x := b.position.x + side * (b.size.x * 0.5 - 0.05)
		mb.add_box(Vector3(0.16, b.size.y, 0.06), Vector3(x, b.size.y * 0.5, front_z), white)
	mb.add_box(Vector3(b.size.x + 0.04, 0.5, 0.08), Vector3(b.position.x, 0.25, front_z + f * 0.01), Palette.color("roca"))
	mb.add_box(Vector3(b.size.x, 0.12, 0.06), Vector3(b.position.x, b.size.y - 0.06, front_z), white)


## Tablas verticales sobre la cara que da a la calle (una línea más oscura cada 25 cm).
func _cladding(b: GreyboxBlock, color: Color) -> void:
	var f := _facing(b.position.z)
	var front_z := b.position.z + f * (b.size.z * 0.5 + 0.01)
	var mb := _mb(Vector3(b.position.x, 0, front_z), false)
	var line := color.darkened(0.16)
	var n := int(b.size.x / 0.25)
	for i in n:
		var x := b.position.x - b.size.x * 0.5 + 0.125 + i * 0.25
		mb.add_box(Vector3(0.025, b.size.y - 0.5, 0.02), Vector3(x, 0.5 + (b.size.y - 0.5) * 0.5, front_z), line)


## Techos a dos aguas: los dos bloques oscuros de cada casa (el ancho y el angosto de encima)
## se dibujan como un solo techo con su frontón hacia el muelle.
func _roofs(roofs: Array) -> void:
	var by_x := {}
	for r: GreyboxBlock in roofs:
		var key := snappedf(r.position.x, 0.01)
		if not by_x.has(key):
			by_x[key] = []
		by_x[key].append(r)
	for key in by_x:
		var parts: Array = by_x[key]
		parts.sort_custom(func(a: GreyboxBlock, b: GreyboxBlock) -> bool: return a.position.y < b.position.y)
		var base := parts[0] as GreyboxBlock
		var top_y := 0.0
		for p: GreyboxBlock in parts:
			p.detach_visual()
			top_y = maxf(top_y, p.position.y + p.size.y)
		counts.roofs += 1
		_gable(base.position, base.size, top_y)
		# Una casa de cada dos tiene chimenea (de piedra, con humo).
		if counts.roofs % 2 == 1:
			_chimney(base.position, base.size, top_y)


func _gable(pos: Vector3, size: Vector3, top_y: float) -> void:
	var f := _facing(pos.z)
	var mb := _mb(pos, true)
	var roof := Palette.color("hierro")
	var white := Palette.color("blanco_nordico")
	var half := size.x * 0.5
	var rise := top_y - pos.y
	var slope_len := Vector2(half, rise).length()
	var ang := atan2(rise, half)
	for side: float in [-1.0, 1.0]:
		var c := Vector3(pos.x + side * half * 0.5, pos.y + rise * 0.5, pos.z)
		mb.add_box(Vector3(slope_len + 0.08, 0.12, size.z + 0.2), c, roof, Vector3(0, 0, -side * ang))
		# Tabla blanca del borde del frontón.
		var edge := Vector3(c.x, c.y + 0.05, pos.z + f * (size.z * 0.5 + 0.1))
		mb.add_box(Vector3(slope_len + 0.1, 0.16, 0.06), edge, white, Vector3(0, 0, -side * ang))
	# Frontón: triángulo del color de la casa (se ve desde la calle) con una ventanita.
	var house_color := _house_color_below(pos)
	mb.add_prism(Vector3(size.x - 0.1, rise - 0.05, 0.1), Vector3(pos.x, pos.y + (rise - 0.05) * 0.5, pos.z + f * (size.z * 0.5 - 0.15)), house_color)
	var w := Vector3(pos.x, pos.y + rise * 0.35, pos.z + f * (size.z * 0.5 - 0.08))
	mb.add_box(Vector3(0.6, 0.6, 0.04), w, white)
	mb.add_box(Vector3(0.48, 0.48, 0.05), w + Vector3(0, 0, f * 0.01), Palette.color("azul_noche"))


## Chimenea de piedra sobre una de las aguas del techo, hacia atrás (lejos del muelle).
func _chimney(pos: Vector3, size: Vector3, top_y: float) -> void:
	var f := _facing(pos.z)
	var half := size.x * 0.5
	var rise := top_y - pos.y
	var dx := half * 0.45
	# Altura del techo en ese punto (la pendiente baja del caballete al alero).
	var roof_y := pos.y + rise * (1.0 - dx / half)
	var c := Vector3(pos.x + dx, roof_y + 0.45, pos.z - f * size.z * 0.2)
	var mb := _mb(c, true)
	mb.add_box(Vector3(0.5, 1.3, 0.5), c, Palette.color("roca"))
	mb.add_box(Vector3(0.62, 0.1, 0.62), c + Vector3(0, 0.67, 0), Palette.color("roca").darkened(0.2))
	_chimneys.append(c + Vector3(0, 0.72, 0))


func _house_color_below(pos: Vector3) -> Color:
	return _house_colors.get(snappedf(pos.x, 0.01), Palette.color("rojo_falu"))


## Ventana blanca con cruz, vidrio oscuro y alféizar.
func _window(b: GreyboxBlock) -> void:
	b.detach_visual()
	counts.windows += 1
	var f := _facing(b.position.z)
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	var mb := _mb(c, false)
	var white := Palette.color("blanco_nordico")
	mb.add_box(Vector3(b.size.x, b.size.y, 0.03), c, Palette.color("azul_noche"))
	mb.add_box(Vector3(b.size.x + 0.14, 0.08, 0.07), c + Vector3(0, b.size.y * 0.5 + 0.04, f * 0.02), white)
	mb.add_box(Vector3(b.size.x + 0.18, 0.07, 0.12), c + Vector3(0, -b.size.y * 0.5 - 0.03, f * 0.04), white)
	for side: float in [-1.0, 1.0]:
		mb.add_box(Vector3(0.07, b.size.y + 0.08, 0.07), c + Vector3(side * (b.size.x * 0.5 + 0.035), 0, f * 0.02), white)
	mb.add_box(Vector3(0.05, b.size.y, 0.05), c + Vector3(0, 0, f * 0.03), white)
	mb.add_box(Vector3(b.size.x, 0.05, 0.05), c + Vector3(0, 0.05, f * 0.03), white)


## Puerta de madera con marco blanco, tableros y ventanita.
func _door(b: GreyboxBlock) -> void:
	b.detach_visual()
	counts.doors += 1
	var f := _facing(b.position.z)
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	var mb := _mb(c, false)
	var white := Palette.color("blanco_nordico")
	var wood := Palette.color("verde_colonial").darkened(0.2)
	mb.add_box(Vector3(b.size.x, b.size.y, 0.05), c, wood)
	for row in 2:
		mb.add_box(Vector3(b.size.x - 0.24, b.size.y * 0.3, 0.02), c + Vector3(0, -b.size.y * 0.25 + row * b.size.y * 0.38, f * 0.035), wood.lightened(0.12))
	mb.add_box(Vector3(0.36, 0.28, 0.03), c + Vector3(0, b.size.y * 0.3, f * 0.04), Palette.color("azul_noche"))
	for side: float in [-1.0, 1.0]:
		mb.add_box(Vector3(0.1, b.size.y + 0.1, 0.08), c + Vector3(side * (b.size.x * 0.5 + 0.05), 0.05, f * 0.02), white)
	mb.add_box(Vector3(b.size.x + 0.3, 0.12, 0.1), c + Vector3(0, b.size.y * 0.5 + 0.06, f * 0.03), white)
	mb.add_box(Vector3(b.size.x + 0.4, 0.15, 0.4), Vector3(c.x, 0.075, c.z + f * 0.2), Palette.color("roca"))


## Techo de la lonja: a dos aguas a lo largo, gris oscuro, con canal.
func _hall_roof(b: GreyboxBlock) -> void:
	b.detach_visual()
	var mb := _mb(b.position, true)
	var roof := Palette.color("asfalto")
	var half := b.size.z * 0.5
	var ang := atan2(b.size.y, half)
	var slope_len := Vector2(half, b.size.y).length()
	for side: float in [-1.0, 1.0]:
		var c := Vector3(b.position.x, b.position.y + b.size.y * 0.5, b.position.z + side * half * 0.5)
		mb.add_box(Vector3(b.size.x + 0.2, 0.12, slope_len + 0.1), c, roof, Vector3(side * ang, 0, 0))
	for side: float in [-1.0, 1.0]:
		mb.add_prism(Vector3(b.size.z, b.size.y, 0.1), Vector3(b.position.x + side * (b.size.x * 0.5 - 0.05), b.position.y + b.size.y * 0.5, b.position.z),
			Palette.color("blanco_nordico"), Vector3(0, PI * 0.5, 0))


## Muelle de tablas: tablas atravesadas de dos tonos parecidos (con rayas finas y oscuras se veían
## ondas a lo lejos).
func _boardwalk(b: GreyboxBlock) -> void:
	var y := b.position.y + b.size.y + 0.003
	var x0 := b.position.x - b.size.x * 0.5
	var n := int(b.size.x / 0.3)
	for i in n:
		if i % 2 == 1:
			continue
		var x := x0 + 0.3 * i + 0.15
		var c := Vector3(x, y, b.position.z)
		# Trozos de 6 m que se apagan a 18 m (con trozos de 24 m el cercano dibujaba tablas hasta
		# unos 40 m y hacían ondas), y dos tonos casi iguales.
		var key := floori(x / PLANK_CHUNK)
		if not _planks.has(key):
			_planks[key] = MeshBuilder.new()
		(_planks[key] as MeshBuilder).add_box(Vector3(0.3, 0.006, b.size.z), c, b.color.darkened(0.045 if i % 4 == 0 else 0.025))
		counts.planks += 1


## Agua del fiordo con olas (Paso 6): una superficie con un vértice cada 2 m y el sombreador de
## olas, en vez de la caja plana (el choque de la caja se queda).
func _water(b: GreyboxBlock, site: Node3D) -> void:
	b.detach_visual()
	var plane := PlaneMesh.new()
	plane.size = Vector2(b.size.x, b.size.z)
	plane.subdivide_width = int(b.size.x / 2.0)
	plane.subdivide_depth = int(b.size.z / 2.0)
	var mi := MeshInstance3D.new()
	mi.name = "Waves"
	mi.mesh = plane
	mi.material_override = ArtMaterials.waves()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = b.position + Vector3(0, b.size.y, 0)
	site.add_child(mi)

