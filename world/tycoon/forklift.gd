class_name Forklift
extends Node3D
## El montacargas del surtidor (Fase 16): cuando el surtidor está contratado (Fase 14), va y viene entre los cuartos
## fríos del galpón y el camión, por el portón del patio de carga: carga una tarima con cajas, la deja junto al camión
## y vuelve. Es solo adorno (no tiene choque ni cambia el juego): frena si el jugador se le cruza adelante.

## El recorrido: [lugar, qué hace ahí] — "load" carga la tarima en un cuarto frío, "drop" la deja junto al camión.
const ROUTE := [
	[Vector3(10.9, 0, -1.5), "load"],
	[Vector3(13.7, 0, -3.4), "drop"],
	[Vector3(10.9, 0, -7.5), "load"],
	[Vector3(13.7, 0, -5.6), "drop"],
]
const SPEED := 1.6
const TURN_SPEED := 4.0
const STOP_SECONDS := 1.4
## Si el jugador está adelante a menos de esto, espera.
const CLEARANCE := 2.2

var carrying := false
var _target := 0
var _wait := 0.0
var _load: Node3D
var _driver: Node3D


func _ready() -> void:
	name = "Forklift"
	position = ROUTE[0][0]
	var mb := MeshBuilder.new()
	var yellow := Palette.color("dorado_moneda")
	var dark := Palette.color("hierro")
	# El cuerpo, el contrapeso y la jaula del conductor (el frente mira hacia -z del montacargas).
	mb.add_box(Vector3(0.9, 0.55, 1.4), Vector3(0, 0.45, 0.1), yellow)
	mb.add_box(Vector3(0.86, 0.4, 0.35), Vector3(0, 0.55, 0.75), dark)
	for x in [-0.4, 0.4]:
		for z in [-0.35, 0.55]:
			mb.add_box(Vector3(0.05, 1.3, 0.05), Vector3(x, 1.35, z), dark)
	mb.add_box(Vector3(0.9, 0.05, 1.0), Vector3(0, 2.0, 0.1), yellow)
	# Las ruedas.
	for x in [-0.46, 0.46]:
		for z in [-0.45, 0.6]:
			mb.add_cylinder(0.2, 0.14, Vector3(x, 0.2, z), dark.darkened(0.5), Vector3(0, 0, PI * 0.5))
	# El mástil y las horquillas.
	for x in [-0.3, 0.3]:
		mb.add_box(Vector3(0.08, 2.1, 0.08), Vector3(x, 1.05, -0.72), dark)
		mb.add_box(Vector3(0.1, 0.04, 0.9), Vector3(x, 0.12, -1.15), dark)
	mb.commit_to(self, "Body")
	# La tarima con cajas (se ve mientras la lleva).
	_load = Node3D.new()
	_load.name = "Load"
	add_child(_load)
	var load_mb := MeshBuilder.new()
	load_mb.add_box(Vector3(0.9, 0.1, 0.9), Vector3(0, 0.2, -1.15), Palette.color("madera_clara"))
	var box := load(PlantLineView.KENNEY % "box-small") as ArrayMesh if ResourceLoader.exists(PlantLineView.KENNEY % "box-small") else null
	for i in 4:
		var at := Vector3(-0.22 + 0.44 * (i % 2), 0.25, -1.37 + 0.44 * (i / 2))
		if box:
			load_mb.add_mesh(box, Transform3D(Basis.from_scale(Vector3(0.8, 0.6, 0.8)), at))
		else:
			load_mb.add_box(Vector3(0.4, 0.3, 0.4), at + Vector3(0, 0.15, 0), Palette.color("madera_clara"))
	load_mb.commit_to(_load, "Boxes")
	_load.visible = false
	# El surtidor, de pie en su puesto (chaleco amarillo y casco).
	_driver = Node3D.new()
	_driver.name = "Driver"
	_driver.position = Vector3(0, 0.55, 0.2)
	add_child(_driver)
	var look := NpcVisuals.Look.random("")
	look.shirt = Palette.color("dorado_moneda")
	look.hat = CustomerType.Hat.CAP
	look.hat_color = Palette.color("blanco_nordico")
	look.extras = ["boots"]
	NpcVisuals.build_person(_driver, look, false)
	for node in find_children("*", "GeometryInstance3D", true, false):
		(node as GeometryInstance3D).visibility_range_end = 45.0


## Avanza el montacargas (delta en segundos, ya con la velocidad del juego). `blocker` es el jugador.
func update(delta: float, blocker: Node3D) -> void:
	if not visible or delta <= 0.0:
		return
	if _wait > 0.0:
		_wait -= delta
		return
	var goal: Vector3 = ROUTE[_target][0]
	var to := goal - position
	to.y = 0.0
	if to.length() < 0.05:
		_arrive()
		return
	var dir := to.normalized()
	# Gira hacia donde va (el frente, con las horquillas, mira a -z).
	var want := atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, want, clampf(TURN_SPEED * delta, 0.0, 1.0))
	if blocker and is_instance_valid(blocker):
		var rel := blocker.global_position - global_position
		rel.y = 0.0
		if rel.length() < CLEARANCE and rel.normalized().dot(dir) > 0.3:
			return
	position += dir * minf(SPEED * delta, to.length())


func _arrive() -> void:
	match str(ROUTE[_target][1]):
		"load":
			carrying = true
		"drop":
			carrying = false
	_load.visible = carrying
	_wait = STOP_SECONDS
	_target = (_target + 1) % ROUTE.size()
