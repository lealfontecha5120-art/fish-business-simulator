extends Node
## Pruebas de la Fase 13 (el tycoon de Noruega): el modelo de la planta, el guardado versión 2, la mudanza a la
## finca, la escena de la finca, los tableros, las misiones del segundo acto y el robot.

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	print("== Pruebas de la Fase 13 ==")
	# Pasos 0 y 1: el modelo y el guardado.
	_test_line_data()
	_test_plant_manual_box()
	_test_plant_operators_and_bottleneck()
	_test_plant_upgrades()
	_test_plant_truck_and_cold_room()
	_test_plant_save_roundtrip()
	_test_plant_save_sanitized()
	_test_save_v2()
	await _test_old_saves_load()


func _new_plant() -> Plant:
	return Plant.create(GameState.plant_balance, GameState.lines_data)


## Corre el modelo `seconds` segundos en pasos de `step`.
func _run(p: Plant, seconds: float, step := 0.1) -> void:
	var t := 0.0
	while t < seconds:
		p.tick(step)
		t += step


## Trabaja a mano (como mantener pulsado) la estación hasta terminar su bandeja. Devuelve true si la terminó.
func _work_until_done(p: Plant, li: int, si: int, max_seconds := 10.0) -> bool:
	var t := 0.0
	while t < max_seconds:
		if p.work(li, si, 0.1):
			return true
		p.tick(0.1)
		t += 0.1
	return false


func _test_line_data() -> void:
	print("-- Fase 13: las líneas de la planta")
	var lines := GameState.lines_data
	check(lines.size() >= 2 and lines[0].id == "caballa" and lines[1].id == "arenque",
		"hay dos líneas, en orden: caballa y arenque (%s)" % [lines.map(func(l: LineData) -> String: return l.id)])
	var problems := []
	for l in lines:
		if l.station_count() != 5 or l.station_seconds.size() != 5:
			problems.append("%s: %d estaciones" % [l.id, l.station_count()])
		if l.machine_station < 0 or l.machine_station >= l.station_count():
			problems.append("%s: la máquina no es una estación" % l.id)
		if l.species == null:
			problems.append("%s: sin especie" % l.id)
		for key in [l.name_key, l.machine_key, l.machine_upgrade_key, l.minigame_key] + Array(l.station_keys):
			for lang in ["es", "en"]:
				TranslationServer.set_locale(lang)
				if tr(key) == key:
					problems.append("sin texto %s en %s" % [key, lang])
		TranslationServer.set_locale("es")
	check(problems.is_empty(), "cada línea tiene cinco estaciones con su máquina, su especie y sus textos %s" % [problems])
	check(lines[0].door_boxes == 0 and lines[1].door_cost() == 60 * lines[1].base_profit
		and is_equal_approx(lines[1].base_profit, lines[0].base_profit * 2.0),
		"la primera línea está abierta; la segunda paga el doble por caja y su puerta cuesta 60 cajas (%s)" % GameState.format_money(lines[1].door_cost()))
	check(GameState.get_species("arenque") == null and lines[1].species.id == "arenque",
		"el arenque es solo de la planta: no aparece en el mayorista de la calle de Noruega (primer acto intacto)")


