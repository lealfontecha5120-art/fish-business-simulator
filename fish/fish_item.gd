class_name FishItem
extends PickableItem
## Un pescado: especie, peso, frescura y pasos de preparación hechos.
## El modelo se arma desde código según la especie y su estado (fish/fish_visual.gd).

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
## Distancia del centro del pescado a la superficie donde descansa. -1 = la de su forma de choque
## (en el piso o en la tabla); la carretilla y las vitrinas ponen la suya. Solo mueve el dibujo.
var rest_height := -1.0
## Giro del dibujo sobre la superficie (la carretilla alterna cabezas y colas). Solo dibujo.
var rest_yaw := 0.0
## Corrimiento del dibujo sobre la superficie (la capa de arriba de la carretilla). Solo dibujo.
var rest_offset := Vector3.ZERO
## Del centro del dibujo a su cara de abajo (cambia con el estado: entero, postas o filetes).
var _visual_bottom := 0.0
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


## Saltito del dibujo al terminar un paso en la tabla (Fase 12, Paso 3; solo dibujo).
func pop() -> void:
	if not is_inside_tree():
		return
	_visual_root.scale = Vector3.ONE * 1.12
	create_tween().tween_property(_visual_root, "scale", Vector3.ONE, 0.18) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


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
	# Piel mojada que brilla (docs/ESTILO.md, paso 2). Con escamas brilla con destellos (un poco de
	# metal); ya escamado queda liso y más lustroso. Con más metal reflejaba el cielo y los
	# pescados plateados parecían de cromo, todos iguales (revisión del Paso 2).
	_body_material.roughness = 0.22 if scaled else 0.32
	_body_material.metallic = 0.05 if scaled else 0.1
	_body_material.metallic_specular = 0.5
	_body_material.rim_enabled = true
	_body_material.rim = 0.15
	_body_material.rim_tint = 0.4
	# Piel mojada (G5): una capa brillante encima ("clearcoat"), como el agua sobre el pescado fresco. En el
	# renderizador de respaldo (OpenGL) no se dibuja y queda como antes.
	_body_material.clearcoat_enabled = true
	_body_material.clearcoat = 0.45
	_body_material.clearcoat_roughness = 0.12
	_last_quality = -1
	_update_tint()

	_visual_root.rotation = Vector3.ZERO
	var mesh: Mesh = null
	if species.model_scene and not has_step(FishOrder.Step.FILLET) and not has_step(FishOrder.Step.STEAKS):
		var model := species.model_scene.instantiate()
		_visual_root.add_child(model)
		if model is Node3D:
			(model as Node3D).scale = Vector3.ONE * length
		_visual_bottom = radius
	else:
		# Todo el pescado es una sola malla (se dibuja de una vez); el color va en los vértices
		# y el material solo oscurece cuando se daña.
		var mb := MeshBuilder.new()
		var cut := has_step(FishOrder.Step.FILLET) or has_step(FishOrder.Step.STEAKS)
		if has_step(FishOrder.Step.FILLET):
			FishVisual.build_fillets(mb, species)
			_visual_bottom = 0.02
		elif has_step(FishOrder.Step.STEAKS):
			FishVisual.build_steaks(mb, species)
			_visual_bottom = FishVisual.steak_thickness(species) * 0.5
		else:
			FishVisual.build_whole(mb, species, has_step(FishOrder.Step.GUT))
			# Acostado de lado, como en el hielo de una pesquería: desde arriba se ve la silueta.
			_visual_root.rotation.x = -PI * 0.5
			_visual_bottom = FishVisual.half_width(species)
		if cut:
			# La carne cortada no brilla como metal: es mate y algo húmeda.
			_body_material.metallic = 0.0
			_body_material.roughness = 0.42
			_body_material.rim = 0.12
			# La carne cortada está húmeda, pero brilla menos que la piel.
			_body_material.clearcoat = 0.25
		# Los pescados son pequeños: no proyectan sombra (ahorra una llamada por corte de sombra).
		var mi := mb.commit_to(_visual_root, "FishMesh", _body_material)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh = mi.mesh
	_place_visual()

	if is_packed():
		var bag := StandardMaterial3D.new()
		bag.albedo_color = BAG_COLOR
		bag.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		# La bolsa envuelve lo que se ve (pescado acostado, postas o filetes).
		var box := AABB(Vector3(-length * 0.5, -radius, -radius), Vector3(length, radius * 2.0, radius * 2.0))
		if mesh:
			box = mesh.get_aabb()
		box = box.grow(0.03)
		_add_box(box.size, box.get_center(), bag)


## Pone el dibujo sobre la superficie donde descansa el pescado (rest_height), con un giro.
func set_rest_height(value: float, yaw := 0.0, offset := Vector3.ZERO) -> void:
	rest_height = value
	rest_yaw = yaw
	rest_offset = offset
	_place_visual()


## Grueso del dibujo tal como está apoyado (entero de lado, postas o filetes).
func visual_thickness() -> float:
	return _visual_bottom * 2.0


func _place_visual() -> void:
	if _visual_root == null:
		return
	var rest := rest_height if rest_height >= 0.0 else species.length_m * 0.2
	_visual_root.position = Vector3(0, -rest + _visual_bottom, 0) + rest_offset
	_visual_root.rotation.y = rest_yaw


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
