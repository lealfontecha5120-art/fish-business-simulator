extends Node
## Pruebas de la Fase 22, accesibilidad (aspecto 10): subtítulos, opciones y señales que no dependen del color.
## (Las del inglés van en `fase22_tests.gd`.)

var runner: Node
const HudScript := preload("res://ui/hud.gd")


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _run()


func _run() -> void:
	print("== Pruebas de la Fase 22 (accesibilidad) ==")
	await _test_subtitles_offered()
	_test_subtitles_offer_on_load()
	await _test_subtitles_say_what()
	await _test_price_words()
	_test_keyboard_look_and_sprint()
	_test_crosshair_size()
	await _test_calm_motion()
	_test_brightness()
	_test_build_fit_label()
	_test_words_glossary()
	_test_minigame_assist()
	_test_controls_help()
	await _test_slow_clock()
	await _test_gold_mark()
	await _test_finca_card()
	await _test_finca_summary_fits()
	_test_rep_reasons()
	await _test_low_money_confirm()
	_test_crowd_of_the_day()


## P-60: la primera vez que se va a jugar, el juego ofrece los subtítulos (B o Esc es "No"); la respuesta queda en
## Opciones. La pregunta cabe en la Steam Deck con el texto al 120 %.
func _test_subtitles_offered() -> void:
	print("-- Fase 22: los subtítulos se ofrecen al empezar")
	check(not bool(Settings.DEFAULTS.subtitles_asked), "de fábrica los subtítulos están sin ofrecer")
	var old_log: int = Settings.get_value("session_log")
	var old_subs: bool = Settings.get_value("subtitles")
	Settings.set_value("session_log", 0)
	Settings.set_value("subtitles_asked", false)
	Settings.set_value("subtitles", false)
	var menu: Node = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	menu.go_play("")
	await get_tree().process_frame
	check(menu._subs_root.visible and not menu._menu_root.visible and get_viewport().gui_get_focus_owner() == menu._subs_no,
		"al ir a jugar por primera vez se ofrecen los subtítulos, con el foco en 'No, gracias'")
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	var cut: Array[String] = []
	for lang in ["es", "en"]:
		Settings.set_value("language", lang)
		root.content_scale_factor = 1.2
		for i in 3:
			await get_tree().process_frame
		var visible := root.get_visible_rect()
		for c in menu._subs_root.find_children("*", "Control", true, false):
			var ctrl := c as Control
			if ctrl.is_visible_in_tree() and (ctrl is Label or ctrl is Button) and not visible.grow(1.0).encloses(ctrl.get_global_rect()):
				cut.append("%s %s" % [lang, ctrl.name])
	Settings.set_value("language", "es")
	root.size = old_size
	root.content_scale_factor = old_scale
	check(cut.is_empty(), "la pregunta de los subtítulos cabe en la Steam Deck en español e inglés %s" % [cut])
	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	check(not menu._subs_root.visible and not bool(Settings.get_value("subtitles")) and bool(Settings.get_value("subtitles_asked")),
		"Esc o B responde que no, y no se vuelve a preguntar")
	Settings.set_value("subtitles_asked", false)
	menu.go_play("")
	await get_tree().process_frame
	menu.answer_subtitles_question(true)
	check(bool(Settings.get_value("subtitles")) and bool(Settings.get_value("subtitles_asked")), "al aceptar quedan encendidos")
	menu.queue_free()
	await get_tree().process_frame
	Settings.set_value("session_log", old_log)
	Settings.set_value("subtitles", old_subs)
	# En Opciones está su tamaño.
	var options := OptionsMenu.new()
	add_child(options)
	var found := options.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == "OPT_SUBTITLE_SIZE")
	check(found, "Opciones tiene el tamaño de los subtítulos")
	options.queue_free()