func _test_plant_manual_box() -> void:
	print("-- Fase 13: la primera caja a mano")
	var p := _new_plant()
	check(p.lines[0].open and not p.lines[1].open and p.lines[0].stations[0].queue.size() == 1,
		"en una planta nueva la línea 1 está abierta, con su primera bandeja en la recepción, y la 2 cerrada")
	check(p.lines[0].stations[3].machine and not p.can_work(0, 3), "la enlatadora es la máquina: no se trabaja a mano")
	var sold := [0.0]
	p.sold.connect(func(amount: float, _boxes: int) -> void: sold[0] += amount)
	var ok := true
	for si in [0, 1, 2]:
		ok = ok and _work_until_done(p, 0, si) and p.lines[0].stations[si].learned
	check(ok, "la recepción, el eviscerado y el corte se hacen a mano y quedan aprendidos")
	# La bandeja llega a la enlatadora, que trabaja sola (20 s a 1×).
	_run(p, 0.2)
	check(p.machine_ready(0), "la bandeja está en la enlatadora")
	check(p.machine_hit(0) and p.lines[0].stations[4].queue.size() + int(p.lines[0].stations[4].busy()) == 1,
		"un acierto en el minijuego la termina ya y pasa al empaque")
	check(_work_until_done(p, 0, 4) and p.lines[0].cold.size() + p.truck_boxes.size() == 1,
		"el empaque deja la caja en el cuarto frío")
	_run(p, 4.0)
	var expected := p.box_profit(0) * (1.0 + GameState.plant_balance.machine_bonus)
	check(is_equal_approx(sold[0], snappedf(expected, 0.01)) and p.truck_state == Plant.Truck.AWAY,
		"el camión se lleva la caja y paga %s (con el +10 %% del minijuego)" % GameState.format_money(sold[0]))
	check(p.lines[0].today_boxes == 1 and p.lines[0].today_sold == 1 and p.boxes_made_total() == 1,
		"las cuentas del día: una caja hecha y una vendida")
	# Fallar el minijuego no quita nada: sin acierto, la máquina sigue sola.
	var q := _new_plant()
	for si in [0, 1, 2]:
		_work_until_done(q, 0, si)
	_run(q, 0.2)
	var progress := q.lines[0].stations[3].progress
	_run(q, 5.0)
	check(q.lines[0].stations[3].progress > progress, "sin minijuego la máquina avanza sola")
	_run(q, 20.0)
	check(not q.machine_ready(0) and q.lines[0].stations[4].busy(), "y termina la bandeja en unos 20 s")
	var time_to_box := 3 * GameState.plant_balance.manual_seconds + q.lines[0].stations[3].seconds + GameState.plant_balance.manual_seconds
	check(time_to_box < 40.0, "a mano y sin minijuego, la primera caja sale en menos de un minuto aun con paseos (%.0f s de trabajo)" % time_to_box)


func _test_plant_operators_and_bottleneck() -> void:
	print("-- Fase 13: operarios y cuellos de botella")
	var p := _new_plant()
	check(p.hire_problem(0, 1) == "PLANT_LEARN_FIRST", "no se contrata para una estación que no se hizo a mano")
	check(p.slow_station(0) == -1 and p.bottleneck(0) == {"kind": "station", "station": 0, "operator": false},
		"sin operarios, lo que frena la línea es la primera estación sin operario (no se marca \"no da abasto\")")
	check(p.hire_problem(0, 3) == "PLANT_MACHINE_ALONE", "la máquina no lleva operario")
	for si in [0, 1, 2]:
		_work_until_done(p, 0, si)
	_run(p, 25.0)
	_work_until_done(p, 0, 4)
	var first := p.hire_cost(0)
	check(p.hire(0, 0) and p.hire_cost(0) > first and is_equal_approx(p.hire_cost(0), snappedf(first * GameState.plant_balance.hire_growth, 0.01)),
		"cada operario más de la línea cuesta ×%.1f (%s, %s)" % [GameState.plant_balance.hire_growth, GameState.format_money(first), GameState.format_money(p.hire_cost(0))])
	for si in [1, 2, 4]:
		p.hire(0, si)
	check(p.slow_station(0) == 3 and is_equal_approx(p.line_rate_per_minute(0), 3.0),
		"con los cuatro operarios, la enlatadora (20 s) marca el paso apenas se contratan: 3 cajas por minuto")
	check(p.operators_in(0) == 4 and is_equal_approx(p.daily_wages(), 4 * GameState.plant_balance.wage_boxes * p.lines[0].data.base_profit),
		"con cuatro operarios la línea trabaja sola; cada uno cobra una caja por día (%s)" % GameState.format_money(p.daily_wages()))
	var sold := [0]
	p.sold.connect(func(_amount: float, boxes: int) -> void: sold[0] += boxes)
	_run(p, 200.0, 0.2)
	var made := p.lines[0].today_boxes
	check(made >= 7 and made <= 12, "sola, a 1×, la línea hace una caja cada ~20 s (la enlatadora): %d cajas en 200 s" % made)
	var b := p.bottleneck(0)
	check(b.get("kind", "") == "station" and int(b.get("station", -1)) == 3 and b.get("operator", false),
		"el resumen dice que la enlatadora la frenó (%s)" % [b])
	var piled := p.lines[0].stations[3].queue.size()
	_run(p, 200.0, 0.2)
	check(p.lines[0].stations[3].queue.size() >= piled and p.lines[0].stations[3].queue.size() >= 3,
		"con el rato las bandejas se acumulan delante de la enlatadora (%d en fila)" % p.lines[0].stations[3].queue.size())
	# Con la máquina a 2× (10 s), el freno pasa a los operarios: el eviscerado (15 s).
	p.apply_upgrade(0, "machine")
	p.apply_upgrade(0, "machine")
	_run(p, 120.0, 0.2)
	check(p.slow_station(0) == 1, "con la máquina más rápida el freno pasa a los operarios: el eviscerado (estación %d)" % p.slow_station(0))
	# Con los operarios a 2× (el eviscerado en 7,5 s), vuelve a la máquina: el freno se mueve con cada mejora.
	p.apply_upgrade(0, "operators")
	p.apply_upgrade(0, "operators")
	check(p.slow_station(0) == 3, "con los operarios a 2×, el freno vuelve a la enlatadora (estación %d)" % p.slow_station(0))
	check(sold[0] > 0, "los camiones se llevan las cajas (%d)" % sold[0])


