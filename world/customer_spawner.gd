class_name CustomerSpawner
extends Node3D
## Hace aparecer personas en la calle según la zona, la hora, el día, el clima y la
## reputación (GDD 7.2); maneja la fila de la carretilla, el regateo y cobra las ventas.

const GROUP := "customer_spawner"

@export var cart: FishCart
@export var street_half_length := 40.0
## Z de la acera por donde caminan y donde hacen la fila.
@export var sidewalk_z := 6.4
## Distancia antes de la carretilla donde deciden si compran.
@export var decision_distance := 4.0
@export var queue_spacing := 1.5
## Si es false no llegan clientes solos (lo usan las pruebas automáticas).
@export var auto_spawn := true
## Altura del piso por donde caminan (acera = 0.15, plaza = 0).
@export var walk_y := 0.15

var customers: Array[Customer] = []
var queue: Array[Customer] = []
## El día 1, antes de la primera venta, ya salió el cliente que compra seguro.
var _first_buyer_sent := false
## Fase 18 (segunda vuelta, P-09): nunca más de IDLE_SECONDS (a velocidad normal) con la fila vacía mientras hay pescado
## en la carretilla y es de día: entonces se acerca un comprador. A poca reputación y a última hora pasaban más de dos
## minutos sin nadie y el jugador solo esperaba (los perfiles de la novata y el impaciente).
const IDLE_SECONDS := 60.0
var _idle_time := 0.0


func _ready() -> void:
	add_to_group(GROUP)
	GameState.day_ended.connect(_on_day_ended)


func _on_day_ended(_summary: Dictionary) -> void:
	send_everyone_home()


func _process(delta: float) -> void:
	if not GameState.day_running or not auto_spawn:
		return
	_send_first_buyer()
	# Llegadas al azar con la tasa del momento (proceso de Poisson).
	if randf() < GameState.passersby_per_second() * delta:
		spawn_passerby()
	_avoid_dead_air(delta)


func _avoid_dead_air(delta: float) -> void:
	if not queue.is_empty() or cart == null or GameState.hour_flow_multiplier() <= 0.0 \
			or not cart.get_fish().any(func(f: FishItem) -> bool: return f.get_quality() != Economy.Quality.BAD):
		_idle_time = 0.0
		return
	_idle_time += delta
	if _idle_time >= IDLE_SECONDS:
		_idle_time = 0.0
		# Como el primer comprador del día 1: pide algo que hay, entero, y el precio de siempre le parece bien (revisión
		# del jurado: un comprador cualquiera a veces no encontraba lo suyo y se iba sin comprar).
		var c := spawn_passerby(true, "habitual")
		c.first_buyer = true


func _cart_x() -> float:
	return cart.global_position.x if cart else 0.0


## Día 1, antes de la primera venta: apenas hay pescado en la carretilla sale un cliente que sí compra
## (pide algo que hay, entero, y no le parece caro el precio de siempre), para que la primera venta
## llegue pronto. Fase 12, Paso 2 (D-181).
func _send_first_buyer() -> void:
	if _first_buyer_sent or GameState.day != 1 or bool(GameState.tutorial.get("sold", true)) or cart == null \
			or cart.get_fish().is_empty():
		return
	_first_buyer_sent = true
	var c := spawn_passerby(true, "habitual")
	c.first_buyer = true


## Crea una persona que camina por la acera. `type_id` fuerza un tipo de cliente.
func spawn_passerby(force_buyer := false, type_id := "", direction := 0.0) -> Customer:
	var c := Customer.new()
	c.spawner = self
	c.ctype = GameState.get_customer_type(type_id) if type_id != "" else pick_customer_type()
	c.walk_direction = direction if direction != 0.0 else (1.0 if randf() < 0.5 else -1.0)
	c.street_half_length = street_half_length
	c.speed = GameState.balance.customer_speed * randf_range(0.85, 1.15)
	c.wants_to_buy = force_buyer or randf() < GameState.get_zone().base_interest * GameState.tool_effect("interest")
	c.decision_x = _cart_x() - c.walk_direction * decision_distance
	c.position = Vector3(-c.walk_direction * (street_half_length - 0.5), walk_y,
		sidewalk_z + randf_range(-0.25, 0.25))
	c.left_street.connect(_on_customer_left_street)
	add_child(c)
	customers.append(c)
	return c