## P-60: el teléfono dice para qué suena (antes, "[Suena el teléfono]" siempre); el barco de carga tiene subtítulo; el
## subtítulo dura lo que se tarda en leerlo, crece con su opción, va sobre fondo oscuro y queda en los últimos avisos.
func _test_subtitles_say_what() -> void:
	print("-- Fase 22: los subtítulos dicen qué pasa")
	var heard: Array[String] = []
	var on_caption := func(text: String) -> void: heard.append(text)
	Audio.captioned.connect(on_caption)
	var old_subs: bool = Settings.get_value("subtitles")
	Settings.set_value("subtitles", true)
	var was_silent := Audio.silent
	Audio.silent = true
	for key in ["CAPTION_PHONE_DELIVERY", "CAPTION_PHONE_RESTAURANT", "CAPTION_PHONE_WEDDING", "CAPTION_PHONE_INFLUENCER"]:
		Audio._last_time.erase("phone")
		Audio.play("phone", -4.0, 0.0, 0.05, 1.0, "SFX", key)
	Audio._last_time.erase("ship_horn")
	Audio.play("ship_horn", -14.0, 0.0)
	Audio.silent = was_silent
	Audio.captioned.disconnect(on_caption)
	check(heard.size() == 5 and heard[0] == tr("CAPTION_PHONE_DELIVERY") and heard[3] == tr("CAPTION_PHONE_INFLUENCER")
		and heard[4] == tr("CAPTION_SHIP"), "el teléfono dice si es un domicilio, un restaurante, un matrimonio o la influenciadora, y el barco tiene el suyo (%s)" % [heard])
	for key in ["CAPTION_PHONE_DELIVERY", "CAPTION_PHONE_RESTAURANT", "CAPTION_PHONE_WEDDING", "CAPTION_PHONE_INFLUENCER", "CAPTION_SHIP"]:
		check(tr(key) != key and TranslationServer.get_translation_object("en").get_message(key) != "", "%s tiene texto en los dos idiomas" % key)
	# Los que llaman al teléfono piden su subtítulo.
	for path in ["res://world/shop/delivery_desk.gd", "res://world/event_director.gd"]:
		var src := FileAccess.get_file_as_string(path)
		check(not src.contains('Audio.play("phone", -4.0, 0.0)\n'), "%s pide el subtítulo de su llamada" % path.get_file())
	var long_text := "x".repeat(100)
	check(HudScript.caption_seconds(long_text) > HudScript.caption_seconds("[Silbido]") and HudScript.caption_seconds("[Silbido]") >= HudScript.CAPTION_SECONDS,
		"un subtítulo largo dura más (como los avisos)")
	var hud: CanvasLayer = load("res://ui/hud.tscn").instantiate()
	add_child(hud)
	await get_tree().process_frame
	var before := GameState.recent_notices.duplicate()
	var old_size: float = Settings.get_value("subtitle_size")
	Settings.set_value("subtitle_size", 1.5)
	hud.show_caption("[Prueba de subtítulo]")
	var card: PanelContainer = hud._captions.get_child(hud._captions.get_child_count() - 1)
	var label := card.find_children("*", "Label", true, false)[0] as Label
	check(label.get_theme_font_size("font_size") >= roundi(UIStyle.SIZE_TEXT * 1.5), "con el tamaño al 150 %, el subtítulo crece")
	check((card.get_theme_stylebox("panel") as StyleBoxFlat).bg_color.a >= 0.9, "el subtítulo va sobre un fondo casi opaco")
	check(not GameState.recent_notices.is_empty() and str(GameState.recent_notices[0][2]) == "[Prueba de subtítulo]",
		"el subtítulo queda en los últimos avisos")
	GameState.recent_notices = before
	Settings.set_value("subtitle_size", old_size)
	Settings.set_value("subtitles", old_subs)
	hud.queue_free()
	await get_tree().process_frame


