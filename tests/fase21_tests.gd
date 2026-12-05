extends Node
## Pruebas de la Fase 21 (aspecto 6, el sonido, y aspecto 7, la interfaz, el mando y la Steam Deck).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _run()


func _run() -> void:
	print("== Pruebas de la Fase 21 ==")
	_test_music_levels()
	_test_season_music()
	_test_single_piece_crossfades()
	_test_money_format()
	_test_symbol_fallback()
	_test_sound_variety()
	_test_world_text_minimum()
	_test_recent_notices()
	_test_contrast()
	await _test_options_layers()
	_test_chosen_not_focus()
	_test_money_in_property_cards()
	await _test_pause_tools()
	await _test_labels_hide_behind_menus()
	_test_deck_touchpad()
	_test_howto_section()
	_test_help_collapses()
	_test_plant_summary_top()
	_test_ending_stats()
	_test_cold_clothes()
	_test_declutter_rules()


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
	for size in [ArtText.Size.SIGN, ArtText.Size.BUBBLE]:
		var f3d := ArtText.font(size)
		check(f3d.has_char("✓".unicode_at(0)) and f3d.has_char("→".unicode_at(0)), "el texto 3D (%s) también muestra ✓ y →" % ArtText.SIZE_NAMES[size])
	check(FileAccess.file_exists("res://assets/fonts/OFL_NotoSansSymbols2.txt"), "la licencia OFL de Noto Sans Symbols 2 va con el juego")


## Aspecto 6: ningún efecto idéntico más de 6 veces por minuto. Los que más suenan tienen más tomas, y las tomas se
## turnan: suenan todas antes de que se repita una.
func _test_sound_variety() -> void:
	print("-- Fase 21: los efectos no suenan siempre iguales")
	check(Audio.variants_of("done").size() == 4, "el \"listo\" tiene 4 tomas (%d)" % Audio.variants_of("done").size())
	check(Audio.variants_of("scale").size() == 5 and Audio.variants_of("gut").size() == 5,
		"escamar y eviscerar tienen 5 tomas cada uno")
	for sound in ["done", "scale", "gut", "chop", "machine"]:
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
	# El tono se turna en cinco escalones (de −6 % a +6 %): en cada vuelta de cinco suenan los cinco.
	var pitches := {}
	var on_sound := func(_path: String, pitch: float) -> void: pitches[roundi(pitch * 100.0)] = int(pitches.get(roundi(pitch * 100.0), 0)) + 1
	Audio.sound_played.connect(on_sound)
	var was_silent := Audio.silent
	Audio.silent = true
	Audio._step_bags.erase("scale")
	for i in 15:
		Audio._last_time.erase("scale")
		Audio.play("scale", -6.0)
	Audio.sound_played.disconnect(on_sound)
	Audio.silent = was_silent
	check(pitches.size() == 5 and pitches.values().all(func(n: int) -> bool: return n == 3) and pitches.has(94) and pitches.has(106),
		"un efecto con su variación de tono suena en cinco escalones, cada uno 3 de 15 veces (%s)" % str(pitches))
	check(Audio.variants_of("machine").size() == 7, "el acierto en la máquina de la finca tiene su sonido, con 7 tomas (%d)" % Audio.variants_of("machine").size())
	check(PlantSite.STATION_FEEL["ST_GUTTING"].size() == 3, "eviscerar a mano en la finca se turna con otro sonido")
	check(Audio.variants_of("step").size() == 3 and Audio.TUNED.has("step"),
		"el tono de cada paso tiene 3 tomas con la misma nota, que se turnan aunque se pida un tono")


