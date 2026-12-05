class_name PlantLineView
extends Node3D
## El dibujo de una línea de la planta (Fase 13), todo en gris primero: la banda con sus patas, las cinco
## estaciones con su letrero, la máquina de la especie, el cuarto frío, el tablero y, si la línea está cerrada,
## la lona que la tapa con el letrero de su puerta. Cada cuadro pone las bandejas donde dice el modelo
## (GameState.plant): en la fila antes de cada estación o en la estación, y se deslizan de un lugar al otro.
## Los letreros dicen qué estación no tiene operario y cuál no da abasto, con color y además un ícono (D-271).

## La línea a lo largo de x; el jugador trabaja del lado +z de la banda y los operarios del lado -z.
const STATION_X: Array[float] = [-8.0, -4.5, -1.0, 2.5, 6.0]
const BELT_X0 := -10.9
const BELT_X1 := 7.6
const BELT_TOP := 0.9
const BELT_DEPTH := 0.7
## La primera bandeja de la fila queda a QUEUE_START de su estación y las demás cada QUEUE_STEP hacia atrás.
const QUEUE_START := 0.95
const QUEUE_STEP := 0.55
const COLD_X := 9.4
## Velocidad de la banda al dibujar las bandejas (m/s).
const TRAY_SPEED := 2.6
const TRAY_SIZE := Vector3(0.46, 0.05, 0.34)
## Capas: 1 = choca con el jugador (mundo); 3 (valor 4) = se puede mirar y usar sin chocar.
const LAYER_WORLD := 1
const LAYER_USABLE := 4

var site: Node
var line := 0
var data: LineData

var stations: Array[PlantStation] = []
var station_names: Array[Label3D] = []
var station_status: Array[Label3D] = []
var station_icons: Array[MeshInstance3D] = []
var operators: Array[Node3D] = []
var machine_lid: MeshInstance3D
var cold_spot: PlantSpot
var cold_label: Label3D
var cold_icon: MeshInstance3D
var board: PlantSpot
var door: PlantSpot
var tarp: Node3D
## Las bandejas de la banda (Fase 14, rendimiento): dos MultiMesh por línea (pescado y producto), una llamada de
## dibujo cada una en vez de un nodo por bandeja. Cada bandeja recuerda su posición para moverse suave a su lugar.
const MAX_TRAYS := 64
## Los letreros chicos de las estaciones se apagan de a poco lejos (ahorran dibujo con la planta llena; de lejos no
## se leen). Los íconos de "No da abasto" y "Cuarto frío lleno" se ven siempre.
const SIGN_RANGE := 24.0
var _tray_pos := {}
var _fish_trays: MultiMeshInstance3D
var _product_trays: MultiMeshInstance3D
## Revisión ronda 1 de la Fase 14: las bandejas de primera y los ejemplares trofeo llevan una marca encima (azul y
## dorada) para verlos en la banda; todas las marcas de la línea van en un MultiMesh con su color.
var _grade_marks: MultiMeshInstance3D
var _marks: Array = []
## Fase 15 (arte y sonido): el zumbido de la banda cerca de la línea, el sonido de la máquina al terminar cada bandeja
## (en su lugar), el vapor de los cocedores, el ahumadero y el secadero, la sierra que gira y la banda que avanza.
## Sonidos hechos en el proyecto (tools/audio/sintetizar_planta.py, CC0).
const MACHINE_SOUNDS := {"caballa": ["can_seal", 1.0], "arenque": ["can_seal", 1.35], "bacalao": ["steam", 0.8],
	"trucha": ["steam", 1.0], "salmon": ["saw", 1.5], "fletan": ["saw", 1.0], "gamba": ["steam", 1.15], "cangrejo_real": ["steam", 0.9]}
const BELT_SPEED := 0.6
## Fase 16: el arte de la planta con el Conveyor Kit y el Factory Kit de Kenney (CC0), convertidos a la paleta con
## tools/arte/convertir_kenney.gd. Las piezas del kit miden en metros y su piso es el de la banda de Kenney (0,4 m de
## alto): se suben KIT_LIFT para que la banda quede a la altura de trabajo (BELT_TOP).
const KENNEY := "res://assets/kenney/%s.res"
const KIT_BELT_HEIGHT := 0.4
const KIT_LIFT := BELT_TOP - KIT_BELT_HEIGHT
## La altura de arriba de la máquina (para la tapa que sube y baja y el letrero): lo más alto de la máquina debajo de
## la tapa, donde la tapa se apoya (revisión ronda 1 de la Fase 16; lo mide con rayos fase16_tests).
var _machine_top := 1.95
## El tamaño de la tapa (x, z) y dónde va sobre la máquina (la de la marinadora tapa la boca de la tolva).
var lid_size := Vector2(0.5, 0.5)
var lid_offset := Vector3.ZERO
## Cuánto sube la tapa al entrar cada bandeja (de su apoyo hacia arriba: nunca se mete en la máquina). Revisión ronda
## 2: un golpecito de 2,5 cm, como una prensa; con 18 cm, sin nada que la sostuviera, se veía flotando en las fotos.
const LID_TRAVEL := 0.025
## Cuánto avanzó la banda (metros; ver banda.gdshader).
var belt_offset := 0.0
var _hum: AudioStreamPlayer3D
var _machine_audio: AudioStreamPlayer3D
var _steam: CPUParticles3D
var _blade: Node3D
var _belt_top: MeshInstance3D
var _last_machine_fx := 0
## Fase 19 (aspecto 3): cuánto le falta al saltito de la bandeja de cada estación (segundos) y su tamaño.
var _bumps := {}
const BUMP_SECONDS := 0.18
const BUMP_HEIGHT := 0.06
const LID_POP := 0.12
## Fase 19 (aspecto 3): las chispas de las máquinas sin vapor (enlatadora, marinadora, fileteadora y sierra) al
## terminar una bandeja: plateadas las de sellar y anaranjadas las de cortar.
const MACHINE_SPARKS := {"caballa": Color(0.85, 0.88, 0.95), "arenque": Color(0.85, 0.88, 0.95),
	"salmon": Color(1.0, 0.7, 0.35), "fletan": Color(1.0, 0.7, 0.35)}
var _machine_fx_pos := Vector3.ZERO
var _fish_mesh: Mesh
var _product_mesh: Mesh
var _gray := Color(0.62, 0.64, 0.67)
var _dark := Color(0.3, 0.32, 0.35)


func setup(plant_site: Node, line_index: int) -> void:
	site = plant_site
	line = line_index
	data = GameState.lines_data[line]
	name = "Line%d" % (line + 1)
	_build_belt()
	_build_stations()
	_build_cold_room()
	_build_board()
	_build_tray_meshes()
	_build_fx()
	_no_sun_shadows()
	refresh()


