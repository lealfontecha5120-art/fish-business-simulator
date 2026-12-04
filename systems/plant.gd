class_name Plant
extends RefCounted
## La planta del segundo acto (Fase 13): las líneas con sus cinco estaciones, las bandejas que viajan por la banda,
## el cuarto frío de cada línea y el camión que se lleva las cajas. Es solo el modelo: no dibuja nada. La escena de
## la finca (world/tycoon/plant_site.gd) lo muestra y lo avanza; las pruebas, el robot y el simulador
## (tools/plant_sim.gd) lo usan sin escena. GameState lo guarda con to_dict() y lo lee con from_dict().
##
## Cada bandeja es la tanda de una caja (D-266): {"fresh": frescura de 0 a 100, "bonus": lo que suma el minijuego}.
## Las estaciones se trabajan en orden; la máquina de la línea trabaja sola, las demás las hace el jugador a mano
## (work) o un operario. Si una estación no da abasto, las bandejas se acumulan en su fila (hasta tray_queue) y
## las de antes esperan. El cuello de botella que dicen los letreros y el resumen se calcula por la velocidad de
## cada estación (slow_station): las filas tardan minutos en llenarse y la de la recepción siempre está llena
## (el mayorista la rellena), así que mirarlas avisaba tarde y señalaba la recepción (D-271).

## El camión salió con `boxes` cajas que pagaron `amount` en total.
signal sold(amount: float, boxes: int)
## Salió una caja de la línea al cuarto frío.
signal box_made(line: int)
## Una estación terminó una bandeja (a mano, con un operario o la máquina).
signal tray_done(line: int, station: int)
## Se vendió lo del tanque de subproductos (Fase 14): aceite de hígado, huevas, piel, harina...
signal byproducts_sold(amount: float)
## Fase 14: se cumplió el pedido del día.
signal contract_done(contract: Dictionary)
## Fase 14: una casilla nueva de la libreta (especie y grado, o máquina).
signal notebook_entry(key: String)

const UPGRADES: Array[String] = ["value", "operators", "machine", "cold"]
## Segundos del día con el cuarto frío lleno desde los que el resumen dice que eso frenó la línea.
const COLD_FULL_SECONDS := 30.0
## Fase 15: las rutas de la exportadora: a qué mercado va, de qué línea, cuánto más paga y qué frescura pide (Japón
## compra el salmón de calidad sushi: muy fresco).
const ROUTES: Array[Dictionary] = [
	{"id": "japan", "line": "salmon", "mult": 1.6, "min_fresh": 90.0, "name_key": "ROUTE_JAPAN"},
	{"id": "spain", "line": "bacalao", "mult": 1.5, "min_fresh": 0.0, "name_key": "ROUTE_SPAIN"},
	{"id": "usa", "line": "cangrejo_real", "mult": 1.4, "min_fresh": 0.0, "name_key": "ROUTE_USA"},
]
enum Truck { PARKED, LOADING, AWAY }


class Station:
	var machine := false
	## Segundos por bandeja a 1×.
	var seconds := 10.0
	## Bandejas esperando en fila (la primera es la siguiente).
	var queue: Array[Dictionary] = []
	## La bandeja que se trabaja ({} = ninguna) y cuánto va (0 a 1).
	var tray := {}
	var progress := 0.0
	## Terminó la bandeja, pero la estación siguiente (o el cuarto frío) no tiene lugar.
	var finished := false
	var operator := false
	## El jugador la hizo una vez a mano: ya se la puede enseñar a un operario (D-270).
	var learned := false

	func busy() -> bool:
		return not tray.is_empty()


class Line:
	var data: LineData
	var open := false
	var levels := {"value": 0, "operators": 0, "machine": 0, "cold": 0}
	var stations: Array[Station] = []
	## Cajas en el cuarto frío: {"base": lo que paga con frescura completa, "fresh": frescura}.
	var cold: Array[Dictionary] = []
	var supply_timer := 0.0
	var boxes_total := 0
	## Hoy: cajas hechas, lo que pagaron las vendidas y segundos con el cuarto frío lleno.
	var today_boxes := 0
	var today_sold := 0
	var today_sales := 0.0
	var cold_full_seconds := 0.0


var balance: PlantBalance
var lines: Array[Line] = []
var truck_level := 0
var truck_state := Truck.PARKED
## Cargando: segundos desde la última caja; fuera: segundos que faltan para volver.
var truck_timer := 0.0
var truck_boxes: Array[Dictionary] = []
var _truck_idle := 0.0
## Ventas del día por camión (para el resumen).
var today_trips := 0
## Número de la próxima bandeja (cada una tiene el suyo, "id", para que el dibujo la siga por la banda).
var _next_tray_id := 1
## Fase 14: etapas compradas (1 = el galpón de la finca; 2 = la nave; 3 = la planta con muelle; 4 = el complejo).
var stage := 1
## Fase 14: lo que vale lo juntado en el tanque de subproductos (se vende solo al terminar el día).
var byproduct_tank := 0.0
var today_byproducts := 0.0
## Fase 14: grados del pescado (0 normal, 1 de primera, 2 ejemplar trofeo), al azar con este generador.
var rng := RandomNumberGenerator.new()
## Fase 14: lo que paga hoy cada línea por la subasta del puerto (1 = como siempre; desde la nave).
var market: Array[float] = []
## Fase 14: el pedido de hoy ({} = ninguno): {"line", "need", "done", "mult", "min_fresh", "kind"}.
var contract := {}
## Fase 14: personal de la planta (el surtidor con su montacargas y el jefe de planta) y la marca.
var forklift := false
var forklift_level := 0
var manager := false
var brand_level := 0
## Fase 14: el laboratorio (I+D): nivel de cada investigación.
var research := {"cold": 0, "packing": 0, "automation": 0}
## Fase 14: días que quedan con el sello de calidad (+10 % al precio) y si hoy viene la inspección.
var seal_days := 0
var inspection_today := false
var _today_fresh_sum := 0.0
var _today_fresh_count := 0
## Fase 14: la libreta (casillas descubiertas: "especie:grado" y "machine:<línea>").
var notebook := {}
## Fase 14: cajas de cada grado vendidas hoy (para el resumen).
var today_grades: Array[int] = [0, 0, 0]
## Fase 15: los barcos propios (la flota), las jaulas del fiordo, las rutas de exportación compradas (id → barcos de
## carga de más), los socios (por vender la empresa) y la temporada de hoy en la planta ({"id", "lines": {id de la
## línea: ×}, "trucks": ×}; la pone GameState al empezar el día).
var boats := 0
var cages := 0
var routes := {}
var partners := 0
var season := {}
## Hoy: cuántas cajas de cada línea llevaron el premio de la flota (la cuota) y cuántas llevó cada ruta.
var today_quota := {}
var today_export := {}
var today_exported_sales := 0.0


