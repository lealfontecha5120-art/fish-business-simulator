class_name TruckVisual
extends RefCounted
## Camión del mayorista del barrio (docs/ESTILO.md, paso 2): cabina con capó, parabrisas,
## farolas y espejos; furgón refrigerado blanco con franja de color y puertas traseras; seis
## ruedas redondas con rin, guardabarros y bómper. Una sola malla por material.
## Mide lo mismo que el camión viejo (5,2 m de largo, 2,8 m de alto, 2 m de ancho), así que su
## choque (la caja del camión) y el punto donde se compra no cambian.


static func apply(truck: Node3D, open_variant := false) -> void:
	for child in truck.get_children():
		if child is GreyboxBlock and not String(child.name).begins_with("Crate"):
			(child as GreyboxBlock).detach_visual()
	var mb := MeshBuilder.new()
	_build(mb)
	_crates(mb, truck)
	mb.commit_to(truck, "TruckModel")
	# En la finca (Fase 16, revisión ronda 1): el mismo camión con las puertas de atrás abiertas, escondido. Se ve uno o
	# el otro (set_doors_open), así que no suma llamadas de dibujo.
	if open_variant:
		var open_mb := MeshBuilder.new()
		_build(open_mb, true)
		open_mb.commit_to(truck, "TruckModelOpen").visible = false


## En el muelle de la finca el camión abre las puertas de atrás (el montacargas sube las tarimas por ahí) y las cierra
## para irse. Solo sirve con un camión armado con `apply(truck, true)`.
static func set_doors_open(truck: Node3D, open: bool) -> void:
	var closed_model := truck.get_node_or_null("TruckModel") as Node3D
	var open_model := truck.get_node_or_null("TruckModelOpen") as Node3D
	if closed_model == null or open_model == null:
		return
	closed_model.visible = not open
	open_model.visible = open


static func _build(mb: MeshBuilder, open_doors := false) -> void:
	var white := Palette.color("cal_blanca")
	var cab := Palette.color("turquesa")
	var stripe := Palette.color("azul_anil")
	var dark := Palette.color("hierro")
	var steel := Palette.color("zinc")
	var glass := Palette.color("azul_noche")
	var steel_k := ArtMaterials.Kind.STEEL
	var gloss := ArtMaterials.Kind.VARNISH
	# Chasis bajo todo el camión.
	mb.add_box(Vector3(5.0, 0.25, 1.5), Vector3(-0.3, 0.55, 0), dark)
	# Furgón (x de -1.4 a 2.2), con zócalo, franja y marcos de los paneles.
	mb.add_box(Vector3(3.6, 2.1, 2.0), Vector3(0.4, 1.75, 0), white, Vector3.ZERO, gloss)
	mb.add_box(Vector3(3.62, 0.28, 2.02), Vector3(0.4, 1.3, 0), stripe, Vector3.ZERO, gloss)
	mb.add_box(Vector3(3.64, 0.08, 2.04), Vector3(0.4, 2.78, 0), steel, Vector3.ZERO, steel_k)
	for i in 4:
		for side in [-1.0, 1.0]:
			mb.add_box(Vector3(0.03, 2.0, 0.02), Vector3(-1.35 + 1.15 * i, 1.75, side * 1.01), steel, Vector3.ZERO, steel_k)
	# Puertas traseras con manijas y el equipo de frío arriba al frente.
	if open_doors:
		# Abiertas: la boca oscura del furgón (de 0,74 a 2,68 m) con su umbral de acero, y las dos hojas dobladas
		# contra los costados, con la manija y el canto por fuera.
		mb.add_box(Vector3(0.02, 1.94, 1.9), Vector3(2.21, 1.71, 0), Palette.color("hierro").darkened(0.45))
		mb.add_box(Vector3(0.06, 0.04, 1.94), Vector3(2.22, 0.72, 0), steel, Vector3.ZERO, steel_k)
		for side in [-1.0, 1.0]:
			mb.add_box(Vector3(0.95, 1.85, 0.03), Vector3(1.745, 1.775, side * 1.06), white.darkened(0.05), Vector3.ZERO, gloss)
			mb.add_box(Vector3(0.03, 1.85, 0.02), Vector3(1.285, 1.775, side * 1.085), steel, Vector3.ZERO, steel_k)
			mb.add_box(Vector3(0.05, 0.3, 0.05), Vector3(1.42, 1.6, side * 1.1), steel, Vector3.ZERO, steel_k)
	else:
		mb.add_box(Vector3(0.03, 1.9, 1.9), Vector3(2.22, 1.75, 0), white.darkened(0.05), Vector3.ZERO, gloss)
		mb.add_box(Vector3(0.04, 1.9, 0.03), Vector3(2.24, 1.75, 0), steel, Vector3.ZERO, steel_k)
		for side in [-1.0, 1.0]:
			mb.add_box(Vector3(0.05, 0.3, 0.05), Vector3(2.25, 1.6, side * 0.12), steel, Vector3.ZERO, steel_k)
	mb.add_box(Vector3(0.35, 0.6, 1.2), Vector3(-1.55, 2.35, 0), steel, Vector3.ZERO, steel_k)
	# Cabina (x de -2.95 a -1.65) con capó, parabrisas, ventanas, farolas, parrilla y bómper.
	mb.add_box(Vector3(1.3, 1.45, 1.9), Vector3(-2.3, 1.38, 0), cab, Vector3.ZERO, gloss)
	mb.add_box(Vector3(0.55, 0.55, 1.88), Vector3(-2.82, 0.95, 0), cab, Vector3.ZERO, gloss)
	mb.add_box(Vector3(0.04, 0.6, 1.6), Vector3(-2.96, 1.62, 0), glass, Vector3(0, 0, 0.12), gloss)
	for side in [-1.0, 1.0]:
		mb.add_box(Vector3(0.7, 0.5, 0.03), Vector3(-2.2, 1.65, side * 0.96), glass, Vector3.ZERO, gloss)
		mb.add_box(Vector3(0.06, 0.18, 0.28), Vector3(-3.1, 0.95, side * 0.7), Palette.color("crema"), Vector3.ZERO, gloss)
		mb.add_box(Vector3(0.18, 0.22, 0.04), Vector3(-2.85, 1.75, side * 1.12), dark)
		mb.add_box(Vector3(0.04, 0.04, 0.2), Vector3(-2.85, 1.75, side * 1.02), dark)
	mb.add_box(Vector3(0.04, 0.3, 1.1), Vector3(-3.1, 0.92, 0), dark)
	mb.add_box(Vector3(0.12, 0.16, 2.0), Vector3(-3.12, 0.62, 0), steel, Vector3.ZERO, steel_k)
	mb.add_box(Vector3(0.12, 0.14, 2.0), Vector3(2.28, 0.62, 0), steel, Vector3.ZERO, steel_k)
	# Seis ruedas con guardabarros.
	for x in [-2.3, -0.6, 1.6]:
		for side in [-1.0, 1.0]:
			_wheel(mb, Vector3(x, 0.35, side * 0.9))
			mb.add_box(Vector3(0.85, 0.06, 0.3), Vector3(x, 0.78, side * 0.9), dark)