func _build_fx() -> void:
	# La banda que avanza: una tira encima con rayas que corren.
	var plane := PlaneMesh.new()
	plane.size = Vector2(BELT_X1 - BELT_X0, BELT_DEPTH - 0.08)
	_belt_top = MeshInstance3D.new()
	_belt_top.name = "BeltTop"
	_belt_top.mesh = plane
	_belt_top.position = Vector3((BELT_X0 + BELT_X1) * 0.5, BELT_TOP + 0.003, 0)
	var shader_mat := ShaderMaterial.new()
	shader_mat.shader = preload("res://world/tycoon/banda.gdshader")
	_belt_top.material_override = shader_mat
	add_child(_belt_top)
	# El zumbido de la banda (lazo) y el sonido de la máquina, donde están.
	var belt_stream := load("res://audio/ambience/plant_belt.ogg") as AudioStreamOggVorbis
	if belt_stream:
		belt_stream.loop = true
	_hum = AudioStreamPlayer3D.new()
	_hum.name = "BeltHum"
	_hum.stream = belt_stream
	_hum.bus = "Ambience"
	_hum.volume_db = -16.0
	_hum.unit_size = 3.0
	_hum.max_distance = 22.0
	_hum.position = Vector3((BELT_X0 + BELT_X1) * 0.5, 1.0, 0)
	add_child(_hum)
	var mx := STATION_X[data.machine_station]
	_machine_fx_pos = Vector3(mx, _machine_top + 0.15, 0)
	_machine_audio = AudioStreamPlayer3D.new()
	_machine_audio.name = "MachineAudio"
	_machine_audio.bus = "SFX"
	_machine_audio.volume_db = -9.0
	_machine_audio.unit_size = 3.0
	_machine_audio.max_distance = 18.0
	_machine_audio.position = Vector3(mx, 1.4, 0)
	var sound: Array = MACHINE_SOUNDS.get(data.id, ["can_seal", 1.0])
	_machine_audio.stream = load("res://audio/sfx/%s.ogg" % sound[0])
	_machine_audio.pitch_scale = float(sound[1])
	add_child(_machine_audio)
	if sound[0] == "steam":
		_steam = CPUParticles3D.new()
		_steam.name = "Steam"
		_steam.one_shot = true
		_steam.emitting = false
		_steam.amount = 4 if UIStyle.reduce_motion() else 10
		_steam.lifetime = 1.4
		_steam.explosiveness = 0.6
		_steam.direction = Vector3.UP
		_steam.spread = 18.0
		_steam.gravity = Vector3(0, 0.5, 0)
		_steam.initial_velocity_min = 0.5
		_steam.initial_velocity_max = 0.9
		_steam.scale_amount_min = 0.6
		_steam.scale_amount_max = 1.2
		var puff := QuadMesh.new()
		puff.size = Vector2(0.35, 0.35)
		var puff_mat := StandardMaterial3D.new()
		puff_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		puff_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		puff_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		puff_mat.albedo_color = Color(0.95, 0.96, 0.98, 0.35)
		# Fase 16: nubes redondas (un degradado del centro al borde), no cuadros, que salen de arriba de la máquina.
		puff_mat.albedo_texture = _puff_texture()
		puff.material = puff_mat
		_steam.mesh = puff
		_steam.position = Vector3(mx, _machine_top + 0.15, 0) + lid_offset
		_steam.visibility_range_end = 26.0
		add_child(_steam)
	if sound[0] == "saw":
		# La hoja de la sierra (o de la fileteadora), que gira mientras trabaja.
		var blade_mb := MeshBuilder.new()
		blade_mb.add_cylinder(0.32, 0.02, Vector3.ZERO, Palette.color("zinc"), Vector3(PI * 0.5, 0, 0), Vector3.ONE, ArtMaterials.Kind.STEEL)
		blade_mb.add_box(Vector3(0.6, 0.05, 0.025), Vector3.ZERO, Palette.color("hierro"))
		_blade = blade_mb.commit_to(self, "Blade")
		# Delante del pilar del escáner (que llega a z 0,64; revisión ronda 1).
		_blade.position = Vector3(mx, 1.25, 0.69)


## Una nube de vapor redonda (la misma textura para todas las líneas).
static var _puff: GradientTexture2D
static func _puff_texture() -> GradientTexture2D:
	if _puff == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		_puff = GradientTexture2D.new()
		_puff.gradient = g
		_puff.fill = GradientTexture2D.FILL_RADIAL
		_puff.fill_from = Vector2(0.5, 0.5)
		_puff.fill_to = Vector2(0.5, 0.0)
		_puff.width = 32
		_puff.height = 32
	return _puff


## Fase 15: la máquina terminó una bandeja: su sonido y, en los cocedores y el ahumadero, una nube de vapor. Con un
## mínimo entre una y otra (un día delegado pasa en un instante y no debe sonar cien veces).
func on_machine_done() -> void:
	var now := Time.get_ticks_msec()
	# En pausa (un día delegado corre con el resumen abierto) no suena: al cerrar el resumen sonaban todas juntas
	# (revisión ronda 1 de la Fase 15).
	if now - _last_machine_fx < 300 or not visible or not is_inside_tree() or get_tree().paused:
		return
	_last_machine_fx = now
	if not Audio.silent and _machine_audio and is_inside_tree():
		_machine_audio.play()
	# Fase 19 (aspecto 3): la tapa da un golpe al terminar la bandeja (vuelve sola: `_update_machine` la acerca a su
	# lugar cada cuadro).
	if machine_lid:
		machine_lid.position.y = lid_rest_y() + LID_POP * UIStyle.motion_scale()
	if _steam:
		_steam.restart()
	elif MACHINE_SPARKS.has(data.id):
		AmbientFx.sparkle_at(self, to_global(machine_fx_point()), MACHINE_SPARKS[data.id], 16, 2.0)


## Fase 19 (aspecto 3): la bandeja de una estación salta un poco (al trabajarla a mano o al terminarla).
func bump_station(si: int, strength := 1.0) -> void:
	_bumps[si] = Vector2(BUMP_SECONDS, strength)


## Fase 19 (aspecto 3): de dónde salen las chispas de la máquina: justo encima de la tapa (en las coordenadas de
## la línea).
func machine_fx_point() -> Vector3:
	# La tapa es hija de la estación, no de la línea: se pasa por su posición en el mundo.
	if machine_lid and machine_lid.is_inside_tree() and is_inside_tree():
		return to_local(machine_lid.global_position) + Vector3(0, 0.2, 0)
	return Vector3(_machine_fx_pos.x, _machine_top + 0.15, 0) + lid_offset


