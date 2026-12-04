extends Node
## Genera la hoja del simulador de la planta: docs/balance/TYCOON.md (Fase 13).
## Uso: godot --headless --path . res://tools/plant_report.tscn -- [días] [archivo de salida] [largo=80] [nombre=valor...]
## Fase 14: además, partidas largas (80 días de la finca) con las etapas, para ver cuándo llega cada una.

const OUTPUT := "res://docs/balance/TYCOON.md"
## Jugadores: [nombre, qué parte del tiempo trabaja de verdad].
const SKILLS := [["Rápido", 1.0], ["Normal", 0.7], ["Lento", 0.45]]
## Llegadas: [nombre, plata al llegar a la finca, remesa por noche].
const STARTS := [["Con pocos ahorros", 150.0, 120.0], ["Típica", 450.0, 170.0], ["Con muchos ahorros", 1100.0, 220.0]]
var _starts: Array = STARTS.duplicate(true)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var n_days := int(args[0]) if args.size() > 0 else 6
	var out_path: String = args[1] if args.size() > 1 else OUTPUT
	var long_days := 80
	var only_typical := false
	# Para probar números sin tocar los datos: nombre=valor (campos de PlantBalance, "doors" = cajas de las puertas).
	for arg in args.slice(2):
		var kv := (arg as String).split("=")
		if kv.size() != 2:
			continue
		if kv[0] == "largo":
			long_days = int(kv[1])
		elif kv[0] == "solo":
			only_typical = true
		elif kv[0].begins_with("stage") and kv[0].length() == 6:
			GameState.plant_balance.stage_prices[int(kv[0].substr(5)) - 1] = float(kv[1])
		elif kv[0] == "doors_late":
			# Las puertas de la línea 3 en adelante: este número de cajas de su línea.
			for l in GameState.lines_data:
				if l.order >= 3:
					l.door_boxes = int(kv[1])
		elif kv[0] == "door_growth":
			# Las puertas de la línea 3 en adelante: 200 cajas × este número por cada línea después de la 2.
			for l in GameState.lines_data:
				if l.order >= 3:
					l.door_boxes = roundi(GameState.lines_data[1].door_boxes * pow(float(kv[1]), l.order - 2))
		elif kv[0] == "doors":
			for l in GameState.lines_data:
				if l.door_boxes > 0:
					l.door_boxes = int(kv[1])
		elif kv[0] == "starts":
			_starts.clear()
			for v in kv[1].split(","):
				_starts.append(["%s" % v, float(v), 170.0])
		else:
			GameState.plant_balance.set(kv[0], float(kv[1]) if not (GameState.plant_balance.get(kv[0]) is int) else int(kv[1]))
	seed(2026)
	var bal := GameState.plant_balance
	var lines: PackedStringArray = []
	lines.append("# Resultados del simulador de la planta (Fase 13)")
	lines.append("")
	lines.append("Generado por `tools/plant_report.tscn` con el modelo de verdad (`systems/plant.gd`) y un jugador sencillo")
	lines.append("(`tools/plant_sim.gd`): hace a mano lo que no tiene operario, contrata apenas puede, ayuda donde no da abasto y")
	lines.append("compra la mejora del freno de ahora, el valor de la caja o la puerta de la línea 2. Sin premios de misión (los")
	lines.append("del juego adelantan un poco todo). No editar a mano: se vuelve a generar después de cada cambio de balance.")
	lines.append("")
	lines.append("Números de hoy: finca %s; caballa %s por caja, arenque %s; puerta de la línea 2 %s; operario %s (×%.1f cada uno);"
		% [_m(bal.finca_price), _m(GameState.lines_data[0].base_profit), _m(GameState.lines_data[1].base_profit),
			_m(GameState.lines_data[1].door_cost()), _m(bal.hire_boxes * GameState.lines_data[0].base_profit), bal.hire_growth])
	lines.append("mejoras desde 2, 3 y 4 cajas (×%.2f, ×%.1f y ×%.2f por nivel); el día dura %d s." % [bal.value_growth, bal.operators_growth, bal.cold_growth, 600])
	lines.append("")
	lines.append("## Metas (docs/fases/FASE_13.md, 3.9)")
	lines.append("")
	lines.append("- La primera caja en menos de 1 minuto.")
	lines.append("- Una compra cada 1 a 3 minutos en la primera hora (ningún rato de más de 5 minutos sin poder comprar nada).")
	lines.append("- La línea 2 en unos 30 a 45 minutos (de 3 a 5 días).")
	lines.append("- Ninguna mejora que se pague con más de 60 cajas antes de abrir la línea 2.")
	lines.append("")
	lines.append("## La primera hora y la línea 2")
	lines.append("")
	lines.append("| Llegada | Jugador | Primera caja | Primera venta | Compras en 60 min | Mayor rato sin comprar | Línea 2 | Mejora más cara antes de la línea 2 |")
	lines.append("|---|---|---|---|---|---|---|---|")
	var day_rows: PackedStringArray = []
	for start in _starts:
		for sk in SKILLS:
			var sim := PlantSim.new(start[1], start[2], sk[1])
			sim.run_days(n_days)
			var first_hour := sim.purchases_in(60.0)
			lines.append("| %s (%s) | %s | %s | %s | %d | %.1f min | %s | %.0f cajas |" % [start[0], _m(start[1]), sk[0],
				_secs(sim.first_box_time), _secs(sim.first_sale_time), first_hour["count"], first_hour["max_gap_min"],
				_mins(sim.line2_time), sim.max_boxes_before_line2])
			if sk[0] == "Normal":
				var row := "| %s |" % start[0]
				for d in sim.days:
					row += " %s (%d cajas) |" % [_m(float(d["sales"]) - float(d["wages"])), int(d["boxes"])]
				day_rows.append(row)
	lines.append("")
	lines.append("## Ganancia de la planta por día (jugador normal: lo que pagaron los camiones menos los sueldos)")
	lines.append("")
	var header := "| Llegada |"
	var sep := "|---|"
	for d in n_days:
		header += " Día %d |" % (d + 1)
		sep += "---|"
	lines.append(header)
	lines.append(sep)
	lines.append_array(day_rows)
	lines.append("")
	if long_days > 0:
		lines.append_array(_stages_report(long_days, only_typical))
		lines.append_array(_final_report())
	var file := FileAccess.open(out_path, FileAccess.WRITE)
	file.store_string("\n".join(lines) + "\n")
	file.close()
	print("\n".join(lines))
	get_tree().quit()


