extends Node
## Herramienta (Fase 12, G3): de qué se componen las llamadas de dibujo de una escena. Arma la zona como la
## medición de rendimiento (tests/benchmark.tscn, escena "llena": la carretilla con pescado y la gente a la
## vista) y, sin dibujar nada, cuenta lo que queda dentro de lo que ve la cámara:
## - cada pieza (malla) con su número de superficies (cada superficie es una llamada de dibujo por pasada);
## - las que proyectan sombra dentro de la distancia de la sombra (se dibujan otra vez por cada corte);
## - las transparentes (se dibujan encima de lo de atrás: si cubren mucha pantalla, cuestan);
## - las mallas que se repiten (las que más se repiten son candidatas a MultiMesh).
## Uso: godot --headless --path . res://tests/medir_dibujo.tscn -- [zona] [personas] [calidad] [lista]
## Con "lista" escribe también cada grupo de piezas iguales.

const QUALITY_NAMES: Array[String] = ["bajo", "medio", "alto", "ultra"]


func _ready() -> void:
	Settings.use_tool_defaults()
	seed(11)
	var args := OS.get_cmdline_user_args()
	var zone: String = args[0] if args.size() > 0 else "plaza"
	var people: int = int(args[1]) if args.size() > 1 else 30
	var quality := maxi(QUALITY_NAMES.find(args[2] if args.size() > 2 else "medio"), 0)
	var verbose := args.size() > 3 and args[3] == "lista"
	Settings.values["quality"] = quality
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = zone
	GameState.weather = GameState.Weather.SUNNY
	GameState.money = 2000.0
	var site: WorkSite = load(GameState.get_zone(zone).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	for s in GameState.get_zone_species():
		for i in 3:
			site.cart.buy_fish(s)
	seed(11)
	for i in people:
		var c := site.spawner.spawn_passerby(i < 6, "habitual")
		c.position.x = randf_range(-20.0, 20.0)
	var player := site.player
	player.global_position = Vector3(-3.0, 0.2, 2.0)
	player.rotation = Vector3(0, deg_to_rad(-120.0), 0)
	for i in 10:
		await get_tree().process_frame
	var cam := player.get_active_camera()
	var planes := cam.get_frustum()
	var shadow_distance: float = Settings.SHADOW_DISTANCE_BY_QUALITY[quality]
	var groups := {}
	var totals := {"piezas": 0, "superficies": 0, "con sombra": 0, "sombra solo": 0, "transparentes": 0,
		"partículas": 0, "multimesh": 0}
	var by_kind := {}
	for node in site.find_children("*", "GeometryInstance3D", true, false):
		var gi := node as GeometryInstance3D
		if not gi.is_visible_in_tree() or not (gi.layers & cam.cull_mask):
			continue
		var aabb := gi.global_transform * gi.get_aabb()
		var dist := cam.global_position.distance_to(aabb.get_center())
		if gi.visibility_range_end > 0.0 and dist > gi.visibility_range_end + gi.visibility_range_end_margin:
			continue
		var visible := _in_frustum(planes, aabb)
		var casts := gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and dist < shadow_distance + aabb.get_longest_axis_size()
		var shadow_only := gi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		if not visible and not casts:
			continue
		var surfaces := 1
		var mesh_id := ""
		var transparent := false
		if gi is MeshInstance3D:
			var mi := gi as MeshInstance3D
			if mi.mesh == null:
				continue
			surfaces = mi.mesh.get_surface_count()
			mesh_id = "%s#%d" % [mi.mesh.resource_path if mi.mesh.resource_path != "" else mi.mesh.get_class(), mi.mesh.get_instance_id()]
			for s in surfaces:
				var m := mi.get_active_material(s)
				if m is BaseMaterial3D and (m as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					transparent = true
		elif gi is MultiMeshInstance3D:
			totals["multimesh"] += 1
			mesh_id = "MultiMesh#%d" % gi.get_instance_id()
		elif gi is CPUParticles3D or gi is GPUParticles3D:
			totals["partículas"] += 1
			mesh_id = "Partículas#%d" % gi.get_instance_id()
			transparent = true
		else:
			mesh_id = gi.get_class()
		var kind := _kind(gi, site)
		if visible and not shadow_only:
			totals["piezas"] += 1
			totals["superficies"] += surfaces
			if transparent:
				totals["transparentes"] += surfaces
			by_kind[kind] = int(by_kind.get(kind, 0)) + surfaces
		if casts:
			totals["con sombra"] += surfaces
			if shadow_only:
				totals["sombra solo"] += surfaces
		var g: Dictionary = groups.get(mesh_id, {"n": 0, "surfaces": surfaces, "shadow": casts, "transparent": transparent,
			"example": str(site.get_path_to(gi)), "kind": kind})
		g["n"] = int(g["n"]) + 1
		groups[mesh_id] = g
	# Mallas que se repiten (la misma malla en varias piezas).
	var repeated: Array = []
	for k in groups:
		if int(groups[k]["n"]) > 1:
			repeated.append(groups[k])
	repeated.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["n"]) > int(b["n"]))
	var kinds: PackedStringArray = []
	var kind_keys := by_kind.keys()
	kind_keys.sort_custom(func(a: String, b: String) -> bool: return int(by_kind[a]) > int(by_kind[b]))
	for k in kind_keys:
		kinds.append("%s %d" % [k, by_kind[k]])
	var rep: PackedStringArray = []
	for g: Dictionary in repeated.slice(0, 8):
		rep.append("%s ×%d (%s)" % [g["example"].get_file(), g["n"], g["kind"]])
	print("DIBUJO %s (%s, %d personas): a la vista %d piezas, %d superficies (%d transparentes, %d sistemas de partículas, %d multimesh) · con sombra dentro de %.0f m: %d superficies (%d solo sombra) · por tipo: %s · mallas repetidas: %s" % [
		zone, QUALITY_NAMES[quality], people, totals["piezas"], totals["superficies"], totals["transparentes"],
		totals["partículas"], totals["multimesh"], shadow_distance, totals["con sombra"], totals["sombra solo"],
		", ".join(kinds), ", ".join(rep) if not rep.is_empty() else "ninguna"])
	if verbose:
		var all := groups.values()
		all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["n"]) * int(a["surfaces"]) > int(b["n"]) * int(b["surfaces"]))
		for g: Dictionary in all:
			print("  %3d × %d sup. %s%s %s (%s)" % [g["n"], g["surfaces"], "sombra " if g["shadow"] else "", "transp. " if g["transparent"] else "", g["example"], g["kind"]])
	get_tree().quit()


## ¿La caja toca lo que ve la cámara? (los planos de la cámara miran hacia afuera)
static func _in_frustum(planes: Array[Plane], aabb: AABB) -> bool:
	for plane in planes:
		var n := plane.normal
		# La esquina de la caja más "adentro" según la normal del plano.
		var p := aabb.position + Vector3(aabb.size.x if n.x < 0.0 else 0.0, aabb.size.y if n.y < 0.0 else 0.0,
			aabb.size.z if n.z < 0.0 else 0.0)
		if plane.distance_to(p) > 0.0:
			return false
	return true


## A qué parte de la escena pertenece la pieza (para agrupar).
static func _kind(gi: Node, site: Node) -> String:
	var n := gi
	while n and n != site:
		if n is FishItem:
			return "pescado"
		if n is Customer or n.name.begins_with("Customer") or n.has_method("get_mood"):
			return "gente"
		if n is Player:
			return "jugador"
		if n.name == "MergedGeometry":
			return "edificios y piso (unidos)"
		if n.name in ["DecorKit", "StreetProps", "Backdrop", "BackdropKit", "FacadeKit", "PlazaKit"]:
			return String(n.name)
		n = n.get_parent()
	var parent := gi.get_parent()
	return String(parent.name) if parent else "?"
