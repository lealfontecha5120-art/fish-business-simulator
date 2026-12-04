class_name CuttingBoard
extends StaticBody3D
## Tabla de cortar: aquí se prepara el pescado para el cliente que está de primero.
## Se pone el pescado (E), se mantiene clic para cada paso y se toma listo (E).
## Si no hay clientes, se puede adelantar trabajo: escamar y eviscerar.

const STEP_COLORS := {
	FishOrder.Step.SCALE: Color(0.85, 0.9, 0.95),
	FishOrder.Step.GUT: Color(0.7, 0.15, 0.15),
	FishOrder.Step.STEAKS: Color(0.95, 0.75, 0.7),
	FishOrder.Step.FILLET: Color(0.95, 0.8, 0.75),
	FishOrder.Step.PACK: Color(1, 1, 1),
}

## Se terminó un paso de preparación (escamar, eviscerar...).
signal step_done(step: int)

## Sonido de cada paso mientras se trabaja.
const STEP_SOUNDS := {
	FishOrder.Step.SCALE: "scale", FishOrder.Step.GUT: "gut", FishOrder.Step.STEAKS: "chop",
	FishOrder.Step.FILLET: "chop", FishOrder.Step.PACK: "pack",
}
## Volumen de cada sonido de trabajo en el juego (Fase 12, Paso 4, revisión 1): parejos entre sí
## (empacar y escamar son ruidos agudos y suaves: van un poco más arriba).
const STEP_VOLUME := {
	FishOrder.Step.SCALE: -4.5, FishOrder.Step.GUT: -6.0, FishOrder.Step.STEAKS: -6.0,
	FishOrder.Step.FILLET: -6.0, FishOrder.Step.PACK: -2.5,
}

var _sound_timer := 0.0
## Si se trabajó en el cuadro anterior (para saber cuándo empieza a trabajar de nuevo).
var _was_working := false
## Paso al que corresponde `progress` (si el pedido cambia a medio paso, se reinicia).
var _progress_step := -1

@onready var label: Label3D = $Label
@onready var particles: CPUParticles3D = $Particles

## Tabla de cortar con más forma (G5): la misma medida de siempre (0,7 × 0,04 × 0,8 m) y el mismo choque.
static var _board_mesh: ArrayMesh

var fish: FishItem = null
## Avance del paso actual, de 0 a 1.
var progress := 0.0
## Multiplicador de velocidad (en la Fase 4 lo mejoran las herramientas).
var speed_multiplier := 1.0

var _worked_this_frame := false
## Paso 6: al escamar saltan escamas que giran y brillan; en los demás pasos, la pieza de siempre.
static var _scale_mesh: QuadMesh
var _default_particle_mesh: Mesh


func _ready() -> void:
	# Bajo y al borde de enfrente (G5): de pie en la tabla, el letrero queda debajo de las caras de los
	# clientes y no las tapa (antes iba 60 cm arriba, justo delante de la fila).
	label.position = LABEL_POSITION
	var mesh_node := get_node_or_null("Mesh") as MeshInstance3D
	if mesh_node:
		mesh_node.mesh = board_mesh()


const LABEL_POSITION := Vector3(0, 0.2, 0.36)


## Tabla de polietileno blanca como las de las pesquerías: canto un poco más oscuro, la canaleta del jugo
## alrededor y rayitas de cuchillo en el centro. Centrada en el origen (de -0,02 a 0,02 en Y).
static func board_mesh() -> ArrayMesh:
	if _board_mesh == null:
		var mb := MeshBuilder.new()
		var white := Color(0.9569, 0.9373, 0.902)
		mb.add_box(Vector3(0.7, 0.032, 0.8), Vector3(0, -0.004, 0), white.darkened(0.06))
		mb.add_box(Vector3(0.68, 0.008, 0.78), Vector3(0, 0.016, 0), white)
		# Canaleta: un rectángulo un poco más oscuro, a 3 cm del borde.
		var groove := white.darkened(0.14)
		for side in [-1.0, 1.0]:
			mb.add_box(Vector3(0.62, 0.002, 0.012), Vector3(0, 0.0205, side * 0.355), groove)
			mb.add_box(Vector3(0.012, 0.002, 0.72), Vector3(side * 0.305, 0.0205, 0), groove)
		# Rayitas de cuchillo (siempre las mismas).
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		for i in 9:
			mb.add_box(Vector3(rng.randf_range(0.06, 0.16), 0.001, 0.003), Vector3(rng.randf_range(-0.2, 0.2), 0.0204,
				rng.randf_range(-0.25, 0.25)), white.darkened(0.09), Vector3(0, rng.randf_range(-1.0, 1.0), 0))
		_board_mesh = mb.commit()
	return _board_mesh