## Fase 19 (aspecto 3): la caja empacada llega al cuarto frío: su letrero salta (y vuelve).
func pop_cold_room() -> void:
	if cold_label == null or not cold_label.is_inside_tree():
		return
	cold_label.scale = Vector3.ONE * (1.0 + 0.35 * UIStyle.motion_scale())
	create_tween().tween_property(cold_label, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Fase 14 (rendimiento): la línea está bajo un techo, que ya la deja a la sombra del sol; que sus piezas hagan sombra
## no se ve y costaba dibujarlas otra vez por cada corte de la sombra (con la planta llena, unas 200 llamadas). La
## pieza de sombra de los operarios (una cápsula que solo hace sombra) se apaga: apagarle la sombra la mostraría.
func _no_sun_shadows() -> void:
	for node in find_children("*", "GeometryInstance3D", true, false):
		var gi := node as GeometryInstance3D
		if gi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			gi.visible = false
		else:
			gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _plant() -> Plant:
	return GameState.plant


# --- Armado ------------------------------------------------------------------

func _build_belt() -> void:
	var mb := MeshBuilder.new()
	var length := BELT_X1 - BELT_X0
	var center := (BELT_X0 + BELT_X1) * 0.5
	var kit_belt := load(KENNEY % "conveyor-long-stripe-sides") as ArrayMesh
	if kit_belt:
		# Fase 16: tramos de 2 m de la banda de Kenney (con sus barandas y rayas amarillas), estirados apenas para
		# cubrir el largo justo, sobre patas de hierro; arriba queda a la altura de trabajo.
		var n := maxi(roundi(length / 2.0), 1)
		var seg := length / n
		for i in n:
			var at := Vector3(BELT_X0 + seg * (i + 0.5), KIT_LIFT, 0)
			mb.add_mesh(kit_belt, Transform3D(Basis.from_scale(Vector3(seg / 2.0, 1.0, BELT_DEPTH)), at))
		var x := BELT_X0 + 0.3
		while x < BELT_X1:
			for z in [BELT_DEPTH * 0.38, -BELT_DEPTH * 0.38]:
				mb.add_box(Vector3(0.08, KIT_LIFT, 0.08), Vector3(x, KIT_LIFT * 0.5, z), _dark)
			x += 2.0
	else:
		# La banda: un tablero oscuro con rodillos a la vista en los bordes, sobre patas de hierro.
		mb.add_box(Vector3(length, 0.08, BELT_DEPTH), Vector3(center, BELT_TOP - 0.04, 0), _dark)
		mb.add_box(Vector3(length, 0.14, 0.06), Vector3(center, BELT_TOP - 0.05, BELT_DEPTH * 0.5), _gray, Vector3.ZERO, ArtMaterials.Kind.STEEL)
		mb.add_box(Vector3(length, 0.14, 0.06), Vector3(center, BELT_TOP - 0.05, -BELT_DEPTH * 0.5), _gray, Vector3.ZERO, ArtMaterials.Kind.STEEL)
		var x := BELT_X0 + 0.4
		while x < BELT_X1:
			for z in [BELT_DEPTH * 0.45, -BELT_DEPTH * 0.45]:
				mb.add_box(Vector3(0.06, BELT_TOP - 0.1, 0.06), Vector3(x, (BELT_TOP - 0.1) * 0.5, z), _dark)
			x += 1.6
	# Fase 20 (P-03, D-342): cada línea con su color, para distinguirlas desde arriba (antes, ocho franjas iguales): el
	# piso de la línea teñido con un borde de su color, faldones de su color bajo la banda y el número de la línea pintado
	# en el piso, grande, del lado del jugador. Todo va en la misma malla de la banda (sin llamadas de dibujo nuevas).
	var accent := line_accent(line)
	mb.add_flat_rect(Vector3(center - 0.55, LANE_Y, 0.02), Vector2(length + 1.7, 3.1), accent.lerp(LANE_FLOOR, 0.6))
	for z in [-1.53, 1.57]:
		mb.add_flat_rect(Vector3(center - 0.55, LANE_Y + 0.006, z), Vector2(length + 1.7, 0.2), accent)
	for side in [-1.0, 1.0]:
		mb.add_box(Vector3(length - 0.3, 0.3, 0.03), Vector3(center, KIT_LIFT - 0.22, side * (BELT_DEPTH * 0.5 + 0.02)), accent)
	_floor_number(mb, line + 1, Vector3(BELT_X0 + 1.0, LANE_Y + 0.006, 3.05), accent)
	# Marcas en el piso delante de cada estación de trabajo (dónde pararse), encima del piso de la línea.
	for si in data.station_count():
		if si != data.machine_station:
			mb.add_flat_rect(Vector3(STATION_X[si], LANE_Y + 0.012, 1.0), Vector2(0.9, 0.5), Palette.color("dorado_moneda"))
	mb.commit_to(self, "Belt")
	var body := StaticBody3D.new()
	body.name = "BeltBody"
	body.collision_layer = LAYER_WORLD
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(length, BELT_TOP, BELT_DEPTH + 0.1)
	shape.shape = box
	shape.position = Vector3(center, BELT_TOP * 0.5, 0)
	body.add_child(shape)
	add_child(body)


## Fase 20 (D-342): el color de cada línea (en el piso, los faldones de la banda, el número y el tablero) y el de las
## etiquetas de sus cajas en la exportadora. Ocho colores de la paleta que se distinguen entre sí.
const LINE_ACCENTS: Array[String] = ["turquesa", "naranja_pez", "verde_bien", "lila", "coral", "azul_cielo", "azul_anil", "verde_limon"]
## El piso de las naves (asfalto aclarado) con el que se mezcla el color de la línea, y la altura del piso de la línea
## (sobre el piso de la nave, que llega a 2 cm).
const LANE_FLOOR := Color(0.47, 0.49, 0.52)
const LANE_Y := 0.026


static func line_accent(li: int) -> Color:
	return Palette.color(LINE_ACCENTS[posmod(li, LINE_ACCENTS.size())])


## El número de la línea pintado en el piso (siete segmentos, 2,2 m de alto, con el arriba hacia -z como lo ve el
## jugador al empezar y la vista desde arriba) sobre un recuadro del color de la línea.
static func _floor_number(mb: MeshBuilder, number: int, at: Vector3, accent: Color) -> void:
	var w := 1.1
	var h := 2.2
	var t := 0.26
	mb.add_flat_rect(at, Vector2(w + 0.7, h + 0.7), accent)
	var ink := Palette.color("azul_noche") if accent.get_luminance() > 0.35 else Palette.color("blanco_hueso")
	# Segmentos: a arriba, b arriba a la derecha, c abajo a la derecha, d abajo, e abajo a la izquierda, f arriba a la
	# izquierda, g el del medio ("arriba" es -z).
	var seg := {"a": [Vector3(0, 0, -h * 0.5 + t * 0.5), Vector2(w, t)], "b": [Vector3(w * 0.5 - t * 0.5, 0, -h * 0.25), Vector2(t, h * 0.5)],
		"c": [Vector3(w * 0.5 - t * 0.5, 0, h * 0.25), Vector2(t, h * 0.5)], "d": [Vector3(0, 0, h * 0.5 - t * 0.5), Vector2(w, t)],
		"e": [Vector3(-w * 0.5 + t * 0.5, 0, h * 0.25), Vector2(t, h * 0.5)], "f": [Vector3(-w * 0.5 + t * 0.5, 0, -h * 0.25), Vector2(t, h * 0.5)],
		"g": [Vector3.ZERO, Vector2(w, t)]}
	var digits := ["abcdef", "bc", "abged", "abgcd", "fgbc", "afgcd", "afgedc", "abc", "abcdefg", "abcdfg"]
	var on: String = digits[clampi(number, 0, 9)]
	for k in on.length():
		var part: Array = seg[on[k]]
		var pos: Vector3 = part[0]
		if number == 1:
			pos.x = 0.0
		mb.add_flat_rect(at + pos + Vector3(0, 0.006, 0), part[1], ink)


func _build_stations() -> void:
	for si in data.station_count():
		var machine := si == data.machine_station
		var st := PlantStation.new()
		st.name = "Station%d" % si
		st.site = site
		st.line = line
		st.index = si
		st.machine = machine
		st.position = Vector3(STATION_X[si], 0, 0)
		st.collision_layer = LAYER_WORLD | LAYER_USABLE if machine else LAYER_USABLE
		st.collision_mask = 0
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		if machine:
			box.size = Vector3(1.5, 1.9, 1.3)
			shape.position = Vector3(0, 0.95, 0)
		else:
			box.size = Vector3(0.95, 0.7, BELT_DEPTH + 0.2)
			shape.position = Vector3(0, BELT_TOP + 0.3, 0)
		shape.shape = box
		st.add_child(shape)
		add_child(st)
		stations.append(st)
		var mb := MeshBuilder.new()
		if machine:
			_machine_top = _machine_mesh(mb)
		else:
			_station_mesh(mb, si)
			# El poste del letrero va en la misma malla (Fase 14: una llamada de dibujo menos por estación).
			mb.add_box(Vector3(0.06, 2.0, 0.06), Vector3(0.62, 1.0, -0.5), _dark)
		mb.commit_to(st, "Model")
		if machine:
			# La tapa, con su manija, apoyada en lo más alto de la máquina (revisión ronda 1 de la Fase 16).
			var lid_mb := MeshBuilder.new()
			lid_mb.add_box(Vector3(lid_size.x, 0.12, lid_size.y), Vector3.ZERO, Palette.color("zinc"), Vector3.ZERO, ArtMaterials.Kind.STEEL)
			lid_mb.add_cylinder(0.04, 0.16, Vector3(0, 0.14, 0), _dark)
			lid_mb.add_cylinder(0.09, 0.04, Vector3(0, 0.24, 0), _dark)
			machine_lid = lid_mb.commit_to(st, "Lid")
			machine_lid.position = lid_offset + Vector3(0, lid_rest_y(), 0)
		# El letrero en un poste detrás de la banda: el nombre y, debajo, cómo va (con su ícono).
		var name_label := Label3D.new()
		name_label.name = "Name"
		# La clave se traduce sola (también al cambiar el idioma).
		name_label.text = data.station_keys[si]
		# La máquina tiene su letrero al frente, arriba de la ventana (detrás lo tapaba su techo).
		name_label.position = Vector3(0, maxf(2.6, _machine_top + 0.55), 0.68) if machine else Vector3(0, 2.05, -0.45)
		# Fase 21 (jurado A2): el nombre en tamaño de indicación (antes de globo: de 3 a 7 px a 1280×800).
		ArtText.apply(name_label, ArtText.Size.HINT, 1.6)
		_fade_far(name_label)
		name_label.modulate = Palette.color("blanco_hueso")
		st.add_child(name_label)
		station_names.append(name_label)
		var status := Label3D.new()
		status.name = "Status"
		status.position = Vector3(0.12, name_label.position.y - 0.34, 0.68) if machine else Vector3(0.12, 1.71, -0.45)
		ArtText.apply(status, ArtText.Size.BUBBLE, 1.6)
		_fade_far(status)
		st.add_child(status)
		station_status.append(status)
		var icon := _make_icon()
		icon.position = status.position + Vector3(-0.75, 0.02, 0)
		st.add_child(icon)
		station_icons.append(icon)
		if not machine:
			# El operario (se ve cuando se contrata), detrás de la banda, mirando al jugador.
			var worker := Node3D.new()
			worker.name = "Operator"
			worker.position = Vector3(0, 0, -0.85)
			st.add_child(worker)
			var look := NpcVisuals.Look.random("")
			look.shirt = Palette.color("azul_anil")
			look.hat = CustomerType.Hat.CAP
			look.hat_color = Palette.color("blanco_nordico")
			look.extras = ["apron", "boots"]
			look.apron_color = Palette.color("blanco_nordico")
			NpcVisuals.build_person(worker, look, false)
			worker.visible = false
			operators.append(worker)
		else:
			operators.append(null)


## Una estación de trabajo: una mesa de acero sobre la banda con su herramienta (balanza, cuchillo o empaque).
func _station_mesh(mb: MeshBuilder, si: int) -> void:
	var steel := Palette.color("zinc")
	mb.add_box(Vector3(0.95, 0.04, 0.2), Vector3(0, BELT_TOP + 0.02, -0.48), steel, Vector3.ZERO, ArtMaterials.Kind.STEEL)
	match si:
		0:
			# Balanza de la recepción.
			mb.add_box(Vector3(0.32, 0.08, 0.26), Vector3(0.3, BELT_TOP + 0.08, -0.46), _gray)
			mb.add_box(Vector3(0.18, 0.12, 0.04), Vector3(0.3, BELT_TOP + 0.18, -0.58), _dark)
		1, 2:
			# Tabla y cuchillo.
			mb.add_box(Vector3(0.34, 0.03, 0.18), Vector3(0.28, BELT_TOP + 0.06, -0.46), Palette.color("blanco_hueso"))
			mb.add_box(Vector3(0.24, 0.01, 0.03), Vector3(0.28, BELT_TOP + 0.085, -0.46), _gray, Vector3.ZERO, ArtMaterials.Kind.STEEL)
		_:
			# Cajas plegadas para empacar.
			for k in 3:
				mb.add_box(Vector3(0.36, 0.03, 0.24), Vector3(0.28, BELT_TOP + 0.06 + k * 0.035, -0.46), Palette.color("madera_clara"))


## La máquina de la especie (Fase 16): una cubierta del Conveyor Kit de Kenney que monta sobre la banda, con lo que la
## distingue (la tolva de la marinadora, la chimenea del ahumadero, el escáner y el brazo de la fileteadora...), sobre un
## zócalo y con una franja del color de la línea para reconocerla de lejos. Devuelve la altura de arriba.
func _machine_mesh(mb: MeshBuilder) -> float:
	var cover := _kit("cover-window")
	if cover == null:
		_machine_mesh_plain(mb)
		return 1.95
	var lift := KIT_LIFT
	mb.add_box(Vector3(1.4, lift, 1.2), Vector3(0, lift * 0.5, 0), data.machine_color.darkened(0.45))
	# Las cubiertas miden 1 × 1,2 × 1,4 m: más anchas a lo largo de la banda y un poco menos hondas.
	var cover_scale := Vector3(1.4, 1.0, 0.85)
	var top := lift + 1.2
	match data.id:
		"caballa":
			# La enlatadora: cubierta con rayas y ventana, la palanca arriba a un lado de la tapa (fuera de su huella) y
			# las latas a un lado. La tapa se apoya en el techo.
			_kit_add(mb, "cover-stripe-window", cover_scale, Vector3(0, lift, 0))
			_kit_add(mb, "lever-double", Vector3(0.7, 0.7, 0.7), Vector3(0.5, top, 0))
		"arenque":
			# La marinadora: la tolva por donde entra la salmuera; la tapa es más grande y tapa su boca (de x -0,41 a
			# 0,42 y z ±0,27), apoyada en el borde.
			_kit_add(mb, "cover-hopper", Vector3(1.4, 0.9, 0.85), Vector3(0, lift, 0))
			top = lift + 1.62
			lid_size = Vector2(1.0, 0.68)
		"bacalao":
			# El secadero y saladero: cubierta cerrada con la tolva chica de la sal arriba.
			_kit_add(mb, "cover-stripe-top", cover_scale, Vector3(0, lift, 0))
			_kit_add(mb, "hopper-round", Vector3(0.5, 0.5, 0.5), Vector3(0, top, 0))
			top += 0.5
		"trucha":
			# El ahumadero: cubierta con ventana y la chimenea por donde sale el humo.
			_kit_add(mb, "cover-window", cover_scale, Vector3(0, lift, 0))
			# La pieza girada queda corrida 0,18 m hacia -x: se corre para que la chimenea (de 0,36 m) quede al centro,
			# con la tapa encima como sombrerete. Asoma 0,18 m sobre el techo.
			_kit_add(mb, "pipe-large-long", Vector3(0.36, 0.36, 0.36), Vector3(0.18, top - 0.18, 0), Vector3(0, 0, PI * 0.5))
			top += 0.18
		"salmon":
			# La fileteadora: el escáner que monta sobre la banda y el brazo que corta, detrás.
			_kit_add(mb, "scanner-high", Vector3(1.6, 1.0, 0.8), Vector3(0, lift, 0))
			_kit_add(mb, "robot-arm-a", Vector3(0.5, 0.5, 0.5), Vector3(0, 0, -0.9))
		"fletan":
			# La sierra de rodajas: el escáner bajo con la hoja que gira al frente.
			_kit_add(mb, "scanner-low", Vector3(1.6, 1.0, 0.8), Vector3(0, lift, 0))
			top = lift + 1.0
		"gamba":
			# El cocedor y peladora: cubierta con ventana y la olla redonda arriba.
			_kit_add(mb, "cover-window", cover_scale, Vector3(0, lift, 0))
			_kit_add(mb, "hopper-round", Vector3(0.7, 0.6, 0.7), Vector3(0, top, 0))
			top += 0.6
		_:
			# El cocedor de cangrejo: la máquina con ventana del Factory Kit y su olla.
			_kit_add(mb, "machine-window", Vector3(1.15, 1.0, 0.8), Vector3(0, lift, 0))
			_kit_add(mb, "hopper-round", Vector3(0.6, 0.5, 0.6), Vector3(0, lift + 1.29, 0))
			top = lift + 1.79
	# La franja del color de la línea.
	mb.add_box(Vector3(1.42, 0.1, 1.22), Vector3(0, lift - 0.05, 0), data.machine_color)
	# Una fila de latas o frascos del producto a un lado (lo que hace la máquina).
	for k in 4:
		mb.add_cylinder(0.07, 0.12, Vector3(0.95 + k * 0.17, BELT_TOP + 0.08, -0.5), data.product_color)
	mb.add_box(Vector3(0.8, 0.04, 0.22), Vector3(1.2, BELT_TOP + 0.01, -0.5), Palette.color("zinc"), Vector3.ZERO, ArtMaterials.Kind.STEEL)
	return top


## Una pieza de Kenney (o null si falta el archivo).
func _kit(piece: String) -> ArrayMesh:
	return load(KENNEY % piece) as ArrayMesh if ResourceLoader.exists(KENNEY % piece) else null


## Agrega una pieza de Kenney a la malla: escalada, girada y puesta en su lugar (si falta el archivo, nada).
func _kit_add(mb: MeshBuilder, piece: String, scale: Vector3, pos: Vector3, rotation := Vector3.ZERO) -> void:
	var mesh := _kit(piece)
	if mesh:
		mb.add_mesh(mesh, Transform3D(Basis.from_euler(rotation) * Basis.from_scale(scale), pos))


## La máquina de antes (en gris), si faltan las piezas de Kenney.
func _machine_mesh_plain(mb: MeshBuilder) -> void:
	var body := data.machine_color
	mb.add_box(Vector3(1.4, 0.55, 1.2), Vector3(0, 0.28, 0), body.darkened(0.25))
	mb.add_box(Vector3(0.22, 1.3, 1.2), Vector3(-0.62, 1.2, 0), body)
	mb.add_box(Vector3(0.22, 1.3, 1.2), Vector3(0.62, 1.2, 0), body)
	mb.add_box(Vector3(1.46, 0.25, 1.24), Vector3(0, 1.95, 0), body.darkened(0.1))
	mb.add_box(Vector3(0.5, 0.36, 0.04), Vector3(0, 1.62, 0.6), Palette.color("azul_noche"), Vector3.ZERO, ArtMaterials.Kind.GLASS)
	# Una fila de latas o frascos del producto a un lado (lo que hace la máquina).
	for k in 4:
		mb.add_cylinder(0.07, 0.12, Vector3(0.95 + k * 0.17, BELT_TOP + 0.08, -0.5), data.product_color)
	mb.add_box(Vector3(0.8, 0.04, 0.22), Vector3(1.2, BELT_TOP + 0.01, -0.5), Palette.color("zinc"), Vector3.ZERO, ArtMaterials.Kind.STEEL)


func _make_icon() -> MeshInstance3D:
	# Un reloj (disco con dos manecillas): "no da abasto"; el mismo disco sirve de fondo a la caja llena.
	var mb := MeshBuilder.new()
	mb.add_cylinder(0.1, 0.02, Vector3.ZERO, Palette.color("naranja_pez"), Vector3(PI * 0.5, 0, 0))
	mb.add_box(Vector3(0.016, 0.07, 0.01), Vector3(0, 0.03, 0.012), Palette.color("blanco_hueso"))
	mb.add_box(Vector3(0.05, 0.016, 0.01), Vector3(0.02, 0, 0.012), Palette.color("blanco_hueso"))
	var mi := mb.commit_to(self, "Icon")
	remove_child(mi)
	mi.visible = false
	return mi


## Una caja llena (con tapa que no cierra y una franja), en naranja: "cuarto frío lleno" (D-271).
func _make_box_icon() -> MeshInstance3D:
	var mb := MeshBuilder.new()
	var orange := Palette.color("naranja_pez")
	mb.add_box(Vector3(0.2, 0.14, 0.03), Vector3(0, -0.02, 0), orange)
	mb.add_box(Vector3(0.22, 0.03, 0.035), Vector3(0, 0.07, 0.005), orange.darkened(0.25), Vector3(0, 0, 0.18))
	mb.add_box(Vector3(0.18, 0.025, 0.035), Vector3(0, -0.02, 0.01), Palette.color("blanco_hueso"))
	var mi := mb.commit_to(self, "BoxIcon")
	remove_child(mi)
	mi.visible = false
	return mi


func _build_cold_room() -> void:
	cold_spot = PlantSpot.new()
	cold_spot.name = "ColdRoom"
	cold_spot.kind = "cold"
	cold_spot.line = line
	cold_spot.position = Vector3(COLD_X, 0, 0)
	cold_spot.collision_layer = LAYER_WORLD | LAYER_USABLE
	cold_spot.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.4, 2.6, 2.4)
	shape.shape = box
	shape.position = Vector3(0, 1.3, 0)
	cold_spot.add_child(shape)
	add_child(cold_spot)
	var mb := MeshBuilder.new()
	mb.add_box(Vector3(2.4, 2.6, 2.4), Vector3(0, 1.3, 0), Palette.color("blanco_nordico"))
	mb.add_box(Vector3(1.0, 1.9, 0.05), Vector3(0, 0.95, 1.21), Palette.color("zinc"), Vector3.ZERO, ArtMaterials.Kind.STEEL)
	mb.add_box(Vector3(0.06, 0.3, 0.06), Vector3(0.38, 1.0, 1.26), _dark)
	# La boca por donde entran las cajas desde el empaque.
	mb.add_box(Vector3(0.05, 0.5, 0.6), Vector3(-1.21, BELT_TOP + 0.2, 0), _dark)
	# Fase 16 (revisión ronda 1): la cortina de tiras del lado del portón, por donde el montacargas del surtidor saca
	# las tarimas (la boca oscura, seis tiras y el marco de acero; de 1,1 m de ancho y 1,9 de alto).
	mb.add_box(Vector3(0.02, 1.9, 1.1), Vector3(1.21, 0.95, 0), _dark)
	var strip := Palette.color("azul_cielo").lerp(Palette.color("blanco_nordico"), 0.55)
	for i in 6:
		mb.add_box(Vector3(0.015, 1.86, 0.175), Vector3(1.23, 0.95, -0.4625 + 0.185 * i), strip)
	mb.add_box(Vector3(0.05, 0.08, 1.3), Vector3(1.225, 1.94, 0), Palette.color("zinc"), Vector3.ZERO, ArtMaterials.Kind.STEEL)
	for side in [-1.0, 1.0]:
		mb.add_box(Vector3(0.05, 1.98, 0.08), Vector3(1.225, 0.99, side * 0.61), Palette.color("zinc"), Vector3.ZERO, ArtMaterials.Kind.STEEL)
	mb.commit_to(cold_spot, "Model")
	cold_label = Label3D.new()
	cold_label.name = "Label"
	cold_label.position = Vector3(0, 2.3, 1.24)
	ArtText.apply(cold_label, ArtText.Size.HINT, 2.3)
	cold_spot.add_child(cold_label)
	cold_icon = _make_box_icon()
	cold_icon.position = Vector3(-0.95, 2.3, 1.26)
	cold_spot.add_child(cold_icon)


