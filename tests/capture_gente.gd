extends Node3D
## Captura de las personas del juego (Fase 11, Paso 3): un cliente de cada tipo, los empleados,
## el inspector, el domiciliario, el ladrón y el pescadero, con su globo. Fondo neutro y luz fija.
## Uso: godot --path . --resolution 1600x900 res://tests/capture_gente.tscn -- <salida.png> [todos|cerca|cerca2]
func _ready() -> void:
	seed(5)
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
	var styles := [["habitual", 4, Color(0.95, 0.85, 0.3)], ["habitual", 4, Color(0.95, 0.85, 0.3)], ["restaurantero", 2, Color.WHITE],
		["turista", 3, Color(0.98, 0.9, 0.6)], ["regateador", 1, Color(0.2, 0.25, 0.5)], ["exigente", 1, Color(0.1, 0.1, 0.1)],
		["boda", 4, Color(0.98, 0.9, 0.95)], ["influencer", 3, Color(0.98, 0.98, 0.98)], ["asistente", 1, Color(0.95, 0.95, 0.95)],
		["aseador", 1, Color(0.95, 0.85, 0.3)], ["inspector", 1, Color(0.15, 0.3, 0.6)], ["domiciliario", 0, Color.BLACK],
		["ladron", 0, Color.BLACK]]
	var colors := {"habitual": Color(0.95, 0.55, 0.45), "restaurantero": Color(0.9, 0.9, 0.92), "turista": Color(0.3, 0.7, 0.9),
		"regateador": Color(0.45, 0.6, 0.35), "exigente": Color(0.6, 0.35, 0.7), "boda": Color(0.62, 0.45, 0.85),
		"influencer": Color(0.95, 0.45, 0.72), "asistente": Color(0.1176, 0.6157, 0.7098), "aseador": Color(0.5176, 0.7529, 0.3843),
		"inspector": Color(0.95, 0.95, 0.97), "domiciliario": Color(0.95, 0.6, 0.1), "ladron": Color(0.16, 0.16, 0.2)}
	var i := 0
	for st in styles:
		var body := CharacterBody3D.new()
		body.position = Vector3(i * 0.75 - 4.5, 0, 0)
		body.rotation.y = PI * 0.85 if i % 2 == 0 else PI * 1.1
		add_child(body)
		var lab := NpcVisuals.build(body, colors[st[0]], st[1], st[2], null, st[0])
		lab.text = st[0]
		lab.visibility_range_begin = 0.0
		i += 1
	var vend := Node3D.new()
	vend.position = Vector3(i * 0.75 - 4.5, 0, 0)
	vend.rotation.y = PI
	add_child(vend)
	NpcVisuals.build_fishmonger(vend)
	var cam := Camera3D.new()
	var mode: String = OS.get_cmdline_user_args()[1] if OS.get_cmdline_user_args().size() > 1 else "todos"
	if mode == "cerca" or mode == "cerca2":
		var cx := -2.6 if mode == "cerca" else 2.2
		cam.position = Vector3(cx, 1.55, 2.2)
		add_child(cam)
		cam.look_at(Vector3(cx, 1.2, 0))
		cam.fov = 45
	else:
		cam.position = Vector3(0, 1.6, 6.8)
		add_child(cam)
		cam.look_at(Vector3(0, 1.0, 0))
		cam.fov = 55
	for k in 15:
		await get_tree().process_frame
	print("draw calls: ", get_viewport().get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
