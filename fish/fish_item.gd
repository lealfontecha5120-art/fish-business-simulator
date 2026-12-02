class_name FishItem
extends PickableItem
## Un pescado: especie, peso, frescura y pasos de preparación hechos.
## El modelo es provisional y se arma desde código según su estado.

const SCENE_PATH := "res://fish/fish_item.tscn"
const SPOILED_COLOR := Color(0.42, 0.48, 0.32)
## Tinte que se multiplica sobre los colores del pescado cuando se daña.
const SPOILED_TINT := Color(0.62, 0.72, 0.45)
const FLESH_COLOR := Color(0.96, 0.78, 0.72)
const BAG_COLOR := Color(0.95, 0.97, 1.0, 0.45)

var species: FishSpecies
var weight_kg := 0.5
## De 100 (recién pescado) a 0 (dañado).
var freshness := 100.0
## Pasos de preparación ya hechos (valores de FishOrder.Step).
var steps: Array[int] = []
## Lo marca la carretilla mientras está guardado con hielo.
var cooled := false

var _body_material := StandardMaterial3D.new()
var _visual_root: Node3D
var _last_quality := -1


static func create(p_species: FishSpecies, p_weight: float, p_freshness: float) -> FishItem:
	var fish: FishItem = load(SCENE_PATH).instantiate()
	fish.species = p_species
	fish.weight_kg = p_weight
	fish.freshness = p_freshness
	return fish


func _ready() -> void:
	collision_layer = 4
	collision_mask = 5
	mass = maxf(weight_kg, 0.2)
	var radius := species.length_m * 0.2
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = radius
	capsule.height = maxf(species.length_m, radius * 2.0 + 0.01)
	collision.shape = capsule
	collision.rotation.z = PI * 0.5
	add_child(collision)
	_visual_root = Node3D.new()
	add_child(_visual_root)
	_rebuild_visual()


func _process(delta: float) -> void:
	var hours := GameState.game_hours_per_second() * delta
	if hours > 0.0:
		decay(hours)


## Pierde frescura por el paso del tiempo (más lento si está con hielo).
func decay(hours: float) -> void:
	var b := GameState.balance
	var rate := b.freshness_loss_per_hour_iced if cooled else b.freshness_loss_per_hour
	rate *= species.decay_multiplier * GameState.decay_multiplier() * GameState.tool_effect("decay")
	if cooled:
		rate *= GameState.tool_effect("iced_decay")
	freshness = maxf(freshness - rate * hours, 0.0)
	_update_tint()


## Datos para guardar el pescado entre días (y en la partida guardada).
func to_dict() -> Dictionary:
	return {"species": species.id, "weight": weight_kg, "freshness": freshness, "steps": steps.duplicate()}


static func from_dict(data: Dictionary) -> FishItem:
	var s := GameState.get_species(data.get("species", ""))
	if s == null:
		return null
	var fish := create(s, float(data.get("weight", s.average_weight())), float(data.get("freshness", 100.0)))
	for step in data.get("steps", []):
		fish.steps.append(int(step))
	return fish


func get_quality() -> Economy.Quality:
	return Economy.quality_of(freshness, GameState.balance)


# --- Preparación -----------------------------------------------------------

func has_step(step: int) -> bool:
	return steps.has(step)


func add_step(step: int) -> void:
	if not steps.has(step):
		steps.append(step)
		if is_inside_tree():
			_rebuild_visual()


func get_cut_step() -> int:
	for s in FishOrder.CUT_STEPS:
		if has_step(s):
			return s
	return -1


func is_packed() -> bool:
	return has_step(FishOrder.Step.PACK)


## ¿Este pescado ya está listo para entregar a ese pedido?
func is_ready_for(order: FishOrder) -> bool:
	if order == null or species.id != order.species_id or not _cut_matches(order):
		return false
	for s in order.required_steps():
		if not has_step(s):
			return false
	return true


## ¿Todavía se puede preparar para ese pedido? (por ejemplo, un filete ya no sirve para postas)
func is_compatible_with(order: FishOrder) -> bool:
	if order == null or species.id != order.species_id or not _cut_matches(order):
		return false
	return is_ready_for(order) or not is_packed()


func _cut_matches(order: FishOrder) -> bool:
	var cut := get_cut_step()
	return cut == -1 or order.required_steps().has(cut)


## Próximo paso que falta para ese pedido, o -1 si no falta nada.
func next_step_for(order: FishOrder) -> int:
	for s in order.required_steps():
		if not has_step(s):
			return s
	return -1


# --- Texto -------------------------------------------------------------

func get_display_name() -> String:
	var parts: PackedStringArray = [tr(species.name_key), "%.2f kg" % weight_kg,
		tr(Economy.QUALITY_KEYS[get_quality()])]
	var state := get_state_key()
	if state != "":
		parts.append(tr(state))
	return " · ".join(parts)


func get_state_key() -> String:
	if is_packed():
		return "FISHSTATE_PACKED"
	if has_step(FishOrder.Step.FILLET):
		return "FISHSTATE_FILLET"
	if has_step(FishOrder.Step.STEAKS):
		return "FISHSTATE_STEAKS"
	if has_step(FishOrder.Step.GUT):
		return "FISHSTATE_CLEAN"
	if has_step(FishOrder.Step.SCALE):
		return "FISHSTATE_SCALED"
	return ""


