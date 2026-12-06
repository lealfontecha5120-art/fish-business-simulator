extends Node
## Pruebas de la Fase 25: el texto que hay que leer también en la interfaz (aspecto 7b) y la comodidad (P-50, P-80).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _run()


func _run() -> void:
	print("== Pruebas de la Fase 25 ==")
	await _test_queue_card()
	await _test_station_prompt_says_slow()
	await _test_close_day_now()
	await _test_first_box_arrow()


## P-41: la tarjeta "Fila" dice el pedido de los primeros de la fila y la oferta de quien regatea, aunque los globos 3D
## queden tapados; se apaga con la opción y no sale en la finca.
func _test_queue_card() -> void:
	print("-- Fase 25: la fila en la interfaz")
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	var hud: Node = site.get("hud")
	check(hud.call("queue_text") == "", "sin nadie en la fila, la tarjeta no sale")
	var orders: Array[FishOrder] = []
	for i in 5:
		var c := site.spawner.spawn_passerby(true, "habitual")
		var order := FishOrder.new("mojarra", FishOrder.Prep.WHOLE)
		orders.append(order)
		site.spawner.add_to_queue(c, order)
	for c in site.spawner.queue:
		c.state = Customer.State.WAITING
	var text: String = hud.call("queue_text")
	var first := site.spawner.queue[0]
	check(text.begins_with(tr("HUD_QUEUE_TITLE")) and text.contains(tr("HUD_QUEUE_ROW") % [1, first.get_type_name(), first.get_order_text().replace(" ", "\u00a0")]),
		"la tarjeta dice el pedido del primero de la fila")
	check(text.contains(tr("HUD_QUEUE_ROW") % [3, site.spawner.queue[2].get_type_name(), site.spawner.queue[2].get_order_text().replace(" ", "\u00a0")])
		and not text.contains("4. ") and text.contains(tr("HUD_QUEUE_MORE") % 2), "muestra tres y cuenta los demás")
	var fish := FishItem.create(GameState.get_species("mojarra"), 1.0, 100.0)
	add_child(fish)
	first.start_haggle(fish, 10.0, 8.0, 0.0)
	text = hud.call("queue_text")
	check(text.contains(tr("HUD_QUEUE_HAGGLE") % [first.get_type_name(), tr(fish.species.name_key), GameState.format_money(8.0),
		GameState.format_money(10.0)]), "quien regatea sale con el pescado, su oferta y lo que usted pide")
	hud.call("_update_status")
	check(hud.get("_queue_card").visible, "la tarjeta se ve")
	var before: bool = Settings.get_value("queue_card")
	Settings.set_value("queue_card", false)
	check(hud.call("queue_text") == "", "con la opción apagada, no sale")
	Settings.set_value("queue_card", before)
	site.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


