class_name StallVisual
extends RefCounted
## Puesto del mayorista (y de la ferretería) de la plaza, Girón, Floridablanca y Noruega (Paso 3): mostrador de madera
## con tablas y borde de zinc, cajas de icopor con hielo y pescados encima, báscula con su reloj,
## toldo de lona a rayas con faldón y flecos sobre dos parales, y el nombre en un tablero (antes
## flotaba en el aire). Toma los bloques del puesto (Counter, IceBoxA, IceBoxB, Scale, Awning,
## PostL, PostR) y cambia su dibujo; el choque y el punto de uso no cambian. Una malla con sombra
## (mostrador, toldo, parales) y otra sin sombra (lo pequeño).


## Arregla el puesto `stall` (el nodo "Wholesaler" de la zona) si tiene mostrador.
static func apply(stall: Node3D) -> bool:
	var counter := stall.get_node_or_null("Counter") as GreyboxBlock
	if counter == null:
		return false
	var cast := MeshBuilder.new()
	var flat := MeshBuilder.new()
	_counter(cast, flat, counter)
	for box_name in ["IceBoxA", "IceBoxB"]:
		var box := stall.get_node_or_null(box_name) as GreyboxBlock
		if box:
			_ice_box(flat, box, 1 if box_name == "IceBoxA" else 2)
	var scale := stall.get_node_or_null("Scale") as GreyboxBlock
	if scale:
		_scale(flat, scale)
	# Ferretería: tabla con cuchillos y escamador, y la nevera de icopor.
	var rack := stall.get_node_or_null("KnifeRack") as GreyboxBlock
	if rack:
		_knife_rack(flat, rack)
	var cooler := stall.get_node_or_null("Cooler") as GreyboxBlock
	if cooler:
		_cooler(flat, cooler)
	var awning := stall.get_node_or_null("Awning") as GreyboxBlock
	if awning:
		_awning(cast, flat, awning)
	var posts := 0
	for post_name in ["PostL", "PostR"]:
		var post := stall.get_node_or_null(post_name) as GreyboxBlock
		if post:
			post.detach_visual()
			cast.add_cylinder(0.05, post.size.y, post.position + Vector3(0, post.size.y * 0.5, 0), Palette.color("hierro"))
			posts += 1
	# Sin parales en la escena (la plaza): salen de las esquinas del mostrador hasta el toldo, dentro
	# del choque del mostrador (sin ellos el toldo y el letrero flotaban).
	if posts == 0 and awning:
		var y0 := counter.position.y + counter.size.y
		var y1 := awning.position.y
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				var p := counter.position + Vector3(sx * (counter.size.x * 0.5 - 0.06), 0, sz * (counter.size.z * 0.5 - 0.06))
				cast.add_cylinder(0.04, y1 - y0, Vector3(p.x, (y0 + y1) * 0.5, p.z), Palette.color("hierro"))
	var sign := stall.get_node_or_null("Sign") as Label3D
	if sign:
		_sign_board(flat, sign)
	stall.set_meta(&"stall_posts", posts if posts > 0 else (4 if awning else 0))
	var mi := cast.commit_to(stall, "StallModel")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if not flat.is_empty():
		flat.commit_to(stall, "StallDetails").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return true


## Mostrador de madera: tablas verticales al frente, tablero con borde de zinc y zócalo oscuro.
static func _counter(cast: MeshBuilder, flat: MeshBuilder, b: GreyboxBlock) -> void:
	b.detach_visual()
	var c := b.position
	var s := b.size
	var wood := Palette.color("madera_clara")
	cast.add_box(Vector3(s.x, s.y - 0.08, s.z), c + Vector3(0, (s.y - 0.08) * 0.5 + 0.08, 0), wood)
	cast.add_box(Vector3(s.x + 0.08, 0.05, s.z + 0.08), c + Vector3(0, s.y - 0.025, 0), Palette.color("zinc"))
	flat.add_box(Vector3(s.x, 0.08, s.z - 0.04), c + Vector3(0, 0.04, 0), Palette.color("hierro"))
	var n := int(s.x / 0.3)
	for i in n:
		var x := -s.x * 0.5 + 0.15 + i * s.x / n
		flat.add_box(Vector3(0.02, s.y - 0.18, 0.012), c + Vector3(x, s.y * 0.5, s.z * 0.5 + 0.006), wood.darkened(0.2))


