extends Node
## Estima cuánto tarda una partida completa: simula muchas partidas de un "jugador normal"
## (7 s por pescado) y anota el día en que llega a cada meta. Escribe
## docs/balance/PARTIDA_COMPLETA.md.
## Uso: godot --headless --path . res://tools/campaign_report.tscn -- [partidas]
##
## Supuestos (simplificados, para comparar cambios de balance, no para predecir exacto):
## - Días en la calle: el mismo simulador de economía del juego (EconomySim).
## - Renovar: el jugador trabaja todo el día en el local; cada objeto toma su tiempo más
##   3 s de caminar; se cobran los materiales y se reciben los pagos por tarea.
## - Pescadería: un día en la pescadería se simula como un día en el barrio con las
##   ventajas del local (más interés por la decoración, precio tolerado más alto) y sus costos
##   (servicios y sueldos). El ayudante equivale a atender el doble de rápido; los domicilios
##   suman lo medido con el robot.
## - Temporadas (Semana Santa, Feria): más gente, precios algo más altos esos días y los
##   precios del mayorista de cada temporada (por ejemplo, Semana Santa los sube).
## - Compras en orden: mejoras básicas (nivel 2), plaza, local, muebles, el resto de mejoras,
##   empleados, casa, Girón, Floridablanca y Noruega (cada una cuando alcanza el dinero y la
##   reputación, dejando una reserva).

const OUTPUT := "res://docs/balance/PARTIDA_COMPLETA.md"
const MAX_DAYS := 220
const MINUTES_PER_DAY := 11.0
const PLAYER_SECONDS := 7.0
const LOCAL_ID := "local_esperanza"
const HOME_ID := "casa_esperanza"
const FURNISH_COST := 590.0
const SHOP_DECOR_POINTS := 6
## Ganancia extra por día con domiciliario (medida con el robot: 4–5 domicilios).
const DELIVERY_PROFIT := 28.0

const MILESTONES: Array[String] = ["plaza", "local", "renovated", "shop", "assistant", "courier", "home",
	"giron", "floridablanca", "noruega"]
const MILESTONE_NAMES := {
	"plaza": "Permiso de la plaza", "local": "Compra el local abandonado", "renovated": "Local renovado",
	"shop": "Abre la pescadería", "assistant": "Contrata al ayudante", "courier": "Contrata al domiciliario",
	"home": "Compra la casa", "giron": "Permiso de Girón", "floridablanca": "Permiso de Floridablanca",
	"noruega": "Llega a Noruega",
}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var runs: int = int(args[0]) if args.size() > 0 else 20
	var results := {}
	for m in MILESTONES:
		results[m] = []
	var finals := []
	for i in runs:
		var r := simulate_campaign()
		for m in MILESTONES:
			if r.has(m):
				(results[m] as Array).append(r[m])
		finals.append(r)
	_write(results, runs, finals)
	get_tree().quit()


