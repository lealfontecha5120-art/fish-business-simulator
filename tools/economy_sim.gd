class_name EconomySim
extends RefCounted
## Simulador rápido de la economía (Monte Carlo, sin escena 3D).
## Usa los mismos datos (balance, zonas, especies, tipos de cliente) y las mismas
## reglas de venta (Economy) que el juego, con un "jugador modelo" que:
## - repone pescado cuando le quedan 3 o menos (según la demanda de la zona),
## - compra hielo cuando baja del 30 %,
## - cobra el precio de referencia de la zona,
## - tarda `handling_seconds` en mover cada pescado (dos veces por pedido) más el
##   tiempo de preparación de cada paso.
## Sirve para balancear: comparar zonas, climas y habilidad del jugador.

const STEP_SECONDS := 0.5
## Segundos que tarda alguien en caminar desde el borde de la calle hasta decidir.
const WALK_TO_DECISION_SECONDS := 26.0

var balance: GameBalance
var handling_seconds := 5.0
var accept_haggles := true


func _init(p_handling_seconds := 5.0) -> void:
	balance = GameState.balance
	handling_seconds = p_handling_seconds


## Simula un día. `state` lleva lo que pasa de un día a otro:
## {money, reputation, stock: {species_id: cantidad}}. Devuelve el resumen del día.
func simulate_day(zone: ZoneData, weather: int, weekday: int, state: Dictionary) -> Dictionary:
	var b := balance
	var r := {"revenue": 0.0, "tips": 0.0, "fish_cost": 0.0, "ice_cost": 0.0, "permit": zone.daily_cost,
		"served": 0, "lost": 0, "too_expensive": 0, "haggles": 0, "fish_sold": 0}
	var money: float = state.get("money", b.starting_money) - zone.daily_cost
	var reputation: float = state.get("reputation", b.starting_reputation)
	var stock: Dictionary = state.get("stock", {}).duplicate()
	var ice := 0.0
	var wholesale := {}
	for s in GameState.species:
		wholesale[s.id] = s.wholesale_price_per_kg * randf_range(1.0 - b.wholesale_daily_variation, 1.0 + b.wholesale_daily_variation)
	var day_seconds := (b.day_end_hour - b.day_start_hour) * b.real_seconds_per_game_hour
	var pending_decisions: Array[float] = []
	var queue: Array = []   # [{type, species, prep, remaining, quantity, patience, max_patience, max_price}]
	var busy := 0.0
	var serving := false
	var t := 0.0

	while t < day_seconds:
		var hour := b.day_start_hour + t / b.real_seconds_per_game_hour
		# Llegadas de personas a la calle.
		var rate := zone.passersby_per_hour * _hour_flow(hour) * _rep_mult(reputation) \
			* b.weekday_flow[weekday] * b.weather_flow[weather] / b.real_seconds_per_game_hour
		if weekday >= 5:
			rate *= zone.weekend_multiplier
		if randf() < rate * STEP_SECONDS:
			pending_decisions.append(t + WALK_TO_DECISION_SECONDS)
		# Decisiones de compra.
		while not pending_decisions.is_empty() and pending_decisions[0] <= t:
			pending_decisions.pop_front()
			if randf() >= zone.base_interest or queue.size() >= b.max_queue:
				continue
			var c := _make_customer(zone, stock, queue)
			if c.is_empty():
				continue
			var price := GameState.get_species(c.species).reference_price_per_kg * zone.price_level
			if price > c.max_price:
				r.too_expensive += 1
				reputation += b.rep_too_expensive
				continue
			queue.append(c)
		# Paciencia.
		for c: Dictionary in queue.duplicate():
			c.patience -= STEP_SECONDS
			if c.patience <= 0.0:
				queue.erase(c)
				r.lost += 1
				reputation += b.rep_lost_customer
				if serving and queue.is_empty():
					serving = false
		# Hielo.
		ice = maxf(ice - b.ice_melt_per_hour * b.weather_ice_melt[weather] * STEP_SECONDS / b.real_seconds_per_game_hour, 0.0)
		# El jugador.
		busy -= STEP_SECONDS
		if busy <= 0.0:
			if serving and not queue.is_empty():
				# Terminó de preparar y entregar un pescado al primero de la fila.
				var c: Dictionary = queue[0]
				var species := GameState.get_species(c.species)
				var weight := randf_range(species.min_weight_kg, species.max_weight_kg)
				var reference := species.reference_price_per_kg * zone.price_level
				var wait: float = 1.0 - float(c.patience) / float(c.max_patience)
				var sale := Economy.compute_sale(reference, c.max_price, reference, weight, 92.0, wait, b)
				var ctype: CustomerType = c.ctype
				var pay: float = sale.pay
				var tip: float = sale.tip * ctype.tip_multiplier
				if ctype.haggles and c.quantity == 1:
					tip = 0.0
					if accept_haggles:
						pay *= 1.0 - ctype.haggle_discount
						r.haggles += 1
				money += pay + tip
				r.revenue += pay
				r.tips += tip
				r.fish_sold += 1
				c.remaining -= 1
				if c.remaining <= 0:
					queue.pop_front()
					r.served += 1
					reputation += sale.reputation
				else:
					c.patience = minf(c.patience + c.max_patience * b.multi_order_patience_refill, c.max_patience)
				serving = false
			var total_stock := _count(stock)
			if ice < 30.0 and total_stock > 0 and money >= b.ice_bag_price:
				money -= b.ice_bag_price
				r.ice_cost += b.ice_bag_price
				ice = minf(ice + b.ice_per_bag, 100.0)
			if total_stock <= 3 and hour < 12.5 and (queue.is_empty() or total_stock == 0):
				var spent := _restock(zone, stock, wholesale, money)
				if spent > 0.0:
					money -= spent
					r.fish_cost += spent
					busy = handling_seconds * 3.0
					t += STEP_SECONDS
					continue
			if not queue.is_empty() and not serving:
				var c: Dictionary = queue[0]
				if int(stock.get(c.species, 0)) > 0:
					stock[c.species] = int(stock[c.species]) - 1
					serving = true
					busy = handling_seconds * 2.0 + _prep_seconds(c.prep)
		reputation = clampf(reputation, 0.0, 5.0)
		t += STEP_SECONDS

	r["profit"] = r.revenue + r.tips - r.fish_cost - r.ice_cost - r.permit
	r["money"] = money
	r["reputation"] = reputation
	state["money"] = money
	state["reputation"] = reputation
	state["stock"] = stock
	return r


