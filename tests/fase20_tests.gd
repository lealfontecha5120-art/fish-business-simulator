extends Node
## Pruebas de la Fase 20 (la tienda, el tráiler y la demo del Next Fest): el fin de la demo (P-15), la Prueba de
## rendimiento en la demo (P-51) y lo que se agregue en los pasos siguientes.

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	print("== Pruebas de la Fase 20 ==")
	_test_demo_end_text()
	_test_benchmark_in_demo()
	_test_measure_my_pc()


## P-15: el fin de la demo nombra todos los logros (no 16 de 26), el segundo acto y al "counter assistant" en inglés.
func _test_demo_end_text() -> void:
	print("-- Fase 20: el fin de la demo")
	var count := str(GameState.achievements.size())
	for lang in ["es", "en"]:
		TranslationServer.set_locale(lang)
		var text := tr("DEMO_END_FULL")
		check(text.contains(count) and not text.contains("16 "), "en %s dice que son %s logros" % [lang, count])
		check(text.contains("Noruega") or text.contains("Norway"), "en %s nombra el segundo acto en Noruega" % lang)
	TranslationServer.set_locale("en")
	check(tr("DEMO_END_FULL").contains("counter assistant") and not tr("DEMO_END_FULL").contains("helper"),
		"en inglés dice \"counter assistant\", como en el juego")
	TranslationServer.set_locale("es")


## P-51: en la demo la Prueba de rendimiento no recorre la finca; en el juego completo, sí.
func _test_benchmark_in_demo() -> void:
	print("-- Fase 20: la Prueba de rendimiento en la demo")
	var places := func() -> Array: return PerformanceTest.tours().map(func(t: Array) -> String: return t[1])
	GameState.demo_override = false
	check(places.call().has("finca"), "en el juego completo recorre la finca (%d recorridos)" % PerformanceTest.tours().size())
	GameState.demo_override = true
	check(not places.call().has("finca") and places.call().has("barrio"), "en la demo no recorre la finca")
	GameState.demo_override = false


## P-31: `tools/medir_mi_pc.bat` abre el juego exportado con la prueba y `--salir-al-terminar`, y copia el informe de la
## carpeta donde el juego lo guarda. Que los nombres coincidan con la exportación y con la carpeta de Godot.
func _test_measure_my_pc() -> void:
	print("-- Fase 20: medir mi PC")
	var bat := FileAccess.get_file_as_string("res://tools/medir_mi_pc.bat")
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	check(bat.contains("\r\n") and bat.contains("--prueba-rendimiento --salir-al-terminar"),
		"el .bat tiene saltos de línea de Windows y abre la prueba que se cierra sola")
	check(presets.contains("builds/windows/FishBusinessSimulator.exe") and bat.contains("FishBusinessSimulator.exe"),
		"el .bat busca el .exe con el nombre de la exportación")
	var app_name := str(ProjectSettings.get_setting("application/config/name"))
	check(bat.contains("app_userdata\\%s\\rendimiento" % app_name) and PerformanceTest.REPORT_DIR == "user://rendimiento",
		"el .bat copia el informe de la carpeta donde el juego lo guarda")
	check(not PerformanceTest.quit_when_done(), "sin la opción, la prueba no cierra el juego")
