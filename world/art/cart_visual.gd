class_name CartVisual
extends RefCounted
## Modelos nuevos de los vehículos de la carretilla (docs/ESTILO.md, paso 2): carretilla de
## madera y acero con ruedas redondas de radios, triciclo con ruedas redondas y toldo de rayas,
## y el puesto fijo de la plaza con frente de baldosa. Se dibujan como una malla por vehículo
## (pocas llamadas de dibujo). Los bloques viejos dejan de dibujarse pero conservan su choque,
## y el tamaño y la altura de la bandeja no cambian (ahí están los puntos de interacción).
## La lona de la sombrilla y del toldo va en otra malla, con el material que se mece con el viento
## (Paso 6), y no proyecta sombra: con sombra dejaba el hielo y el pescado en penumbra y no se
## leían (revisión del Paso 2, D-133).

## Malla de las lonas del vehículo que se está armando (la llenan _umbrella y _tricycle).
static var _canvas: MeshBuilder


## Reemplaza el dibujo de los vehículos del carro `cart` (FishCart).
static func apply(cart: Node3D) -> void:
	var tray := cart.get_node_or_null("Tray") as GreyboxBlock
	if tray:
		tray.detach_visual()
		var mb := MeshBuilder.new()
		_tray(mb, tray)
		var mi := mb.commit_to(cart, "TrayModel")
		mi.position = Vector3.ZERO
	_vehicle(cart, "VehicleCart", _cart)
	_vehicle(cart, "VehicleTricycle", _tricycle)
	_vehicle(cart, "VehicleStall", _stall)
	# Vapor frío sobre el hielo y gotas que caen bajo la bandeja, mientras haya hielo (Paso 6).
	var ice := cart.get_node_or_null("IceBed") as GreyboxBlock
	if ice:
		# Hielo picado sobre la cama de hielo (G5); la carretilla lo esconde cuando se acaba el hielo.
		IceChunks.place(cart, ice.position + Vector3(0, ice.size.y, 0), Vector2(ice.size.x, ice.size.z), 11)
	if ice and tray:
		cart.add_child(AmbientFx.ice_vapor(cart, ice.position + Vector3(0, ice.size.y + 0.05, 0),
			Vector3(ice.size.x * 0.4, 0.01, ice.size.z * 0.4)))
		cart.add_child(AmbientFx.ice_drips(cart, Vector3(ice.position.x, tray.position.y - 0.01, tray.position.z),
			Vector3(ice.size.x * 0.4, 0.0, tray.size.z * 0.45)))


static func _vehicle(cart: Node3D, node_name: String, builder: Callable) -> void:
	var node := cart.get_node_or_null(node_name) as Node3D
	if node == null:
		return
	for child in node.get_children():
		if child is GreyboxBlock:
			(child as GreyboxBlock).detach_visual()
	var mb := MeshBuilder.new()
	_canvas = MeshBuilder.new()
	builder.call(mb)
	mb.commit_to(node, "Model")
	if not _canvas.is_empty():
		_canvas.commit_to(node, "Canvas", ArtMaterials.canvas()).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_canvas = null


## Dónde va la lona: en su malla con viento si se está armando un vehículo; si no, con el resto.
static func _cloth(mb: MeshBuilder) -> MeshBuilder:
	return _canvas if _canvas != null else mb


