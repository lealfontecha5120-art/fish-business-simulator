extends Node
## Pruebas automáticas de la Fase 10 (Acceso Anticipado: mando en pantalla, Steam Deck y contenido).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _test_pad_prompts()
	_test_first_run_defaults()
	await _test_new_events()
	_test_new_furniture()
	Settings.set_using_pad(false)
	GameState.day_running = false
	get_tree().paused = false


func _pad(button: JoyButton, pressed := true) -> InputEventJoypadButton:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	ev.pressed = pressed
	return ev


func _key(code: Key, pressed := true) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	return ev


# --- Botones del mando en pantalla ---------------------------------------------------

func _test_pad_prompts() -> void:
	print("-- Fase 10: botones del mando en pantalla")
	Settings.reset_bindings()
	Settings.set_using_pad(false)
	var changes := [0]
	var count := func(_pad: bool) -> void: changes[0] += 1
	Settings.input_device_changed.connect(count)
	get_viewport().push_input(_pad(JOY_BUTTON_A))
	get_viewport().push_input(_pad(JOY_BUTTON_A, false))
	check(Settings.using_pad and changes[0] == 1, "al usar el mando, las ayudas pasan a sus botones")
	get_viewport().push_input(_key(KEY_W))
	get_viewport().push_input(_key(KEY_W, false))
	check(not Settings.using_pad and changes[0] == 2, "al tocar el teclado vuelven las teclas")
	Settings.input_device_changed.disconnect(count)

	# Las marcas muestran botones del mando o teclas
	check(Settings.key_text("{interact}: x") == "E: x" and Settings.key_text("{hold}: x") == tr("TOKEN_HOLD") + ": x"
		and Settings.key_text("{right_click}: x") == tr("KEY_MOUSE_RIGHT") + ": x", "con teclado: E, mantenga clic y clic derecho")
	Settings.set_using_pad(true)
	check(Settings.key_text("{interact}: x") == tr("PAD_X") + ": x", "con mando: X para usar")
	check(Settings.key_text("{hold}: x") == tr("TOKEN_HOLD_PAD") % tr("PAD_X") + ": x", "con mando: 'Mantenga X' para trabajar")
	check(Settings.key_text("{right_click}: x") == tr("PAD_RB") + ": x" and Settings.key_text("{offer_extra}") == tr("PAD_B"),
		"con mando: RB en vez del clic derecho y B para la ñapa")
	check(Settings.key_text("{move_forward}") == tr("PAD_LEFT_STICK"), "moverse es el stick izquierdo")
	Settings.set_value("hold_to_work", false)
	check(Settings.key_text(Settings.adapt_hold_text("{hold}: x")) == tr("TOKEN_TAP_PAD") % tr("PAD_X") + ": x",
		"trabajar con un toque: 'Pulse X'")
	Settings.set_value("hold_to_work", true)
	check(Settings.key_text("{interact}", true) == "E", "la página Cómo jugar siempre muestra las teclas")
	check(Settings.get_binding_text("interact", false) == "E", "el panel de cambiar teclas siempre muestra el teclado")

	# Ningún texto queda con una marca desconocida (ni en español ni en inglés)
	var known: Array[String] = ["hold", "hold_lc", "tap", "tap_lc", "right_click", "right_click_lc"]
	known.append_array(Settings.REBINDABLE_ACTIONS)
	var unknown: Array[String] = []
	var file := FileAccess.open("res://translations/textos.csv", FileAccess.READ)
	while not file.eof_reached():
		var row := file.get_csv_line()
		for i in range(1, row.size()):
			var rx := RegEx.create_from_string("\\{([a-z_]+)\\}")
			for m in rx.search_all(row[i]):
				if not known.has(m.get_string(1)) and not unknown.has(row[0]):
					unknown.append(row[0])
	check(unknown.is_empty(), "todas las marcas {…} de los textos se conocen %s" % [unknown])
	for key in ["BOARD_HOLD_TO_WORK", "GOAL_HAGGLE", "RENO_ACTION_DIRT", "SHOP_MESS_CLEAN", "GOAL_SHOP_CLEAN", "PROMPT_PHONE_PRICES"]:
		var shown := Settings.key_text(tr(key))
		check(not shown.contains("{") and not shown.to_lower().contains("clic"), "%s con mando: %s" % [key, shown.left(60)])

	# En el juego: la ayuda F1, los avisos al mirar algo y los letreros
	GameState.new_game()
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	check(site.hud.get_help_text() == tr("HELP_PAD"), "la ayuda F1 explica el mando")
	var target: Node = null
	for n in site.find_children("*", "", true, false):
		if n.has_method("get_interaction_text") and n.has_method("interact") and str(n.get_interaction_text()).contains("{interact}"):
			target = n
			break
	site.player.interactor.focused = target
	site.player.interactor._update_prompt()
	check(target != null and site.player.interactor._last_prompt.begins_with(tr("PAD_X") + ":"),
		"al mirar algo, el aviso dice el botón del mando (%s)" % site.player.interactor._last_prompt)
	var hints := site.find_children("Hint", "Label3D", true, false)
	check(not hints.is_empty() and (hints[0] as Label3D).text.begins_with(tr("PAD_X")), "los letreros cambian al botón del mando")
	Settings.set_using_pad(false)
	check((hints[0] as Label3D).text.begins_with("E") and site.hud.get_help_text() != tr("HELP_PAD"), "y vuelven a la tecla con el teclado")
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()


