extends Node
## Genera la hoja del simulador de la planta: docs/balance/TYCOON.md (Fase 13).
## Uso: godot --headless --path . res://tools/plant_report.tscn -- [días] [archivo de salida]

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
	# Para probar números sin tocar los datos: nombre=valor (campos de PlantBalance, "doors" = cajas de las puertas).
	for arg in args.slice(2):
		var kv := (arg as String).split("=")
		if kv.size() != 2:
			continue
		if kv[0] == "doors":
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
