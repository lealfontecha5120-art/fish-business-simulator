class_name FloridablancaKit
extends RefCounted
## Kit de Floridablanca (zona moderna, Paso 3, docs/ESTILO.md): torres de apartamentos con ventanas
## en cada piso (marcos de aluminio, placa de entrepiso y, en unas torres, balcones con baranda),
## locales con aviso en el primer piso, remates en las terrazas (tanque, antena, aire acondicionado)
## y el centro comercial con su fachada de vidrio, puertas y letrero. Reconoce las piezas de la
## escena por su forma y color, y les agrega el detalle: el choque de cada bloque se queda igual.

const CHUNK := 24.0
const STREET_Z := 10.0
## Avisos de los locales del primer piso (nombres de lugar: no se traducen).
const SHOP_NAMES: Array[String] = ["FARMACIA", "CAFÉ", "PANADERÍA", "ÓPTICA", "BANCO", "HELADERÍA"]

var counts := {"towers": 0, "windows": 0, "balconies": 0, "shops": 0}
var _cast := {}
var _flat := {}
var _rng := RandomNumberGenerator.new()


func decorate(site: Node3D) -> void:
	_rng.seed = 6161
	var buildings := site.get_node_or_null("Buildings")
	if buildings == null:
		return
	var glass := Palette.color("azul_cielo")
	var towers: Array[GreyboxBlock] = []
	var strips: Array[GreyboxBlock] = []
	for child in buildings.get_children():
		var b := child as GreyboxBlock
		if b == null:
			continue
		if _same(b.color, glass) and b.size.z <= 0.12:
			strips.append(b)
		elif b.size.y >= 8.0 and b.size.z >= 4.5 and b.size.x < 15.0:
			towers.append(b)
		elif b.size.x >= 15.0 and b.size.y >= 6.0:
			_mall(b, site)
	for i in towers.size():
		_tower(towers[i], i, site)
	for s in strips:
		if s.size.y > 2.5:
			_glass_front(s)
		else:
			_window_strip(s)
	var holder := Node3D.new()
	holder.name = "FloridablancaKit"
	site.add_child(holder)
	for key: Vector2i in _cast:
		(_cast[key] as MeshBuilder).commit_to(holder, "Towers_%d_%d" % [key.x, key.y]).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for key: Vector2i in _flat:
		(_flat[key] as MeshBuilder).commit_to(holder, "Windows_%d_%d" % [key.x, key.y]).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _same(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) < 0.03


func _mb(at: Vector3, casts: bool) -> MeshBuilder:
	var key := Vector2i(floori(at.x / CHUNK), floori(at.z / CHUNK))
	var builders := _cast if casts else _flat
	if not builders.has(key):
		builders[key] = MeshBuilder.new()
	return builders[key]


static func _facing(z: float) -> float:
	return 1.0 if z < STREET_Z else -1.0


## Franja de ventanas de un piso: marcos de aluminio cada 1,2 m, travesaño, alféizar y la placa
## del entrepiso debajo.
func _window_strip(s: GreyboxBlock) -> void:
	counts.windows += 1
	var f := _facing(s.position.z)
	var c := s.position + Vector3(0, s.size.y * 0.5, f * 0.04)
	var mb := _mb(c, false)
	var alu := Palette.color("zinc").lightened(0.15)
	var n := maxi(2, int(s.size.x / 1.2))
	var step := s.size.x / n
	for i in n + 1:
		mb.add_box(Vector3(0.06, s.size.y, 0.05), c + Vector3(-s.size.x * 0.5 + i * step, 0, 0), alu)
	mb.add_box(Vector3(s.size.x, 0.06, 0.05), c + Vector3(0, s.size.y * 0.5 - 0.03, 0), alu)
	mb.add_box(Vector3(s.size.x, 0.05, 0.05), c + Vector3(0, s.size.y * 0.15, 0), alu)
	mb.add_box(Vector3(s.size.x + 0.1, 0.06, 0.1), c + Vector3(0, -s.size.y * 0.5 - 0.03, f * 0.03), alu)
	_window_life(mb, s, c, f, n, step)


