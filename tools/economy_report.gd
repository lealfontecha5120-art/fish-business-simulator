extends Node
## Genera la hoja de resultados del simulador: docs/balance/SIMULACION.md
## Uso: godot --headless --path . res://tools/economy_report.tscn -- [días por escenario]

const OUTPUT := "res://docs/balance/SIMULACION.md"
const SKILLS := [["Rápido", 4.0], ["Normal", 7.0], ["Lento", 10.0]]


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var days := int(args[0]) if args.size() > 0 else 60
	seed(12345)
	var lines: PackedStringArray = []
	lines.append("# Resultados del simulador de economía")
	lines.append("")
	lines.append("Generado automáticamente por `tools/economy_report.tscn` (%d días por escenario, reputación 3.0)." % days)
	lines.append("No editar a mano: se vuelve a generar después de cada cambio de balance.")
	lines.append("")
	lines.append("## Ganancia promedio por día (US$)")
	lines.append("")
	lines.append("| Zona | Jugador | Soleado | Nublado | Lluvia | Atendidos/día | Perdidos/día | Caro/día |")
	lines.append("|---|---|---|---|---|---|---|---|")
	for zone in GameState.zones:
		for skill in SKILLS:
			var sim := EconomySim.new(skill[1])
			var row := "| %s | %s (%ds) |" % [tr(zone.name_key), skill[0], int(skill[1])]
			var served := 0.0
			var lost := 0.0
			var expensive := 0.0
			for weather in 3:
				var avg := sim.average(zone, weather, 3.0, days)
				row += " %s |" % GameState.format_money(avg.profit)
				served += avg.served / 3.0
				lost += avg.lost / 3.0
				expensive += avg.too_expensive / 3.0
			row += " %.1f | %.1f | %.1f |" % [served, lost, expensive]
			lines.append(row)
			print(row)
	lines.append("")
	lines.append("## Partida simulada (jugador normal, 7 s por pescado)")
	lines.append("")
	lines.append("Empieza en el barrio con $%d. Compra mejoras en orden cuando le alcanza (guardando $30 de reserva)" % int(GameState.balance.starting_money))
	lines.append("y pasa a la plaza cuando tiene reputación y dinero para el permiso. Cada día dura 10 minutos.")
	lines.append("")
	lines.append("| Día | Tiempo | Zona | Ganancia | Dinero | Reputación | Atendidos | Perdidos | Compras |")
	lines.append("|---|---|---|---|---|---|---|---|---|")
	var sim := EconomySim.new(7.0)
	for r: Dictionary in sim.campaign(40):
		lines.append("| %d | %d min | %s | %s | %s | %.2f | %d | %d | %s |" % [r.day, r.day * 10, r.zone,
			GameState.format_money(r.profit), GameState.format_money(r.money), r.reputation, r.served, r.lost,
			", ".join(r.bought)])
	var file := FileAccess.open(OUTPUT, FileAccess.WRITE)
	file.store_string("\n".join(lines) + "\n")
	file.close()
	print("Escrito: ", ProjectSettings.globalize_path(OUTPUT))
	get_tree().quit()