## Aspecto 7b: la estación que no da abasto lo dice también en el aviso de la interfaz al mirarla (el letrero 3D se tapa
## o se ve chico de lejos).
func _test_station_prompt_says_slow() -> void:
	print("-- Fase 25: la estación que se mira dice si no da abasto")
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	var site: PlantSite = load(GameState.PLANT_SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	var p := GameState.plant
	for st: Plant.Station in p.lines[0].stations:
		if not st.machine:
			st.operator = true
	var slow := p.slow_station(0)
	var found := false
	var idle_clean := true
	var others_clean := true
	for node in site.find_children("*", "PlantStation", true, false):
		var station := node as PlantStation
		if station.line != 0:
			continue
		var text := station.get_interaction_text()
		var st: Plant.Station = p.lines[0].stations[station.index]
		var slow_hint := tr("PLANT_PROMPT_SLOW_MACHINE_HINT" if station.machine else "PLANT_PROMPT_SLOW_HINT")
		if station.index == slow and (st.busy() or not st.queue.is_empty()):
			found = text.contains(slow_hint)
		elif station.index == slow:
			# Sin trabajo encima (esperando una bandeja): no lo dice. Con una bandeja esperando, sí.
			idle_clean = not text.contains(slow_hint)
			st.queue.append(p.lines[0].stations[0].queue[0] if not p.lines[0].stations[0].queue.is_empty() else {})
			found = station.get_interaction_text().contains(slow_hint)
			st.queue.pop_back()
		elif text.contains(tr("PLANT_PROMPT_SLOW_HINT")) or text.contains(tr("PLANT_PROMPT_SLOW_MACHINE_HINT")):
			others_clean = false
	check(slow >= 0 and found, "al mirar la estación que no da abasto, el aviso de la interfaz lo dice")
	check(others_clean, "las demás estaciones no lo dicen")
	check(idle_clean, "esperando una bandeja, no dice que no da abasto")
	site.queue_free()
	await get_tree().process_frame


## P-50: "Cerrar el día ahora" en la pausa cierra el día (sale el resumen y la partida queda guardada con el día
## terminado); solo se ofrece con el día andando.
func _test_close_day_now() -> void:
	print("-- Fase 25: cerrar el día ahora desde la pausa")
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = true
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	site.spawner.auto_spawn = false
	var pause: Node = null
	for n in site.find_children("*", "CanvasLayer", true, false):
		if n.has_method("resume") and n.get("end_day_button") != null:
			pause = n
	check(pause != null, "la pausa tiene el botón de cerrar el día")
	if pause == null:
		site.queue_free()
		return
	GameState.money = 77.0
	GameState.advance_minutes(120.0)
	check(GameState.day_running, "el día va andando")
	pause.call("open")
	var button: Button = pause.get("end_day_button")
	check(button.visible, "con el día andando, la pausa ofrece cerrar el día")
	button.pressed.emit()
	check(GameState.day_running and button.text == "MENU_END_DAY_CONFIRM", "la primera pulsada pide confirmar (no cierra el día)")
	button.pressed.emit()
	check(GameState.day_running, "una segunda pulsada enseguida (doble pulsada del mando) no lo cierra")
	pause.set("_end_day_asked_at", Time.get_ticks_msec() - 1000)
	button.pressed.emit()
	for i in 3:
		await get_tree().process_frame
	check(not GameState.day_running and not pause.get("visible") and site.menus["summary"].visible,
		"al cerrarlo, la pausa se va y sale el resumen del día (day_running %s, pausa %s, resumen %s)"
			% [GameState.day_running, pause.get("visible"), site.menus["summary"].visible])
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SaveGame.path)) if FileAccess.file_exists(SaveGame.path) else null
	var saved: Dictionary = parsed if parsed is Dictionary else {}
	check(FileAccess.file_exists(SaveGame.path) and bool(saved.get("day_finished", false)),
		"la partida queda guardada con el día terminado: salir ahora no pierde nada")
	pause.call("open")
	check(not (pause.get("end_day_button") as Button).visible, "en el resumen ya no se ofrece")
	pause.call("resume")
	get_tree().paused = false
	site.queue_free()
	await get_tree().process_frame


## P-80: en la finca, hasta la primera caja, la flecha dorada señala enseguida la estación que hay que trabajar (sin
## esperar a que el jugador parezca perdido); en la calle sigue esperando.
func _test_first_box_arrow() -> void:
	print("-- Fase 25: la flecha a la estación hasta la primera caja")
	GameState.game_active = false
	GameState.new_game()
	GameState.enter_plant_directly()
	var site: PlantSite = load(GameState.PLANT_SCENE).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	check(site.guide_without_waiting(), "antes de la primera caja, la finca guía sin esperar")
	var target := site.get_objective_target()
	site.player.global_position = target.global_position + Vector3(12, 0, 0) if target else site.player.global_position
	site._on_objective_tick()
	check(target != null and site.guide_arrow.visible and site.guide_arrow.get_target() == target,
		"la flecha está sobre la estación que hay que trabajar desde el primer momento")
	site.player.global_position = target.global_position if target else site.player.global_position
	site._on_objective_tick()
	check(not site.guide_arrow.visible, "estando ya ahí, la flecha se quita")
	site.queue_free()
	await get_tree().process_frame
	var plain: Node = (load("res://world/day_site.gd") as GDScript).new()
	check(not plain.call("guide_without_waiting"), "los demás lugares esperan como siempre")
	plain.free()
