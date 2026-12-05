class_name Customer
extends AnimatableBody3D
## Cliente (modelo provisional). Camina por la acera; si le interesa, hace la fila,
## pide, espera, puede regatear y paga o se va. Su tipo (data/customers/*.tres)
## cambia la paciencia, lo que paga, lo que pide y cómo se ve.

signal left_street(customer: Customer)

enum State { WALKING, TO_QUEUE, WAITING, HAGGLING, LEAVING }

var state: State = State.WALKING
var ctype: CustomerType
var order: FishOrder = null
## Cuántos pescados pide y cuántos ha recibido.
var quantity := 1
var delivered := 0
## Un empleado (ayudante) ya está preparando su pedido.
var staff_claimed := false
var wants_to_buy := false
## El primer cliente del día 1 (Fase 12, Paso 2): compra seguro algo que hay, entero.
var first_buyer := false
## Lo máximo que paga por kilo (lo decide al ver la pizarra).
var max_price_per_kg := 0.0
var patience := 70.0
var max_patience := 70.0
var speed := 1.4
## Dirección en X al caminar (+1 o -1).
var walk_direction := 1.0
## Punto en X donde decide si compra.
var decision_x := 0.0
var queue_target := Vector3.ZERO
var street_half_length := 40.0
var spawner: CustomerSpawner

## Regateo: el pescado que tiene en la mano, lo que ofrece y el precio completo.
var pending_fish: FishItem = null
var pending_tip := 0.0
var haggle_offer := 0.0
var haggle_full := 0.0

var _decided := false
var _label: Label3D
var _say_key := ""
## Carril propio por la acera (z al aparecer). Junto a la fila se corre hacia las fachadas para no atravesar
## a quien espera (G4) y después vuelve a su carril.
var lane_z := NAN
## Paso al frente de quien espera en la fila mientras alguien pasa por detrás (G4; solo el dibujo).
var _step_forward := 0.0
var _model: Node3D
## Rapidez del paso al costado y del paso al frente (m/s).
const SIDE_STEP_SPEED := 1.2


func _ready() -> void:
	sync_to_physics = false
	collision_layer = 8
	collision_mask = 0
	if ctype:
		var model: PackedScene = ctype.model_scenes.pick_random() if not ctype.model_scenes.is_empty() else null
		_label = NpcVisuals.build(self, ctype.color, ctype.hat, ctype.hat_color, model, ctype.id)
	else:
		_label = NpcVisuals.build(self, Color(0.6, 0.6, 0.6), CustomerType.Hat.NONE, Color.WHITE)
	_model = get_node_or_null("Model") as Node3D


func _physics_process(delta: float) -> void:
	match state:
		State.WALKING:
			position.x += walk_direction * speed * delta
			_keep_lane(delta)
			if not _decided and signf(position.x - decision_x) == walk_direction:
				_decided = true
				if spawner:
					spawner.on_customer_decide(self)
			_check_end_of_street()
		State.TO_QUEUE, State.WAITING, State.HAGGLING:
			var target := queue_target
			# Camino a su puesto: si hay gente de la fila en medio, pasa por detrás de ella (G4).
			if state == State.TO_QUEUE and spawner and absf(position.x - queue_target.x) > 0.4 \
					and spawner.queue_member_near(self, position.x):
				target.z = spawner.pass_lane_z()
			position = position.move_toward(target, speed * delta)
			if state == State.TO_QUEUE and position.distance_to(queue_target) < 0.05:
				state = State.WAITING
			# La paciencia empieza a bajar desde que hace la fila (no mientras espera que el
			# jugador responda a su regateo: ya recibió el pescado).
			if state != State.HAGGLING:
				patience -= delta
			if patience <= 0.0 and spawner:
				spawner.on_customer_gave_up(self)
		State.LEAVING:
			position.x += walk_direction * speed * delta
			_keep_lane(delta)
			_check_end_of_street()
	_step_aside(delta)
	_update_label()


## Camina por su carril, salvo junto a la fila: ahí pasa por detrás de quien espera (G4).
func _keep_lane(delta: float) -> void:
	if spawner == null:
		return
	if is_nan(lane_z):
		lane_z = position.z
	var target := spawner.pass_lane_z() if spawner.queue_member_near(self, position.x) else lane_z
	position.z = move_toward(position.z, target, SIDE_STEP_SPEED * delta)


