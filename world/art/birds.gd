class_name Birds
extends Node3D
## Palomas en el barrio, Girón y Floridablanca, y gaviotas en el muelle de Noruega (Paso 6,
## docs/ESTILO.md): caminan a saltitos y picotean en un rincón libre del andén (lejos del camino de
## los clientes) y salen volando cuando el jugador se acerca; un rato después vuelven. Son solo
## adorno: no tienen choque ni cambian nada del juego. Cada ave es una malla pequeña sin sombra
## que se apaga a lo lejos.

## Rincones de cada zona: [centro, radio, cuántas aves]. Lejos del carril de los clientes (z 6,4).
const SPOTS := {
	"barrio": [[Vector3(-18.0, 0.15, -5.4), 1.2, 4], [Vector3(17.0, 0.15, -5.6), 1.0, 3]],
	"plaza": [[Vector3(-13.0, 0.012, 1.2), 1.2, 4], [Vector3(15.0, 0.012, 1.0), 1.0, 3]],
	"giron": [[Vector3(-14.0, 0.0, -1.0), 1.5, 4], [Vector3(20.0, 0.0, 0.0), 1.2, 3]],
	"floridablanca": [[Vector3(-16.0, 0.04, -1.0), 1.4, 4], [Vector3(18.0, 0.04, 0.5), 1.0, 3]],
	"noruega": [[Vector3(-14.0, 0.06, 12.5), 1.2, 3], [Vector3(16.0, 0.06, 12.0), 1.0, 2]],
	# Fase 16: gaviotas en el muelle de la finca (las tablas están a 0,3 m), lejos de la grúa y de los barcos.
	"finca": [[Vector3(-32.0, 0.3, -51.5), 1.6, 4], [Vector3(-6.0, 0.3, -50.5), 1.2, 3]],
}
## Distancia a la que el jugador las espanta.
const SCARE_DISTANCE := 2.6
## Al espantarse suben primero en vertical (metros) y luego se van a lo largo de la calle: así no
## atraviesan las fachadas. En la plaza suben poco (hay techo) y se van por el pasillo.
const CLIMB := {"plaza": 2.2}
const CLIMB_DEFAULT := 5.5
## Segundos que pasan lejos antes de volver.
const AWAY_TIME := 9.0
## A partir de esta distancia de la cámara no se dibujan.
const VISIBLE_RANGE := 45.0

enum State { GROUND, FLY_AWAY, AWAY, FLY_BACK }

## Quién las espanta: el jugador y los clientes de la calle.
var follow: Node3D
var spawner: CustomerSpawner
## Distancia a la que las espanta un cliente (pasan más cerca que el jugador).
const NPC_SCARE_DISTANCE := 1.3
var count := 0
var _birds: Array[Dictionary] = []
var _gull := false
var _climb := CLIMB_DEFAULT
var _rng := RandomNumberGenerator.new()
var _mesh_ground: ArrayMesh
var _mesh_up: ArrayMesh
var _mesh_down: ArrayMesh


## Pone las aves de la zona en `site` (si la zona tiene rincones). Devuelve el nodo o null.
static func build(site: Node3D, zone: String, scarer: Node3D = null) -> Birds:
	if not SPOTS.has(zone):
		return null
	var b := Birds.new()
	b.name = "Birds"
	b.follow = scarer
	b._gull = zone in ["noruega", "finca"]
	b._climb = CLIMB.get(zone, CLIMB_DEFAULT)
	site.add_child(b)
	b._spawn(SPOTS[zone])
	return b


func _spawn(spots: Array) -> void:
	_rng.seed = 4242
	_mesh_ground = _bird_mesh(0)
	_mesh_up = _bird_mesh(1)
	_mesh_down = _bird_mesh(-1)
	for spot: Array in spots:
		var center: Vector3 = spot[0]
		var radius: float = spot[1]
		for i in int(spot[2]):
			var mi := MeshInstance3D.new()
			mi.mesh = _mesh_ground
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = VISIBLE_RANGE
			add_child(mi)
			var home := center + Vector3(_rng.randf_range(-radius, radius), 0, _rng.randf_range(-radius, radius) * 0.6)
			mi.position = home
			mi.rotation.y = _rng.randf() * TAU
			_birds.append({"node": mi, "center": center, "radius": radius, "home": home, "state": State.GROUND,
				"timer": _rng.randf_range(0.5, 3.0), "target": home, "peck": 0.0, "flap": 0.0,
				"away": Vector3.ZERO, "leg": 0})
			count += 1


