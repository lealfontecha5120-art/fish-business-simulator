class_name PlantSim
extends RefCounted
## Simulador de la planta del segundo acto (Fase 13): días en la finca sobre el modelo de verdad (Plant), con un
## jugador sencillo que primero hace todo a mano, contrata operarios apenas puede, ayuda donde no da abasto y compra
## lo que más rinde (la mejora del cuello de botella, el valor de la caja o la puerta de la línea siguiente). Mide
## el ritmo de la primera hora y la ganancia por día (tools/plant_report.gd escribe docs/balance/TYCOON.md).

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
var _today := {}
var _next_purchase_check := 0.0
var _machine_cooldown := 0.0


func _init(start_money: float, remittance_per_day := 0.0, player_skill := 0.7) -> void:
	balance = GameState.plant_balance
	plant = Plant.create(balance, GameState.lines_data)
	plant.sold.connect(_on_sold)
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
	plant.start_day()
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
	money += remittance
	_today["money"] = money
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
				if line2_time < 0.0:
					line2_time = time
			"trucks":
				plant.truck_level += 1
			_:
				plant.apply_upgrade(choice["line"], choice["kind"])
		if line2_time < 0.0 and str(choice["kind"]) != "hire" and str(choice["kind"]) != "door":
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
	# 2. La puerta de la línea siguiente, si alcanza.
	var door := plant.next_door()
	if door >= 0 and money >= plant.lines[door].data.door_cost():
		return {"kind": "door", "line": door, "cost": plant.lines[door].data.door_cost(), "label": "puerta L%d" % (door + 1)}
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
	options.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["cost"]) < float(b["cost"]))
	# Ahorra para la puerta si la próxima mejora cuesta más que lo que falta para abrirla.
	if door >= 0 and not options.is_empty():
		var missing := plant.lines[door].data.door_cost() - money
		if float(options[0]["cost"]) > missing:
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
