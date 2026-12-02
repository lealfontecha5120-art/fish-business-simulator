extends Node
## Pruebas de la Fase 12 (calidad para el Acceso Anticipado).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	print("== Pruebas de la Fase 12 ==")
	_test_safe_save()
	_test_save_recovery()
	_test_newer_version()
	_test_damaged_slot_is_kept()
	_test_sanitize_numbers()
	_test_save_edge_cases()
	_test_safe_achievements()
	_test_outline_freed_piece()
	await _test_phase10_saves()
	await _test_save_everywhere()
	await _test_menus_fit_steam_deck()
	SaveGame.newer_version_loaded = 0
	GameState.new_game()


func _write(file_path: String, text: String) -> void:
	var f := FileAccess.open(file_path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _clean_slot() -> void:
	for p in [SaveGame.path, SaveGame.backup_path(), SaveGame.temp_path()]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	for p in DirAccess.get_files_at(SaveGame.path.get_base_dir()):
		if p.begins_with(SaveGame.path.get_file() + ".v"):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveGame.path.get_base_dir().path_join(p)))


# --- Paso 1: guardado seguro -------------------------------------------------------------------

func _test_safe_save() -> void:
	print("-- Fase 12: guardado seguro (temporal comprobado, copia de respaldo)")
	_clean_slot()
	GameState.new_game()
	GameState.money = 123.0
	check(SaveGame.save() and FileAccess.file_exists(SaveGame.path) and not FileAccess.file_exists(SaveGame.temp_path()),
		"al guardar queda la partida y no queda el temporal")
	GameState.money = 456.0
	SaveGame.save()
	var backup := SaveGame._read_file(SaveGame.backup_path())
	var main := SaveGame._read_file(SaveGame.path)
	check(is_equal_approx(float(backup.get("money", 0.0)), 123.0) and is_equal_approx(float(main.get("money", 0.0)), 456.0),
		"la partida anterior queda como copia de respaldo")
	check(int(main.get("version", 0)) == GameState.SAVE_VERSION, "la partida lleva la versión del formato")


func _test_save_recovery() -> void:
	print("-- Fase 12: recuperar una partida dañada")
	# Principal dañada y temporal completo (el juego se cerró justo al guardar): se usa el temporal.
	_write(SaveGame.path, "{basura")
	GameState.money = 789.0
	_write(SaveGame.temp_path(), JSON.stringify(GameState.to_save_dict()))
	var data := SaveGame.read()
	check(is_equal_approx(float(data.get("money", 0.0)), 789.0) and not SaveGame.restored_from_backup,
		"si la partida está dañada se usa el temporal completo (es la más reciente: no hace falta avisar)")
	# Principal y temporal dañados: se usa la copia de respaldo y se le avisa al jugador.
	_write(SaveGame.temp_path(), "{\"day\": ")
	GameState.overnight_notes.clear()
	var loaded := SaveGame.load_into_game()
	check(loaded and is_equal_approx(GameState.money, 123.0), "si también el temporal está dañado se usa la copia de respaldo")
	check(GameState.overnight_notes.has(tr("SAVE_RESTORED_BACKUP")), "al jugador se le avisa que se abrió la copia de respaldo")
	_clean_slot()


func _test_newer_version() -> void:
	print("-- Fase 12: partida de un juego más nuevo")
	GameState.new_game()
	var data := GameState.to_save_dict()
	data["version"] = GameState.SAVE_VERSION + 5
	data["campo_del_futuro"] = 1
	_write(SaveGame.path, JSON.stringify(data))
	check(SaveGame.load_into_game() and SaveGame.newer_version_loaded == GameState.SAVE_VERSION + 5,
		"una partida de una versión más nueva se abre igual")
	SaveGame.save()
	check(FileAccess.file_exists("%s.v%d" % [SaveGame.path, GameState.SAVE_VERSION + 5]),
		"antes de guardar encima se aparta una copia de la versión más nueva")
	SaveGame.newer_version_loaded = 0
	_clean_slot()