func _process(delta: float) -> void:
	var player: Variant = _player_position()
	var people: Array[Vector3] = []
	if spawner and is_instance_valid(spawner):
		for c in spawner.customers:
			if is_instance_valid(c):
				people.append((c as Node3D).global_position)
	for b in _birds:
		if b.state == State.GROUND:
			var mi := b.node as MeshInstance3D
			for p in people:
				if Vector2(mi.global_position.x - p.x, mi.global_position.z - p.z).length() < NPC_SCARE_DISTANCE:
					_take_off(b, p)
					break
		_update_bird(b, delta, player)


func _player_position() -> Variant:
	if follow and is_instance_valid(follow):
		return follow.global_position
	return null


func _update_bird(b: Dictionary, delta: float, player: Variant) -> void:
	var mi := b.node as MeshInstance3D
	match b.state:
		State.GROUND:
			if player is Vector3 and Vector2(mi.global_position.x - player.x, mi.global_position.z - player.z).length() < SCARE_DISTANCE:
				_take_off(b, player)
				return
			b.timer -= delta
			if b.timer <= 0.0:
				# Siguiente saltito o picotazo.
				if _rng.randf() < 0.55:
					var c: Vector3 = b.center
					b.target = c + Vector3(_rng.randf_range(-b.radius, b.radius), 0, _rng.randf_range(-b.radius, b.radius) * 0.6)
				else:
					b.peck = 0.5
				b.timer = _rng.randf_range(0.6, 2.2)
			var to: Vector3 = b.target - mi.position
			to.y = 0.0
			if to.length() > 0.03:
				var step := minf(to.length(), delta * (0.9 if _gull else 0.6))
				mi.position += to.normalized() * step
				mi.rotation.y = lerp_angle(mi.rotation.y, atan2(-to.x, -to.z), clampf(delta * 8.0, 0.0, 1.0))
				# Saltitos al caminar.
				mi.position.y = (b.center as Vector3).y + absf(sin(Time.get_ticks_msec() * 0.018 + b.radius)) * 0.02
			else:
				mi.position.y = (b.center as Vector3).y
			# Picotazo: se inclina hacia adelante y vuelve.
			b.peck = maxf(0.0, b.peck - delta)
			mi.rotation.x = -sin(b.peck / 0.5 * PI) * 0.6 if b.peck > 0.0 else 0.0
		State.FLY_AWAY, State.FLY_BACK:
			b.flap += delta * (11.0 if not _gull else 6.0)
			mi.mesh = _mesh_up if sin(b.flap) > 0.0 else _mesh_down
			var to: Vector3 = b.target - mi.position
			var speed := 6.0 if b.state == State.FLY_AWAY else 4.0
			if to.length() < 0.15:
				if b.leg == 0:
					# Llegó arriba (al irse) o encima de su rincón (al volver): sigue el segundo tramo.
					b.leg = 1
					b.target = b.away if b.state == State.FLY_AWAY else b.home
					return
				if b.state == State.FLY_AWAY:
					b.state = State.AWAY
					b.timer = AWAY_TIME + _rng.randf_range(0.0, 4.0)
					mi.visible = false
				else:
					b.state = State.GROUND
					b.timer = _rng.randf_range(0.5, 2.0)
					mi.mesh = _mesh_ground
					mi.rotation.x = 0.0
				return
			mi.position += to.normalized() * minf(to.length(), delta * speed)
			if Vector2(to.x, to.z).length() > 0.05:
				mi.rotation.y = lerp_angle(mi.rotation.y, atan2(-to.x, -to.z), clampf(delta * 6.0, 0.0, 1.0))
			mi.rotation.x = clampf(to.normalized().y, -0.5, 0.5) * 0.6
		State.AWAY:
			b.timer -= delta
			# Vuelven cuando se cumple el tiempo y el jugador ya no está cerca.
			if b.timer <= 0.0 and (not player is Vector3 or Vector2((b.home as Vector3).x - player.x, (b.home as Vector3).z - player.z).length() > SCARE_DISTANCE * 2.0):
				b.state = State.FLY_BACK
				b.leg = 0
				b.target = (b.home as Vector3) + Vector3(0, _climb, 0)
				mi.position = b.away
				mi.visible = true


