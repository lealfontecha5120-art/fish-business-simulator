class_name FacadeKit
extends RefCounted
## Kit de fachadas propio del barrio (docs/ESTILO.md 4): zócalo, ventanas con reja y postigos,
## puertas de madera con marco, aleros de teja con canecillos, balcones con baranda, cornisas,
## tanques de agua y varillas en las terrazas, letreros pintados a mano y toldos de lona.
## Toma los bloques de las casas (GreyboxBlock del nodo "Buildings" con nombre House...) y les
## agrega los detalles en la cara que da a la calle. Todo se une en una malla por trozo de 24 m,
## en material mate y con sombra: los marcos y alféizares dejan su sombra en la pared (sin ella las
## ventanas parecían calcomanías) y una sola malla gasta lo mismo que dos (D-136). Lo que sale de
## la fachada a la altura de la gente tiene choque.
## Medidas de la tabla de escala (ArtScale): pisos de 3 m, ventanas de 1,2 x 1,0 a 0,9 m.

const CHUNK := 24.0
## Colores del zócalo, la carpintería y los toldos (ids de la paleta).
const BASE_COLORS: Array[String] = ["verde_colonial", "azul_anil", "teja", "madera_oscura", "terracota"]
const FRAME_COLORS: Array[String] = ["cal_blanca", "verde_colonial", "azul_anil", "madera_oscura"]
## (El naranja, el dorado y el turquesa de la interfaz se guardan para lo que se puede usar.)
const AWNING_COLORS: Array[String] = ["verde_colonial", "azul_anil", "teja", "coral", "lila"]
const DOOR_COLORS: Array[String] = ["madera_oscura", "madera_clara", "verde_colonial", "azul_anil"]
## Letreros pintados a mano de las tiendas del barrio (nombres de lugar: no se traducen).
const SHOP_NAMES: Array[String] = ["MISCELÁNEA", "PANADERÍA", "DROGUERÍA", "FRUVER", "PELUQUERÍA", "TIENDA",
	"CERRAJERÍA", "PAPELERÍA"]

## Nombre propio de cada tienda, en la línea de abajo del letrero (nombres inventados, con sabor
## de Bucaramanga: la carrera 33, el barrio San Francisco, el cañón del Chicamocha).
const SHOP_OWNERS: Array[String] = ["La 33", "La Espiga", "San Francisco", "La Cosecha", "Yuli Estilos", "Don Pacho",
	"El Llavero", "Chicamocha"]
## Más pisos de los que se dibujan (el barrio tiene casas de 1 a 3 pisos).
var max_storeys := 3

## Piezas agregadas (para las pruebas): casas, ventanas, puertas, letreros, toldos, balcones.
var counts := {"houses": 0, "windows": 0, "doors": 0, "signs": 0, "awnings": 0, "balconies": 0}
## Pisos de cada casa con ventanas (por nombre) y cuántos de los pisos de arriba quedaron con
## ventanas (las casas angostas no cuentan: no les caben).
var storeys_of := {}
var upper_rows_of := {}
## Zonas (x/z) tapadas por otras fachadas (el local en venta, la ferretería): ahí no se ponen
## ventanas, puertas, letreros ni toldos.
var exclude: Array[Rect2] = []
var _builders := {}
## Altura de la acera: las medidas de la fachada (puertas de 2,1 m, antepechos de 0,9 m) se toman
## desde ahí, no desde el pie de la casa.
var base_y := 0.0
## Lona de los toldos (con el material que se mece con el viento).
## Toldos (se mecen con el viento), en trozos de CHUNK metros como el resto: lo que no se ve no se dibuja.
var _awnings := {}
var _collision_root: StaticBody3D
var _rng := RandomNumberGenerator.new()
## Orden de los nombres de las tiendas (barajado con semilla fija) y cuántas van: cada tienda de la
## zona lleva un nombre distinto (con el número de la casa se repetían y la mitad nunca salía).
var _name_order: Array[int] = []
var _shops := 0