## Bandeja de acero con borde de madera (la misma caja de 1,6 x 0,3 x 0,9 m de siempre).
static func _tray(mb: MeshBuilder, tray: GreyboxBlock) -> void:
	var size := tray.size
	var base := tray.position
	var steel := Palette.color("zinc")
	var wood := Palette.color("madera_clara")
	mb.add_box(size - Vector3(0.04, 0.04, 0.04), base + Vector3(0, size.y * 0.5, 0), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
	# Tablas de madera alrededor del borde y una franja de color al frente.
	var top := base.y + size.y
	for side in [-1.0, 1.0]:
		mb.add_box(Vector3(size.x + 0.04, 0.08, 0.04), Vector3(base.x, top - 0.04, base.z + side * (size.z * 0.5)), wood,
			Vector3.ZERO, ArtMaterials.Kind.VARNISH)
		mb.add_box(Vector3(0.04, 0.08, size.z), Vector3(base.x + side * (size.x * 0.5), top - 0.04, base.z), wood,
			Vector3.ZERO, ArtMaterials.Kind.VARNISH)
	mb.add_box(Vector3(size.x * 0.9, 0.1, 0.01), Vector3(base.x, base.y + size.y * 0.45, base.z - size.z * 0.5 - 0.02),
		Palette.color("turquesa"))


## Rueda redonda con llanta, rin y radios. El eje va a lo largo de Z.
static func _wheel(mb: MeshBuilder, center: Vector3, radius: float, width: float, spokes := 8) -> void:
	var tire := Palette.color("hierro")
	var rim := Palette.color("zinc")
	var axis := Vector3(PI * 0.5, 0, 0)
	mb.add_cylinder(radius, width, center, tire, axis)
	mb.add_cylinder(radius * 0.82, width + 0.01, center, rim, axis, Vector3.ONE, ArtMaterials.Kind.STEEL)
	mb.add_cylinder(radius * 0.72, width + 0.02, center, tire.lightened(0.1), axis)
	mb.add_cylinder(radius * 0.14, width + 0.05, center, rim, axis, Vector3.ONE, ArtMaterials.Kind.STEEL)
	for i in spokes:
		var ang := TAU * i / spokes
		mb.add_box(Vector3(radius * 1.4, 0.012, 0.012), center, rim, Vector3(0, 0, ang), ArtMaterials.Kind.STEEL)


## Carretilla: dos ruedas de radios bajo la bandeja, patas, manijas y sombrilla de rayas.
static func _cart(mb: MeshBuilder) -> void:
	var steel := Palette.color("zinc")
	for side in [-1.0, 1.0]:
		_wheel(mb, Vector3(0.45, 0.27, side * 0.36), 0.27, 0.06)
	mb.add_cylinder(0.02, 0.8, Vector3(0.45, 0.27, 0), steel, Vector3(PI * 0.5, 0, 0), Vector3.ONE, ArtMaterials.Kind.STEEL)
	for side in [-1.0, 1.0]:
		# Patas traseras y manijas de tubo con puño de caucho.
		mb.add_box(Vector3(0.05, 0.55, 0.05), Vector3(-0.6, 0.275, side * 0.35), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
		mb.add_cylinder(0.025, 0.8, Vector3(-1.15, 0.75, side * 0.35), steel, Vector3(0, 0, PI * 0.5), Vector3.ONE,
			ArtMaterials.Kind.STEEL)
		mb.add_cylinder(0.032, 0.18, Vector3(-1.5, 0.75, side * 0.35), Palette.color("hierro"), Vector3(0, 0, PI * 0.5))
	# El palo va en la esquina del frente, al costado (G5; n.º 5 de G0: en el centro, desde el puesto parecía
	# clavado en el montón de pescado). La pesa cuelga del mismo palo, hacia afuera.
	_umbrella(mb, Vector3(0.92, 0.55, 0.42), 1.8, 1.15)
	_knife_rack(mb, Vector3(-0.83, 0.7, 0.0))
	_hanging_scale(mb, Vector3(0.92, 1.72, 0.42))


## Portacuchillos (G5): una barra en la punta de la bandeja (del lado de las manijas, fuera de la tabla) con
## un cuchillo y una macheta colgados, el mango arriba.
static func _knife_rack(mb: MeshBuilder, at: Vector3) -> void:
	var steel := Palette.color("zinc").lightened(0.35)
	var handle := Palette.color("azul_noche")
	mb.add_box(Vector3(0.03, 0.05, 0.36), at + Vector3(0, 0.06, 0), Palette.color("madera_oscura"), Vector3.ZERO, ArtMaterials.Kind.VARNISH)
	for k in 2:
		var z := -0.09 + k * 0.18
		mb.add_box(Vector3(0.02, 0.1, 0.028), at + Vector3(-0.025, 0.1, z), handle)
		var blade := Vector3(0.006, 0.2 if k == 0 else 0.16, 0.035 if k == 0 else 0.07)
		mb.add_box(blade, at + Vector3(-0.025, 0.05 - blade.y * 0.5, z), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)


## Pesa colgante (G5), como las de las plazas de mercado: un brazo desde el palo de la sombrilla, el reloj
## terracota con la cara blanca y la aguja roja (los colores de la interfaz quedan para lo que se usa, D-137), tres cadenas y el platón de acero. No tiene choque: no estorba
## al trabajar.
static func _hanging_scale(mb: MeshBuilder, pole_top: Vector3) -> void:
	var steel := Palette.color("zinc").lightened(0.2)
	var arm_end := pole_top + Vector3(0, 0, 0.3)
	mb.add_box(Vector3(0.025, 0.025, 0.3), pole_top + Vector3(0, 0, 0.15), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
	mb.add_cylinder(0.008, 0.1, arm_end + Vector3(0, -0.05, 0), steel, Vector3.ZERO, Vector3.ONE, ArtMaterials.Kind.STEEL)
	var dial := arm_end + Vector3(0, -0.175, 0)
	var axis := Vector3(PI * 0.5, 0, 0)
	mb.add_cylinder(0.075, 0.04, dial, Palette.color("terracota"), axis)
	for side in [-1.0, 1.0]:
		mb.add_cylinder(0.062, 0.002, dial + Vector3(0, 0, side * 0.021), Palette.color("cal_blanca"), axis)
		mb.add_box(Vector3(0.006, 0.05, 0.002), dial + Vector3(0.008, 0.018, side * 0.0225), Palette.color("teja"),
			Vector3(0, 0, -0.35))
	var dish := dial + Vector3(0, -0.26, 0)
	var hang := dial + Vector3(0, -0.075, 0)
	for k in 3:
		var a := TAU * k / 3.0
		var rim := dish + Vector3(cos(a) * 0.1, 0.017, sin(a) * 0.1)
		var dir := rim - hang
		mb.add_cylinder(0.003, dir.length(), (hang + rim) * 0.5, steel, Basis(Quaternion(Vector3.UP, dir.normalized())).get_euler(),
			Vector3.ONE, ArtMaterials.Kind.STEEL)
	mb.add_cone(0.11, 0.07, 0.035, dish, steel, Vector3.ZERO, Vector3.ONE, ArtMaterials.Kind.STEEL)


## Sombrilla: palo vertical sujeto al frente de la carretilla, fuera de la bandeja (inclinado
## desde la esquina parecía clavado en el pescado), y ocho gajos de lona de dos colores encima.
static func _umbrella(mb: MeshBuilder, base: Vector3, pole_h: float, radius: float) -> void:
	var steel := Palette.color("zinc")
	var top := base + Vector3(0, pole_h + 0.05, 0)
	mb.add_cylinder(0.025, pole_h, base + Vector3(0, pole_h * 0.5, 0), steel, Vector3.ZERO, Vector3.ONE, ArtMaterials.Kind.STEEL)
	# Dos abrazaderas al borde de la bandeja.
	for y in [0.62, 0.8]:
		mb.add_box(Vector3(0.12, 0.03, 0.05), Vector3(base.x - 0.06, y, base.z), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
	var colors := [Palette.color("naranja_pez"), Palette.color("cal_blanca")]
	for i in 8:
		var ang := TAU * (i + 0.5) / 8.0
		var panel := PrismMesh.new()
		panel.size = Vector3(radius * 0.8, radius, 0.02)
		# Cada gajo: triángulo con la punta arriba al centro, inclinado hacia afuera.
		var basis := Basis(Vector3.UP, ang) * Basis(Vector3.RIGHT, -1.25)
		_cloth(mb).add(panel, Transform3D(basis, top + Basis(Vector3.UP, ang) * Vector3(0, -0.17, radius * 0.47)), colors[i % 2])
	mb.add_sphere(0.05, top + Vector3(0, 0.06, 0), steel, Vector3.ONE, 6, 3, ArtMaterials.Kind.STEEL)


## Triciclo de carga: dos ruedas atrás, una adelante, marco de tubo, sillín y toldo de rayas.
static func _tricycle(mb: MeshBuilder) -> void:
	var steel := Palette.color("azul_anil")
	for side in [-1.0, 1.0]:
		_wheel(mb, Vector3(0.4, 0.3, side * 0.52), 0.3, 0.06, 10)
	_wheel(mb, Vector3(-1.5, 0.3, 0), 0.3, 0.06, 10)
	mb.add_cylinder(0.025, 1.08, Vector3(0.4, 0.3, 0), steel, Vector3(PI * 0.5, 0, 0), Vector3.ONE, ArtMaterials.Kind.STEEL)
	# Marco: del cajón al manubrio, con el sillín.
	mb.add_box(Vector3(0.85, 0.06, 0.06), Vector3(-1.1, 0.5, 0), steel, Vector3(0, 0, -0.25), ArtMaterials.Kind.STEEL)
	mb.add_box(Vector3(0.06, 0.9, 0.06), Vector3(-1.5, 0.72, 0), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
	mb.add_box(Vector3(0.05, 0.05, 0.62), Vector3(-1.5, 1.16, 0), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
	for side in [-1.0, 1.0]:
		mb.add_cylinder(0.03, 0.12, Vector3(-1.5, 1.16, side * 0.3), Palette.color("hierro"), Vector3(PI * 0.5, 0, 0))
	mb.add_box(Vector3(0.06, 0.4, 0.06), Vector3(-1.15, 0.72, 0), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
	mb.add_box(Vector3(0.32, 0.08, 0.24), Vector3(-1.15, 0.94, 0), Palette.color("hierro"), Vector3.ZERO, ArtMaterials.Kind.VARNISH)
	# Barandas del cajón y toldo de rayas sobre cuatro palos.
	for side in [-1.0, 1.0]:
		mb.add_box(Vector3(1.62, 0.2, 0.04), Vector3(0, 0.95, side * 0.47), Palette.color("turquesa"), Vector3.ZERO, ArtMaterials.Kind.VARNISH)
	for px in [-0.78, 0.78]:
		for pz in [-0.45, 0.45]:
			mb.add_box(Vector3(0.04, 1.35, 0.04), Vector3(px, 1.52, pz), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
	var stripes := 6
	for i in stripes:
		var color := Palette.color("teja") if i % 2 == 0 else Palette.color("cal_blanca")
		_cloth(mb).add_box(Vector3(1.9, 0.05, 1.3 / stripes), Vector3(0, 2.22, -0.65 + 1.3 * (i + 0.5) / stripes), color)
	for side in [-1.0, 1.0]:
		_cloth(mb).add_box(Vector3(1.9, 0.18, 0.02), Vector3(0, 2.11, side * 0.66), Palette.color("teja"))


## Puesto fijo de la plaza: mostrador de madera con frente de baldosa, pared, techo y alero.
static func _stall(mb: MeshBuilder) -> void:
	var wood := Palette.color("madera_clara")
	var tile := Palette.color("cal_blanca")
	var blue := Palette.color("azul_cielo")
	mb.add_box(Vector3(2.4, 0.95, 0.08), Vector3(0, 0.475, -0.5), tile)
	# Baldosas: franjas azules sobre el frente blanco.
	for i in 6:
		mb.add_box(Vector3(0.02, 0.9, 0.09), Vector3(-1.0 + 0.4 * i, 0.47, -0.5), blue)
	mb.add_box(Vector3(2.4, 0.05, 0.09), Vector3(0, 0.3, -0.5), blue)
	mb.add_box(Vector3(2.5, 0.06, 0.2), Vector3(0, 0.97, -0.5), wood, Vector3.ZERO, ArtMaterials.Kind.VARNISH)
	for side in [-1.0, 1.0]:
		mb.add_box(Vector3(0.08, 0.95, 1.0), Vector3(side * 1.2, 0.475, 0), wood, Vector3.ZERO, ArtMaterials.Kind.VARNISH)
	mb.add_box(Vector3(2.6, 2.3, 0.08), Vector3(0, 1.15, 0.6), Palette.color("crema"))
	mb.add_box(Vector3(2.8, 0.08, 1.5), Vector3(0, 2.39, 0), Palette.color("teja"))
	mb.add_box(Vector3(2.8, 0.22, 0.04), Vector3(0, 2.3, -0.75), Palette.color("naranja_pez"))
