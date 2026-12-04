class_name FpHands
extends Node3D
## Manos del pescadero en primera persona (Paso 6, docs/ESTILO.md): aparecen mientras se trabaja
## (mantener clic) y llevan la herramienta de ese trabajo: el escamador al escamar, el cuchillo al
## eviscerar o filetear, la macheta al cortar postas, papel al empacar, la esponja al limpiar, el
## rodillo al pintar y la llana al resanar, cambiar baldosas o poner vidrios (los tubos y los cables
## son minijuegos con su propia pantalla). Se mueven al ritmo del trabajo. Van pegadas a la cámara de
## primera persona; en tercera persona y en el modo foto no se ven. Si hay una pared muy cerca, se
## acercan a la cámara para no meterse en ella. Es solo dibujo: no cambian el juego.

enum Tool { NONE, SCALER, KNIFE, CLEAVER, PAPER, SPONGE, ROLLER, TROWEL }

## Dónde descansan las manos frente a la cámara (metros, mirando hacia -Z).
## (A 0,45 m y 0,17 m por debajo de la mirada se ven con campos de visión desde 55°.)
const RIGHT_REST := Vector3(0.16, -0.16, -0.45)
const LEFT_REST := Vector3(-0.19, -0.18, -0.47)
## Qué tan rápido aparecen y se van (por segundo).
const FADE_SPEED := 6.0
## Con una pared a menos de esta distancia (m) las manos se acercan a la cámara.
const WALL_DISTANCE := 0.8

var player: Player
var tool := Tool.NONE
## 0 = escondidas, 1 = en su sitio (sube desde abajo de la pantalla).
var _shown := 0.0
var _phase := 0.0
var _working := false
var _right: Node3D
var _left: Node3D
var _tools := {}
## 1 = manos en su sitio; menos si hay una pared cerca (se acercan a la cámara).
var _reach := 1.0


func _ready() -> void:
	_right = _build_hand(true)
	_left = _build_hand(false)
	for t in [Tool.SCALER, Tool.KNIFE, Tool.CLEAVER, Tool.PAPER, Tool.SPONGE, Tool.ROLLER, Tool.TROWEL]:
		var mi := MeshInstance3D.new()
		mi.mesh = _tool_mesh(t)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		_right.add_child(mi)
		_tools[t] = mi
	visible = false


## Herramienta que corresponde al objeto en el que se trabaja (NONE si no hay trabajo).
static func tool_for(target: Object) -> Tool:
	if target == null:
		return Tool.NONE
	if target is CuttingBoard:
		return tool_for_step((target as CuttingBoard).get_current_step())
	if target is PlantStation:
		return tool_for_station((target as PlantStation).station_key())
	if target is RenoPaintPanel:
		return Tool.ROLLER
	if target is RenoObject:
		# Nombres de LocalData.TASKS: resanar, cambiar baldosas y poner vidrios van con la llana.
		match (target as RenoObject).task:
			"crack", "tile", "window":
				return Tool.TROWEL
			_:
				return Tool.SPONGE
	return Tool.SPONGE


func _process(delta: float) -> void:
	if player == null:
		return
	var working: Object = player.interactor.work_target if player.interactor else null
	var hidden := player.third_person or not get_tree().get_nodes_in_group("photo_mode_on").is_empty()
	var want := tool_for(working) if not hidden else Tool.NONE
	if want != Tool.NONE:
		if want != tool or not _working:
			# Al empezar a trabajar, la mano arranca en el golpe: el primer sonido suena de una vez (Fase 19) y cae con
			# la herramienta abajo; después los dos van al mismo ritmo (FpHands.strokes_per_second).
			_phase = PI
		if want != tool:
			_set_tool(want)
		_shown = minf(1.0, _shown + delta * FADE_SPEED)
		# En la finca, al ritmo de la estación (la misma mejora que usa su sonido, D-328); en lo demás, la herramienta.
		var factor := speed_factor(tool)
		if working is PlantStation and (working as PlantStation).site:
			var st := working as PlantStation
			factor = clampf(st.site.manual_multiplier(st.station_key()), 0.6, 3.0)
		_phase += delta * _rate(tool) * factor
	else:
		_shown = maxf(0.0, _shown - delta * FADE_SPEED)
	_working = want != Tool.NONE
	visible = _shown > 0.0
	if visible:
		_reach = lerpf(_reach, _wall_reach(), clampf(delta * 12.0, 0.0, 1.0))
		_pose()