## P-27: la pizarra dice con palabras si cada precio es justo, algo caro (hasta un 15 % más) o muy caro, y cabe en
## la Steam Deck con el texto al 120 % en los dos idiomas.
func _test_price_words() -> void:
	print("-- Fase 22: la pizarra dice el precio con palabras")
	check(PriceMenu.price_level(10.0, 10.0) == 0 and PriceMenu.price_level(11.5, 10.0) == 1 and PriceMenu.price_level(11.6, 10.0) == 2,
		"justo hasta el precio de la zona, algo caro hasta un 15 % más, muy caro después")
	GameState.new_game()
	var menu := PriceMenu.new()
	add_child(menu)
	menu.open()
	await get_tree().process_frame
	var species: FishSpecies = GameState.get_zone_species()[0]
	var reference := GameState.get_reference_price(species.id)
	var words: Array[String] = []
	for factor in [1.0, 1.1, 2.0]:
		GameState.set_sell_price(species.id, reference * factor)
		menu._update_row(species.id)
		words.append((menu._verdict_labels[species.id] as Label).text)
	check(words == ["PRICE_LEVEL_FAIR", "PRICE_LEVEL_BIT_HIGH", "PRICE_LEVEL_TOO_HIGH"], "cada fila dice su palabra (%s)" % [words])
	GameState.set_sell_price(species.id, reference)
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	var cut: Array[String] = []
	for lang in ["es", "en"]:
		Settings.set_value("language", lang)
		root.content_scale_factor = 1.2
		menu.refresh()
		for i in 3:
			await get_tree().process_frame
		var visible := root.get_visible_rect().grow(1.0)
		for c in menu.find_children("*", "Control", true, false):
			var ctrl := c as Control
			if ctrl.is_visible_in_tree() and (ctrl is Label or ctrl is Button) and not visible.encloses(ctrl.get_global_rect()):
				cut.append("%s %s" % [lang, tr((ctrl as Label).text) if ctrl is Label else ctrl.name])
	Settings.set_value("language", "es")
	root.size = old_size
	root.content_scale_factor = old_scale
	check(cut.is_empty(), "la pizarra con la columna nueva cabe en la Steam Deck en español e inglés %s" % [cut.slice(0, 6)])
	menu.close()
	menu.queue_free()
	await get_tree().process_frame


## P-35 y P-57: mirar con el teclado (I, J, K, L, reasignables) y correr con una pulsada (opción).
func _test_keyboard_look_and_sprint() -> void:
	print("-- Fase 22: mirar con el teclado y correr sin mantener")
	var keys := {"look_up": KEY_I, "look_down": KEY_K, "look_left": KEY_J, "look_right": KEY_L}
	for action: String in keys:
		var has_key := InputMap.action_get_events(action).any(func(e: InputEvent) -> bool:
			return e is InputEventKey and ((e as InputEventKey).physical_keycode == keys[action] or (e as InputEventKey).keycode == keys[action]))
		check(has_key and Settings.REBINDABLE_ACTIONS.has(action), "%s tiene su tecla de fábrica y se puede reasignar" % action)
		check(tr("ACTION_" + action.to_upper()) != "ACTION_" + action.to_upper(), "%s tiene nombre en Controles" % action)
	var shared: Array[String] = []
	for action in InputMap.get_actions():
		if str(action).begins_with("look_") or str(action).begins_with("ui_"):
			continue
		for ev in InputMap.action_get_events(action):
			if ev is InputEventKey and (ev as InputEventKey).physical_keycode in keys.values():
				shared.append(str(action))
	check(shared.is_empty(), "I, J, K y L no las usa ninguna otra acción %s" % [shared])
	var p: Node = load("res://player/player.tscn").instantiate()
	add_child(p)
	var old: bool = Settings.get_value("sprint_toggle")
	Settings.set_value("sprint_toggle", true)
	var walking := Vector2(0, -1)
	var first: bool = p._sprinting(walking, true, true)
	var still: bool = p._sprinting(walking, false, false)
	var off: bool = p._sprinting(walking, true, true)
	check(first and still and not off, "con la opción, una pulsada prende el correr y la siguiente lo apaga")
	p._sprinting(walking, true, true)
	var stopped: bool = p._sprinting(Vector2.ZERO, false, false)
	check(not stopped and not p._sprinting(walking, false, false), "al pararse deja de correr")
	Settings.set_value("sprint_toggle", false)
	check(p._sprinting(walking, true, true) and not p._sprinting(walking, false, false),
		"sin la opción, corre solo mientras se mantiene (como siempre)")
	Settings.set_value("sprint_toggle", old)
	p.queue_free()


