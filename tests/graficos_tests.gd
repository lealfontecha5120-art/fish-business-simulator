extends Node
## Pruebas del bloque de gráficos y rendimiento de la Fase 12 (G0 a G9).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	print("== Pruebas del bloque de gráficos y rendimiento (Fase 12) ==")
	# G1: medir en el PC real.
	await _test_fps_limits()
	_test_fps_migration()
	_test_auto_quality()
	_test_steam_deck_preset()
	_test_performance_report()
	await _test_performance_run()
	await _test_menus_for_performance()
	# G2: CPU, carga en segundo plano y tirones.
	await _test_loading_screen()
	await _test_warmup()
	await _test_offscreen_animation()
	await _test_offscreen_particles()
	# G3: rendimiento de la tarjeta de video.
	_test_particles_by_quality()
	await _test_sun_steps()
	_test_person_shadows_and_memory()
	# G4: personas.
	_test_people_build()
	await _test_people_expressions()
	_test_people_variety()
	await _test_street_pass_queue()
	await _test_shop_spacing()
	# G5: puesto de trabajo.
	await _test_workstation()
	await _test_short_bubbles()
	# G6: pendientes de arte.
	await _test_art_pending_street()
	await _test_art_pending_people()
	await _test_art_pending_shop()
	await _test_hud_hidden_by_menus()
	await _test_ground_wear()
	await _test_light_and_color()
	# G8: opciones gráficas completas.
	_test_gfx_presets()
	await _test_gfx_scene_options()
	await _test_gfx_panel()
	await _test_build_layout()


# --- G1 ----------------------------------------------------------------------------

## Límite de FPS (30, 40, 60, 120, sin límite); en pausa y en los menús, 30 como mucho; minimizado, casi nada.
func _test_fps_limits() -> void:
	print("-- Gráficos G1: límite de FPS, pausa, menús y ventana minimizada")
	check(Settings.FPS_LIMITS == ([30, 40, 60, 120, 0] as Array[int]), "el límite de FPS tiene 30, 40, 60, 120 y sin límite")
	check(Settings.effective_max_fps(0, false, false) == 0 and Settings.effective_max_fps(60, false, false) == 60,
		"jugando, manda la opción")
	check(Settings.effective_max_fps(0, true, false) == 30 and Settings.effective_max_fps(120, true, false) == 30
		and Settings.effective_max_fps(30, true, false) == 30, "en pausa y en los menús, 30 como mucho")
	var steps := int(ProjectSettings.get_setting("physics/common/max_physics_steps_per_frame", 8))
	var ticks := int(ProjectSettings.get_setting("physics/common/physics_ticks_per_second", 60))
	check(Settings.effective_max_fps(0, false, true) == Settings.MINIMIZED_FPS and Settings.MINIMIZED_FPS <= 15
		and Settings.MINIMIZED_FPS * steps >= ticks,
		"con la ventana minimizada casi no dibuja (%d FPS) y el juego no se atrasa (la física alcanza)" % Settings.MINIMIZED_FPS)
	check(Settings.effective_max_fps(30, true, true, 0) == 0, "mientras se mide (prueba de rendimiento), sin tope")
	# En el juego: la pausa baja a 30 y al seguir vuelve el de la opción.
	var old_index := int(Settings.get_value("fps_limit_index"))
	Settings.set_value("fps_limit_index", Settings.FPS_LIMITS.find(0))
	get_tree().paused = true
	await get_tree().process_frame
	await get_tree().process_frame
	var paused_fps := Engine.max_fps
	get_tree().paused = false
	await get_tree().process_frame
	await get_tree().process_frame
	check(paused_fps == 30 and Engine.max_fps == 0, "con el juego en pausa va a 30 FPS y al seguir vuelve a sin límite (%d → %d)" % [paused_fps, Engine.max_fps])
	# El minijuego de precisión y el modo construir pausan el juego pero se juegan: no bajan a 30.
	var minigame := Control.new()
	minigame.add_to_group(Settings.FULL_FPS_GROUP)
	add_child(minigame)
	get_tree().paused = true
	await get_tree().process_frame
	await get_tree().process_frame
	var game_fps := Engine.max_fps
	minigame.visible = false
	await get_tree().process_frame
	await get_tree().process_frame
	var hidden_fps := Engine.max_fps
	get_tree().paused = false
	minigame.free()
	var build := BuildMode.new()
	check(game_fps == 0 and hidden_fps == 30 and TimingMinigame.new().is_in_group(Settings.FULL_FPS_GROUP),
		"con el minijuego o el modo construir abiertos no se baja a 30 FPS (%d; cerrado: %d)" % [game_fps, hidden_fps])
	build.free()
	Settings.set_value("fps_limit_index", old_index)


## Las opciones guardadas con la lista de antes (30, 60, 120, 144, sin límite) quedan con el mismo tope.
func _test_fps_migration() -> void:
	print("-- Gráficos G1: opciones guardadas con la lista de FPS de antes")
	var old_path := Settings.save_path
	var path := "user://test_opciones_viejas.cfg"
	var expected := {0: 0, 1: 2, 2: 3, 3: 4, 4: 4}
	var ok := true
	for old_index: int in expected:
		var cfg := ConfigFile.new()
		cfg.set_value(Settings.SECTION, "fps_limit_index", old_index)
		cfg.set_value(Settings.SECTION, "quality", Settings.Quality.HIGH)
		cfg.save(path)
		Settings.save_path = path
		Settings.load_settings()
		var got := int(Settings.get_value("fps_limit_index"))
		if got != expected[old_index] or not bool(Settings.get_value("auto_quality_done")):
			ok = false
	check(ok, "60 sigue en 60, 120 en 120, 30 en 30 y 144 pasa a sin límite; quien ya jugaba no pasa por la calidad automática")
	# Ya guardadas con la lista nueva, no se vuelven a convertir.
	Settings.set_value("fps_limit_index", 1)
	Settings.save_now()
	Settings.load_settings()
	check(int(Settings.get_value("fps_limit_index")) == 1 and Settings.FPS_LIMITS[1] == 40, "guardadas con la lista nueva quedan igual (40)")
	# La primera vez (sin archivo), la calidad automática está pendiente.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	Settings.load_settings()
	check(not bool(Settings.get_value("auto_quality_done")), "la primera vez, la calidad automática está pendiente")
	Settings.save_path = old_path
	Settings.load_settings()
	Settings.values["language"] = "es"
	Settings.apply_all()


## Calidad automática: empieza según la tarjeta de video y nunca deja una calidad que no sostenga la meta.
func _test_auto_quality() -> void:
	print("-- Gráficos G1: calidad automática")
	var L := Settings.Quality.LOW
	var M := Settings.Quality.MEDIUM
	var H := Settings.Quality.HIGH
	check(AutoQuality.suggested(RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU, "Intel(R) UHD Graphics 620") == L
		and AutoQuality.suggested(RenderingDevice.DEVICE_TYPE_CPU, "llvmpipe (LLVM 20)") == L
		and AutoQuality.suggested(RenderingDevice.DEVICE_TYPE_OTHER, "AMD Radeon(TM) Graphics") == L,
		"con gráficos integrados o por software empieza en Baja")
	check(AutoQuality.suggested(RenderingDevice.DEVICE_TYPE_DISCRETE_GPU, "NVIDIA GeForce GTX 1050") == M
		and AutoQuality.suggested(RenderingDevice.DEVICE_TYPE_DISCRETE_GPU, "AMD Radeon RX 580") == M,
		"con una dedicada como la del PC mínimo empieza en Media")
	check(AutoQuality.suggested(RenderingDevice.DEVICE_TYPE_DISCRETE_GPU, "NVIDIA GeForce RTX 3050 Laptop GPU") == H
		and AutoQuality.suggested(RenderingDevice.DEVICE_TYPE_DISCRETE_GPU, "AMD Radeon RX 6600") == H,
		"con una dedicada potente empieza en Alta")
	var frames: Array = []
	for i in 99:
		frames.append(10.0)
	frames.append(100.0)
	var st := AutoQuality.fps_stats(frames)
	check(absf(st.avg - 1000.0 * 100 / 1090.0) < 0.1 and absf(st.low - 10.0) < 0.01 and st.worst_ms == 100.0,
		"FPS de promedio, el 1 %% más lento y el peor cuadro (%.1f, %.1f, %.0f ms)" % [st.avg, st.low, st.worst_ms])
	check(AutoQuality.sustains(80.0, 60.0) and not AutoQuality.sustains(70.0, 60.0) and not AutoQuality.sustains(80.0, 50.0),
		"la meta lleva margen: 75 FPS de promedio y 56 del 1 % más lento en el fondo del menú")
	var pass_ := {"avg": 90.0, "low": 70.0}
	var fail := {"avg": 50.0, "low": 30.0}
	var fail_slow := {"avg": 35.0, "low": 25.0}
	check(AutoQuality.decide({H: fail, M: pass_}) == {"quality": M, "lower_scale": false}
		and AutoQuality.decide({M: fail, L: pass_}) == {"quality": L, "lower_scale": false}
		and AutoQuality.decide({M: pass_}) == {"quality": M, "lower_scale": false},
		"queda la más alta que sostiene la meta")
	check(AutoQuality.decide({M: fail, L: fail_slow}) == {"quality": L, "lower_scale": true}
		and AutoQuality.decide({L: fail}).quality == L and not AutoQuality.decide({L: fail}).lower_scale
		and AutoQuality.decide({H: fail, M: fail}).quality == L,
		"si nada la sostiene queda Baja (y, si va muy justa, también la escala 3D más baja); nunca Ultra")


## Nivel Steam Deck: 1280×800 con FSR y tope de 40 FPS.
func _test_steam_deck_preset() -> void:
	print("-- Gráficos G1: nivel Steam Deck")
	var saved := Settings.values.duplicate()
	Settings.apply_steam_deck_preset()
	check(int(Settings.get_value("quality")) == Settings.Quality.MEDIUM and is_equal_approx(float(Settings.get_value("render_scale")), 0.75)
		and int(Settings.get_value("upscaler")) == Settings.Upscaler.FSR1
		and Settings.FPS_LIMITS[int(Settings.get_value("fps_limit_index"))] == 40 and bool(Settings.get_value("vsync"))
		and bool(Settings.get_value("auto_quality_done")),
		"en la Deck: calidad Media al 75 % con AMD FSR 1, tope de 40 FPS y sin la prueba de la calidad automática")
	check(Settings.scaling_mode(0.75, Settings.Upscaler.FSR1, "forward_plus") == Viewport.SCALING_3D_MODE_FSR,
		"y la imagen se agranda con FSR 1")
	check(not Settings.is_steam_deck(), "fuera de la Deck (sin SteamDeck=1) no se pone solo")
	Settings.values = saved
	Settings.apply_all()


