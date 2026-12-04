extends Node
## Pruebas de la revisión de errores de diciembre 2026 (después de la Fase 9).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	_test_night_purchases_in_books()
	GameState.day_running = false
	get_tree().paused = false


## Error: lo comprado en la noche (herramientas desde el resumen, zonas) y los premios
## que llegaban después del resumen no salían en ningún lado: "se perdían" ~$205.
func _test_night_purchases_in_books() -> void:
	print("-- Revisión: las cuentas cuadran aunque se compre en la noche")
	GameState.new_game()
	GameState.money = 500.0
	GameState.reputation = 4.5
	GameState.start_day()
	GameState.stats["revenue"] = 100.0
	GameState.end_day()
	var day1_money := GameState.money
	# En la noche (resumen abierto): compra una herramienta; completa la misión "primera mejora".
	var cat := ToolData.Category.KNIFE
	var price := GameState.get_next_tool(cat).price
	check(GameState.buy_tool(cat), "se puede comprar una herramienta en la noche")
	var reward := 0.0
	for m in GameState.missions:
		if m.id == "first_tool":
			reward = m.reward
	check(is_equal_approx(GameState.money, day1_money - price + reward), "la compra y el premio cambian el dinero")
	# Se guarda y se carga en la noche (como al pulsar Dormir): no se pierde lo anotado.
	GameState.advance_day("barrio")
	var data: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save_dict()))
	GameState.new_game()
	check(GameState.from_save_dict(data), "la partida carga")
	GameState.start_day()
	GameState.end_day()
	var s := GameState.get_summary()
	check(is_equal_approx(float(s["money_start"]), day1_money), "el día 2 empieza con el dinero con que cerró el día 1")
	check(is_equal_approx(float(s["investments"]), price), "la herramienta de la noche sale como inversión del día 2")
	check(is_equal_approx(float(s["mission_rewards"]), reward), "el premio de la noche sale en el día 2")
	check(is_equal_approx(float(s["money"]), float(s["money_start"]) + float(s["profit"]) - float(s["investments"]) + float(s["other_income"])),
		"dinero final = inicial + ganancia - inversiones + otros ingresos")
	check(is_equal_approx(float(GameState.history[-1]["investments"]), price), "el libro de cuentas anota la inversión")
	# El resumen lo muestra
	var summary := DaySummary.new()
	add_child(summary)
	summary.show_summary(s)
	check(summary._body.text.contains(tr("SUMMARY_INVESTMENTS") % GameState.format_money(price)), "el resumen muestra las inversiones")
	check(summary._body.text.contains(tr("SUMMARY_MONEY_FROM_TO") % [GameState.format_money(day1_money), GameState.format_money(GameState.money)]),
		"el resumen dice con cuánto empezó y terminó")
	summary.queue_free()