func _build_board() -> void:
	board = PlantSpot.new()
	board.name = "Board"
	board.kind = "board"
	board.line = line
	board.position = Vector3(BELT_X0 - 0.6, 0, 1.25)
	board.collision_layer = LAYER_WORLD | LAYER_USABLE
	board.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.3, 1.0, 0.12)
	shape.shape = box
	shape.position = Vector3(0, 1.45, 0)
	board.add_child(shape)
	add_child(board)
	var mb := MeshBuilder.new()
	mb.add_box(Vector3(1.3, 1.0, 0.06), Vector3(0, 1.45, 0), Palette.color("azul_panel"))
	# Fase 20: el borde de arriba del tablero, del color de la línea.
	mb.add_box(Vector3(1.38, 0.1, 0.08), Vector3(0, 1.98, 0), line_accent(line))
	for x in [-0.55, 0.55]:
		mb.add_box(Vector3(0.06, 1.0, 0.06), Vector3(x, 0.5, 0), _dark)
	mb.commit_to(board, "Model")
	var label := Label3D.new()
	label.name = "Label"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.text = tr("SIGN_LINE") % [line + 1, tr(data.name_key)]
	label.position = Vector3(0, 1.62, 0.05)
	ArtText.apply(label, ArtText.Size.BUBBLE, 1.2)
	board.add_child(label)
	var sub := Label3D.new()
	sub.name = "Sub"
	sub.text = "BOARD_UPGRADES"
	sub.position = Vector3(0, 1.3, 0.05)
	ArtText.apply(sub, ArtText.Size.NEAR, 1.2)
	sub.modulate = Palette.color("dorado_moneda")
	board.add_child(sub)