## Una planta nueva: la primera línea abierta (con su primera bandeja esperando en la recepción) y las demás
## cerradas detrás de su puerta.
static func create(plant_balance: PlantBalance, datas: Array[LineData]) -> Plant:
	var p := Plant.new()
	p.balance = plant_balance
	for d in datas:
		var line := Line.new()
		line.data = d
		line.open = d.door_boxes <= 0
		for i in d.station_count():
			var st := Station.new()
			st.machine = i == d.machine_station
			st.seconds = maxf(d.station_seconds[i] if i < d.station_seconds.size() else 10.0, 0.5)
			line.stations.append(st)
		if line.open and not line.stations.is_empty():
			line.stations[0].queue.append(p._new_tray())
			# La máquina de una línea abierta desde el principio ya está en la libreta (sin premio).
			p.notebook["machine:" + d.id] = true
		p.lines.append(line)
	return p


func _new_tray() -> Dictionary:
	_next_tray_id += 1
	return {"id": _next_tray_id, "fresh": 100.0, "bonus": 0.0, "grade": _roll_grade()}


## Fase 14: el grado de una bandeja nueva (de primera o ejemplar trofeo, a veces; solo desde la nave).
func _roll_grade() -> int:
	if stage < 2 or balance == null:
		return 0
	var r := rng.randf()
	if r < balance.grade_trophy_chance:
		return 2
	if r < balance.grade_trophy_chance + balance.grade_prime_chance:
		return 1
	return 0


func grade_mult(grade: int) -> float:
	match grade:
		1:
			return balance.grade_prime_mult
		2:
			return balance.grade_trophy_mult
	return 1.0


# --- Avanzar el tiempo ---------------------------------------------------

func tick(delta: float) -> void:
	if delta <= 0.0:
		return
	for i in lines.size():
		if lines[i].open:
			_tick_line(i, delta)
	_tick_truck(delta)


func _tick_line(li: int, delta: float) -> void:
	var line := lines[li]
	var first := line.stations[0]
	if first.queue.size() < balance.tray_queue:
		line.supply_timer += delta
		if line.supply_timer >= balance.supply_seconds:
			line.supply_timer = 0.0
			first.queue.append(_new_tray())
	else:
		line.supply_timer = 0.0
	var last := line.stations.size() - 1
	# De la última a la primera: lo que avanza deja lugar a lo de atrás en el mismo cuadro.
	for si in range(last, -1, -1):
		var st := line.stations[si]
		if st.finished:
			_push(li, si)
		_pull(st)
		if st.busy() and not st.finished:
			var rate := station_rate(li, si)
			if rate > 0.0:
				st.progress += rate * delta
				if st.progress >= 1.0:
					_finish(li, si)
		var decay := balance.band_decay_per_second * delta * cold_decay_mult()
		for tray in st.queue:
			tray["fresh"] = maxf(float(tray["fresh"]) - decay, 0.0)
		if st.busy():
			st.tray["fresh"] = maxf(float(st.tray["fresh"]) - decay, 0.0)
	for box in line.cold:
		box["fresh"] = maxf(float(box["fresh"]) - balance.cold_decay_per_second * delta * cold_decay_mult(), 0.0)
	if line.cold.size() >= cold_capacity(li):
		line.cold_full_seconds += delta


func _pull(st: Station) -> void:
	if not st.busy() and not st.queue.is_empty():
		st.tray = st.queue.pop_front()
		st.progress = 0.0
		st.finished = false


func _finish(li: int, si: int) -> void:
	var st := lines[li].stations[si]
	st.progress = 1.0
	st.finished = true
	tray_done.emit(li, si)
	_push(li, si)


## Pasa la bandeja terminada a la fila de la estación siguiente (o, en la última, una caja al cuarto frío).
## Devuelve false si no hay lugar.
func _push(li: int, si: int) -> bool:
	var line := lines[li]
	var st := line.stations[si]
	if si == line.stations.size() - 1:
		if line.cold.size() >= cold_capacity(li):
			return false
		var base := box_base(li, st.tray)
		line.cold.append({"base": base, "fresh": float(st.tray.get("fresh", 100.0)), "grade": int(st.tray.get("grade", 0))})
		byproduct_tank += base * line.data.byproduct_share
		line.today_boxes += 1
		line.boxes_total += 1
		st.tray = {}
		st.progress = 0.0
		st.finished = false
		box_made.emit(li)
	else:
		var next := line.stations[si + 1]
		if next.queue.size() >= balance.tray_queue:
			return false
		next.queue.append(st.tray)
		st.tray = {}
		st.progress = 0.0
		st.finished = false
	_pull(st)
	return true


# --- El jugador ----------------------------------------------------------

## ¿Hay algo para hacer a mano en esta estación? (la máquina no: se ayuda con su minijuego).
func can_work(li: int, si: int) -> bool:
	if not _valid(li, si) or not lines[li].open:
		return false
	var st := lines[li].stations[si]
	return not st.machine and not st.finished and (st.busy() or not st.queue.is_empty())


## Trabajo a mano (mantener pulsado): `delta` segundos con las herramientas que multiplican por `mult`.
## Devuelve true si con esto se terminó una bandeja.
func work(li: int, si: int, delta: float, mult := 1.0) -> bool:
	if not can_work(li, si):
		return false
	var st := lines[li].stations[si]
	_pull(st)
	st.progress += delta * maxf(mult, 0.1) / maxf(balance.manual_seconds, 0.1)
	if st.progress < 1.0:
		return false
	st.learned = true
	_finish(li, si)
	return true