func _test_damaged_slot_is_kept() -> void:
	print("-- Fase 12: una partida dañada no se borra al reemplazarla")
	_write(SaveGame.path, "{daño")
	_write(SaveGame.backup_path(), "{daño también")
	var before := DirAccess.get_files_at(SaveGame.DAMAGED_DIR).size() if DirAccess.dir_exists_absolute(SaveGame.DAMAGED_DIR) else 0
	SaveGame.delete()
	var after := DirAccess.get_files_at(SaveGame.DAMAGED_DIR).size() if DirAccess.dir_exists_absolute(SaveGame.DAMAGED_DIR) else 0
	check(not FileAccess.file_exists(SaveGame.path) and after >= before + 2, "los archivos dañados se apartan (por si se pueden rescatar)")
	# Limpieza de lo que apartó la prueba.
	for f in DirAccess.get_files_at(SaveGame.DAMAGED_DIR):
		if f.begins_with(SaveGame.path.get_file()):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveGame.DAMAGED_DIR.path_join(f)))


func _test_sanitize_numbers() -> void:
	print("-- Fase 12: números raros en la partida (pasando por el archivo)")
	GameState.new_game()
	var data := GameState.to_save_dict()
	data["money"] = INF
	data["reputation"] = NAN
	data["energy"] = -INF
	data["mood"] = null
	check(GameState.from_save_dict(data) and is_finite(GameState.money) and is_finite(GameState.reputation)
		and is_finite(GameState.energy) and is_finite(GameState.mood), "plata, reputación, energía y ánimo infinitos, NaN o vacíos vuelven a valores normales")
	# Un ingreso, un cobro o un cambio de reputación imposibles (por un error) no entran.
	GameState.new_game()
	var money_before := GameState.money
	GameState.earn(NAN, "revenue")
	GameState._charge(INF, "fines")
	GameState.change_reputation(NAN)
	check(is_equal_approx(GameState.money, money_before) and is_finite(GameState.reputation),
		"ganar, cobrar o cambiar la reputación con un número imposible no daña la plata ni la reputación")
	# Un NaN en memoria (por un error) no llega al archivo: se guarda un número y la partida abre.
	_clean_slot()
	GameState.new_game()
	GameState.day = 10
	GameState.money = NAN
	var saved := SaveGame.save()
	var raw := JSON.parse_string(FileAccess.get_file_as_string(SaveGame.path)) as Dictionary
	check(saved and (raw.money is float or raw.money is int) and is_finite(float(raw.money)), "con la plata en NaN se guarda un número (no vacío)")
	GameState.new_game()
	check(SaveGame.load_into_game() and GameState.day == 10 and is_finite(GameState.money), "y la partida abre en su día")
	# Una partida que ya quedó escrita con la plata vacía (versiones anteriores): se usa la copia.
	GameState.new_game()
	GameState.day = 11
	GameState.money = 50.0
	SaveGame.save()
	var bad := GameState.to_save_dict()
	bad["day"] = 12
	bad["money"] = null
	_write(SaveGame.path, JSON.stringify(bad))
	GameState.new_game()
	GameState.overnight_notes.clear()
	check(SaveGame.load_into_game() and GameState.day == 10 and GameState.overnight_notes.has(tr("SAVE_RESTORED_BACKUP")),
		"si la partida tiene la plata vacía, abre la copia (y lo avisa)")
	# Sin copia que sirva: se rescata lo que hay (el día y lo demás), con la plata de partida nueva.
	_write(SaveGame.backup_path(), JSON.stringify(bad))
	GameState.new_game()
	GameState.overnight_notes.clear()
	check(SaveGame.load_into_game() and GameState.day == 12 and is_equal_approx(GameState.money, GameState.balance.starting_money)
		and GameState.overnight_notes.has(tr("SAVE_REPAIRED")), "si tampoco la copia sirve, se rescata la partida y se avisa")
	_clean_slot()