## Crea una tabla de cortar con su modelo, etiqueta y partículas (para la pescadería propia).
static func create_standalone() -> CuttingBoard:
	var b := CuttingBoard.new()
	b.name = "CuttingBoard"
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.72, 0.12, 0.85)
	shape.shape = box
	shape.position.y = 0.06
	b.add_child(shape)
	var mesh := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(0.7, 0.04, 0.8)
	board_mesh.material = ArtMaterials.colored(Color(0.9569, 0.9373, 0.902))
	mesh.mesh = board_mesh
	mesh.position.y = 0.02
	b.add_child(mesh)
	var label := Label3D.new()
	label.name = "Label"
	label.position = LABEL_POSITION
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	ArtText.apply(label, ArtText.Size.NEAR)
	b.add_child(label)
	label.add_to_group(NpcVisuals.BUBBLE_GROUP)  # se oculta en el modo foto
	var particles := CPUParticles3D.new()
	particles.name = "Particles"
	particles.position.y = 0.15
	particles.emitting = false
	particles.amount = 24
	particles.lifetime = 0.5
	var p_mesh := BoxMesh.new()
	p_mesh.size = Vector3(0.02, 0.02, 0.005)
	var p_mat := StandardMaterial3D.new()
	p_mat.vertex_color_use_as_albedo = true
	p_mat.vertex_color_is_srgb = true
	p_mesh.material = p_mat
	particles.mesh = p_mesh
	particles.direction = Vector3.UP
	particles.spread = 70.0
	particles.initial_velocity_min = 1.0
	particles.initial_velocity_max = 2.2
	b.add_child(particles)
	return b


func _process(_delta: float) -> void:
	particles.emitting = _worked_this_frame or _was_working
	_update_label()


## Fase 19 (jurado de sensación): el trabajo llega en los pasos de física (60 por segundo), así que "venía trabajando"
## se cuenta por paso de física. Antes se contaba por cuadro dibujado: a más de 60 FPS quedaban cuadros sin trabajo en
## medio, cada paso parecía un clic nuevo y el golpe sonaba en cada uno.
func _physics_process(_delta: float) -> void:
	_was_working = _worked_this_frame
	_worked_this_frame = false


## Escamas brillantes al escamar (cuadritos de metal que giran y destellan al caer); el resto de
## los pasos usa la pieza de siempre.
func _particle_look(step: int) -> void:
	if _default_particle_mesh == null:
		_default_particle_mesh = particles.mesh
	if _scale_mesh == null:
		_scale_mesh = QuadMesh.new()
		_scale_mesh.size = Vector2(0.02, 0.016)
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		# Plateadas y con un poco de luz propia: brillan sobre la tabla (muy metálicas salían grises).
		m.metallic = 0.3
		m.roughness = 0.3
		m.emission_enabled = true
		m.emission = Color(0.55, 0.6, 0.68)
		m.emission_energy_multiplier = 0.35
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_scale_mesh.material = m
	var scaling := step == FishOrder.Step.SCALE
	var mesh: Mesh = _scale_mesh if scaling else _default_particle_mesh
	if particles.mesh != mesh:
		particles.mesh = mesh
		particles.particle_flag_rotate_y = scaling
		particles.angular_velocity_min = -900.0 if scaling else 0.0
		particles.angular_velocity_max = 900.0 if scaling else 0.0


func get_front_order() -> FishOrder:
	var spawner := get_tree().get_first_node_in_group(CustomerSpawner.GROUP) as CustomerSpawner
	return spawner.get_front_order() if spawner else null


## Pedidos que se pueden preparar ahora: los de la fila (primero el de la caja, sin los que
## atiende el ayudante) y los domicilios pendientes.
func get_open_orders() -> Array[FishOrder]:
	var result: Array[FishOrder] = []
	var spawner := get_tree().get_first_node_in_group(CustomerSpawner.GROUP) as CustomerSpawner
	if spawner:
		for c in spawner.queue:
			if c.order and c.is_waiting() and not c.staff_claimed:
				result.append(c.order)
	var desk := get_tree().get_first_node_in_group(DeliveryDesk.GROUP) as DeliveryDesk
	if desk:
		for o in desk.orders:
			result.append(FishOrder.new(o.species, o.prep as FishOrder.Prep))
	return result