## P-04: el texto del mundo crece con "Tamaño del texto" y tiene un mínimo en pantalla (9 px), con un tope.
func _test_world_text_minimum() -> void:
	print("-- Fase 21: el texto del mundo se lee")
	var label := Label3D.new()
	label.text = "Mojarra roja · limpio"
	add_child(label)
	ArtText.apply(label, ArtText.Size.BUBBLE)
	check(label.is_in_group(WorldText.GROUP) and is_equal_approx(float(label.get_meta(WorldText.META_BASE)), label.pixel_size),
		"un globo guarda su tamaño de siempre y entra al grupo del mínimo")
	var sign := Label3D.new()
	add_child(sign)
	ArtText.apply(sign, ArtText.Size.SIGN)
	check(not sign.is_in_group(WorldText.GROUP), "los letreros de los negocios no cambian")
	# Una cámara que mira hacia -Z desde el origen; 800 px de alto y 75° de campo.
	var focal := 800.0 / (2.0 * tan(deg_to_rad(75.0) * 0.5))
	var at := func(depth: float) -> Transform3D:
		label.global_position = Vector3(0, 0, -depth)
		return Transform3D.IDENTITY
	var near_grow := WorldText.grow(label, at.call(1.0), focal, 1.0)
	var far_grow := WorldText.grow(label, at.call(6.0), focal, 1.0)
	var far_px := ArtText.CAP_HEIGHT[ArtText.Size.BUBBLE] * focal / 6.0
	check(is_equal_approx(near_grow, 1.0), "de cerca (1 m, %.0f px) el globo queda igual" % (ArtText.CAP_HEIGHT[ArtText.Size.BUBBLE] * focal))
	check(far_grow > 1.0 and (far_px * far_grow >= WorldText.MIN_PX - 0.01 or is_equal_approx(far_grow, WorldText.MAX_GROW["bubble"])),
		"a 6 m (%.1f px) crece ×%.2f, hasta 9 px o hasta su tope" % [far_px, far_grow])
	var mid_px := ArtText.CAP_HEIGHT[ArtText.Size.BUBBLE] * focal / 4.5
	check(mid_px * WorldText.grow(label, at.call(4.5), focal, 1.0) >= WorldText.MIN_PX - 0.01,
		"a 4,5 m (la fila desde la carretilla, %.1f px) llega a 9 px" % mid_px)
	check(WorldText.grow(label, at.call(1.0), focal, 1.2) >= 1.2, "con el texto al 120 %, de cerca también crece ×1,2")
	check(WorldText.grow(label, at.call(30.0), focal, 1.0) <= WorldText.MAX_GROW["bubble"] + 0.001, "lejísimos no pasa del tope (×1,4)")
	label.queue_free()
	sign.queue_free()


## P-73: los avisos importantes (y las explicaciones, que salen una vez) se releen en "Misiones y logros".
func _test_recent_notices() -> void:
	print("-- Fase 21: los avisos se pueden releer")
	var before := GameState.recent_notices.duplicate()
	GameState.recent_notices.clear()
	for i in 12:
		GameState.notify_important.emit("Aviso %d" % i)
	check(GameState.recent_notices.size() == GameState.RECENT_NOTICES and GameState.recent_notices[0][2] == "Aviso 11",
		"se guardan los 10 últimos, el más nuevo primero")
	var page := GoalsPage.new()
	add_child(page)
	page.refresh()
	var texts := page.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	check(texts.has(tr("GOALS_NOTICES") % 10) and texts.has("Aviso 11") and not texts.has("Aviso 1"),
		"la página de misiones y logros los muestra arriba")
	page.queue_free()
	GameState.recent_notices = before


## P-43 y P-76: el texto de un botón apagado se lee (4,5 a 1) y el riel de los deslizadores se ve (3 a 1).
func _test_contrast() -> void:
	print("-- Fase 21: contraste de botones apagados y deslizadores")
	var theme := UIStyle.get_theme()
	var bg := (theme.get_stylebox("disabled", "Button") as StyleBoxFlat).bg_color
	var fg := theme.get_color("font_disabled_color", "Button")
	check(UIStyle.contrast(fg, bg) >= 4.5, "texto de un botón apagado: %.1f a 1" % UIStyle.contrast(fg, bg))
	check(UIStyle.contrast(fg, UIStyle.COLOR_TEXT) > 1.5, "y se distingue de uno encendido")
	var rail := (theme.get_stylebox("slider", "HSlider") as StyleBoxFlat).bg_color
	var panel := UIStyle.COLOR_PANEL
	check(UIStyle.contrast(rail, panel) >= 3.0, "riel del deslizador contra el panel: %.1f a 1" % UIStyle.contrast(rail, panel))


## P-54: con Accesibilidad (o Teclas, o Gráficos) abierta, la ventana de Opciones de atrás no se ve.
func _test_options_layers() -> void:
	print("-- Fase 21: una ventana encima de Opciones")
	var menu := OptionsMenu.new()
	add_child(menu)
	await get_tree().process_frame
	menu._access.visible = true
	check(not menu._panel.visible, "con Accesibilidad abierta, Opciones se esconde")
	menu._access.visible = false
	check(menu._panel.visible, "al cerrarla, vuelve")
	menu._controls.visible = true
	check(not menu._panel.visible, "lo mismo con Teclas")
	menu._controls.visible = false
	menu.queue_free()


## P-42: lo elegido en el resumen no lleva el borde dorado del foco.
func _test_chosen_not_focus() -> void:
	print("-- Fase 21: lo elegido no se confunde con el foco")
	var b := Button.new()
	DaySummary._mark_chosen(b)
	var box := b.get_theme_stylebox("disabled") as StyleBoxFlat
	check(box.border_color != UIStyle.COLOR_HIGHLIGHT and box.border_width_top == 0 and box.border_width_bottom > 0,
		"lo elegido lleva una raya clara abajo, no el borde dorado del foco")
	check(UIStyle.contrast(UIStyle.COLOR_TEXT, box.bg_color) >= 4.5, "y su texto se lee (%.1f a 1)" % UIStyle.contrast(UIStyle.COLOR_TEXT, box.bg_color))
	b.free()