func _m(v: float) -> String:
	return GameState.format_money(v)


func _secs(t: float) -> String:
	return "—" if t < 0.0 else "%d s" % roundi(t)


func _mins(t: float) -> String:
	return "no llega" if t < 0.0 else "%.0f min (día %d)" % [t / 60.0, int(t / 600.0) + 1]


## Fase 14: partidas largas con las etapas. Cuándo se abre cada línea y cada etapa, lo de la empresa y la ganancia.
func _stages_report(n_days: int, only_typical := false) -> PackedStringArray:
	var bal := GameState.plant_balance
	var out: PackedStringArray = []
	out.append("## Las etapas (Fase 14): partidas de %d días en la finca" % n_days)
	out.append("")
	out.append("Etapas: la nave %s, la planta con muelle %s y el complejo %s. Surtidor %s, jefe de planta %s, marca desde %s,"
		% [_m(bal.stage_prices[1]), _m(bal.stage_prices[2]), _m(bal.stage_prices[3]), _m(bal.forklift_hire), _m(bal.manager_hire), _m(bal.brand_base)])
	out.append("laboratorio desde %s. Puertas desde la línea 3: la primera línea de cada etapa %d cajas de su línea y la segunda %d"
		% [_m(bal.research_base), GameState.lines_data[2].door_boxes, GameState.lines_data[3].door_boxes])
	out.append("(bacalao %s, trucha %s, salmón %s, fletán %s, gamba %s y cangrejo %s)."
		% [_m(GameState.lines_data[2].door_cost()), _m(GameState.lines_data[3].door_cost()), _m(GameState.lines_data[4].door_cost()),
			_m(GameState.lines_data[5].door_cost()), _m(GameState.lines_data[6].door_cost()), _m(GameState.lines_data[7].door_cost())])
	out.append("")
	out.append("Metas (D-284): la nave hacia los días 10 a 14 de la finca, la planta con muelle hacia los 25 a 32, el complejo")
	out.append("hacia los 45 a 52 y la línea 8 hacia los 55 a 60 (unas 10 horas de segundo acto, como el primero); ninguna espera")
	out.append("de más de dos días (20 minutos) ahorrando para una puerta o una etapa; y el mejor día, de millones como mucho.")
	out.append("Las esperas largas son del jugador simulado, que prefiere ahorrar cuando la mejora más barata cuesta más de lo")
	out.append("que le falta: siempre hay una mejora para comprar.")
	out.append("")
	out.append("| Llegada | Jugador | L2 | Nave | L3 | L4 | Planta | L5 | L6 | Complejo | L7 | L8 | Surtidor | Jefe | Mejor día | Pedidos | Mayor espera |")
	out.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
	var profit_rows: PackedStringArray = []
	for start in _starts:
		for sk in SKILLS:
			if only_typical and (start[0] != "Típica" or sk[0] != "Normal"):
				continue
			var sim := PlantSim.new(start[1], start[2], sk[1])
			sim.run_days(n_days, 0.25)
			var row := "| %s | %s |" % [start[0], sk[0]]
			for key: Array in [["line", 1], ["stage", 2], ["line", 2], ["line", 3], ["stage", 3], ["line", 4], ["line", 5], ["stage", 4], ["line", 6], ["line", 7]]:
				var t: float = sim.line_times.get(key[1], -1.0) if key[0] == "line" else sim.stage_times.get(key[1], -1.0)
				row += " %s |" % _day_of(t)
			row += " %s | %s | %s | %d | %.1f días |" % [_day_of(sim.company_times.get("forklift", -1.0)), _day_of(sim.company_times.get("manager", -1.0)),
				_m(sim.best_day), sim.contracts_done, float(sim.purchases_in(n_days * 10.0)["max_gap_min"]) / 10.0]
			out.append(row)
			if sk[0] == "Normal":
				var prow := "| %s |" % start[0]
				for d in [10, 20, 30, 40, 50, 60, 70, 80]:
					if d <= sim.days.size():
						var e: Dictionary = sim.days[d - 1]
						prow += " %s |" % _m(float(e["sales"]) - float(e["wages"]))
					else:
						prow += " — |"
				profit_rows.append(prow)
	out.append("")
	out.append("(El día de la finca en que pasó; \"—\" si no llegó.)")
	out.append("")
	out.append("## Ganancia de un día de la finca (jugador normal)")
	out.append("")
	out.append("| Llegada | Día 10 | Día 20 | Día 30 | Día 40 | Día 50 | Día 60 | Día 70 | Día 80 |")
	out.append("|---|---|---|---|---|---|---|---|---|")
	out.append_array(profit_rows)
	out.append("")
	return out