## Qué tan adelante pueden ir las manos: si la cámara tiene una pared a menos de WALL_DISTANCE,
## se acercan (hasta la mitad) para no atravesarla.
func _wall_reach() -> float:
	var cam := get_parent() as Camera3D
	if cam == null or not is_inside_tree():
		return 1.0
	var from := cam.global_position
	var query := PhysicsRayQueryParameters3D.create(from, from - cam.global_basis.z * WALL_DISTANCE)
	if player:
		query.exclude = [player.get_rid()]
	var hit := cam.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return 1.0
	return clampf(from.distance_to(hit.position) / WALL_DISTANCE, 0.5, 1.0)


func _set_tool(t: Tool) -> void:
	tool = t
	for key in _tools:
		(_tools[key] as Node3D).visible = key == t


## Con mejores herramientas las manos van más rápido (como el trabajo; cansado, más lento). Fase 12, Paso 3.
## La herramienta de cada paso de la tabla.
static func tool_for_step(step: int) -> Tool:
	match step:
		FishOrder.Step.SCALE:
			return Tool.SCALER
		FishOrder.Step.STEAKS:
			return Tool.CLEAVER
		FishOrder.Step.PACK:
			return Tool.PAPER
	return Tool.KNIFE


## Fase 19 (jurado de sensación): en la finca, la herramienta de cada estación (antes, la esponja en todas). Limpiar el
## pescado va con el escamador (D-328), lavar con la esponja, eviscerar y filetear con el cuchillo, cortar con la macheta
## y lo demás (empacar, congelar, los rayos X) con las manos y el papel.
static func tool_for_station(key: String) -> Tool:
	match key:
		"ST_RECEPTION", "ST_GRADING":
			return Tool.SCALER
		"ST_WASHING", "ST_TANKS":
			return Tool.SPONGE
		"ST_GUTTING", "ST_FILLETING":
			return Tool.KNIFE
		"ST_CUTTING", "ST_SPLITTING", "ST_LEGS":
			return Tool.CLEAVER
	return Tool.PAPER


## Golpes por segundo de cada herramienta (a la velocidad de siempre): el sonido del trabajo va a este ritmo, para
## que caiga con la mano (el jurado: la tabla sonaba 2,9 veces por segundo y la macheta bajaba 1,6).
static func strokes_per_second(t: Tool) -> float:
	return _rate(t) / TAU


static func speed_factor(t: Tool) -> float:
	var effect := ""
	match t:
		Tool.SCALER:
			effect = "scale_speed"
		Tool.KNIFE, Tool.CLEAVER:
			effect = "cut_speed"
		Tool.PAPER:
			effect = "pack_speed"
		Tool.SPONGE:
			effect = "clean_speed"
		Tool.TROWEL, Tool.ROLLER:
			effect = "repair_speed"
	var f := GameState.tool_effect(effect) if effect != "" else 1.0
	return clampf(f * GameState.work_speed_multiplier(), 0.6, 3.0)


## Golpes por segundo de cada trabajo (en radianes de la fase).
static func _rate(t: Tool) -> float:
	match t:
		Tool.SCALER:
			return TAU * 3.0
		Tool.CLEAVER:
			return TAU * 1.6
		Tool.KNIFE:
			return TAU * 1.2
		Tool.SPONGE, Tool.TROWEL:
			return TAU * 2.0
		Tool.ROLLER:
			return TAU * 1.0
	return TAU * 1.0