## Vida en las ventanas (G7; n.º 14 de G0: la misma franja de vidrio en todos los pisos): cortinas de colores en
## algunas ventanas, matas en algunos alféizares y, en el primer piso, un toldo a rayas sobre el local.
const CURTAINS: Array[String] = ["coral", "ocre", "lila", "azul_cielo", "crema", "rosa_colonial"]
const AWNINGS: Array[String] = ["teja", "verde_colonial", "azul_anil", "coral"]


func _window_life(mb: MeshBuilder, s: GreyboxBlock, c: Vector3, f: float, n: int, step: float) -> void:
	if s.position.y < 1.0:
		var color := Palette.color(AWNINGS[counts.windows % AWNINGS.size()])
		var stripes := maxi(4, int(s.size.x / 0.5))
		var w := s.size.x / stripes
		for k in stripes:
			var tone := color if k % 2 == 0 else Palette.color("cal_blanca")
			mb.add_box(Vector3(w, 0.03, 0.9), c + Vector3(-s.size.x * 0.5 + w * (k + 0.5), s.size.y * 0.5 + 0.25, f * 0.45), tone,
				Vector3(f * 0.3, 0, 0))
		return
	for i in n:
		var x := -s.size.x * 0.5 + (i + 0.5) * step
		var roll := _rng.randf()
		if roll < 0.35:
			var curtain := Palette.color(CURTAINS[_rng.randi() % CURTAINS.size()])
			var drop := s.size.y * _rng.randf_range(0.35, 0.75)
			mb.add_box(Vector3(step * 0.82, drop, 0.012), c + Vector3(x, s.size.y * 0.5 - drop * 0.5 - 0.06, f * 0.012), curtain)
		elif roll < 0.5:
			var leaf := Palette.color("follaje")
			mb.add_box(Vector3(step * 0.5, 0.14, 0.14), c + Vector3(x, -s.size.y * 0.5 + 0.07, f * 0.1), Palette.color("teja"))
			mb.add_sphere(0.16, c + Vector3(x, -s.size.y * 0.5 + 0.24, f * 0.1), leaf, Vector3(1.4, 0.8, 0.8), 6, 3)