func _test_plant_upgrades() -> void:
	print("-- Fase 13: mejoras de la línea")
	var p := _new_plant()
	var bal := GameState.plant_balance
	var profit := p.lines[0].data.base_profit
	check(is_equal_approx(p.upgrade_cost(0, "value"), bal.value_boxes * profit)
		and is_equal_approx(p.upgrade_cost(0, "operators"), bal.operators_boxes * profit)
		and is_equal_approx(p.upgrade_cost(0, "cold"), bal.cold_boxes * profit),
		"el nivel 1 cuesta 2, 3 y 4 cajas de la línea (%s, %s, %s)" % [GameState.format_money(p.upgrade_cost(0, "value")),
			GameState.format_money(p.upgrade_cost(0, "operators")), GameState.format_money(p.upgrade_cost(0, "cold"))])
	var c0 := p.upgrade_cost(0, "value")
	var v0 := p.upgrade_stat(0, "value", 0)
	p.apply_upgrade(0, "value")
	check(is_equal_approx(p.upgrade_cost(0, "value"), snappedf(c0 * bal.value_growth, 0.01))
		and is_equal_approx(p.box_profit(0), v0 * (1.0 + bal.value_step)),
		"valor: +25 %% por nivel y el precio sube ×%.2f (%s → %s por caja)" % [bal.value_growth, GameState.format_money(v0), GameState.format_money(p.box_profit(0))])
	for i in 20:
		p.apply_upgrade(0, "operators")
		p.apply_upgrade(0, "cold")
	check(p.is_maxed(0, "operators") and is_equal_approx(p.speed(0, "operators"), bal.max_speed) and p.level(0, "operators") == 8,
		"los operarios llegan a 5× en 8 niveles y ahí se detienen")
	check(p.is_maxed(0, "cold") and p.cold_capacity(0) == bal.cold_max, "el cuarto frío llega a %d cajas y ahí se detiene" % p.cold_capacity(0))
	check(not p.apply_upgrade(0, "operators") and not p.apply_upgrade(1, "value"),
		"no se sube una mejora al tope ni en una línea cerrada")
	check(not p.is_maxed(0, "value") and p.max_level("value") == -1, "el valor de la caja no tiene tope (solo en la planta)")
	var t0 := p.trucks_cost()
	p.truck_level += 1
	check(p.trucks_cost() > t0 and p.truck_trip_seconds() < bal.truck_trip_seconds, "los camiones por hora acortan el viaje")


func _test_plant_truck_and_cold_room() -> void:
	print("-- Fase 13: el cuarto frío y el camión")
	var p := _new_plant()
	for si in [0, 1, 2, 4]:
		p.lines[0].stations[si].learned = true
		p.hire(0, si)
	for i in 8:
		p.apply_upgrade(0, "machine")
		p.apply_upgrade(0, "operators")
	# Sin camión (siempre de viaje), el cuarto frío se llena y la última estación espera.
	p.truck_state = Plant.Truck.AWAY
	p.truck_timer = 100000.0
	_run(p, 120.0, 0.2)
	check(p.cold_full(0) and p.lines[0].stations[4].finished, "con el cuarto frío lleno, el empaque espera")
	check(p.bottleneck(0).get("kind", "") == "cold", "el resumen dice que lo frenó el cuarto frío (%s)" % [p.bottleneck(0)])
	# Al final del día el último camión se lleva todo.
	var paid := p.end_day()
	check(paid > 0.0 and p.boxes_waiting() == 0 and p.truck_state == Plant.Truck.PARKED,
		"al terminar el día el último camión se lleva el cuarto frío (%s)" % GameState.format_money(paid))
	# La frescura: una caja vieja paga menos, nunca menos de la mitad.
	check(is_equal_approx(p.freshness_factor(100.0), 1.0) and is_equal_approx(p.freshness_factor(80.0), 1.0)
		and p.freshness_factor(40.0) < 1.0 and is_equal_approx(p.freshness_factor(0.0), GameState.plant_balance.min_value_factor),
		"la caja paga completo desde frescura 80 y como mucho baja a la mitad")


