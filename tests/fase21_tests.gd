extends Node
## Pruebas de la Fase 21 (aspecto 6, el sonido, y aspecto 7, la interfaz, el mando y la Steam Deck).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	print("== Pruebas de la Fase 21 ==")
	_test_music_levels()
	_test_season_music()
	_test_single_piece_crossfades()
	_test_money_format()
	_test_symbol_fallback()
	_test_sound_variety()


## P-32: cada pieza tiene su ganancia para sonar a −20 LUFS (la medición está en tools/audio/medir_audio.py).
func _test_music_levels() -> void:
	print("-- Fase 21: la música suena pareja")
	for track: String in Audio.MUSIC:
		check(ResourceLoader.exists(Audio.MUSIC[track]), "existe la pieza %s" % track)
		check(Audio.MUSIC_GAIN_DB.has(track), "la pieza %s tiene su ganancia medida" % track)
	check(is_equal_approx(Audio.music_db("resumen"), Audio.MUSIC_DB + 3.1),
		"el resumen (la más baja, −23,1 LUFS) sube 3,1 dB")
	check(Audio.music_db("nordic") < Audio.MUSIC_DB, "la nórdica (la más fuerte, −18,1 LUFS) baja")


## P-33: en la Feria y en Semana Santa se turnan dos piezas de la temporada (antes, una sola todo el día).
func _test_season_music() -> void:
	print("-- Fase 21: dos piezas por temporada")
	var day := GameState.day
	var zone := GameState.zone_id
	GameState.zone_id = "barrio"
	for pair: Array in [["feria_bucaramanga", ["feria", "feria_b"]], ["semana_santa", ["semana_santa", "semana_santa_b"]]]:
		var season: SeasonData = null
		for s: SeasonData in GameState.seasons:
			if s.id == pair[0]:
				season = s
		var found := -1
		for d in range(1, 400):
			if season and season.is_active_on(d) and GameState.active_season(d, "colombia") == season:
				found = d
				break
		GameState.day = found
		check(found > 0 and Audio.music_list_for_today() == pair[1],
			"en %s se turnan %s (día %d)" % [pair[0], pair[1], found])
	GameState.day = day
	GameState.zone_id = zone


## P-32: una pieza sola (el resumen) no da la vuelta en seco: se cruza consigo misma, como las que se turnan.
func _test_single_piece_crossfades() -> void:
	print("-- Fase 21: la música no da la vuelta en seco")
	Audio.play_music_list(["resumen"])
	var stream := load(Audio.MUSIC["resumen"]) as AudioStreamOggVorbis
	check(stream != null and not stream.loop, "la pieza del resumen no se repite sola (la repite el fundido cruzado)")
	Audio.next_piece()
	check(Audio.current_music == "resumen" and Audio.music_list == ["resumen"],
		"al terminar, el resumen vuelve a empezar con el fundido cruzado")
	Audio.play_music_list(Audio.music_list_for_today())
	for track: String in Audio.MUSIC:
		var s := load(Audio.MUSIC[track]) as AudioStreamOggVorbis
		Audio.play_music_list([track])
		check(s != null and not s.loop, "%s no da la vuelta en seco" % track)


## P-20: la plata con separador de miles según el idioma y sin centavos desde los miles.
func _test_money_format() -> void:
	print("-- Fase 21: la plata se lee")
	var locale := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	check(GameState.format_money(29993180.0) == "$29.993.180", "en español, $29.993.180 (antes $29993180.00)")
	check(GameState.format_money(1240.5) == "$1.241", "en español, desde los miles sin centavos ($1.241)")
	check(GameState.format_money(345.0) == "$345,00" and GameState.format_money(0.78) == "$0,78", "en español, $345,00 y $0,78")
	check(GameState.format_money(-2459.0) == "−$2.459", "en español, lo que se debe: −$2.459")
	TranslationServer.set_locale("en")
	check(GameState.format_money(29993180.0) == "$29,993,180", "en inglés, $29,993,180")
	check(GameState.format_money(345.5) == "$345.50" and GameState.format_money(999.99) == "$999.99", "en inglés, $345.50 y $999.99")
	check(GameState.format_money(999.996) == "$1,000", "en inglés, lo que redondea a mil ya va sin centavos")
	TranslationServer.set_locale(locale)


## P-22: las letras del juego muestran los signos que usan los textos (flechas, ✓ de la máquina para daltonismo...).
## Nunito y Baloo 2 no los traen; van de reserva Baloo 2 (flechas) y Noto Sans Symbols 2 recortada.
func _test_symbol_fallback() -> void:
	print("-- Fase 21: los signos se ven con las letras del juego")
	var used := {}
	var csv := FileAccess.get_file_as_string("res://translations/textos.csv")
	for i in csv.length():
		var c := csv.unicode_at(i)
		if c > 0x2000 and c < 0x2800:
			used[c] = true
	for path in [UIStyle.FONT_TEXT_PATH, UIStyle.FONT_TITLE_PATH, "res://assets/fonts/nunito_texto.tres"]:
		var font: Font = load(path)
		var missing: Array[String] = []
		for c: int in used:
			if not font.has_char(c):
				missing.append(String.chr(c))
		check(missing.is_empty(), "%s muestra todos los signos de los textos %s" % [path.get_file(), missing])
	check(FileAccess.file_exists("res://assets/fonts/OFL_NotoSansSymbols2.txt"), "la licencia OFL de Noto Sans Symbols 2 va con el juego")


## Aspecto 6: ningún efecto idéntico más de 6 veces por minuto. Los que más suenan tienen más tomas, y las tomas se
## turnan: suenan todas antes de que se repita una.
func _test_sound_variety() -> void:
	print("-- Fase 21: los efectos no suenan siempre iguales")
	check(Audio.variants_of("done").size() == 4, "el \"listo\" tiene 4 tomas (%d)" % Audio.variants_of("done").size())
	check(Audio.variants_of("scale").size() == 5 and Audio.variants_of("gut").size() == 5,
		"escamar y eviscerar tienen 5 tomas cada uno")
	for sound in ["done", "scale", "gut", "chop"]:
		var n := Audio.variants_of(sound).size()
		Audio._bags.erase(sound)
		var heard := {}
		var last := ""
		var repeated := false
		for i in n * 6:
			if i % n == 0:
				if i > 0 and heard.size() != n:
					break
				heard.clear()
			var p := Audio._pick_variant(sound)
			heard[p] = true
			repeated = repeated or p == last
			last = p
		check(heard.size() == n and not repeated, "%s: en cada vuelta suenan sus %d tomas y nunca la misma dos veces seguidas" % [sound, n])
