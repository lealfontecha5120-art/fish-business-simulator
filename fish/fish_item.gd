class_name FishItem
extends PickableItem
## Un pescado: especie, peso, frescura y pasos de preparación hechos.
## El modelo es provisional y se arma desde código según su estado.

const SCENE_PATH := "res://fish/fish_item.tscn"
const SPOILED_COLOR := Color(0.42, 0.48, 0.32)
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
	_body_material.roughness = 0.3 if scaled else 0.75
	_body_material.metallic = 0.35 if scaled else 0.1
	_last_quality = -1
	_update_tint()

	if has_step(FishOrder.Step.FILLET):
		var flesh := StandardMaterial3D.new()
		flesh.albedo_color = FLESH_COLOR
		for i in 2:
			_add_box(Vector3(length * 0.75, 0.025, radius * 1.4),
				Vector3(0, 0.0, (i - 0.5) * radius * 1.6), flesh)
	elif has_step(FishOrder.Step.STEAKS):
		for i in 3:
			var piece := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = radius
			cyl.bottom_radius = radius
			cyl.height = length * 0.22
			cyl.material = _body_material
			piece.mesh = cyl
			piece.rotation.z = PI * 0.5
			piece.position.x = (i - 1) * length * 0.3
			_visual_root.add_child(piece)
	else:
		var body := MeshInstance3D.new()
		var capsule := CapsuleMesh.new()
		capsule.radius = radius
		capsule.height = maxf(length, radius * 2.0 + 0.01)
		capsule.material = _body_material
		body.mesh = capsule
		body.rotation.z = PI * 0.5
		_visual_root.add_child(body)
		_add_box(Vector3(0.02, radius * 1.8, radius * 1.4), Vector3(length * 0.55, 0, 0), _body_material)
		if has_step(FishOrder.Step.GUT):
			var cut := StandardMaterial3D.new()
			cut.albedo_color = Color(0.6, 0.15, 0.15)
			_add_box(Vector3(length * 0.5, 0.01, 0.02), Vector3(0, -radius * 0.95, 0), cut)

	if is_packed():
		var bag := StandardMaterial3D.new()
		bag.albedo_color = BAG_COLOR
		bag.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_add_box(Vector3(length + 0.08, radius * 2.0 + 0.08, radius * 2.0 + 0.1), Vector3.ZERO, bag)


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
	_body_material.albedo_color = species.color.lerp(SPOILED_COLOR, spoil * 0.85)