## Un bus de turistas: llega un grupo desde un extremo de la calle.
func spawn_tourist_bus(count: int) -> void:
	var direction := 1.0 if randf() < 0.5 else -1.0
	for i in count:
		var c := spawn_passerby(true, "turista", direction)
		# En fila hacia adentro de la calle (antes quedaban por fuera del borde y desaparecían).
		c.position.x += direction * i * 1.2


## Fase 22 (D-393): cuánto más llega el tipo de cliente "del día" (el de la noticia "se corrió la voz").
const CROWD_WEIGHT := 2.5


func pick_customer_type() -> CustomerType:
	var weights_by_id: Dictionary = GameState.get_zone().customer_weights
	var types := GameState.customer_types
	# La temporada cambia quién llega (Paso 6: en Semana Santa, más familias que compran para la semana).
	# Fase 19 (D-333): los tipos de cliente llegan de a uno en los primeros días (CustomerType.first_day).
	var weights := types.map(func(t: CustomerType) -> float:
		if GameState.day < t.first_day:
			return 0.0
		return float(weights_by_id.get(t.id, 0.0)) * GameState.season_customer_weight(t.id) \
			* (CROWD_WEIGHT if t.id == GameState.crowd_type() else 1.0))
	if weights.all(func(w: float) -> bool: return w <= 0.0):
		# Una zona sin ninguno de los primeros (el modo moderador puede ir a cualquier zona el día 1): todos.
		weights = types.map(func(t: CustomerType) -> float:
			return float(weights_by_id.get(t.id, 0.0)) * GameState.season_customer_weight(t.id))
	return types[Economy.weighted_index(weights)]


# --- Decidir y hacer la fila ----------------------------------------------

## Cuánto pescado de más pide este tipo de cliente por la temporada de hoy (en Semana Santa, uno). La
## influenciadora no (prueba uno) ni el regateador: regatea y pide la ñapa cuando lleva uno, y si pidiera dos
## no habría regateo ni ñapa en toda la semana.
static func season_extra(ctype: CustomerType) -> int:
	if ctype and (ctype.id == "influencer" or ctype.haggles):
		return 0
	return GameState.season_quantity_bonus()


func on_customer_decide(c: Customer) -> void:
	if not c.wants_to_buy or not GameState.day_running:
		return
	var is_influencer := c.ctype != null and c.ctype.id == "influencer"
	if is_wedding(c):
		_start_wedding_order(c)
		return
	if queue.size() >= GameState.balance.max_queue:
		# La influenciadora llegó con aviso: si se va, el jugador se entera de por qué.
		if is_influencer:
			GameState.report(tr("INFLUENCER_LEFT_QUEUE"))
		return
	var base_quantity := randi_range(c.ctype.quantity_min, c.ctype.quantity_max) if c.ctype else 1
	var quantity := base_quantity + season_extra(c.ctype)
	var order := make_order(c.ctype, quantity)
	if c.first_buyer:
		quantity = 1
		order = _easy_order(c.ctype)
	# Si no alcanza para el de más de la temporada, primero lo que pensaba llevar y después uno.
	if order == null and quantity > base_quantity and base_quantity > 1:
		quantity = base_quantity
		order = make_order(c.ctype, quantity)
	if order == null and quantity > 1:
		quantity = 1
		order = make_order(c.ctype, 1)
	if order == null:
		c.say("CUSTOMER_NOTHING")
		# Solo si ya hay pescado: con la carretilla vacía no hay variedad que explicar.
		if not cart.get_fish().is_empty():
			GameState.hint_once("nothing")
		if is_influencer:
			GameState.report(tr("INFLUENCER_LEFT_NOTHING"))
		return
	var b := GameState.balance
	var tolerance := randf_range(b.price_tolerance_min, b.price_tolerance_max)
	if c.ctype:
		tolerance *= c.ctype.price_tolerance_multiplier
	tolerance *= GameState.tool_effect("price_tolerance") * price_tolerance_bonus() * GameState.season_price_tolerance() \
		* GameState.day_price_factor
	if c.first_buyer:
		tolerance = maxf(tolerance, 1.15)  # el precio de siempre (o un poco más) le parece bien
	c.max_price_per_kg = GameState.get_reference_price(order.species_id) * tolerance
	if GameState.get_sell_price(order.species_id) > c.max_price_per_kg:
		c.say("CUSTOMER_TOO_EXPENSIVE")
		GameState.on_too_expensive(order.species_id)
		GameState.hint_once("too_expensive")
		# Precios muy altos: la influenciadora lo cuenta en su reseña.
		_influencer_review(c, -1)
		return
	add_to_queue(c, order, quantity)


