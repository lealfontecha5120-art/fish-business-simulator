extends Node3D
## Captura de las animaciones del Paso 6 (Fase 11): las personas en cada gesto (tranquila,
## impaciente, mirando el reloj, regateando, pagando, despidiéndose con su bolsa, brava, ayudante
## cortando, aseador trapeando, inspector anotando y ladrón huyendo) y las manos de primera persona
## con cada herramienta. Fondo neutro y luz fija.
## Uso: godot --path . --resolution 1600x900 res://tests/capture_animacion.tscn -- <carpeta>

## Persona que dice su ánimo (el animador lo lee).
class MoodBody extends CharacterBody3D:
	var mood: StringName = &""

	func get_mood() -> StringName:
		return mood


## [estilo, ánimo, segundos que lleva en ese ánimo al tomar la foto]
const PEOPLE := [
	["habitual", &"", 0.0], ["exigente", &"impatient", 1.0], ["exigente", &"impatient", 5.0],
	["regateador", &"haggle", 1.0], ["turista", &"happy", 0.3], ["habitual", &"happy", 1.2],
	["restaurantero", &"angry", 0.5], ["asistente", &"work_knife", 1.0], ["aseador", &"work_mop", 1.0],
	["inspector", &"inspect", 1.0], ["ladron", &"run", 1.0],
]


func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "user://"
	seed(7)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.85, 0.88, 0.9)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.7, 0.75, 0.85)
	e.ambient_light_energy = 0.8
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, 0.6, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30, 10)
	floor_mi.mesh = pm
	add_child(floor_mi)
	var bodies: Array[MoodBody] = []
	var i := 0
	for p: Array in PEOPLE:
		var body := MoodBody.new()
		body.position = Vector3(i * 0.85 - 4.25, 0, 0)
		body.rotation.y = PI * 0.9
		add_child(body)
		# Una camisa distinta por persona (si no, todas salían color piel y no se veían los brazos).
		var shirts := ["turquesa", "terracota", "verde_colonial", "ocre", "azul_anil", "coral", "lila"]
		var lab := NpcVisuals.build(body, Palette.color(shirts[i % shirts.size()]), CustomerType.Hat.NONE, Color.BLACK, null, p[0])
		lab.text = String(p[1]) if p[1] != &"" else "calma"
		lab.visibility_range_begin = 0.0
		bodies.append(body)
		i += 1
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.5, 6.4)
	add_child(cam)
	cam.look_at(Vector3(0, 1.0, 0))
	cam.fov = 55
	# Cada persona entra a su ánimo a la hora justa para que la foto la pille en su gesto.
	var longest := 0.0
	for p: Array in PEOPLE:
		longest = maxf(longest, float(p[2]))
	var t := 0.0
	while t < longest + 0.2:
		for k in bodies.size():
			if t >= longest - float(PEOPLE[k][2]):
				bodies[k].mood = PEOPLE[k][1]
		await get_tree().process_frame
		t += get_process_delta_time()
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join("animacion_gente.png"))
	# De cerca (G4): caras con su expresión, manos, pelo y zapatos. Dos tomas: las caras y de cuerpo entero.
	cam.fov = 32
	cam.position = Vector3(-0.42, 1.58, 2.3)
	cam.look_at(Vector3(-0.42, 1.5, 0))
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join("caras.png"))
	cam.position = Vector3(1.7, 1.0, 3.2)
	cam.look_at(Vector3(1.7, 0.85, 0))
	cam.fov = 45
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join("cuerpos.png"))
	# Manos de primera persona con cada herramienta (una foto por herramienta).
	for b in bodies:
		b.queue_free()
	var hands := FpHands.new()
	cam.add_child(hands)
	cam.position = Vector3(0, 1.6, 0)
	cam.rotation = Vector3(-0.35, 0, 0)
	cam.fov = 70
	var board := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.8, 0.05, 0.6)
	board.mesh = bm
	board.position = Vector3(0, 1.0, -0.75)
	add_child(board)
	for tool in [FpHands.Tool.SCALER, FpHands.Tool.KNIFE, FpHands.Tool.CLEAVER, FpHands.Tool.PAPER,
			FpHands.Tool.SPONGE, FpHands.Tool.ROLLER, FpHands.Tool.TROWEL]:
		hands._set_tool(tool)
		hands._shown = 1.0
		hands._phase = 1.0
		hands.visible = true
		hands._pose()
		for f in 4:
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(out.path_join("manos_%s.png" % FpHands.Tool.keys()[tool].to_lower()))
	get_tree().quit()