## Más casos del guardado seguro (revisión del Paso 1).
func _test_save_edge_cases() -> void:
	print("-- Fase 12: más casos del guardado seguro")
	# El temporal entero y más nuevo que la partida (el juego se cerró justo antes de reemplazarla).
	_clean_slot()
	GameState.new_game()
	GameState.day = 5
	SaveGame.save()
	var newer := GameState.to_save_dict()
	newer["day"] = 6
	newer["saved_at"] = float(newer.saved_at) + 100.0
	_write(SaveGame.temp_path(), JSON.stringify(newer))
	GameState.new_game()
	GameState.overnight_notes.clear()
	check(SaveGame.load_into_game() and GameState.day == 6 and GameState.overnight_notes.is_empty(),
		"si el temporal está entero y es más nuevo, abre ese (sin avisar de daño: es la partida más reciente)")
	_clean_slot()
	# Guardar encima de una partida dañada la aparta en vez de sobrescribirla.
	_write(SaveGame.path, "{daño")
	var before := DirAccess.get_files_at(SaveGame.DAMAGED_DIR).size() if DirAccess.dir_exists_absolute(SaveGame.DAMAGED_DIR) else 0
	GameState.new_game()
	SaveGame.save()
	var after := DirAccess.get_files_at(SaveGame.DAMAGED_DIR).size()
	check(after == before + 1 and SaveGame.is_valid(SaveGame._read_file(SaveGame.path)), "al guardar encima de una partida dañada, la dañada se aparta")
	for f in DirAccess.get_files_at(SaveGame.DAMAGED_DIR):
		if f.begins_with(SaveGame.path.get_file()):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveGame.DAMAGED_DIR.path_join(f)))
	_clean_slot()
	# Cambiar de ranura olvida que la anterior era de un juego más nuevo (antes salía una copia .v falsa).
	SaveGame.newer_version_loaded = GameState.SAVE_VERSION + 1
	SaveGame.select_slot(1)
	check(SaveGame.newer_version_loaded == 0, "al cambiar de ranura no queda marcada como de un juego más nuevo")
	SaveGame.path = "user://test_partida.json"
	# Borrar una ranura borra también sus copias de un juego más nuevo.
	GameState.new_game()
	SaveGame.save()
	_write(SaveGame.path + ".v9", "{}")
	SaveGame.delete()
	check(not FileAccess.file_exists(SaveGame.path + ".v9") and not FileAccess.file_exists(SaveGame.path), "borrar la ranura borra también sus copias")
	# Un valor vacío por dentro de una partida (un pescado de la carretilla) vuelve a 0 al abrirla.
	GameState.new_game()
	var inner := GameState.to_save_dict()
	inner["cart_state"] = {"ice": null, "fish": [{"species": "bocachico", "weight": null}], "lemons": 0}
	_write(SaveGame.path, JSON.stringify(inner))
	var opened := SaveGame.read()
	check(opened.cart_state.ice is float and opened.cart_state.fish[0].weight is float, "un valor vacío dentro de la partida vuelve a 0 al abrirla")
	_clean_slot()
	# Si al guardar hubo que corregir un número imposible, se avisa.
	GameState.new_game()
	GameState.overnight_notes.clear()
	GameState.sell_prices["bocachico"] = NAN
	SaveGame.save()
	var prices: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(SaveGame.path)) as Dictionary).sell_prices
	check(GameState.overnight_notes.has(tr("SAVE_REPAIRED")) and is_equal_approx(float(prices.bocachico), GameState.get_species("bocachico").reference_price_per_kg),
		"un precio imposible se guarda como el de referencia y se avisa")
	GameState.overnight_notes.clear()
	_clean_slot()
	# Los logros del archivo y del temporal se juntan (los logros solo se suman).
	var saved_achievements := GameState.achievements_unlocked.duplicate()
	var file := GameState.achievements_path
	_write(file, JSON.stringify({"version": 1, "unlocked": ["a"]}))
	_write(file + ".tmp", JSON.stringify({"version": 1, "unlocked": ["a", "b"]}))
	GameState._load_achievements()
	check(GameState.achievements_unlocked.has("a") and GameState.achievements_unlocked.has("b"), "los logros del archivo y del temporal se juntan")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file + ".tmp"))
	GameState.achievements_unlocked.assign(saved_achievements)
	GameState._save_achievements()