## El informe dice lo que pide G1 y si cumple la meta.
func _test_performance_report() -> void:
	print("-- Gráficos G1: informe de la prueba de rendimiento")
	var info := {"version": "0.12.0", "date": "2026-12-03 10:00:00", "gpu": "NVIDIA GeForce GTX 1050", "vendor": "NVIDIA",
		"api": "1.3.260", "driver": "NVIDIA 551.23", "cpu": "Intel Core i5-3550 · 4", "os": "Windows 10",
		"method": "forward_plus", "resolution": "1920×1080", "render_resolution": "1440×810", "scale": 0.75,
		"upscaler": Settings.Upscaler.FSR1, "scaling_mode": Viewport.SCALING_3D_MODE_FSR, "quality": Settings.Quality.MEDIUM,
		"vsync": false, "fps_limit": 0, "steam_deck": false}
	var good := [
		{"name": "PERF_PLACE_BARRIO", "avg": 72.0, "low": 55.0, "worst_ms": 30.0, "hitches": 0, "frames": 2160, "load_s": 2.1},
		{"name": "PERF_PLACE_PLAZA", "avg": 64.0, "low": 50.0, "worst_ms": 34.0, "hitches": 0, "frames": 1920, "load_s": 2.6},
	]
	var text := PerformanceTest.build_report(good, info)
	check(text.contains("NVIDIA GeForce GTX 1050") and text.contains("NVIDIA 551.23") and text.contains("1920×1080")
		and text.contains("1440×810") and text.contains("75 %") and text.contains("AMD FSR 1") and text.contains(tr("OPT_QUALITY_MEDIUM")),
		"dice la tarjeta, el controlador, la resolución, la escala, el escalado y la calidad")
	check(text.contains(tr("PERF_PLACE_BARRIO")) and text.contains("72.0") and text.contains("55.0") and text.contains("30.0 ms"),
		"dice el promedio, el 1 % más lento y el peor cuadro de cada lugar")
	check(text.contains(tr("PERF_GOAL_MET")), "con 60 de promedio y el 1 % sobre 45, cumple la meta del PC mínimo")
	var bad := good.duplicate(true)
	bad[1]["hitches"] = 2
	bad[1]["worst_ms"] = 120.0
	check(PerformanceTest.build_report(bad, info).contains(tr("PERF_GOAL_NOT_MET")), "con tirones no cumple")
	check(PerformanceTest.goal_for(Settings.Quality.MEDIUM, true).avg == 40.0 and PerformanceTest.goal_for(Settings.Quality.LOW, false).avg == 30.0
		and PerformanceTest.goal_for(Settings.Quality.HIGH, false).avg == 60.0, "la meta depende del nivel (Deck 40, Baja jugable, las demás 60)")
	TranslationServer.set_locale("en")
	var en := PerformanceTest.build_report(good, info)
	TranslationServer.set_locale("es")
	check(en.contains("Graphics card") and en.contains("worst frame") and not en.contains("Tarjeta"), "el informe también sale en inglés")
	# Una pantalla de 59,94 Hz o un cuadro tarde no hacen "no cumple" a un PC que va a 60.
	var at_60 := good.duplicate(true)
	at_60[0]["avg"] = 59.9
	at_60[1]["avg"] = 59.9
	check(PerformanceTest.build_report(at_60, info).contains(tr("PERF_GOAL_MET"))
		and not PerformanceTest.meets_goal(PerformanceTest.goal_for(Settings.Quality.MEDIUM, false), 55.0, 50.0, 0),
		"a 59,9 FPS cumple (margen del 2 %) y a 55 no")
	check(text.contains(tr("PERF_REPORT_MEASURED")) and not text.contains("núcleos"),
		"dice que se midió sin límite de FPS ni sincronización vertical (y hilos, no núcleos)")
	# Una traducción con los "%" mal no deja el informe vacío.
	check(PerformanceTest.placeholder_count("%s: %.1f FPS · 1 %% más lento %.1f") == 3
		and PerformanceTest.format_line("CLAVE_SIN_TRADUCCION", ["A", 1.5]).contains("1.5")
		and PerformanceTest.format_line("PERF_REPORT_HEADER", [30]).contains("30"),
		"si una traducción trae mal los %, el renglón sale igual (formato de respaldo)")
	var all_ok := true
	for loc in ["es", "en"]:
		TranslationServer.set_locale(loc)
		for key: String in PerformanceTest.FALLBACK_FORMATS:
			var expected := PerformanceTest.placeholder_count(PerformanceTest.FALLBACK_FORMATS[key])
			if PerformanceTest.placeholder_count(tr(key)) != expected:
				all_ok = false
				print("   %s (%s) no tiene %d valores" % [key, loc, expected])
	TranslationServer.set_locale("es")
	check(all_ok, "las traducciones del informe tienen los mismos valores que su formato (español e inglés)")


## La prueba corre los seis lugares (aquí, en un instante cada uno), guarda el informe y no toca la partida.
func _test_performance_run() -> void:
	print("-- Gráficos G1: la prueba de rendimiento recorre los seis lugares")
	var test: PerformanceTest = load(PerformanceTest.SCENE_PATH).instantiate()
	test.tour_seconds = 0.2
	var got := [""]
	test.finished.connect(func(r: String) -> void: got[0] = r)
	add_child(test)
	for i in 600:
		await get_tree().process_frame
		if got[0] != "":
			break
	check(got[0] != "" and test.results.size() == 6 and got[0].contains(tr("PERF_PLACE_FINCA")),
		"recorre el barrio, la plaza llena, Girón, Noruega con lluvia, la pescadería y la finca llena (%d)" % test.results.size())
	check(test.report_path != "" and FileAccess.file_exists(test.report_path)
		and FileAccess.get_file_as_string(test.report_path).contains(tr("PERF_PLACE_SHOP")), "guarda el informe en un archivo")
	await get_tree().process_frame
	var panel := test._report_panel as PerformanceReportPanel
	check(panel != null and panel.copy_button != null, "muestra el resultado con el botón Copiar resultado")
	if panel:
		panel.copy_report()
		check(panel.copy_button.text == "PERF_COPIED", "al copiar, el botón lo dice")
	check(not GameState.quick_test and Settings.fps_cap_override == -1 and not Settings.measuring and not get_tree().paused,
		"al terminar deja todo como estaba (sin tope forzado, sin pausa)")
	if test.report_path != "":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test.report_path))
	test.queue_free()
	await get_tree().process_frame
	GameState.new_game()
	await _test_performance_cancel()


## Esc cancela la prueba aunque el lugar tenga su pausa: nada de lo que se toca llega al juego y, al salir
## por donde sea, no queda pausa, tope de FPS forzado ni el ratón escondido.
func _test_performance_cancel() -> void:
	print("-- Gráficos G1: cancelar la prueba de rendimiento")
	var test: PerformanceTest = load(PerformanceTest.SCENE_PATH).instantiate()
	test.tour_seconds = 30.0
	test.exit_to_menu = false
	add_child(test)
	for i in 600:
		await get_tree().process_frame
		if test._site != null and not test._cover.visible:
			break
	check(test._site != null and Settings.measuring, "la prueba corre (sin tope ni sincronización vertical)")
	var guard := get_tree().root.get_node_or_null("PruebaRendimientoEntrada")
	check(guard != null and guard.get_index() == get_tree().root.get_child_count() - 1,
		"lo que se toca llega primero a la prueba (va de último en la raíz)")
	# Tab (el mapa) no llega al lugar.
	var tab := InputEventKey.new()
	tab.keycode = KEY_TAB
	tab.physical_keycode = KEY_TAB
	tab.pressed = true
	get_viewport().push_input(tab)
	await get_tree().process_frame
	check(not get_tree().paused, "Tab y las demás teclas no abren nada en el lugar")
	var esc := InputEventAction.new()
	esc.action = "pause"
	esc.pressed = true
	get_viewport().push_input(esc)
	await get_tree().process_frame
	check(test._cancelled and not get_tree().paused, "Esc cancela la prueba (no abre la pausa del lugar)")
	# Al salir de la escena (aquí, quitándola) todo vuelve a la normalidad.
	get_tree().paused = true
	Settings.fps_cap_override = 0
	test.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	check(not get_tree().paused and Settings.fps_cap_override == -1 and not Settings.measuring and not GameState.quick_test
		and get_tree().root.get_node_or_null("PruebaRendimientoEntrada") == null,
		"al salir por donde sea: sin pausa, sin tope forzado y sin el guardián de la entrada")
	GameState.new_game()
	GameState.game_active = false


## El botón de la prueba está en Opciones del menú principal (no en la pausa) y el menú cuenta como menú.
func _test_menus_for_performance() -> void:
	print("-- Gráficos G1: Opciones y menú principal")
	var options := OptionsMenu.new()
	options.allow_performance_test = true
	add_child(options)
	await get_tree().process_frame
	var fps_items: Array[String] = []
	for ob in options.find_children("*", "OptionButton", true, false):
		var o := ob as OptionButton
		if o.item_count == 5 and o.get_item_text(1) == "40":
			for i in o.item_count:
				fps_items.append(o.get_item_text(i))
	check(options.find_child("PerformanceTestButton", true, false) != null, "Opciones del menú principal tiene la Prueba de rendimiento")
	check(fps_items == (["30", "40", "60", "120", "OPT_UNLIMITED"] as Array[String]), "el límite de FPS se elige entre 30, 40, 60, 120 y sin límite")
	options.free()
	var in_game := OptionsMenu.new()
	add_child(in_game)
	await get_tree().process_frame
	check(in_game.find_child("PerformanceTestButton", true, false) == null, "en medio de una partida no se ofrece")
	in_game.free()
	var menu: Node = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	check(menu.is_in_group("menu_screen") and not PerformanceTest.requested_from_cmdline(),
		"el menú principal cuenta como menú (30 FPS) y sin la opción de la línea de comandos no empieza la prueba")
	menu.queue_free()
	await get_tree().process_frame
	# Si se llega al menú principal desde una escena que quedó en pausa, el menú responde igual.
	get_tree().paused = true
	var menu2: Node = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu2)
	await get_tree().process_frame
	check(not get_tree().paused, "el menú principal nunca empieza en pausa")
	menu2.queue_free()
	await get_tree().process_frame
	# Opciones muestra lo guardado aunque haya cambiado con el menú ya armado (la calidad automática).
	var opts := OptionsMenu.new()
	add_child(opts)
	await get_tree().process_frame
	opts.visible = false
	var old_q := int(Settings.get_value("quality"))
	var new_q := Settings.Quality.LOW if old_q != Settings.Quality.LOW else Settings.Quality.HIGH
	Settings.values["quality"] = new_q
	opts.visible = true
	await get_tree().process_frame
	var quality_box := opts._first_control as OptionButton
	check(quality_box != null and quality_box.selected == new_q, "al abrir Opciones se ve la calidad que quedó (no la de antes)")
	Settings.values["quality"] = old_q
	opts.free()
	# Las Vega integradas empiezan en Baja; las RX Vega 56 y 64 (dedicadas), no.
	var L := Settings.Quality.LOW
	check(AutoQuality.suggested(RenderingDevice.DEVICE_TYPE_OTHER, "AMD Radeon RX Vega 64") != L
		and AutoQuality.suggested(RenderingDevice.DEVICE_TYPE_OTHER, "Radeon RX Vega 56") != L
		and AutoQuality.suggested(RenderingDevice.DEVICE_TYPE_OTHER, "AMD Radeon(TM) Vega 8 Graphics") == L
		and AutoQuality.suggested(RenderingDevice.DEVICE_TYPE_OTHER, "AMD Radeon RX Vega 10 Graphics") == L,
		"las Vega integradas van a Baja y las RX Vega 56/64 no")
	# Con una pantalla de 60 Hz que no deja apagar la sincronización vertical, sostener 60 cuenta.
	check(AutoQuality.sustains(59.8, 50.0, 60.0) and not AutoQuality.sustains(59.8, 50.0) and not AutoQuality.sustains(50.0, 40.0, 60.0)
		and AutoQuality.decide({Settings.Quality.MEDIUM: {"avg": 59.9, "low": 48.0}}, 60.0).quality == Settings.Quality.MEDIUM,
		"con 60 Hz y 60 FPS clavados queda la calidad probada (no Baja)")


# --- G2 ----------------------------------------------------------------------------