## Quien espera en la fila da un paso corto al frente mientras alguien pasa por detrás (solo se mueve el
## dibujo: la cápsula y el punto donde se le entrega el pescado no cambian).
func _step_aside(delta: float) -> void:
	if _model == null or spawner == null:
		return
	var want := 0.0
	if state == State.WAITING and spawner.passer_near(self):
		want = spawner.step_forward()
	if want == 0.0 and _step_forward == 0.0:
		return
	_step_forward = move_toward(_step_forward, want, SIDE_STEP_SPEED * 0.5 * delta)
	# Hacia la carretilla en el mundo (quien espera mira la carretilla en diagonal: no sirve su "adelante").
	_model.position = global_transform.basis.inverse() * (spawner.toward_cart() * _step_forward)


func _check_end_of_street() -> void:
	if absf(position.x) > street_half_length:
		left_street.emit(self)
		queue_free()


func join_queue(p_order: FishOrder, p_quantity: int, p_patience: float) -> void:
	order = p_order
	quantity = maxi(p_quantity, 1)
	delivered = 0
	max_patience = p_patience
	patience = p_patience
	state = State.TO_QUEUE


func remaining() -> int:
	return quantity - delivered


## Se va de la calle diciendo algo (clave de traducción, puede ser "").
func leave(say_key := "") -> void:
	state = State.LEAVING
	_say_key = say_key


## Dice algo sin irse de la fila ni dejar de caminar.
func say(say_key: String) -> void:
	_say_key = say_key


## Hacia dónde mira cuando está quieto (la carretilla o la caja mientras espera), o null.
func get_look_target() -> Variant:
	if is_waiting() and spawner and spawner.cart:
		return spawner.cart.global_position
	return null


func is_waiting() -> bool:
	return state == State.TO_QUEUE or state == State.WAITING


## Lo que dice al irse después de comprar (contento, normal o de mala gana) y sin comprar.
const BOUGHT_HAPPY: Array[String] = ["CUSTOMER_HAPPY", "CUSTOMER_NAPA_HAPPY"]
const BOUGHT_GRUMBLE: Array[String] = ["CUSTOMER_GRUMBLE"]
const LEFT_ANGRY: Array[String] = ["CUSTOMER_GAVE_UP", "CUSTOMER_TOO_EXPENSIVE", "CUSTOMER_BAD_FISH", "CUSTOMER_HAGGLE_NO"]


## Ánimo para las animaciones (solo dibujo, Paso 6): "impatient" con poca paciencia, "haggle"
## mientras regatea, y al irse "happy", "paid" o "grumble" (compró) o "angry" (no compró). Fase 27: "sad" si
## pasa de largo porque no hay lo que busca (sigue su camino decepcionado).
func get_mood() -> StringName:
	if _say_key == "CUSTOMER_NOTHING" and state in [State.WALKING, State.LEAVING]:
		return &"sad"
	match state:
		State.TO_QUEUE, State.WAITING:
			if max_patience > 0.0 and patience / max_patience < 0.35:
				return &"impatient"
		State.HAGGLING:
			return &"haggle"
		State.LEAVING:
			if _say_key in BOUGHT_HAPPY:
				return &"happy"
			if _say_key == "CUSTOMER_OK":
				return &"paid"
			if _say_key in BOUGHT_GRUMBLE:
				return &"grumble"
			if _say_key in LEFT_ANGRY:
				return &"angry"
	return &""


func start_haggle(fish: FishItem, full_price: float, offer: float, tip: float) -> void:
	pending_fish = fish
	pending_tip = tip
	haggle_full = full_price
	haggle_offer = offer
	NpcVisuals.hold_item(self, fish)
	state = State.HAGGLING


## Devuelve el pescado que tenía en la mano (lo deja en el suelo).
func give_back_pending_fish() -> void:
	if pending_fish and is_instance_valid(pending_fish):
		NpcVisuals.drop_item(self, pending_fish)
	pending_fish = null


func get_order_text() -> String:
	if order == null:
		return ""
	var text := order.get_text(self)
	return "%d × %s" % [remaining(), text] if quantity > 1 else text


func get_type_name() -> String:
	return tr(ctype.name_key) if ctype else ""


# --- Interacción con el jugador -----------------------------------------

func get_interaction_text() -> String:
	if state == State.HAGGLING:
		var napa_price := GameState.format_money(haggle_full * (1.0 - GameState.balance.napa_discount))
		var napa := tr("HAGGLE_NAPA") % napa_price if spawner and spawner.can_offer_napa() else tr("HAGGLE_NO_LEMONS")
		return Settings.key_text(tr("HAGGLE_PROMPT")) % [GameState.format_money(haggle_offer), GameState.format_money(haggle_full)] \
			+ "\n" + napa
	if is_waiting() and order:
		return "%s: %s" % [get_type_name(), tr("CUSTOMER_WANTS") % get_order_text()]
	return ""