## Multiplicador extra de lo que aceptan pagar (la pescadería propia lo sube).
func price_tolerance_bonus() -> float:
	return 1.0


## Los tipos de cliente que se explican la primera vez que llegan (HINT_CTYPE_<ID> en translations/textos.csv).
const NEW_TYPE_HINTS := ["sancocho", "semanal", "regateador", "exigente", "turista", "restaurantero"]


func add_to_queue(c: Customer, order: FishOrder, quantity := 1) -> void:
	var patience := GameState.balance.customer_patience_seconds
	if c.ctype:
		patience *= c.ctype.patience_multiplier
	patience *= GameState.tool_effect("patience")
	# Fase 19 (P-01, D-331): quien llega a una fila con gente adelante ya sabe que va a esperar.
	patience *= 1.0 + GameState.balance.patience_per_person_ahead * queue.size()
	c.join_queue(order, quantity, patience)
	queue.append(c)
	# Fase 19 (jurado, jugador nuevo): la primera vez que llega cada tipo de cliente, qué quiere (antes su nombre solo
	# lo veía el registro de los robots). Solo en las primeras semanas: las partidas viejas no se llenan de avisos.
	if c.ctype and NEW_TYPE_HINTS.has(c.ctype.id) and GameState.day <= 20:
		GameState.hint_once("ctype_" + c.ctype.id)
	_update_queue_targets()


func _update_queue_targets() -> void:
	for i in queue.size():
		queue[i].queue_target = Vector3(_cart_x() + i * queue_spacing, walk_y, sidewalk_z)


# --- Pasar junto a la fila (G4) --------------------------------------------
# La fila está sobre el carril de la acera: antes la gente que pasaba (y quien iba a su puesto o se iba)
# atravesaba a quien esperaba. Ahora pasan por detrás, hacia las fachadas, tan lejos como deje la zona
# (se mide una vez con la física), y quien espera da un paso corto al frente. No cambia la fila ni dónde se
# entrega el pescado.

## Hasta dónde se corre (m) quien pasa, si hay espacio, y cuánto puede dar de paso al frente quien espera.
const PASS_OFFSET_MAX := 0.6
const PASS_STEP_MAX := 0.22
## Distancia en X a la que se empieza a correr (antes de llegar a la persona de la fila).
const PASS_REACH := 1.6
## Separación (m) entre los centros de quien pasa y quien espera para que no se toquen.
const PASS_CLEARANCE := 0.55

var _pass_offset := -1.0


## Z del carril para pasar por detrás de la fila (del lado contrario a la carretilla).
func pass_lane_z() -> float:
	return sidewalk_z - toward_cart().z * pass_offset()