## ¿La máquina tiene una bandeja a medias? (entonces el minijuego sirve).
func machine_ready(li: int) -> bool:
	if li < 0 or li >= lines.size() or not lines[li].open:
		return false
	var st := lines[li].stations[lines[li].data.machine_station]
	return st.busy() and not st.finished


## Un acierto en el minijuego: la bandeja de la máquina se termina ya y su caja vale más. Fallar no quita nada.
func machine_hit(li: int) -> bool:
	if not machine_ready(li):
		return false
	var si := lines[li].data.machine_station
	lines[li].stations[si].tray["bonus"] = balance.machine_bonus
	_finish(li, si)
	return true


# --- Valores -------------------------------------------------------------

## Lo que paga una caja con frescura completa: el valor de la línea, el minijuego, el grado (Fase 14), la subasta de
## hoy, la marca, el empaque del laboratorio y el sello de calidad.
func box_base(li: int, tray: Dictionary) -> float:
	return box_profit(li) * (1.0 + float(tray.get("bonus", 0.0))) * grade_mult(int(tray.get("grade", 0))) \
		* market_mult(li) * price_mult() * farm_mult(li)


## Fase 15: las jaulas del fiordo suben el valor de las líneas de cría (trucha y salmón).
func farm_mult(li: int) -> float:
	if cages <= 0 or li < 0 or li >= lines.size() or not lines[li].data.farmed:
		return 1.0
	return 1.0 + balance.cage_bonus * cages


## Fase 14: lo que suma o resta la subasta de hoy a la línea (1 = nada).
func market_mult(li: int) -> float:
	var m := market[li] if li >= 0 and li < market.size() else 1.0
	# Fase 15: con jaulas propias, la subasta nunca baja el precio de las líneas de cría.
	if cages > 0 and li >= 0 and li < lines.size() and lines[li].data.farmed:
		m = maxf(m, 1.0)
	return m


## Fase 14: la marca (+5 % por nivel), el empaque del laboratorio (+10 % por nivel) y el sello de calidad (+10 %).
func price_mult() -> float:
	var m := (1.0 + balance.brand_step * brand_level) * (1.0 + balance.packing_step * int(research.get("packing", 0)))
	# Fase 15: cada socio suma su parte al precio.
	m *= 1.0 + balance.partner_bonus * partners
	return m * (1.0 + balance.seal_bonus) if seal_days > 0 else m


## Fase 14: los operarios con el jefe de planta (×1,5) y la automatización del laboratorio.
func crew_mult() -> float:
	return (balance.manager_mult if manager else 1.0) * automation_mult()


func automation_mult() -> float:
	return 1.0 + balance.automation_step * int(research.get("automation", 0))


## Ganancia por caja de la línea hoy (con sus mejoras de valor, sin minijuego).
func box_profit(li: int, level := -1) -> float:
	var lvl: int = lines[li].levels["value"] if level < 0 else level
	return lines[li].data.base_profit * (1.0 + balance.value_step * lvl)


## Cuánto de su valor paga una caja con esta frescura (completo desde full_value_freshness).
func freshness_factor(fresh: float) -> float:
	if fresh >= balance.full_value_freshness:
		return 1.0
	return lerpf(balance.min_value_factor, 1.0, clampf(fresh / balance.full_value_freshness, 0.0, 1.0))


func box_value(box: Dictionary) -> float:
	return float(box.get("base", 0.0)) * freshness_factor(float(box.get("fresh", 100.0)))


## Velocidad de los operarios o de la máquina de la línea (1× sin mejoras).
func speed(li: int, kind: String, level := -1) -> float:
	var lvl: int = lines[li].levels[kind] if level < 0 else level
	return minf(1.0 + balance.speed_step * lvl, balance.max_speed)


func cold_capacity(li: int, level := -1) -> int:
	var lvl: int = lines[li].levels["cold"] if level < 0 else level
	return mini(balance.cold_base + balance.cold_step * lvl, balance.cold_max) + balance.cold_research_capacity * int(research.get("cold", 0))


func truck_speed(level := -1) -> float:
	var lvl := truck_level if level < 0 else level
	return minf(1.0 + balance.speed_step * lvl, balance.max_speed)


func truck_trip_seconds() -> float:
	return balance.truck_trip_seconds / (truck_speed() * season_trucks())


## Fase 15: cuánto más rápido van hoy los camiones por la temporada (el sol de medianoche).
func season_trucks() -> float:
	return clampf(float(season.get("trucks", 1.0)), 0.5, 3.0)


## Fase 15: cuánto más paga hoy la línea por la temporada (la gamba, el cangrejo, el skrei, la noche polar).
func season_line_mult(li: int) -> float:
	if li < 0 or li >= lines.size():
		return 1.0
	var by_line: Variant = season.get("lines", {})
	return clampf(float((by_line as Dictionary).get(lines[li].data.id, 1.0)), 0.5, 3.0) if by_line is Dictionary else 1.0


## Fase 14: con el surtidor, el camión lleva más cajas y carga el doble de rápido.
func truck_capacity() -> int:
	if not forklift:
		return balance.truck_capacity
	return balance.truck_capacity + balance.forklift_capacity + balance.forklift_capacity_step * forklift_level


func truck_load_seconds() -> float:
	return balance.truck_load_seconds * (0.5 if forklift else 1.0)


# --- Mejoras, operarios y puertas -----------------------------------------

## Nivel máximo de una mejora (-1 = sin tope).
func max_level(kind: String) -> int:
	match kind:
		"value":
			return -1
		"cold":
			return int((balance.cold_max - balance.cold_base) / maxi(balance.cold_step, 1))
		_:
			return int(round((balance.max_speed - 1.0) / maxf(balance.speed_step, 0.01)))


func level(li: int, kind: String) -> int:
	return int(lines[li].levels.get(kind, 0))


func is_maxed(li: int, kind: String) -> bool:
	var top := max_level(kind)
	return top >= 0 and level(li, kind) >= top


func upgrade_cost(li: int, kind: String) -> float:
	var profit := lines[li].data.base_profit
	var lvl := level(li, kind)
	match kind:
		"value":
			return snappedf(balance.value_boxes * profit * pow(balance.value_growth, lvl), 0.01)
		"operators":
			return snappedf(balance.operators_boxes * profit * pow(balance.operators_growth, lvl), 0.01)
		"machine":
			return snappedf(balance.machine_boxes * profit * pow(balance.machine_growth, lvl), 0.01)
		"cold":
			return snappedf(balance.cold_boxes * profit * pow(balance.cold_growth, lvl), 0.01)
	return INF


