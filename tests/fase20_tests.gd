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
	_test_store_media()
	_test_stall_sign_one_line()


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


## P-17 y P-18: el tráiler tiene la mitad de las tomas jugando y el segundo acto; el paquete trae las imágenes con los
## nombres de la guía de Steamworks, las 10 capturas por idioma, los dos tráileres (menos de 30 MB) y los 10 clips con
## su versión vertical (3 MB o menos).
func _test_store_media() -> void:
	print("-- Fase 20: el tráiler, las capturas y las cápsulas")
	var takes: Dictionary = load("res://tools/marketing/trailer_tomas.gd").TAKES
	var montage := FileAccess.get_file_as_string("res://tools/marketing/montar_trailer.py")
	var shots: Array[String] = []
	for line in montage.split("\n"):
		var m := RegEx.create_from_string("^\\s+\\(\"(\\w+)\", [0-9.]+, [0-9.]+, \\[").search(line)
		if m:
			shots.append(m.get_string(1))
	var playing := shots.filter(func(t: String) -> bool: return takes.has(t) and str(takes[t].kind) != "cine")
	check(shots.size() >= 12 and playing.size() * 2 >= shots.size() - 1,
		"el tráiler tiene %d tomas y %d son jugando, con la interfaz" % [shots.size(), playing.size()])
	var finca := shots.filter(func(t: String) -> bool: return takes.has(t) and str(takes[t].place).begins_with("finca"))
	check(finca.size() >= 4, "el segundo acto tiene %d tomas (la banda, las líneas, la exportadora, el muelle...)" % finca.size())
	check(montage.contains("Próximamente en Steam") and montage.contains("Coming soon to Steam") and not montage.contains("Early Access"),
		"la tarjeta final dice \"Próximamente en Steam\" (1.0, D-341)")
	var guide := FileAccess.get_file_as_string("res://marketing/paquete_steam/GUIA_PASO_A_PASO.md")
	var images := RegEx.create_from_string("`imagenes/([a-z_0-9]+\\.(?:png|jpg))`").search_all(guide).map(
		func(m: RegExMatch) -> String: return m.get_string(1))
	var missing := images.filter(func(f: String) -> bool: return not FileAccess.file_exists("res://marketing/paquete_steam/imagenes/" + f))
	check(images.size() >= 9 and missing.is_empty(), "las %d imágenes de la guía están en el paquete (faltan: %s)" % [images.size(), missing])
	for f in ["anuncio_portada_800x450.png", "anuncio_cabecera_1920x622.png"]:
		check(FileAccess.file_exists("res://marketing/paquete_steam/imagenes/" + f), "está la imagen del anuncio " + f)
	for lang in ["es", "en"]:
		var dir: String = "res://marketing/paquete_steam/capturas/" + lang
		var files := Array(DirAccess.get_files_at(dir)).filter(func(f: String) -> bool: return f.ends_with(".png") or f.ends_with(".jpg"))
		check(files.size() == 10, "hay 10 capturas en %s (%d)" % [lang, files.size()])
		var trailer: String = "res://marketing/paquete_steam/trailer/trailer_%s.mp4" % lang
		var size := FileAccess.open(trailer, FileAccess.READ).get_length() if FileAccess.file_exists(trailer) else 0
		check(size > 1000000 and size <= 30 * 1000 * 1000, "el tráiler en %s pesa menos de 30 MB (%.1f MB)" % [lang, size / 1.0e6])
	var redes := FileAccess.get_file_as_string("res://marketing/paquete_steam/borradores/redes.md")
	var clips := RegEx.create_from_string("`(\\d\\d_[a-z_]+)`").search_all(redes).map(func(m: RegExMatch) -> String: return m.get_string(1))
	var bad: Array[String] = []
	for c: String in clips:
		for suffix in [".mp4", "_vertical.mp4"]:
			var path: String = "res://marketing/paquete_steam/borradores/clips/" + c + suffix
			if not FileAccess.file_exists(path) or FileAccess.open(path, FileAccess.READ).get_length() > 3 * 1000 * 1000:
				bad.append(c + suffix)
	check(clips.size() == 10 and bad.is_empty(), "los 10 clips de redes.md están, con su vertical, de 3 MB o menos (mal: %s)" % [bad])
	# Ronda 1 del jurado: los GIF de "Acerca de este juego" (los nombra la guía), de 616 px y menos de 3 MB. Desde la
	# Fase 23, uno por idioma (el reseñador, M4): gifs/<idioma>/<nombre>_<idioma>.gif, y cada bloque de la descripción
	# de la tienda usa los de su idioma.
	var store := FileAccess.get_file_as_string("res://docs/TIENDA_STEAM.md")
	var about_es := store.get_slice("[h2]De la carretilla", 1).get_slice("```", 0)
	var about_en := store.get_slice("[h2]From Street Cart", 1).get_slice("```", 0)
	check(Array(DirAccess.get_files_at("res://marketing/paquete_steam/gifs")).filter(
		func(f: String) -> bool: return f.ends_with(".gif")).is_empty(), "no quedan GIF de un solo idioma en gifs/")
	var per_lang: Array[int] = []
	for lang in ["es", "en"]:
		var dir: String = "res://marketing/paquete_steam/gifs/" + lang
		var gifs := Array(DirAccess.get_files_at(dir)).filter(func(f: String) -> bool: return f.ends_with(".gif"))
		var bad_gifs := gifs.filter(func(f: String) -> bool:
			return (not f.ends_with("_%s.gif" % lang) or not guide.contains(f)
				or FileAccess.open(dir.path_join(f), FileAccess.READ).get_length() > 3 * 1000 * 1000))
		var text := about_es if lang == "es" else about_en
		var other := about_en if lang == "es" else about_es
		var used := RegEx.create_from_string("extras/([a-z_]+\\.gif)").search_all(text).map(
			func(m: RegExMatch) -> String: return m.get_string(1))
		check(gifs.size() >= 3 and bad_gifs.is_empty(),
			"hay %d GIF en %s, de 3 MB o menos y nombrados en la guía (mal: %s)" % [gifs.size(), lang, bad_gifs])
		check(not used.is_empty() and used.all(func(f: String) -> bool: return gifs.has(f))
			and gifs.all(func(f: String) -> bool: return text.contains(f) and not other.contains(f)),
			"la descripción en %s usa sus %d GIF y solo los suyos" % [lang, used.size()])
		per_lang.append(gifs.size())
	check(per_lang[0] == per_lang[1], "los dos idiomas tienen los mismos GIF (%s)" % [per_lang])
	var kit := FileAccess.get_file_as_string("res://marketing/paquete_steam/kit_prensa/index.html")
	check(not kit.contains("June 14") and not kit.contains("href=\"../capturas/es/\""),
		"el kit de prensa no da las fechas del Next Fest como hechas ni enlaza una carpeta")
	check(kit.contains("[Developer name]") and kit.contains("[email]") and not kit.contains("http://") and not kit.contains("<script"),
		"el kit de prensa no tiene nombres ni correos reales ni nada de afuera")


## Fase 28 (P-83): el letrero del puesto de la plaza cabe en una línea en los dos idiomas. Con 2,8 m de ancho,
## "PESCADERÍA" se partía en "PESCADERÍ" y "A" (se veía en la captura 05 y en la toma de la plaza del tráiler).
func _test_stall_sign_one_line() -> void:
	print("-- Fase 28: el letrero del puesto de la plaza en una sola línea")
	var cart := (load("res://world/fish_cart.tscn") as PackedScene).instantiate()
	ArtText.apply_tree(cart)
	var sign := cart.get_node("VehicleStall/StallSign") as Label3D
	for locale in ["es", "en"]:
		var text := TranslationServer.get_translation_object(locale).get_message("STALL_SIGN")
		var width := sign.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sign.font_size).x
		check(text != "" and width <= sign.width, "\"%s\" (%s) cabe en el letrero del puesto: %d de %d px" % [text, locale, width, sign.width])
	check(sign.width * sign.pixel_size <= 3.05, "el letrero del puesto no pasa de 3 m de ancho (%.2f m)" % (sign.width * sign.pixel_size))
	cart.free()