## P-45: la mira crece con su opción y tiene un borde oscuro casi opaco.
func _test_crosshair_size() -> void:
	print("-- Fase 22: la mira se puede agrandar")
	check(is_equal_approx(float(Settings.DEFAULTS.crosshair_size), 1.0) and Settings.RANGES.has("crosshair_size"),
		"la mira es como siempre de fábrica y su tamaño tiene límites")
	var src := FileAccess.get_file_as_string("res://ui/hud.gd")
	check(src.contains('Settings.get_value("crosshair_size")') and src.contains("Color(0.071, 0.129, 0.184, 0.9)"),
		"la mira usa la opción y un borde oscuro más opaco")


## P-59: "Menos movimiento" también calma la lluvia, el vapor, el confeti, las chispas y la plata que sube.
func _test_calm_motion() -> void:
	print("-- Fase 22: menos movimiento calma las partículas y la plata")
	var old: bool = Settings.get_value("reduce_motion")
	Settings.set_value("reduce_motion", false)
	var normal_ratio := Settings.particle_ratio()
	var normal := AmbientFx.confetti()
	Settings.set_value("reduce_motion", true)
	var calm_ratio := Settings.particle_ratio()
	var calm := AmbientFx.confetti()
	check(is_equal_approx(calm_ratio, normal_ratio * Settings.CALM_PARTICLES), "las de ambiente (lluvia, polvo) quedan en un tercio")
	check(calm.amount < normal.amount and calm.speed_scale < 1.0, "el confeti y las chispas: menos y más lentas (%d en vez de %d)" % [calm.amount, normal.amount])
	var popup := MoneyPopup.spawn(self, Vector3.ZERO, "+$1")
	check(popup != null and popup._rise < MoneyPopup.RISE * 0.5, "la plata que sube apenas sube")
	if popup:
		popup.queue_free()
	normal.free()
	calm.free()
	Settings.set_value("reduce_motion", old)
	await get_tree().process_frame


## P-61: el brillo de Opciones llega al ambiente de cada escena.
func _test_brightness() -> void:
	print("-- Fase 22: el brillo")
	var env_node := WorldEnvironment.new()
	env_node.environment = Environment.new()
	env_node.add_to_group("world_environment")
	add_child(env_node)
	var old: float = Settings.get_value("brightness")
	Settings.set_value("brightness", 1.4)
	Settings.apply_world_quality()
	check(env_node.environment.adjustment_enabled and is_equal_approx(env_node.environment.adjustment_brightness, 1.4),
		"con el brillo al 140 %, el ambiente se aclara")
	Settings.set_value("brightness", old)
	check(is_equal_approx(float(Settings.DEFAULTS.brightness), 1.0), "de fábrica, el brillo de siempre")
	env_node.queue_free()


## P-58: en el modo construir, la vista previa dice con palabras y signo si el mueble cabe.
func _test_build_fit_label() -> void:
	print("-- Fase 22: el modo construir dice si cabe")
	var src := FileAccess.get_file_as_string("res://world/build/build_mode.gd")
	check(src.contains('"BUILD_FITS" if ghost_valid else "BUILD_NO_FIT"'), "la vista previa lleva su letrero de cabe o no cabe")
	for key in ["BUILD_FITS", "BUILD_NO_FIT"]:
		check(tr(key) != key and TranslationServer.get_translation_object("en").get_message(key) != "", "%s tiene texto en los dos idiomas" % key)


## P-63: "Cómo jugar" explica las palabras de Colombia (caneca, icopor, trapero, ñapa, sancocho, posta).
func _test_words_glossary() -> void:
	print("-- Fase 22: las palabras de Colombia")
	check(HowToPlay.SECTIONS.has("HOWTO_WORDS"), "Cómo jugar tiene la sección de las palabras")
	var text := tr("HOWTO_WORDS")
	for word in ["Caneca", "Icopor", "Trapero", "Ñapa", "Sancocho", "Posta"]:
		check(text.contains(word), "explica %s" % word)