## Lo que dice el tablero de una mejora en un nivel: dólares por caja, velocidad (×) o cajas del cuarto frío.
func upgrade_stat(li: int, kind: String, lvl: int) -> float:
	match kind:
		"value":
			return box_profit(li, lvl)
		"cold":
			return cold_capacity(li, lvl)
	return speed(li, kind, lvl)


## Sube una mejora (sin cobrar: GameState.buy_plant_upgrade cobra). Devuelve false si ya está al tope.
func apply_upgrade(li: int, kind: String) -> bool:
	if not _valid(li, 0) or not UPGRADES.has(kind) or is_maxed(li, kind) or not lines[li].open:
		return false
	lines[li].levels[kind] = level(li, kind) + 1
	return true


func trucks_cost() -> float:
	return snappedf(balance.trucks_boxes * lines[0].data.base_profit * pow(balance.trucks_growth, truck_level), 0.01)


func trucks_maxed() -> bool:
	return truck_level >= max_level("trucks")


func operators_in(li: int) -> int:
	var n := 0
	for st in lines[li].stations:
		if st.operator:
			n += 1
	return n


func hire_cost(li: int) -> float:
	return snappedf(balance.hire_boxes * lines[li].data.base_profit * pow(balance.hire_growth, operators_in(li)), 0.01)


## "" si se puede contratar un operario para la estación; si no, la clave del motivo.
func hire_problem(li: int, si: int) -> String:
	if not _valid(li, si) or not lines[li].open:
		return "PLANT_LINE_CLOSED"
	var st := lines[li].stations[si]
	if st.machine:
		return "PLANT_MACHINE_ALONE"
	if st.operator:
		return "PLANT_ALREADY_HIRED"
	if not st.learned:
		return "PLANT_LEARN_FIRST"
	return ""


func hire(li: int, si: int) -> bool:
	if hire_problem(li, si) != "":
		return false
	lines[li].stations[si].operator = true
	return true


## Sueldos del día: cada operario cobra wage_boxes cajas de su línea; el surtidor y el jefe de planta, lo suyo.
func daily_wages() -> float:
	var total := 0.0
	for li in lines.size():
		total += operators_in(li) * balance.wage_boxes * lines[li].data.base_profit
	if forklift:
		total += balance.forklift_wage
	if manager:
		total += balance.manager_wage
	return total


func operators_total() -> int:
	var n := 0
	for li in lines.size():
		n += operators_in(li)
	return n


## La primera línea cerrada cuya etapa ya se compró (la próxima puerta), o -1.
func next_door() -> int:
	for li in lines.size():
		if not lines[li].open:
			return li if lines[li].data.stage <= stage else -1
	return -1


## La próxima etapa que se puede comprar (la de la primera línea cerrada que todavía no la tiene), o -1.
func next_stage() -> int:
	for li in lines.size():
		if not lines[li].open:
			return lines[li].data.stage if lines[li].data.stage > stage else -1
	# Fase 15: con las ocho líneas abiertas, la flota y la acuicultura y después la exportadora (no traen líneas).
	return stage + 1 if stage < balance.stage_prices.size() else -1


func stage_price(st: int) -> float:
	return balance.stage_prices[st - 1] if st >= 1 and st <= balance.stage_prices.size() else INF


## Compra la etapa siguiente (sin cobrar: GameState.buy_plant_stage cobra).
func buy_stage() -> bool:
	if next_stage() != stage + 1:
		return false
	stage += 1
	return true


func open_line(li: int) -> bool:
	if li < 0 or li >= lines.size() or lines[li].open or lines[li].data.stage > stage:
		return false
	lines[li].open = true
	lines[li].stations[0].queue.append(_new_tray())
	# La libreta anota la máquina nueva (Fase 14).
	_note("machine:" + lines[li].data.id)
	return true


func open_lines() -> int:
	var n := 0
	for line in lines:
		if line.open:
			n += 1
	return n


# --- El camión -------------------------------------------------------------

func _tick_truck(delta: float) -> void:
	match truck_state:
		Truck.PARKED:
			if _cold_boxes() > 0:
				truck_state = Truck.LOADING
				truck_timer = 0.0
				_truck_idle = 0.0
		Truck.LOADING:
			truck_timer += delta
			var loaded := false
			while truck_timer >= truck_load_seconds() and truck_boxes.size() < truck_capacity():
				var box := _take_best_box()
				if box.is_empty():
					break
				truck_boxes.append(box)
				truck_timer -= truck_load_seconds()
				loaded = true
			if loaded:
				_truck_idle = 0.0
			else:
				_truck_idle += delta
				truck_timer = minf(truck_timer, truck_load_seconds())
			if truck_boxes.size() >= truck_capacity() \
					or (not truck_boxes.is_empty() and _truck_idle >= balance.truck_wait_seconds):
				_depart()
			elif truck_boxes.is_empty() and _cold_boxes() == 0:
				truck_state = Truck.PARKED
		Truck.AWAY:
			truck_timer -= delta
			if truck_timer <= 0.0:
				truck_timer = 0.0
				truck_state = Truck.PARKED


func _cold_boxes() -> int:
	var n := 0
	for line in lines:
		n += line.cold.size()
	return n


## La caja que más paga de todos los cuartos fríos (la sacas del cuarto frío).
func _take_best_box() -> Dictionary:
	var best_line := -1
	var best_index := -1
	var best_value := -1.0
	for li in lines.size():
		var cold := lines[li].cold
		for i in cold.size():
			var v := box_value(cold[i])
			if v > best_value:
				best_value = v
				best_line = li
				best_index = i
	if best_line < 0:
		return {}
	var box: Dictionary = lines[best_line].cold[best_index]
	lines[best_line].cold.remove_at(best_index)
	box["line"] = best_line
	return box


func _depart() -> void:
	var amount := _sell(truck_boxes)
	var n := truck_boxes.size()
	truck_boxes.clear()
	truck_state = Truck.AWAY
	truck_timer = truck_trip_seconds()
	_truck_idle = 0.0
	today_trips += 1
	sold.emit(amount, n)