## La lona que tapa una línea cerrada y el letrero con el precio de su puerta (que también se usa).
func _build_tarp() -> void:
	tarp = Node3D.new()
	tarp.name = "Tarp"
	add_child(tarp)
	var mb := MeshBuilder.new()
	var length := BELT_X1 - BELT_X0
	# Una lona que cae hasta el piso a los dos lados de la banda (una mesa tapada) y otra sobre la máquina.
	var tarp_color := Palette.color("ocre_nordico")
	mb.add_box(Vector3(length + 0.3, 0.05, BELT_DEPTH + 0.4), Vector3((BELT_X0 + BELT_X1) * 0.5, BELT_TOP + 0.08, 0), tarp_color)
	for side in [-1.0, 1.0]:
		mb.add_box(Vector3(length + 0.3, BELT_TOP + 0.08, 0.04), Vector3((BELT_X0 + BELT_X1) * 0.5, (BELT_TOP + 0.08) * 0.5, side * (BELT_DEPTH * 0.5 + 0.2)), tarp_color.darkened(0.12))
	mb.add_box(Vector3(1.7, 2.1, 1.5), Vector3(STATION_X[data.machine_station], 1.05, 0), tarp_color)
	mb.commit_to(tarp, "Model")
	door = PlantSpot.new()
	door.name = "Door"
	door.kind = "door"
	door.line = line
	door.position = board.position
	door.collision_layer = LAYER_WORLD | LAYER_USABLE
	door.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.4, 1.2, 0.14)
	shape.shape = box
	shape.position = Vector3(0, 1.45, 0.02)
	door.add_child(shape)
	tarp.add_child(door)
	var sign_mb := MeshBuilder.new()
	sign_mb.add_box(Vector3(1.4, 1.2, 0.05), Vector3(0, 1.45, 0.06), Palette.color("rojo_falu"))
	sign_mb.commit_to(door, "Model")
	var label := Label3D.new()
	label.name = "Label"
	label.position = Vector3(0, 1.5, 0.1)
	ArtText.apply(label, ArtText.Size.BUBBLE, 1.3)
	door.add_child(label)