## E: aceptar el descuento cuando está regateando.
func interact(_player: Node) -> void:
	if state == State.HAGGLING and spawner:
		spawner.resolve_haggle(self, true)


## R: dar ñapa (limones) con un descuento pequeño.
func offer_extra_interact(_player: Node) -> void:
	if state == State.HAGGLING and spawner:
		spawner.resolve_haggle_with_napa(self)


## Clic derecho: no aceptar el descuento.
func secondary_interact(_player: Node) -> void:
	if state == State.HAGGLING and spawner:
		spawner.resolve_haggle(self, false)


func _quality_ok(fish: FishItem) -> bool:
	var q := int(fish.get_quality())
	# El pescado dañado se "acepta" para que el cliente se queje y se vaya.
	return q == Economy.Quality.BAD or ctype == null or q <= ctype.min_quality


func can_receive(item: PickableItem) -> bool:
	if not is_waiting() or not item is FishItem:
		return false
	var fish := item as FishItem
	return fish.is_ready_for(order) and _quality_ok(fish)


func get_receive_text(item: PickableItem) -> String:
	if not is_waiting() or not item is FishItem:
		return ""
	var fish := item as FishItem
	if fish.is_ready_for(order):
		return tr("PROMPT_GIVE_ORDER") if _quality_ok(fish) else tr("CUSTOMER_WANTS_FRESHER")
	if fish.species.id != order.species_id or not fish.is_compatible_with(order):
		return tr("CUSTOMER_WRONG_ORDER") % get_order_text()
	return tr("CUSTOMER_NOT_READY") % tr(FishOrder.STEP_KEYS[fish.next_step_for(order)])


## Devuelve true si el cliente se quedó con el pescado.
func receive(item: PickableItem) -> bool:
	if spawner == null or not can_receive(item):
		return false
	return spawner.serve(self, item as FishItem)


## Espacio entre la barra de paciencia y el texto del globo (metros).
const PATIENCE_GAP := 0.045
var _patience_bar: PatienceBar


func _show_patience(show: bool, base: float) -> void:
	if not show:
		if _patience_bar:
			_patience_bar.visible = false
		return
	if _patience_bar == null:
		_patience_bar = PatienceBar.new()
		_patience_bar.name = "PatienceBar"
		add_child(_patience_bar)
	_patience_bar.visible = true
	_patience_bar.position = Vector3(0, base + 0.008, 0)
	_patience_bar.set_value(patience / max_patience if max_patience > 0.0 else 1.0)


func _update_label() -> void:
	# En la fila de la tienda (gente muy junta) el globo de los puestos impares empieza encima del
	# globo del vecino de adelante; en la calle la fila va a 1,5 m y el globo, de 3 líneas cortas,
	# no alcanza al del vecino.
	var place := spawner.queue.find(self) if spawner is ShopManager else -1
	var base := float(get_meta(NpcVisuals.META_BUBBLE_Y, NpcVisuals.BUBBLE_Y))
	if place % 2 == 1:
		var front: Customer = spawner.queue[place - 1]
		var front_lines := front._label.text.count("\n") + 1 if front._label and front._label.text != "" else 0
		if front_lines > 0:
			base = maxf(base, float(front.get_meta(NpcVisuals.META_BUBBLE_Y, NpcVisuals.BUBBLE_Y))
				+ front_lines * NpcVisuals.BUBBLE_LINE + 0.05 + PATIENCE_GAP)
	# La barra de paciencia va justo debajo del texto (G5); el texto empieza encima de ella.
	var waiting := is_waiting() and order != null and state != State.HAGGLING
	_show_patience(waiting, base)
	_label.position.y = base + (PATIENCE_GAP if waiting else 0.0)
	if state == State.HAGGLING:
		_label.text = tr("HAGGLE_BUBBLE") % GameState.format_money(haggle_offer)
		_label.modulate = Color(1, 0.85, 0.4)
	elif waiting:
		# Globo corto (G5): el pedido y, solo el primero de la fila, el tipo de cliente; la paciencia es la
		# barra de color de abajo. Así los globos de la fila no se montan unos sobre otros.
		var first := spawner == null or spawner.queue.is_empty() or spawner.queue[0] == self
		_label.text = get_order_text() + ("\n" + get_type_name() if first else "")
		_label.modulate = Color(1, 0.97, 0.88)
	elif _say_key != "":
		_label.text = tr(_say_key)
		_label.modulate = Color(1, 0.95, 0.7)
	else:
		_label.text = ""
