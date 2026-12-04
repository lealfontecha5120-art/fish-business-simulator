extends Node
## Herramienta (Fase 14): cuánto cuesta dibujar la finca llena (las ocho líneas abiertas, con operarios y bandejas en
## la banda). Pone la cámara en varios lugares y escribe, para cada uno, las llamadas de dibujo, los objetos y los
## triángulos del cuadro, los nodos y el tiempo de proceso. Sirve para comparar antes y después de un cambio.
## Uso (necesita pantalla o Xvfb): godot --path . --resolution 1280x720 res://tests/medir_finca.tscn -- [informe.txt]

## [nombre, posición de la cámara, punto al que mira].
const VIEWS := [
	["galpón", Vector3(-6.5, 1.7, 4.5), Vector3(4.0, 1.0, -6.0)],
	["nave", Vector3(-6.0, 1.7, -14.0), Vector3(4.0, 1.0, -26.0)],
	["planta", Vector3(-36.0, 1.7, 4.0), Vector3(-26.0, 1.0, -6.0)],
	["complejo", Vector3(-36.0, 1.7, -14.0), Vector3(-26.0, 1.0, -26.0)],
	["patio", Vector3(8.0, 2.2, 3.5), Vector3(-20.0, 1.0, -15.0)],
	# Revisión ronda 1 de la Fase 16: desde el patio de carga hacia el galpón (el camión, el montacargas y las líneas).
	["patio_al_galpon", Vector3(19.0, 2.0, 3.0), Vector3(10.0, 1.0, -5.0)],
	["desde_afuera", Vector3(-17.0, 14.0, 20.0), Vector3(-17.0, 0.0, -15.0)],
	# Fase 15: el muelle con la flota y las jaulas, y la exportadora.
	["muelle", Vector3(-10.0, 3.0, -44.0), Vector3(-25.0, 0.0, -66.0)],
	["exportadora", Vector3(27.0, 1.7, -18.0), Vector3(27.0, 1.0, -36.0)],
]

var site: PlantSite


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	var out_path: String = args[0] if args.size() > 0 else "user://medir_finca.txt"
	GameState.game_active = false
	GameState.new_game()
	GameState.quick_test = true
	# La misma finca llena de la Prueba de rendimiento (con un minuto de planta andando).
	site = load(PerformanceTest.prepare_full_finca()).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	var p := GameState.plant
	site._on_plant_changed()
	for i in 30:
		await get_tree().process_frame
	var rows: PackedStringArray = ["Finca llena (8 líneas, %d operarios, %d nodos)" % [p.operators_total(), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)]]
	rows.append("lugar | llamadas de dibujo | objetos | triángulos | proceso ms")
	var cam := Camera3D.new()
	add_child(cam)
	cam.make_current()
	for v: Array in VIEWS:
		cam.global_position = v[1]
		cam.look_at(v[2])
		rows.append(await _measure_row(v[0]))
		if v[0] == "patio" or v[0] == "planta":
			rows.append("  " + _breakdown(cam))
	# La vista desde arriba (B), con su propia cámara y sin techos (revisión ronda 2 de la Fase 14: no estaba en la tabla).
	site.toggle_top_view()
	rows.append(await _measure_row("vista_desde_arriba"))
	site.toggle_top_view()
	cam.make_current()
	# Qué se repite más (candidatos a MultiMesh): piezas visibles agrupadas por tipo y malla.
	var groups := {}
	for n in site.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if not g.is_visible_in_tree():
			continue
		var key := g.get_class()
		if g is MeshInstance3D and (g as MeshInstance3D).mesh:
			var m := (g as MeshInstance3D).mesh
			key += " %s (%d partes)" % [m.resource_name if m.resource_name != "" else str(m.get_instance_id()), m.get_surface_count()]
		elif g is Label3D:
			key = "Label3D"
		groups[key] = int(groups.get(key, 0)) + 1
	var keys := groups.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return groups[a] > groups[b])
	rows.append("")
	rows.append("Lo que más se repite (visible):")
	for k in keys.slice(0, 15):
		rows.append("%d × %s" % [groups[k], k])
	var by_parent := {}
	for n in site.find_children("*", "GeometryInstance3D", true, false):
		if (n as Node3D).is_visible_in_tree():
			var parent_name := String(n.get_parent().name).rstrip("0123456789")
			by_parent[parent_name] = int(by_parent.get(parent_name, 0)) + 1
	var pk := by_parent.keys()
	pk.sort_custom(func(a: String, b: String) -> bool: return by_parent[a] > by_parent[b])
	rows.append("")
	rows.append("Por padre:")
	for k in pk.slice(0, 15):
		rows.append("%d × %s" % [by_parent[k], k])
	var text := "\n".join(rows)
	print(text)
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	if f:
		f.store_string(text + "\n")
		f.close()
	get_tree().quit()


