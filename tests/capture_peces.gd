extends Node3D
## Captura de los pescados de las 9 especies para revisar su dibujo (Fase 11, Paso 2): enteros
## acostados de lado, o en postas y filetes. Fondo neutro y luz fija para comparar entre pasos.
## Uso: godot --path . --resolution 1600x1000 res://tests/capture_peces.tscn -- <salida.png> <enteros|cortes>
func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var mode: String = args[1] if args.size() > 1 else "enteros"
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.85, 0.88, 0.9)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.7, 0.75, 0.85)
	e.ambient_light_energy = 0.7
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.9, 0.5, 0)
	sun.light_energy = 1.2
	add_child(sun)
	var i := 0
	for s: FishSpecies in GameState.species:
		var col := i % 3
		var row := i / 3
		var base := Vector3(col * 1.3 - 1.3, 0, row * 0.75 - 0.75)
		var states := [0] if mode == "enteros" else [1, 2]
		for k in states.size():
			var f := FishItem.create(s, s.average_weight(), 100.0)
			f.freeze = true
			add_child(f)
			if states[k] == 1:
				f.add_step(FishOrder.Step.STEAKS)
			elif states[k] == 2:
				f.add_step(FishOrder.Step.FILLET)
			f.position = base + Vector3(0, 0, -0.12 + k * 0.3 if mode == "cortes" else 0.0)
		var lab := Label3D.new()
		lab.text = s.id
		lab.pixel_size = 0.0015
		lab.font_size = 48
		lab.outline_size = 8
		lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lab.position = base + Vector3(0, 0.02, 0.3)
		add_child(lab)
		i += 1
	var cam := Camera3D.new()
	cam.position = Vector3(0, 2.2, 2.0)
	add_child(cam)
	cam.look_at(Vector3(0, 0, -0.05))
	cam.fov = 50
	for k in 20:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(args[0])
	get_tree().quit()