## El primer pedido abierto que sirve para el pescado de la tabla, o null.
func _matching_order() -> FishOrder:
	if fish == null:
		return null
	for order in get_open_orders():
		if order.species_id == fish.species.id and fish.is_compatible_with(order):
			return order
	return null


## Pedido con el que se está trabajando: el primer pedido abierto de esa especie, o
## "limpio sin empacar" para adelantar trabajo cuando ningún pedido lo pide.
func get_active_order() -> FishOrder:
	var order := _matching_order()
	if order:
		return order
	if fish and not fish.is_packed():
		return FishOrder.new(fish.species.id, FishOrder.Prep.CLEAN)
	return null


func get_current_step() -> int:
	if fish == null:
		return -1
	var real := _matching_order()
	var order := real if real else get_active_order()
	if order == null or not fish.is_compatible_with(order):
		return -1
	var step := fish.next_step_for(order)
	# Sin un pedido de esa especie no se empaca: solo se adelanta la limpieza.
	if step == FishOrder.Step.PACK and real == null:
		return -1
	return step


## Qué tan rápido se hace un paso comparado con las herramientas básicas (y el cansancio).
func speed_factor(step: int) -> float:
	var effect := "cut_speed"
	if step == FishOrder.Step.SCALE:
		effect = "scale_speed"
	elif step == FishOrder.Step.PACK:
		effect = "pack_speed"
	return clampf(GameState.tool_effect(effect) * speed_multiplier * GameState.work_speed_multiplier(), 0.6, 3.0)


## Respuesta al terminar un paso (Fase 12, Paso 3): un sonido que sube con cada paso (y otro al quedar
## listo), un saltito del pescado y chispitas del color del paso; al empacar se ve cuánto pesa.
func _on_step_finished(step: int) -> void:
	var order := get_front_order()
	var ready := fish.is_packed() or (order != null and fish.is_ready_for(order))
	# "step": un tono con nota (revisión 3 del Paso 4: el clic de los botones casi no tiene tono y no se oía subir).
	Audio.play("done" if ready else "step", -6.0, 0.02, 0.05, 1.0 + 0.1 * fish.steps.size())
	fish.pop()
	var burst := AmbientFx.sparkle(STEP_COLORS.get(step, Color.WHITE))
	AmbientFx.start_at(self, burst, to_global(Vector3(0, 0.12, 0)))
	if step == FishOrder.Step.PACK:
		# Justo encima del pescado: desde donde se trabaja se ve subir (más arriba se salía del cuadro).
		# Sube poco: en pantallas chicas (Steam Deck) subiendo más quedaba detrás de la tarjeta del objetivo.
		MoneyPopup.spawn(self, global_position + Vector3(0, 0.15, 0), tr("BOARD_WEIGHED") % fish.weight_kg, Color(1, 1, 1), 0.4)


func needs_work() -> bool:
	return get_current_step() != -1


func step_duration(step: int) -> float:
	var b := GameState.balance
	match step:
		FishOrder.Step.SCALE:
			return b.time_scale / GameState.tool_effect("scale_speed")
		FishOrder.Step.GUT:
			return b.time_gut / GameState.tool_effect("cut_speed")
		FishOrder.Step.STEAKS:
			return b.time_steaks / GameState.tool_effect("cut_speed")
		FishOrder.Step.FILLET:
			return b.time_fillet / GameState.tool_effect("cut_speed")
		FishOrder.Step.PACK:
			return b.time_pack / GameState.tool_effect("pack_speed")
	return 1.0


## Se llama cada cuadro mientras el jugador mantiene clic sobre la tabla.
func work(delta: float) -> void:
	var step := get_current_step()
	if step == -1:
		return
	if step != _progress_step:
		# Jurado de sensación (rondas 2 y 3): si cambia la herramienta, la mano arranca en el golpe y el sonido también;
		# con la misma herramienta (de eviscerar a filetear, los dos con cuchillo) la mano sigue y el sonido también.
		if _progress_step == -1 or FpHands.tool_for_step(step) != FpHands.tool_for_step(_progress_step):
			_sound_timer = 0.0
		progress = 0.0
		_progress_step = step
	# Fase 19 (aspecto 3): al empezar a trabajar (no venía trabajando el cuadro anterior) el golpe suena de una vez;
	# antes el contador seguía del rato anterior y el primer sonido podía tardar hasta 0,35 s.
	if not _was_working and not _worked_this_frame:
		_sound_timer = 0.0
	_worked_this_frame = true
	particles.color = STEP_COLORS.get(step, Color.WHITE)
	_particle_look(step)
	_sound_timer -= delta
	if _sound_timer <= 0.0:
		# Con mejores herramientas el golpe suena más seguido (la mejora se oye, Fase 12, Paso 3).
		# Al ritmo de la mano de esa herramienta (escamar 3 golpes por segundo, la macheta 1,6, el cuchillo 1,2). Se
		# suma el intervalo (no se reemplaza) para que el sonido no se vaya corriendo frente a la mano.
		_sound_timer = maxf(_sound_timer + 1.0 / (FpHands.strokes_per_second(FpHands.tool_for_step(step)) * speed_factor(step)), 0.0)
		Audio.play(STEP_SOUNDS.get(step, "chop"), STEP_VOLUME.get(step, -6.0))
		fish.work_tap()
	progress += delta * speed_multiplier * GameState.work_speed_multiplier() / step_duration(step)
	if progress >= 1.0:
		progress = 0.0
		fish.add_step(step)
		GameState.mark_tutorial("prepared")
		_on_step_finished(step)
		step_done.emit(step)