## Una fila de la tabla: el promedio de 30 cuadros después de dejar asentar la vista 20.
func _measure_row(label: String) -> String:
	var draws := 0.0
	var objects := 0.0
	var prims := 0.0
	var proc := 0.0
	for i in 20:
		await get_tree().process_frame
	for i in 30:
		await get_tree().process_frame
		draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		objects += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		prims += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		proc += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	return "%s | %d | %d | %d | %.2f" % [label, roundi(draws / 30.0), roundi(objects / 30.0), roundi(prims / 30.0), proc / 30.0]


## De qué se componen las llamadas de dibujo de esta vista: superficies a la vista y con sombra, por tipo de pieza
## (el nombre del padre y el de la pieza, sin números).
func _breakdown(cam: Camera3D) -> String:
	var planes := cam.get_frustum()
	var shadow_distance: float = Settings.SHADOW_DISTANCE_BY_QUALITY[int(Settings.get_value("quality"))]
	var kinds := {}
	for node in site.find_children("*", "GeometryInstance3D", true, false):
		var gi := node as GeometryInstance3D
		if not gi.is_visible_in_tree():
			continue
		var aabb := gi.global_transform * gi.get_aabb()
		var dist := cam.global_position.distance_to(aabb.get_center())
		if gi.visibility_range_end > 0.0 and dist > gi.visibility_range_end + gi.visibility_range_end_margin:
			continue
		var visible := _in_frustum(planes, aabb)
		var casts := gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and dist < shadow_distance + aabb.get_longest_axis_size()
		if not visible and not casts:
			continue
		var surfaces := 1
		if gi is MeshInstance3D:
			if (gi as MeshInstance3D).mesh == null:
				continue
			surfaces = (gi as MeshInstance3D).mesh.get_surface_count()
		var key := "%s/%s" % [String(gi.get_parent().name).rstrip("0123456789").trim_prefix("@"), String(gi.name).rstrip("0123456789").trim_prefix("@")]
		var k: Array = kinds.get(key, [0, 0])
		if visible:
			k[0] += surfaces
		if casts:
			k[1] += surfaces
		kinds[key] = k
	var keys := kinds.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return kinds[a][0] + kinds[a][1] > kinds[b][0] + kinds[b][1])
	var parts: PackedStringArray = []
	var tv := 0
	var ts := 0
	for k in keys:
		tv += kinds[k][0]
		ts += kinds[k][1]
	for k in keys.slice(0, 14):
		parts.append("%s %d+%d" % [k, kinds[k][0], kinds[k][1]])
	return "a la vista %d superficies, con sombra %d (sombra hasta %.0f m); por tipo (vista+sombra): %s" % [tv, ts, shadow_distance, ", ".join(parts)]


static func _in_frustum(planes: Array[Plane], aabb: AABB) -> bool:
	for plane in planes:
		var n := plane.normal
		var p := aabb.position + Vector3(aabb.size.x if n.x < 0.0 else 0.0, aabb.size.y if n.y < 0.0 else 0.0,
			aabb.size.z if n.z < 0.0 else 0.0)
		if plane.distance_to(p) > 0.0:
			return false
	return true