# --- Steam Deck y primera vez ---------------------------------------------------------

func _test_first_run_defaults() -> void:
	print("-- Fase 10: primera vez (Steam Deck e idioma)")
	var saved: Dictionary = Settings.values.duplicate()
	check(not Settings.DEFAULTS["show_fps"], "el contador de FPS empieza apagado (F3 lo muestra)")
	Settings.values = Settings.DEFAULTS.duplicate()
	Settings.apply_first_run_defaults(1280, "es")
	check(is_equal_approx(Settings.values["ui_scale"], 1.2) and Settings.values["window_mode"] == Settings.WindowMode.BORDERLESS
		and Settings.values["language"] == "es", "en la Steam Deck (1280×800): pantalla completa y texto al 120 %")
	Settings.values = Settings.DEFAULTS.duplicate()
	Settings.apply_first_run_defaults(1920, "pt")
	check(is_equal_approx(Settings.values["ui_scale"], 1.0) and Settings.values["window_mode"] == Settings.WindowMode.WINDOWED
		and Settings.values["language"] == "en", "en un monitor normal todo queda igual; con el sistema en otro idioma, inglés")
	Settings.values = Settings.DEFAULTS.duplicate()
	Settings.apply_first_run_defaults(2560, "es")
	check(Settings.values["language"] == "es", "con el sistema en español, español")
	Settings.values = saved
	Settings.apply_all()


# --- Eventos nuevos: matrimonio y competencia ----------------------------------------------

func _street_site() -> WorkSite:
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	return site


func _ready_fish(order: FishOrder) -> FishItem:
	var f := FishItem.create(GameState.get_species(order.species_id), 0.6, 99.0)
	for step in order.required_steps():
		f.add_step(step)
	return f