func _sell(boxes: Array[Dictionary]) -> float:
	var amount := 0.0
	for box in boxes:
		var v := box_value(box)
		var li := int(box.get("line", 0))
		var fresh := float(box.get("fresh", 100.0))
		# Fase 14: el pedido del día paga más por las cajas de su línea (y de su frescura) hasta completarlo.
		if not contract.is_empty() and int(contract.get("line", -1)) == li and int(contract["done"]) < int(contract["need"]) \
				and fresh >= float(contract.get("min_fresh", 0.0)):
			v *= float(contract.get("mult", 1.0))
			contract["done"] = int(contract["done"]) + 1
			if int(contract["done"]) >= int(contract["need"]):
				contract_done.emit(contract)
		if li >= 0 and li < lines.size():
			# Fase 15: la temporada de hoy, la cuota de la flota (las líneas de pesca) y la exportación.
			v *= season_line_mult(li)
			if boats > 0 and not lines[li].data.farmed and int(today_quota.get(li, 0)) < balance.boat_quota:
				v *= 1.0 + balance.boat_bonus * boats
				today_quota[li] = int(today_quota.get(li, 0)) + 1
			var route := route_for_line(li)
			if not route.is_empty() and routes.has(route["id"]) and fresh >= float(route["min_fresh"]) \
					and int(today_export.get(route["id"], 0)) < route_capacity(route["id"]):
				v *= float(route["mult"])
				today_export[route["id"]] = int(today_export.get(route["id"], 0)) + 1
				today_exported_sales += v
		amount += v
		_today_fresh_sum += fresh
		_today_fresh_count += 1
		var grade := clampi(int(box.get("grade", 0)), 0, 2)
		today_grades[grade] += 1
		if li >= 0 and li < lines.size():
			lines[li].today_sold += 1
			lines[li].today_sales += v
			var species: FishSpecies = lines[li].data.species
			_note("%s:%d" % [species.id if species else lines[li].data.id, grade])
	return snappedf(amount, 0.01)


## Fase 14: anota una casilla de la libreta (y avisa si es nueva).
func _note(key: String) -> void:
	if not notebook.has(key):
		notebook[key] = true
		notebook_entry.emit(key)


## Cajas que van en el camión o esperan en los cuartos fríos.
func boxes_waiting() -> int:
	return _cold_boxes() + truck_boxes.size()


# --- El día ---------------------------------------------------------------

## Empieza el día: las cuentas de hoy vuelven a cero (las bandejas siguen donde quedaron). Fase 14: la subasta de
## hoy, el pedido de hoy y si viene la inspección (con un generador por día: lo mismo si se vuelve a cargar).
func start_day(day_number := 0) -> void:
	today_trips = 0
	today_byproducts = 0.0
	today_grades = [0, 0, 0]
	today_quota = {}
	today_export = {}
	today_exported_sales = 0.0
	_today_fresh_sum = 0.0
	_today_fresh_count = 0
	var day_rng := RandomNumberGenerator.new()
	day_rng.seed = hash("finca-%d" % day_number)
	market.clear()
	for li in lines.size():
		market.append(1.0 + day_rng.randf_range(-balance.market_spread, balance.market_spread) if stage >= 2 else 1.0)
	contract = _roll_contract(day_rng)
	inspection_today = stage >= 3 and day_rng.randf() < balance.inspection_chance
	rng.seed = hash("bandejas-%d" % day_number)
	for line in lines:
		line.today_boxes = 0
		line.today_sold = 0
		line.today_sales = 0.0
		line.cold_full_seconds = 0.0


## Termina el día: el último camión se lleva todo lo del cuarto frío (y lo que ya cargó). Devuelve lo que pagó.
func end_day() -> float:
	var boxes: Array[Dictionary] = truck_boxes.duplicate()
	truck_boxes.clear()
	while true:
		var box := _take_best_box()
		if box.is_empty():
			break
		boxes.append(box)
	truck_state = Truck.PARKED
	truck_timer = 0.0
	_truck_idle = 0.0
	# Fase 14: el sello de calidad se gasta un día; la inspección de hoy lo da si la frescura promedio alcanzó.
	if seal_days > 0:
		seal_days -= 1
	# El tanque de subproductos se vende solo cada noche (Fase 14).
	if byproduct_tank > 0.0:
		var oil := snappedf(byproduct_tank, 0.01)
		byproduct_tank = 0.0
		today_byproducts = oil
		byproducts_sold.emit(oil)
	if boxes.is_empty():
		return 0.0
	var amount := _sell(boxes)
	today_trips += 1
	sold.emit(amount, boxes.size())
	return amount


## Qué frenó hoy a la línea: {"kind": "cold"} si el cuarto frío estuvo lleno un buen rato (el camión no
## alcanzó); {"kind": "station", "station": i, "operator": false} si una estación de trabajo no tiene operario
## (la primera); {"kind": "station", "station": i, "operator": true} con la estación más lenta.
func bottleneck(li: int) -> Dictionary:
	var line := lines[li]
	if line.cold_full_seconds >= COLD_FULL_SECONDS:
		return {"kind": "cold", "seconds": line.cold_full_seconds}
	var missing := unstaffed_station(li)
	if missing >= 0:
		return {"kind": "station", "station": missing, "operator": false}
	var slow := slow_station(li)
	if slow >= 0:
		return {"kind": "station", "station": slow, "operator": true}
	return {"kind": "none"}


## Bandejas por segundo que saca una estación sola: la máquina, a su velocidad; una con operario, a la de los
## operarios; una sin operario, 0 (la hace el jugador).
func station_rate(li: int, si: int) -> float:
	var st := lines[li].stations[si]
	if st.machine:
		return speed(li, "machine") * automation_mult() / st.seconds
	if st.operator:
		return speed(li, "operators") * crew_mult() / st.seconds
	return 0.0


## La primera estación de trabajo sin operario (-1 si todas tienen).
func unstaffed_station(li: int) -> int:
	for si in lines[li].stations.size():
		if station_rate(li, si) <= 0.0:
			return si
	return -1