static func _wheel(mb: MeshBuilder, center: Vector3) -> void:
	var axis := Vector3(PI * 0.5, 0, 0)
	mb.add_cylinder(0.35, 0.24, center, Palette.color("hierro"), axis)
	mb.add_cylinder(0.2, 0.26, center, Palette.color("zinc"), axis, Vector3.ONE, ArtMaterials.Kind.STEEL)
	mb.add_cylinder(0.07, 0.28, center, Palette.color("hierro"), axis)


## Las cajas del mayorista al lado del camión: guacales de madera con hielo y pescado.
static func _crates(mb: MeshBuilder, truck: Node3D) -> void:
	for name in ["CrateStack1", "CrateStack2"]:
		var block := truck.get_node_or_null(name) as GreyboxBlock
		if block == null:
			continue
		block.detach_visual()
		var size := block.size
		var p := block.position + Vector3(0, size.y * 0.5, 0)
		var wood := Palette.color("madera_clara")
		mb.add_box(size - Vector3(0.02, 0.02, 0.02), p, wood)
		for i in 3:
			mb.add_box(Vector3(size.x + 0.01, 0.04, size.z + 0.01), p + Vector3(0, -size.y * 0.3 + size.y * 0.3 * i, 0), wood.darkened(0.2))
		mb.add_box(Vector3(size.x * 0.9, 0.05, size.z * 0.9), p + Vector3(0, size.y * 0.5, 0), Palette.color("cal_blanca"))
		# En el guacal de arriba, tres pescados sobre el hielo (solo con hielo no se leía que ahí
		# hay pescado).
		if name == "CrateStack2":
			var colors := [Color(0.72, 0.76, 0.8), Color(0.8784, 0.3529, 0.3098), Color(0.55, 0.6, 0.58)]
			for i in 3:
				var at := p + Vector3((i - 1) * size.x * 0.27, size.y * 0.5 + 0.025, (i % 2 - 0.5) * size.z * 0.18)
				_fish(mb, at, 1.45 + 0.2 * (i - 1), colors[i] as Color)


## Pescado sencillo acostado sobre el hielo (de lejos solo se lee su silueta): cuerpo, cola y ojo.
static func _fish(mb: MeshBuilder, at: Vector3, yaw: float, color: Color) -> void:
	var basis := Basis(Vector3.UP, yaw)
	var body := SphereMesh.new()
	body.radius = 1.0
	body.height = 2.0
	body.radial_segments = 8
	body.rings = 4
	mb.add(body, Transform3D(basis * Basis.from_scale(Vector3(0.12, 0.028, 0.045)), at + Vector3(0, 0.025, 0)), color)
	var tail := PrismMesh.new()
	tail.size = Vector3(0.08, 0.07, 0.016)
	mb.add(tail, Transform3D(basis * Basis(Vector3.FORWARD, PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5),
		at + basis * Vector3(0.14, 0.025, 0)), color.darkened(0.15))
	mb.add_sphere(0.01, at + basis * Vector3(-0.085, 0.045, 0.018), Palette.color("azul_noche"), Vector3.ONE, 6, 3)