## Dirección (en Z) de la fila hacia la carretilla.
func toward_cart() -> Vector3:
	var cart_z := cart.global_position.z if cart and cart.is_inside_tree() else sidewalk_z - 1.0
	return Vector3(0, 0, -1.0 if cart_z < sidewalk_z else 1.0)


## Cuánto se corre quien pasa (se mide la primera vez: hasta PASS_OFFSET_MAX sin tocar fachadas ni bancas).
func pass_offset() -> float:
	if _pass_offset < 0.0:
		_pass_offset = _measure_pass_offset()
	return _pass_offset


## Paso al frente de quien espera para que quien pasa no lo toque (lo que falte del carril).
func step_forward() -> float:
	return clampf(PASS_CLEARANCE - pass_offset(), 0.0, PASS_STEP_MAX)


func _measure_pass_offset() -> float:
	if not is_inside_tree():
		return 0.0
	var space := get_world_3d().direct_space_state
	var shape := CapsuleShape3D.new()
	shape.radius = 0.25
	shape.height = 1.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = 1
	var x0 := _cart_x() - PASS_REACH - 1.0
	var x1 := _cart_x() + queue_spacing * maxi(GameState.balance.max_queue - 1, 0) + PASS_REACH + 1.0
	var offset := PASS_OFFSET_MAX
	while offset > 0.05:
		var free := true
		var x := x0
		while x <= x1 and free:
			query.transform = Transform3D(Basis.IDENTITY, Vector3(x, walk_y + 0.85, sidewalk_z - toward_cart().z * offset))
			free = space.intersect_shape(query, 1).is_empty()
			x += 0.25
		if free:
			return offset
		offset -= 0.05
	return 0.0


## ¿Hay alguien de la fila (parado o regateando) cerca de x, que no sea `c`?
func queue_member_near(c: Customer, x: float) -> bool:
	for other in queue:
		if other != c and other.state != Customer.State.TO_QUEUE and absf(other.position.x - x) < PASS_REACH \
				and absf(other.position.z - sidewalk_z) < 0.4:
			return true
	return false


## ¿Pasa alguien por detrás de `c` (que espera en la fila)?
func passer_near(c: Customer) -> bool:
	for other in customers:
		if other != c and is_instance_valid(other) and other.state in [Customer.State.WALKING, Customer.State.LEAVING, \
				Customer.State.TO_QUEUE] and absf(other.position.x - c.position.x) < 0.9 \
				and (other.position.z - c.position.z) * -toward_cart().z > 0.1:
			return true
	return false


## Unidades disponibles de una especie (carretilla + tabla) que no están ya pedidas.
## Pescado de esa especie que queda para nuevos pedidos (solo cuenta el de calidad que
## acepta el cliente: un cliente exigente no hace fila por pescado que va a rechazar).
func available_stock(species_id: String, min_quality: int = Economy.Quality.REGULAR) -> int:
	var n := 0
	if cart:
		for fish in cart.get_fish():
			if fish.species.id == species_id and int(fish.get_quality()) <= min_quality:
				n += 1
	var board := cart.get_node_or_null("CuttingBoard") as CuttingBoard if cart else null
	if board and board.fish and board.fish.species.id == species_id:
		n += 1
	for c in queue:
		if c.order and c.order.species_id == species_id and c.state != Customer.State.HAGGLING:
			n -= c.remaining()
	return n