# --- Poner y quitar pescado -------------------------------------------

func can_receive(item: PickableItem) -> bool:
	return item is FishItem and fish == null and not (item as FishItem).is_packed()


func get_receive_text(item: PickableItem) -> String:
	if not item is FishItem:
		return ""
	if fish != null:
		return tr("BOARD_OCCUPIED")
	if (item as FishItem).is_packed():
		return tr("BOARD_ALREADY_PACKED")
	var species_id := (item as FishItem).species.id
	if get_open_orders().any(func(o: FishOrder) -> bool: return o.species_id == species_id):
		return tr("PROMPT_PUT_ON_BOARD")
	var order := get_front_order()
	if order and order.species_id != species_id:
		return tr("BOARD_PUT_WRONG_SPECIES") % tr(GameState.get_species(order.species_id).name_key)
	return tr("PROMPT_PUT_ON_BOARD")


func receive(item: PickableItem) -> bool:
	if not can_receive(item):
		return false
	fish = item as FishItem
	progress = 0.0
	fish.is_held = false
	fish.gravity_scale = 1.0
	fish.freeze = true
	fish.reparent(self)
	fish.position = Vector3(0, 0.05 + fish.species.length_m * 0.2, 0)
	fish.rotation = Vector3(0, PI * 0.5, 0)
	# El dibujo va atravesado frente al jugador (de punta casi no se veía, Paso 2): solo se gira el
	# dibujo, no el pescado.
	fish.set_rest_height(-1.0, -PI * 0.5)
	# Mientras está en la tabla el rayo debe tocar la tabla, no el pescado.
	fish.collision_layer = 0
	return true


## E (tocar): tomar el pescado cuando no falta trabajo.
func interact(player: Node) -> void:
	if fish and not needs_work():
		_give_fish_to(player)


## Clic derecho: retirar el pescado en cualquier momento.
func secondary_interact(player: Node) -> void:
	if fish:
		_give_fish_to(player)


func _give_fish_to(player: Node) -> void:
	player.interactor.grab(take_fish())


## Quita el pescado de la tabla y lo devuelve (sin dárselo a nadie).
func take_fish() -> FishItem:
	var taken := fish
	if taken == null:
		return null
	fish = null
	progress = 0.0
	taken.collision_layer = 4
	taken.set_rest_height(-1.0)
	taken.reparent(get_tree().current_scene if get_tree().current_scene else get_parent())
	return taken


func get_interaction_text() -> String:
	if fish == null:
		var order := get_front_order()
		if order:
			return tr("BOARD_EMPTY_ORDER") % order.get_text(self)
		return tr("BOARD_EMPTY")
	var step := get_current_step()
	if step != -1:
		return tr("BOARD_HOLD_TO_WORK") % [tr(FishOrder.STEP_KEYS[step]), int(progress * 100)]
	var order := get_front_order()
	if _matching_order() == null and order and not fish.is_compatible_with(order):
		return tr("BOARD_INCOMPATIBLE")
	return tr("BOARD_TAKE")


func _update_label() -> void:
	if label == null:
		return
	var matching := _matching_order()
	var order := matching if matching else get_front_order()
	var lines: PackedStringArray = []
	lines.append(tr("BOARD_ORDER") % (order.get_text(self) if order else tr("BOARD_NO_ORDER")))
	if fish:
		var step := get_current_step()
		if step != -1:
			lines.append("%s %d%%" % [tr(FishOrder.STEP_KEYS[step]), int(progress * 100)])
		elif order and fish.is_ready_for(order):
			lines.append(tr("BOARD_READY"))
	label.text = "\n".join(lines)