func _build_tray_meshes() -> void:
	var tray_color := Palette.color("blanco_nordico")
	var fish_mb := MeshBuilder.new()
	fish_mb.add_box(TRAY_SIZE, Vector3(0, TRAY_SIZE.y * 0.5, 0), tray_color)
	var species := data.species
	var fish_color: Color = species.color if species else _gray
	var n := maxi(data.tray_fish, 1)
	for k in n:
		var z := lerpf(-0.11, 0.11, float(k) / maxf(n - 1, 1))
		fish_mb.add_capsule_rotated(0.035, 0.3, Vector3(0.02 * (k % 2), TRAY_SIZE.y + 0.035, z), fish_color, Vector3(0, 0, PI * 0.5))
	_fish_mesh = fish_mb.commit()
	var product_mb := MeshBuilder.new()
	var box := _kit("box-small")
	if box:
		# Fase 16: la caja de cartón de Kenney (0,46 × 0,22 × 0,34 m) con la franja del color del producto.
		product_mb.add_mesh(box, Transform3D(Basis.from_scale(Vector3(0.92, 0.44, 0.68)), Vector3.ZERO))
		product_mb.add_box(Vector3(0.47, 0.06, 0.35), Vector3(0, 0.12, 0), data.product_color)
	else:
		product_mb.add_box(TRAY_SIZE, Vector3(0, TRAY_SIZE.y * 0.5, 0), tray_color)
		for i in 3:
			for k in 2:
				product_mb.add_cylinder(0.06, 0.1, Vector3(-0.14 + i * 0.14, TRAY_SIZE.y + 0.05, -0.07 + k * 0.14), data.product_color)
	_product_mesh = product_mb.commit()
	_fish_trays = _tray_multimesh(_fish_mesh, "FishTrays")
	_product_trays = _tray_multimesh(_product_mesh, "ProductTrays")
	var mark_mb := MeshBuilder.new()
	mark_mb.add_box(Vector3(0.16, 0.16, 0.16), Vector3.ZERO, Color.WHITE, Vector3(PI * 0.25, 0, PI * 0.25))
	mark_mb.add_cylinder(0.012, 0.22, Vector3(0, -0.16, 0), Color.WHITE)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mark_mb.commit()
	mm.instance_count = MAX_TRAYS
	mm.visible_instance_count = 0
	_grade_marks = MultiMeshInstance3D.new()
	_grade_marks.name = "GradeMarks"
	_grade_marks.multimesh = mm
	_grade_marks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_grade_marks)


