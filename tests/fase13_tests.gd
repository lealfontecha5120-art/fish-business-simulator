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
	# Pasos 3 a 6: la finca, la banda, la enlatadora, operarios y tableros.
	await _test_finca_scene()
	await _test_first_box_in_scene()
	await _test_board_door_and_day_end()
	# Paso 2: la mudanza a Noruega.
	await _test_transition()
	_test_act2_missions()
	await _test_moderator_finca()
	await _test_plant_menus_fit()
	# Revisión ronda 1.
	await _test_review_round1()
	await _test_review_round2()
	await _test_review_round3()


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
	check(lines[0].door_boxes == 0 and lines[1].door_cost() == lines[1].door_boxes * lines[1].base_profit and lines[1].door_boxes > 0
		and is_equal_approx(lines[1].base_profit, lines[0].base_profit * 2.0),
		"la primera línea está abierta; la segunda paga el doble por caja y su puerta cuesta %d cajas (%s)" % [lines[1].door_boxes, GameState.format_money(lines[1].door_cost())])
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
	check(GameState.SAVE_VERSION >= 2, "el formato de las partidas es la versión 2 o más nueva (%d)" % GameState.SAVE_VERSION)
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
	check(int(saved.version) == GameState.SAVE_VERSION and int(saved.act) == 2 and (saved.company as Dictionary).has("plant"),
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


## Abre la finca (acto 2, planta nueva) sin cambiar de escena ni guardar. Devuelve la escena.
func _open_finca() -> PlantSite:
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	GameState.money = 50.0
	var site: PlantSite = load(GameState.PLANT_SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	return site


func _close_finca(site: Node) -> void:
	get_tree().paused = false
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()


func _test_finca_scene() -> void:
	print("-- Fase 13: la finca en gris")
	var site := await _open_finca()
	check(GameState.day_running and GameState.is_plant() and site.line_views.size() == GameState.lines_data.size()
		and site.line_views.filter(func(v: PlantLineView) -> bool: return v.visible).size() == 2,
		"la finca abre con el día corriendo y las dos líneas del galpón a la vista (las demás, en sus edificios cerrados)")
	var v0: PlantLineView = site.line_views[0]
	var v1: PlantLineView = site.line_views[1]
	check(v0.stations.size() == 5 and v0.stations[3].machine and v0.board.visible and v0.cold_spot != null,
		"la línea 1 tiene sus cinco estaciones (la cuarta es la enlatadora), su tablero y su cuarto frío")
	check(v1.tarp != null and v1.tarp.visible and v1.door != null and not v1.board.visible
		and v1.door.get_interaction_text().contains(GameState.format_money(GameState.lines_data[1].door_cost())),
		"la línea 2 está tapada con su lona y su puerta dice el precio (%s)" % v1.door.get_interaction_text())
	check(site.office != null and site.cabin != null and site.truck != null and site.truck_spot != null,
		"están la oficina, la cabaña y el camión en el patio de carga")
	var objective := site.get_objective_text()
	check(objective.contains(tr("ST_RECEPTION")) and site.get_objective_target() == v0.stations[0],
		"el objetivo dice que trabaje la bandeja en la recepción y la flecha la señala (%s)" % objective)
	# Al cambiar el idioma, los letreros de la finca también cambian (sin volver a entrar).
	TranslationServer.set_locale("en")
	await get_tree().process_frame
	await get_tree().process_frame
	var board_label := v0.board.get_node("Label") as Label3D
	var en_text := tr("SIGN_LINE") % [1, tr("LINE_MACKEREL")]
	var station_label := v0.stations[1].get_node("Name") as Label3D
	var door_label := v1.door.get_node("Label") as Label3D
	check(board_label.text == en_text and station_label.text == "ST_GUTTING" and door_label.text.contains(tr("LINE_HERRING")),
		"al cambiar al inglés, el tablero, las estaciones y la puerta se leen en inglés (%s; %s)" % [board_label.text, door_label.text])
	TranslationServer.set_locale("es")
	await get_tree().process_frame
	# Las temporadas de la calle no se anuncian en la finca (no cambian nada allá).
	var toast := str(site.hud._toast_current.get("text", ""))
	check(not toast.contains(tr("SEASON_TODAY").split("%")[0].strip_edges()) or GameState.active_season() == null,
		"el aviso de la mañana en la finca no anuncia temporadas de la calle")
	await _close_finca(site)


## Trabaja a mano una estación de la escena (como mantener pulsado) hasta terminar su bandeja.
func _work_station(station: PlantStation) -> bool:
	for i in 80:
		if not station.needs_work():
			return i > 0
		station.work(0.1)
	return false


func _test_first_box_in_scene() -> void:
	print("-- Fase 13: la primera caja en la finca")
	var site := await _open_finca()
	var v0: PlantLineView = site.line_views[0]
	var p := GameState.plant
	var money_before := GameState.money
	var ok := true
	for si in [0, 1, 2]:
		ok = ok and _work_station(v0.stations[si])
		p.tick(0.05)
	check(ok and p.lines[0].stations[0].learned and p.lines[0].stations[2].learned,
		"la bandeja pasa por la recepción, el eviscerado y el corte a mano (mantener pulsado)")
	check(site.get_objective_text().contains(tr("MACHINE_CANNER")) and site.get_objective_target() == v0.stations[3],
		"el objetivo pasa a la enlatadora (trabaja sola o con su minijuego)")
	site.player.global_position = v0.work_spot(3) + Vector3(0, 0.2, 0.3)
	# Fallar el minijuego no quita nada y deja esperar un momento.
	site.gauge.set_active(true)
	site.gauge.needle = 0.05
	v0.stations[3].interact(site.player)
	check(p.machine_ready(0) and v0.stations[3]._cooldown > 0.0, "fallar el minijuego no quita nada (la bandeja sigue en la máquina)")
	v0.stations[3]._cooldown = 0.0
	site.gauge.needle = 0.5
	v0.stations[3].interact(site.player)
	check(not p.machine_ready(0) and p.lines[0].stations[4].queue.size() + int(p.lines[0].stations[4].busy()) == 1,
		"un acierto con la aguja en verde la sella al momento")
	ok = _work_station(v0.stations[4])
	check(ok and p.lines[0].cold.size() + p.truck_boxes.size() == 1, "el empaque deja la caja en el cuarto frío")
	for i in 60:
		p.tick(0.1)
	await get_tree().process_frame
	var paid := snappedf(p.lines[0].data.base_profit * 1.1, 0.01)
	var rewards := float(GameState.stats.get("mission_rewards", 0.0)) + float(GameState.stats.get("notebook_rewards", 0.0))
	check(is_equal_approx(float(GameState.stats.get("plant_sales", 0.0)), paid) and is_equal_approx(GameState.money, money_before + paid + rewards)
		and int(GameState.stats.get("boxes_sold", 0)) == 1,
		"el camión se la lleva y paga %s (con el +10 %%); plata %s → %s" % [GameState.format_money(paid),
			GameState.format_money(money_before), GameState.format_money(GameState.money)])
	check(site._first_sale_announced and GameState.missions_done.has("plant_first_box"),
		"la primera caja se celebra y cumple la misión \"La primera caja\"")
	var objective := site.get_objective_text()
	check(objective.contains(tr("ST_RECEPTION")) and site.get_objective_target() == v0.board,
		"después, el objetivo dice que contrate un operario en el tablero (%s)" % objective)
	await _close_finca(site)


func _test_board_door_and_day_end() -> void:
	print("-- Fase 13: tablero, puerta de la línea 2 y fin del día")
	var site := await _open_finca()
	var p := GameState.plant
	for st in p.lines[0].stations:
		st.learned = not st.machine
	GameState.money = 2000.0
	site.open_board(0)
	await get_tree().process_frame
	var board: PlantBoardMenu = site.menus["board"]
	var hire := board.find_child("Hire0", true, false) as Button
	# Fase 21 (jurado de la interfaz, ronda 3): sin la "✓" delante; lo que se puede comprar se ve en el botón encendido.
	check(hire != null and not hire.disabled and not hire.text.begins_with("✓"),
		"en el tablero, contratar se puede, con el botón encendido y sin \"✓\" (%s)" % (hire.text if hire else "sin botón"))
	var cost := p.hire_cost(0)
	var rewards_before := float(GameState.stats.get("mission_rewards", 0.0))
	hire.pressed.emit()
	var hire_reward := float(GameState.stats.get("mission_rewards", 0.0)) - rewards_before
	check(p.lines[0].stations[0].operator and is_equal_approx(GameState.money, 2000.0 - cost + hire_reward)
		and is_equal_approx(float(GameState.stats.get("plant_hiring", 0.0)), cost) and int(GameState.lifetime.get("plant_operators", 0)) == 1,
		"contratar cuesta %s y el operario queda en su estación" % GameState.format_money(cost))
	check(site.line_views[0].operators[0].visible, "el operario se ve en la recepción")
	var value := board.find_child("Upgrade_value", true, false) as Button
	var row_text := ""
	if value:
		for l in value.get_parent().find_children("*", "Label", true, false):
			row_text += (l as Label).text + " "
	check(value != null and row_text.contains("→") and row_text.contains(tr("BOARD_PAYS_WITH") % 2),
		"cada mejora dice antes → después y con cuántas cajas se paga (%s)" % row_text.strip_edges())
	value.pressed.emit()
	check(p.level(0, "value") == 1, "comprar la mejora la sube un nivel")
	GameState.money = 0.0
	board.refresh()
	var poor := board.find_child("Upgrade_value", true, false) as Button
	check(poor.disabled, "sin plata, el botón está apagado")
	board.close()
	GameState.money = 5000.0
	var rewards_door := float(GameState.stats.get("mission_rewards", 0.0)) + float(GameState.stats.get("notebook_rewards", 0.0))
	# La puerta de la línea 2.
	site.open_door(1)
	await get_tree().process_frame
	var door_menu: PlantDoorMenu = site.menus["door"]
	(door_menu.find_child("Open", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	var v1: PlantLineView = site.line_views[1]
	check(p.lines[1].open and not v1.tarp.visible and v1.board.visible and int(GameState.lifetime.get("plant_lines", 0)) == 2
		and is_equal_approx(GameState.money, 5000.0 - GameState.lines_data[1].door_cost() + float(GameState.stats.get("mission_rewards", 0.0)) + float(GameState.stats.get("notebook_rewards", 0.0)) - rewards_door),
		"abrir la puerta cuesta %s, quita la lona y la línea 2 queda con su tablero" % GameState.format_money(GameState.lines_data[1].door_cost()))
	check(GameState.missions_done.has("plant_line2"), "abrir la línea 2 cumple la misión \"La segunda línea\"")
	# Fin del día en la cabaña: el resumen de la empresa.
	get_tree().paused = false
	for i in 300:
		p.tick(0.2)
	site.cabin.interact(site.player)
	for i in 3:
		await get_tree().process_frame
	var summary: DaySummary = site.menus["summary"]
	var body: String = summary._body.text
	check(not GameState.day_running and summary.visible and body.contains(tr("LINE_MACKEREL")) and body.contains(tr("LINE_HERRING")),
		"dormir en la cabaña termina el día y el resumen dice cómo le fue a cada línea")
	check(body.contains(tr("SUMMARY_PLANT_SLOW_NO_OPERATOR") % tr("ST_GUTTING")),
		"y qué la frenó: el eviscerado, que no tiene operario")
	var last: Dictionary = GameState.history[GameState.history.size() - 1]
	check(str(last.get("place", "")) == GameState.PLANT_ID and float(last.get("sales", -1.0)) >= 0.0,
		"el libro de cuentas anota el día en la finca con lo que pagaron los camiones")
	check(not summary._zones_scroll.visible and not summary._map_button.visible and summary._tomorrow.text.contains(tr("SUMMARY_PLANT_TOMORROW")),
		"el plan de mañana es la finca, sin lista de lugares ni mapa")
	var day := GameState.day
	var money := GameState.money
	site.start_next_day("barrio")
	for i in 3:
		await get_tree().process_frame
	check(GameState.day == day + 1 and GameState.is_plant() and site.is_current_location() and GameState.day_running
		and is_equal_approx(GameState.money, money - p.daily_wages()),
		"el día siguiente sigue en la finca (aunque se pida otro lugar) y los operarios cobran en la mañana")
	await _close_finca(site)


## Una partida del primer acto con la pescadería del barrio abierta (y su historia), el permiso de Noruega y plata.
func _setup_act1_with_shop(money: float) -> void:
	GameState.game_active = false
	GameState.new_game()
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = Moderator.SHOP_FURNITURE.duplicate(true)
	p["floor"] = "floor_white"
	GameState.unlocked_zones.assign(["barrio", "plaza", "noruega"])
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "shop"
	GameState.zone_id = "barrio"
	for i in 8:
		GameState.history.append({"day": i + 1, "weekday": 0, "place": "local_esperanza", "mode": "shop",
			"income": 300.0, "expenses": 100.0, "profit": 100.0 + 20.0 * i, "served": 40, "reputation": 4.5})
	GameState.money = money
	GameState.day = 9


func _test_transition() -> void:
	print("-- Fase 13: la mudanza a Noruega")
	_setup_act1_with_shop(1000.0)
	check(GameState.finca_offered() and GameState.finca_problem() == "NOT_ENOUGH_MONEY",
		"con la pescadería abierta y el permiso de Noruega se ofrece la finca, aunque todavía no alcance")
	GameState.unlocked_zones.assign(["barrio", "plaza"])
	check(not GameState.finca_offered() and GameState.finca_problem() == "FINCA_NEEDS_NORWAY", "sin el permiso de Noruega no")
	GameState.unlocked_zones.assign(["barrio", "plaza", "noruega"])
	GameState.demo_override = true
	check(not GameState.finca_offered(), "en la demo no")
	GameState.demo_override = false
	# El resumen de la noche en la pescadería la ofrece; comprarla es mudarse.
	_setup_act1_with_shop(2500.0)
	var shop: Node = load(GameState.get_location_scene_path()).instantiate()
	shop.set("change_scene_on_zone_change", false)
	shop.set("autosave", false)
	add_child(shop)
	for i in 3:
		await get_tree().process_frame
	GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
	for i in 3:
		await get_tree().process_frame
	var summary: DaySummary = shop.menus["summary"]
	var see := summary.find_child("SeeFinca", true, false) as Button
	check(summary.visible and see != null, "el resumen de la noche ofrece la finca")
	see.pressed.emit()
	await get_tree().process_frame
	var finca_menu: FincaOfferMenu = shop.menus["finca"]
	check(finca_menu.visible and finca_menu._stays.text.contains(GameState.format_money(GameState.shop_remittance("local_esperanza"))),
		"la finca dice lo que se queda en Colombia y la remesa de cada noche (%s)" % finca_menu._stays.text)
	# Los últimos 7 días abiertos de la pescadería (con el de hoy, que acaba de terminar).
	var last7: Array = GameState.history.filter(func(e: Dictionary) -> bool: return e.place == "local_esperanza").slice(-7)
	var total := 0.0
	for e: Dictionary in last7:
		total += float(e.profit)
	var expected := snappedf(maxf(total / 7.0, 0.0) * 0.5, 0.01)
	check(last7.size() == 7 and is_equal_approx(GameState.shop_remittance("local_esperanza"), expected),
		"la remesa es la mitad del promedio de los últimos 7 días abiertos (%s)" % GameState.format_money(expected))
	var before_buy := GameState.money
	var buy_button := finca_menu.find_child("Buy", true, false) as Button
	check(finca_menu._first_focus == finca_menu.find_child("Back", true, false) and finca_menu.focus_delay >= 0.5,
		"la ventana de la finca abre con el foco en Volver y una pausa corta (dos \"Aceptar\" no la compran)")
	buy_button.pressed.emit()
	await get_tree().process_frame
	check(not GameState.is_plant() and is_equal_approx(GameState.money, before_buy) and buy_button.text.begins_with(tr("FINCA_BUY_SURE").split("·")[0].strip_edges()),
		"el primer clic en Comprar solo pregunta (%s)" % buy_button.text)
	# Revisión ronda 1 de la Fase 15: un doble clic no la compra (el botón queda apagado un momento).
	finca_menu._on_buy()
	await get_tree().process_frame
	check(not GameState.is_plant() and buy_button.disabled, "un doble clic en Comprar no compra la finca (el botón se apaga un momento)")
	await get_tree().create_timer(GameMenu.CONFIRM_DELAY + 0.2, true, false, true).timeout
	check(not buy_button.disabled, "y después de la pausa se puede confirmar")
	buy_button.pressed.emit()
	await get_tree().process_frame
	check(GameState.is_plant() and is_equal_approx(GameState.money, before_buy - GameState.plant_balance.finca_price + 100.0)
		and GameState.missions_done.has("finca") and (GameState.company["shops"] as Dictionary).has("local_esperanza"),
		"comprarla cuesta %s, cumple \"Una nueva vida\" (premio $100) y la pescadería queda con su encargado" % GameState.format_money(GameState.plant_balance.finca_price))
	check(not finca_menu.visible and summary.visible and summary._tomorrow.text.contains(tr("SUMMARY_FINCA_BOUGHT"))
		and summary.selected_zone == GameState.PLANT_CHOICE, "el resumen dice que mañana empieza en la finca")
	GameState.advance_day(summary.selected_zone)
	check(GameState.get_location_scene_path() == GameState.PLANT_SCENE and GameState.activity == GameState.PLANT_ID
		and GameState.get_property("local_esperanza").owned, "al día siguiente se juega en la finca y la pescadería sigue siendo suya")
	get_tree().paused = false
	shop.queue_free()
	await get_tree().process_frame
	# La remesa llega cada noche; vender la pescadería la termina.
	GameState.start_day()
	GameState.end_day()
	check(is_equal_approx(float(GameState.stats.get("remittance", 0.0)), expected) and expected > 0.0,
		"esa noche llega la remesa (%s)" % GameState.format_money(expected))
	var money := GameState.money
	var value := GameState.sale_value("local_esperanza")
	check(is_equal_approx(GameState.sell_remote_shop("local_esperanza"), value) and is_equal_approx(GameState.money, money + value)
		and GameState.total_remittance() == 0.0 and not GameState.owns_local("local_esperanza"),
		"vender la pescadería desde la finca paga %s y su remesa termina" % GameState.format_money(value))
	GameState.new_game()


func _test_act2_missions() -> void:
	print("-- Fase 13: misiones del segundo acto")
	var problems := []
	var act2 := GameState.missions.filter(func(m: GoalData) -> bool: return m.act == 2)
	var known := ["boxes_sold", "plant_operators", "plant_line_crew", "plant_lines", "plant_upgrades_count", "plant_stage",
		"plant_forklift", "trophies", "contracts_done", "star_contracts", "plant_manager", "notebook", "plant_seals", "plant_routes", "final_reached",
		"plant_boats", "plant_cages"]
	for m: GoalData in act2:
		if m.kind == GoalData.Kind.STAT and not known.has(m.stat):
			problems.append("estadística %s en %s" % [m.stat, m.id])
		for key in [m.title_key, m.description_key]:
			for lang in ["es", "en"]:
				TranslationServer.set_locale(lang)
				if tr(key) == key:
					problems.append("sin texto %s (%s)" % [key, lang])
	TranslationServer.set_locale("es")
	check(act2.size() >= 8 and problems.is_empty(), "hay %d misiones del segundo acto con sus textos %s" % [act2.size(), problems])
	_setup_act1_with_shop(5000.0)
	GameState.buy_finca()
	check(GameState.next_mission() != null and GameState.next_mission().act == 2, "en la finca la próxima misión es del segundo acto")
	GameState.lifetime["served"] = 100000
	GameState.check_goals()
	check(not GameState.missions_done.has("served_400"), "las de contar de Colombia no se cumplen en la finca")
	var first: GoalData = GameState.next_mission()
	check(is_equal_approx(GameState.mission_reward(first), maxf(first.reward, GameState.plant_balance.mission_reward_min)),
		"sin días en la finca, el premio es el mínimo de la misión (%s)" % GameState.format_money(GameState.mission_reward(first)))
	for i in 3:
		GameState.history.append({"day": 20 + i, "place": GameState.PLANT_ID, "mode": GameState.PLANT_MODE, "profit": 900.0, "sales": 1000.0})
	check(is_equal_approx(GameState.mission_reward(first), 500.0),
		"con días en la finca, el premio es medio día de lo que pagan los camiones ($500 de $1.000)")
	GameState.new_game()


func _test_moderator_finca() -> void:
	print("-- Fase 13: la finca en el modo moderador")
	var finca := Moderator.PLACES.find(["finca", "plant"])
	check(finca >= 0 and Moderator.place_name(finca) == tr("MOD_PLACE_FINCA") and Moderator.place_region(finca) == "plant",
		"el moderador tiene la finca en su lista (sin temporadas de la calle)")
	GameState.game_active = false
	GameState.new_game()
	Moderator.apply(finca, 20, 0, 5.0, true, true)
	check(GameState.moderator and GameState.is_plant() and GameState.plant.lines.all(func(l: Plant.Line) -> bool: return l.open)
		and GameState.plant.hire_problem(0, 1) == "" and GameState.get_location_scene_path() == GameState.PLANT_SCENE,
		"con todo abierto, la finca tiene sus dos líneas y se puede contratar en cada estación")
	check(Moderator.current_place() == finca and Moderator.events_here().is_empty(), "y no hay eventos de la calle en la finca")
	Moderator.apply(0, 20, 0, 5.0, true, false)
	check(not GameState.is_plant() and GameState.zone_id == "barrio" and GameState.activity == "", "ir al barrio vuelve al primer acto")
	GameState.new_game()


## Los menús de la finca caben en la Steam Deck (1280×800 con el texto al 120 %), en español e inglés.
func _test_plant_menus_fit() -> void:
	print("-- Fase 13: los menús de la finca caben en la Steam Deck")
	var site := await _open_finca()
	GameState.plant.open_line(1)
	GameState.money = 50000.0
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	var cut: Array[String] = []
	for scale in [1.2, 1.4]:
		root.content_scale_factor = scale
		for loc in ["es", "en"]:
			TranslationServer.set_locale(loc)
			var what := "%s %d %%" % [loc, roundi(scale * 100)]
			site.open_board(0)
			await _expect_fits(site.menus["board"], "tablero " + what, cut)
			site.open_menu("office")
			await _expect_fits(site.menus["office"], "oficina " + what, cut)
			site.open_door(1)
			await _expect_fits(site.menus["door"], "puerta " + what, cut)
			site.open_menu("finca")
			await _expect_fits(site.menus["finca"], "finca " + what, cut)
	TranslationServer.set_locale("es")
	root.size = old_size
	root.content_scale_factor = old_scale
	check(cut.is_empty(), "el tablero, la oficina, la puerta y la finca caben en la Steam Deck al 120 y al 140 %% en los dos idiomas %s" % [cut])
	await _close_finca(site)


func _expect_fits(node: Node, what: String, cut: Array[String]) -> void:
	for i in 3:
		await get_tree().process_frame
	var visible := get_tree().root.get_visible_rect()
	var found := false
	for scroll in node.find_children("PanelScroll", "ScrollContainer", true, false):
		if not (scroll as Control).is_visible_in_tree():
			continue
		found = true
		var panel := (scroll as Node).get_child(0).get_child(0) as Control
		var r := panel.get_global_rect()
		if not visible.grow(1.0).encloses(r):
			cut.append("%s %s" % [what, r])
	if not found:
		cut.append("%s: no se abrió" % what)
	if node is GameMenu:
		(node as GameMenu).close()


## Revisión ronda 1 de la Fase 13: el borde de la finca, el local sin terminar al mudarse, "Equipo completo" por
## línea, sin temporadas de la calle en la finca, el foco del tablero después de comprar y cuánto falta.
func _test_review_round1() -> void:
	print("-- Fase 13: revisión ronda 1")
	var site := await _open_finca()
	check(site.world_parts.has("bounds") and (site.world_parts["bounds"] as StaticBody3D).get_child_count() == 4,
		"la finca tiene un borde que no deja salir caminando")
	site.player.global_position = Vector3(0, -10, 0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(site.player.global_position.distance_to(site.player_spawn) < 0.5, "si el jugador cae por debajo del piso, vuelve a la recepción")
	# El foco del tablero: abre en el primer botón que se puede usar y, al contratar el corte (después viene la máquina,
	# sin botón), queda en un botón de la lista y no en Cerrar.
	var p := GameState.plant
	for st in p.lines[0].stations:
		st.learned = not st.machine
	GameState.money = 5000.0
	site.open_board(0)
	await get_tree().process_frame
	var board: PlantBoardMenu = site.menus["board"]
	check(board._first_focus != null and board._first_focus.name == "Hire0", "el tablero abre con el foco en el primer botón que se puede usar (%s)" % (board._first_focus.name if board._first_focus else "nada"))
	(board.find_child("Hire2", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	var focus := get_viewport().gui_get_focus_owner()
	check(focus != null and focus is Button and focus.name != "Close" and not (focus as Button).disabled,
		"después de contratar el corte el foco queda en otro botón de compra (%s), no en Cerrar" % (focus.name if focus else "nada"))
	GameState.money = 1.0
	board.refresh()
	var poor := board.find_child("Upgrade_value", true, false) as Button
	check(poor.disabled and poor.text.contains(GameState.format_money(p.upgrade_cost(0, "value") - 1.0)),
		"sin plata, el botón dice cuánto falta (%s)" % poor.text)
	board.close()
	# Sin temporadas de la calle en la finca (el skrei es del mayorista de la calle de Noruega).
	GameState.day = 9
	# Desde la Fase 15 la finca tiene sus temporadas (región "plant"), pero nunca las de la calle.
	check((GameState.active_season() == null or GameState.active_season().region == "plant") and GameState.active_season(9, "norway") != null,
		"en la finca no hay temporada de la calle, aunque en la calle de Noruega sea el skrei")
	await _close_finca(site)
	# "Equipo completo" es una línea entera: dos operarios en cada línea no la cumplen.
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	GameState.money = 50000.0
	GameState.plant.open_line(1)
	for li in [0, 1]:
		for st in GameState.plant.lines[li].stations:
			st.learned = not st.machine
		GameState.hire_operator(li, 0)
		GameState.hire_operator(li, 1)
	check(GameState.plant.operators_total() == 4 and not GameState.missions_done.has("plant_crew"),
		"con dos operarios en cada línea no se cumple \"Equipo completo\"")
	GameState.hire_operator(0, 2)
	GameState.hire_operator(0, 4)
	check(GameState.missions_done.has("plant_crew"), "con la línea 1 completa, sí")
	# Un local de pescadería comprado y sin terminar se vende al mudarse (al 90 %).
	_setup_act1_with_shop(5000.0)
	var plaza := GameState.get_local("local_plaza")
	var pp := GameState.get_property("local_plaza")
	pp["owned"] = true
	pp["completed"] = false
	var expected := snappedf(plaza.price * GameState.balance.ready_resale_fraction, 0.01)
	var before := GameState.money
	check(is_equal_approx(GameState.unfinished_shops_value(), expected), "la finca avisa que el local sin terminar se vende al mudarse")
	GameState.buy_finca()
	check(not GameState.owns_local("local_plaza") and not (GameState.company["shops"] as Dictionary).has("local_plaza")
		and is_equal_approx(GameState.money, before - GameState.plant_balance.finca_price + expected + 100.0),
		"al mudarse se vende el local sin terminar por %s" % GameState.format_money(expected))
	GameState.new_game()
	# "Una nueva vida" es la última misión del primer acto que guía; desde la Fase 24 (D-431) solo la siguen metas chicas
	# de contar, que se cumplen solas y nunca la tapan en el HUD.
	var act1 := GameState.missions.filter(func(m: GoalData) -> bool: return m.act == 1)
	var finca_at := act1.map(func(m: GoalData) -> String: return m.id).find("finca")
	var after_ok := finca_at >= 0
	for i in range(finca_at + 1, act1.size()):
		after_ok = after_ok and act1[i].kind == GoalData.Kind.STAT
	check(after_ok, "la misión de la finca es la última del primer acto que guía (después, solo metas chicas de contar)")


## Revisión ronda 2 de la Fase 13: Tab en el resumen de la finca no abre el mapa de Colombia ni se compran locales
## desde la finca; la confirmación de la compra dice que hay que pulsar otra vez; al cerrar la ventana el foco vuelve a
## "Ver la finca"; después de contratar, el foco pasa al botón siguiente; el borde se prueba caminando; la versión más
## larga de la ventana de la finca cabe en la Steam Deck al 140 %; y el ícono del cuarto frío lleno.
func _test_review_round2() -> void:
	print("-- Fase 13: revisión ronda 2")
	var site := await _open_finca()
	# El borde, caminando (corriendo) hacia los cuatro lados y a una esquina durante tres segundos.
	var player := site.player
	player.set_physics_process(false)
	var r := FincaBuilder.BOUNDS
	var outside: Array[String] = []
	var runs := [[Vector3(r.position.x + 3.0, 0.15, -4.0), Vector3(-1, 0, 0)], [Vector3(r.end.x - 3.0, 0.15, -4.5), Vector3(1, 0, 0)],
		[Vector3(-20.0, 0.15, r.position.y + 3.0), Vector3(0, 0, -1)], [Vector3(-20.0, 0.15, r.end.y - 3.0), Vector3(0, 0, 1)],
		[Vector3(r.end.x - 3.0, 0.15, r.end.y - 3.0), Vector3(1, 0, 1).normalized()]]
	for run: Array in runs:
		player.global_position = run[0]
		player.velocity = Vector3.ZERO
		for i in 180:
			var dir: Vector3 = run[1]
			player.velocity = Vector3(dir.x * player.sprint_speed, player.velocity.y - 9.8 / 60.0, dir.z * player.sprint_speed)
			player.move_and_slide()
			await get_tree().physics_frame
		var pos := player.global_position
		if not r.grow(-0.3).has_point(Vector2(pos.x, pos.z)):
			outside.append("%s → %s" % [run[0], pos])
	player.set_physics_process(true)
	player.global_position = site.player_spawn
	check(outside.is_empty(), "corriendo tres segundos contra los cuatro lados y una esquina, el jugador no sale de la finca %s" % [outside])
	# El ícono de "Cuarto frío lleno" sale cuando el cuarto se llena y se va cuando hay lugar.
	var p := GameState.plant
	var view: PlantLineView = site.line_views[0]
	for i in p.cold_capacity(0):
		p.lines[0].cold.append({"base": 6.0, "fresh": 100.0})
	view._update_signs()
	var full_icon := view.cold_icon.visible and view.cold_label.text == tr("SIGN_COLD_FULL")
	p.lines[0].cold.clear()
	view._update_signs()
	check(full_icon and not view.cold_icon.visible, "con el cuarto frío lleno sale su ícono y su letrero, y se van cuando hay lugar")
	# En la finca, el mapa de la ciudad no se abre (ni pidiéndolo) y los locales de Colombia no se compran.
	site.open_menu("map")
	check(not site.menus["map"].visible, "la finca no abre el mapa de la ciudad")
	GameState.money = 50000.0
	check(GameState.local_purchase_problem("local_plaza") == "LOCAL_FROM_FINCA", "desde la finca no se compran locales en Colombia")
	# Tab en el resumen de la noche de la finca no abre nada.
	var summary: DaySummary = site.menus["summary"]
	GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
	for i in 3:
		await get_tree().process_frame
	summary._focus_blocked_until = 0
	var tab := InputEventAction.new()
	tab.action = "tablet"
	tab.pressed = true
	summary._input(tab)
	await get_tree().process_frame
	check(summary.visible and not site.menus["map"].visible, "Tab en el resumen de la noche de la finca no abre el mapa de Colombia")
	summary.close()
	get_tree().paused = false
	# Después de contratar, el foco pasa al botón que quedó en su lugar (el siguiente), no al primero de la lista.
	GameState.start_day()
	for st in p.lines[0].stations:
		st.learned = not st.machine
	GameState.money = 5000.0
	site.open_board(0)
	await get_tree().process_frame
	var board: PlantBoardMenu = site.menus["board"]
	var index := board._order.find("Hire2")
	(board.find_child("Hire2", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	var focus := get_viewport().gui_get_focus_owner()
	check(focus != null and focus.name == board._order[index], "después de contratar, el foco queda en el botón siguiente (%s, %s)"
		% [focus.name if focus else "nada", board._order[index]])
	board.close()
	await _close_finca(site)
	# La ventana de la finca en su versión más larga (primer acto, con un local sin terminar y la pregunta hecha) cabe
	# en la Steam Deck al 140 % en los dos idiomas; la pregunta no repite el aviso del viaje de ida.
	_setup_act1_with_shop(5000.0)
	var pp := GameState.get_property("local_plaza")
	pp["owned"] = true
	pp["completed"] = false
	var shop: Node = load(GameState.get_location_scene_path()).instantiate()
	shop.set("change_scene_on_zone_change", false)
	shop.set("autosave", false)
	add_child(shop)
	for i in 3:
		await get_tree().process_frame
	var finca_menu: FincaOfferMenu = shop.menus["finca"]
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	root.content_scale_factor = 1.4
	var cut: Array[String] = []
	var texts: Array[String] = []
	for loc in ["es", "en"]:
		TranslationServer.set_locale(loc)
		finca_menu.open()
		finca_menu._on_buy()
		texts.append(finca_menu._message.text)
		check(finca_menu._unfinished.visible and finca_menu._armed and not GameState.is_plant(), "la pregunta está hecha y el local sin terminar a la vista (%s)" % loc)
		await _expect_fits(finca_menu, "finca armada " + loc, cut)
	TranslationServer.set_locale("es")
	root.size = old_size
	root.content_scale_factor = old_scale
	check(cut.is_empty(), "la ventana de la finca más larga cabe en la Steam Deck al 140 %% en los dos idiomas %s" % [cut])
	check(texts[0] == TranslationServer.get_translation_object("es").get_message("FINCA_CONFIRM_AGAIN") and texts[0] != TranslationServer.get_translation_object("es").get_message("FINCA_ONE_WAY")
		and texts[1].contains("again"), "la pregunta dice que pulse otra vez y no repite el aviso del viaje de ida (%s)" % [texts])
	# Al cerrar la ventana, el foco vuelve a "Ver la finca" y el resumen espera un momento antes de aceptar teclas.
	GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
	for i in 3:
		await get_tree().process_frame
	var summary2: DaySummary = shop.menus["summary"]
	(summary2.find_child("SeeFinca", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	finca_menu.close()
	await get_tree().process_frame
	var paused_until := summary2._focus_blocked_until
	# Ronda 3: el foco vuelve después de la pausa corta.
	await get_tree().create_timer(0.8, true).timeout
	var f2 := get_viewport().gui_get_focus_owner()
	check(f2 != null and f2.name == "SeeFinca" and paused_until > Time.get_ticks_msec() - 800,
		"al cerrar la ventana de la finca el foco vuelve a \"Ver la finca\" con una pausa corta (%s)" % (f2.name if f2 else "nada"))
	summary2.close()
	get_tree().paused = false
	shop.queue_free()
	await get_tree().process_frame
	GameState.new_game()


func _tab_key(pressed: bool) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_TAB
	ev.keycode = KEY_TAB
	ev.pressed = pressed
	return ev


## Revisión ronda 3 de la Fase 13: cerrar la ventana de la finca sin comprar no cambia el lugar elegido para mañana;
## al cerrarla hay una pausa de verdad sin foco y después el foco vuelve a "Ver la finca"; después de comprarla el foco
## va a "Siguiente día" (no a un botón escondido); Tab de verdad en el resumen recién comprada la finca no abre el
## mapa de Colombia; y en el tablero, al comprar el último nivel de una mejora, el foco queda en el botón siguiente.
func _test_review_round3() -> void:
	print("-- Fase 13: revisión ronda 3")
	_setup_act1_with_shop(5000.0)
	var shop: Node = load(GameState.get_location_scene_path()).instantiate()
	shop.set("change_scene_on_zone_change", false)
	shop.set("autosave", false)
	add_child(shop)
	for i in 3:
		await get_tree().process_frame
	GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
	for i in 3:
		await get_tree().process_frame
	var summary: DaySummary = shop.menus["summary"]
	var finca_menu: FincaOfferMenu = shop.menus["finca"]
	# Pasa la pausa del resumen recién abierto (la de la ventana de la finca tiene que ser otra, nueva).
	await get_tree().create_timer(0.8, true).timeout
	summary._select_zone("barrio")
	(summary.find_child("SeeFinca", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	finca_menu.close()
	await get_tree().process_frame
	await get_tree().process_frame
	var now := Time.get_ticks_msec()
	var focus_during := get_viewport().gui_get_focus_owner()
	check(summary.selected_zone == "barrio", "cerrar la ventana de la finca sin comprar deja el lugar que eligió el jugador (%s)" % summary.selected_zone)
	check(summary._focus_blocked_until - now > 300 and (focus_during == null or not summary.is_ancestor_of(focus_during)),
		"al cerrarla, el resumen espera un momento sin foco (un \"Aceptar\" no aprieta nada)")
	await get_tree().create_timer(0.8, true).timeout
	var focus_after := get_viewport().gui_get_focus_owner()
	check(focus_after != null and focus_after.name == "SeeFinca", "y después el foco vuelve a \"Ver la finca\" (%s)" % (focus_after.name if focus_after else "nada"))
	# Comprarla: después de la pausa, el foco va a "Siguiente día", que se ve.
	(summary.find_child("SeeFinca", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	var buy := finca_menu.find_child("Buy", true, false) as Button
	buy.pressed.emit()
	await get_tree().process_frame
	await get_tree().create_timer(GameMenu.CONFIRM_DELAY + 0.2, true, false, true).timeout
	buy.pressed.emit()
	await get_tree().create_timer(0.8, true).timeout
	var focus_bought := get_viewport().gui_get_focus_owner()
	check(GameState.is_plant() and focus_bought == summary._next_button and focus_bought.is_visible_in_tree(),
		"después de comprar la finca el foco queda en \"Siguiente día\", que se ve (%s)" % (focus_bought.name if focus_bought else "nada"))
	# Tab de verdad en ese resumen (todavía en la escena de Colombia) no abre el mapa.
	Input.parse_input_event(_tab_key(true))
	await get_tree().process_frame
	Input.parse_input_event(_tab_key(false))
	await get_tree().process_frame
	check(summary.visible and not shop.menus["map"].visible, "Tab de verdad en el resumen, recién comprada la finca, no abre el mapa de Colombia")
	summary.close()
	get_tree().paused = false
	shop.queue_free()
	await get_tree().process_frame
	# En el primer acto, Tab de verdad en el resumen sí abre el mapa (no cambió).
	_setup_act1_with_shop(100.0)
	shop = load(GameState.get_location_scene_path()).instantiate()
	shop.set("change_scene_on_zone_change", false)
	shop.set("autosave", false)
	add_child(shop)
	for i in 3:
		await get_tree().process_frame
	GameState.advance_minutes(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes + 1.0)
	await get_tree().create_timer(0.8, true).timeout
	Input.parse_input_event(_tab_key(true))
	await get_tree().process_frame
	Input.parse_input_event(_tab_key(false))
	await get_tree().process_frame
	check(shop.menus["map"].visible, "en el primer acto, Tab en el resumen sigue abriendo el mapa")
	shop.menus["map"].close()
	shop.menus["summary"].close()
	get_tree().paused = false
	shop.queue_free()
	await get_tree().process_frame
	# El tablero: al comprar el último nivel del cuarto frío, el foco pasa al botón que quedó en su lugar.
	var site := await _open_finca()
	var p := GameState.plant
	for st in p.lines[0].stations:
		st.learned = not st.machine
	p.lines[0].levels["cold"] = p.max_level("cold") - 1
	GameState.money = 50000.0
	site.open_board(0)
	await get_tree().process_frame
	var board: PlantBoardMenu = site.menus["board"]
	var index := board._order.find("Upgrade_cold")
	(board.find_child("Upgrade_cold", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	var focus := get_viewport().gui_get_focus_owner()
	check(p.is_maxed(0, "cold") and index > 0 and focus != null and focus.name == board._order[mini(index, board._order.size() - 1)]
		and focus.name != board._order[0], "al comprar el último nivel, el foco queda en el botón siguiente (%s), no arriba de todo" % (focus.name if focus else "nada"))
	board.close()
	await _close_finca(site)
	GameState.new_game()
