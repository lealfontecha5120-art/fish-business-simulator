class_name PlantSim
extends RefCounted
## Simulador de la planta del segundo acto (Fase 13): días en la finca sobre el modelo de verdad (Plant), con un
## jugador sencillo que primero hace todo a mano, contrata operarios apenas puede, ayuda donde no da abasto y compra
## lo que más rinde (la mejora del cuello de botella, el valor de la caja o la puerta de la línea siguiente). Mide
## el ritmo de la primera hora y la ganancia por día (tools/plant_report.gd escribe docs/balance/TYCOON.md).
## Fase 14: ahorra para la etapa siguiente cuando ya abrió las líneas de la suya, y compra el surtidor (cuando los
## camiones no dan abasto), la marca, el jefe de planta y el laboratorio. Los pedidos, la subasta, los grados, los
## subproductos y la inspección los pone el modelo como en el juego.

var plant: Plant
var balance: PlantBalance
var money := 0.0
## Remesa de las pescaderías por noche y premios de misión (se suman como en el juego: medio día o el mínimo).
var remittance := 0.0
## Qué parte del tiempo trabaja de verdad el jugador (el resto camina o mira): 1 = sin perder tiempo.
var skill := 0.7
var day_seconds := 600.0
## Segundos desde que llegó a la finca (sumando solo el tiempo de juego de los días).
var time := 0.0
var day := 0
## Lo que pasó: [{"t": segundos, "what": texto, "cost": dólares}].
var log: Array[Dictionary] = []
## Ganancia de cada día: {"day", "sales", "wages", "spent", "boxes", "money"}.
var days: Array[Dictionary] = []
var first_box_time := -1.0
var first_sale_time := -1.0
var line2_time := -1.0
## Mayor precio pagado por una mejora antes de abrir la línea 2, en cajas de la línea 1.
var max_boxes_before_line2 := 0.0
## Fase 14: cuándo se compró cada etapa y se abrió cada línea, y lo de la empresa (segundos desde la llegada).
var stage_times := {}
var line_times := {}
var company_times := {}
var contracts_done := 0
## La caja más cara vendida y el mejor día (para ver que los números no se vuelvan absurdos).
var best_day := 0.0
## Fase 15: lo ganado por la empresa (para los socios), cuándo se llegó al final y lo ganado al comprar el complejo.
var earned := 0.0
var final_time := -1.0
var earned_at_complejo := -1.0
## Lo ganado hasta el día del final (para los socios de una segunda partida que vendió ahí).
var earned_at_final := -1.0
var _today := {}
var _next_purchase_check := 0.0
var _machine_cooldown := 0.0


func _init(start_money: float, remittance_per_day := 0.0, player_skill := 0.7, start_partners := 0) -> void:
	balance = GameState.plant_balance
	plant = Plant.create(balance, GameState.lines_data)
	# Fase 15: una segunda partida después de vender la empresa empieza con sus socios.
	plant.partners = start_partners
	plant.sold.connect(_on_sold)
	plant.byproducts_sold.connect(func(v: float) -> void:
		money += v
		_today["sales"] = float(_today.get("sales", 0.0)) + v)
	plant.contract_done.connect(func(_c: Dictionary) -> void: contracts_done += 1)
	money = start_money
	remittance = remittance_per_day
	skill = player_skill


func _on_sold(amount: float, boxes: int) -> void:
	money += amount
	_today["sales"] = float(_today.get("sales", 0.0)) + amount
	_today["boxes"] = int(_today.get("boxes", 0)) + boxes
	if first_sale_time < 0.0:
		first_sale_time = time


func run_days(n: int, step := 0.2) -> void:
	for i in n:
		_run_day(step)


func _run_day(step: float) -> void:
	day += 1
	_today = {"day": day, "sales": 0.0, "wages": 0.0, "spent": 0.0, "boxes": 0}
	# El día del juego (la finca llega hacia el día 55): la subasta, el pedido y la inspección salen de él.
	plant.start_day(day + 55)
	# Fase 15: las temporadas de la planta, como en el juego.
	plant.season = GameState.plant_season_effects(day + 55)
	var wages := plant.daily_wages()
	money -= wages
	_today["wages"] = wages
	var t := 0.0
	while t < day_seconds:
		_player(step)
		plant.tick(step)
		if first_box_time < 0.0 and plant.boxes_made_total() > 0:
			first_box_time = time
		if time >= _next_purchase_check:
			_next_purchase_check = time + 5.0
			_shop()
		t += step
		time += step
	plant.end_day()
	plant.inspection_result()
	money += remittance
	_today["money"] = money
	var profit := float(_today["sales"]) - float(_today["wages"])
	best_day = maxf(best_day, profit)
	if profit > 0.0:
		earned += profit
	if final_time < 0.0 and plant.stage >= balance.stage_prices.size() and plant.routes.size() >= Plant.ROUTES.size() \
			and profit >= balance.final_day_profit:
		final_time = time
		earned_at_final = earned
	days.append(_today.duplicate())


