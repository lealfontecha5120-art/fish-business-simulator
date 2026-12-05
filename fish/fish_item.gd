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
## Piel de caricatura (Fase 17): bandas de luz suaves, gota de brillo mojado y coleteo (ver el shader).
const SKIN_SHADER := preload("res://art/materials/pez_caricatura.gdshader")
## Coleteo (Fase 17): en la mano colea seguido; sobre el hielo da un saltito cada tanto. Cuanto más fresco,
## más se mueve; desde "regular" para abajo ya no colea (se ve de lejos cuál está fresco).
const HELD_WIGGLE := 0.55
const FLOP_WIGGLE := 0.9
## Qué tan rápido se calma el coleteo (unidades por segundo).
const WIGGLE_CALM := 1.3
## Cada cuánto (segundos, al azar entre los dos) da un saltito sobre el hielo.
const FLOP_EVERY := Vector2(6.0, 16.0)
## Frescura desde la que colea (por debajo, quieto) y desde la que colea con toda la fuerza.
const LIVELY_FROM := 45.0
const LIVELY_FULL := 85.0
## Estirar y aplastar (Fase 17): estirón al agarrarlo y aplastón al caer (según la velocidad del golpe).
const GRAB_STRETCH := 3.2
const LAND_SQUASH_PER_MS := 0.075
const LAND_SQUASH_MAX := 0.38
const PLACE_SQUASH := 0.16

var species: FishSpecies
var weight_kg := 0.5
## De 100 (recién pescado) a 0 (dañado).
var freshness := 100.0
## Pasos de preparación ya hechos (valores de FishOrder.Step).
var steps: Array[int] = []
## Lo marca la carretilla mientras está guardado con hielo.
var cooled := false

var _body_material := ShaderMaterial.new()
var _visual_root: Node3D
## Entre el pescado y su dibujo: estirar y aplastar (art/rebote.gd).
var _bounce: Rebote
## Coleteo actual (0 = quieto); se calma solo hacia 0, o hacia HELD_WIGGLE si va en la mano.
var _wiggle := 0.0
var _flop_timer := 0.0
## Mientras cae (después de soltarlo o lanzarlo) se mira la velocidad para el aplastón al tocar el piso.
var _falling_speed := 0.0
var _watch_time := 0.0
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
	_bounce = Rebote.new()
	_bounce.name = "Rebote"
	add_child(_bounce)
	_visual_root = Node3D.new()
	_bounce.add_child(_visual_root)
	_body_material.shader = SKIN_SHADER
	_body_material.set_shader_parameter("wiggle_phase", randf() * TAU)
	_flop_timer = randf_range(FLOP_EVERY.x, FLOP_EVERY.y)
	set_physics_process(false)
	_rebuild_visual()


func _process(delta: float) -> void:
	var hours := GameState.game_hours_per_second() * delta
	if hours > 0.0:
		decay(hours)
	_animate_wiggle(delta)


# --- Animación de caricatura (Fase 17) -----------------------------------

## 0 = no se mueve (dañado, cortado o empacado), 1 = recién pescado.
func liveliness() -> float:
	if _is_cut() or is_packed() or UIStyle.reduce_motion():
		return 0.0
	return clampf((freshness - LIVELY_FROM) / (LIVELY_FULL - LIVELY_FROM), 0.0, 1.0)


func get_wiggle() -> float:
	return _wiggle


## Saltito: colea un momento (sobre el hielo, al caer o al ponerlo en su lugar).
func flop(strength := FLOP_WIGGLE) -> void:
	_wiggle = maxf(_wiggle, strength * liveliness())
	_set_wiggle_param()


func _animate_wiggle(delta: float) -> void:
	var lively := liveliness()
	var target := HELD_WIGGLE * lively if is_held else 0.0
	if not is_held and lively > 0.0:
		_flop_timer -= delta
		if _flop_timer <= 0.0:
			_flop_timer = randf_range(FLOP_EVERY.x, FLOP_EVERY.y)
			flop()
	if is_equal_approx(_wiggle, target):
		return
	_wiggle = move_toward(_wiggle, target, WIGGLE_CALM * delta)
	_set_wiggle_param()


func _set_wiggle_param() -> void:
	_body_material.set_shader_parameter("wiggle", _wiggle)


## Fase 18 (P-11): marca dorada del pescado que sirve para el pedido de quien está primero (la pone la calle).
var highlighted := false