func _test_safe_achievements() -> void:
	print("-- Fase 12: los logros se guardan de forma segura")
	var saved := GameState.achievements_unlocked.duplicate()
	var file := GameState.achievements_path
	GameState.achievements_unlocked.assign(["primer_dia", "plaza"])
	GameState._save_achievements()
	check(FileAccess.file_exists(file) and not FileAccess.file_exists(file + ".tmp"), "al guardar los logros no queda el temporal")
	# Archivo dañado y temporal completo (el juego se cerró justo al guardarlos): se usa el temporal.
	DirAccess.copy_absolute(ProjectSettings.globalize_path(file), ProjectSettings.globalize_path(file + ".tmp"))
	_write(file, "{\"unlocked\": [\"prim")
	GameState._load_achievements()
	check(GameState.achievements_unlocked.has("plaza"), "si el archivo de logros está dañado se usa el temporal")
	# Los dos dañados: el archivo se aparta (no se sobrescribe ni se borra).
	_write(file, "{daño")
	_write(file + ".tmp", "{daño")
	GameState._load_achievements()
	check(GameState.achievements_unlocked.is_empty() and not FileAccess.file_exists(file), "un archivo de logros dañado se aparta")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file + ".tmp"))
	for f in DirAccess.get_files_at(SaveGame.DAMAGED_DIR):
		if f.begins_with(file.get_file()):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveGame.DAMAGED_DIR.path_join(f)))
	GameState.achievements_unlocked.assign(saved)
	GameState._save_achievements()


## El contorno de lo que se mira se quita bien aunque una de sus piezas haya desaparecido (la partida
## completa del robot lo encontró en la pescadería: el pescado de la vitrina se vendía mientras se miraba).
func _test_outline_freed_piece() -> void:
	print("-- Fase 12: el contorno se quita aunque una pieza ya no exista")
	var target := StaticBody3D.new()
	var original := StandardMaterial3D.new()
	var pieces: Array[MeshInstance3D] = []
	for i in 2:
		var mi := MeshInstance3D.new()
		mi.mesh = BoxMesh.new()
		mi.material_override = original
		target.add_child(mi)
		pieces.append(mi)
	add_child(target)
	var other := StaticBody3D.new()
	add_child(other)
	var outline := FocusOutline.new()
	outline.set_target(target)
	var outlined := pieces[1].material_override != original
	pieces[0].free()
	outline.set_target(other)
	check(outlined and outline.get_target() == other and pieces[1].material_override == original,
		"al mirar otra cosa vuelve el material de siempre aunque una pieza ya no exista (y el contorno pasa a lo nuevo)")
	outline.clear()
	target.free()
	other.free()


## Partidas reales de la Fase 10 (tests/datos/partidas_fase10, hechas con el código de esa fase).
func _test_phase10_saves() -> void:
	print("-- Fase 12: las partidas de la Fase 10 cargan")
	var dir := "res://tests/datos/partidas_fase10"
	var files := DirAccess.get_files_at(dir)
	check(files.size() >= 5, "hay partidas de la Fase 10 para probar (%d)" % files.size())
	for f in files:
		if not f.ends_with(".json"):
			continue
		var raw := JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(f))) as Dictionary
		var data := SaveGame.migrate(raw.duplicate(true))
		var ok := GameState.from_save_dict(data)
		ok = ok and GameState.day == int(raw.day) and is_equal_approx(GameState.money, float(raw.money))
		ok = ok and ResourceLoader.exists(GameState.get_location_scene_path())
		check(ok, "%s carga con su día, su plata y su lugar" % f)
		# Se abre la escena de verdad (y empieza el día) sin errores.
		var site: Node = load(GameState.get_location_scene_path()).instantiate()
		site.set("change_scene_on_zone_change", false)
		site.set("autosave", false)
		add_child(site)
		for i in 3:
			await get_tree().process_frame
		check(GameState.day_running, "%s: el día empieza en %s" % [f, GameState.get_location_name()])
		site.queue_free()
		await get_tree().process_frame


