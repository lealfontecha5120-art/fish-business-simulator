extends Node
## Herramienta (Fase 21, P-04): cuántos píxeles mide en pantalla el texto que flota en el mundo (el alto de las
## mayúsculas), desde donde lo ve el jugador, a la resolución de la ventana. Valve pide 9 px o más en la Steam Deck.
## Uso (con pantalla o Xvfb): godot --path . --resolution 1280x800 res://tests/medir_texto.tscn -- <informe.md> [ui_scale]

const MIN_PX := 9.0
const VIEWS := [
	# [nombre, posición, giro Y (grados), inclinación de la cabeza, tercera persona]
	["carretilla", Vector3(0, 0.2, 3.3), 180.0, -22.0, false],
	["carretilla_3p", Vector3(-0.5, 0.2, 2.6), 160.0, -12.0, true],
	["clientes", Vector3(-4, 0.2, 2.6), -125.0, -6.0, false],
	["mayorista", Vector3(-12, 0.2, 3.5), 0.0, 0.0, false],
]

var _lines: PackedStringArray = []


func _ready() -> void:
	Settings.use_tool_defaults()
	get_window().size = Vector2i(1280, 800)
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://medir_texto.md"
	if args.size() > 1:
		Settings.values["ui_scale"] = float(args[1])
		Settings.apply_all()
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	add_child(site)
	var player := site.player
	var spawner := site.spawner
	spawner.auto_spawn = false
	GameState.money = 200.0
	GameState.time_minutes = 9.5 * 60
	var species := GameState.get_zone_species()
	for s in species:
		site.cart.buy_fish(s)
	site.cart.buy_ice()
	for i in 3:
		var c := spawner.spawn_passerby(true, ["habitual", "restaurantero", "turista"][i])
		c.position = Vector3(i * 1.5, spawner.walk_y, spawner.sidewalk_z)
		spawner.add_to_queue(c, FishOrder.new(species[i % species.size()].id, i + 1 as FishOrder.Prep))
	var fish: FishItem = site.cart.get_fish()[0]
	player.interactor.grab(fish)
	player.interactor.give_to(site.board)
	site.board.work(GameState.balance.time_scale * 0.6)
	for i in 40:
		await get_tree().process_frame
	var size := get_viewport().get_visible_rect().size
	# Con el estirado "canvas_items" la cámara mide en la ventana lógica (1920 de ancho): se pasa a píxeles reales.
	var real := float(get_window().size.y) / size.y
	_lines.append("# Texto del mundo en pantalla (simulado, medido por la cámara del juego)")
	_lines.append("")
	_lines.append("- Ventana: %d×%d píxeles · tamaño del texto (ui_scale): %.2f · mínimo pedido: %.0f px de alto de mayúscula." % [get_window().size.x, get_window().size.y, float(Settings.get_value("ui_scale")), MIN_PX])
	var worst := {}
	for view in VIEWS:
		player.global_position = view[1]
		player.rotation = Vector3(0, deg_to_rad(view[2]), 0)
		player.head.rotation = Vector3(deg_to_rad(view[3]), 0, 0)
		player.set_third_person(view[4])
		for i in 20:
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(out.get_basename() + "_%s.png" % view[0])
		var cam := get_viewport().get_camera_3d()
		_lines.append("")
		_lines.append("## %s" % view[0])
		_lines.append("| Texto | Tamaño | Distancia (m) | Alto en pantalla (px) |")
		_lines.append("|---|---|---|---|")
		for node in site.find_children("*", "Label3D", true, false):
			var label := node as Label3D
			if not label.is_visible_in_tree() or label.text.strip_edges() == "" or not label.has_meta(ArtText.META_SIZE):
				continue
			var at := label.global_position
			if cam.is_position_behind(at):
				continue
			var p := cam.unproject_position(at)
			if not Rect2(Vector2.ZERO, size).has_point(p):
				continue
			var dist := cam.global_position.distance_to(at)
			if dist > 12.0:
				continue
			var cap := ArtText.cap_height_of(label)
			var up := cam.global_transform.basis.y
			var px := absf(cam.unproject_position(at + up * cap).y - p.y) * real
			var kind := str(label.get_meta(ArtText.META_SIZE))
			var text := label.text.replace("\n", " / ").substr(0, 40)
			_lines.append("| %s | %s | %.1f | %.1f%s |" % [text, kind, dist, px, " ⚠" if px < MIN_PX - 0.05 else ""])
			if OS.has_environment("medir_rects"):
				var focal_l := size.y / (2.0 * tan(deg_to_rad(cam.fov) * 0.5))
				var depth := -(cam.global_transform.affine_inverse() * label.global_position).z
				print("RECT %s | %s | t=%.2f | %s | inGroup=%s" % [view[0], text, label.transparency, WorldText.screen_rect(label, cam, focal_l, depth), label.is_in_group(WorldText.GROUP)])
			if not worst.has(kind) or px < float(worst[kind][0]) - 0.0001:
				worst[kind] = [px, text, view[0]]
	_lines.insert(3, "")
	var summary: PackedStringArray = ["", "## Lo más chico de cada tamaño", "| Tamaño | Alto (px) | Texto | Vista |", "|---|---|---|---|"]
	for kind: String in worst:
		summary.append("| %s | %.1f%s | %s | %s |" % [kind, worst[kind][0], " ⚠" if float(worst[kind][0]) < MIN_PX - 0.05 else "", worst[kind][1], worst[kind][2]])
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string("\n".join(_lines.slice(0, 3)) + "\n" + "\n".join(summary) + "\n" + "\n".join(_lines.slice(3)) + "\n")
	f.close()
	print("Informe: ", out)
	get_tree().quit()
