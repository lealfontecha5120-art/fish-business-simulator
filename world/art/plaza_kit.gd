class_name PlazaKit
extends RefCounted
## Kit de la plaza de mercado (Paso 3, docs/ESTILO.md): techo de láminas de zinc con cerchas de
## hierro sobre las columnas, canales, puestos de madera con lona a rayas y flecos, cajas de madera
## llenas de frutas y verduras, zócalo de baldosa y ventanas altas en los muros del fondo y el
## letrero de la plaza. Toma los bloques de la escena (techos, muros, puestos) y cambia su dibujo:
## el choque de cada bloque se queda igual. Todo se une en mallas por trozos de 24 m; solo el techo
## y sus cerchas proyectan sombra (lo de abajo ya está a la sombra del techo).

const CHUNK := 24.0
## Dónde va el letrero de la plaza en cada muro del fondo (metros desde la mitad del muro).
const SIGN_OFFSET := 5.0
## Lo que hay en cada caja, según el color que tenía en la escena: nombre y dos colores de la
## paleta (los de la interfaz se guardan para lo que se puede usar).
const PRODUCE := {
	"follaje_claro": ["limon", "verde_limon", "follaje_claro"],
	"madera_clara": ["papa", "madera_clara", "adoquin"],
	"lila": ["cebolla", "lila", "rosa_colonial"],
	"dorado_moneda": ["platano", "ocre", "verde_limon"],
	"naranja_pez": ["naranja", "terracota", "ocre"],
	"teja": ["tomate", "teja", "coral"],
	"cal_blanca": ["yuca", "tierra", "madera_clara"],
}

## Piezas agregadas (para las pruebas).
var counts := {"roofs": 0, "trusses": 0, "stalls": 0, "crates": 0, "windows": 0}
var _cast := {}
var _flat := {}
var _rng := RandomNumberGenerator.new()
## Columnas de la escena: se dibujan hasta debajo de la cercha (antes la atravesaban y con la
## ménsula hacían una cruz oscura sobre el techo).
var _column_blocks: Array[GreyboxBlock] = []


