class_name Forklift
extends Node3D
## El montacargas del surtidor (Fase 16; rehecho en la revisión ronda 1): cuando el surtidor está contratado (Fase 14),
## saca tarimas con cajas de los cuartos fríos de las líneas 1 y 2 por la cortina de tiras que da al portón y las sube
## al camión por sus puertas de atrás. Es solo adorno (no cambia el juego; quieto, su cuerpo choca), pero sigue al modelo: trabaja
## mientras hay cajas para subir (el camión está cargando o algún cuarto frío tiene cajas), sube la tarima solo con el
## camión en el muelle (si no, lo espera en el portón) y frena si el jugador se le cruza. Gira siempre en su sitio y en
## lugares despejados, así que ni las horquillas ni la tarima atraviesan el cuarto frío, las paredes o el camión (lo
## revisa una prueba, fase16_tests).

## Donde gira y espera (en el pasillo entre los dos cuartos fríos, frente al camión). De frente al camión, las
## horquillas bajas quedan a 10 cm de su defensa.
const TURN_SPOT := Vector3(12.25, 0, -4.5)
## Donde deja la tarima: la tarima entera queda adentro del furgón y el mástil, a 7 cm de la defensa.
const TRUCK_SPOT := Vector3(13.43, 0, -4.5)
## Frente a la cortina de cada cuarto frío (líneas 1 y 2, en la z de PlantSite.LINE_POS) y hasta dónde entra para
## sacar la tarima: las horquillas pasan la cortina y la tarima aparece adentro, donde no se ve.
const COLD_FRONT_X := 12.7
const COLD_PICK_X := 11.5
const COLD_Z: Array[float] = [-1.5, -7.5]
## A qué altura sube las horquillas para entrar al camión (el umbral del furgón está a 0,74 m) y para andar cargado.
const TRUCK_LIFT := 0.66
const CARRY_LIFT := 0.06
const SPEED := 1.6
const SLOW := 0.7
const TURN_RATE := 1.8
const LIFT_RATE := 0.8
const STOP_SECONDS := 0.5
## Si el jugador está adelante (o cerca mientras gira) a menos de esto, espera. Revisión ronda 2: más que lo que barren
## las horquillas con la tarima al girar (1,96 m) más el ancho del jugador (0,35 m).
const CLEARANCE := 2.4
## Revisión ronda 3: el jugador "toca" el montacargas si su centro está a menos de esto del borde del cuerpo (su radio,
## 0,35 m, más 3 cm de margen). Tocándolo, andando lo espera (también si está al lado o detrás) y quieto no se prende el
## choque (antes se prendía con el jugador adentro y lo sacaba de golpe, o lo dejaba trabado en una esquina).
const PLAYER_TOUCH := 0.38
## La caja del cuerpo (la del choque), en el espacio del montacargas.
const BODY_CENTER := Vector3(0, 1.375, 0.0825)
const BODY_SIZE := Vector3(1.06, 2.75, 1.69)
## Lo que alcanza la tarima al girar (para la prueba de CLEARANCE).
const SWEEP_RADIUS := 1.96
## Se ve también desde la vista de arriba (su cámara está a unos 57 m).
const VISIBLE_RANGE := 80.0

## Lo que la finca le cuenta cada cuadro: si el camión está en el muelle (con las puertas abiertas), si hay cajas para
## subir y cuáles de las líneas 1 y 2 están abiertas.
var truck_ready := false
var work := false
var lines_open: Array[bool] = [true, false]
var carrying := false
## Tarimas subidas al camión desde que se armó la escena (para las pruebas).
var delivered := 0
var _steps: Array[Dictionary] = []
var _wait := 0.0
var _next_line := 0
var _carriage: Node3D
var _load: Node3D
var _driver: Node3D
## Revisión ronda 2: el choque del cuerpo, que solo está prendido mientras el montacargas está quieto.
var _body_shape: CollisionShape3D