## El jugador trabaja a mano la estación sin operario más adelantada que tenga algo (lleva la bandeja hasta la caja,
## como dice el objetivo); con todo atendido, ayuda en la que no da abasto (a mano o con el minijuego de la máquina).
func _player(step: float) -> void:
	_machine_cooldown = maxf(_machine_cooldown - step, 0.0)
	for li in plant.lines.size():
		if not plant.lines[li].open:
			continue
		for si in range(plant.lines[li].stations.size() - 1, -1, -1):
			var st: Plant.Station = plant.lines[li].stations[si]
			if not st.machine and not st.operator and plant.can_work(li, si):
				plant.work(li, si, step * skill)
				return
	for li in plant.lines.size():
		var slow := plant.slow_station(li)
		if slow < 0:
			continue
		if plant.lines[li].stations[slow].machine:
			# Un acierto cada tanto (el jugador acierta la mitad de las veces y espera entre intentos).
			if _machine_cooldown <= 0.0 and plant.machine_ready(li):
				_machine_cooldown = balance.manual_seconds / maxf(skill, 0.1)
				if randf() < 0.5 * skill + 0.2:
					plant.machine_hit(li)
		elif plant.can_work(li, slow):
			plant.work(li, slow, step * skill)
		return
	# En la primera caja, la máquina: el jugador la ayuda con el minijuego mientras espera.
	if plant.boxes_made_total() == 0 and _machine_cooldown <= 0.0 and plant.machine_ready(0):
		_machine_cooldown = balance.manual_seconds / maxf(skill, 0.1)
		if randf() < 0.5 * skill + 0.2:
			plant.machine_hit(0)


## Compra mientras alcance: operarios, la puerta siguiente, la mejora del freno de ahora y el valor de la caja.
func _shop() -> void:
	for i in 20:
		var choice := _best_purchase()
		if choice.is_empty() or money < float(choice["cost"]):
			return
		money -= float(choice["cost"])
		_today["spent"] = float(_today.get("spent", 0.0)) + float(choice["cost"])
		match str(choice["kind"]):
			"hire":
				plant.hire(choice["line"], choice["station"])
			"door":
				plant.open_line(choice["line"])
				line_times[int(choice["line"])] = time
				if line2_time < 0.0:
					line2_time = time
			"stage":
				plant.buy_stage()
				stage_times[plant.stage] = time
				if plant.stage == 4:
					earned_at_complejo = earned
			"company":
				plant.apply_company(choice["what"])
				if not company_times.has(choice["what"]):
					company_times[choice["what"]] = time
			"trucks":
				plant.truck_level += 1
			_:
				plant.apply_upgrade(choice["line"], choice["kind"])
		if line2_time < 0.0 and not str(choice["kind"]) in ["hire", "door", "stage", "company"]:
			max_boxes_before_line2 = maxf(max_boxes_before_line2, float(choice["cost"]) / plant.box_profit(0))
		log.append({"t": time, "what": choice["label"], "cost": choice["cost"]})