## Crea un pedido según los gustos de la zona y del tipo de cliente, y lo que hay.
func make_order(ctype: CustomerType = null, quantity := 1) -> FishOrder:
	var zone_demand: Dictionary = GameState.get_zone().species_demand
	var all_species := GameState.get_zone_species()
	var weights := all_species.map(func(s: FishSpecies) -> float:
		var w := s.demand_weight * float(zone_demand.get(s.id, 1.0)) * GameState.season_species_demand(s.id)
		if ctype:
			w *= float(ctype.species_preference.get(s.id, 1.0))
		return w)
	var wanted: FishSpecies = all_species[Economy.weighted_index(weights)]
	var min_quality: int = ctype.min_quality if ctype else Economy.Quality.REGULAR
	if available_stock(wanted.id, min_quality) < quantity:
		var options := all_species.filter(func(s: FishSpecies) -> bool: return available_stock(s.id, min_quality) >= quantity)
		if options.is_empty() or randf() < 0.5:
			return null
		wanted = options[randi() % options.size()]
	var prep_weights: Array = GameState.balance.prep_weights
	if ctype and not ctype.prep_weights.is_empty():
		prep_weights = ctype.prep_weights
	var prep: FishOrder.Prep = Economy.weighted_index(prep_weights) as FishOrder.Prep
	return FishOrder.new(wanted.id, prep)


func get_front_order() -> FishOrder:
	for c in queue:
		if c.state != Customer.State.HAGGLING:
			return c.order
	return null


func get_front_customer() -> Customer:
	for c in queue:
		if c.state != Customer.State.HAGGLING:
			return c
	return null


func get_haggling_customer() -> Customer:
	for c in queue:
		if c.state == Customer.State.HAGGLING:
			return c
	return null


# --- Vender ------------------------------------------------------------

## Recibe un pescado listo. Devuelve true si el cliente se quedó con él.
func serve(c: Customer, fish: FishItem) -> bool:
	var b := GameState.balance
	var species := fish.species
	var wait_fraction := 1.0 - c.patience / c.max_patience
	var sale := Economy.compute_sale(GameState.get_sell_price(species.id), c.max_price_per_kg,
		GameState.get_reference_price(species.id), fish.weight_kg, fish.freshness, wait_fraction, b)
	if not sale.accepted:
		_influencer_review(c, -1)
		_wedding_lost(c, "WEDDING_LOST")
		if sale.reason == "bad_fish":
			GameState.change_reputation(sale.reputation)
			GameState.stats["bad_fish"] += 1
			_leave_queue(c, "CUSTOMER_BAD_FISH")
			GameState.hint_once("bad_fish")
		else:
			GameState.on_too_expensive(species.id)
			_leave_queue(c, "CUSTOMER_TOO_EXPENSIVE")
			GameState.hint_once("too_expensive")
		return false

	var tip: float = sale.tip * (c.ctype.tip_multiplier if c.ctype else 1.0) * GameState.tool_effect("tip") \
		* GameState.mood_tip_multiplier()
	if c.ctype and c.ctype.haggles and c.quantity == 1:
		var offer := snappedf(sale.pay * (1.0 - c.ctype.haggle_discount), 0.1)
		c.start_haggle(fish, sale.pay, offer, 0.0)
		return true
	_sell_fish(c, fish, sale.pay, tip)
	_after_delivery(c, sale.satisfaction, sale.reputation)
	return true