## La estación que marca el paso de la línea (la más lenta), cuando todas trabajan solas: ahí se acumulan las
## bandejas. -1 si la línea está cerrada o falta algún operario (esas estaciones tienen su propio letrero).
func slow_station(li: int) -> int:
	if li < 0 or li >= lines.size() or not lines[li].open or unstaffed_station(li) >= 0:
		return -1
	var best := -1
	var best_rate := INF
	for si in lines[li].stations.size():
		var rate := station_rate(li, si)
		if rate < best_rate - 0.0001:
			best_rate = rate
			best = si
	return best


## Cajas por minuto que saca la línea sola (la estación más lenta), sin contar el cuarto frío ni el camión.
func line_rate_per_minute(li: int) -> float:
	if not lines[li].open or unstaffed_station(li) >= 0:
		return 0.0
	return station_rate(li, slow_station(li)) * 60.0


func cold_full(li: int) -> bool:
	return li >= 0 and li < lines.size() and lines[li].cold.size() >= cold_capacity(li)


func boxes_made_total() -> int:
	var n := 0
	for line in lines:
		n += line.boxes_total
	return n


func _valid(li: int, si: int) -> bool:
	return li >= 0 and li < lines.size() and si >= 0 and si < lines[li].stations.size()


# --- Fase 14: la empresa grande ---------------------------------------------------

## Fase 14: frío del laboratorio (la frescura baja menos).
func cold_decay_mult() -> float:
	return maxf(1.0 - balance.cold_decay_cut * int(research.get("cold", 0)), 0.1)


## El pedido del día (desde la planta con muelle): a veces el restaurante con estrella pide filete de salmón fresco
## (×3); si no, un supermercado o un restaurante pide cajas de una línea abierta (+25 %). {} si hoy no hay.
func _roll_contract(day_rng: RandomNumberGenerator) -> Dictionary:
	if stage < 3:
		return {}
	var open_ids: Array[int] = []
	for li in lines.size():
		if lines[li].open:
			open_ids.append(li)
	if open_ids.is_empty():
		return {}
	var salmon := -1
	for li in open_ids:
		if lines[li].data.id == "salmon":
			salmon = li
	if salmon >= 0 and day_rng.randf() < 0.35:
		return {"line": salmon, "need": balance.star_boxes, "done": 0, "mult": balance.star_mult,
			"min_fresh": balance.star_min_fresh, "kind": "star"}
	var li: int = open_ids[day_rng.randi_range(0, open_ids.size() - 1)]
	return {"line": li, "need": balance.contract_boxes, "done": 0, "mult": balance.contract_mult, "min_fresh": 0.0,
		"kind": "super" if day_rng.randf() < 0.5 else "restaurant"}


## La inspección de hoy, al terminar el día: pasa si la frescura promedio de lo vendido alcanzó (da el sello de
## calidad por unos días). Nunca quita nada. Devuelve "" (no vino), "pass" o "fail".
func inspection_result() -> String:
	if not inspection_today:
		return ""
	if _today_fresh_count > 0 and _today_fresh_sum / _today_fresh_count >= balance.inspection_fresh:
		seal_days = balance.seal_days
		return "pass"
	return "fail"


func forklift_cost() -> float:
	if not forklift:
		return balance.forklift_hire
	return snappedf(balance.forklift_level_cost * pow(balance.forklift_growth, forklift_level), 0.01)


func forklift_maxed() -> bool:
	return forklift and forklift_level >= balance.forklift_max


func brand_cost() -> float:
	return snappedf(balance.brand_base * pow(balance.brand_growth, brand_level), 0.01)


func research_cost(kind: String) -> float:
	return snappedf(balance.research_base * pow(balance.research_growth, int(research.get(kind, 0))), 0.01)


## "" si se puede comprar algo de la empresa grande; si no, la clave del motivo.
func company_problem(what: String) -> String:
	match what:
		"forklift":
			if stage < 2:
				return "PLANT_NEEDS_STAGE_2"
			if forklift_maxed():
				return "BOARD_MAXED"
		"manager":
			if stage < 4:
				return "PLANT_NEEDS_STAGE_4"
			if manager:
				return "PLANT_ALREADY_HIRED"
		"brand":
			if stage < 3:
				return "PLANT_NEEDS_STAGE_3"
			if brand_level >= balance.brand_max:
				return "BOARD_MAXED"
		"cold", "packing", "automation":
			if stage < 4:
				return "PLANT_NEEDS_STAGE_4"
			if int(research.get(what, 0)) >= balance.research_max:
				return "BOARD_MAXED"
		"boat", "cage":
			if stage < 5:
				return "PLANT_NEEDS_STAGE_5"
			if (boats if what == "boat" else cages) >= (balance.boat_max if what == "boat" else balance.cage_max):
				return "BOARD_MAXED"
		_:
			# "route:japan" abre una ruta; "ship:japan" le suma un barco de carga.
			var parts := what.split(":")
			var route := route_info(parts[1]) if parts.size() == 2 else {}
			if route.is_empty() or not parts[0] in ["route", "ship"]:
				return "PLANT_LINE_CLOSED"
			if stage < 6:
				return "PLANT_NEEDS_STAGE_6"
			var li := line_index(str(route["line"]))
			if li < 0 or not lines[li].open:
				return "PLANT_LINE_CLOSED"
			if parts[0] == "route" and routes.has(parts[1]):
				return "PLANT_ROUTE_OPEN"
			if parts[0] == "ship":
				if not routes.has(parts[1]):
					return "PLANT_ROUTE_FIRST"
				if int(routes[parts[1]]) >= balance.ship_max:
					return "BOARD_MAXED"
	return ""


func company_cost(what: String) -> float:
	match what:
		"forklift":
			return forklift_cost()
		"manager":
			return balance.manager_hire
		"brand":
			return brand_cost()
		"boat":
			return snappedf(balance.boat_base * pow(balance.boat_growth, boats), 0.01)
		"cage":
			return snappedf(balance.cage_base * pow(balance.cage_growth, cages), 0.01)
	if what.begins_with("route:"):
		return snappedf(balance.route_base * pow(balance.route_growth, routes.size()), 0.01)
	if what.begins_with("ship:"):
		return snappedf(balance.ship_base * pow(balance.ship_growth, int(routes.get(what.trim_prefix("ship:"), 0))), 0.01)
	return research_cost(what)