func _test_plant_save_roundtrip() -> void:
	print("-- Fase 13: guardar y cargar la planta")
	var p := _new_plant()
	for si in [0, 1, 2]:
		_work_until_done(p, 0, si)
	p.hire(0, 0)
	p.apply_upgrade(0, "value")
	p.apply_upgrade(0, "value")
	p.apply_upgrade(0, "cold")
	p.open_line(1)
	p.truck_level = 2
	_run(p, 30.0)
	var data := JSON.parse_string(JSON.stringify(p.to_dict())) as Dictionary
	var q := Plant.from_dict(data, GameState.plant_balance, GameState.lines_data)
	check(q.lines[1].open and q.level(0, "value") == 2 and q.level(0, "cold") == 1 and q.truck_level == 2
		and q.lines[0].stations[0].operator and q.lines[0].stations[1].learned and not q.lines[0].stations[1].operator,
		"la planta guardada vuelve con sus líneas, mejoras, operarios y estaciones aprendidas")
	var same := true
	for li in p.lines.size():
		for si in p.lines[li].stations.size():
			var a := p.lines[li].stations[si]
			var b := q.lines[li].stations[si]
			same = same and a.queue.size() == b.queue.size() and a.busy() == b.busy() and is_equal_approx(a.progress, b.progress)
		same = same and p.lines[li].cold.size() == q.lines[li].cold.size()
	check(same, "las bandejas siguen donde quedaron (filas, la que se trabajaba y el cuarto frío)")


func _test_plant_save_sanitized() -> void:
	print("-- Fase 13: una planta guardada con datos imposibles")
	var bad := {"truck_level": 99999, "truck_boxes": [{"base": NAN, "fresh": 50}, "x", {"base": 6.0, "fresh": -5, "line": 7}],
		"lines": [{"id": "caballa", "open": false, "levels": {"value": -3, "operators": 500, "machine": "rápido", "cold": INF},
			"boxes_total": NAN, "stations": [{"queue": [{"fresh": 999}, {"fresh": 50}, {}, {}, {}, {}, {}, {}], "tray": {"fresh": NAN, "bonus": 7},
				"progress": 5.0, "finished": true, "operator": "sí", "learned": 1}, "no", {"operator": true}],
			"cold": [{"base": 1.0e12}, {"base": 6.0, "fresh": 100}, {"base": 6.0}]},
			{"id": "inventada", "open": true}, 42]}
	var q := Plant.from_dict(bad, GameState.plant_balance, GameState.lines_data)
	var l0 := q.lines[0]
	check(l0.open and q.level(0, "value") == 0 and q.level(0, "operators") == 8 and q.level(0, "machine") == 0
		and q.level(0, "cold") == 0 and q.truck_level == q.max_level("trucks"),
		"los niveles imposibles vuelven al rango (la línea 1 siempre abierta)")
	check(l0.stations[0].queue.size() <= GameState.plant_balance.tray_queue
		and l0.stations[0].queue.all(func(t: Dictionary) -> bool: return float(t.fresh) >= 0.0 and float(t.fresh) <= 100.0)
		and l0.stations[0].progress <= 1.0 and is_equal_approx(float(l0.stations[0].tray.get("bonus", 0.0)), GameState.plant_balance.machine_bonus),
		"las filas no pasan de su largo y la frescura, el avance y el premio quedan en su rango")
	check(l0.stations[2].operator and l0.stations[2].learned and l0.cold.size() == 2 and l0.boxes_total == 0
		and q.truck_boxes.size() == 1 and int(q.truck_boxes[0].line) < q.lines.size(),
		"cajas con valores imposibles se descartan y lo demás se conserva")
	check(not q.lines[1].open and q.lines.size() == GameState.lines_data.size(), "una línea desconocida se ignora")
	var empty := Plant.from_dict({}, GameState.plant_balance, GameState.lines_data)
	check(empty.lines[0].open and empty.lines[0].stations[0].queue.size() == 1, "sin datos queda una planta nueva")