## P-06: "Ayuda en las reparaciones": la aguja a la mitad, la zona más ancha y fallar no resta.
func _test_minigame_assist() -> void:
	print("-- Fase 22: ayuda en las reparaciones")
	var old: bool = Settings.get_value("minigame_assist")
	var game := TimingMinigame.new()
	add_child(game)
	var o := RenoObject.new()
	o.task = "electric"
	Settings.set_value("minigame_assist", false)
	game.start_for(o)
	var normal_speed := game.speed
	var normal_zone := game.zone_width
	game.hits = 1
	game.press(fposmod(game.zone_center + 0.5, 1.0))
	var normal_after_miss := game.hits
	game.close()
	Settings.set_value("minigame_assist", true)
	game.start_for(o)
	check(is_equal_approx(game.speed, normal_speed * 0.5) and game.zone_width > normal_zone, "con la ayuda, la aguja va a la mitad y la zona es más ancha")
	game.hits = 1
	game.press(fposmod(game.zone_center + 0.5, 1.0))
	check(normal_after_miss == 0 and game.hits == 1, "sin la ayuda fallar resta un acierto; con la ayuda, no")
	game.close()
	Settings.set_value("minigame_assist", old)
	game.queue_free()
	o.free()


## P-69: Controles dice que el mando se cambia en Steam y muestra las teclas fijas del modo construir.
func _test_controls_help() -> void:
	print("-- Fase 22: Controles explica el mando y el modo construir")
	check(tr("CONTROLS_HELP").contains("Steam"), "dice que los botones del mando se cambian en Steam")
	var text := ControlsPanel.build_keys_text()
	check(text.contains(tr("ACTION_BUILD_ROTATE")) and text.contains("R"), "muestra las teclas fijas del modo construir (%s)" % text.left(80))


## P-70: la estación que no da abasto muestra el letrero y el reloj (la señal que no depende del color), con y sin
## colores para daltonismo; la que no tiene operario, su letrero gris sin reloj.
func _test_slow_clock() -> void:
	print("-- Fase 22: el reloj de \"No da abasto\"")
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
	var view: PlantLineView = site.line_views[0]
	view._update_signs()
	var unstaffed := p.unstaffed_station(0)
	check(unstaffed >= 0 and view.station_status[unstaffed].text == tr("SIGN_NO_OPERATOR") and not view.station_icons[unstaffed].visible,
		"sin operario: su letrero, sin reloj")
	for st: Plant.Station in p.lines[0].stations:
		if not st.machine:
			st.operator = true
	var slow := p.slow_station(0)
	var old_cb: bool = Settings.get_value("colorblind")
	for cb: bool in [false, true]:
		Settings.set_value("colorblind", cb)
		view._update_signs()
		check(slow >= 0 and view.station_status[slow].text == tr("SIGN_SLOW") and view.station_icons[slow].visible,
			"%s, la estación que no da abasto tiene su letrero y el reloj" % ("con daltonismo" if cb else "sin la opción"))
	Settings.set_value("colorblind", old_cb)
	# El tablero de la línea también lo dice, en texto de menú (jurado de accesibilidad, ronda 1).
	site.open_board(0)
	await get_tree().process_frame
	var board_texts := (site.menus["board"] as Node).find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	check(board_texts.any(func(s: String) -> bool: return s.contains(tr("SIGN_SLOW"))), "el tablero de la línea dice qué estación no da abasto")
	site.menus["board"].close()
	get_tree().paused = false
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()


## P-75: la marca dorada late (se nota por la luz, no solo por el color), quieta con "Menos movimiento", y también
## está en las vitrinas de la pescadería.
func _test_gold_mark() -> void:
	print("-- Fase 22: la marca dorada se nota por la luz")
	var species: FishSpecies = GameState.get_zone_species()[0]
	var fish := FishItem.create(species, 1.0, 100.0)
	add_child(fish)
	await get_tree().process_frame
	var old: bool = Settings.get_value("reduce_motion")
	Settings.set_value("reduce_motion", false)
	fish.set_highlight(true)
	var pulse_on: float = fish._body_material.get_shader_parameter("highlight_pulse")
	fish.set_highlight(false)
	Settings.set_value("reduce_motion", true)
	fish.set_highlight(true)
	var pulse_calm: float = fish._body_material.get_shader_parameter("highlight_pulse")
	Settings.set_value("reduce_motion", old)
	check(is_equal_approx(pulse_on, 1.0) and is_zero_approx(pulse_calm), "la marca late, y con menos movimiento queda quieta")
	var shader := FileAccess.get_file_as_string("res://art/materials/pez_caricatura.gdshader")
	check(shader.contains("0.18 + 2.0 * smoothstep"), "el borde dorado brilla más (antes 0,06 + 1,2)")
	check(ShopStock.new().has_method("mark_wanted_fish"), "las vitrinas de la pescadería también marcan el pescado del pedido")
	fish.queue_free()