## Guardar y cargar en cada zona, el local, la pescadería y la casa, a distintas horas.
func _test_save_everywhere() -> void:
	print("-- Fase 12: guardar y cargar en cada lugar y a cualquier hora")
	var places := [["barrio", ""], ["plaza", ""], ["giron", ""], ["floridablanca", ""], ["noruega", ""],
		["barrio", "renovate"], ["barrio", "shop"], ["barrio", "home"]]
	var failed := []
	for place: Array in places:
		for hour in [6.5, 10.0, 13.5]:
			_clean_slot()
			GameState.new_game()
			GameState.unlocked_zones.assign(["barrio", "plaza", "giron", "floridablanca", "noruega"])
			GameState.zone_id = place[0]
			GameState.reputation = 4.6
			GameState.money = 3333.25
			var mode: String = place[1]
			if mode != "":
				var local := "casa_esperanza" if mode == "home" else "local_esperanza"
				var p := GameState.get_property(local)
				p["owned"] = true
				p["completed"] = mode != "renovate"
				if mode == "shop":
					p["furniture"] = [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
						{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.5, "rot": 0}]
				GameState.activity = local
				GameState.activity_mode = mode
			GameState.time_minutes = hour * 60.0
			var scene := GameState.get_location_scene_path()
			SaveGame.save()
			GameState.new_game()
			var loaded := SaveGame.load_into_game()
			if not loaded or GameState.get_location_scene_path() != scene or not is_equal_approx(GameState.money, 3333.25) \
					or GameState.zone_id != place[0] or GameState.activity_mode != mode:
				failed.append("%s/%s %.1f h" % [place[0], mode, hour])
	check(failed.is_empty(), "se guarda y se carga igual en las 5 zonas, el local, la pescadería y la casa (empiece donde empiece el día: el juego guarda al empezarlo) %s" % [failed])
	_clean_slot()


# --- Paso 1: nada cortado en la Steam Deck -----------------------------------------------------