## Decora las casas de `site` (las que cuelgan de su nodo "Buildings"). `street_z` es la mitad
## de la calle: las casas con z menor miran hacia +Z y las de z mayor hacia -Z.
func decorate(site: Node3D, street_z := 0.0) -> void:
	var buildings := site.get_node_or_null("Buildings")
	if buildings == null:
		return
	_rng.seed = 2611
	_shuffle_names()
	base_y = _sidewalk_top(site)
	_collision_root = StaticBody3D.new()
	_collision_root.name = "FacadeCollision"
	site.add_child(_collision_root)
	var doors := {}
	for child in buildings.get_children():
		if child is GreyboxBlock and String(child.name).begins_with("Door"):
			doors[child.name] = child
	var index := 0
	for child in buildings.get_children():
		var house := child as GreyboxBlock
		if house == null or not String(house.name).begins_with("House"):
			continue
		var facing := 1.0 if house.position.z < street_z else -1.0
		var door: GreyboxBlock = doors.get(String(house.name).replace("House", "Door"))
		_house(house, facing, door, index)
		index += 1
	# Casas a las que les falta una fila de ventanas en algún piso de arriba (debe ser 0).
	var missing := 0
	for house_name: StringName in storeys_of:
		if int(upper_rows_of[house_name]) < int(storeys_of[house_name]) - 1:
			missing += 1
	counts["upper_rows_missing"] = missing
	var holder := Node3D.new()
	holder.name = "FacadeKit"
	site.add_child(holder)
	for key: Vector2i in _builders:
		var mi := (_builders[key] as MeshBuilder).commit_to(holder, "Facades_%d_%d" % [key.x, key.y])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# Toldos de lona aparte: se mecen con el viento (Paso 6).
	for key: Vector2i in _awnings:
		(_awnings[key] as MeshBuilder).commit_to(holder, "Awnings_%d_%d" % [key.x, key.y], ArtMaterials.canvas()).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func _mb(at: Vector3) -> MeshBuilder:
	var key := Vector2i(floori(at.x / CHUNK), floori(at.z / CHUNK))
	if not _builders.has(key):
		_builders[key] = MeshBuilder.new()
	return _builders[key]


## Lo más alto de las aceras de la zona (0 si no hay).
static func _sidewalk_top(site: Node3D) -> float:
	var top := 0.0
	var ground := site.get_node_or_null("Ground")
	if ground:
		for child in ground.get_children():
			var b := child as GreyboxBlock
			if b and String(b.name).begins_with("Sidewalk"):
				top = maxf(top, b.position.y + b.size.y)
	return top