# --- Modelo provisional --------------------------------------------------

func _rebuild_visual() -> void:
	for child in _visual_root.get_children():
		child.queue_free()
	var length := species.length_m
	var radius := length * 0.2
	var scaled := has_step(FishOrder.Step.SCALE)
	_body_material.vertex_color_use_as_albedo = true
	_body_material.vertex_color_is_srgb = true
	_body_material.roughness = 0.3 if scaled else 0.75
	_body_material.metallic = 0.35 if scaled else 0.1
	_last_quality = -1
	_update_tint()

	if species.model_scene and not has_step(FishOrder.Step.FILLET) and not has_step(FishOrder.Step.STEAKS):
		var model := species.model_scene.instantiate()
		_visual_root.add_child(model)
		if model is Node3D:
			(model as Node3D).scale = Vector3.ONE * length
	else:
		# Todo el pescado es una sola malla (se dibuja de una vez); el color va en los vértices
		# y el material solo oscurece cuando se daña.
		var mb := MeshBuilder.new()
		var skin := species.color
		if has_step(FishOrder.Step.FILLET):
			for i in 2:
				var z := (i - 0.5) * radius * 1.7
				mb.add_sphere(1.0, Vector3(0, 0.0, z), FLESH_COLOR, Vector3(length * 0.4, 0.018, radius * 0.75), 16, 8)
				mb.add_sphere(1.0, Vector3(0, -0.008, z), skin, Vector3(length * 0.41, 0.012, radius * 0.77), 16, 8)
		elif has_step(FishOrder.Step.STEAKS):
			for i in 3:
				var x := (i - 1) * length * 0.3
				mb.add_cylinder(radius, length * 0.2, Vector3(x, 0, 0), skin, Vector3(0, 0, PI * 0.5), Vector3(1.0, 1.0, 0.65))
				mb.add_cylinder(radius * 0.86, length * 0.2 + 0.006, Vector3(x, 0, 0), FLESH_COLOR, Vector3(0, 0, PI * 0.5), Vector3(1.0, 1.0, 0.65))
		else:
			_build_whole_fish(mb, length, radius, skin)
			if has_step(FishOrder.Step.GUT):
				mb.add_box(Vector3(length * 0.45, 0.012, 0.02), Vector3(-length * 0.05, -radius * 0.9, 0), Color(0.6, 0.15, 0.15))
		# Los pescados son pequeños: no proyectan sombra (ahorra una llamada por corte de sombra).
		mb.commit_to(_visual_root, "FishMesh", _body_material).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	if is_packed():
		var bag := StandardMaterial3D.new()
		bag.albedo_color = BAG_COLOR
		bag.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_add_box(Vector3(length + 0.08, radius * 2.0 + 0.08, radius * 2.0 + 0.1), Vector3.ZERO, bag)


## Pescado entero de figuras: cuerpo ovalado y aplanado, cola, aletas y ojos (la cabeza mira a -X).
func _build_whole_fish(mb: MeshBuilder, length: float, radius: float, skin: Color) -> void:
	mb.add_sphere(1.0, Vector3.ZERO, skin, Vector3(length * 0.46, radius, radius * 0.6), 16, 8)
	mb.add_sphere(1.0, Vector3(-length * 0.03, -radius * 0.4, 0), skin.lightened(0.35), Vector3(length * 0.38, radius * 0.55, radius * 0.52), 16, 8)
	var fin_color := skin.darkened(0.12)
	for side in [-1, 1]:
		mb.add_prism(Vector3(radius * 1.1, length * 0.22, 0.012), Vector3(length * 0.52, side * radius * 0.42, 0),
			fin_color, Vector3(0, 0, PI * 0.5 + side * 0.55))
	mb.add_prism(Vector3(length * 0.3, radius * 0.7, 0.01), Vector3(-length * 0.02, radius * 1.15, 0), fin_color, Vector3.ZERO, 0.2)
	for side in [-1, 1]:
		var eye_pos := Vector3(-length * 0.33, radius * 0.25, side * radius * 0.42)
		mb.add_sphere(radius * 0.17, eye_pos, Color(0.95, 0.95, 0.92), Vector3.ONE, 8, 4)
		mb.add_sphere(radius * 0.09, eye_pos + Vector3(-0.004, 0, side * radius * 0.11), Color(0.05, 0.05, 0.06), Vector3.ONE, 6, 3)


func _add_box(size: Vector3, pos: Vector3, material: Material) -> void:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	box.material = material
	mi.mesh = box
	mi.position = pos
	_visual_root.add_child(mi)


func _update_tint() -> void:
	var q := int(get_quality())
	if q == _last_quality:
		return
	_last_quality = q
	var spoil := clampf(1.0 - freshness / 100.0, 0.0, 1.0)
	# El color va en la malla; el material lo multiplica: blanco = fresco, verdoso = dañado.
	_body_material.albedo_color = Color.WHITE.lerp(SPOILED_TINT, spoil * 0.85)