## Compra (sin cobrar: GameState.buy_company cobra).
func apply_company(what: String) -> bool:
	if company_problem(what) != "":
		return false
	match what:
		"forklift":
			if forklift:
				forklift_level += 1
			else:
				forklift = true
		"manager":
			manager = true
		"brand":
			brand_level += 1
		"boat":
			boats += 1
		"cage":
			cages += 1
		_:
			if what.begins_with("route:"):
				routes[what.trim_prefix("route:")] = 0
			elif what.begins_with("ship:"):
				var id := what.trim_prefix("ship:")
				routes[id] = int(routes[id]) + 1
			else:
				research[what] = int(research.get(what, 0)) + 1
	return true


## Fase 15: la ruta de exportación de una línea ({} si no tiene).
func route_for_line(li: int) -> Dictionary:
	for r in ROUTES:
		if r["line"] == lines[li].data.id:
			return r
	return {}


func route_info(id: String) -> Dictionary:
	for r in ROUTES:
		if r["id"] == id:
			return r
	return {}


## Cuántas cajas por día lleva una ruta comprada (con sus barcos de carga de más).
func route_capacity(id: String) -> int:
	if not routes.has(id):
		return 0
	return balance.route_capacity + balance.ship_capacity * int(routes[id])


func line_index(id: String) -> int:
	for li in lines.size():
		if lines[li].data.id == id:
			return li
	return -1


## Casillas de la libreta: cada especie de la planta con sus tres grados y cada máquina.
func notebook_total() -> int:
	return lines.size() * 4


# --- Guardar y cargar ------------------------------------------------------

func to_dict() -> Dictionary:
	var saved_lines := []
	for line in lines:
		var stations := []
		for st in line.stations:
			stations.append({"queue": st.queue.duplicate(true), "tray": st.tray.duplicate(), "progress": st.progress,
				"finished": st.finished, "operator": st.operator, "learned": st.learned})
		saved_lines.append({"id": line.data.id, "open": line.open, "levels": line.levels.duplicate(),
			"stations": stations, "cold": line.cold.duplicate(true), "boxes_total": line.boxes_total})
	return {"lines": saved_lines, "truck_level": truck_level, "truck_boxes": truck_boxes.duplicate(true), "stage": stage,
		"byproduct_tank": byproduct_tank, "forklift": forklift, "forklift_level": forklift_level, "manager": manager,
		"brand_level": brand_level, "research": research.duplicate(), "seal_days": seal_days, "notebook": notebook.keys(),
		"contract": contract.duplicate(), "market": market.duplicate(),
		"boats": boats, "cages": cages, "routes": routes.duplicate(), "partners": partners, "season": season.duplicate(true),
		"today_quota": today_quota.duplicate(), "today_export": today_export.duplicate()}


## Lee una planta guardada. Lo que falta o no sirve (números imposibles, niveles fuera de rango, filas
## demasiado largas) vuelve a un valor válido; una línea que no está en el archivo queda como en una planta nueva.
static func from_dict(data: Dictionary, plant_balance: PlantBalance, datas: Array[LineData]) -> Plant:
	var p := create(plant_balance, datas)
	var saved_lines: Variant = data.get("lines", [])
	if saved_lines is Array:
		for saved: Variant in saved_lines:
			if not saved is Dictionary:
				continue
			for li in p.lines.size():
				if p.lines[li].data.id == str((saved as Dictionary).get("id", "")):
					p._read_line(li, saved as Dictionary)
	p.truck_level = clampi(int(_num(data.get("truck_level"), 0.0)), 0, p.max_level("trucks"))
	for line in p.lines:
		if line.open:
			p.notebook["machine:" + line.data.id] = true
	# Fase 14: la etapa (las partidas de la Fase 13 no la tienen: el galpón) y el tanque de subproductos. Una línea
	# abierta de una etapa más alta (un archivo tocado a mano) sube la etapa hasta la suya.
	p.stage = clampi(int(_num(data.get("stage"), 1.0)), 1, plant_balance.stage_prices.size())
	for line in p.lines:
		if line.open:
			p.stage = maxi(p.stage, line.data.stage)
	p.byproduct_tank = clampf(_num(data.get("byproduct_tank"), 0.0), 0.0, 1.0e9)
	p.forklift = _flag(data.get("forklift")) and p.stage >= 2
	p.forklift_level = clampi(int(_num(data.get("forklift_level"), 0.0)), 0, plant_balance.forklift_max) if p.forklift else 0
	p.manager = _flag(data.get("manager")) and p.stage >= 4
	p.brand_level = clampi(int(_num(data.get("brand_level"), 0.0)), 0, plant_balance.brand_max) if p.stage >= 3 else 0
	var saved_research: Variant = data.get("research", {})
	if saved_research is Dictionary and p.stage >= 4:
		for kind in p.research:
			p.research[kind] = clampi(int(_num((saved_research as Dictionary).get(kind), 0.0)), 0, plant_balance.research_max)
	p.seal_days = clampi(int(_num(data.get("seal_days"), 0.0)), 0, plant_balance.seal_days)
	var saved_notebook: Variant = data.get("notebook", [])
	if saved_notebook is Array:
		for key: Variant in saved_notebook:
			if key is String and (key as String).length() < 64:
				p.notebook[key] = true
	var saved_contract: Variant = data.get("contract", {})
	if saved_contract is Dictionary and not (saved_contract as Dictionary).is_empty():
		var c := saved_contract as Dictionary
		var li := int(_num(c.get("line"), -1.0))
		if li >= 0 and li < p.lines.size() and p.lines[li].open:
			p.contract = {"line": li, "need": clampi(int(_num(c.get("need"), 0.0)), 0, 1000),
				"done": clampi(int(_num(c.get("done"), 0.0)), 0, 1000), "mult": clampf(_num(c.get("mult"), 1.0), 1.0, plant_balance.star_mult),
				"min_fresh": clampf(_num(c.get("min_fresh"), 0.0), 0.0, 100.0), "kind": str(c.get("kind", "super"))}
	var saved_market: Variant = data.get("market", [])
	if saved_market is Array:
		for v: Variant in saved_market:
			if p.market.size() < p.lines.size():
				p.market.append(clampf(_num(v, 1.0), 1.0 - plant_balance.market_spread, 1.0 + plant_balance.market_spread))
	# Fase 15: la flota, las jaulas, las rutas, los socios, la temporada de hoy y lo que ya se usó hoy de la cuota y de
	# las rutas (las partidas de la Fase 14 no los tienen: cero).
	p.boats = clampi(int(_num(data.get("boats"), 0.0)), 0, plant_balance.boat_max) if p.stage >= 5 else 0
	p.cages = clampi(int(_num(data.get("cages"), 0.0)), 0, plant_balance.cage_max) if p.stage >= 5 else 0
	var saved_routes: Variant = data.get("routes", {})
	if saved_routes is Dictionary and p.stage >= 6:
		for id: Variant in saved_routes:
			if not p.route_info(str(id)).is_empty():
				p.routes[str(id)] = clampi(int(_num((saved_routes as Dictionary)[id], 0.0)), 0, plant_balance.ship_max)
	p.partners = clampi(int(_num(data.get("partners"), 0.0)), 0, 100000)
	var saved_season: Variant = data.get("season", {})
	if saved_season is Dictionary and not (saved_season as Dictionary).is_empty():
		var lines_mult := {}
		var saved_lines_mult: Variant = (saved_season as Dictionary).get("lines", {})
		if saved_lines_mult is Dictionary:
			for id: Variant in saved_lines_mult:
				if p.line_index(str(id)) >= 0:
					lines_mult[str(id)] = clampf(_num((saved_lines_mult as Dictionary)[id], 1.0), 0.5, 3.0)
		p.season = {"id": str((saved_season as Dictionary).get("id", "")), "lines": lines_mult,
			"trucks": clampf(_num((saved_season as Dictionary).get("trucks"), 1.0), 0.5, 3.0)}
	var saved_quota: Variant = data.get("today_quota", {})
	if saved_quota is Dictionary:
		for k: Variant in saved_quota:
			var li := int(_num(k, -1.0)) if not k is String else int(str(k)) if str(k).is_valid_int() else -1
			if li >= 0 and li < p.lines.size():
				p.today_quota[li] = clampi(int(_num((saved_quota as Dictionary)[k], 0.0)), 0, plant_balance.boat_quota)
	var saved_export: Variant = data.get("today_export", {})
	if saved_export is Dictionary:
		for id: Variant in saved_export:
			if p.routes.has(str(id)):
				p.today_export[str(id)] = clampi(int(_num((saved_export as Dictionary)[id], 0.0)), 0, p.route_capacity(str(id)))
	var saved_boxes: Variant = data.get("truck_boxes", [])
	if saved_boxes is Array:
		for box: Variant in saved_boxes:
			var clean := p._read_box(box)
			if not clean.is_empty() and p.truck_boxes.size() < p.truck_capacity():
				clean["line"] = clampi(int(_num((box as Dictionary).get("line"), 0.0)), 0, p.lines.size() - 1)
				p.truck_boxes.append(clean)
	return p