func _ready() -> void:
	name = "Forklift"
	position = TURN_SPOT
	rotation.y = facing(Vector3.RIGHT)
	var mb := MeshBuilder.new()
	var yellow := Palette.color("dorado_moneda")
	var dark := Palette.color("hierro")
	# El cuerpo y el contrapeso (el frente mira hacia -z del montacargas).
	mb.add_box(Vector3(0.9, 0.55, 1.4), Vector3(0, 0.45, 0.1), yellow)
	mb.add_box(Vector3(0.86, 0.4, 0.35), Vector3(0, 0.55, 0.75), dark)
	# La jaula del surtidor, que va de pie: los parales y el techo por encima de su cabeza (revisión ronda 1).
	for x in [-0.4, 0.4]:
		for z in [-0.35, 0.55]:
			mb.add_box(Vector3(0.05, 2.0, 0.05), Vector3(x, 1.725, z), dark)
	mb.add_box(Vector3(0.9, 0.05, 1.0), Vector3(0, 2.75, 0.1), yellow)
	# Las ruedas.
	for x in [-0.46, 0.46]:
		for z in [-0.45, 0.6]:
			mb.add_cylinder(0.2, 0.14, Vector3(x, 0.2, z), dark.darkened(0.5), Vector3(0, 0, PI * 0.5))
	# El mástil (las horquillas suben por él).
	for x in [-0.3, 0.3]:
		mb.add_box(Vector3(0.08, 2.3, 0.08), Vector3(x, 1.15, -0.72), dark)
	mb.add_box(Vector3(0.68, 0.06, 0.08), Vector3(0, 2.27, -0.72), dark)
	mb.commit_to(self, "Body")
	# El carro: la placa y las dos horquillas, que suben y bajan por el mástil con la tarima.
	_carriage = Node3D.new()
	_carriage.name = "Carriage"
	add_child(_carriage)
	var forks := MeshBuilder.new()
	forks.add_box(Vector3(0.72, 0.42, 0.04), Vector3(0, 0.33, -0.78), dark)
	for x in [-0.3, 0.3]:
		forks.add_box(Vector3(0.1, 0.04, 1.11), Vector3(x, 0.12, -1.355), dark)
	forks.commit_to(_carriage, "Forks")
	# La tarima con cajas (se ve mientras la lleva), en la punta de las horquillas.
	_load = Node3D.new()
	_load.name = "Load"
	_carriage.add_child(_load)
	var load_mb := MeshBuilder.new()
	load_mb.add_box(Vector3(0.9, 0.1, 0.9), Vector3(0, 0.19, -1.46), Palette.color("madera_clara"))
	var box_path := PlantLineView.KENNEY % "box-small"
	var box := load(box_path) as ArrayMesh if ResourceLoader.exists(box_path) else null
	for i in 4:
		var at := Vector3(-0.22 + 0.44 * (i % 2), 0.24, -1.68 + 0.44 * (i / 2))
		if box:
			load_mb.add_mesh(box, Transform3D(Basis.from_scale(Vector3(0.8, 0.6, 0.8)), at))
		else:
			load_mb.add_box(Vector3(0.4, 0.3, 0.4), at + Vector3(0, 0.15, 0), Palette.color("madera_clara"))
	load_mb.commit_to(_load, "Boxes")
	_load.visible = false
	# El surtidor, de pie sobre el cuerpo (chaleco amarillo y gorra).
	_driver = Node3D.new()
	_driver.name = "Driver"
	_driver.position = Vector3(0, 0.73, 0.2)
	add_child(_driver)
	var look := NpcVisuals.Look.random("")
	look.shirt = Palette.color("dorado_moneda")
	look.hat = CustomerType.Hat.CAP
	look.hat_color = Palette.color("blanco_nordico")
	look.extras = ["boots"]
	NpcVisuals.build_person(_driver, look, false)
	for node in find_children("*", "GeometryInstance3D", true, false):
		(node as GeometryInstance3D).visibility_range_end = VISIBLE_RANGE
	# Revisión ronda 2: espera el camión casi siempre en medio del portón, por donde pasa el jugador. Quieto, su cuerpo
	# choca (no se lo atraviesa ni la cámara se mete adentro); andando no, y como frena si el jugador se le acerca,
	# nunca lo empuja ni lo encierra.
	var body := StaticBody3D.new()
	body.name = "Choque"
	body.collision_layer = PlantLineView.LAYER_WORLD
	body.collision_mask = 0
	_body_shape = CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = BODY_SIZE
	_body_shape.shape = box_shape
	_body_shape.position = BODY_CENTER
	body.add_child(_body_shape)
	add_child(body)
	_steps = [{"do": "plan"}]


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and _body_shape:
		_body_shape.set_deferred("disabled", not is_visible_in_tree())