## Caja de icopor con hielo y pescados acostados encima.
static func _ice_box(mb: MeshBuilder, b: GreyboxBlock, seed_offset: int) -> void:
	b.detach_visual()
	var c := b.position
	var s := b.size
	mb.add_box(Vector3(s.x, s.y - 0.06, s.z), c + Vector3(0, (s.y - 0.06) * 0.5, 0), Palette.color("blanco_hueso"))
	mb.add_box(Vector3(s.x - 0.06, 0.06, s.z - 0.06), c + Vector3(0, s.y - 0.06, 0), Color(0.88, 0.94, 1.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 909 + seed_offset
	var colors := [Color(0.72, 0.76, 0.8), Color(0.8784, 0.3529, 0.3098), Color(0.55, 0.6, 0.58)]
	for i in 3:
		var p := c + Vector3((i - 1) * s.x * 0.3, s.y + 0.0, rng.randf_range(-0.12, 0.12))
		_fish(mb, p, rng.randf_range(-0.4, 0.4), colors[(i + seed_offset) % colors.size()])


## Pescado sencillo acostado (de lejos solo se ve su silueta): cuerpo, cola y ojo.
static func _fish(mb: MeshBuilder, at: Vector3, yaw: float, color: Color) -> void:
	var basis := Basis(Vector3.UP, yaw)
	mb.add_sphere(1.0, at + Vector3(0, 0.03, 0), color, Vector3(0.17, 0.035, 0.065), 8, 4)
	var tail := PrismMesh.new()
	tail.size = Vector3(0.1, 0.08, 0.02)
	mb.add(tail, Transform3D(basis * Basis(Vector3.FORWARD, PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5),
		at + basis * Vector3(0.2, 0.03, 0)), color.darkened(0.15))
	mb.add_sphere(0.012, at + basis * Vector3(-0.12, 0.055, 0.025), Palette.color("azul_noche"), Vector3.ONE, 6, 3)


## Báscula: base, plato de acero y el reloj blanco con su aguja.
static func _scale(mb: MeshBuilder, b: GreyboxBlock) -> void:
	b.detach_visual()
	var c := b.position
	var steel := Palette.color("zinc").lightened(0.2)
	mb.add_box(Vector3(b.size.x, 0.08, b.size.z), c + Vector3(0, 0.04, 0), Palette.color("coral").darkened(0.1))
	mb.add_cylinder(0.18, 0.02, c + Vector3(0, b.size.y + 0.01, 0), steel)
	mb.add_box(Vector3(0.05, b.size.y, 0.05), c + Vector3(0, b.size.y * 0.5, -b.size.z * 0.3), steel)
	mb.add_cylinder(0.11, 0.04, c + Vector3(0, 0.18, b.size.z * 0.5), Palette.color("cal_blanca"), Vector3(PI * 0.5, 0, 0))
	mb.add_box(Vector3(0.012, 0.08, 0.01), c + Vector3(0.02, 0.2, b.size.z * 0.5 + 0.025), Palette.color("coral"), Vector3(0, 0, -0.5))


## Tabla de madera con cuchillos y un escamador acostados (la ferretería).
static func _knife_rack(mb: MeshBuilder, b: GreyboxBlock) -> void:
	b.detach_visual()
	var c := b.position
	var s := b.size
	mb.add_box(Vector3(s.x, 0.04, s.z), c + Vector3(0, 0.02, 0), Palette.color("madera_clara"))
	var steel := Palette.color("zinc").lightened(0.25)
	var handle := Palette.color("madera_oscura")
	for i in 4:
		var x := -s.x * 0.5 + s.x * (i + 0.5) / 5.0
		var length := 0.22 + 0.04 * (i % 2)
		mb.add_box(Vector3(0.05, 0.012, length), c + Vector3(x, 0.046, -0.06), steel)
		mb.add_box(Vector3(0.04, 0.03, 0.12), c + Vector3(x, 0.055, length * 0.5 + 0.0), handle)
	# Escamador: mango y cabeza con dientes.
	var sx := s.x * 0.4
	mb.add_box(Vector3(0.04, 0.03, 0.16), c + Vector3(sx, 0.055, 0.1), handle)
	mb.add_box(Vector3(0.09, 0.03, 0.08), c + Vector3(sx, 0.055, -0.03), steel)


## Nevera de icopor con tapa de color y asa (la ferretería).
static func _cooler(mb: MeshBuilder, b: GreyboxBlock) -> void:
	b.detach_visual()
	var c := b.position
	var s := b.size
	mb.add_box(Vector3(s.x, s.y - 0.08, s.z), c + Vector3(0, (s.y - 0.08) * 0.5, 0), Palette.color("blanco_hueso"))
	mb.add_box(Vector3(s.x + 0.04, 0.08, s.z + 0.04), c + Vector3(0, s.y - 0.04, 0), Palette.color("azul_anil"))
	mb.add_box(Vector3(s.x * 0.4, 0.04, 0.05), c + Vector3(0, s.y + 0.02, 0), Palette.color("hierro"))


## Toldo de lona a rayas (su color y blanco), con faldón al frente y flecos.
static func _awning(cast: MeshBuilder, flat: MeshBuilder, b: GreyboxBlock) -> void:
	b.detach_visual()
	var c := b.position
	var s := b.size
	var stripes := 9
	var stripe_w := s.x / stripes
	for i in stripes:
		var col := b.color if i % 2 == 0 else Palette.color("cal_blanca")
		var x := -s.x * 0.5 + stripe_w * (i + 0.5)
		cast.add_box(Vector3(stripe_w, s.y, s.z), c + Vector3(x, s.y * 0.5, 0), col, Vector3(-0.08, 0, 0))
		# Faldón al frente.
		flat.add_box(Vector3(stripe_w, 0.3, 0.02), c + Vector3(x, -0.08, s.z * 0.5 + 0.1), col)
		# Flecos: triángulos que cuelgan del faldón.
		var fringe := PrismMesh.new()
		fringe.size = Vector3(stripe_w * 0.9, 0.1, 0.02)
		flat.add(fringe, Transform3D(Basis(Vector3.FORWARD, PI), c + Vector3(x, -0.28, s.z * 0.5 + 0.1)), col.darkened(0.1))


## Tablero detrás del nombre del puesto (madera oscura con borde), para que no flote.
static func _sign_board(mb: MeshBuilder, sign: Label3D) -> void:
	var width := float(sign.get_meta(&"art_text_width", 4.2))
	var p := sign.position
	mb.add_box(Vector3(width + 0.3, 0.95, 0.06), p + Vector3(0, 0, -0.06), Palette.color("madera_oscura"))
	mb.add_box(Vector3(width + 0.42, 0.08, 0.08), p + Vector3(0, -0.5, -0.05), Palette.color("madera_clara"))
	mb.add_box(Vector3(width + 0.42, 0.08, 0.08), p + Vector3(0, 0.5, -0.05), Palette.color("madera_clara"))
	# Dos soportes hasta el toldo.
	for sx: float in [-1.0, 1.0]:
		mb.add_box(Vector3(0.06, 0.5, 0.06), p + Vector3(sx * width * 0.4, -0.65, -0.08), Palette.color("hierro"))