func _make_customer(zone: ZoneData, stock: Dictionary, queue: Array) -> Dictionary:
	var types := GameState.customer_types
	var ctype: CustomerType = types[Economy.weighted_index(types.map(
		func(t: CustomerType) -> float: return float(zone.customer_weights.get(t.id, 0.0))))]
	var quantity := randi_range(ctype.quantity_min, ctype.quantity_max)
	var reserved := {}
	for c: Dictionary in queue:
		reserved[c.species] = int(reserved.get(c.species, 0)) + int(c.remaining)
	var available := func(id: String) -> int: return int(stock.get(id, 0)) - int(reserved.get(id, 0))
	var weights := GameState.species.map(func(s: FishSpecies) -> float:
		return s.demand_weight * float(zone.species_demand.get(s.id, 1.0)) * float(ctype.species_preference.get(s.id, 1.0)))
	var wanted: FishSpecies = GameState.species[Economy.weighted_index(weights)]
	if available.call(wanted.id) < quantity:
		quantity = 1
		var options := GameState.species.filter(func(s: FishSpecies) -> bool: return available.call(s.id) >= 1)
		if options.is_empty() or randf() < 0.5:
			return {}
		wanted = options[randi() % options.size()]
	var prep_weights: Array = ctype.prep_weights if not ctype.prep_weights.is_empty() else balance.prep_weights
	var tolerance := randf_range(balance.price_tolerance_min, balance.price_tolerance_max) * ctype.price_tolerance_multiplier
	var patience := balance.customer_patience_seconds * ctype.patience_multiplier
	return {"ctype": ctype, "species": wanted.id, "prep": Economy.weighted_index(prep_weights),
		"quantity": quantity, "remaining": quantity, "patience": patience, "max_patience": patience,
		"max_price": wanted.reference_price_per_kg * zone.price_level * tolerance}


func _restock(zone: ZoneData, stock: Dictionary, wholesale: Dictionary, money: float) -> float:
	var spent := 0.0
	var weights := GameState.species.map(func(s: FishSpecies) -> float:
		return s.demand_weight * float(zone.species_demand.get(s.id, 1.0)))
	var free := balance.cart_capacity - _count(stock)
	for i in free:
		var s: FishSpecies = GameState.species[Economy.weighted_index(weights)]
		var cost: float = randf_range(s.min_weight_kg, s.max_weight_kg) * wholesale[s.id]
		if spent + cost > money:
			break
		spent += cost
		stock[s.id] = int(stock.get(s.id, 0)) + 1
	return spent


func _prep_seconds(prep: int) -> float:
	var total := 0.0
	for step in FishOrder.steps_for(prep):
		match step:
			FishOrder.Step.SCALE:
				total += balance.time_scale
			FishOrder.Step.GUT:
				total += balance.time_gut
			FishOrder.Step.STEAKS:
				total += balance.time_steaks
			FishOrder.Step.FILLET:
				total += balance.time_fillet
			FishOrder.Step.PACK:
				total += balance.time_pack
	return total


func _count(stock: Dictionary) -> int:
	var n := 0
	for v in stock.values():
		n += int(v)
	return n


func _hour_flow(hour: float) -> float:
	var index := int(hour) - balance.day_start_hour
	return balance.hour_flow[index] if index >= 0 and index < balance.hour_flow.size() else 0.0


func _rep_mult(reputation: float) -> float:
	return lerpf(0.5, 2.0, clampf((reputation - 1.0) / 4.0, 0.0, 1.0))


## Promedio de `days` días seguidos con reputación fija (el pescado sobrante pasa al día siguiente).
func average(zone: ZoneData, weather: int, reputation: float, days: int) -> Dictionary:
	var totals := {"profit": 0.0, "served": 0.0, "lost": 0.0, "too_expensive": 0.0, "revenue": 0.0, "fish_sold": 0.0}
	var state := {"money": 1000.0, "reputation": reputation, "stock": {}}
	for i in days:
		state["money"] = 1000.0
		state["reputation"] = reputation
		var r := simulate_day(zone, weather, i % 7, state)
		for k in totals:
			totals[k] += float(r[k])
	for k in totals:
		totals[k] /= days
	return totals


## Partida de varios días: empieza en el barrio y pasa a la plaza cuando puede pagarla.
func campaign(days: int) -> Array:
	var state := {"money": balance.starting_money, "reputation": balance.starting_reputation, "stock": {}}
	var zone := GameState.get_zone("barrio")
	var plaza := GameState.get_zone("plaza")
	var history := []
	for d in range(1, days + 1):
		var weather := Economy.weighted_index(balance.weather_weights)
		var r := simulate_day(zone, weather, (d - 1) % 7, state)
		r["day"] = d
		r["zone"] = zone.id
		history.append(r)
		if zone.id == "barrio" and plaza and state.reputation >= plaza.unlock_reputation \
				and state.money >= plaza.unlock_cost + 30.0:
			state.money -= plaza.unlock_cost
			zone = plaza
			r["unlocked"] = "plaza"
	return history