func _read_line(li: int, saved: Dictionary) -> void:
	var line := lines[li]
	line.open = _flag(saved.get("open")) or line.data.door_boxes <= 0
	var levels: Variant = saved.get("levels", {})
	if levels is Dictionary:
		for kind in UPGRADES:
			var lvl := maxi(int(_num((levels as Dictionary).get(kind), 0.0)), 0)
			var top := max_level(kind)
			line.levels[kind] = mini(lvl, top) if top >= 0 else mini(lvl, 1000)
	line.boxes_total = maxi(int(_num(saved.get("boxes_total"), 0.0)), 0)
	var stations: Variant = saved.get("stations", [])
	if stations is Array:
		for si in mini((stations as Array).size(), line.stations.size()):
			var s: Variant = (stations as Array)[si]
			if not s is Dictionary:
				continue
			var st := line.stations[si]
			var sd := s as Dictionary
			st.queue.clear()
			var queue: Variant = sd.get("queue", [])
			if queue is Array:
				for t: Variant in queue:
					var tray := _read_tray(t)
					if not tray.is_empty() and st.queue.size() < balance.tray_queue:
						st.queue.append(tray)
			st.tray = _read_tray(sd.get("tray", {}))
			st.progress = clampf(_num(sd.get("progress"), 0.0), 0.0, 1.0) if st.busy() else 0.0
			st.finished = st.busy() and _flag(sd.get("finished"))
			st.operator = not st.machine and _flag(sd.get("operator"))
			st.learned = not st.machine and (_flag(sd.get("learned")) or st.operator)
	line.cold.clear()
	var cold: Variant = saved.get("cold", [])
	if cold is Array:
		for box: Variant in cold:
			var clean := _read_box(box)
			# El tope más alto posible (con la investigación de frío, que se lee después): al cargar no se pierden cajas.
			if not clean.is_empty() and line.cold.size() < cold_capacity(li) + balance.cold_research_capacity * balance.research_max:
				line.cold.append(clean)
	if line.open and line.stations[0].queue.is_empty() and not line.stations[0].busy():
		line.stations[0].queue.append(_new_tray())


func _read_tray(t: Variant) -> Dictionary:
	if not t is Dictionary or (t as Dictionary).is_empty():
		return {}
	var td := t as Dictionary
	var bonus := _num(td.get("bonus"), 0.0)
	_next_tray_id += 1
	return {"id": _next_tray_id, "fresh": clampf(_num(td.get("fresh"), 100.0), 0.0, 100.0),
		"bonus": balance.machine_bonus if bonus > 0.0 else 0.0, "grade": clampi(int(_num(td.get("grade"), 0.0)), 0, 2)}


func _read_box(b: Variant) -> Dictionary:
	if not b is Dictionary:
		return {}
	var bd := b as Dictionary
	var base := _num(bd.get("base"), -1.0)
	if base <= 0.0 or base > 1.0e9:
		return {}
	return {"base": base, "fresh": clampf(_num(bd.get("fresh"), 100.0), 0.0, 100.0), "grade": clampi(int(_num(bd.get("grade"), 0.0)), 0, 2)}


## Solo un true de verdad cuenta (un texto o un número en un archivo dañado no).
static func _flag(value: Variant) -> bool:
	return value is bool and value


static func _num(value: Variant, fallback: float) -> float:
	return float(value) if (value is int or value is float) and is_finite(float(value)) else fallback