func _tray_multimesh(mesh: Mesh, node_name: String) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = MAX_TRAYS
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.name = node_name
	node.multimesh = mm
	# Bandejas chicas sobre la banda: su sombra casi no se ve y costaría dibujarlas otra vez por cada corte.
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node


## Un letrero chico que se apaga de a poco lejos (y no hace sombra).
static func _fade_far(label: Label3D, distance := SIGN_RANGE) -> void:
	label.visibility_range_end = distance
	label.visibility_range_end_margin = 4.0
	label.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# --- Cada cuadro ----------------------------------------------------------------

## Pone todo como dice el modelo (lo llama la finca al abrir la línea, al contratar y al comprar). Una línea de una
## etapa que todavía no se compró está escondida y sin choques (Fase 14).
func refresh() -> void:
	var p := _plant()
	if not visible:
		disable_all()
		return
	var open := p != null and p.lines[line].open
	(get_node("BeltBody") as StaticBody3D).collision_layer = LAYER_WORLD
	cold_spot.collision_layer = LAYER_WORLD | LAYER_USABLE
	for si in stations.size():
		stations[si].visible = open
		stations[si].collision_layer = (LAYER_WORLD | LAYER_USABLE if stations[si].machine else LAYER_USABLE) if open else 0
		if operators[si]:
			operators[si].visible = open and p.lines[line].stations[si].operator
	board.visible = open
	board.collision_layer = (LAYER_WORLD | LAYER_USABLE) if open else 0
	# Fase 15: la banda corre (en _process) y zumba solo con la línea abierta.
	if _hum and is_inside_tree():
		var hum_on := open and not Audio.silent
		if hum_on and not _hum.playing:
			_hum.play(randf() * 3.5)
		elif not hum_on and _hum.playing:
			_hum.stop()
	if not open and tarp == null:
		_build_tarp()
	if tarp:
		tarp.visible = not open
		door.collision_layer = (LAYER_WORLD | LAYER_USABLE) if not open else 0
		if not open:
			var label := door.get_node("Label") as Label3D
			label.text = tr("SIGN_DOOR") % [line + 1, tr(data.name_key), GameState.format_money(data.door_cost())]
	_update_signs()


func _process(delta: float) -> void:
	var p := _plant()
	if p == null or not p.lines[line].open:
		return
	_update_trays(p, delta)
	_update_machine(p, delta)
	_update_signs()
	# La banda avanza con la velocidad del juego; en pausa (no hay _process) o cerrada, quieta.
	if _belt_top:
		var speed := float(site.get("game_speed")) if site and site.get("game_speed") != null else 1.0
		belt_offset = fmod(belt_offset + delta * BELT_SPEED * speed, 1000.0)
		(_belt_top.material_override as ShaderMaterial).set_shader_parameter("offset", belt_offset)


func _update_trays(p: Plant, delta: float) -> void:
	var seen := {}
	var fish: Array[Vector3] = []
	var products: Array[Vector3] = []
	_marks.clear()
	var st_list: Array = p.lines[line].stations
	for si in st_list.size():
		var st: Plant.Station = st_list[si]
		var after_machine := si > data.machine_station or (si == data.machine_station and st.finished)
		if st.busy():
			var hop := 0.0
			if _bumps.has(si):
				var b: Vector2 = _bumps[si]
				hop = BUMP_HEIGHT * b.y * sin(PI * (1.0 - b.x / BUMP_SECONDS)) * UIStyle.motion_scale()
				b.x -= delta
				if b.x <= 0.0:
					_bumps.erase(si)
				else:
					_bumps[si] = b
			_place_tray(st.tray, Vector3(STATION_X[si], BELT_TOP + hop, 0), after_machine, delta, seen, fish, products)
		for k in st.queue.size():
			var x := STATION_X[si] - QUEUE_START - QUEUE_STEP * k
			_place_tray(st.queue[k], Vector3(x, BELT_TOP, 0), si > data.machine_station, delta, seen, fish, products)
	for id in _tray_pos.keys():
		if not seen.has(id):
			_tray_pos.erase(id)
	_fill_trays(_fish_trays.multimesh, fish)
	_fill_trays(_product_trays.multimesh, products)
	var mm := _grade_marks.multimesh
	var n := mini(_marks.size(), mm.instance_count)
	var t := Time.get_ticks_msec() * 0.003
	for i in n:
		var mark: Array = _marks[i]
		var pos: Vector3 = mark[0] + Vector3(0, 0.42 + 0.03 * sin(t + i), 0)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, t + i), pos))
		mm.set_instance_color(i, Palette.color("dorado_moneda") if int(mark[1]) == 2 else Color(0.45, 0.75, 1.0))
	mm.visible_instance_count = n