## Torre: placas de entrepiso, balcones (en una de cada tres torres), aviso del local del primer
## piso (en las que dan a la calle) y remate de la terraza.
func _tower(b: GreyboxBlock, index: int, site: Node3D) -> void:
	counts.towers += 1
	var f := _facing(b.position.z)
	var front_z := b.position.z + f * b.size.z * 0.5
	var mb := _mb(Vector3(b.position.x, 0, front_z), true)
	var slab := Palette.color("acera")
	var floors := int(b.size.y / 3.0)
	var balconies := index % 3 == 1
	for k in range(1, floors):
		var y := k * 3.0
		mb.add_box(Vector3(b.size.x + 0.1, 0.18, 0.2), Vector3(b.position.x, y - 0.09, front_z + f * 0.1), slab)
		if balconies and k >= 2:
			counts.balconies += 1
			var bc := Vector3(b.position.x, y, front_z + f * 0.55)
			mb.add_box(Vector3(b.size.x * 0.6, 0.12, 1.0), bc + Vector3(0, -0.06, 0), slab)
			mb.add_box(Vector3(b.size.x * 0.6, 0.9, 0.04), bc + Vector3(0, 0.45, f * 0.48), Color(0.5569, 0.7725, 0.902))
			mb.add_box(Vector3(b.size.x * 0.6 + 0.04, 0.05, 0.06), bc + Vector3(0, 0.92, f * 0.48), Palette.color("zinc"))
	# Remate: pretil, tanque de agua, antena y aire acondicionado.
	var top := b.size.y
	mb.add_box(Vector3(b.size.x + 0.1, 0.4, b.size.z + 0.1), Vector3(b.position.x, top + 0.2, b.position.z), slab)
	mb.add_cylinder(0.6, 1.2, Vector3(b.position.x - b.size.x * 0.25, top + 1.0, b.position.z), Palette.color("hierro"))
	mb.add_box(Vector3(0.8, 0.6, 0.6), Vector3(b.position.x + b.size.x * 0.2, top + 0.7, b.position.z - f * 0.8), Palette.color("zinc"))
	mb.add_cylinder(0.03, 2.4, Vector3(b.position.x + b.size.x * 0.35, top + 1.6, b.position.z + f * 0.6), Palette.color("hierro"))
	# Aviso del local del primer piso (en las torres pares).
	if index % 2 == 0:
		counts.shops += 1
		var board := Vector3(b.position.x, 3.25, front_z + f * 0.12)
		# Tableros oscuros con letras cal blanca, con contraste de 4,5 a 1 o más (D-137); el turquesa
		# de la interfaz no va en avisos.
		var color := Palette.color(["azul_anil", "verde_colonial", "madera_oscura", "mar"][index / 2 % 4])
		_mb(board, false).add_box(Vector3(minf(b.size.x - 1.0, 5.0), 0.7, 0.08), board, color)
		var label := Label3D.new()
		label.name = "ShopSign"
		label.text = SHOP_NAMES[(index / 2) % SHOP_NAMES.size()]
		label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		ArtText.apply(label, ArtText.Size.SIGN, minf(b.size.x - 1.2, 4.8))
		label.modulate = Palette.color("cal_blanca")
		label.outline_size = 0
		label.shaded = true
		label.position = board + Vector3(0, 0, f * 0.05)
		label.rotation.y = 0.0 if f > 0 else PI
		label.set_meta(&"art_text_done", true)
		site.add_child(label)


## Fachada de vidrio del centro comercial: perfiles, puertas y marquesina.
func _glass_front(s: GreyboxBlock) -> void:
	var f := _facing(s.position.z)
	var c := s.position + Vector3(0, s.size.y * 0.5, f * 0.06)
	var mb := _mb(c, false)
	var alu := Palette.color("zinc").lightened(0.15)
	var n := int(s.size.x / 1.0)
	for i in n + 1:
		mb.add_box(Vector3(0.07, s.size.y, 0.06), c + Vector3(-s.size.x * 0.5 + i * s.size.x / n, 0, 0), alu)
	for k in 3:
		mb.add_box(Vector3(s.size.x, 0.06, 0.06), c + Vector3(0, -s.size.y * 0.5 + 0.03 + k * s.size.y * 0.5 - (0.06 if k == 2 else 0.0), 0), alu)
	mb.add_box(Vector3(2.0, 2.2, 0.04), Vector3(c.x, 1.1, c.z + f * 0.03), Palette.color("azul_noche"))


## Centro comercial: marquesina sobre la entrada y letrero.
func _mall(b: GreyboxBlock, site: Node3D) -> void:
	var f := _facing(b.position.z)
	var front_z := b.position.z + f * b.size.z * 0.5
	var mb := _mb(Vector3(b.position.x, 0, front_z), true)
	mb.add_box(Vector3(9.0, 0.2, 1.6), Vector3(b.position.x, 3.5, front_z + f * 0.8), Palette.color("zinc"))
	var board := Vector3(b.position.x, 5.6, front_z + f * 0.06)
	_mb(board, false).add_box(Vector3(8.5, 1.1, 0.08), board, Palette.color("azul_anil"))
	var label := Label3D.new()
	label.name = "MallSign"
	label.text = "CENTRO COMERCIAL"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	ArtText.apply(label, ArtText.Size.SIGN, 8.0)
	label.modulate = Palette.color("cal_blanca")
	label.outline_size = 0
	label.shaded = true
	label.position = board + Vector3(0, 0, f * 0.05)
	label.rotation.y = 0.0 if f > 0 else PI
	label.set_meta(&"art_text_done", true)
	site.add_child(label)
