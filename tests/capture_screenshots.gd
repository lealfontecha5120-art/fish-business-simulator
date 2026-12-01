extends Node
## Herramienta: toma capturas de la calle de pruebas desde varios puntos de vista.
## Uso (necesita pantalla o Xvfb):
##   godot --path . res://tests/capture_screenshots.tscn -- <carpeta_salida>

const VIEWS := [
	# [nombre, posición, giro Y (grados), inclinación cabeza, tercera persona]
	["inicio_1p", Vector3(0, 0.2, 2.5), 180.0, -12.0, false],
	["inicio_3p", Vector3(0, 0.2, 2.0), 180.0, -12.0, true],
	["calle", Vector3(-30, 0.2, 0), -90.0, 0.0, false],
	["zona_pruebas", Vector3(14, 0.2, 0), -90.0, -5.0, false],
	["farola", Vector3(-6, 0.2, 2.6), 180.0, -10.0, false],
]


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir: String = args[0] if args.size() > 0 else OS.get_user_data_dir()
	var street: Node3D = load("res://world/test_street.tscn").instantiate()
	add_child(street)
	var player: Player = street.get_node("Player")
	for i in 30:
		await get_tree().process_frame
	for view in VIEWS:
		player.global_position = view[1]
		player.rotation = Vector3(0, deg_to_rad(view[2]), 0)
		player.head.rotation = Vector3(deg_to_rad(view[3]), 0, 0)
		player.set_third_person(view[4])
		for i in 20:
			await get_tree().process_frame
		var path := out_dir.path_join("%s.png" % view[0])
		get_viewport().get_texture().get_image().save_png(path)
		print("Captura: ", path)
	get_tree().quit()