func _test_save_v2() -> void:
	print("-- Fase 13: partidas guardadas versión 2")
	check(GameState.SAVE_VERSION == 2, "el formato de las partidas es la versión 2")
	GameState.game_active = false
	GameState.new_game()
	var v1 := GameState.to_save_dict()
	v1.erase("act")
	v1.erase("company")
	v1["version"] = 1
	var migrated := SaveGame.migrate(v1.duplicate(true))
	check(GameState.from_save_dict(migrated) and GameState.act == 1 and GameState.plant == null and not GameState.is_plant(),
		"una partida de la versión 1 carga como primer acto")
	# Una partida del acto 2: la finca con su planta.
	GameState.new_game()
	GameState.act = 2
	GameState._set_plant(_new_plant())
	GameState.company = {"shops": {}, "moved_day": 3}
	GameState._go_to_plant()
	GameState.plant.lines[0].stations[0].learned = true
	GameState.plant.hire(0, 0)
	GameState.plant.apply_upgrade(0, "value")
	GameState.day = 5
	GameState.money = 1234.5
	var saved := JSON.parse_string(JSON.stringify(GameState.to_save_dict())) as Dictionary
	check(int(saved.version) == 2 and int(saved.act) == 2 and (saved.company as Dictionary).has("plant"),
		"la partida guarda el acto y la empresa")
	GameState.new_game()
	check(GameState.from_save_dict(SaveGame.migrate(saved)) and GameState.is_plant()
		and GameState.activity == GameState.PLANT_ID and GameState.activity_mode == GameState.PLANT_MODE
		and GameState.plant.lines[0].stations[0].operator and GameState.plant.level(0, "value") == 1
		and is_equal_approx(GameState.money, 1234.5) and GameState.day == 5,
		"al cargarla sigue en la finca con su planta, su plata y su día")
	check(GameState.get_location_scene_path() == GameState.PLANT_SCENE and GameState.get_location_name() == tr("PLANT_NAME")
		and GameState.default_next_choice() == GameState.PLANT_CHOICE,
		"la finca es el lugar de hoy y de mañana")
	GameState.advance_day("plaza")
	check(GameState.is_plant() and GameState.activity == GameState.PLANT_ID, "en el acto 2 no se viaja a otro lugar (el viaje es de ida)")
	# Datos dañados del acto 2: la empresa vuelve a algo válido.
	saved["company"] = "dañada"
	GameState.new_game()
	check(GameState.from_save_dict(saved) and GameState.is_plant() and GameState.plant != null and GameState.plant.lines[0].open,
		"una empresa dañada carga como una planta nueva en la finca (no se cae ni se vuelve al acto 1)")
	GameState.new_game()


func _test_old_saves_load() -> void:
	print("-- Fase 13: las partidas de las Fases 10, 11 y 12 cargan como primer acto")
	var total := 0
	for folder in ["partidas_fase10", "partidas_fase11", "partidas_fase12"]:
		var dir: String = "res://tests/datos/" + folder
		if not DirAccess.dir_exists_absolute(dir):
			check(false, "hay partidas de %s para probar" % folder)
			continue
		var files := Array(DirAccess.get_files_at(dir)).filter(func(f: String) -> bool: return f.ends_with(".json"))
		check(files.size() >= 3, "hay partidas de %s para probar (%d)" % [folder, files.size()])
		for f: String in files:
			var raw := JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(f))) as Dictionary
			GameState.new_game()
			var ok := GameState.from_save_dict(SaveGame.migrate(raw.duplicate(true)))
			ok = ok and GameState.act == 1 and not GameState.is_plant() and GameState.day == int(raw.day)
			ok = ok and is_equal_approx(GameState.money, float(raw.money))
			ok = ok and GameState.missions_done.size() >= (raw.get("missions_done", []) as Array).size()
			ok = ok and ResourceLoader.exists(GameState.get_location_scene_path())
			check(ok, "%s/%s carga en el primer acto con su día, su plata y sus misiones" % [folder, f])
			total += 1
	GameState.new_game()
	check(total >= 9, "se probaron %d partidas viejas" % total)
