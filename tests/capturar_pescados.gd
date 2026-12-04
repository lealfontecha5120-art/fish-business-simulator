extends Node3D
## Captura de los pescados con la piel de caricatura (Fase 17): las 9 especies enteras sobre hielo, y abajo
## postas, filetes, uno dañado y los rebotes (estirado al agarrarlo y aplastado al caer). Luz fija.
## Uso: godot --path . --resolution 1600x900 res://tests/capturar_pescados.tscn -- <carpeta>

const SPECIES := ["mojarra", "bocachico", "cachama", "bagre", "corvina", "pargo", "salmon", "bacalao", "caballa"]


func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "user://"
	seed(3)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.72, 0.82)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.78, 0.8, 0.84)
	e.ambient_light_energy = 0.7
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.95, 0.5, 0)
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.shadow_enabled = true
	add_child(sun)
	var bed := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(6, 3)
	bed.mesh = pm
	bed.material_override = ArtMaterials.ice()
	add_child(bed)
	var fishes: Array[FishItem] = []
	for i in SPECIES.size():
		var f := _fish(SPECIES[i], 100.0, Vector3(-2.2 + (i % 5) * 1.1, 0, -0.55 + (i / 5) * 0.55))
		fishes.append(f)
	var steaks := _fish("salmon", 100.0, Vector3(-2.2, 0, 0.7))
	steaks.add_step(FishOrder.Step.STEAKS)
	var fillet := _fish("corvina", 100.0, Vector3(-1.1, 0, 0.7))
	fillet.add_step(FishOrder.Step.FILLET)
	_fish("pargo", 15.0, Vector3(0.0, 0, 0.7))
	var held := _fish("pargo", 100.0, Vector3(1.1, 0.25, 0.7))
	var squashed := _fish("mojarra", 100.0, Vector3(2.2, 0, 0.7))
	var cam := Camera3D.new()
	cam.position = Vector3(0, 2.3, 3.0)
	cam.fov = 52
	add_child(cam)
	cam.look_at(Vector3(0, 0, 0.1))
	for i in 4:
		await get_tree().process_frame
	# Estirado y coleando (en la mano) y aplastado (recién caído): se toma la foto en el punto más marcado.
	held._bounce.squash(0.32)
	held._wiggle = 0.9
	held._set_wiggle_param()
	held.is_held = true
	squashed._bounce.pivot = squashed._rest_point()
	squashed._bounce.squash(-0.36)
	for f: FishItem in [held, squashed]:
		f._bounce.set_process(false)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join("pescados_caricatura.png"))
	# De cerca: el pargo en la mano, el aplastado y las postas.
	cam.position = Vector3(1.6, 0.9, 1.75)
	cam.look_at(Vector3(1.65, 0.1, 0.7))
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join("pescados_caricatura_cerca.png"))
	get_tree().quit()


func _fish(id: String, freshness: float, at: Vector3) -> FishItem:
	var f := FishItem.create(GameState.get_species(id), GameState.get_species(id).average_weight(), freshness)
	f.freeze = true
	add_child(f)
	f.position = at + Vector3(0, f.species.length_m * 0.2, 0)
	return f