## Mueve las manos según la herramienta (y las baja fuera de la pantalla al esconderlas).
func _pose() -> void:
	var drop := Vector3(0, -0.35 * (1.0 - _shown) * (1.0 - _shown), 0)
	var s := sin(_phase)
	var c := cos(_phase)
	var r_pos := RIGHT_REST
	# La herramienta apunta hacia adelante, al centro y un poco arriba: así se ve entera.
	var r_rot := Vector3(0.3, 0.55, 0)
	var l_pos := LEFT_REST
	var l_rot := Vector3(0.25, -0.5, 0.2)
	match tool:
		Tool.SCALER:
			# Pasadas cortas y rápidas de la cola a la cabeza.
			r_pos += Vector3(0.0, 0.01 * absf(c), s * 0.07)
			r_rot += Vector3(0.15 * s, 0, 0)
		Tool.KNIFE:
			# Cortes largos y parejos.
			r_pos += Vector3(s * 0.05, -0.01 * absf(s), c * 0.03)
			r_rot += Vector3(0, 0.15 * s, 0)
		Tool.CLEAVER:
			# Golpes de arriba abajo con la hoja de canto, a la derecha del pescado (no tapa el centro).
			var chop := pow(maxf(0.0, s), 0.5)
			r_pos += Vector3(0.05, 0.07 * chop - 0.05, 0.02)
			r_rot = Vector3(0.45 * chop - 0.25, 0.25, 0)
		Tool.PAPER:
			# Las dos manos doblan el papel.
			r_pos += Vector3(-0.04 * absf(s), 0.01 * s, 0)
			l_pos += Vector3(0.04 * absf(s), 0.01 * s, 0)
		Tool.SPONGE, Tool.TROWEL:
			# Círculos para fregar o pasar la llana.
			r_pos += Vector3(c * 0.05, s * 0.03, 0)
		Tool.ROLLER:
			# Rodillo de arriba abajo.
			r_pos += Vector3(0, s * 0.1, 0)
	# Con una pared cerca, las manos se acercan a la cámara.
	r_pos.z *= _reach
	l_pos.z *= _reach
	_right.position = r_pos + drop
	_right.rotation = r_rot
	_left.position = l_pos + drop
	_left.rotation = l_rot
	# La mano izquierda solo sale cuando ayuda (sostener el pescado o doblar el papel).
	_left.visible = tool in [Tool.SCALER, Tool.KNIFE, Tool.CLEAVER, Tool.PAPER]


## Mano derecha: puño redondeado con el pulgar encima; la izquierda, abierta (sostiene el pescado o
## el papel). El antebrazo (el pescadero va de manga corta) es redondo, como el de las personas, y
## baja hacia atrás hasta salir por el borde de abajo de la pantalla.
func _build_hand(right: bool) -> Node3D:
	var hand := Node3D.new()
	hand.name = "HandR" if right else "HandL"
	add_child(hand)
	var mb := MeshBuilder.new()
	var skin := NpcVisuals.SKIN_TONES[2]
	var side := 1.0 if right else -1.0
	# Antebrazo: de la muñeca hacia abajo y atrás (se sale de la pantalla).
	mb.add_capsule_rotated(0.036, 0.36, Vector3(0, -0.09, 0.15), skin, Vector3(PI * 0.5 + 0.585, 0, 0), Vector3(1.0, 0.92, 1.0))
	if right:
		# Puño cerrado (agarra el mango) y el pulgar por encima.
		mb.add_sphere(0.05, Vector3(0, 0, -0.03), skin, Vector3(1.0, 0.85, 1.05), 10, 6)
		mb.add_capsule_rotated(0.016, 0.06, Vector3(-0.03, 0.03, -0.06), skin, Vector3(PI * 0.5, 0.35, 0), Vector3.ONE)
		# Dedos doblados alrededor del mango (G4): se ven los nudillos, como en las manos de la gente.
		for i in 4:
			var x := -0.027 + i * 0.018
			mb.add_capsule_rotated(0.011, 0.034, Vector3(x, -0.018, -0.066), skin, Vector3(0.35, 0, 0), Vector3.ONE)
	else:
		# Mano abierta: palma y cuatro dedos juntos, un poco curvos; el pulgar abierto.
		mb.add_sphere(0.048, Vector3(0, -0.005, -0.03), skin, Vector3(1.0, 0.45, 1.1), 10, 6)
		for i in 4:
			var x := -0.03 + i * 0.02
			mb.add_capsule_rotated(0.01, 0.07 - absf(i - 1.5) * 0.01, Vector3(x, -0.012, -0.095), skin, Vector3(PI * 0.5 - 0.15, 0, 0), Vector3.ONE)
		mb.add_capsule_rotated(0.012, 0.055, Vector3(side * -0.05, 0.0, -0.05), skin, Vector3(PI * 0.5, side * -0.7, 0), Vector3.ONE)
	var mi := mb.commit_to(hand, "Mesh")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return hand