## Con la pantalla de la Steam Deck (1280×800) y el texto al 120 % (así arranca el juego allí), cada
## menú y página cabe entero en la pantalla: nada queda cortado por los lados ni por abajo.
func _test_menus_fit_steam_deck() -> void:
	print("-- Fase 12: los menús caben en la Steam Deck con el texto al 120 %")
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	root.content_scale_factor = 1.2
	var cut: Array[String] = []
	# Calle del barrio: resumen del día, ferretería, mapa, mayorista, precios y compra de un local.
	GameState.new_game()
	GameState.unlocked_zones.assign(["barrio", "plaza"])
	var site: Node = await _open_site()
	site.menus["summary"].show_summary(GameState.get_summary())
	await _expect_fits(site.menus["summary"], "resumen del día", cut)
	for key: String in ["tools", "map", "wholesale", "prices"]:
		site.open_menu(key)
		await _expect_fits(site.menus[key], key, cut)
	site.open_property_menu("local_esperanza")
	await _expect_fits(site.menus["property"], "compra del local", cut)
	# Ferretería de la segunda semana: mejoras de nivel 2 (las siguientes piden reputación).
	for c in ToolData.Category.values():
		if GameState.get_tool(c, 2):
			GameState.tool_levels[c] = 2
	GameState.reputation = 3.2
	GameState.money = 500.0
	site.open_menu("tools")
	# Con mando no sale el globo de ayuda: lo que falta se ve junto al dinero al enfocar el botón.
	var blocked: Array = site.menus["tools"].find_children("*", "Button", true, false).filter(
		func(b: Button) -> bool: return b.disabled and b.tooltip_text != "")
	if not blocked.is_empty():
		(blocked[0] as Button).focus_entered.emit()
	check(not blocked.is_empty() and site.menus["tools"]._message.text == (blocked[0] as Button).tooltip_text,
		"en la ferretería, al enfocar un botón bloqueado se lee completo qué falta")
	await _expect_fits(site.menus["tools"], "ferretería con mejoras de nivel 2", cut)
	# Resumen con el plan más largo: mañana es viernes, empieza una temporada, llueve y hay dos noticias.
	var long_day := 1
	for d in range(1, 400):
		if GameState.active_season(d + 1) and not GameState.active_season(d):
			long_day = d
			if GameState.get_weekday(d + 1) == 4:
				break
	GameState.day = long_day
	GameState.forecast = GameState.Weather.RAIN
	GameState.next_market_news = [{"type": "deal", "species": "bagre"}, {"type": "shortage", "species": "cachama"}]
	site.menus["summary"].show_summary(GameState.get_summary())
	await _expect_fits(site.menus["summary"], "resumen con un plan largo (día %d)" % long_day, cut)
	GameState.day = 1
	GameState.next_market_news = []
	# Pausa y sus páginas.
	var pause: Node = site.get_node("PauseMenu")
	pause.open()
	await _expect_fits(pause, "pausa", cut)
	for page: String in ["_open_options", "_open_how_to", "_open_goals", "_open_ledger"]:
		pause.call(page)
		await _expect_fits(pause, page.trim_prefix("_open_"), cut)
		pause._close_options()
	pause.resume()
	await _close_site(site)
	# Local en renovación y pescadería: tablero de tareas y empleados.
	for mode: String in ["renovate", "renovate_done", "shop"]:
		GameState.new_game()
		var p := GameState.get_property("local_esperanza")
		p["owned"] = true
		p["completed"] = mode != "renovate"
		if mode == "shop":
			p["furniture"] = [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
				{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.5, "rot": 0}]
		GameState.activity = "local_esperanza"
		GameState.activity_mode = "shop" if mode == "shop" else "renovate"
		site = await _open_site()
		for key: String in (["staff", "wholesale"] if mode == "shop" else ["reno_board", "staff"]):
			site.open_menu(key)
			await _expect_fits(site.menus[key], "%s (%s)" % [key, mode], cut)
		await _close_site(site)
	# Menú principal: el panel, las ranuras, las opciones y los créditos.
	var menu: Node = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	await _expect_fits(menu, "menú principal", cut)
	menu.open_slots("load")
	await _expect_fits(menu, "ranuras", cut)
	menu.close_slots()
	menu._open_options()
	await _expect_fits(menu, "opciones", cut)
	menu._close_options()
	menu._open_credits()
	await _expect_fits(menu, "créditos", cut)
	menu.queue_free()
	root.size = old_size
	root.content_scale_factor = old_scale
	get_tree().paused = false
	check(cut.is_empty(), "en 1280×800 con el texto al 120 %% todo cabe en la pantalla %s" % [cut])
	GameState.new_game()


func _open_site() -> Node:
	var site: Node = load(GameState.get_location_scene_path()).instantiate()
	site.set("change_scene_on_zone_change", false)
	site.set("autosave", false)
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	return site


func _close_site(site: Node) -> void:
	get_tree().paused = false
	remove_child(site)
	site.queue_free()
	await get_tree().process_frame


## Revisa los paneles visibles dentro de `node` (los de UIStyle.make_centered_panel) y anota los que no
## caben enteros en lo que se ve de la pantalla.
func _expect_fits(node: Node, what: String, cut: Array[String]) -> void:
	for i in 3:
		await get_tree().process_frame
	var visible := get_tree().root.get_visible_rect()
	for scroll in node.find_children("PanelScroll", "ScrollContainer", true, false):
		if not (scroll as Control).is_visible_in_tree():
			continue
		var panel := (scroll as Node).get_child(0).get_child(0) as Control
		var r := panel.get_global_rect()
		if not visible.grow(1.0).encloses(r):
			cut.append("%s %s" % [what, r])
		if node is GameMenu:
			(node as GameMenu).close()
