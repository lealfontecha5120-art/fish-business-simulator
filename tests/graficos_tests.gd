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


# --- G1 ----------------------------------------------------------------------------

## Límite de FPS (30, 40, 60, 120, sin límite); en pausa y en los menús, 30 como mucho; minimizado, casi nada.
func _test_fps_limits() -> void:
	print("-- Gráficos G1: límite de FPS, pausa, menús y ventana minimizada")
	check(Settings.FPS_LIMITS == ([30, 40, 60, 120, 0] as Array[int]), "el límite de FPS tiene 30, 40, 60, 120 y sin límite")
	check(Settings.effective_max_fps(0, false, false) == 0 and Settings.effective_max_fps(60, false, false) == 60,
		"jugando, manda la opción")
	check(Settings.effective_max_fps(0, true, false) == 30 and Settings.effective_max_fps(120, true, false) == 30
		and Settings.effective_max_fps(30, true, false) == 30, "en pausa y en los menús, 30 como mucho")
	check(Settings.effective_max_fps(0, false, true) == Settings.MINIMIZED_FPS and Settings.MINIMIZED_FPS <= 5,
		"con la ventana minimizada casi no dibuja (%d FPS)" % Settings.MINIMIZED_FPS)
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


## La prueba corre los cinco lugares (aquí, en un instante cada uno), guarda el informe y no toca la partida.
func _test_performance_run() -> void:
	print("-- Gráficos G1: la prueba de rendimiento recorre los cinco lugares")
	var test: PerformanceTest = load(PerformanceTest.SCENE_PATH).instantiate()
	test.tour_seconds = 0.2
	var got := [""]
	test.finished.connect(func(r: String) -> void: got[0] = r)
	add_child(test)
	for i in 600:
		await get_tree().process_frame
		if got[0] != "":
			break
	check(got[0] != "" and test.results.size() == 5, "recorre el barrio, la plaza llena, Girón, Noruega con lluvia y la pescadería (%d)" % test.results.size())
	check(test.report_path != "" and FileAccess.file_exists(test.report_path)
		and FileAccess.get_file_as_string(test.report_path).contains(tr("PERF_PLACE_SHOP")), "guarda el informe en un archivo")
	await get_tree().process_frame
	var panel := test._report_panel as PerformanceReportPanel
	check(panel != null and panel.copy_button != null, "muestra el resultado con el botón Copiar resultado")
	if panel:
		panel.copy_report()
		check(panel.copy_button.text == "PERF_COPIED", "al copiar, el botón lo dice")
	check(not GameState.quick_test and Settings.fps_cap_override == -1, "al terminar deja todo como estaba (sin tope forzado)")
	if test.report_path != "":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test.report_path))
	test.queue_free()
	await get_tree().process_frame
	GameState.new_game()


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