func _open_site(zone: String) -> WorkSite:
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = zone
	var site: WorkSite = load(GameState.get_zone(zone).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	return site


## Carga en otro hilo; mientras tapa, el juego queda en pausa y nada de lo que se toca llega al juego.
func _test_loading_screen() -> void:
	print("-- Gráficos G2: pantalla de carga")
	var path := GameState.get_zone("plaza").scene_path
	var packed := await LoadingScreen.load_in_background(get_tree(), path)
	check(packed != null and packed.can_instantiate(), "la zona se carga en segundo plano")
	var missing := await LoadingScreen.load_in_background(get_tree(), "res://no_existe/escena.tscn")
	check(missing == null, "si no se puede cargar así, avisa (y la pantalla cambia de escena como antes)")
	# Sin escena que cargar la pantalla solo tapa: sirve para probar la pausa y el final.
	var screen := LoadingScreen.new()
	add_child(screen)
	check(get_tree().paused and LoadingScreen.busy, "mientras carga, el juego queda en pausa")
	var menu := Control.new()
	menu.add_to_group(GameMenu.GROUP)
	add_child(menu)
	screen._finish()
	check(get_tree().paused and not LoadingScreen.busy, "si la escena nueva abrió un menú mientras cargaba, sigue en pausa")
	menu.visible = false
	screen._finish()
	check(not get_tree().paused, "al terminar de cargar el juego sigue")
	menu.queue_free()
	screen.queue_free()
	await get_tree().process_frame
	check(not LoadingScreen.busy and not get_tree().paused, "no queda nada de la pantalla de carga")
	get_tree().paused = false  # por si algo falló arriba: las demás pruebas necesitan el juego andando


## La muestra de lo que sale después: todo lo que se ve por primera vez en el juego, frente a la cámara, sin
## tocar nada del juego, y se quita toda.
func _test_warmup() -> void:
	print("-- Gráficos G2: precalentado de lo que sale después")
	var site := await _open_site("barrio")
	var money := GameState.money
	var cart_fish := site.cart.get_fish().size()
	var people := site.spawner.customers.size()
	var outside := _fish_in(site).size()
	var holder := Warmup.start(site)
	check(holder != null and holder.process_mode == Node.PROCESS_MODE_ALWAYS,
		"la muestra se arma y se mueve aunque el juego esté en pausa")
	var fish := _fish_in(holder)
	var species := GameState.get_zone_species().size()
	check(fish.size() == species + 1 and fish.all(func(f: FishItem) -> bool:
			return f.freeze and f.collision_layer == 0 and f.collision_mask == 0),
		"cada pescado de la zona entero y unas postas en su bolsa, quietos y sin chocar (%d)" % fish.size())
	check(fish.any(func(f: FishItem) -> bool: return f.is_packed()), "las postas van empacadas (la bolsa también se prepara)")
	check(not holder.find_children("*", "Skeleton3D", true, false).is_empty(), "una persona con su esqueleto")
	check(holder.find_children("*", "CPUParticles3D", true, false).size() >= 4, "destellos, confeti y lluvia")
	check(not holder.find_children("*", "Label3D", true, false).is_empty(), "el dinero que sube")
	check(holder.find_children("*", "", true, false).any(func(n: Node) -> bool: return n is GuideArrow), "la flecha dorada")
	check(holder.get_meta(&"outline", null) is FocusOutline, "el contorno de lo que se mira")
	var cam := site.player.get_active_camera()
	check(cam.is_position_in_frustum(holder.global_position), "la muestra queda delante de la cámara")
	await get_tree().process_frame
	Warmup.finish(holder)
	await get_tree().process_frame
	check(not is_instance_valid(holder) and _fish_in(site).size() == outside, "al terminar se quita toda la muestra")
	check(is_equal_approx(GameState.money, money) and site.cart.get_fish().size() == cart_fish
		and site.spawner.customers.size() == people, "la muestra no cambia nada del juego (dinero, carretilla, gente)")
	Warmup.finish(null)
	check(true, "quitar una muestra que no hay no falla")
	# La vuelta de la cámara deja la cámara (y al jugador) como estaban.
	# (el jugador puede asentarse con la física mientras tanto: se compara la cámara respecto de él y su giro)
	var view_cam := site.get_viewport().get_camera_3d()
	var cam_before := view_cam.transform
	var player_yaw := site.player.rotation.y
	await Warmup.look_around(get_tree(), site)
	check(view_cam.transform.is_equal_approx(cam_before) and is_equal_approx(site.player.rotation.y, player_yaw),
		"la vuelta de la cámara deja la cámara y al jugador como estaban")
	site.queue_free()
	await get_tree().process_frame


func _fish_in(node: Node) -> Array[FishItem]:
	var out: Array[FishItem] = []
	for n in node.find_children("*", "", true, false):
		if n is FishItem:
			out.append(n)
	return out


## Fuera de la pantalla la gente se anima como de lejos (unas pocas veces por segundo).
func _test_offscreen_animation() -> void:
	print("-- Gráficos G2: la gente que no se ve se anima menos seguido")
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.global_transform = Transform3D.IDENTITY  # mira hacia -Z
	await get_tree().process_frame
	check(NpcAnimator.in_view(cam, Vector3(0, 1, -5), NpcAnimator.VIEW_RADIUS), "delante de la cámara se ve")
	check(not NpcAnimator.in_view(cam, Vector3(0, 1, 6), NpcAnimator.VIEW_RADIUS), "detrás de la cámara no se ve")
	check(not NpcAnimator.in_view(cam, Vector3(30, 1, -2), NpcAnimator.VIEW_RADIUS), "muy a un lado no se ve")
	check(NpcAnimator.in_view(cam, Vector3(0, 1, 1.0), NpcAnimator.VIEW_RADIUS),
		"justo detrás pero cerca cuenta como visible (el margen cubre brazos y sombra)")
	var front := AnimatableBody3D.new()
	front.sync_to_physics = false
	add_child(front)
	front.position = Vector3(0, 0, -4)
	NpcVisuals.build(front, Color.RED, CustomerType.Hat.NONE, Color.WHITE)
	var back := AnimatableBody3D.new()
	back.sync_to_physics = false
	add_child(back)
	back.position = Vector3(0, 0, 6)
	NpcVisuals.build(back, Color.BLUE, CustomerType.Hat.NONE, Color.WHITE)
	await get_tree().process_frame
	for i in 5:
		front.position.x += 0.04
		back.position.x += 0.04
		await get_tree().process_frame
	var front_anim := front.get_node("Animator") as NpcAnimator
	var back_anim := back.get_node("Animator") as NpcAnimator
	check(not front_anim.throttled, "la persona que se ve se anima en cada cuadro")
	check(back_anim.throttled, "la que queda detrás de la cámara, unas pocas veces por segundo")
	# Corrección de G2: la gente que no se ve no se pone al día toda en el mismo cuadro (eran picos cada 0,2 s).
	var crowd: Array[NpcAnimator] = []
	for i in 12:
		var body := AnimatableBody3D.new()
		body.sync_to_physics = false
		add_child(body)
		body.position = Vector3(i * 0.7 - 4.0, 0, 8)
		NpcVisuals.build(body, Color.GREEN, CustomerType.Hat.NONE, Color.WHITE)
		crowd.append(body.get_node("Animator") as NpcAnimator)
	var offsets: Array[float] = []
	for a in crowd:
		offsets.append(a._far_offset)
	offsets.sort()
	check(offsets.back() - offsets.front() > NpcAnimator.FAR_STEP * 0.4,
		"cada persona se pone al día en su propio momento (de %.2f a %.2f s)" % [offsets.front(), offsets.back()])
	# Se avanza a mano a 60 cuadros por segundo (así no depende de lo cargada que esté la máquina): antes, las 12 se
	# ponían al día en el mismo cuadro cada 0,2 s.
	for a in crowd:
		a.set_process(false)
	var per_step: Array[int] = []
	for step in 30:
		var n := 0
		for a in crowd:
			var before_time := a._time
			a._process(1.0 / 60.0)
			if a._time != before_time:
				n += 1
		per_step.append(n)
	var most: int = per_step.max()
	var steps_with := per_step.filter(func(v: int) -> bool: return v > 0).size()
	check(steps_with >= 6 and most <= 6,
		"las 12 personas fuera de la pantalla se ponen al día en %d cuadros distintos de 30 (lo más en un cuadro: %d)" % [
			steps_with, most])
	for a in crowd:
		a.get_parent().queue_free()
	front.queue_free()
	back.queue_free()
	cam.queue_free()
	await get_tree().process_frame


## Las partículas de ambiente que salen todo el rato se quedan quietas fuera de la pantalla; las de un
## momento (confeti, destellos) y la lluvia, que va con el jugador, no.
func _test_offscreen_particles() -> void:
	print("-- Gráficos G2: partículas de ambiente fuera de la pantalla")
	var extents := Vector3(2.0, 1.0, 1.5)
	var paused: Array[CPUParticles3D] = [AmbientFx.petals(Vector3.ZERO, 1.1), AmbientFx.smoke(Vector3.ZERO),
		AmbientFx.dust(Vector3.ZERO, extents), AmbientFx.flies(Vector3.ZERO),
		AmbientFx.ice_vapor(null, Vector3.ZERO, Vector3(0.4, 0.05, 0.3)), AmbientFx.ice_drips(null, Vector3.ZERO, Vector3(0.4, 0.0, 0.05))]
	var all_paused := true
	for p in paused:
		var enabler := p.get_node_or_null("OnScreen") as AmbientFx.OnScreenPause
		# Donde nacen las partículas: la caja, la esfera o el punto de quien las echa.
		var half := Vector3.ZERO
		if p.emission_shape == CPUParticles3D.EMISSION_SHAPE_BOX:
			half = p.emission_box_extents
		elif p.emission_shape == CPUParticles3D.EMISSION_SHAPE_SPHERE:
			half = Vector3.ONE * p.emission_sphere_radius
		if enabler == null or not enabler.aabb.encloses(AABB(-half, half * 2.0)):
			all_paused = false
			print("   sin caja que cubra lo que echa: ", p.name)
	check(all_paused, "flores, humo, polvo, moscas y el hielo se pausan fuera de la pantalla (con una caja que cubre lo que echan)")
	# Fuera de la pantalla (sin dibujo, en las pruebas, nada está en pantalla) quedan detenidas y vuelven a
	# moverse apenas se ven.
	var holder := Node3D.new()
	add_child(holder)
	var petals := AmbientFx.petals(Vector3.ZERO, 1.0)
	holder.add_child(petals)
	await get_tree().process_frame
	check(petals.process_mode == Node.PROCESS_MODE_INHERIT,
		"sin pantalla (la medición de CPU) andan todas: se mide lo peor, como en G0")
	AmbientFx.OnScreenPause.headless_always_on = false
	(petals.get_node("OnScreen") as AmbientFx.OnScreenPause)._update()
	check(petals.process_mode == Node.PROCESS_MODE_DISABLED, "fuera de la pantalla las flores se quedan quietas")
	AmbientFx.OnScreenPause.headless_always_on = true
	var pause := petals.get_node("OnScreen") as AmbientFx.OnScreenPause
	check(pause.process_mode == Node.PROCESS_MODE_ALWAYS and pause.can_process(), "quien las detiene sigue atento")
	holder.queue_free()
	var always: Array[CPUParticles3D] = [AmbientFx.confetti(), AmbientFx.sparkle(Color.WHITE), AmbientFx.rain_splash(),
		AmbientFx.work_puffs(Color.WHITE)]
	check(always.all(func(p: CPUParticles3D) -> bool: return p.get_node_or_null("OnScreen") == null),
		"el confeti, los destellos, la lluvia y el polvo al limpiar no se pausan")
	for p in paused + always:
		p.free()


# --- G3 ----------------------------------------------------------------------------

## Las partículas de ambiente siguen la calidad: en Baja menos de la mitad, en Media las de siempre y en Ultra
## un poco más; el confeti y los destellos (avisan de algo) no cambian.
func _test_particles_by_quality() -> void:
	print("-- Gráficos G3: partículas según la calidad")
	var old_quality: int = Settings.values["quality"]
	var p := AmbientFx.petals(Vector3.ZERO, 1.0)
	add_child(p)
	var amounts := []
	for q in [Settings.Quality.LOW, Settings.Quality.MEDIUM, Settings.Quality.ULTRA]:
		Settings.values["quality"] = q
		Settings.apply_world_quality()
		amounts.append(p.amount)
	Settings.values["quality"] = old_quality
	Settings.apply_world_quality()
	check(amounts[0] < amounts[1] and amounts[1] == int(p.get_meta(&"base_amount")) and amounts[2] > amounts[1],
		"flores: menos en Baja, las de siempre en Media y más en Ultra (%s)" % str(amounts))
	check(Settings.scaled_amount(3, 0.1) == 1, "nunca quedan en cero")
	var confetti := AmbientFx.confetti()
	var sparkle := AmbientFx.sparkle(Color.WHITE)
	check(not confetti.is_in_group(Settings.PARTICLE_GROUP) and not sparkle.is_in_group(Settings.PARTICLE_GROUP),
		"el confeti y los destellos no cambian con la calidad")
	confetti.free()
	sparkle.free()
	p.queue_free()


## El sol (y con él el cielo, que se recalcula cada vez que el sol se mueve) cambia de a un minuto de juego.
func _test_sun_steps() -> void:
	print("-- Gráficos G3: el sol se mueve de a un minuto de juego")
	var site := await _open_site("barrio")
	var cycle := site.day_cycle
	GameState.day_running = false
	GameState.time_minutes = 9.0 * 60.0
	cycle.apply_weather()
	var start := cycle.sun.global_basis
	GameState.time_minutes = 9.0 * 60.0 + 0.5
	cycle._update_sun()
	var half := cycle.sun.global_basis
	GameState.time_minutes = 9.0 * 60.0 + 1.0
	cycle._update_sun()
	var minute := cycle.sun.global_basis
	check(start.is_equal_approx(half) and not start.is_equal_approx(minute),
		"en medio minuto de juego el sol no se mueve; al minuto, sí")
	check(cycle.rain.is_in_group(Settings.PARTICLE_GROUP) and int(cycle.rain.get_meta(&"base_amount")) == cycle.RAIN_DROPS,
		"la lluvia sigue la calidad (sus gotas de Media)")
	site.queue_free()
	await get_tree().process_frame


## La sombra de la gente llega hasta una distancia según la calidad; los reflejos de los interiores reservan
## lugar para pocas sondas (antes 64: cientos de MB de memoria de video que no se usaban).
func _test_person_shadows_and_memory() -> void:
	print("-- Gráficos G3: sombras de la gente y memoria de los reflejos")
	var holder := Node3D.new()
	add_child(holder)
	var model := NpcVisuals.build_person(holder, NpcVisuals.Look.random("habitual"), false)
	var shadow := model.get_node("Shadow") as GeometryInstance3D
	var old_quality: int = Settings.values["quality"]
	var ranges := []
	for q in [Settings.Quality.LOW, Settings.Quality.MEDIUM, Settings.Quality.HIGH, Settings.Quality.ULTRA]:
		Settings.values["quality"] = q
		Settings.apply_world_quality()
		ranges.append(shadow.visibility_range_end)
	Settings.values["quality"] = old_quality
	Settings.apply_world_quality()
	check(shadow.is_in_group(Settings.PERSON_SHADOW_GROUP) and ranges[0] > 0.0 and ranges[0] < ranges[1]
		and ranges[1] < ranges[2] and ranges[3] == 0.0,
		"la sombra de la gente llega más lejos con más calidad y en Ultra no tiene límite (%s)" % str(ranges))
	check(int(ProjectSettings.get_setting("rendering/reflections/reflection_atlas/reflection_count")) <= 8,
		"los reflejos reservan lugar para pocas sondas (los interiores usan una)")
	holder.queue_free()


# --- G4 ----------------------------------------------------------------------------

## Cada persona sigue siendo una sola malla con un solo material, con su esqueleto de siempre, y ahora trae
## tres expresiones (formas de mezcla). Todos los peinados, gorros y tipos de persona se arman bien.
func _test_people_build() -> void:
	print("-- Gráficos G4: personas (malla, esqueleto, peinados, ropa)")
	var holder := Node3D.new()
	add_child(holder)
	var ok_meshes := true
	var tops: Array[float] = []
	var styles := ["habitual", "restaurantero", "turista", "regateador", "exigente", "boda", "influencer",
		"asistente", "aseador", "inspector", "domiciliario", "ladron", ""]
	var hairstyles := ["short", "long", "bun", "bald", "ponytail", "curly", "braids"]
	var hats := [CustomerType.Hat.NONE, CustomerType.Hat.CAP, CustomerType.Hat.CHEF, CustomerType.Hat.SUN_HAT,
		CustomerType.Hat.SCARF]
	var i := 0
	for style: String in styles:
		for hair: String in hairstyles:
			var look := NpcVisuals.Look.random(style)
			look.hairstyle = hair
			look.hat = hats[i % hats.size()]
			i += 1
			var person := Node3D.new()
			holder.add_child(person)
			var model := NpcVisuals.build_person(person, look, false)
			var mi := model.get_node("Skeleton/BodyMesh") as MeshInstance3D
			var mesh := mi.mesh as ArrayMesh
			if mesh == null or mesh.get_surface_count() != 1 or mesh.get_blend_shape_count() != NpcVisuals.EXPRESSIONS.size() + 1 \
					or mesh.surface_get_material(0) != ArtMaterials.vertex(ArtMaterials.Kind.MATTE):
				ok_meshes = false
				print("   mal armada: %s / %s" % [style, hair])
			tops.append(float(model.get_meta(&"top", 0.0)) / model.scale.y)
	check(ok_meshes, "cada persona es una malla con un material y sus expresiones (%d combinaciones de tipo y peinado)" % i)
	check(tops.min() > 1.65 and tops.max() < 2.0, "lo más alto de cada persona queda entre la cabeza y el gorro de chef")
	var skel := holder.get_child(0).get_node("Model/Skeleton") as Skeleton3D
	var bones: Array[String] = []
	for b in skel.get_bone_count():
		bones.append(skel.get_bone_name(b))
	check(bones == NpcVisuals.BONE_NAMES, "el esqueleto es el de siempre (los gestos de la Fase 11 siguen sirviendo)")
	var body := CharacterBody3D.new()
	holder.add_child(body)
	NpcVisuals.build(body, Color.WHITE, CustomerType.Hat.NONE, Color.BLACK, null, "habitual")
	var shape := (body.get_child(0) as CollisionShape3D).shape as CapsuleShape3D
	check(shape != null and is_equal_approx(shape.radius, 0.3) and is_equal_approx(shape.height, 1.7),
		"la cápsula de choque no cambia")
	holder.queue_free()


## La cara cambia con el ánimo: sonrisa al pagar, ceño fruncido bravo o impaciente, la boca se mueve al
## regatear; tranquila, una sonrisa leve.
func _test_people_expressions() -> void:
	print("-- Gráficos G4: expresiones de la cara")
	check(NpcAnimator.face_targets(&"happy", 0.0)[0] > 0.9 and NpcAnimator.face_targets(&"angry", 0.0)[1] > 0.9
		and NpcAnimator.face_targets(&"impatient", 0.0)[1] > 0.4 and NpcAnimator.face_targets(&"", 0.0)[0] > 0.1,
		"cada ánimo tiene su expresión")
	var talking: Array[float] = []
	for t in [0.0, 0.05, 0.1, 0.15, 0.2]:
		talking.append(NpcAnimator.face_targets(&"haggle", t)[2])
	check(talking.max() - talking.min() > 0.3, "al regatear la boca se abre y se cierra (habla)")
	var body := MoodBodyG4.new()
	add_child(body)
	NpcVisuals.build(body, Color.WHITE, CustomerType.Hat.NONE, Color.BLACK, null, "habitual")
	var anim := body.get_node("Animator") as NpcAnimator
	body.mood = &"happy"
	for k in 30:
		await get_tree().process_frame
		anim._process(0.05)
	var smile := anim.get_expression(&"smile")
	body.mood = &"angry"
	for k in 30:
		anim._process(0.05)
	var frown := anim.get_expression(&"frown")
	var smile_after := anim.get_expression(&"smile")
	check(smile > 0.8 and frown > 0.8 and smile_after < 0.2,
		"contenta sonríe (%.2f) y brava frunce el ceño (%.2f; la sonrisa baja a %.2f)" % [smile, frown, smile_after])
	body.queue_free()
	await get_tree().process_frame


## Cada cliente de un tipo sale distinto, pero el tipo se sigue leyendo (camisa del color del tipo).
func _test_people_variety() -> void:
	print("-- Gráficos G4: variedad de la gente")
	var t := GameState.get_customer_type("habitual")
	var combos := {}
	var same_hue := true
	for i in 40:
		var look := NpcVisuals.Look.random("habitual")
		look.shirt = t.color
		look.hat = t.hat
		look.hat_color = t.hat_color
		NpcVisuals.vary(look, "habitual")
		combos["%s|%d|%s|%s|%s" % [look.shirt.to_html().substr(0, 4), look.hat, look.hat_color.to_html(), "stripes" in look.extras,
			look.hairstyle]] = true
		if absf(look.shirt.h - t.color.h) > 0.02 or absf(look.shirt.s - t.color.s) > 0.2:
			same_hue = false
	check(combos.size() >= 12, "las vecinas habituales salen distintas (%d combinaciones de 40)" % combos.size())
	check(same_hue, "la camisa sigue siendo del color del tipo de cliente (se lee qué tipo es)")
	# Revisión de G3 a G8: con el tono que varía, ningún par de tipos de cliente se acerca de más.
	var worst := INF
	var worst_pair := ""
	var types := GameState.customer_types
	for a in types.size():
		for b in range(a + 1, types.size()):
			for i in 5:
				for j in 5:
					var x := _shaded(types[a].color, i / 4.0)
					var y := _shaded(types[b].color, j / 4.0)
					var dist := Vector3(x.r - y.r, x.g - y.g, x.b - y.b).length()
					if dist < worst:
						worst = dist
						worst_pair = "%s y %s" % [types[a].id, types[b].id]
	check(worst >= 0.09, "ningún par de tipos de cliente se confunde por el tono de la camisa (lo más cerca: %.3f, %s)" % [
		worst, worst_pair])
	var bald := 0
	for style: String in ["habitual", "turista", "exigente", "boda", "influencer", "restaurantero", "asistente", ""]:
		for i in 60:
			if NpcVisuals.Look.random(style).hairstyle == "bald":
				bald += 1
	check(bald == 0, "nadie sale calvo, salvo algunos regateadores (%d)" % bald)
	var staff := NpcVisuals.Look.random("asistente")
	staff.shirt = Color(0.2, 0.5, 0.3)
	staff.hat = CustomerType.Hat.CAP
	NpcVisuals.vary(staff, "asistente")
	check(staff.shirt == Color(0.2, 0.5, 0.3) and staff.hat == CustomerType.Hat.CAP and not "stripes" in staff.extras,
		"los empleados no cambian de uniforme")
	var holder := Node3D.new()
	add_child(holder)
	var look := NpcVisuals.Look.random("regateador")
	look.extras.append("stripes")
	var model := NpcVisuals.build_person(holder, look, false)
	var mesh := (model.get_node("Skeleton/BodyMesh") as MeshInstance3D).mesh
	check(mesh.get_surface_count() == 1, "la camisa a rayas sigue siendo una sola malla")
	holder.free()


## En la calle, quien pasa no atraviesa a quien espera en la fila: pasa por detrás (y quien espera da un paso
## al frente si la acera es angosta). El punto de entrega (el cuerpo) no se mueve.
func _test_street_pass_queue() -> void:
	print("-- Gráficos G4: pasar junto a la fila de la carretilla")
	for zone in ["barrio", "giron"]:
		var site := await _open_site(zone)
		var sp := site.spawner
		var waiting: Array[Customer] = []
		for i in 3:
			var c := sp.spawn_passerby(true, "habitual")
			c.state = Customer.State.WAITING
			c.patience = 999.0
			c.max_patience = 999.0
			c.queue_target = Vector3(sp._cart_x() + i * sp.queue_spacing, sp.walk_y, sp.sidewalk_z)
			c.position = c.queue_target
			sp.queue.append(c)
			waiting.append(c)
		var walker := sp.spawn_passerby(false, "turista", 1.0)
		walker.wants_to_buy = false
		walker._decided = true
		walker.position = Vector3(sp._cart_x() - 6.0, sp.walk_y, sp.sidewalk_z - 0.2)
		var leaver := sp.spawn_passerby(false, "habitual", -1.0)
		leaver._decided = true
		leaver.position = Vector3(sp._cart_x() + 7.0, sp.walk_y, sp.sidewalk_z + 0.2)
		var closest := INF
		Engine.time_scale = 3.0
		for k in 220:
			await get_tree().physics_frame
			for c in waiting:
				for p: Customer in [walker, leaver]:
					var a: Vector3 = (p.get_node("Model") as Node3D).global_position
					var b: Vector3 = (c.get_node("Model") as Node3D).global_position
					if absf(a.x - b.x) < 0.35:
						closest = minf(closest, absf(a.z - b.z))
		Engine.time_scale = 1.0
		var still := true
		for i in 3:
			still = still and waiting[i].position.distance_to(waiting[i].queue_target) < 0.01
		check(closest >= 0.45, "%s: quien pasa no atraviesa a la fila (lo más cerca: %.2f m de centro a centro; carril %.2f, paso al frente %.2f)" \
			% [zone, closest, sp.pass_offset(), sp.step_forward()])
		check(still, "%s: quien espera sigue en su puesto (se entrega igual)" % zone)
		site.queue_free()
		await get_tree().process_frame


## En la pescadería nadie se para encima de otro: los puestos de la fila quedan a 0,9 m o más y dos clientes
## no miran la misma vitrina desde el mismo sitio.
func _test_shop_spacing() -> void:
	print("-- Gráficos G4: separación en la pescadería")
	GameState.game_active = false
	GameState.new_game()
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = [{"id": "display_large", "x": 1.0, "z": -0.5, "rot": 0}, {"id": "display_small", "x": -2.0, "z": -0.5, "rot": 0},
		{"id": "register", "x": -1.5, "z": 1.5, "rot": 0}, {"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0},
		{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}]
	var l := GameState.get_local("local_esperanza")
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
	var site: RenovationSite = load(l.scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 20:
		await get_tree().physics_frame
	site.shop.auto_spawn = false
	var spots := site.shop.queue_spots(GameState.balance.max_queue + 2)
	var min_gap := INF
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			min_gap = minf(min_gap, Vector2(spots[i].x - spots[j].x, spots[i].z - spots[j].z).length())
	check(spots.size() == GameState.balance.max_queue + 2 and spots[0].distance_to(site.shop.register_spot) < 0.01,
		"el primero de la fila sigue en la caja")
	check(min_gap >= 0.89, "los puestos de la fila quedan separados (lo más cerca: %.2f m)" % min_gap)
	var a := site.shop.spawn_passerby(false, "habitual") as ShopCustomer
	var b := site.shop.spawn_passerby(false, "turista") as ShopCustomer
	check(site.shop.browse_spots.size() < 2 or a.browse_spot.distance_to(b.browse_spot) > 0.5,
		"dos clientes miran vitrinas distintas (%s y %s; vitrinas %s)" % [a.browse_spot, b.browse_spot, site.shop.browse_spots])
	var tiles := site.get_node_or_null("WallTiles") as MeshInstance3D
	check(tiles != null and tiles.find_children("*", "CollisionObject3D", true, false).is_empty(),
		"la pescadería tiene zócalo de azulejo y afiches (G5 y G7), sin choques")
	var frames := site.get_node_or_null("WindowFrames") as MeshInstance3D
	check(frames != null and site.get_node_or_null("WindowShine") != null \
			and frames.find_children("*", "CollisionObject3D", true, false).is_empty(),
		"las ventanas de la pescadería tienen marco y reflejos (G7), sin choques")
	site.queue_free()
	GameState.game_active = false
	await get_tree().process_frame


## G7: con lluvia el día es más oscuro, con más contraste y menos color en todas las zonas (antes era una neblina
## lechosa casi tan clara como el sol), y los letreros noruegos dicen qué son en el idioma del jugador.
func _test_light_and_color() -> void:
	print("-- Gráficos G7: luz y color por zona con lluvia, y letreros noruegos")
	for zone in ["barrio", "plaza", "giron", "floridablanca", "noruega"]:
		var site := await _open_site(zone)
		var env := site.day_cycle.world_environment.environment
		GameState.weather = GameState.Weather.SUNNY
		site.day_cycle.apply_weather()
		var sunny := [env.tonemap_exposure, env.adjustment_contrast, env.adjustment_saturation]
		GameState.weather = GameState.Weather.RAIN
		site.day_cycle.apply_weather()
		check(env.tonemap_exposure < sunny[0] and env.adjustment_contrast > sunny[1] and env.adjustment_saturation < sunny[2],
			"con lluvia %s es más oscuro, con más contraste y menos color (exposición %.2f → %.2f)" % [zone, sunny[0],
			env.tonemap_exposure])
		GameState.weather = GameState.Weather.SUNNY
		site.day_cycle.apply_weather()
		if zone == "noruega":
			# El letrero muestra la primera línea y debajo, más pequeña, la segunda (ArtText: un "SubLine").
			for key in ["WHOLESALE_SIGN_NORWAY", "ZONE_SIGN_NORWAY"]:
				var lines := tr(key).split("\n")
				var sub: Label3D = null
				for label: Label3D in site.find_children("*", "Label3D", true, false):
					if label.text == lines[0] and label.get_node_or_null("SubLine") is Label3D:
						sub = label.get_node("SubLine") as Label3D
				check(lines.size() == 2 and lines[0].begins_with("FISKE") and sub != null and sub.text == lines[1]
					and lines[1].length() > 3,
					"el letrero %s sigue en noruego y debajo dice qué es en el idioma del jugador (%s)" % [key,
						tr(key).replace("\n", " / ")])
		site.queue_free()
		GameState.game_active = false
		await get_tree().process_frame


## Con un menú abierto (el mapa, el resumen) el HUD se esconde y vuelve al cerrarlo; si el modo foto lo tenía
## oculto, sigue oculto.
func _test_hud_hidden_by_menus() -> void:
	print("-- Gráficos G6: el HUD se esconde con los menús")
	var site := await _open_site("barrio")
	await get_tree().process_frame
	check(site.hud.visible, "en la calle se ve el HUD")
	site.open_menu("map")
	await get_tree().process_frame
	await get_tree().process_frame
	check(not site.hud.visible, "con el mapa abierto el HUD no asoma por los bordes")
	site.menus["map"].close()
	await get_tree().process_frame
	await get_tree().process_frame
	check(site.hud.visible and not get_tree().paused, "al cerrar el mapa vuelve el HUD")
	site.hud.set_photo_mode(true)
	site.open_menu("map")
	await get_tree().process_frame
	site.menus["map"].close()
	await get_tree().process_frame
	await get_tree().process_frame
	check(not site.hud.visible, "con el modo foto encendido, cerrar un menú no muestra el HUD")
	site.hud.set_photo_mode(false)
	site.queue_free()
	await get_tree().process_frame


## El piso de cada zona tiene desgaste (G6): una malla, sin sombra ni choques, plana y apenas encima del piso.
func _test_ground_wear() -> void:
	print("-- Gráficos G6: desgaste de los pisos")
	for zone in ["barrio", "plaza", "giron", "floridablanca", "noruega"]:
		var site := await _open_site(zone)
		var wear := site.get_node_or_null("Ground/GroundWear") as MeshInstance3D
		var ok := wear != null and wear.mesh != null and wear.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
			and wear.find_children("*", "CollisionObject3D", true, false).is_empty()
		var tris := 0
		var flat := true
		if ok:
			for i in wear.mesh.get_surface_count():
				var arrays := wear.mesh.surface_get_arrays(i)
				tris += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
				var ys: PackedFloat32Array = []
				for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
					ys.append(v.y)
				# Plano: ninguna marca sube más de 1 cm sobre su piso ni se hunde bajo el piso más bajo.
				if ys.size() > 0 and (Array(ys).max() > 0.5 or Array(ys).min() < -0.2):
					flat = false
		check(ok and flat and tris > 200 and tris < 20000,
			"%s: el piso tiene desgaste (una malla de %d triángulos, plana, sin sombra ni choques)" % [zone, tris])
		if ok:
			_check_wear_under_paint(site, wear, zone)
		if zone == "barrio":
			# Frentes de la ferretería y del local en venta (G6): solo dibujo; los choques no cambian.
			var fronts: Array = [site.get_node_or_null("ToolShop/ShopFront"), site.get_node_or_null("LocalForSale/ShopFront")]
			var awning := site.get_node_or_null("ToolShop/Awning") as GreyboxBlock
			check(fronts.all(func(f: Node) -> bool: return f is MeshInstance3D and f.find_children("*", "CollisionObject3D", true, false).is_empty())
				and awning != null and not awning.visible, "la ferretería y el local en venta tienen su frente (sin choques nuevos)")
			await _check_tool_shop_sign(site)
		if zone == "noruega":
			await _check_norway_sign(site)
		site.queue_free()
		await get_tree().process_frame


## Los vértices del desgaste de `wear` (en el espacio de Ground) que caen dentro del rectángulo de `b`.
func _wear_vertices_in(wear: MeshInstance3D, b: GreyboxBlock) -> PackedVector3Array:
	var out: PackedVector3Array = []
	for i in wear.mesh.get_surface_count():
		for v: Vector3 in wear.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
			if absf(v.x - b.position.x) <= b.size.x * 0.5 and absf(v.z - b.position.z) <= b.size.z * 0.5:
				out.append(v)
	return out


## Revisión de G3 a G8 (ronda 2): el desgaste queda por debajo de lo pintado (la línea amarilla y los trazos del eje,
## y los pasos de cebra y las tapas a 6 mm de la calle) y no repite las juntas de los pisos que ya tienen su dibujo.
func _check_wear_under_paint(site: Node3D, wear: MeshInstance3D, zone: String) -> void:
	var ground := site.get_node("Ground")
	var road := ground.get_node_or_null("Road") as GreyboxBlock
	if road:
		var road_top := road.position.y + road.size.y
		var over := 0
		var lift := 0.0
		for v in _wear_vertices_in(wear, road):
			if v.y < road_top + 0.05:
				lift = maxf(lift, v.y - road_top)
		for n in ground.get_children():
			var mark := n as GreyboxBlock
			if mark and (String(mark.name).begins_with("LaneMark") or String(mark.name).begins_with("LaneLine")):
				for v in _wear_vertices_in(wear, mark):
					if v.y >= mark.position.y + mark.size.y and v.y < road_top + 0.05:
						over += 1
		check(over == 0 and lift < 0.006, "%s: el desgaste de la calle queda debajo de la pintura (%d vértices encima de las rayas; sube %.1f mm, las cebras y las tapas van a 6 mm)" % [zone, over, lift * 1000.0])
	var joints := 0
	var own := 0
	for n in ground.get_children():
		var b := n as GreyboxBlock
		if b == null or not GroundWear._has_own_pattern(b):
			continue
		own += 1
		var joint_y := b.position.y + b.size.y + float(GroundWear.LIFT["joint"])
		for v in _wear_vertices_in(wear, b):
			if absf(v.y - joint_y) < 0.0002:
				joints += 1
	if own > 0:
		check(joints == 0, "%s: sin juntas del desgaste sobre los pisos que ya tienen su dibujo (%d vértices de juntas)" % [zone, joints])


## Revisión de G3 a G8 (ronda 2): desde la calle, de cerca o de lejos, el toldo de la ferretería y su faldón no tapan
## las letras de "FERRETERÍA" (con la lona inclinada hasta 2,30 m y el faldón de 18 cm, desde más de 4 m tapaban la
## mitad de arriba). Las mayúsculas con su contorno se ven desde cualquier distancia; la tilde, hasta unos 10 m.
func _check_tool_shop_sign(site: Node3D) -> void:
	var shop := site.get_node("ToolShop") as Node3D
	var sign := shop.get_node("Sign") as Label3D
	await get_tree().process_frame
	# Las mayúsculas: la línea va centrada en el letrero; la base queda a "ascenso" del borde de arriba de la línea.
	var font: Font = sign.font
	var ascent := font.get_ascent(sign.font_size) * sign.pixel_size
	var line := (font.get_ascent(sign.font_size) + font.get_descent(sign.font_size)) * sign.pixel_size
	var baseline := sign.position.y + line * 0.5 - ascent
	var outline := sign.outline_size * 0.5 * sign.pixel_size
	var caps_top := baseline + ArtText.cap_height_of(sign) + outline
	var sign_box := sign.transform * sign.get_aabb()
	var accent_top := sign_box.end.y
	# Lo que de verdad se dibuja delante del letrero (la lona y el faldón; ronda 3: antes se calculaba con la
	# fórmula y la prueba no fallaba si el dibujo volvía a lo de antes): cada vértice de la malla del frente que
	# queda delante del letrero, más arriba que el pie de las letras y dentro de su ancho.
	var front := shop.get_node("ShopFront") as MeshInstance3D
	var pts: Array[Vector2] = []  # (alto, distancia delante del letrero)
	var lowest := INF
	for i in front.mesh.get_surface_count():
		for v: Vector3 in front.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
			var p := front.transform * v
			if p.z > sign.position.z + 0.05 and p.y > baseline and absf(p.x - sign.position.x) < sign_box.size.x * 0.5:
				pts.append(Vector2(p.y, p.z - sign.position.z))
				lowest = minf(lowest, p.y)
	var covered: Array[String] = []
	# Los ojos del jugador a 1,6 m del piso, en la calle o en el andén (en el espacio de la ferretería).
	for eye_y: float in [1.6 - shop.position.y, 1.6]:
		for d: float in [2.5, 4.0, 6.0, 8.0, 12.0, 20.0, 30.0]:
			for pt in pts:
				if caps_top - (caps_top - eye_y) * pt.y / d >= pt.x and not covered.has("mayúsculas a %.0f m" % d):
					covered.append("mayúsculas a %.0f m" % d)
				if d <= 8.0 and accent_top - (accent_top - eye_y) * pt.y / d >= pt.x and not covered.has("tilde a %.0f m" % d):
					covered.append("tilde a %.0f m" % d)
	check(covered.is_empty() and caps_top > baseline + 0.2 and pts.size() >= 8,
		"desde la calle, de cerca y de lejos, el toldo de la ferretería no tapa las letras (mayúsculas con contorno hasta %.2f m, tilde hasta %.2f m; lo más bajo del toldo delante, %.2f m; tapado: %s)" % [
			caps_top, accent_top, lowest, covered])


## Revisión de G3 a G8 (ronda 1): el toldo del mayorista de Noruega no corta "Mayorista de pescado" (la línea en el
## idioma del jugador, debajo del nombre en noruego): queda por encima del faldón, que va delante del letrero.
func _check_norway_sign(site: Node3D) -> void:
	var stall := site.get_node("Wholesaler") as Node3D
	var sign := stall.get_node("Sign") as Label3D
	var awning := stall.get_node("Awning") as GreyboxBlock
	await get_tree().process_frame
	var sub := sign.get_node_or_null("SubLine") as Label3D
	var lowest := INF
	for label: Label3D in [sign, sub]:
		if label and label.visible and label.text != "":
			var box := (sign.transform * (label.transform if label != sign else Transform3D.IDENTITY)) * label.get_aabb()
			lowest = minf(lowest, box.position.y)
	# El faldón del toldo (StallVisual._awning): de 30 cm, centrado 8 cm por debajo de la lona.
	var valance_top := awning.position.y - 0.08 + 0.15
	check(sub != null and lowest > valance_top + 0.02,
		"el letrero del mayorista de Noruega y su línea traducida quedan por encima del faldón del toldo (desde %.2f m; faldón hasta %.2f m)" % [lowest, valance_top])


## Cada calidad pone cada parte en su nivel; cambiar una parte deja "Personalizada" y se aplica al instante;
## las opciones guardadas antes de G8 toman las partes de su calidad.
func _test_gfx_presets() -> void:
	print("-- Gráficos G8: calidades y partes de los gráficos")
	var old_q := int(Settings.get_value("quality"))
	Settings.set_value("quality", Settings.Quality.HIGH)
	var ok := true
	for k in Settings.GFX_KEYS:
		if Settings.gfx(k) != int(Settings.GFX_PRESETS[k][Settings.Quality.HIGH]) or int(Settings.get_value(k)) != Settings.gfx(k):
			ok = false
	check(ok, "con Alta, cada parte queda en el nivel de Alta (y se copia para Personalizada)")
	Settings.set_value("gfx_aa", 0)
	check(int(Settings.get_value("quality")) == Settings.Quality.CUSTOM and Settings.gfx("gfx_aa") == 0
		and Settings.gfx("gfx_shadows") == 2, "cambiar una parte deja la calidad en Personalizada y las demás como estaban")
	check(get_viewport().msaa_3d == Viewport.MSAA_DISABLED, "se aplica al instante (bordes con FXAA: sin MSAA)")
	Settings.set_value("gfx_aa", 2)
	check(get_viewport().msaa_3d == Viewport.MSAA_4X, "MSAA 4× al elegirlo")
	Settings.set_value("gfx_particles", 2)
	check(is_equal_approx(Settings.particle_ratio(), 1.3), "partículas: muchas (130 %)")
	Settings.set_value("gfx_people_shadows", 0)
	check(is_equal_approx(Settings.person_shadow_range(), 15.0), "sombras de la gente hasta 15 m")
	Settings.set_value("quality", Settings.Quality.LOW)
	check(Settings.gfx("gfx_aa") == 0 and Settings.gfx("gfx_glow") == 0 and int(Settings.get_value("gfx_particles")) == 0,
		"elegir Baja vuelve a poner todas las partes en Baja")
	# Un cambio que deja la parte igual que en la calidad elegida no la vuelve Personalizada.
	Settings.set_value("gfx_shadows", 0)
	check(int(Settings.get_value("quality")) == Settings.Quality.LOW, "poner una parte en el nivel que ya tenía no cambia la calidad")
	check(Settings.QUALITY_KEYS.size() == 5 and Settings.QUALITY_KEYS[Settings.Quality.CUSTOM] == "OPT_QUALITY_CUSTOM",
		"la lista de calidades tiene Personalizada")
	# Opciones guardadas antes de G8 (sin las partes): toman las de su calidad.
	var old_path := Settings.save_path
	var path := "user://test_opciones_g8.cfg"
	var cfg := ConfigFile.new()
	cfg.set_value(Settings.SECTION, "quality", Settings.Quality.ULTRA)
	cfg.set_value(Settings.SECTION, "auto_quality_done", true)
	cfg.save(path)
	Settings.save_path = path
	Settings.load_settings()
	check(int(Settings.get_value("quality")) == Settings.Quality.ULTRA and int(Settings.get_value("gfx_ao")) == 3
		and int(Settings.get_value("gfx_particles")) == 2, "unas opciones viejas en Ultra cargan con las partes de Ultra")
	cfg.set_value(Settings.SECTION, "quality", 7)
	cfg.save(path)
	Settings.load_settings()
	check(int(Settings.get_value("quality")) == Settings.Quality.CUSTOM and Settings.gfx("gfx_shadows") >= 0,
		"una calidad fuera de la lista queda en un valor válido")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	Settings.save_path = old_path
	Settings.load_settings()
	Settings.set_value("quality", old_q)


## Neblina, distancia de dibujo y gente decorativa se aplican en la escena al instante; los clientes nunca se
## esconden.
func _test_gfx_scene_options() -> void:
	print("-- Gráficos G8: neblina, distancia de dibujo y gente decorativa")
	Settings.set_value("quality", Settings.Quality.MEDIUM)
	var site := await _open_site("plaza")
	await get_tree().process_frame
	var vendors := get_tree().get_nodes_in_group(Settings.CROWD_GROUP)
	var customer := site.spawner.spawn_passerby(false, "habitual")
	await get_tree().process_frame
	check(vendors.size() >= 3 and vendors.all(func(v: Node3D) -> bool: return v.visible), "en Media se ve toda la gente decorativa (%d)" % vendors.size())
	Settings.set_value("gfx_crowd", 0)
	var shown := vendors.filter(func(v: Node3D) -> bool: return v.visible).size()
	check(shown > 0 and shown < vendors.size() and customer.visible, "con Poca se ve una parte (%d de %d) y los clientes siguen" % [shown, vendors.size()])
	var ranged: GeometryInstance3D = null
	for n in site.find_children("*", "GeometryInstance3D", true, false):
		if n.has_meta(&"vis_end_base") and not n.is_in_group(Settings.PERSON_SHADOW_GROUP):
			ranged = n
			break
	Settings.set_value("gfx_draw_distance", 0)
	check(ranged != null and is_equal_approx(ranged.visibility_range_end, float(ranged.get_meta(&"vis_end_base")) * 0.75),
		"distancia de dibujo corta: lo que tiene rango se dibuja hasta el 75 %")
	Settings.set_value("gfx_draw_distance", 1)
	check(ranged != null and is_equal_approx(ranged.visibility_range_end, float(ranged.get_meta(&"vis_end_base"))),
		"y vuelve a la de siempre")
	Settings.set_value("gfx_fog", 0)
	var env := (site.get_node("WorldEnvironment") as WorldEnvironment).environment
	site.day_cycle.apply_weather()
	check(not env.fog_enabled, "sin neblina aunque empiece el día (el clima no la vuelve a poner)")
	Settings.set_value("quality", Settings.Quality.MEDIUM)
	check(env.fog_enabled and vendors.all(func(v: Node3D) -> bool: return v.visible), "al volver a Media, todo como estaba")
	site.queue_free()
	await get_tree().process_frame
	# Revisión de G3 a G8: elegidas antes de entrar a la zona, también valen para lo que la zona arma al entrar.
	Settings.set_value("gfx_crowd", 0)
	Settings.set_value("gfx_draw_distance", 0)
	var again := await _open_site("plaza")
	await get_tree().process_frame
	var mine := get_tree().get_nodes_in_group(Settings.CROWD_GROUP).filter(
		func(v: Node) -> bool: return again.is_ancestor_of(v))
	var seen := mine.filter(func(v: Node3D) -> bool: return v.visible).size()
	var short := 0
	var with_range := 0
	for n in again.find_children("*", "GeometryInstance3D", true, false):
		if n.has_meta(&"vis_end_base") and not n.is_in_group(Settings.PERSON_SHADOW_GROUP):
			with_range += 1
			if is_equal_approx(n.visibility_range_end, float(n.get_meta(&"vis_end_base")) * 0.75):
				short += 1
	check(mine.size() >= 3 and seen < mine.size() and with_range > 0 and short == with_range,
		"elegidas antes de entrar, la gente decorativa (%d de %d) y la distancia de dibujo (%d de %d) se aplican al entrar" % [
			seen, mine.size(), short, with_range])
	Settings.set_value("quality", Settings.Quality.MEDIUM)
	again.queue_free()
	await get_tree().process_frame


## El panel de Gráficos avanzados se abre desde Opciones, muestra cada parte con su ayuda, se traduce y cabe
## entero en la Steam Deck con el texto al 120 %.
func _test_gfx_panel() -> void:
	print("-- Gráficos G8: panel de Gráficos avanzados")
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	root.content_scale_factor = 1.2
	var options := OptionsMenu.new()
	options.allow_performance_test = true
	add_child(options)
	await get_tree().process_frame
	var button := options.find_child("GraphicsButton", true, false) as Button
	check(button != null, "Opciones tiene Gráficos avanzados")
	button.pressed.emit()
	for i in 3:
		await get_tree().process_frame
	var panel := options._graphics
	check(panel.visible and panel._grid.get_child_count() == GraphicsPanel.ROWS.size() * 2, "el panel muestra las %d partes" % GraphicsPanel.ROWS.size())
	var visible_rect := root.get_visible_rect()
	var fits := true
	for scroll in options.find_children("PanelScroll", "ScrollContainer", true, false):
		if (scroll as Control).is_visible_in_tree():
			var r := ((scroll as Node).get_child(0).get_child(0) as Control).get_global_rect()
			if not visible_rect.grow(1.0).encloses(r):
				fits = false
				print("   no cabe: ", r)
	check(fits, "Opciones y Gráficos avanzados caben enteros en 1280×800 con el texto al 120 %")
	# La ayuda dice lo de la parte enfocada.
	var ao := panel.find_child("gfx_ao", true, false) as Control
	ao.focus_entered.emit()
	check(panel._help.text == "OPT_GFX_AO_HINT", "la ayuda de abajo dice qué hace la parte enfocada")
	# Cambiar algo en el panel deja Personalizada y Opciones lo muestra al volver.
	Settings.set_value("quality", Settings.Quality.MEDIUM)
	panel.refresh()
	(panel.find_child("gfx_glow", true, false) as CheckButton).button_pressed = false
	panel.closed.emit()
	await get_tree().process_frame
	var quality_box := options._first_control as OptionButton
	check(int(Settings.get_value("quality")) == Settings.Quality.CUSTOM and quality_box.selected == Settings.Quality.CUSTOM,
		"apagar el resplandor deja Personalizada y la lista de Opciones lo muestra")
	# Todos los textos del panel existen en español y en inglés.
	var missing: Array[String] = []
	for loc in ["es", "en"]:
		TranslationServer.set_locale(loc)
		for row: Array in GraphicsPanel.ROWS:
			for key: String in [row[1], row[1] + "_HINT"] + (row[2] as Array):
				if key.begins_with("OPT_") and tr(key) == key:
					missing.append("%s (%s)" % [key, loc])
		for key in ["OPT_GFX_TITLE", "OPT_GFX_OPEN", "OPT_GFX_OPEN_HINT", "OPT_QUALITY_CUSTOM"]:
			if tr(key) == key:
				missing.append("%s (%s)" % [key, loc])
	TranslationServer.set_locale("es")
	check(missing.is_empty(), "todos los textos del panel están en español y en inglés %s" % [missing])
	# Las opciones de pantalla de Opciones también tienen su ayuda corta: el globo del ratón siempre y la línea de
	# abajo con la vista ancha (en la Steam Deck al 120 % no cabe una línea más).
	var hint_keys: Array[String] = ["OPT_QUALITY_HINT", "OPT_WINDOW_MODE_HINT", "OPT_VSYNC_HINT", "OPT_FPS_LIMIT_HINT",
		"OPT_RENDER_SCALE_HINT", "OPT_UPSCALER_HINT", "OPT_FOV_HINT"]
	var no_hint: Array[String] = []
	var vsync: Control = null
	for key in hint_keys:
		var with_tip := options.find_children("*", "Control", true, false).filter(
			func(c: Control) -> bool: return c.tooltip_text == key)
		if with_tip.is_empty():
			no_hint.append(key)
		elif key == "OPT_VSYNC_HINT":
			vsync = with_tip[0]
		for loc in ["es", "en"]:
			TranslationServer.set_locale(loc)
			if tr(key) == key:
				no_hint.append("%s (%s)" % [key, loc])
	TranslationServer.set_locale("es")
	check(no_hint.is_empty(), "calidad, ventana, sincronización, límite de FPS, escala, escalado y campo de visión tienen su ayuda en los dos idiomas %s" % [no_hint])
	# En la Steam Deck al 120 % Opciones va siempre con una opción por fila (el ancho sale 1600 o 1599,9999 según el
	# redondeo) y la línea de ayuda no se muestra; "Más…" se alcanza con el mando desde la calidad y vuelve. (Cambiar
	# una opción vuelve a poner el tamaño de la interfaz de las opciones: se pone otra vez el de la Deck.)
	root.size = Vector2i(1280, 800)
	root.content_scale_factor = 1.2
	await get_tree().process_frame
	options._fit_layout()
	check(options._grid.columns == 2 and not options._help.visible,
		"en la Steam Deck al 120 % Opciones va con una opción por fila y sin la línea de ayuda (columnas " + str(options._grid.columns)
		+ ", línea " + str(options._help.visible) + ", ancho " + str(options.get_viewport_rect().size.x) + ")")
	var quality_ob := options._first_control as OptionButton
	var more := options.find_child("GraphicsButton", true, false) as Button
	check(quality_ob.get_node_or_null(quality_ob.focus_neighbor_right) == more
		and more.get_node_or_null(more.focus_neighbor_left) == quality_ob,
		"con el mando, derecha desde la calidad va a \"Más…\" y de ahí izquierda vuelve")
	# Pulsando de verdad (revisión de G3 a G8, ronda 2): derecha, derecha (se queda: no hay nada a la derecha con una
	# opción por fila; antes saltaba a los botones de abajo) e izquierda.
	quality_ob.grab_focus()
	var path: Array[String] = []
	for action in ["ui_right", "ui_right", "ui_left"]:
		_press_ui(action)
		var owner := get_viewport().gui_get_focus_owner()
		path.append(String(owner.name) if owner else "nada")
	check(path == ["GraphicsButton", "GraphicsButton", String(quality_ob.name)],
		"en la Steam Deck, con las flechas: derecha desde la calidad va a \"Más…\", derecha ahí se queda e izquierda vuelve (%s)" % [path])
	root.content_scale_factor = 1.4
	await get_tree().process_frame
	options._fit_layout()
	check(not options._help.visible, "con el texto al 140 % en la Steam Deck Opciones no muestra la línea (no cabría)")
	root.size = Vector2i(1920, 1080)
	root.content_scale_factor = 1.0
	await get_tree().process_frame
	options._fit_layout()
	await get_tree().process_frame
	if vsync:
		vsync.focus_entered.emit()
	check(options._help.visible and options._help.text == "OPT_VSYNC_HINT",
		"a 1080p la línea de ayuda de Opciones dice qué hace la opción enfocada")
	# A 1080p con la vista ancha, derecha desde "Más…" va a "Modo de ventana" (la opción de al lado).
	more.grab_focus()
	_press_ui("ui_right")
	var owner_wide := get_viewport().gui_get_focus_owner()
	check(owner_wide == options._window_mode_box, "a 1080p, derecha desde \"Más…\" va a \"Modo de ventana\" (%s)" % [owner_wide.name if owner_wide else "nada"])
	# Ronda 3: izquierda y derecha nunca sacan el foco de la lista (antes, desde "Modo de ventana" o, con una opción
	# por fila, desde casi todas, iban a "Prueba de rendimiento" o "Accesibilidad"); desde "Modo de ventana", izquierda
	# vuelve a "Más…".
	options._window_mode_box.grab_focus()
	_press_ui("ui_left")
	var back_owner := get_viewport().gui_get_focus_owner()
	check(back_owner == more, "a 1080p, izquierda desde \"Modo de ventana\" vuelve a \"Más…\" (%s)" % [back_owner.name if back_owner else "nada"])
	var wide_out := _side_presses_leaving(options)
	check(wide_out.is_empty(), "a 1080p, izquierda y derecha en cada opción dejan el foco en la lista %s" % [wide_out])
	root.size = Vector2i(1280, 800)
	root.content_scale_factor = 1.2
	await get_tree().process_frame
	options._fit_layout()
	await get_tree().process_frame
	var narrow_out := _side_presses_leaving(options, true)
	check(options._grid.columns == 2 and narrow_out.is_empty(),
		"en la Steam Deck al 120 %%, izquierda y derecha en cada opción no mueven el foco (antes iban a los botones de abajo) %s" % [narrow_out])
	root.size = Vector2i(1920, 1080)
	root.content_scale_factor = 1.0
	await get_tree().process_frame
	options._fit_layout()
	# La vista ancha solo si cabe de verdad (revisión de G3 a G8, ronda 2): a 1080p con el texto al 110 y al 115 %,
	# el panel no se sale de la pantalla (al 115 % quedaban 1670 de ancho y la vista ancha mide unos 1700).
	var spill: Array[String] = []
	for ui_scale: float in [1.0, 1.1, 1.15, 1.2, 1.3, 1.4]:
		root.content_scale_factor = ui_scale
		await get_tree().process_frame
		options._fit_layout()
		await get_tree().process_frame
		var width := options.get_viewport_rect().size.x
		var panel_w := options._panel.get_combined_minimum_size().x
		if panel_w > width:
			spill.append("%d %%: panel %.0f en %.0f" % [roundi(ui_scale * 100.0), panel_w, width])
	check(spill.is_empty(), "a 1080p, con el texto del 100 al 140 %%, Opciones cabe a lo ancho (sin barra para desplazarse de lado) %s" % [spill])
	# Ronda 3: al cambiar el idioma con Opciones abierto se vuelve a medir (al 115 %, en inglés cabe a lo ancho y en
	# español no).
	root.content_scale_factor = 1.15
	TranslationServer.set_locale("en")
	await get_tree().process_frame
	options._fit_layout()
	await get_tree().process_frame
	var en_columns := options._grid.columns
	TranslationServer.set_locale("es")
	for i in 5:
		await get_tree().process_frame
	var es_width := options.get_viewport_rect().size.x
	var es_panel := options._panel.get_combined_minimum_size().x
	check(es_panel <= es_width, "al pasar de inglés a español con Opciones abierto (texto al 115 %%), Opciones sigue cabiendo a lo ancho (panel %.0f en %.0f; en inglés, %d columnas)" % [
		es_panel, es_width, en_columns])
	root.content_scale_factor = 1.0
	await get_tree().process_frame
	options._fit_layout()
	options.free()
	root.size = old_size
	root.content_scale_factor = old_scale
	Settings.set_value("quality", Settings.Quality.MEDIUM)


## Pulsa izquierda y derecha desde cada opción de la lista de Opciones (menos los deslizadores, que las usan para su
## valor) y devuelve las que sacan el foco de la lista. Con `stay`, además, las que lo mueven a otra opción.
func _side_presses_leaving(options: OptionsMenu, stay := false) -> Array[String]:
	var out: Array[String] = []
	for i in range(1, options._grid.get_child_count(), 2):
		var target := options._focus_target(options._grid.get_child(i) as Control)
		if target == null or target is Slider:
			continue
		for action in ["ui_left", "ui_right"]:
			target.grab_focus()
			_press_ui(action)
			var owner := get_viewport().gui_get_focus_owner()
			var inside := owner != null and options._grid.is_ancestor_of(owner)
			var moved: bool = owner != target and not (target.get_parent() == options._graphics_button.get_parent()
				and action == "ui_right")
			if not inside or (stay and moved):
				out.append("%s → %s (%s)" % [target.name, owner.name if owner else "nada", action])
	return out


## Pulsa y suelta una acción de la interfaz (como una flecha o la cruceta), por la ventana: mueve el foco de verdad.
func _press_ui(action: String) -> void:
	for pressed in [true, false]:
		var ev := InputEventAction.new()
		ev.action = action
		ev.pressed = pressed
		get_viewport().push_input(ev)


## La camisa de un tipo con el tono de `t` (0 = lo más oscura que sale, 1 = lo más clara).
func _shaded(c: Color, t: float) -> Color:
	var shade := lerpf(-NpcVisuals.SHADE_DARK, NpcVisuals.SHADE_LIGHT, t)
	return c.lightened(shade) if shade > 0.0 else c.darkened(-shade)


class MoodBodyG4 extends CharacterBody3D:
	var mood: StringName = &""

	func get_mood() -> StringName:
		return mood



# --- G5 ----------------------------------------------------------------------------

## Pescado con piel mojada, hielo picado bajo (no levanta el pescado) que se esconde sin hielo, tabla de
## siempre con el letrero al borde de enfrente, portacuchillos y pesa, y la vitrina con luz.
func _test_workstation() -> void:
	print("-- Gráficos G5: pescado, hielo, tabla y vitrina")
	var site := await _open_site("barrio")
	var fish := FishItem.create(GameState.get_species("mojarra"), 1.0, 100.0)
	site.add_child(fish)
	await get_tree().process_frame
	check(float(fish._body_material.get_shader_parameter("gloss")) > 0.3, "la piel del pescado brilla mojada")
	fish.queue_free()
	var chunks := IceChunks.build(Vector2(0.78, 0.86))
	var box := chunks.get_aabb()
	check(box.position.y >= -0.02 and box.end.y <= 0.02 and box.size.x > 0.6 and box.size.z > 0.6,
		"el hielo picado cubre la cama y sobresale menos de 2 cm (%.3f)" % box.end.y)
	var cart_chunks := site.cart.get_node_or_null("IceChunks") as Node3D
	site.cart.ice_level = 0.0
	site.cart._process(0.01)
	var hidden := cart_chunks != null and not cart_chunks.visible
	site.cart.add_ice(50.0)
	site.cart._process(0.01)
	check(hidden and cart_chunks.visible, "el hielo picado de la carretilla se ve mientras hay hielo")
	check(site.board.label.position == CuttingBoard.LABEL_POSITION and site.board.label.position.y < 0.3,
		"el letrero de la tabla va bajo, al borde de enfrente")
	var board_box := (site.board.get_node("Mesh") as MeshInstance3D).mesh.get_aabb()
	check(board_box.size.x <= 0.71 and board_box.size.z <= 0.81 and board_box.size.y <= 0.05,
		"la tabla nueva mide lo mismo que antes (los puntos de uso no cambian)")
	var shape := (site.board.get_node("Collision") as CollisionShape3D).shape as BoxShape3D
	check(shape != null and shape.size == Vector3(0.72, 0.12, 0.85), "el choque de la tabla no cambia")
	site.queue_free()
	await get_tree().process_frame
	var case_root := FurnitureVisual.build(GameState.get_furniture("display_large"))
	check(case_root.get_node_or_null("CaseLight") is OmniLight3D and case_root.get_node_or_null("IceChunks") != null
		and not (case_root.get_node("CaseLight") as OmniLight3D).shadow_enabled,
		"la vitrina tiene hielo picado y su luz (sin sombra)")
	case_root.free()
	# El letrero de la pescadería: el nombre en una sola línea, dentro del tablero y por encima de la franja
	# (revisión de G3 a G8: se partía en "PESCAD" / "ERÍA" y la franja tapaba la segunda línea).
	var sign_data := GameState.get_furniture("sign_shop")
	var fits := true
	for loc in ["es", "en"]:
		TranslationServer.set_locale(loc)
		var sign_root := FurnitureVisual.build(sign_data)
		var text := sign_root.get_node_or_null("SignText") as Label3D
		if text == null:
			fits = false
		else:
			# El ancho del texto con su letra (el Label3D fuera de la escena todavía no arma su malla).
			var font: Font = text.font if text.font else ThemeDB.fallback_font
			var width := font.get_string_size(text.tr(text.text), HORIZONTAL_ALIGNMENT_LEFT, -1, text.font_size).x * text.pixel_size
			var cap := float(text.font_size) * text.pixel_size * ArtText.BALOO_CAP
			var board_w := float(sign_data.cells.x) * 0.5
			fits = fits and text.autowrap_mode == TextServer.AUTOWRAP_OFF and not text.tr(text.text).contains("\n") \
				and width <= board_w * 0.95 and text.position.y - cap * 0.6 > sign_data.height * 0.71
		sign_root.free()
	TranslationServer.set_locale("es")
	check(fits, "el letrero de la pescadería dice su nombre en una línea, dentro del tablero y por encima de la franja")


## Globos de los clientes de la calle: el primero de la fila dice su pedido y su tipo; los demás solo el
## pedido; la paciencia es una barra de color debajo (antes eran tres líneas que se montaban).
func _test_short_bubbles() -> void:
	print("-- Gráficos G5: globos cortos con barra de paciencia")
	# Con los colores para daltonismo (Paso 8) la barra va de naranja (vacía) a azul (llena), no de rojo a verde.
	var cb_bar := PatienceBar.new()
	add_child(cb_bar)
	var was_cb := bool(Settings.get_value("colorblind"))
	Settings.set_value("colorblind", true)
	cb_bar.set_value(0.0)
	var empty_cb := cb_bar._fill.modulate
	cb_bar.set_value(1.0)
	var full_cb := cb_bar._fill.modulate
	var expected_full := UIStyle.good(PatienceBar.FULL)
	Settings.set_value("colorblind", false)
	cb_bar.set_value(0.0)
	var empty_normal := cb_bar._fill.modulate
	Settings.set_value("colorblind", was_cb)
	cb_bar.queue_free()
	check(full_cb.is_equal_approx(expected_full) and full_cb.b > full_cb.g
		and empty_cb.r > empty_cb.b and not empty_cb.is_equal_approx(empty_normal),
		"con colores para daltonismo la barra de paciencia va de naranja a azul (%s → %s; sin la opción, %s)" % [
			empty_cb, full_cb, empty_normal])
	var site := await _open_site("barrio")
	var spawner := site.spawner
	var first := spawner.spawn_passerby(true, "habitual")
	var second := spawner.spawn_passerby(true, "turista")
	await get_tree().process_frame
	for c: Customer in [first, second]:
		c.order = FishOrder.new("mojarra", FishOrder.Prep.WHOLE)
		c.state = Customer.State.WAITING
		c.max_patience = 100.0
		c.patience = 40.0
		spawner.queue.append(c)
	first._update_label()
	second._update_label()
	check(first._label.text.count("\n") == 1 and first._label.text.contains(first.get_order_text())
		and second._label.text.count("\n") == 0 and second._label.text.contains(second.get_order_text()),
		"el primero de la fila: pedido y tipo; los demás, solo el pedido")
	var bar := first.get_node_or_null("PatienceBar") as PatienceBar
	check(bar != null and bar.visible and is_equal_approx(bar.value, 0.4), "la paciencia es una barra (40 %)")
	check(not first._label.text.contains("%"), "sin el porcentaje de paciencia en el texto")
	site.queue_free()
	await get_tree().process_frame


# --- G6 ----------------------------------------------------------------------------

## La calle: sin la zona de pruebas, copas que se doblan, lonas de la plaza que se mecen, siluetas de noche con
## ventanas, y con lluvia el piso mojado y charcos (que se secan al salir).
func _test_art_pending_street() -> void:
	print("-- Gráficos G6: calle, plaza, noche y lluvia")
	var site := await _open_site("barrio")
	check(site.get_node_or_null("TestZone") == null, "ya no están los bloques de la zona de pruebas del barrio")
	check(float(ArtMaterials.foliage().get_shader_parameter("bend_height")) > 0.0, "las copas se doblan desde el tronco")
	var far := site.get_node_or_null("Backdrop/Far") as MeshInstance3D
	var colors: PackedColorArray = (far.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var windows := 0
	for c in colors:
		if c.a < 0.75:
			windows += 1
	check(windows > 0, "las siluetas de la ciudad tienen ventanas")
	var cycle := site.day_cycle
	cycle.fixed_hour = 20.0
	cycle.apply_weather()
	var mat := far.material_override as ShaderMaterial
	check(float(mat.get_shader_parameter("night")) == 1.0, "de noche se encienden las ventanas y bajan la bruma")
	cycle.fixed_hour = -1.0
	GameState.weather = GameState.Weather.RAIN
	cycle.apply_weather()
	var wet := ArtMaterials.is_wet() and ArtMaterials.vertex(ArtMaterials.Kind.MATTE).roughness < ArtMaterials.base(ArtMaterials.Kind.MATTE).roughness
	for i in 6:
		await get_tree().physics_frame
	await get_tree().process_frame
	check(wet, "con lluvia lo de afuera brilla mojado")
	check(cycle.get_node_or_null("Puddles") != null, "con lluvia salen charcos")
	GameState.weather = GameState.Weather.SUNNY
	cycle.apply_weather()
	site.queue_free()
	await get_tree().process_frame
	check(not ArtMaterials.is_wet(), "al salir de la zona (o si escampa) nada queda mojado")
	var plaza := await _open_site("plaza")
	var awnings := plaza.find_children("Awnings_*", "MeshInstance3D", true, false)
	check(not awnings.is_empty() and (awnings[0] as MeshInstance3D).mesh.surface_get_material(0) is ShaderMaterial,
		"las lonas de los puestos de la plaza se mecen con el viento")
	check(plaza.get_node_or_null("PlazaKit/Outside") != null, "por los arcos de la plaza se ve una calle con casas")
	plaza.queue_free()
	await get_tree().process_frame


## La gente: el pescado del regateo en la mano (sigue al brazo) y la mano izquierda del aseador en el trapero.
func _test_art_pending_people() -> void:
	print("-- Gráficos G6: pescado en la mano y trapero con las dos manos")
	var site := await _open_site("barrio")
	var c := site.spawner.spawn_passerby(true, "habitual")
	await get_tree().process_frame
	var fish := FishItem.create(GameState.get_species("mojarra"), 1.0, 100.0)
	site.add_child(fish)
	await get_tree().process_frame
	NpcVisuals.hold_item(c, fish)
	check(fish.get_parent() != null and fish.get_parent().name == "Hold" and fish.get_parent().get_parent() is BoneAttachment3D,
		"el pescado del regateo va en la mano (no flotando)")
	site.queue_free()
	await get_tree().process_frame
	var cleaner := MoodBodyG4.new()
	add_child(cleaner)
	NpcVisuals.build(cleaner, Color.WHITE, CustomerType.Hat.NONE, Color.BLACK, null, "aseador")
	cleaner.mood = &"work_mop"
	var anim := cleaner.get_node("Animator") as NpcAnimator
	for k in 6:
		anim._process(0.05)
		await get_tree().process_frame
	var skel := cleaner.get_node("Model/Skeleton") as Skeleton3D
	var fore := skel.find_bone("ForearmL")
	var hand_rest := NpcAnimator.HAND_L - Vector3(-0.235, 1.11, 0.0)
	var left := skel.global_transform * (skel.get_bone_global_pose(fore) * hand_rest)
	var stick := anim._mop_stick
	var a := stick.global_position
	var b := stick.global_transform * Vector3(0, -1.0, 0)
	var on := Geometry3D.get_closest_point_to_segment(left, a, b)
	check(left.distance_to(on) < 0.08, "la mano izquierda va en el palo del trapero (a %.0f cm)" % (left.distance_to(on) * 100.0))
	cleaner.queue_free()
	await get_tree().process_frame


## El local: tubo y tablero con forma (y arreglados quedan nuevos), el domiciliario sin moto adentro y la barra del
## modo construir que no va de lado a lado.
func _test_art_pending_shop() -> void:
	print("-- Gráficos G6: local abandonado, domiciliario y modo construir")
	GameState.game_active = false
	GameState.new_game()
	var local: RenovationSite = load("res://world/renovation/local_esperanza.tscn").instantiate()
	local.autosave = false
	add_child(local)
	for i in 3:
		await get_tree().process_frame
	var pipe: RenoObject = null
	for o in local.objects:
		if o.task == "pipe":
			pipe = o
	var damaged: Mesh = pipe._mesh.mesh if pipe else null
	check(pipe != null and damaged is ArrayMesh, "el tubo dañado tiene forma (ya no es una caja)")
	if pipe:
		pipe.apply_done()
		check(pipe._mesh.mesh != damaged and pipe._mesh.mesh is ArrayMesh, "arreglado, el tubo queda nuevo (con su forma)")
	local.queue_free()
	await get_tree().process_frame
	var desk := DeliveryDesk.create()
	add_child(desk)
	check(desk.find_child("CourierMoto", true, false) == null,
		"el domiciliario espera sin moto dentro del local (quedaba en la puerta y se atravesaba)")
	desk.queue_free()
	var ui := BuildModeUI.new()
	add_child(ui)
	ui.visible = true
	await get_tree().process_frame
	var panels := ui.find_children("*", "PanelContainer", true, false)
	var full := panels.any(func(p: PanelContainer) -> bool: return p.size.x >= get_viewport().get_visible_rect().size.x - 1.0)
	check(not panels.is_empty() and not full, "las barras del modo construir no van de lado a lado")
	ui.queue_free()
	await get_tree().process_frame


## Revisión de G3 a G8 (ronda 2): en el modo construir, a 1080p y en la Steam Deck, con el texto al 100, 120 y 140 %
## y en los dos idiomas, la lista de la derecha no se monta sobre la tarjeta de arriba ni sobre el catálogo (con un
## mueble elegido, que agranda el catálogo) y nada queda fuera de la pantalla.
func _test_build_layout() -> void:
	print("-- Gráficos G8: el modo construir con el texto grande")
	GameState.game_active = false
	GameState.new_game()
	GameState.money = 3000.0
	GameState.reputation = 4.5
	var p := GameState.get_property("local_plaza")
	p["owned"] = true
	p["completed"] = true
	GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + "local_plaza")
	var local_site: RenovationSite = load(GameState.get_local("local_plaza").scene_path).instantiate()
	local_site.change_scene_on_zone_change = false
	local_site.autosave = false
	add_child(local_site)
	for i in 3:
		await get_tree().process_frame
	var ui: BuildModeUI = local_site.build_mode.ui
	local_site.build_mode.enter()
	var items := ui.items_in_category()
	if not items.is_empty():
		ui._on_card(items[0])
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	var bad: Array[String] = []
	var cases := 0
	for loc in ["es", "en"]:
		TranslationServer.set_locale(loc)
		for res: Vector2i in [Vector2i(1920, 1080), Vector2i(1280, 800)]:
			for scale: float in [1.0, 1.2, 1.4]:
				root.size = res
				root.content_scale_factor = scale
				ui.refresh()
				if not items.is_empty():
					ui._show_info(items[0])
				for i in 4:
					await get_tree().process_frame
				var view := (ui._side.get_parent() as Control).size
				var screen := Rect2(Vector2.ZERO, view).grow(0.5)
				var top := ui._top_panel.get_rect()
				var side := ui._side.get_rect()
				var bottom := ui._bottom.get_rect()
				cases += 1
				if side.intersects(top) or side.intersects(bottom) or not screen.encloses(side) or not screen.encloses(top) \
						or not screen.encloses(bottom) or ui._checklist.text == "":
					bad.append("%s %dx%d al %d %%: lista %s, arriba %s, catálogo %s" % [loc, res.x, res.y, int(scale * 100.0),
						side, top, bottom])
	TranslationServer.set_locale("es")
	root.size = old_size
	root.content_scale_factor = old_scale
	check(cases == 12 and bad.is_empty(), "en el modo construir (1080p y Steam Deck, al 100, 120 y 140 %%, en español e inglés) la lista de la derecha no se monta sobre la tarjeta de arriba ni sobre el catálogo %s" % [bad])
	local_site.build_mode.exit()
	local_site.queue_free()
	await get_tree().process_frame