## P-62: la oferta de la finca va en su propia tarjeta, arriba del plan (no dentro de la lista que se desplaza).
func _test_finca_card() -> void:
	print("-- Fase 22: la finca en su tarjeta")
	var s := DaySummary.new()
	add_child(s)
	await get_tree().process_frame
	check(s.finca_card != null and s.finca_card.find_child("SeeFinca", true, false) != null and not s._zones_box.is_ancestor_of(s.finca_card)
		and s.finca_card.get_parent() == s._body_scroll.get_parent(), "la tarjeta de la finca está fuera de la lista de lugares, debajo de los resultados")
	s.queue_free()
	await get_tree().process_frame


## P-78: el resumen dice cuando la reputación bajó por una inspección reprobada o por la mala reseña de la influenciadora.
func _test_rep_reasons() -> void:
	print("-- Fase 22: la reputación y la inspección o la reseña")
	var b := GameState.balance
	var s := {"reputation_start": 4.0, "reputation": 4.0 + b.rep_inspection_fail, "inspection_rep": -b.rep_inspection_fail, "lost": 0}
	check(DaySummary.reputation_reason(s) == tr("SUMMARY_REP_WHY_INSPECTION"), "una inspección reprobada se nombra como la causa")
	s = {"reputation_start": 4.0, "reputation": 4.0 + b.influencer_rep_bad, "influencer_review": -1}
	check(DaySummary.reputation_reason(s) == tr("SUMMARY_REP_WHY_REVIEW"), "la mala reseña de la influenciadora se nombra como la causa")
	s = {"reputation_start": 4.0, "reputation": 3.0, "lost": 10, "inspection_rep": -b.rep_inspection_fail}
	check(DaySummary.reputation_reason(s).begins_with(tr("SUMMARY_REP_WHY_LOST").left(20)), "si lo que más bajó fueron los clientes cansados, se dice eso")


## P-79: en el modo construir, un mueble que deja menos de lo de un día de pescado pide colocar otra vez.
func _test_low_money_confirm() -> void:
	print("-- Fase 22: el modo construir cuida la plata del pescado")
	GameState.new_game()
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "renovate"
	var site: Node = load(GameState.get_location_scene_path()).instantiate()
	site.set("change_scene_on_zone_change", false)
	site.set("autosave", false)
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	var build: BuildMode = site.build_mode
	var fridge := GameState.get_furniture("fridge")
	GameState.money = fridge.price + GameState.fish_day_reserve() * 0.5
	build.enter()
	build.select_item(fridge)
	build.set_ghost_center(Vector2(4.0, -2.0))
	var expected_left := GameState.format_money(GameState.money - fridge.price)
	var first := build.place()
	var money_after_first := GameState.money
	var first_message := build.message
	var second := build.place()
	check(not first and is_equal_approx(money_after_first, fridge.price + GameState.fish_day_reserve() * 0.5) and first_message.contains(expected_left),
		"la primera vez avisa cuánto quedaría y no compra (%s)" % first_message)
	check(second and GameState.money < fridge.price, "colocando otra vez, se compra igual")
	GameState.money = 5000.0
	build.select_item(fridge)
	build.set_ghost_center(Vector2(4.0, 0.5))
	check(build.place(), "con plata de sobra, se compra a la primera")
	build.cancel()
	get_tree().paused = false
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()


