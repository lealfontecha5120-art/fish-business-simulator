extends Node
## Herramienta: capturas del modo construir, del local amoblado y del mapa de la ciudad.
## Uso (necesita pantalla o Xvfb): godot --path . res://tests/capture_build.tscn -- <carpeta>

const LAYOUT := [
	["display_large", Vector2(0.0, -0.5), 0], ["display_small", Vector2(2.5, -0.5), 0],
	["fridge", Vector2(4.0, -2.0), 0], ["steel_table", Vector2(1.0, -3.0), 0], ["pro_board", Vector2(-1.0, -3.0), 0],
	["register", Vector2(-2.0, 1.5), 0], ["counter", Vector2(-2.0, 0.25), 1], ["plant", Vector2(4.25, 3.25), 0],
	["plant", Vector2(-4.25, 1.25), 0], ["aquarium", Vector2(3.5, 2.0), 0], ["sign_shop", Vector2(-3.0, -3.25), 0],
	["lamp", Vector2(4.25, 0.75), 0], ["bench", Vector2(2.5, 3.25), 0],
]

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	GameState.game_active = false
	GameState.new_game()
	GameState.money = 5000.0
	GameState.reputation = 5.0
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	var site: RenovationSite = load("res://world/renovation/local_esperanza.tscn").instantiate()
	site.autosave = false
	add_child(site)
	for i in 20:
		await get_tree().process_frame
	for o in site.objects:
		if not o is RenoPaintPanel:
			o.finish()
	var colors := [1, 1, 0, 2, 2, 0, 0, 1, 1]
	var k := 0
	for o in site.objects:
		if o is RenoPaintPanel:
			site.paint_color_index = colors[k]
			k += 1
			while o.needs_work():
				o.work(0.5)
	var build := site.build_mode
	build.enter()
	build.apply_floor(GameState.get_furniture("floor_white"))
	for item in LAYOUT:
		build.select_item(GameState.get_furniture(item[0]))
		build.ghost_rotation = item[2]
		build.set_ghost_center(item[1])
		if not build.place():
			print("No cupo: ", item[0])
	build.cancel()
	build.select_item(GameState.get_furniture("freezer"))
	build.set_ghost_center(Vector2(-1.5, 3.0))
	build.message = ""
	build.ui.refresh()
	for i in 20:
		await get_tree().process_frame
	_save("construir")
	build.set_ghost_center(Vector2(0.0, -0.5))
	for i in 5:
		await get_tree().process_frame
	_save("construir_no_cabe")
	build.exit()
	var player := site.player
	player.global_position = Vector3(-0.5, 0.15, 2.0)
	player.rotation = Vector3(0, deg_to_rad(15.0), 0)
	player.head.rotation = Vector3(deg_to_rad(-14.0), 0, 0)
	for i in 20:
		await get_tree().process_frame
	_save("local_amoblado")
	site.open_menu("map")
	for i in 10:
		await get_tree().process_frame
	_save("mapa")
	get_tree().quit()


func _save(shot: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