func _day_of(t: float) -> String:
	return "—" if t < 0.0 else "%d" % (int(t / 600.0) + 1)


## Fase 15: la flota, la exportadora, el final y los socios: una partida típica de 90 días y dos segundas partidas
## (vendiendo la empresa en el complejo, con unos 10 socios, y al final, con unos 50).
func _final_report() -> PackedStringArray:
	var bal := GameState.plant_balance
	var out: PackedStringArray = []
	out.append("## La mayor empresa de Noruega (Fase 15)")
	out.append("")
	out.append("La flota y la acuicultura %s, la exportadora %s; el final, con la exportadora, un día de %s de ganancia. Socios ="
		% [_m(bal.stage_prices[4]), _m(bal.stage_prices[5]), _m(bal.final_day_profit)])
	out.append("raíz de (ganancia total ÷ %s), +%d %% cada uno al precio de cada caja. Llegada típica y jugador normal (que para"
		% [_m(bal.partner_divisor), roundi(bal.partner_bonus * 100.0)])
	out.append("la flota y la exportadora ahorra: solo compras chicas mientras junta).")
	out.append("")
	out.append("Metas (D-297): la flota hacia el día 60, la exportadora hacia el 70 y el final hacia el 75 a 80; unos 10 socios al")
	out.append("llegar al complejo; y una segunda partida con socios que llegue al final bastante antes.")
	out.append("")
	out.append("Los socios salen de todo lo ganado por las empresas (como en el juego, GameState.partners_if_sold), con los %d de"
		% bal.partner_first_gift)
	out.append("regalo de la primera venta: la segunda partida suma lo que ganó la primera hasta que se vendió.")
	out.append("")
	out.append("| Partida | Socios al empezar | L8 | Complejo | Flota | Exportadora | Final | Socios al llegar al complejo | Mejor día |")
	out.append("|---|---|---|---|---|---|---|---|---|")
	# [nombre, socios al empezar, lo ganado antes por las empresas vendidas]; las segundas salen de la primera.
	var runs: Array[Array] = [["Primera", 0, 0.0]]
	var i := 0
	while i < runs.size():
		var run: Array = runs[i]
		seed(2026)
		var sim := PlantSim.new(450.0, 170.0, 0.7, int(run[1]))
		var final_day := -1
		for d in 90:
			sim.run_days(1, 0.25)
			if final_day < 0 and sim.final_time >= 0.0:
				final_day = d + 1
		var before := float(run[2])
		var at_complex := maxi(int(run[1]), int(floor(sqrt(maxf(before + sim.earned_at_complejo, 0.0) / bal.partner_divisor))))
		out.append("| %s | %d | %s | %s | %s | %s | %s | %d | %s |" % [run[0], int(run[1]), _day_of(sim.line_times.get(7, -1.0)),
			_day_of(sim.stage_times.get(4, -1.0)), _day_of(sim.stage_times.get(5, -1.0)), _day_of(sim.stage_times.get(6, -1.0)),
			("%d" % final_day) if final_day > 0 else "—", at_complex, _m(sim.best_day)])
		if i == 0:
			for sale: Array in [["Segunda (vendió en el complejo)", sim.earned_at_complejo], ["Segunda (vendió al final)", sim.earned_at_final]]:
				var total := maxf(float(sale[1]), 0.0)
				runs.append([sale[0], int(floor(sqrt(total / bal.partner_divisor))) + bal.partner_first_gift, total])
		i += 1
	out.append("")
	return out