## true si el choque del cuerpo está prendido (para las pruebas).
func blocks_player() -> bool:
	return _body_shape != null and not _body_shape.disabled


## Avanza el montacargas (delta en segundos, ya con la velocidad del juego). `blocker` es el jugador.
func update(delta: float, blocker: Node3D) -> void:
	if not visible or delta <= 0.0:
		return
	var before := transform
	_advance(delta, blocker)
	var still := transform.is_equal_approx(before)
	# Quieto choca, salvo con el jugador tocándolo: entonces espera a que se quite (revisión ronda 3).
	var solid := still and not touches(blocker)
	if _body_shape and _body_shape.disabled == solid:
		_body_shape.disabled = not solid


## true si el jugador (su centro, visto desde arriba) está a menos de PLAYER_TOUCH del cuerpo del montacargas.
func touches(blocker: Node3D) -> bool:
	if blocker == null or not is_instance_valid(blocker) or not blocker.is_inside_tree() or not is_inside_tree():
		return false
	var p := to_local(blocker.global_position)
	return absf(p.x - BODY_CENTER.x) < BODY_SIZE.x * 0.5 + PLAYER_TOUCH \
		and absf(p.z - BODY_CENTER.z) < BODY_SIZE.z * 0.5 + PLAYER_TOUCH


func _advance(delta: float, blocker: Node3D) -> void:
	# Varios pasos instantáneos (cargar, dejar) pueden ir en el mismo cuadro. Un paso que cambia la lista (planear,
	# salir del camión que se va) devuelve false, así que solo se quita el paso que terminó.
	for i in 8:
		if _steps.is_empty():
			_steps = [{"do": "plan"}]
		if not _run(_steps[0], delta, blocker):
			return
		_steps.pop_front()


## La altura de las horquillas (0 = en el piso).
func lift() -> float:
	return _carriage.position.y


## Hace un paso; true si terminó.
func _run(step: Dictionary, delta: float, blocker: Node3D) -> bool:
	match str(step["do"]):
		"plan":
			_plan()
			return false
		"wait":
			_wait += delta
			if _wait < float(step["s"]):
				return false
			_wait = 0.0
			return true
		"lift":
			var to := float(step["to"])
			_carriage.position.y = move_toward(_carriage.position.y, to, LIFT_RATE * delta)
			return is_equal_approx(_carriage.position.y, to)
		"face":
			return _turn(facing(step["dir"]), delta, blocker)
		"go":
			return _go(step, delta, blocker)
		"pick":
			carrying = true
			_load.visible = true
			return true
		"truck":
			return truck_ready
		"drop":
			carrying = false
			_load.visible = false
			delivered += 1
			return true
	return true


## El próximo viaje: si lleva una tarima, al camión; si hay cajas para subir, al cuarto frío que le toca (se turnan
## las líneas abiertas); si no, espera en su sitio.
func _plan() -> void:
	if carrying:
		_steps = _delivery()
		return
	var li := -1
	if work:
		for k in COLD_Z.size():
			var candidate := (_next_line + k) % COLD_Z.size()
			if candidate < lines_open.size() and lines_open[candidate]:
				li = candidate
				break
	if li < 0:
		_steps = [{"do": "wait", "s": 0.5}, {"do": "plan"}]
		return
	_next_line = (li + 1) % COLD_Z.size()
	var front := Vector3(COLD_FRONT_X, 0, COLD_Z[li])
	_steps = [
		{"do": "lift", "to": 0.0},
		{"do": "go", "to": front, "speed": SPEED},
		{"do": "face", "dir": Vector3.LEFT},
		{"do": "go", "to": Vector3(COLD_PICK_X, 0, COLD_Z[li]), "speed": SLOW},
		{"do": "wait", "s": STOP_SECONDS},
		{"do": "pick"},
		{"do": "lift", "to": CARRY_LIFT},
		{"do": "go", "to": front, "speed": SLOW, "back": true},
	]
	_steps.append_array(_delivery())