## Aspecto 9 (D-393): cada día hay un "cliente del día" (llegan más de un tipo), distinto del día anterior, que se
## anuncia con las noticias y se guarda con ellas.
func _test_crowd_of_the_day() -> void:
	print("-- Fase 22: el cliente del día")
	GameState.new_game()
	GameState.day = 20
	var seen: Array[String] = []
	var repeated := false
	for i in 30:
		var news := GameState._roll_market_news()
		GameState.market_news = news
		var crowd := GameState.crowd_type()
		if not seen.is_empty() and crowd == seen.back():
			repeated = true
		seen.append(crowd)
	check(not seen.has("") and not repeated, "cada día hay uno y nunca el mismo dos días seguidos")
	check(not seen.has("habitual") and not seen.has("boda") and not seen.has("influencer"), "no es la vecina de siempre ni los de un evento")
	var texts := GameState.get_news_texts()
	check(", ".join(texts).contains(tr(GameState.get_customer_type(GameState.crowd_type()).name_key)),
		"la noticia lo nombra (%s)" % ", ".join(texts))
	GameState.day = 1
	GameState.market_news = GameState._roll_market_news()
	var early := GameState.get_customer_type(GameState.crowd_type())
	check(early == null or early.first_day <= 2, "los primeros días solo salen los tipos que ya llegan")
	var data := GameState.to_save_dict()
	check((data.get("market_news", []) as Array).any(func(n: Dictionary) -> bool: return n.get("type", "") == "crowd"),
		"se guarda con las noticias")
	GameState.new_game()


## Jurado de accesibilidad (ronda 1, M1): al cargar las opciones, a un jugador nuevo (sin responder la pregunta del
## registro) se le siguen ofreciendo los subtítulos; a quien ya jugaba con una versión anterior, no.
func _test_subtitles_offer_on_load() -> void:
	print("-- Fase 22: los subtítulos se ofrecen aunque ya haya opciones guardadas")
	var path := "user://prueba_opciones_subtitulos.cfg"
	var old_path: String = Settings.save_path
	var old_values: Dictionary = Settings.values.duplicate()
	for case: Array in [[-1, false], [0, true]]:
		var cfg := ConfigFile.new()
		cfg.set_value(Settings.SECTION, "session_log", case[0])
		cfg.save(path)
		Settings.save_path = path
		Settings.load_settings()
		check(bool(Settings.get_value("subtitles_asked")) == case[1],
			"con el registro %s, los subtítulos %s" % ["sin responder" if case[0] < 0 else "respondido", "ya se ofrecieron" if case[1] else "se ofrecen al ir a jugar"])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	Settings.save_path = old_path
	Settings.values = old_values


## Jurado de accesibilidad (ronda 1, M3): el resumen de la noche con la oferta de la finca cabe en la Steam Deck con el
## texto al 120 %, en los dos idiomas (antes el título se salía por arriba).
func _test_finca_summary_fits() -> void:
	print("-- Fase 22: el resumen con la tarjeta de la finca cabe en la Steam Deck")
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	var over: Array[String] = []
	for lang in ["es", "en"]:
		Settings.set_value("language", lang)
		root.content_scale_factor = 1.2
		GameState.game_active = false
		GameState.new_game()
		var p := GameState.get_property("local_esperanza")
		p["owned"] = true
		p["completed"] = true
		p["furniture"] = Moderator.SHOP_FURNITURE.duplicate(true)
		GameState.unlocked_zones.assign(["barrio", "plaza", "noruega"])
		GameState.money = 3200.0
		var site: Node = load(GameState.get_zone("barrio").scene_path).instantiate()
		site.set("change_scene_on_zone_change", false)
		site.set("autosave", false)
		add_child(site)
		for i in 3:
			await get_tree().process_frame
		GameState.end_day()
		for i in 12:
			await get_tree().process_frame
		var summary: DaySummary = site.menus["summary"]
		var title_rect := summary._title.get_global_rect()
		var next_rect := summary._next_button.get_global_rect()
		var screen := root.get_visible_rect().grow(1.0)
		if not (summary.finca_card.visible and screen.encloses(title_rect) and screen.encloses(next_rect)):
			over.append("%s (tarjeta %s, título %s, botón %s)" % [lang, summary.finca_card.visible, title_rect, next_rect])
		get_tree().paused = false
		site.queue_free()
		await get_tree().process_frame
	Settings.set_value("language", "es")
	root.size = old_size
	root.content_scale_factor = old_scale
	GameState.new_game()
	check(over.is_empty(), "con la tarjeta de la finca, el título y \"Siguiente día\" se ven enteros %s" % [over])