func _sell_fish(c: Customer, fish: FishItem, pay: float, tip: float) -> void:
	var first_sale := not bool(GameState.tutorial.get("sold", true))
	var amount := pay + tip
	var best := not first_sale and is_best_sale(amount)
	_record_sale(amount)
	GameState.earn(pay, "revenue")
	Audio.play("register", -4.0, 0.03)
	if tip > 0.0:
		GameState.earn(tip, "tips")
		# Las monedas de la propina, justo después de la caja (a la vez, la caja las tapaba).
		_coins_later(0.15, -3.0)
	GameState.stats["kg_sold"] += fish.weight_kg
	GameState.stats["fish_sold"] = int(GameState.stats.get("fish_sold", 0)) + 1
	GameState.mark_tutorial("sold")
	# Una sola cifra sobre el cliente, dorada si es la mejor venta del día (dos letreros se montaban).
	# Fase 19 (jurado de sensación): más grande y a la altura de la cabeza del cliente (a 2,6 m salía chica y muy alta).
	var popup := MoneyPopup.spawn(get_parent(), c.global_position + Vector3(0, 2.15, 0), "+" + GameState.format_money(amount),
		Palette.color("dorado_moneda") if best else MoneyPopup.DEFAULT_COLOR)
	if popup:
		popup.font_size = roundi(popup.font_size * 1.5)
		popup.outline_size = roundi(popup.outline_size * 1.5)
	_coin_sparkle(c)
	var tip_text := "  " + tr("SALE_TIP") if tip > 0.0 else ""
	if best:
		# Mejor venta del día (Fase 12, Paso 3): un solo aviso (con la propina) y más monedas.
		GameState.report(tr("BEST_SALE_TOAST") % GameState.format_money(amount) + tip_text)
		_coins_later(0.4, -2.0, 1.12)
	elif not first_sale:
		# La primera venta se anuncia con su celebración (que dice la plata): sin el aviso de "Venta" antes.
		GameState.report(tr("SALE_DONE") % GameState.format_money(amount) + tip_text)
	c.delivered += 1
	if c.pending_fish == fish:
		c.pending_fish = null
	fish.queue_free()
	# La celebración va antes que las misiones y logros, para que su aviso salga primero.
	if first_sale:
		_celebrate_first_sale(c, amount)
	GameState.check_goals()


## La primera venta de la partida se celebra: fanfarria, confeti sobre el cliente y un aviso que no se
## tapa (Fase 12, Paso 2).
func _celebrate_first_sale(c: Customer, amount: float) -> void:
	Audio.celebrate()
	GameState.notify_important.emit(tr("FIRST_SALE") % GameState.format_money(amount))
	var burst := AmbientFx.confetti()
	# Entre la carretilla y el cliente, a la altura de la cara: más arriba lo tapaba la sombrilla.
	var from := cart.global_position if cart else c.global_position
	AmbientFx.start_at(get_parent(), burst, from.lerp(c.global_position, 0.6) + Vector3(0, 1.4, 0))


## ¿Es la venta más grande del día? Cuenta desde la tercera venta en persona del día (los domicilios
## no cuentan) y la primera venta de la partida también marca el récord (Fase 12, Paso 3).
func is_best_sale(amount: float) -> bool:
	return amount > float(GameState.stats.get("best_sale", 0.0)) and int(GameState.stats.get("counter_sales", 0)) >= 2


func _record_sale(amount: float) -> void:
	GameState.stats["best_sale"] = maxf(float(GameState.stats.get("best_sale", 0.0)), amount)
	GameState.stats["counter_sales"] = int(GameState.stats.get("counter_sales", 0)) + 1


## Monedas un poco después (sin esperar a que pase el tiempo mínimo entre dos sonidos iguales).
func _coins_later(delay: float, volume_db: float, pitch := 1.0) -> void:
	get_tree().create_timer(delay).timeout.connect(func() -> void: Audio.play("coins", volume_db, 0.06, 0.0, pitch))


## Al cobrar saltan unas chispitas doradas entre el cliente y la carretilla.
func _coin_sparkle(c: Customer) -> void:
	var burst := AmbientFx.sparkle(Palette.color("dorado_moneda"), 8)
	var from := cart.global_position if cart else c.global_position
	AmbientFx.start_at(get_parent(), burst, c.global_position.lerp(from, 0.35) + Vector3(0, 1.2, 0))


## Pedido del primer cliente: un pescado que hay (el que más hay), entero (solo empacar).
func _easy_order(ctype: CustomerType) -> FishOrder:
	var min_quality: int = ctype.min_quality if ctype else Economy.Quality.REGULAR
	var best: FishSpecies = null
	for s in GameState.get_zone_species():
		if available_stock(s.id, min_quality) > 0 and (best == null or available_stock(s.id, min_quality) > available_stock(best.id, min_quality)):
			best = s
	return FishOrder.new(best.id, FishOrder.Prep.WHOLE) if best else null


