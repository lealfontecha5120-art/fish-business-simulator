class_name Economy
extends RefCounted
## Reglas de venta (funciones puras, fáciles de probar y de ajustar).

enum Quality { FRESH, GOOD, REGULAR, BAD }
const QUALITY_KEYS: Array[String] = ["QUALITY_FRESH", "QUALITY_GOOD", "QUALITY_REGULAR", "QUALITY_BAD"]


static func quality_of(freshness: float, b: GameBalance) -> Quality:
	if freshness >= b.fresh_min:
		return Quality.FRESH
	if freshness >= b.good_min:
		return Quality.GOOD
	if freshness >= b.regular_min:
		return Quality.REGULAR
	return Quality.BAD


## Calcula la venta de un pescado a un cliente.
## - price_per_kg: precio del jugador. - max_price_per_kg: lo máximo que el cliente acepta.
## - wait_fraction: 0 = lo atendieron enseguida, 1 = se le acabó la paciencia.
## Devuelve { accepted, reason, pay, tip, satisfaction, reputation }.
static func compute_sale(price_per_kg: float, max_price_per_kg: float, reference_price: float,
		weight_kg: float, freshness: float, wait_fraction: float, b: GameBalance) -> Dictionary:
	var result := {"accepted": false, "reason": "", "pay": 0.0, "tip": 0.0,
		"satisfaction": 0.0, "reputation": 0.0}
	var quality := quality_of(freshness, b)
	if quality == Quality.BAD:
		result.reason = "bad_fish"
		result.reputation = b.rep_bad_fish
		return result
	if price_per_kg > max_price_per_kg:
		result.reason = "too_expensive"
		result.reputation = b.rep_too_expensive
		return result

	var satisfaction := 1.0
	satisfaction -= [0.0, 0.1, 0.3, 1.0][quality]
	satisfaction -= clampf(wait_fraction, 0.0, 1.0) * 0.3
	if price_per_kg <= reference_price:
		satisfaction += 0.1
	elif price_per_kg > reference_price * 1.15:
		satisfaction -= 0.15
	satisfaction = clampf(satisfaction, 0.0, 1.0)

	result.accepted = true
	result.pay = snappedf(price_per_kg * weight_kg, 0.01)
	result.satisfaction = satisfaction
	if satisfaction >= 0.85:
		result.tip = snappedf(result.pay * b.tip_fraction, 0.01)
		result.reputation = b.rep_happy
	elif satisfaction >= 0.6:
		result.reputation = b.rep_ok
	else:
		result.reputation = 0.0
	return result


## Fase 19: lo que vale el pescado que queda (al precio de la zona; el dañado no vale nada).
static func stock_value(fish_list: Array) -> float:
	var total := 0.0
	for f in fish_list:
		var fish := f as FishItem
		if fish and fish.get_quality() != Quality.BAD:
			total += fish.weight_kg * GameState.get_reference_price(fish.species.id)
	return snappedf(total, 0.01)


## Escoge un índice al azar según pesos relativos.
static func weighted_index(weights: Array) -> int:
	var total := 0.0
	for w in weights:
		total += float(w)
	var roll := randf() * total
	for i in weights.size():
		roll -= float(weights[i])
		if roll <= 0.0:
			return i
	return weights.size() - 1