func simulate_campaign() -> Dictionary:
	var b := GameState.balance
	var sim := EconomySim.new(PLAYER_SECONDS)
	var state := {"money": b.starting_money, "reputation": b.starting_reputation, "stock": {}, "tools": {}}
	var reached := {}
	var local := GameState.get_local(LOCAL_ID)
	var renovation_days_left := 0
	var shop_ready := false
	var assistant := false
	var courier := false
	var zones := ["barrio"]
	for day in range(1, MAX_DAYS + 1):
		var weather := Economy.weighted_index(b.weather_weights)
		var weekday := (day - 1) % 7
		if renovation_days_left > 0:
			renovation_days_left -= 1
			if renovation_days_left == 0:
				state.money += _renovation_rewards(local)
				reached["renovated"] = day
		elif shop_ready:
			var base_shop := _shop_zone(assistant, courier)
			var shop_zone := _with_season(base_shop, day)
			var shop_sim := EconomySim.new(PLAYER_SECONDS * (0.5 if assistant else 1.0))
			shop_sim.simulate_day(shop_zone, weather, weekday, state, _season_on(base_shop, day))
			if courier:
				state.money += DELIVERY_PROFIT
		else:
			var street := GameState.get_zone(_best_street_zone(zones))
			sim.simulate_day(_with_season(street, day), weather, weekday, state, _season_on(street, day))
		_buy_things(day, state, reached, zones, local)
		if reached.has("local") and not reached.has("renovated") and renovation_days_left == 0 and not reached.has("renovation_started"):
			if state.money >= _material_cost(local) + EconomySim.RESERVE:
				state.money -= _material_cost(local)
				renovation_days_left = _renovation_days(local)
				reached["renovation_started"] = day
		if reached.has("renovated") and not shop_ready and state.money >= FURNISH_COST + EconomySim.RESERVE:
			state.money -= FURNISH_COST
			shop_ready = true
			reached["shop"] = day + 1
		if shop_ready and not assistant and state.reputation >= GameState.get_employee("ayudante").required_reputation \
				and state.money >= GameState.get_employee("ayudante").hire_cost + 100.0:
			state.money -= GameState.get_employee("ayudante").hire_cost
			assistant = true
			reached["assistant"] = day
		if shop_ready and not courier and state.reputation >= GameState.get_employee("repartidor").required_reputation \
				and state.money >= GameState.get_employee("repartidor").hire_cost + 100.0:
			state.money -= GameState.get_employee("repartidor").hire_cost
			courier = true
			reached["courier"] = day
		if reached.has("noruega"):
			break
	reached["final_money"] = state.money
	reached["final_reputation"] = state.reputation
	return reached


func _buy_things(day: int, state: Dictionary, reached: Dictionary, zones: Array, local: LocalData) -> void:
	# Mejoras de herramientas (mismo orden que el simulador de economía)
	for step in EconomySim.UPGRADE_PLAN:
		var tool := GameState.get_tool(step[0], step[1])
		var levels: Dictionary = state.tools
		if tool == null or int(levels.get(step[0], 1)) >= step[1]:
			continue
		if int(levels.get(step[0], 1)) != step[1] - 1:
			break
		# Estrategia: hasta abrir la pescadería solo compra las mejoras básicas (nivel 2) y ahorra
		# para el local, los materiales y los muebles.
		if step[1] > 2 and not reached.has("shop"):
			break
		if state.reputation < tool.required_reputation or state.money < tool.price + EconomySim.RESERVE:
			break
		if tool.requires_zone != "" and not zones.has(tool.requires_zone):
			break
		state.money -= tool.price
		levels[step[0]] = step[1]
	_try_zone("plaza", day, state, reached, zones, 0.0)
	if not reached.has("local") and state.reputation >= local.required_reputation \
			and state.money >= local.price + _material_cost(local) + EconomySim.RESERVE:
		state.money -= local.price
		reached["local"] = day
	var home := GameState.get_local(HOME_ID)
	if reached.has("shop") and not reached.has("home") and state.reputation >= home.required_reputation \
			and state.money >= home.price + 200.0:
		state.money -= home.price + 120.0
		reached["home"] = day
	if reached.has("home"):
		_try_zone("giron", day, state, reached, zones, 300.0)
		_try_zone("floridablanca", day, state, reached, zones, 300.0)
		_try_zone("noruega", day, state, reached, zones, 300.0)


func _try_zone(id: String, day: int, state: Dictionary, reached: Dictionary, zones: Array, extra_reserve: float) -> void:
	var z := GameState.get_zone(id)
	if zones.has(id) or state.reputation < z.unlock_reputation or state.money < z.unlock_cost + EconomySim.RESERVE + extra_reserve:
		return
	state.money -= z.unlock_cost
	zones.append(id)
	reached[id] = day


func _best_street_zone(zones: Array) -> String:
	for id in ["floridablanca", "giron", "plaza", "barrio"]:
		if zones.has(id):
			return id
	return "barrio"