func _after_delivery(c: Customer, satisfaction: float, reputation: float) -> void:
	if c.remaining() > 0:
		# Pedido de varios pescados: recupera algo de paciencia con cada entrega.
		c.patience = minf(c.patience + c.max_patience * GameState.balance.multi_order_patience_refill, c.max_patience)
		_update_queue_targets()
		return
	GameState.stats["served"] += 1
	GameState.change_reputation(reputation)
	_influencer_review(c, 1 if satisfaction >= 0.85 else 0)
	if is_wedding(c):
		GameState.stats["wedding"] = 1
		GameState.change_reputation(GameState.balance.wedding_rep_bonus)
		GameState.report(tr("WEDDING_DONE"))
		Audio.duck()
		Audio.play("fanfare", -4.0, 0.0)
	_leave_queue(c, "CUSTOMER_HAPPY" if satisfaction >= 0.85 else "CUSTOMER_OK")


## Respuesta del jugador al regateo. `roll` permite fijar el azar en las pruebas.
func resolve_haggle(c: Customer, accept: bool, roll := -1.0) -> void:
	if c.state != Customer.State.HAGGLING or c.pending_fish == null:
		return
	var b := GameState.balance
	var fish := c.pending_fish
	if accept:
		GameState.stats["haggles"] += 1
		_sell_fish(c, fish, c.haggle_offer, 0.0)
		_after_delivery(c, 0.9, b.rep_haggle_accept)
		return
	if roll < 0.0:
		roll = randf()
	if roll < c.ctype.haggle_accepts_full_price:
		_sell_fish(c, fish, c.haggle_full, 0.0)
		GameState.stats["served"] += 1
		_leave_queue(c, "CUSTOMER_GRUMBLE")
	else:
		c.give_back_pending_fish()
		GameState.stats["too_expensive"] += 1
		_leave_queue(c, "CUSTOMER_HAGGLE_NO")


## Ñapa: un descuento pequeño más limones y cilantro de regalo. El cliente siempre
## acepta y queda feliz. Necesita limones en la carretilla.
func can_offer_napa() -> bool:
	return cart != null and cart.lemons > 0


func resolve_haggle_with_napa(c: Customer) -> bool:
	if c.state != Customer.State.HAGGLING or c.pending_fish == null or not can_offer_napa():
		return false
	var b := GameState.balance
	cart.use_lemon()
	GameState.stats["napas"] = int(GameState.stats.get("napas", 0)) + 1
	var price := snappedf(c.haggle_full * (1.0 - b.napa_discount), 0.01)
	_sell_fish(c, c.pending_fish, price, 0.0)
	_after_delivery(c, 1.0, b.rep_napa)
	c.say("CUSTOMER_NAPA_HAPPY")
	return true


func on_customer_gave_up(c: Customer) -> void:
	_influencer_review(c, -1)
	_wedding_lost(c, "WEDDING_LOST")
	c.give_back_pending_fish()
	GameState.stats["lost"] += 1
	GameState.change_reputation(GameState.balance.rep_lost_customer)
	_leave_queue(c, "CUSTOMER_GAVE_UP")
	GameState.hint_once("gave_up")


# --- Pedido para un matrimonio (evento) ------------------------------------------

## La organizadora se fue sin completar el pedido: menos reputación, aviso y línea en el resumen.
func _wedding_lost(c: Customer, message_key: String) -> void:
	if not is_wedding(c) or int(GameState.stats.get("wedding", 0)) != 0:
		return
	GameState.stats["wedding"] = -1
	GameState.change_reputation(GameState.balance.wedding_rep_penalty)
	GameState.report(tr(message_key))


static func is_wedding(c: Customer) -> bool:
	return c != null and c.ctype != null and c.ctype.id == "boda"