## Hasta el sitio de giro, frente al camión: lo espera, sube las horquillas, mete la tarima por las puertas de atrás,
## la deja y sale en reversa.
func _delivery() -> Array[Dictionary]:
	var steps: Array[Dictionary] = [
		{"do": "go", "to": TURN_SPOT, "speed": SPEED},
		{"do": "face", "dir": Vector3.RIGHT},
		{"do": "truck"},
		{"do": "lift", "to": TRUCK_LIFT},
		{"do": "go", "to": TRUCK_SPOT, "speed": SLOW, "into_truck": true},
		{"do": "drop"},
		{"do": "wait", "s": STOP_SECONDS},
		{"do": "go", "to": TURN_SPOT, "speed": SLOW, "back": true},
		{"do": "lift", "to": 0.0},
		{"do": "plan"},
	]
	return steps


## Anda hasta un punto: primero gira en su sitio hacia donde va (o de espaldas, en reversa) y después avanza.
func _go(step: Dictionary, delta: float, blocker: Node3D) -> bool:
	# Si el camión se va mientras entra, sale en reversa con la tarima, baja las horquillas y lo vuelve a esperar.
	if step.get("into_truck", false) and not truck_ready:
		_steps = [{"do": "go", "to": TURN_SPOT, "speed": SLOW, "back": true}, {"do": "lift", "to": CARRY_LIFT}, {"do": "plan"}]
		return false
	var target: Vector3 = step["to"]
	var to := target - position
	to.y = 0.0
	var dist := to.length()
	if dist < 0.005:
		position = Vector3(target.x, position.y, target.z)
		return true
	var dir := to / dist
	var back: bool = step.get("back", false)
	if not _turn(facing(-dir if back else dir), delta, blocker):
		return false
	if _blocked(blocker, dir):
		return false
	position += dir * minf(float(step["speed"]) * delta, dist)
	return false


## Gira en su sitio hacia `want`; true cuando ya mira hacia allá.
func _turn(want: float, delta: float, blocker: Node3D) -> bool:
	var diff := wrapf(want - rotation.y, -PI, PI)
	if absf(diff) < 0.001:
		rotation.y = want
		return true
	# Las horquillas barren un círculo de casi 2 m: si el jugador está ahí, espera.
	if blocker and is_instance_valid(blocker):
		var rel := blocker.global_position - global_position
		rel.y = 0.0
		if rel.length() < CLEARANCE:
			return false
	var step := TURN_RATE * delta
	if absf(diff) <= step:
		rotation.y = want
		return true
	rotation.y = wrapf(rotation.y + signf(diff) * step, -PI, PI)
	return false


func _blocked(blocker: Node3D, dir: Vector3) -> bool:
	if blocker == null or not is_instance_valid(blocker):
		return false
	var rel := blocker.global_position - global_position
	rel.y = 0.0
	# Adelante frena a CLEARANCE; al lado o detrás, si el jugador lo toca (revisión ronda 3: andando no tiene choque y
	# el jugador se le metía por el costado).
	return (rel.length() < CLEARANCE and rel.normalized().dot(dir) > 0.3) or touches(blocker)


## El giro (rotation.y) con el que las horquillas miran hacia `dir`.
static func facing(dir: Vector3) -> float:
	return atan2(-dir.x, -dir.z)


## Las piezas que pueden chocar, en el mundo, sacadas de sus mallas: [nombre, Transform3D, AABB local]. El cuerpo
## incluye el mástil, la jaula y las ruedas; la tarima va solo si la lleva.
func collision_boxes() -> Array:
	var out := []
	out.append(["body", global_transform, (get_node("Body") as MeshInstance3D).get_aabb()])
	out.append(["forks", _carriage.global_transform, (_carriage.get_node("Forks") as MeshInstance3D).get_aabb()])
	if _load.visible:
		out.append(["pallet", _load.global_transform, (_load.get_node("Boxes") as MeshInstance3D).get_aabb()])
	return out
