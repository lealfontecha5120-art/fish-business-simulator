class_name DeliveryDesk
extends StaticBody3D
## Canasta de domicilios (necesita un domiciliario contratado). Durante el día llegan pedidos
## por teléfono: el jugador prepara el pescado y lo deja aquí (E). Al completar un pedido,
## el domiciliario sale a entregarlo y se cobra. Desde reputación 4 llegan también pedidos
## grandes de restaurantes, que pagan más. Si un pedido no se completa a tiempo, se cancela.

signal orders_changed

const GROUP := "delivery_desk"

## Pedidos: [{species, prep, quantity, delivered, minutes_left, restaurant, paid}]
var orders: Array[Dictionary] = []
var completed := 0
var auto_orders := true
## Inventario del local: casi siempre piden lo que la pescadería tiene.
var stock: ShopStock
var _label: Label3D
var _courier: Node3D
## Letrero del domiciliario: dice qué está haciendo (Paso 7: órdenes claras).
var _courier_label: Label3D
var _courier_away := 0.0


static func create() -> DeliveryDesk:
	var desk := DeliveryDesk.new()
	desk.name = "DeliveryDesk"
	desk.add_to_group(GROUP)
	desk.collision_layer = 1
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.8, 0.7, 0.55)
	shape.shape = box
	shape.position.y = 0.35
	desk.add_child(shape)
	var crate := MeshInstance3D.new()
	var crate_mesh := BoxMesh.new()
	crate_mesh.size = Vector3(0.8, 0.7, 0.55)
	crate_mesh.material = ArtMaterials.colored(Color(0.949, 0.549, 0.1569))
	crate.mesh = crate_mesh
	crate.position.y = 0.35
	desk.add_child(crate)
	var label := Label3D.new()
	label.name = "Label"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0, 1.15, 0)
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	# Más ancho (G5): las líneas se partían en "· 90" / "min".
	ArtText.apply(label, ArtText.Size.BUBBLE, 2.6)
	label.no_depth_test = true
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	desk.add_child(label)
	label.add_to_group(NpcVisuals.BUBBLE_GROUP)  # se oculta en el modo foto
	desk._label = label
	# El domiciliario espera al lado de la canasta (modelo provisional)
	var courier := AnimatableBody3D.new()
	courier.name = "Courier"
	courier.sync_to_physics = false
	courier.collision_layer = 0
	courier.position = Vector3(2.0, 0, -0.5)
	desk.add_child(courier)
	var courier_label := NpcVisuals.build(courier, Color(0.95, 0.6, 0.1), CustomerType.Hat.NONE, Color(0.15, 0.15, 0.15), null, "domiciliario")
	courier_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	desk._courier = courier
	# Su moto (G6): la de Kenney (CC0, la misma de la calle), a su lado y de lado a la pared. Sale con él a
	# entregar (es hija del domiciliario) y no choca con nada.
	var moto_mesh := load(StreetProps.MOTORBIKE) as ArrayMesh
	if moto_mesh:
		var moto := MeshInstance3D.new()
		moto.name = "CourierMoto"
		moto.mesh = moto_mesh
		moto.material_override = ArtMaterials.vertex(ArtMaterials.Kind.MATTE)
		moto.position = Vector3(0.75, -moto_mesh.get_aabb().position.y, 0.1)
		moto.rotation.y = PI * 0.5
		courier.add_child(moto)
	desk._courier_label = courier_label
	desk._update_courier_label()
	return desk


func _process(delta: float) -> void:
	if not GameState.day_running:
		return
	var minutes := delta * GameState.game_hours_per_second() * 60.0
	if _courier_away > 0.0:
		_courier_away -= minutes
		_courier.visible = _courier_away <= 0.0
	for o in orders.duplicate():
		o.minutes_left -= minutes
		if o.minutes_left <= 0.0:
			_expire(o)
	if auto_orders and orders.size() < GameState.balance.delivery_max_pending:
		var per_second := GameState.balance.delivery_orders_per_hour * GameState.reputation_flow_multiplier() \
			* GameState.hour_flow_multiplier() / GameState.balance.real_seconds_per_game_hour
		if randf() < per_second * delta:
			new_order()
	_update_label()