func set_highlight(on: bool) -> void:
	if on == highlighted:
		return
	highlighted = on
	_body_material.set_shader_parameter("highlight", 1.0 if on else 0.0)
	if on:
		_body_material.set_shader_parameter("highlight_color", Palette.color("dorado_moneda"))
		_body_material.set_shader_parameter("highlight_pulse", 0.0 if UIStyle.reduce_motion() else 1.0)


func on_grabbed() -> void:
	super()
	# Ya en la mano no lleva la marca del pedido (la calle la vuelve a poner si lo deja en la carretilla).
	set_highlight(false)
	# Estirón al levantarlo, desde el centro (va en el aire).
	_bounce.pivot = Vector3.ZERO
	_bounce.kick(GRAB_STRETCH)
	flop()
	_stop_watching_fall()


func on_released() -> void:
	super()
	# Al soltarlo o lanzarlo se mira la caída para aplastarlo al tocar el piso.
	_falling_speed = 0.0
	_watch_time = 0.0
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	_watch_time += delta
	if is_held or freeze or _watch_time > 4.0 or (sleeping and _watch_time > 0.2):
		_stop_watching_fall()
		return
	var vy := linear_velocity.y
	# Venía cayendo y frenó de golpe: tocó algo. El aplastón crece con la velocidad del golpe.
	if _falling_speed > 1.0 and vy > -_falling_speed * 0.4:
		land(_falling_speed)
	_falling_speed = maxf(-vy, 0.0)


## Aplastón al caer sobre algo a `speed` metros por segundo (también lo usan las pruebas).
func land(speed: float) -> void:
	_bounce.pivot = _rest_point()
	_bounce.squash(-minf(speed * LAND_SQUASH_PER_MS, LAND_SQUASH_MAX))
	flop(minf(0.4 + speed * 0.1, FLOP_WIGGLE))


func _stop_watching_fall() -> void:
	_falling_speed = 0.0
	set_physics_process(false)


## Punto donde el pescado toca la superficie (en su propio espacio): ahí no se mueve al aplastarse.
func _rest_point() -> Vector3:
	var rest := rest_height if rest_height >= 0.0 else species.length_m * 0.2
	return Vector3(0, -rest, 0) + rest_offset


func _is_cut() -> bool:
	return has_step(FishOrder.Step.FILLET) or has_step(FishOrder.Step.STEAKS)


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


## Fase 19 (aspecto 3): un golpecito al dibujo con cada golpe de trabajo en la tabla (escamar, cortar, empacar), para
## que el pescado responda también en tercera persona (antes, mientras se trabajaba, solo se movían las manos en
## primera persona). Respeta "menos movimiento" (lo hace el resorte).
func work_tap() -> void:
	if _bounce and is_inside_tree():
		_bounce.squash(-0.07)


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
	var m := _body_material
	m.set_shader_parameter("body_length", length)
	# Piel mojada que brilla (docs/ESTILO.md, paso 2; Fase 17 en caricatura). Con escamas, una gota de luz
	# más pequeña y un poco de metal; ya escamado queda liso, con una gota más grande. Con más metal
	# reflejaba el cielo y los pescados plateados parecían de cromo, todos iguales (revisión del Paso 2).
	m.set_shader_parameter("roughness", 0.22 if scaled else 0.32)
	m.set_shader_parameter("metallic", 0.05 if scaled else 0.1)
	m.set_shader_parameter("specular", 0.5)
	m.set_shader_parameter("gloss", 0.5)
	m.set_shader_parameter("gloss_size", 0.55 if scaled else 0.4)
	m.set_shader_parameter("rim", 0.35)
	_bounce.settle()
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
			# La carne cortada no brilla como metal: es mate y algo húmeda (brilla menos que la piel).
			m.set_shader_parameter("metallic", 0.0)
			m.set_shader_parameter("roughness", 0.42)
			m.set_shader_parameter("rim", 0.2)
			m.set_shader_parameter("gloss", 0.25)
		# Los pescados son pequeños: no proyectan sombra (ahorra una llamada por corte de sombra).
		var mi := mb.commit_to(_visual_root, "FishMesh", _body_material)
		# Cortado o empacado no colea.
		_wiggle = 0.0
		_set_wiggle_param()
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
	# Al ponerlo en su lugar (carretilla, vitrina, tabla): un aplastoncito y un coletazo (Fase 17). No al
	# agarrarlo (la carretilla lo suelta mientras ya va en la mano: ahí manda el estirón).
	if is_inside_tree() and _bounce != null and not is_held:
		_bounce.pivot = _rest_point()
		_bounce.squash(-PLACE_SQUASH)
		flop(0.6)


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
	_body_material.set_shader_parameter("tint", Color.WHITE.lerp(SPOILED_TINT, spoil * 0.85))