func decorate(site: Node3D) -> void:
	_rng.seed = 1903
	var buildings := site.get_node_or_null("Buildings")
	if buildings:
		var columns: Array[float] = []
		for child in buildings.get_children():
			var b := child as GreyboxBlock
			if b == null:
				continue
			var n := String(b.name)
			if n.begins_with("ColumnN"):
				columns.append(b.position.x)
			if n.begins_with("Column"):
				_column_blocks.append(b)
		for child in buildings.get_children():
			var b := child as GreyboxBlock
			if b == null:
				continue
			var n := String(b.name)
			if n.begins_with("Roof"):
				_roof(b, columns)
			elif n.begins_with("BackWall"):
				_back_wall(b, site)
	var stalls := site.get_node_or_null("Stalls")
	if stalls:
		for child in stalls.get_children():
			var b := child as GreyboxBlock
			if b == null:
				continue
			var n := String(b.name)
			if n.ends_with("Counter"):
				_counter(b)
			elif n.contains("Box"):
				_crate(b)
			elif n.ends_with("Awning"):
				_awning(b)
	var holder := Node3D.new()
	holder.name = "PlazaKit"
	site.add_child(holder)
	for key: Vector2i in _cast:
		var mi := (_cast[key] as MeshBuilder).commit_to(holder, "Roof_%d_%d" % [key.x, key.y])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for key: Vector2i in _flat:
		var mi := (_flat[key] as MeshBuilder).commit_to(holder, "Stalls_%d_%d" % [key.x, key.y])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Afuera, por los arcos del final del pasillo (G6): una calle con casas de colores (antes se veía una
	# pared pálida y plana).
	var outside := MeshBuilder.new()
	for side: float in [-1.0, 1.0]:
		_outside_street(outside, side)
	var om := outside.commit_to(holder, "Outside")
	om.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Lonas de los puestos, con el material que se mece con el viento (G6: antes quedaban quietas).
	for key: Vector2i in _cloth:
		var mi := (_cloth[key] as MeshBuilder).commit_to(holder, "Awnings_%d_%d" % [key.x, key.y], ArtMaterials.canvas())
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Lonas de los puestos por trozo de plaza (G6): van en su malla con el material que se mece.
var _cloth := {}


func _cloth_mb(at: Vector3) -> MeshBuilder:
	var key := Vector2i(floori(at.x / CHUNK), floori(at.z / CHUNK))
	if not _cloth.has(key):
		_cloth[key] = MeshBuilder.new()
	return _cloth[key]


## Lo que se ve por el arco de un extremo (`side` -1 oeste, 1 este): la calle de afuera (andén y calzada) y
## una fila de casas de 2 y 3 pisos con ventanas, puertas y tejado, de los colores de las fachadas. Solo se
## ve por el arco: no tiene choque (nadie llega allá).
func _outside_street(mb: MeshBuilder, side: float) -> void:
	var x0 := side * 42.6
	var facades: Array[String] = ["crema", "ocre", "coral", "rosa_colonial", "azul_cielo", "menta", "terracota", "lila"]
	mb.add_box(Vector3(24.0, 0.1, 34.0), Vector3(x0 + side * 12.0, -0.06, 3.0), Palette.color("asfalto"))
	mb.add_box(Vector3(3.0, 0.16, 34.0), Vector3(x0 + side * 1.5, 0.0, 3.0), Palette.color("acera"))
	for k in 6:
		mb.add_box(Vector3(0.25, 0.012, 2.2), Vector3(x0 + side * 9.0, 0.0, -10.0 + k * 5.6), Palette.color("cal_blanca"))
	var z := -13.0
	var i := 0
	while z < 19.0:
		var w := _rng.randf_range(5.0, 7.5)
		var floors := 3 if i % 3 == 1 else 2
		var h := floors * 3.0
		var face_x := x0 + side * 16.0
		var color := Palette.color(facades[(i + (3 if side > 0 else 0)) % facades.size()])
		var cx := face_x + side * 4.0
		mb.add_box(Vector3(8.0, h, w - 0.2), Vector3(cx, h * 0.5, z + w * 0.5), color)
		# Tejado de teja que sale un poco al frente.
		mb.add_box(Vector3(8.6, 0.25, w), Vector3(cx - side * 0.3, h + 0.12, z + w * 0.5), Palette.color("teja"))
		# Puerta y ventanas en la cara que mira al mercado.
		var fx := face_x - side * 0.03
		mb.add_box(Vector3(0.06, 2.1, 0.9), Vector3(fx, 1.05, z + w * 0.3), Palette.color("madera_oscura"))
		for f in floors:
			for c in 2:
				if f == 0 and c == 0:
					continue
				var wz := z + w * (0.3 + 0.4 * c)
				mb.add_box(Vector3(0.06, 1.0, 1.1), Vector3(fx, 1.5 + f * 3.0, wz), Palette.color("azul_noche"))
				mb.add_box(Vector3(0.08, 0.08, 1.2), Vector3(fx - side * 0.02, 0.97 + f * 3.0, wz), Palette.color("cal_blanca"))
		z += w
		i += 1


func _mb(at: Vector3, casts: bool) -> MeshBuilder:
	var key := Vector2i(floori(at.x / CHUNK), floori(at.z / CHUNK))
	var builders := _cast if casts else _flat
	if not builders.has(key):
		builders[key] = MeshBuilder.new()
	return builders[key]


## Techo de zinc inclinado (alto contra el muro del fondo, bajo hacia el pasillo), con las
## láminas onduladas, correas, una cercha de hierro sobre cada columna y la canal al borde.
func _roof(b: GreyboxBlock, columns: Array[float]) -> void:
	b.detach_visual()
	counts.roofs += 1
	var zinc := Palette.color("zinc")
	var iron := Palette.color("hierro")
	var x0 := b.position.x - b.size.x * 0.5
	var x1 := b.position.x + b.size.x * 0.5
	var z_near := b.position.z - b.size.z * 0.5
	var z_far := b.position.z + b.size.z * 0.5
	# El lado del pasillo es el que queda más cerca de la mitad de la plaza (z = 3).
	var aisle_z := z_far if absf(z_far - 3.0) < absf(z_near - 3.0) else z_near
	var wall_z := z_near if aisle_z == z_far else z_far
	var low := b.position.y + 0.05
	var high := b.position.y + 0.75
	var depth := absf(wall_z - aisle_z) + 0.3
	var mid_z := (wall_z + aisle_z) * 0.5 + signf(aisle_z - wall_z) * 0.15
	var mid_y := (low + high) * 0.5 + 0.12
	var slope := atan2(high - low, absf(wall_z - aisle_z)) * signf(aisle_z - wall_z)
	var rot := Vector3(slope, 0, 0)
	var x := x0
	while x < x1 - 0.01:
		var w := minf(CHUNK * 0.5, x1 - x)
		var c := Vector3(x + w * 0.5, mid_y, mid_z)
		var mb := _mb(c, true)
		mb.add_box(Vector3(w, 0.04, depth), c, zinc, rot)
		# Ondas de la lámina (cada 30 cm).
		var k := x + 0.15
		while k < x + w:
			mb.add_box(Vector3(0.06, 0.035, depth), Vector3(k, mid_y + 0.035, mid_z), zinc.lightened(0.12), rot)
			k += 0.3
		x += w
	# Correas a lo largo del techo y canal en el borde bajo.
	for t in [0.15, 0.5, 0.85]:
		var z := lerpf(wall_z, aisle_z, t)
		var y := lerpf(high, low, t) - 0.08
		_long_box(x0, x1, Vector3(0, y, z), Vector3(0, 0.1, 0.08), iron)
	_long_box(x0, x1, Vector3(0, low - 0.02, aisle_z + signf(aisle_z - wall_z) * 0.12), Vector3(0, 0.14, 0.18), zinc.darkened(0.2))
	# Cerchas sobre las columnas (y en los extremos).
	var xs := columns.duplicate()
	xs.append(x0 + 0.3)
	xs.append(x1 - 0.3)
	for cx: float in xs:
		counts.trusses += 1
		var mb := _mb(Vector3(cx, 0, mid_z), true)
		var chord_y := low - 0.15
		mb.add_box(Vector3(0.1, 0.12, absf(wall_z - aisle_z)), Vector3(cx, chord_y, (wall_z + aisle_z) * 0.5), iron)
		mb.add_box(Vector3(0.1, 0.1, depth - 0.2), Vector3(cx, mid_y - 0.12, mid_z), iron, rot)
		# Diagonales y montantes entre los dos cordones.
		for i in 5:
			var t := (float(i) + 0.5) / 5.0
			var z := lerpf(wall_z, aisle_z, t)
			var top_y := lerpf(high, low, t) - 0.1
			var h := top_y - chord_y
			mb.add_box(Vector3(0.06, h, 0.06), Vector3(cx, chord_y + h * 0.5, z), iron)
			if i < 4:
				var z2 := lerpf(wall_z, aisle_z, (float(i) + 1.5) / 5.0)
				var len := Vector2(z2 - z, h).length()
				var ang := atan2(h, z2 - z)
				mb.add_box(Vector3(0.05, 0.05, len), Vector3(cx, chord_y + h * 0.5, (z + z2) * 0.5), iron, Vector3(-ang, 0, 0))
	# Columnas del pasillo: terminan bajo la cercha, con un capitel.
	var chord := low - 0.15
	for cb in _column_blocks:
		if absf(cb.position.z - aisle_z) > 1.5 or cb.position.y + cb.size.y < chord - 0.25:
			continue
		cb.detach_visual()
		var h := chord - 0.18 - cb.position.y
		var mb := _mb(cb.position, true)
		mb.add_box(Vector3(cb.size.x, h, cb.size.z), cb.position + Vector3(0, h * 0.5, 0), cb.color)
		mb.add_box(Vector3(cb.size.x + 0.12, 0.1, cb.size.z + 0.12), cb.position + Vector3(0, h + 0.05, 0), cb.color.darkened(0.1))
		mb.add_box(Vector3(0.08, 0.1, 0.08), cb.position + Vector3(0, h + 0.13, 0), iron)


func _long_box(x0: float, x1: float, at: Vector3, size: Vector3, color: Color) -> void:
	var x := x0
	while x < x1 - 0.01:
		var w := minf(CHUNK * 0.5, x1 - x)
		var c := Vector3(x + w * 0.5, at.y, at.z)
		_mb(c, true).add_box(Vector3(w, size.y, size.z), c, color)
		x += w


## Muro del fondo: zócalo de baldosa, ventanas altas con reja cada 5 m y el letrero de la plaza.
func _back_wall(b: GreyboxBlock, site: Node3D) -> void:
	var face := -1.0 if b.position.z > 3.0 else 1.0
	var z := b.position.z + face * (b.size.z * 0.5 + 0.02)
	var x0 := b.position.x - b.size.x * 0.5
	var x1 := b.position.x + b.size.x * 0.5
	# Zócalo de baldosa a cuadros (dos filas), en azul claro: el añil era lo más fuerte de la vista.
	var tile_a := Palette.color("azul_cielo")
	var tile_b := Palette.color("cal_blanca")
	var x := x0
	var i := 0
	while x < x1 - 0.01:
		for row in 2:
			var c := Vector3(x + 0.3, 0.3 + row * 0.6, z)
			_mb(c, false).add_box(Vector3(0.6, 0.6, 0.02), c, tile_a if (i + row) % 2 == 0 else tile_b)
		x += 0.6
		i += 1
	_long_flat(x0, x1, Vector3(0, 1.22, z + face * 0.01), Vector3(0, 0.05, 0.03), Palette.color("madera_oscura"))
	# Ventanas altas (bajo el techo), cada 5 m, con marco y reja.
	# El letrero va entre dos columnas (a 5 m de la mitad), donde ninguna lo tapa.
	var sign_x := b.position.x + SIGN_OFFSET
	x = x0 + 2.5
	while x < x1 - 2.0:
		if absf(x - sign_x) > 4.0:
			var c := Vector3(x, 3.6, z)
			var mb := _mb(c, false)
			mb.add_box(Vector3(1.5, 0.8, 0.03), c, Palette.color("azul_noche"))
			mb.add_box(Vector3(1.6, 0.08, 0.06), c + Vector3(0, 0.44, face * 0.02), Palette.color("verde_colonial"))
			mb.add_box(Vector3(1.6, 0.08, 0.06), c + Vector3(0, -0.44, face * 0.02), Palette.color("verde_colonial"))
			for k in 6:
				mb.add_box(Vector3(0.025, 0.8, 0.03), c + Vector3(-0.625 + k * 0.25, 0, face * 0.03), Palette.color("hierro"))
			counts.windows += 1
		x += 5.0
	# Letrero pintado de la plaza en la mitad del muro.
	var board := Vector3(sign_x, 3.55, z + face * 0.03)
	_mb(board, false).add_box(Vector3(6.0, 1.0, 0.04), board, Palette.color("verde_colonial"))
	# Filetes ocre (el dorado de la interfaz se guarda para lo que se puede usar, D-137).
	_mb(board, false).add_box(Vector3(6.2, 0.08, 0.06), board + Vector3(0, 0.52, 0), Palette.color("ocre"))
	_mb(board, false).add_box(Vector3(6.2, 0.08, 0.06), board + Vector3(0, -0.52, 0), Palette.color("ocre"))
	var label := Label3D.new()
	label.name = "PlazaSign"
	label.text = "PLAZA DE MERCADO"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.modulate = Palette.color("cal_blanca")
	label.position = board + Vector3(0, 0, face * 0.04)
	label.rotation.y = 0.0 if face > 0 else PI
	label.shaded = true
	ArtText.apply(label, ArtText.Size.SIGN, 5.6)
	label.outline_size = 0
	label.set_meta(&"art_text_done", true)
	label.set_meta(&"painted", true)
	site.add_child(label)


func _long_flat(x0: float, x1: float, at: Vector3, size: Vector3, color: Color) -> void:
	var x := x0
	while x < x1 - 0.01:
		var w := minf(CHUNK * 0.5, x1 - x)
		var c := Vector3(x + w * 0.5, at.y, at.z)
		_mb(c, false).add_box(Vector3(w, size.y, size.z), c, color)
		x += w


## Mostrador de madera: tablas al frente, travesaño y cubierta gruesa.
func _counter(b: GreyboxBlock) -> void:
	b.detach_visual()
	counts.stalls += 1
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	var mb := _mb(c, false)
	var wood := Palette.color("madera_clara")
	var dark := Palette.color("madera_oscura")
	mb.add_box(b.size - Vector3(0.06, 0.06, 0.06), c - Vector3(0, 0.03, 0), wood.darkened(0.1))
	mb.add_box(Vector3(b.size.x + 0.08, 0.06, b.size.z + 0.08), b.position + Vector3(0, b.size.y - 0.03, 0), dark)
	# Tablas verticales en las dos caras largas (con rendija oscura entre ellas).
	var n := int(b.size.x / 0.3)
	for side: float in [-1.0, 1.0]:
		var z := b.position.z + side * (b.size.z * 0.5 - 0.01)
		for i in n:
			var px := b.position.x - b.size.x * 0.5 + 0.15 + i * 0.3
			mb.add_box(Vector3(0.27, b.size.y - 0.12, 0.03), Vector3(px, b.size.y * 0.5 - 0.03, z), wood if i % 2 == 0 else wood.lightened(0.06))
		mb.add_box(Vector3(b.size.x, 0.08, 0.04), Vector3(b.position.x, 0.12, z + side * 0.01), dark)


## Caja de madera llena de frutas o verduras (según el color que tenía la caja).
func _crate(b: GreyboxBlock) -> void:
	b.detach_visual()
	counts.crates += 1
	var c := b.position
	var mb := _mb(c, false)
	var wood := Palette.color("madera_clara").lightened(0.08)
	var w := b.size.x
	var d := b.size.z
	var h := b.size.y
	# Cajón: fondo y cuatro lados de listones.
	mb.add_box(Vector3(w, 0.03, d), c + Vector3(0, 0.015, 0), wood.darkened(0.15))
	for side: float in [-1.0, 1.0]:
		for k in 2:
			var y := 0.05 + k * 0.1
			mb.add_box(Vector3(w, 0.07, 0.025), c + Vector3(0, y, side * (d * 0.5 - 0.0125)), wood)
			mb.add_box(Vector3(0.025, 0.07, d), c + Vector3(side * (w * 0.5 - 0.0125), y, 0), wood)
	# El producto: un montón que sobresale del borde de la caja (se lee desde el pasillo) y unas
	# pocas piezas encima. Pocas caras: son 84 cajas y casi siempre se ven de lejos.
	var kind := _produce_of(b.color)
	var produce: Array = PRODUCE.get(kind, PRODUCE["madera_clara"])
	var name: String = produce[0]
	var main := Palette.color(produce[1])
	var second := Palette.color(produce[2])
	mb.add_sphere(1.0, c + Vector3(0, 0.17, 0), main.darkened(0.08), Vector3(w * 0.47, 0.11, d * 0.47), 8, 4)
	var pieces := 5
	for i in pieces:
		var ang := TAU * (i + _rng.randf_range(-0.2, 0.2)) / pieces
		var p := c + Vector3(cos(ang) * w * 0.22, 0.25 + _rng.randf_range(0.0, 0.02), sin(ang) * d * 0.22)
		var col := main if i % 2 == 0 else second
		match name:
			"platano", "yuca":
				# Alargados y acostados (racimo o raíz).
				mb.add_sphere(1.0, p, col, Vector3(0.12, 0.035, 0.04), 6, 3)
			_:
				mb.add_sphere(0.065, p, col, Vector3(1.0, 0.85, 1.0), 6, 3)


func _produce_of(c: Color) -> String:
	var best := "madera_clara"
	var dist := INF
	for id: String in PRODUCE:
		var pc := Palette.color(id)
		var dd := Vector3(pc.r - c.r, pc.g - c.g, pc.b - c.b).length()
		if dd < dist:
			dist = dd
			best = id
	return best


## Lona del puesto: inclinada, a rayas (su color y cal blanca), con flecos al frente y dos
## parales de madera.
## Color de la lona: el de la escena, salvo los de la interfaz (turquesa, dorado y naranja se
## guardan para lo que se puede usar, D-137), que pasan a uno parecido de la decoración.
static func _awning_color(c: Color) -> Color:
	var swaps := {"turquesa": "azul_cielo", "dorado_moneda": "ocre", "naranja_pez": "terracota"}
	for id: String in swaps:
		var pc := Palette.color(id)
		if absf(pc.r - c.r) + absf(pc.g - c.g) + absf(pc.b - c.b) < 0.03:
			return Palette.color(swaps[id])
	return c


func _awning(b: GreyboxBlock) -> void:
	b.detach_visual()
	var c := b.position + Vector3(0, b.size.y * 0.5, 0)
	var mb := _mb(c, false)
	var cloth := _cloth_mb(c)
	var color := _awning_color(b.color)
	var white := Palette.color("cal_blanca")
	# El frente (lado del pasillo) es el que queda más cerca de la mitad de la plaza (z = 3).
	var front := 1.0 if c.z < 3.0 else -1.0
	var slope := -0.16 * front
	var stripes := 7
	var sw := b.size.x / stripes
	for i in stripes:
		var x := c.x - b.size.x * 0.5 + sw * (i + 0.5)
		cloth.add_box(Vector3(sw, 0.02, b.size.z), Vector3(x, c.y + 0.08, c.z), color if i % 2 == 0 else white, Vector3(slope, 0, 0))
	# Flecos (triángulos colgando del borde del frente).
	var edge_z := c.z + front * b.size.z * 0.5
	var edge_y := c.y + 0.08 - 0.16 * b.size.z * 0.5
	var n := int(b.size.x / 0.3)
	for i in n:
		var x := c.x - b.size.x * 0.5 + 0.15 + i * 0.3
		cloth.add_prism(Vector3(0.24, 0.12, 0.015), Vector3(x, edge_y - 0.06, edge_z), color if (i / 2) % 2 == 0 else white,
			Vector3(PI, 0, 0))
	# Parales: salen de las esquinas del mostrador (dentro de su choque: nadie los atraviesa).
	var counter := b.get_parent().get_node_or_null(String(b.name).replace("Awning", "Counter")) as GreyboxBlock
	if counter:
		for side: float in [-1.0, 1.0]:
			var px := counter.position.x + side * (counter.size.x * 0.5 - 0.05)
			var pz := counter.position.z + front * (counter.size.z * 0.5 - 0.05)
			var y0 := counter.position.y + counter.size.y
			mb.add_box(Vector3(0.05, edge_y - y0, 0.05), Vector3(px, (edge_y + y0) * 0.5, pz), Palette.color("madera_oscura"))