## La organizadora del matrimonio encarga varios pescados del mismo tipo, limpios o en postas.
## Hace la fila aunque esté llena y aunque no haya suficiente pescado: hay tiempo de comprar
## más al mayorista (tiene mucha paciencia).
func _start_wedding_order(c: Customer) -> void:
	var quantity := randi_range(c.ctype.quantity_min, c.ctype.quantity_max)
	var species := GameState.get_zone_species()
	var best: FishSpecies = species[0]
	for s in species:
		if available_stock(s.id, c.ctype.min_quality) > available_stock(best.id, c.ctype.min_quality):
			best = s
	var prep: int = Economy.weighted_index(c.ctype.prep_weights)
	c.max_price_per_kg = GameState.get_reference_price(best.id) * GameState.balance.price_tolerance_max \
		* c.ctype.price_tolerance_multiplier * GameState.day_price_factor
	# Si el precio de la pizarra es muy alto, ni encarga (y se sabe por qué).
	if GameState.get_sell_price(best.id) > c.max_price_per_kg:
		c.say("CUSTOMER_TOO_EXPENSIVE")
		GameState.stats["too_expensive"] += 1
		_wedding_lost(c, "WEDDING_TOO_EXPENSIVE_SHOP" if is_shop() else "WEDDING_TOO_EXPENSIVE")
		return
	add_to_queue(c, FishOrder.new(best.id, prep as FishOrder.Prep), quantity)
	# En la pescadería el pescado que falta se pide por el teléfono (Paso 6: el matrimonio también llega allá).
	GameState.report(tr("WEDDING_ORDER_SHOP" if is_shop() else "WEDDING_ORDER") % [quantity, tr(best.name_key),
		tr(FishOrder.PREP_KEYS[prep])])


## ¿Es la fila de una pescadería (con vitrinas y teléfono) y no la de la carretilla?
func is_shop() -> bool:
	return false


## La influenciadora publica su reseña: buena (1), normal (0) o mala (-1).
func _influencer_review(c: Customer, result: int) -> void:
	if c.ctype == null or c.ctype.id != "influencer" or int(GameState.stats.get("influencer_review", 0)) != 0:
		return
	var b := GameState.balance
	GameState.stats["influencer_review"] = 2 if result > 0 else (1 if result == 0 else -1)
	if result > 0:
		GameState.change_reputation(b.influencer_rep_good)
		GameState.day_flow_bonus = b.influencer_flow_bonus
		GameState.report(tr("INFLUENCER_GOOD"))
		Audio.duck()
		Audio.play("fanfare", -4.0, 0.0)
	elif result == 0:
		GameState.change_reputation(b.influencer_rep_good * 0.3)
		GameState.report(tr("INFLUENCER_OK"))
	else:
		GameState.change_reputation(b.influencer_rep_bad)
		GameState.report(tr("INFLUENCER_BAD"))


func _leave_queue(c: Customer, say_key: String) -> void:
	queue.erase(c)
	c.leave(say_key)
	if say_key == "CUSTOMER_HAPPY":
		Audio.play("happy", -6.0)
	elif say_key in ["CUSTOMER_GAVE_UP", "CUSTOMER_TOO_EXPENSIVE", "CUSTOMER_BAD_FISH", "CUSTOMER_HAGGLE_NO"]:
		Audio.play("angry", -8.0)
	_update_queue_targets()


func _on_customer_left_street(c: Customer) -> void:
	customers.erase(c)
	queue.erase(c)


func send_everyone_home() -> void:
	for c in queue.duplicate():
		var pending: FishItem = c.pending_fish
		if pending and is_instance_valid(pending) and cart:
			pending.collision_layer = 4
			if cart.store_fish(pending):
				c.pending_fish = null
		c.give_back_pending_fish()
		_leave_queue(c, "")
	for c in customers:
		if c.state == Customer.State.WALKING:
			c.leave("")


func clear_all() -> void:
	for c in customers:
		if is_instance_valid(c):
			c.queue_free()
	customers.clear()
	queue.clear()