## P-68: el letrero "SE VENDE" y el mapa dicen cuánta plata hay (con el HUD escondido no se veía).
func _test_money_in_property_cards() -> void:
	print("-- Fase 21: la plata en el letrero y en el mapa")
	var money := GameState.money
	GameState.money = 123.0
	var menu := PropertyMenu.new()
	add_child(menu)
	menu.local_id = GameState.locals[0].id
	menu.refresh()
	check(menu._body.text.contains(tr("LOCAL_YOUR_MONEY") % GameState.format_money(123.0)), "el letrero dice cuánta plata hay")
	menu.queue_free()
	GameState.money = money


## P-67: el modo foto, el reporte y los FPS tienen botón en la pausa (se usan con el mando).
func _test_pause_tools() -> void:
	print("-- Fase 21: modo foto, reporte y FPS desde la pausa")
	var pause: CanvasLayer = load("res://ui/pause_menu.tscn").instantiate()
	add_child(pause)
	await get_tree().process_frame
	var row := pause.find_child("ToolsRow", true, false)
	check(row != null and row.get_child_count() == 3, "la pausa tiene la fila de modo foto, reporte y FPS")
	var fps_was: bool = Settings.get_value("show_fps")
	pause._tool_action("toggle_fps")
	await get_tree().process_frame
	check(not pause.visible, "al tocar uno, la pausa se cierra")
	Settings.set_value("show_fps", fps_was)
	get_tree().paused = false
	pause.queue_free()


## P-52: con un menú abierto, los letreros del mundo no se ven detrás (se esconden con su transparencia).
func _test_labels_hide_behind_menus() -> void:
	print("-- Fase 21: los letreros se esconden detrás de los menús")
	GameState.new_game()
	GameState.zone_id = "barrio"
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	var labels := site.find_children("*", "Label3D", true, false)
	site.open_menu("tools")
	WorldText._hide_behind_menus()
	check(not labels.is_empty() and labels.all(func(l: Label3D) -> bool: return l.transparency >= 1.0),
		"con la ferretería abierta, los %d letreros del mundo quedan transparentes" % labels.size())
	site.menus["tools"].close()
	WorldText._hide_behind_menus()
	check(labels.all(func(l: Label3D) -> bool: return not is_instance_valid(l) or l.transparency < 1.0), "al cerrarla, vuelven")
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()


## P-55: en la Steam Deck, mover el panel táctil (ratón) no cambia las ayudas a teclado; una tecla sí.
func _test_deck_touchpad() -> void:
	print("-- Fase 21: el panel táctil de la Steam Deck")
	var was := Settings.on_steam_deck
	var motion := InputEventMouseMotion.new()
	motion.screen_relative = Vector2(200, 0)
	Settings.on_steam_deck = true
	Settings.set_using_pad(true)
	Settings._input(motion)
	check(Settings.using_pad, "en la Deck, mover el panel táctil deja las ayudas del mando")
	var key := InputEventKey.new()
	key.pressed = true
	key.physical_keycode = KEY_W
	Settings._input(key)
	check(not Settings.using_pad, "una tecla sí las cambia a teclado")
	Settings.on_steam_deck = false
	Settings.set_using_pad(true)
	Settings._input(motion)
	check(not Settings.using_pad, "fuera de la Deck, mover el ratón las cambia (como antes)")
	Settings.on_steam_deck = was
	Settings.set_using_pad(false)


## P-56: "Cómo jugar" abre en la sección de lo que se está haciendo.
func _test_howto_section() -> void:
	print("-- Fase 21: Cómo jugar abre donde sirve")
	var day := GameState.day
	var mode := GameState.activity_mode
	GameState.day = 1
	GameState.activity_mode = ""
	check(HowToPlay.current_section() == "HOWTO_FIRST_DAY", "el primer día, en \"El primer día\"")
	GameState.day = 20
	check(HowToPlay.current_section() == "HOWTO_STREET", "después, en la calle")
	GameState.activity_mode = "renovate"
	check(HowToPlay.current_section() == "HOWTO_LOCAL", "arreglando el local, en el local")
	GameState.activity_mode = "shop"
	check(HowToPlay.current_section() == "HOWTO_SHOP", "en la pescadería, en la pescadería")
	for key in ["HOWTO_FIRST_DAY", "HOWTO_STREET", "HOWTO_LOCAL", "HOWTO_SHOP", "HOWTO_HOME", "HOWTO_COMPANY"]:
		check(HowToPlay.SECTIONS.has(key), "la sección %s existe" % key)
	GameState.day = day
	GameState.activity_mode = mode