## Baraja los nombres de las tiendas con su propio azar (semilla fija: siempre el mismo reparto).
func _shuffle_names() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	_name_order.clear()
	for i in SHOP_NAMES.size():
		_name_order.append(i)
	for i in range(_name_order.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t := _name_order[i]
		_name_order[i] = _name_order[j]
		_name_order[j] = t
	_shops = 0


func _pick(ids: Array[String]) -> Color:
	return Palette.color(ids[_rng.randi() % ids.size()])


## Caja en coordenadas de la fachada: x a lo largo de la fachada, y hacia arriba, z hacia la calle
## (0 = pared). `basis` gira lo local a lo del mundo.
## Todo el kit va en material mate (una sola parte por malla = menos llamadas de dibujo); `_kind`
## queda por si alguna pieza vuelve a necesitar brillo.
func _box(mb: MeshBuilder, origin: Vector3, basis: Basis, size: Vector3, local: Vector3, color: Color,
		_kind := ArtMaterials.Kind.MATTE) -> void:
	var box := BoxMesh.new()
	box.size = size
	mb.add(box, Transform3D(basis, origin + basis * local), color)


func _solid(origin: Vector3, basis: Basis, size: Vector3, local: Vector3) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.transform = Transform3D(basis, origin + basis * local)
	_collision_root.add_child(shape)


## ¿El punto local x de esta fachada queda tapado por otra (local en venta, ferretería)?
func _hidden(origin: Vector3, basis: Basis, x: float, half_width := 0.6) -> bool:
	for r in exclude:
		for dx in [-half_width, half_width]:
			var p := origin + basis * Vector3(x + dx, 0, 0)
			if r.has_point(Vector2(p.x, p.z)):
				return true
	return false


func _house(house: GreyboxBlock, facing: float, door: GreyboxBlock, index: int) -> void:
	counts.houses += 1
	var size := house.size
	var width := size.x
	# Las medidas van desde la acera (las casas arrancan debajo de ella).
	var height := size.y - base_y
	# Origen: centro de la cara que da a la calle, a la altura de la acera. +Z local = hacia la calle.
	var basis := Basis.IDENTITY if facing > 0.0 else Basis(Vector3.UP, PI)
	var origin := house.position + Vector3(0, base_y, facing * size.z * 0.5)
	var mb := _mb(origin)
	var trim := _pick(FRAME_COLORS)
	# Pisos: se cuentan con el alto de la casa (una de 9 m tiene 3 pisos aunque arranque debajo de
	# la acera; contando desde la acera perdía el de arriba).
	var storeys := clampi(floori((size.y + 0.3) / ArtScale.STOREY), 1, max_storeys)
	# Una casa muy angosta (un relleno entre dos casas) solo lleva zócalo y cornisa: las ventanas,
	# los balcones y el tanque no le caben.
	var narrow := width < 2.0
	var shop := index % 4 in [1, 2] and width >= 6.0 and not _hidden(origin, basis, 0.0, width * 0.5)
	# Zócalo (franja de abajo, de otro color, como en las casas colombianas).
	var base_color := _pick(BASE_COLORS)
	_box(mb, origin, basis, Vector3(width, 0.7, 0.04), Vector3(0, 0.35, 0.02), base_color)
	# Cornisa arriba y, a veces, alero de teja.
	if index % 2 == 0 and height <= 7.5 and not narrow:
		_eave(mb, origin, basis, width, height)
	else:
		_box(mb, origin, basis, Vector3(width + 0.1, 0.18, 0.12), Vector3(0, height - 0.09, 0.06), Palette.color("cal_blanca"))
		if not narrow:
			_roof_props(house, mb, index)
	if narrow:
		# La puerta vieja deja de dibujarse (su choque se queda); si cabe, va la de madera.
		if door:
			door.detach_visual()
			var door_w := door.size.x if door.size.x > door.size.z else door.size.z
			if door_w <= width - 0.3:
				_door(mb, origin, basis, (door.position.x - house.position.x) * facing, door_w, false)
		return
	storeys_of[house.name] = storeys
	upper_rows_of[house.name] = 0
	# Franjas entre pisos.
	for s in range(1, storeys):
		_box(mb, origin, basis, Vector3(width, 0.12, 0.06), Vector3(0, s * ArtScale.STOREY, 0.03), trim)
	# Puerta (el bloque viejo deja de dibujarse; su choque se queda).
	var door_x := 0.0
	if door:
		door_x = (door.position.x - house.position.x) * facing
		if not _hidden(origin, basis, door_x):
			door.detach_visual()
			_door(mb, origin, basis, door_x, door.size.x if door.size.x > door.size.z else door.size.z, shop)
	# Ventanas: en la planta baja a los lados de la puerta; arriba repartidas. Detrás de cada
	# balcón va una puerta-ventana. En las tiendas no hay balcón en el segundo piso: caería sobre
	# el letrero.
	for s in storeys:
		var sill := s * ArtScale.STOREY + ArtScale.WINDOW_SILL
		if sill + ArtScale.WINDOW_SIZE.y > height - 0.3:
			break
		var slots := _window_slots(width, door_x if s == 0 else INF)
		if s > 0 and slots.size() > 0:
			upper_rows_of[house.name] = int(upper_rows_of[house.name]) + 1
		var balcony_x := INF
		if s >= 1 and slots.size() > 0 and (index + s) % 2 == 0 and not (shop and s == 1):
			balcony_x = slots[slots.size() / 2]
		for x in slots:
			if x == balcony_x:
				_balcony_door(mb, origin, basis, x, s * ArtScale.STOREY, trim)
			elif s > 0 or not _hidden(origin, basis, x):
				_window(mb, origin, basis, x, sill, trim, s == 0)
		if balcony_x != INF:
			_balcony(mb, origin, basis, balcony_x, s * ArtScale.STOREY)
	# Tiendas: letrero pintado y toldo de lona sobre la planta baja.
	if shop:
		_shop_front(house, mb, origin, basis, width, door_x, index)


## Puerta-ventana de un balcón: vidrio hasta el piso, marco y travesaño.
func _balcony_door(mb: MeshBuilder, origin: Vector3, basis: Basis, x: float, floor_y: float, frame: Color) -> void:
	counts.windows += 1
	var w := 1.0
	var h := 2.1
	var cy := floor_y + 0.12 + h * 0.5
	_box(mb, origin, basis, Vector3(w, h, 0.02), Vector3(x, cy, 0.01), Palette.color("azul_noche"))
	for side in [-1.0, 1.0]:
		_box(mb, origin, basis, Vector3(0.08, h + 0.08, 0.06), Vector3(x + side * (w * 0.5 + 0.04), cy, 0.03), frame)
	_box(mb, origin, basis, Vector3(w + 0.16, 0.08, 0.06), Vector3(x, cy + h * 0.5 + 0.04, 0.03), frame)
	_box(mb, origin, basis, Vector3(0.05, h, 0.05), Vector3(x, cy, 0.04), frame)
	_box(mb, origin, basis, Vector3(w, 0.05, 0.05), Vector3(x, cy + h * 0.15, 0.04), frame)


## Posiciones de las ventanas a lo largo de la fachada, sin chocar con la puerta.
func _window_slots(width: float, door_x: float) -> Array[float]:
	var out: Array[float] = []
	var count := maxi(1, floori((width - 0.6) / 2.4))
	for i in count:
		var x := -width * 0.5 + width * (i + 0.5) / count
		if absf(x - door_x) < 1.3:
			continue
		out.append(x)
	return out


func _window(mb: MeshBuilder, origin: Vector3, basis: Basis, x: float, sill: float, frame: Color, ground: bool) -> void:
	counts.windows += 1
	var w := ArtScale.WINDOW_SIZE.x
	var h := ArtScale.WINDOW_SIZE.y
	var cy := sill + h * 0.5
	# Vidrio oscuro con reflejo (se ve el interior en sombra), marco y alféizar.
	_box(mb, origin, basis, Vector3(w, h, 0.02), Vector3(x, cy, 0.01), Palette.color("azul_noche"), ArtMaterials.Kind.VARNISH)
	for side in [-1.0, 1.0]:
		_box(mb, origin, basis, Vector3(0.08, h + 0.16, 0.06), Vector3(x + side * (w * 0.5 + 0.04), cy, 0.03), frame)
	_box(mb, origin, basis, Vector3(w + 0.16, 0.08, 0.06), Vector3(x, sill + h + 0.04, 0.03), frame)
	_box(mb, origin, basis, Vector3(w + 0.24, 0.06, 0.12), Vector3(x, sill - 0.03, 0.06), frame)
	# Reja de hierro (barras verticales y dos horizontales); en la planta baja, siempre.
	if ground or _rng.randf() < 0.4:
		var iron := Palette.color("hierro")
		for i in 6:
			var bx := x - w * 0.5 + w * (i + 0.5) / 6.0
			_box(mb, origin, basis, Vector3(0.022, h, 0.022), Vector3(bx, cy, 0.07), iron, ArtMaterials.Kind.STEEL)
		for hy in [sill + 0.12, sill + h - 0.12]:
			_box(mb, origin, basis, Vector3(w, 0.022, 0.022), Vector3(x, hy, 0.07), iron, ArtMaterials.Kind.STEEL)
	elif _rng.randf() < 0.5:
		# Postigos de madera abiertos a los lados.
		var wood := Palette.color("verde_colonial")
		for side in [-1.0, 1.0]:
			_box(mb, origin, basis, Vector3(w * 0.45, h, 0.03), Vector3(x + side * (w * 0.72 + 0.04), cy, 0.03), wood)


func _door(mb: MeshBuilder, origin: Vector3, basis: Basis, x: float, width: float, shop: bool) -> void:
	counts.doors += 1
	var h := ArtScale.DOOR_HEIGHT
	var frame := Palette.color("cal_blanca")
	if shop:
		# Cortina metálica de tienda (zinc con franjas) levantada a medias sobre el vidrio.
		_box(mb, origin, basis, Vector3(width, h, 0.02), Vector3(x, h * 0.5, 0.02), Palette.color("azul_noche"), ArtMaterials.Kind.VARNISH)
		_box(mb, origin, basis, Vector3(width + 0.1, 0.5, 0.05), Vector3(x, h - 0.25, 0.04), Palette.color("zinc"), ArtMaterials.Kind.STEEL)
		for i in 4:
			_box(mb, origin, basis, Vector3(width + 0.1, 0.015, 0.06), Vector3(x, h - 0.06 - i * 0.12, 0.05), Palette.color("hierro"))
	else:
		var wood := _pick(DOOR_COLORS)
		_box(mb, origin, basis, Vector3(width, h, 0.05), Vector3(x, h * 0.5, 0.025), wood, ArtMaterials.Kind.VARNISH)
		# Dos tableros en relieve y la manija.
		for py in [h * 0.3, h * 0.72]:
			_box(mb, origin, basis, Vector3(width * 0.7, h * 0.28, 0.02), Vector3(x, py, 0.06), wood.darkened(0.15), ArtMaterials.Kind.VARNISH)
		_box(mb, origin, basis, Vector3(0.04, 0.12, 0.04), Vector3(x + width * 0.36, h * 0.48, 0.08), Palette.color("ocre"), ArtMaterials.Kind.STEEL)
	# Marco alrededor del hueco.
	for side in [-1.0, 1.0]:
		_box(mb, origin, basis, Vector3(0.1, h + 0.1, 0.07), Vector3(x + side * (width * 0.5 + 0.05), (h + 0.1) * 0.5, 0.035), frame)
	_box(mb, origin, basis, Vector3(width + 0.3, 0.1, 0.07), Vector3(x, h + 0.05, 0.035), frame)


func _eave(mb: MeshBuilder, origin: Vector3, basis: Basis, width: float, height: float) -> void:
	# Alero de teja: un techo inclinado que sale 0,7 m, con canecillos de madera debajo.
	var tile := Palette.color("teja")
	var depth := 0.7
	var tilt := Basis(Vector3.RIGHT, 0.32)
	var roof := BoxMesh.new()
	roof.size = Vector3(width + 0.3, 0.1, depth + 0.2)
	mb.add(roof, Transform3D(basis * tilt, origin + basis * Vector3(0, height - 0.05, depth * 0.5 - 0.05)), tile)
	# Filas de teja (franjas un poco más oscuras).
	for i in 3:
		var row := BoxMesh.new()
		row.size = Vector3(width + 0.3, 0.03, 0.05)
		var z := 0.05 + i * 0.25
		mb.add(row, Transform3D(basis * tilt, origin + basis * Vector3(0, height + 0.01 - z * 0.33, z)), tile.darkened(0.18))
	var wood := Palette.color("madera_oscura")
	var n := maxi(2, floori(width / 0.8))
	for i in n:
		var bx := -width * 0.5 + width * (i + 0.5) / n
		_box(mb, origin, basis, Vector3(0.08, 0.1, depth * 0.9), Vector3(bx, height - 0.22, depth * 0.45), wood)


func _balcony(mb: MeshBuilder, origin: Vector3, basis: Basis, x: float, floor_y: float) -> void:
	counts.balconies += 1
	var w := 2.0
	var d := 0.6
	_box(mb, origin, basis, Vector3(w, 0.12, d), Vector3(x, floor_y + 0.06, d * 0.5), Palette.color("cal_blanca"))
	var iron := Palette.color("hierro")
	_box(mb, origin, basis, Vector3(w, 0.04, 0.04), Vector3(x, floor_y + 1.0, d - 0.02), iron, ArtMaterials.Kind.STEEL)
	for i in 11:
		var bx := x - w * 0.5 + w * i / 10.0
		_box(mb, origin, basis, Vector3(0.025, 0.88, 0.025), Vector3(bx, floor_y + 0.56, d - 0.02), iron, ArtMaterials.Kind.STEEL)
	for side in [-1.0, 1.0]:
		_box(mb, origin, basis, Vector3(0.04, 0.04, d), Vector3(x + side * w * 0.5, floor_y + 1.0, d * 0.5), iron, ArtMaterials.Kind.STEEL)


## Terraza: tanque de agua y, a veces, varillas de una segunda planta sin terminar.
func _roof_props(house: GreyboxBlock, mb: MeshBuilder, index: int) -> void:
	var top := house.position + Vector3(0, house.size.y, 0)
	var tank_pos := top + Vector3(house.size.x * 0.25 * (1.0 if index % 2 == 0 else -1.0), 0, 0)
	var tank := CylinderMesh.new()
	tank.top_radius = 0.55
	tank.bottom_radius = 0.6
	tank.height = 1.1
	tank.radial_segments = 12
	mb.add(tank, Transform3D(Basis.IDENTITY, tank_pos + Vector3(0, 0.75, 0)), Palette.color("azul_anil"))
	var stand := BoxMesh.new()
	stand.size = Vector3(1.3, 0.2, 1.3)
	mb.add(stand, Transform3D(Basis.IDENTITY, tank_pos + Vector3(0, 0.1, 0)), Palette.color("acera"))
	if index % 3 == 0:
		var rod := BoxMesh.new()
		rod.size = Vector3(0.025, 0.9, 0.025)
		for corner in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1)]:
			var base := top + Vector3(corner.x * (house.size.x * 0.5 - 0.15), 0, corner.y * (house.size.z * 0.5 - 0.15))
			for k in 3:
				mb.add(rod, Transform3D(Basis(Vector3.FORWARD, 0.04 * (k - 1)), base + Vector3(0.05 * k, 0.45, 0)),
					Palette.color("hierro"))