func _test_new_events() -> void:
	print("-- Fase 10: eventos nuevos (matrimonio y competencia)")
	GameState.new_game()
	GameState.missions_done.assign(GameState.missions.map(func(m: GoalData) -> String: return m.id))  # sin premios de misiones
	GameState.reputation = 3.0
	GameState.day = 6
	var types := {}
	for i in 400:
		for ev: Dictionary in GameState._roll_street_events():
			types[ev.type] = true
	check(types.has("wedding") and types.has("rival"), "a veces llegan el pedido del matrimonio y la competencia")
	GameState.reputation = 1.0
	GameState.day = 2
	types = {}
	for i in 400:
		for ev: Dictionary in GameState._roll_street_events():
			types[ev.type] = true
	check(not types.has("wedding") and not types.has("rival"), "al comienzo (poca reputación, primeros días) no llegan")
	check(not GameState.get_zone("barrio").customer_weights.has("boda"), "la organizadora solo llega como evento")

	# Matrimonio: encarga varios pescados aunque la fila esté llena y no haya pescado
	GameState.new_game()
	GameState.missions_done.assign(GameState.missions.map(func(m: GoalData) -> String: return m.id))
	GameState.reputation = 3.0
	var site := await _street_site()
	for i in GameState.balance.max_queue:
		var filler := site.spawner.spawn_passerby(true, "habitual")
		site.spawner.add_to_queue(filler, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	var planner := site.events.fire("wedding") as Customer
	check(planner != null and planner.ctype.id == "boda", "llega la organizadora del matrimonio")
	site.spawner.on_customer_decide(planner)
	check(site.spawner.queue.has(planner) and planner.quantity >= 4 and planner.order != null
		and planner.order.prep in [FishOrder.Prep.CLEAN, FishOrder.Prep.STEAKS], "encarga de 4 a 6 pescados limpios o en postas (aunque no haya pescado y la fila esté llena)")
	var most_patient := 0.0
	for t: CustomerType in GameState.customer_types:
		if t.id != "boda":
			most_patient = maxf(most_patient, t.patience_multiplier)
	check(planner.ctype.patience_multiplier >= most_patient * 1.5 and planner.max_patience >= GameState.balance.customer_patience_seconds * 3.0,
		"tiene mucha más paciencia que cualquier otro cliente")
	var rep := GameState.reputation
	var money := GameState.money
	for i in planner.quantity:
		var f := _ready_fish(planner.order)
		site.add_child(f)
		site.spawner.serve(planner, f)
	check(int(GameState.stats["wedding"]) == 1 and GameState.reputation > rep + GameState.balance.wedding_rep_bonus * 0.9 and GameState.money > money,
		"al entregarlo todo cobra y sube la reputación")
	GameState.advance_minutes(24 * 60)
	check(site.menus["summary"]._body.text.contains(tr("SUMMARY_WEDDING_DONE")), "el resumen cuenta el pedido del matrimonio")
	site.menus["summary"].close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false

	GameState.new_game()
	GameState.reputation = 3.0
	site = await _street_site()
	planner = site.events.fire("wedding") as Customer
	site.spawner.on_customer_decide(planner)
	rep = GameState.reputation
	site.spawner.on_customer_gave_up(planner)
	check(int(GameState.stats["wedding"]) == -1 and GameState.reputation < rep, "si se cansa de esperar, baja la reputación")

	# Competencia: los clientes pagan menos el resto del día y hay un puesto más allá
	var stall := site.events.fire("rival") as Node3D
	check(is_equal_approx(GameState.day_price_factor, GameState.balance.rival_price_factor) and int(GameState.stats["rival"]) == 1,
		"con la competencia los clientes aceptan pagar menos")
	check(stall != null and stall.is_inside_tree() and absf(stall.global_position.x - site.cart.global_position.x) > 10.0
		and not stall.find_children("*", "Label3D", true, false).is_empty(), "aparece el puesto de la competencia con su letrero, más allá de la carretilla")
	check(stall.find_children("*", "CollisionObject3D", true, false).is_empty(), "el puesto no estorba el paso (sin choques)")
	for i in 4:
		site.cart.buy_fish(GameState.get_species("mojarra"))
	var c := site.spawner.spawn_passerby(true, "habitual")
	seed(7)
	GameState.day_price_factor = 1.0
	site.spawner.on_customer_decide(c)
	var full_price := c.max_price_per_kg
	var c2 := site.spawner.spawn_passerby(true, "habitual")
	seed(7)
	GameState.day_price_factor = GameState.balance.rival_price_factor
	site.spawner.on_customer_decide(c2)
	check(c2.max_price_per_kg > 0.0 and c2.max_price_per_kg < full_price, "un cliente igual paga menos con la competencia ($%.2f contra $%.2f por kilo)" % [c2.max_price_per_kg, full_price])
	GameState.advance_minutes(24 * 60)
	check(site.menus["summary"]._body.text.contains(tr("SUMMARY_RIVAL")), "el resumen avisa que hubo competencia")
	site.menus["summary"].close()
	site.events.clear_all()
	await get_tree().process_frame
	check(not is_instance_valid(stall), "al terminar el día el puesto se va")
	GameState.start_day()
	check(is_equal_approx(GameState.day_price_factor, 1.0), "al día siguiente los precios vuelven a lo normal")
	GameState.day_running = false
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()


# --- Muebles nuevos ---------------------------------------------------------------------------

func _test_new_furniture() -> void:
	print("-- Fase 10: muebles nuevos")
	var expected := {"flag_colombia": FurnitureData.Category.DECOR, "hammock": FurnitureData.Category.LIVING,
		"armchair": FurnitureData.Category.LIVING, "palm_large": FurnitureData.Category.DECOR}
	for id: String in expected:
		var f := GameState.get_furniture(id)
		check(f != null and f.category == expected[id] and tr(f.name_key) != f.name_key, "existe el mueble '%s' con su nombre" % id)
	var flag := FurnitureVisual.build(GameState.get_furniture("flag_colombia"))
	check(flag.get_child_count() >= 5, "la bandera tiene asta y tres franjas")
	flag.free()
	var hammock := FurnitureVisual.build(GameState.get_furniture("hammock"))
	check(hammock.get_child_count() >= 14, "la hamaca tiene postes, tela de rayas y cuerdas")
	hammock.free()
	check(GameState.get_furniture("hammock").comfort > 0 and GameState.get_furniture("flag_colombia").decor_points > 0,
		"la hamaca da comodidad en la casa y la bandera decora la pescadería")
	check(FurnitureData.HOME_CATEGORIES.has(FurnitureData.Category.DECOR) and FurnitureData.SHOP_CATEGORIES.has(FurnitureData.Category.DECOR),
		"la bandera y la matera se pueden poner en la casa y en la pescadería")