## Malla de cada herramienta, en la mano derecha: el mango sale del puño hacia adelante (-Z) y lo
## que trabaja queda con su cara ancha hacia arriba, para que se vea desde los ojos del pescadero.
static func _tool_mesh(t: Tool) -> ArrayMesh:
	var mb := MeshBuilder.new()
	var steel := Palette.color("zinc").lightened(0.35)
	var wood := Palette.color("madera_oscura")
	var grip := Palette.color("azul_noche")
	match t:
		Tool.SCALER:
			# Escamador: mango de madera y cabeza de acero con dientes.
			mb.add_box(Vector3(0.035, 0.035, 0.13), Vector3(0, 0.005, -0.12), wood)
			mb.add_box(Vector3(0.085, 0.014, 0.1), Vector3(0, 0.0, -0.23), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
			for i in 5:
				mb.add_box(Vector3(0.085, 0.01, 0.008), Vector3(0, 0.01, -0.19 - i * 0.02), Palette.color("hierro"))
		Tool.KNIFE:
			# Cuchillo: mango oscuro y hoja larga y plana que termina en punta (la punta sigue la hoja).
			mb.add_capsule_rotated(0.017, 0.12, Vector3(0, 0.005, -0.11), grip, Vector3(PI * 0.5, 0, 0), Vector3.ONE)
			mb.add_box(Vector3(0.04, 0.006, 0.2), Vector3(0.0, 0.0, -0.27), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
			mb.add_prism(Vector3(0.04, 0.05, 0.006), Vector3(0.0, 0.0, -0.395), steel, Vector3(-PI * 0.5, 0, 0))
		Tool.CLEAVER:
			# Macheta: hoja ancha de canto (el filo hacia abajo), como se pica de verdad.
			mb.add_capsule_rotated(0.018, 0.12, Vector3(0, 0.005, -0.11), wood, Vector3(PI * 0.5, 0, 0), Vector3.ONE)
			mb.add_box(Vector3(0.008, 0.1, 0.17), Vector3(0, -0.035, -0.24), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
		Tool.PAPER:
			# Papel de envolver entre las dos manos.
			mb.add_box(Vector3(0.36, 0.004, 0.26), Vector3(-0.17, -0.03, -0.1), Color(0.93, 0.89, 0.8))
		Tool.SPONGE:
			mb.add_box(Vector3(0.13, 0.06, 0.09), Vector3(0, -0.05, -0.08), Palette.color("ocre"))
			mb.add_box(Vector3(0.13, 0.018, 0.09), Vector3(0, -0.088, -0.08), Palette.color("verde_colonial"))
		Tool.ROLLER:
			mb.add_box(Vector3(0.034, 0.034, 0.11), Vector3(0, 0, -0.08), wood)
			mb.add_box(Vector3(0.014, 0.17, 0.014), Vector3(0, 0.09, -0.14), steel)
			mb.add_cylinder(0.04, 0.22, Vector3(0, 0.18, -0.14), Palette.color("cal_blanca"), Vector3(0, 0, PI * 0.5))
		Tool.TROWEL:
			# Llana: plancha de acero plana.
			mb.add_box(Vector3(0.034, 0.034, 0.1), Vector3(0, 0.005, -0.1), wood)
			mb.add_box(Vector3(0.13, 0.006, 0.17), Vector3(0, -0.01, -0.23), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
	return mb.commit()