func _place_tray(tray: Dictionary, target: Vector3, product: bool, delta: float, seen: Dictionary,
		fish: Array[Vector3], products: Array[Vector3]) -> void:
	var id := int(tray.get("id", 0))
	seen[id] = true
	var pos: Vector3
	if _tray_pos.has(id):
		pos = _tray_pos[id]
	else:
		# Las bandejas nuevas entran por el comienzo de la banda (las del mayorista) o aparecen en su lugar.
		pos = Vector3(minf(target.x, BELT_X0 + 0.3), target.y, target.z) if target.x < STATION_X[0] else target
	# Con la velocidad del juego (×2, ×3) las bandejas también se mueven más rápido en la banda.
	var speed := float(site.get("game_speed")) if site and site.get("game_speed") != null else 1.0
	pos = pos.move_toward(target, TRAY_SPEED * delta * speed)
	_tray_pos[id] = pos
	(products if product else fish).append(pos)
	var grade := int(tray.get("grade", 0))
	if grade > 0:
		_marks.append([pos, grade])


## Pone las bandejas en su MultiMesh (las que no caben no se dibujan; nunca pasa con la cola de cuatro).
static func _fill_trays(mm: MultiMesh, positions: Array[Vector3]) -> void:
	var n := mini(positions.size(), mm.instance_count)
	for i in n:
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, positions[i]))
	mm.visible_instance_count = n


## Cuántas marcas de grado se ven en la banda (las pruebas lo usan).
func grade_marks_drawn() -> int:
	return _grade_marks.multimesh.visible_instance_count


## Dónde queda la tapa cuando no trabaja: apoyada en lo más alto de la máquina (la tapa mide 0,12 m de alto).
func lid_rest_y() -> float:
	return _machine_top + 0.06


## Cuánto se abre la tapa (0 a 1) según lo que va de la bandeja: abierta al entrar y cerrada desde la quinta parte.
static func lid_open(progress: float) -> float:
	return clampf(1.0 - progress * 5.0, 0.0, 1.0)


## Cuántas bandejas se ven en la banda (las pruebas lo usan).
func trays_drawn() -> int:
	return _fish_trays.multimesh.visible_instance_count + _product_trays.multimesh.visible_instance_count


func _update_machine(p: Plant, _delta: float) -> void:
	var st: Plant.Station = p.lines[line].stations[data.machine_station]
	# La tapa descansa sobre lo más alto de la máquina (Fase 16: cada máquina tiene su altura).
	var rest := lid_rest_y()
	var y := rest
	if st.busy() and not st.finished:
		# Al entrar cada bandeja la tapa se abre (sube LID_TRAVEL) y se vuelve a cerrar enseguida; mientras la máquina
		# trabaja queda apoyada. Nunca baja de donde se apoya (revisión ronda 1: antes bajaba 0,25 m y atravesaba el
		# techo, y en las fotos parecía flotar).
		y = rest + LID_TRAVEL * lid_open(st.progress)
	# Por tiempo, no por cuadro (el jurado: a 144 FPS el golpe de tapa casi no se veía). Igual que 0,3 por cuadro a 60.
	machine_lid.position.y = lerpf(machine_lid.position.y, y, 1.0 - exp(-_delta * 21.4))
	if _blade and st.busy() and not st.finished:
		_blade.rotation.z += _delta * 22.0
	for si in operators.size():
		var worker := operators[si]
		if worker and worker.visible:
			var busy: bool = p.lines[line].stations[si].busy() and not p.lines[line].stations[si].finished
			worker.position.y = 0.03 * absf(sin(Time.get_ticks_msec() * 0.008 + si)) if busy else 0.0


## Los letreros: "Sin operario" (gris), "No da abasto" (naranja con un reloj) y el cuarto frío.
func _update_signs() -> void:
	var p := _plant()
	if p == null:
		return
	var slow := p.slow_station(line)
	for si in stations.size():
		var st: Plant.Station = p.lines[line].stations[si]
		var status := station_status[si]
		var icon := station_icons[si]
		# Solo se escribe si cambia (esto corre en cada cuadro).
		if si == slow:
			_set_text(status, tr("SIGN_SLOW"))
			status.modulate = UIStyle.bad(Palette.color("naranja_pez"))
			icon.visible = true
		elif not st.machine and not st.operator:
			_set_text(status, tr("SIGN_NO_OPERATOR"))
			status.modulate = Palette.color("blanco_hueso").darkened(0.15)
			icon.visible = false
		else:
			_set_text(status, "")
			icon.visible = false
	var cap := p.cold_capacity(line)
	var count := p.lines[line].cold.size()
	if p.cold_full(line):
		_set_text(cold_label, tr("SIGN_COLD_FULL"))
		cold_label.modulate = UIStyle.bad(Palette.color("naranja_pez"))
		cold_icon.visible = true
	else:
		_set_text(cold_label, "%s  %d/%d" % [tr("SIGN_COLD_ROOM"), count, cap])
		cold_label.modulate = Palette.color("blanco_hueso")
		cold_icon.visible = false


## Sin choques ni cosas para usar (la línea está en un edificio que todavía no se compró).
func disable_all() -> void:
	if _hum and _hum.playing:
		_hum.stop()
	for st in stations:
		st.collision_layer = 0
	board.collision_layer = 0
	cold_spot.collision_layer = 0
	(get_node("BeltBody") as StaticBody3D).collision_layer = 0
	if door:
		door.collision_layer = 0


func _set_text(label: Label3D, text: String) -> void:
	if label.text != text:
		label.text = text


func _notification(what: int) -> void:
	# Al cambiar el idioma: el letrero del tablero y el de la puerta llevan números y nombres armados.
	if what == NOTIFICATION_TRANSLATION_CHANGED and board and is_inside_tree():
		(board.get_node("Label") as Label3D).text = tr("SIGN_LINE") % [line + 1, tr(data.name_key)]
		refresh()


## Dónde se pone el jugador para trabajar una estación (para la flecha y las pruebas), en coordenadas globales.
func work_spot(si: int) -> Vector3:
	return to_global(Vector3(STATION_X[si], 0, 1.0))