## Crea un pedido nuevo (con las especies de la zona). Devuelve el pedido.
func new_order(restaurant := -1) -> Dictionary:
	var b := GameState.balance
	if restaurant == -1:
		restaurant = 1 if GameState.reputation + 0.0001 >= b.restaurant_min_reputation and randf() < b.restaurant_order_chance else 0
	var options := GameState.get_zone_species()
	if stock and randf() < b.delivery_in_stock_chance:
		var in_stock := options.filter(func(sp: FishSpecies) -> bool: return stock.stock_of(sp.id) > 0)
		if not in_stock.is_empty():
			options = in_stock
	var weights := options.map(func(s: FishSpecies) -> float:
		return s.demand_weight * float(GameState.get_zone().species_demand.get(s.id, 1.0)))
	var s: FishSpecies = options[Economy.weighted_index(weights)]
	var prep: int = Economy.weighted_index(b.prep_weights)
	if restaurant == 1:
		prep = [FishOrder.Prep.CLEAN, FishOrder.Prep.STEAKS, FishOrder.Prep.FILLET].pick_random()
	var order := {
		"species": s.id, "prep": prep, "delivered": 0, "paid": 0.0, "restaurant": restaurant == 1,
		"quantity": randi_range(b.restaurant_quantity_min, b.restaurant_quantity_max) if restaurant == 1 else randi_range(1, 2),
		"minutes_left": b.restaurant_deadline_minutes if restaurant == 1 else b.delivery_deadline_minutes,
	}
	orders.append(order)
	GameState.report(tr("DELIVERY_NEW_RESTAURANT" if restaurant == 1 else "DELIVERY_NEW") % order_text(order))
	Audio.play("phone", -4.0, 0.0)
	orders_changed.emit()
	return order


func order_text(o: Dictionary) -> String:
	var text := FishOrder.new(o.species, o.prep as FishOrder.Prep).get_text(self)
	return "%d× %s" % [int(o.quantity) - int(o.delivered), text]


func _order_for(fish: FishItem) -> Dictionary:
	for o in orders:
		if fish.is_ready_for(FishOrder.new(o.species, o.prep as FishOrder.Prep)):
			return o
	return {}


func can_receive(item: PickableItem) -> bool:
	return item is FishItem and (item as FishItem).get_quality() != Economy.Quality.BAD \
		and not _order_for(item as FishItem).is_empty()


func get_receive_text(item: PickableItem) -> String:
	if not item is FishItem:
		return ""
	var fish := item as FishItem
	if fish.get_quality() == Economy.Quality.BAD:
		return tr("DELIVERY_BAD_FISH")
	var o := _order_for(fish)
	if o.is_empty():
		return tr("DELIVERY_NO_MATCH") if not orders.is_empty() else tr("DELIVERY_NO_ORDERS")
	return tr("DELIVERY_PUT") % order_text(o)


## Pone un pescado preparado en el pedido que le corresponde. Si el pedido se completa, sale el domiciliario.
func receive(item: PickableItem) -> bool:
	if not can_receive(item):
		return false
	var fish := item as FishItem
	var o := _order_for(fish)
	var b := GameState.balance
	var price_per_kg := minf(GameState.get_sell_price(fish.species.id),
		GameState.get_reference_price(fish.species.id) * b.delivery_max_price_factor)
	if o.restaurant:
		price_per_kg *= 1.0 + b.restaurant_bonus
	o.paid += snappedf(price_per_kg * fish.weight_kg, 0.01)
	o.delivered += 1
	GameState.stats["kg_sold"] += fish.weight_kg
	GameState.stats["fish_sold"] = int(GameState.stats.get("fish_sold", 0)) + 1
	fish.queue_free()
	if int(o.delivered) >= int(o.quantity):
		_complete(o)
	orders_changed.emit()
	_update_label()
	return true