func _take_off(b: Dictionary, player: Vector3) -> void:
	var mi := b.node as MeshInstance3D
	var away := mi.position - (player - global_position)
	# Se van a lo largo de la calle (en X), hacia el lado contrario de quien las espantó.
	var dir := Vector3(signf(away.x) if absf(away.x) > 0.01 else 1.0, 0, 0)
	b.state = State.FLY_AWAY
	b.leg = 0
	b.target = mi.position + Vector3(_rng.randf_range(-0.3, 0.3), _climb + _rng.randf_range(0.0, 1.0), _rng.randf_range(-0.3, 0.3))
	b.away = (b.target as Vector3) + dir * 14.0 + Vector3(0, _rng.randf_range(0.5, 2.0), _rng.randf_range(-1.0, 1.0))
	b.flap = _rng.randf() * TAU
	b.peck = 0.0


## Malla del ave: alas recogidas (0), arriba (1) o abajo (-1). Mira hacia -Z.
func _bird_mesh(wings: int) -> ArrayMesh:
	var mb := MeshBuilder.new()
	var body := Palette.color("blanco_nordico") if _gull else Palette.color("hierro").lightened(0.25)
	var wing := Palette.color("acera").darkened(0.1) if _gull else Palette.color("hierro").lightened(0.1)
	var head := Palette.color("blanco_nordico") if _gull else Palette.color("hierro").lightened(0.05)
	var beak := Palette.color("ocre") if _gull else Palette.color("asfalto")
	var s := 1.35 if _gull else 1.0
	mb.add_sphere(0.075 * s, Vector3(0, 0.1 * s, 0), body, Vector3(0.8, 0.75, 1.3), 8, 4)
	mb.add_sphere(0.042 * s, Vector3(0, 0.17 * s, -0.08 * s), head, Vector3.ONE, 8, 4)
	mb.add_cone(0.0, 0.012 * s, 0.035 * s, Vector3(0, 0.165 * s, -0.125 * s), beak, Vector3(-PI * 0.5, 0, 0))
	mb.add_box(Vector3(0.06, 0.012, 0.07) * s, Vector3(0, 0.1 * s, 0.12 * s), wing, Vector3(0.25, 0, 0))
	if not _gull:
		# Cuello tornasolado de la paloma.
		mb.add_sphere(0.045 * s, Vector3(0, 0.13 * s, -0.055 * s), Palette.color("verde_colonial").lerp(Palette.color("lila"), 0.5), Vector3(1.0, 0.8, 0.8), 8, 4)
	for side: float in [-1.0, 1.0]:
		var angle := 0.0
		match wings:
			1:
				angle = side * 0.9
			-1:
				angle = -side * 0.35
		if wings == 0:
			# Alas plegadas sobre el lomo.
			mb.add_sphere(0.05 * s, Vector3(side * 0.034 * s, 0.13 * s, 0.03 * s), wing, Vector3(0.65, 0.4, 1.55), 8, 4)
		else:
			mb.add_box(Vector3(0.17, 0.012, 0.09) * s, Vector3(side * 0.1 * s, 0.11 * s, 0.0), wing, Vector3(0, 0, angle))
		# Patas.
		mb.add_box(Vector3(0.008, 0.05, 0.008) * s, Vector3(side * 0.02 * s, 0.025 * s, 0.01), Palette.color("coral"))
	if wings == 0:
		# Sombrita en el piso (las aves no proyectan sombra): así no parecen flotar.
		mb.add_cylinder(0.075 * s, 0.002, Vector3(0, 0.002, 0.01), Color(0.22, 0.22, 0.24), Vector3.ZERO, Vector3(1.0, 1.0, 1.4))
	return mb.commit()