func _shop_front(house: GreyboxBlock, mb: MeshBuilder, origin: Vector3, basis: Basis, width: float,
		door_x: float, index: int) -> void:
	# Letrero pintado a mano sobre la puerta: tablero claro con el nombre en letras oscuras (se
	# leen con contraste de 4,5 a 1 o más; el blanco sobre azul cielo casi no se leía).
	counts.signs += 1
	var board_w := minf(width - 0.8, 4.6)
	var board_y := 3.05
	var board_id: String = ["cal_blanca", "crema", "ocre", "azul_cielo", "menta"][_rng.randi() % 5]
	var board_color := Palette.color(board_id)
	_box(mb, origin, basis, Vector3(board_w, 0.8, 0.06), Vector3(0, board_y, 0.04), board_color)
	_box(mb, origin, basis, Vector3(board_w + 0.1, 0.06, 0.08), Vector3(0, board_y - 0.43, 0.05), Palette.color("madera_oscura"))
	var label := Label3D.new()
	label.name = "ShopSign%d" % counts.signs
	var name_index := _name_order[_shops % _name_order.size()]
	_shops += 1
	label.text = SHOP_NAMES[name_index]
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	ArtText.apply(label, ArtText.Size.SIGN, board_w - 0.2)
	# Letras azul noche en todos los tableros (con azul añil, el tablero menta quedaba débil).
	label.modulate = Palette.color("azul_noche")
	label.outline_size = 0
	label.shaded = true
	label.transform = Transform3D(basis, origin + basis * Vector3(0, board_y + 0.12, 0.08))
	house.get_parent().get_parent().add_child(label)
	# Debajo, el nombre propio de la tienda en letra de indicación.
	var owner_label := Label3D.new()
	owner_label.name = "ShopOwner%d" % counts.signs
	owner_label.text = SHOP_OWNERS[name_index]
	owner_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	ArtText.apply(owner_label, ArtText.Size.HINT, board_w - 0.2)
	owner_label.modulate = Palette.color("azul_noche")
	owner_label.outline_size = 0
	owner_label.shaded = true
	owner_label.transform = Transform3D(basis, origin + basis * Vector3(0, board_y - 0.24, 0.08))
	house.get_parent().get_parent().add_child(owner_label)
	# Toldo de lona a rayas sobre la vitrina (a 2,4 m: la gente pasa por debajo).
	counts.awnings += 1
	var a := _pick(AWNING_COLORS)
	var b := Palette.color("cal_blanca")
	var depth := 1.0
	var aw := minf(width - 0.6, 4.0)
	var slope := 0.3
	var top := 2.6
	var tilt := Basis(Vector3.RIGHT, slope)
	var stripes := 8
	for i in stripes:
		var stripe := BoxMesh.new()
		stripe.size = Vector3(aw / stripes, 0.03, depth)
		var sx := -aw * 0.5 + aw * (i + 0.5) / stripes
		_awning_mb(origin).add(stripe, Transform3D(basis * tilt, origin + basis * (Vector3(sx, top, 0) + tilt * Vector3(0, 0, depth * 0.5))),
			a if i % 2 == 0 else b)
	# Faldón del toldo
	for i in stripes:
		var flap := BoxMesh.new()
		flap.size = Vector3(aw / stripes, 0.22, 0.02)
		var sx := -aw * 0.5 + aw * (i + 0.5) / stripes
		_awning_mb(origin).add(flap, Transform3D(basis, origin + basis * Vector3(sx, top - sin(slope) * depth - 0.11, cos(slope) * depth)),
			a if i % 2 == 0 else b)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(aw, 0.05, depth)
	shape.shape = box
	shape.transform = Transform3D(basis * tilt, origin + basis * (Vector3(0, top, 0) + tilt * Vector3(0, 0, depth * 0.5)))
	_collision_root.add_child(shape)


func _awning_mb(at: Vector3) -> MeshBuilder:
	var key := Vector2i(floori(at.x / CHUNK), floori(at.z / CHUNK))
	if not _awnings.has(key):
		_awnings[key] = MeshBuilder.new()
	return _awnings[key]