func _complete(o: Dictionary) -> void:
	var b := GameState.balance
	var total: float = o.paid + b.delivery_fee
	GameState.earn(total, "delivery_revenue")
	GameState.stats["deliveries"] = int(GameState.stats.get("deliveries", 0)) + 1
	GameState.change_reputation(b.rep_delivery_done)
	GameState.report(tr("DELIVERY_SENT") % GameState.format_money(total))
	Audio.play("register", -4.0, 0.03)
	MoneyPopup.spawn(get_parent(), global_position + Vector3(0, 1.6, 0), "+" + GameState.format_money(total))
	# Al cobrar un domicilio también saltan chispitas doradas, como en el mostrador.
	var burst := AmbientFx.sparkle(Palette.color("dorado_moneda"), 8)
	get_parent().add_child(burst)
	burst.global_position = global_position + Vector3(0, 1.2, 0)
	orders.erase(o)
	completed += 1
	_courier_away = b.delivery_trip_minutes
	_courier.visible = false
	GameState.check_goals()


func _expire(o: Dictionary) -> void:
	orders.erase(o)
	GameState.stats["deliveries_lost"] = int(GameState.stats.get("deliveries_lost", 0)) + 1
	GameState.change_reputation(GameState.balance.rep_delivery_expired)
	GameState.report(tr("DELIVERY_EXPIRED") % order_text(o))
	orders_changed.emit()


## Al cerrar el día: los pedidos a medio entregar se pagan por lo que ya se entregó (sin el envío)
## y los que no tenían nada se pierden sin castigo (el cliente pide otro día).
func settle_day_end() -> float:
	var total := 0.0
	for o in orders:
		total += float(o.paid)
	if total > 0.0:
		GameState.earn(total, "delivery_revenue")
	orders.clear()
	orders_changed.emit()
	return total


## El pedido más urgente (para la pista), o {} si no hay. `skip`: el que está preparando el ayudante (Paso 7),
## que no cuenta si con ese pescado se completa.
func most_urgent(skip: Dictionary = {}) -> Dictionary:
	var best := {}
	for o in orders:
		if is_same(o, skip) and int(o.quantity) - int(o.delivered) <= 1:
			continue
		if best.is_empty() or o.minutes_left < best.minutes_left:
			best = o
	return best


func get_interaction_text() -> String:
	return tr("DELIVERY_PROMPT") % orders.size()


func interact(_player: Node) -> void:
	GameState.report(get_board_text())


func get_board_text() -> String:
	var lines: PackedStringArray = [tr("DELIVERY_TITLE")]
	if orders.is_empty():
		lines.append(tr("DELIVERY_NONE"))
	for o in orders:
		var line := tr("DELIVERY_LINE") % [order_text(o), int(o.minutes_left)]
		if o.restaurant:
			line = tr("DELIVERY_RESTAURANT_TAG") + " " + line
		lines.append(line)
	# El domiciliario no se ve mientras reparte (con su letrero): el tablero dice cuándo vuelve.
	if _courier_away > 0.0:
		lines.append(get_courier_text())
	return "\n".join(lines)


func _update_label() -> void:
	if _label:
		_label.text = get_board_text()
		# Blanco con contorno oscuro (G5: el naranja claro no se leía sobre la pared beige); sin pedidos, gris.
		_label.modulate = Palette.color("cal_blanca") if not orders.is_empty() else Color(0.8, 0.8, 0.8)
	_update_courier_label()


## Qué hace el domiciliario: esperando pedidos, esperando que le preparen o entregando (vuelve en X min).
func get_courier_text() -> String:
	if _courier_away > 0.0:
		return tr("STAFF_COURIER_AWAY") % maxi(ceili(_courier_away), 1)
	if not orders.is_empty():
		return tr("STAFF_COURIER_WAITING") % orders.size()
	return tr("STAFF_COURIER_IDLE")


func _update_courier_label() -> void:
	if _courier_label:
		_courier_label.text = get_courier_text()