## P-40: la ayuda de controles completa se recoge después de la primera venta del primer día.
func _test_help_collapses() -> void:
	print("-- Fase 21: la ayuda de controles se recoge")
	var hud: CanvasLayer = load("res://ui/hud.tscn").instantiate() if ResourceLoader.exists("res://ui/hud.tscn") else null
	if hud == null:
		check(false, "existe el HUD")
		return
	add_child(hud)
	var mode: int = hud.help_mode
	hud.help_mode = -1
	var sold := int(GameState.stats.get("fish_sold", 0))
	GameState.stats["fish_sold"] = 0
	hud._apply_help_mode(1)
	check(hud.is_help_visible(), "el día 1, antes de vender, la ayuda va completa")
	GameState.stats["fish_sold"] = 1
	hud._apply_help_mode(1)
	check(not hud.is_help_visible(), "después de la primera venta, se recoge")
	GameState.stats["fish_sold"] = sold
	hud.help_mode = mode
	hud.queue_free()


## P-21: en el resumen de la noche de la finca, la ganancia y la plata van arriba; en la oficina, lo próximo.
func _test_plant_summary_top() -> void:
	print("-- Fase 21: la ganancia de la finca arriba")
	var src := FileAccess.get_file_as_string("res://ui/day_summary.gd")
	check(src.contains("lines = top + lines"), "el resumen de la finca pone la ganancia, el récord y la plata antes del detalle")
	var office := FileAccess.get_file_as_string("res://ui/plant_office_menu.gd")
	check(office.find("OFFICE_NEXT") < office.find("_section(\"OFFICE_LINES\")"), "la oficina dice lo próximo antes de las líneas")
	check(tr("OFFICE_NEXT") != "OFFICE_NEXT", "el texto de lo próximo está traducido")


## P-34: el final muestra los números de toda la partida en una tabla.
func _test_ending_stats() -> void:
	print("-- Fase 21: la tabla del final")
	var lifetime := GameState.lifetime.duplicate()
	GameState.lifetime["fish_sold"] = 4321
	GameState.lifetime["boxes_sold"] = 123456
	GameState.lifetime["company_earned"] = 90000000.0
	var menu := EndingMenu.new()
	add_child(menu)
	menu.refresh()
	var rows := EndingMenu.stats_rows()
	check(rows.size() == 6 and menu._stats.get_child_count() == 12, "seis filas: días, pescados, clientes, cajas, lo ganado y los logros")
	var texts := menu._stats.get_children().map(func(l: Label) -> String: return l.text)
	check(texts.has(GameState.format_money(90000000.0)) and texts.has(GameState.group_thousands(123456, ".")),
		"con la plata y las cajas escritas como en el idioma (%s)" % [texts])
	check(not menu._text.text.contains("%"), "el texto del final no tiene números sueltos")
	menu.queue_free()
	GameState.lifetime = lifetime


## P-44: en Noruega la gente va abrigada (sin pantaloneta ni gafas de sol).
func _test_cold_clothes() -> void:
	print("-- Fase 21: ropa de frío en Noruega")
	var tourist := NpcVisuals.Look.random("turista")
	var ok_colombia := tourist.lower == "shorts" or not NpcVisuals.Look.cold_here()
	NpcVisuals.Look.winterize(tourist)
	check(ok_colombia and tourist.long_sleeves and tourist.lower != "shorts" and not tourist.extras.has("sunglasses"),
		"un turista abrigado: manga larga, pantalón y sin gafas de sol")


## Jurado de la Fase 21 (A1, J1): los textos del mundo no se encima: gana lo que dice el cliente, después lo escrito
## de cerca; los nombres de los objetos y las indicaciones se atenúan si tapan otro texto.
func _test_declutter_rules() -> void:
	print("-- Fase 21: los textos del mundo no se encima")
	var a := Rect2(0, 0, 200, 40)
	check(WorldText.overlaps(a, Rect2(100, 10, 200, 40)), "dos textos que se cruzan por la mitad se encima")
	check(not WorldText.overlaps(a, Rect2(190, 0, 200, 40)), "si apenas se tocan, no")
	var customer := Customer.new()
	var bubble := Label3D.new()
	customer.add_child(bubble)
	ArtText.apply(bubble, ArtText.Size.BUBBLE)
	var near := Label3D.new()
	ArtText.apply(near, ArtText.Size.NEAR)
	var thing := Label3D.new()
	ArtText.apply(thing, ArtText.Size.BUBBLE)
	check(WorldText.rank(bubble) < WorldText.rank(near) and WorldText.rank(near) < WorldText.rank(thing),
		"gana el globo del cliente, después lo escrito de cerca y al final el nombre de un objeto")
	customer.free()
	near.free()
	thing.free()