func _best_purchase() -> Dictionary:
	# 1. Operarios para las estaciones que ya se hicieron a mano (el más barato primero).
	for li in plant.lines.size():
		if not plant.lines[li].open:
			continue
		for si in plant.lines[li].stations.size():
			if plant.hire_problem(li, si) == "":
				return {"kind": "hire", "line": li, "station": si, "cost": plant.hire_cost(li), "label": "operario L%d E%d" % [li + 1, si + 1]}
	# 2. La puerta de la línea siguiente, si alcanza; si las líneas de esta etapa ya están abiertas, la etapa siguiente.
	var door := plant.next_door()
	if door >= 0 and money >= plant.lines[door].data.door_cost():
		return {"kind": "door", "line": door, "cost": plant.lines[door].data.door_cost(), "label": "puerta L%d" % (door + 1)}
	var next_stage := plant.next_stage() if door < 0 else -1
	if next_stage > 0 and money >= plant.stage_price(next_stage):
		return {"kind": "stage", "cost": plant.stage_price(next_stage), "label": "etapa %d" % next_stage}
	# El jefe de planta apenas se puede (los operarios ×1,5 en todas las líneas).
	if plant.company_problem("manager") == "" and money >= plant.company_cost("manager"):
		return {"kind": "company", "what": "manager", "cost": plant.company_cost("manager"), "label": "jefe de planta"}
	# 3. Lo que frena: el cuarto frío lleno (camiones o cuarto frío) o la estación más lenta.
	var options: Array[Dictionary] = []
	for li in plant.lines.size():
		if not plant.lines[li].open:
			continue
		if plant.cold_full(li) or plant.lines[li].cold_full_seconds > 10.0:
			if not plant.trucks_maxed():
				options.append({"kind": "trucks", "line": li, "cost": plant.trucks_cost(), "label": "camiones"})
			if not plant.is_maxed(li, "cold"):
				options.append({"kind": "cold", "line": li, "cost": plant.upgrade_cost(li, "cold"), "label": "cuarto frío L%d" % (li + 1)})
		var slow := plant.slow_station(li)
		if slow >= 0:
			var kind := "machine" if plant.lines[li].stations[slow].machine else "operators"
			if not plant.is_maxed(li, kind):
				options.append({"kind": kind, "line": li, "cost": plant.upgrade_cost(li, kind), "label": "%s L%d" % [kind, li + 1]})
		options.append({"kind": "value", "line": li, "cost": plant.upgrade_cost(li, "value"), "label": "valor L%d" % (li + 1)})
	# Fase 14: el surtidor cuando los camiones no dan abasto; la marca y el laboratorio cuando se pueden.
	var trucks_short := false
	for li in plant.lines.size():
		trucks_short = trucks_short or (plant.lines[li].open and (plant.cold_full(li) or plant.lines[li].cold_full_seconds > 10.0))
	if trucks_short and plant.company_problem("forklift") == "":
		options.append({"kind": "company", "what": "forklift", "cost": plant.company_cost("forklift"), "label": "surtidor"})
	var company: Array[String] = ["brand", "packing", "automation", "cold", "boat", "cage"]
	for r: Dictionary in Plant.ROUTES:
		company.append("route:" + str(r["id"]))
		company.append("ship:" + str(r["id"]))
	for what in company:
		if plant.company_problem(what) == "":
			options.append({"kind": "company", "what": what, "cost": plant.company_cost(what), "label": what})
	options.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["cost"]) < float(b["cost"]))
	# Ahorra para la puerta (o la etapa) si la próxima mejora cuesta más que lo que falta para abrirla.
	var goal := plant.lines[door].data.door_cost() if door >= 0 else (plant.stage_price(next_stage) if next_stage > 0 else -1.0)
	# Fase 19 (P-12): con la exportadora, el final pide las tres rutas: ahorra para la siguiente como para una etapa.
	if goal < 0.0 and plant.stage >= balance.stage_prices.size() and plant.routes.size() < Plant.ROUTES.size():
		for r: Dictionary in Plant.ROUTES:
			var what := "route:" + str(r["id"])
			if not plant.routes.has(str(r["id"])) and plant.company_problem(what) == "":
				# Como para una puerta: si alcanza, la compra; si no, sigue comprando lo que cuesta menos de lo que falta.
				goal = plant.company_cost(what)
				if money >= goal:
					return {"kind": "company", "what": what, "cost": goal, "label": what}
				break
	if goal > 0.0 and not options.is_empty():
		var missing := goal - money
		# Fase 15: para la flota y la exportadora (muy caras) ahorra de verdad: solo compras chicas mientras junta.
		var limit := missing * (0.2 if next_stage >= 5 else 1.0)
		if float(options[0]["cost"]) > limit:
			return {}
	return options[0] if not options.is_empty() else {}


## Compras en los primeros `minutes` minutos y el mayor rato sin comprar nada en ese tramo (en minutos).
func purchases_in(minutes: float) -> Dictionary:
	var count := 0
	var last := 0.0
	var gap := 0.0
	for e in log:
		var t := float(e["t"])
		if t > minutes * 60.0:
			break
		count += 1
		gap = maxf(gap, t - last)
		last = t
	gap = maxf(gap, minutes * 60.0 - last)
	return {"count": count, "max_gap_min": gap / 60.0}