## La temporada de ese día en la región de la zona (o null).
func _season_on(zone: ZoneData, day: int) -> SeasonData:
	for season in GameState.seasons:
		if season.region == zone.region and season.is_active_on(day):
			return season
	return null


## La zona con los efectos de la temporada de ese día (más gente y precios algo más altos).
func _with_season(zone: ZoneData, day: int) -> ZoneData:
	for season in GameState.seasons:
		if season.region == zone.region and season.is_active_on(day):
			var z := zone.duplicate() as ZoneData
			z.passersby_per_hour *= season.demand_multiplier
			z.price_level *= season.price_tolerance_multiplier
			z.tourist_bus_chance = minf(z.tourist_bus_chance * season.tourist_bus_multiplier, 1.0)
			return z
	return zone


## Un día de pescadería como una "zona" con las ventajas y costos del local.
func _shop_zone(assistant: bool, courier: bool) -> ZoneData:
	var b := GameState.balance
	var z := GameState.get_zone("barrio").duplicate() as ZoneData
	z.base_interest = b.shop_interest * (1.0 + SHOP_DECOR_POINTS * b.shop_attraction_per_point)
	z.price_level *= b.shop_price_tolerance + SHOP_DECOR_POINTS * b.shop_price_tolerance_per_decor
	var wages := 0.0
	if assistant:
		wages += GameState.get_employee("ayudante").wage_per_day
	if courier:
		wages += GameState.get_employee("repartidor").wage_per_day
	z.daily_cost = GameState.get_local(LOCAL_ID).utilities_per_day + wages
	return z


func _material_cost(local: LocalData) -> float:
	var total := 0.0
	for task in local.task_counts:
		total += float(local.task_counts[task]) * float(local.material_costs.get(task, 0.0))
	return total


func _renovation_rewards(local: LocalData) -> float:
	var total := 0.0
	for task in local.task_rewards:
		total += float(local.task_rewards[task])
	return total


## Días de trabajo para renovar todo (cada objeto: su tiempo + 3 s de caminar; minijuegos 12 s).
func _renovation_days(local: LocalData) -> int:
	var seconds := 0.0
	for task in local.task_counts:
		var per_object := float(local.task_seconds.get(task, 12.0 if task in ["pipe", "electric"] else 2.0))
		seconds += float(local.task_counts[task]) * (per_object + 3.0)
	var day_seconds := (GameState.balance.day_end_hour - GameState.balance.day_start_hour) * GameState.balance.real_seconds_per_game_hour
	return maxi(1, ceili(seconds / day_seconds))


func _write(results: Dictionary, runs: int, finals: Array) -> void:
	var lines: PackedStringArray = []
	lines.append("# Partida completa: cuánto tarda cada meta (simulado)")
	lines.append("")
	lines.append("Generado automáticamente por `tools/campaign_report.tscn` (%d partidas de un jugador normal, 7 s por pescado)." % runs)
	lines.append("Cada día de juego cuenta como %d minutos (10 de juego + 1 del resumen). Los supuestos están al principio de `tools/campaign_report.gd`." % int(MINUTES_PER_DAY))
	lines.append("No editar a mano: se vuelve a generar después de cada cambio de balance.")
	lines.append("")
	lines.append("| Meta | Día (mediana) | Rango de días | Horas de juego (mediana) | Partidas que llegan |")
	lines.append("|---|---|---|---|---|")
	for m in MILESTONES:
		var days: Array = results[m]
		if days.is_empty():
			lines.append("| %s | — | — | — | 0 de %d |" % [MILESTONE_NAMES[m], runs])
			continue
		days.sort()
		var median: int = days[days.size() / 2]
		lines.append("| %s | %d | %d–%d | %.1f h | %d de %d |" % [MILESTONE_NAMES[m], median, days[0], days[-1],
			median * MINUTES_PER_DAY / 60.0, days.size(), runs])
	lines.append("")
	var file := FileAccess.open(OUTPUT, FileAccess.WRITE)
	file.store_string("\n".join(lines) + "\n")
	file.close()
	print("\n".join(lines))
