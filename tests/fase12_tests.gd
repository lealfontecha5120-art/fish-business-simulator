extends Node
## Pruebas de la Fase 12 (calidad para el Acceso Anticipado).

var runner: Node


## El HUD no tiene class_name: sus constantes y su variable estática se leen desde el script.
const HUD_SCRIPT := preload("res://ui/hud.gd")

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
	# Paso 2: la primera hora.
	await _test_first_buyer_and_celebration()
	_test_hints_once()
	await _test_one_indication_and_help()
	await _test_toast_queue()
	await _test_hints_in_context()
	await _test_guide_arrow()
	await _test_deliver_with_aim()
	# Paso 3: que el trabajo diario se sienta bien.
	await _test_step_feedback()
	_test_tools_faster_rhythm()
	await _test_sale_rewards()
	_test_minigame_fair()
	await _test_cleaner_quiet()

	# Paso 4: sonido.
	await _test_sound_mix()
	# Paso 5: ritmo, progresión y balance.
	_test_missions_pacing()
	_test_mission_purchases()
	# Paso 6: variedad.
	_test_season_variety()
	await _test_holy_week_usual_quantity()
	await _test_shop_events()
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
	# Gráficos avanzados (G8), encima de Opciones.
	menu._options._graphics.visible = true
	await _expect_fits(menu, "gráficos avanzados", cut)
	menu._options._graphics.visible = false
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


# --- Paso 2: la primera hora -------------------------------------------------------------------

## El día 1, apenas hay pescado, sale un cliente que compra seguro algo que hay (entero), y la primera
## venta de la partida se celebra (fanfarria, confeti y un aviso que no se tapa); la segunda, no.
func _test_first_buyer_and_celebration() -> void:
	print("-- Fase 12: el primer cliente llega pronto y la primera venta se celebra")
	GameState.new_game()
	var site: Node = await _open_site()
	var spawner: CustomerSpawner = site.spawner
	spawner.auto_spawn = true
	await get_tree().process_frame
	check(not spawner._first_buyer_sent, "sin pescado en la carretilla todavía no sale el primer cliente")
	site.cart.buy_fish(GameState.get_species("bocachico"))
	await get_tree().process_frame
	var first: Customer = null
	for c in spawner.customers:
		if c.first_buyer:
			first = c
	check(first != null and first.wants_to_buy, "apenas hay pescado sale un cliente que sí compra")
	if first:
		GameState.set_sell_price("bocachico", GameState.get_reference_price("bocachico") * 1.1)
		spawner.on_customer_decide(first)
		check(spawner.queue.has(first) and first.order.species_id == "bocachico" and first.order.prep == FishOrder.Prep.WHOLE,
			"pide algo que hay, entero (solo empacar), aunque el precio esté un poco más alto")
	var important: Array[String] = []
	var listener := func(text: String) -> void: important.append(text)
	var common: Array[String] = []
	var common_listener := func(text: String) -> void: common.append(text)
	GameState.notify_important.connect(listener)
	GameState.notify.connect(common_listener)
	site.hud.clear_toasts()
	var fish: FishItem = site.cart.get_fish()[0]
	spawner._sell_fish(first if first else spawner.spawn_passerby(true), fish, 3.0, 0.0)
	await get_tree().process_frame
	GameState.notify.disconnect(common_listener)
	var confetti := site.find_children("Confetti", "CPUParticles3D", true, false)
	check(important.size() == 1 and important[0] == tr("FIRST_SALE") % GameState.format_money(3.0) and not confetti.is_empty(),
		"la primera venta se celebra con un aviso importante y confeti")
	check(not common.any(func(t: String) -> bool: return t.begins_with(tr("SALE_DONE").get_slice("%", 0)))
		and site.hud.get_toast_text() == important[0], "la celebración sale en pantalla de una vez (sin el aviso de 'Venta' antes)")
	site.cart.buy_fish(GameState.get_species("bocachico"))
	spawner._sell_fish(spawner.spawn_passerby(true), site.cart.get_fish()[0], 3.0, 0.0)
	check(important.size() == 1, "la segunda venta ya no se celebra")
	GameState.notify_important.disconnect(listener)
	await _close_site(site)
	# Día 2: no hay cliente especial.
	GameState.new_game()
	GameState.day = 2
	site = await _open_site()
	site.cart.buy_fish(GameState.get_species("bocachico"))
	site.spawner.auto_spawn = true
	await get_tree().process_frame
	check(not site.spawner._first_buyer_sent, "el cliente seguro es solo del primer día")
	await _close_site(site)


## Cada explicación sale una sola vez por partida, se guarda con la partida y a quien ya va avanzado
## (partida vieja del día 3 en adelante) no se le explica lo básico.
func _test_hints_once() -> void:
	print("-- Fase 12: las explicaciones salen una sola vez")
	GameState.new_game()
	var shown: Array[String] = []
	var listener := func(text: String) -> void: shown.append(text)
	GameState.notify_important.connect(listener)
	var first := GameState.hint_once("too_expensive")
	var again := GameState.hint_once("too_expensive")
	GameState.notify_important.disconnect(listener)
	check(first and not again and shown == [tr("HINT_TOO_EXPENSIVE")], "la explicación de 'caro' sale la primera vez y no se repite")
	var missing := GameState.HINT_IDS.filter(func(id: String) -> bool: return tr("HINT_" + id.to_upper()) == "HINT_" + id.to_upper())
	check(missing.is_empty(), "todas las explicaciones tienen texto %s" % [missing])
	var data := GameState.to_save_dict()
	GameState.new_game()
	GameState.from_save_dict(data)
	check(GameState.hints_seen.has("too_expensive"), "las explicaciones vistas se guardan con la partida")
	data.erase("hints")
	data["day"] = 12
	GameState.from_save_dict(data)
	check(GameState.hints_seen.size() == GameState.HINT_IDS.size(), "en una partida vieja ya avanzada se dan por vistas")
	data["day"] = 1
	GameState.from_save_dict(data)
	check(GameState.hints_seen.is_empty(), "en una partida vieja del primer día todavía se explican")
	GameState.new_game()


## El primer día hay una sola indicación: el avance de la guía va dentro de la tarjeta del objetivo
## (antes era otra tarjeta abajo). La ayuda de teclas se ve completa el día 1 y desde el día 2 recogida.
func _test_one_indication_and_help() -> void:
	print("-- Fase 12: una sola indicación a la vez y ayuda recogida desde el día 2")
	GameState.new_game()
	var site: Node = await _open_site()
	var hud: Node = site.hud
	await get_tree().create_timer(0.4).timeout
	check(hud.is_tutorial_visible() and hud._objective_card.is_ancestor_of(hud._tutorial)
		and hud._tutorial.text == tr("TUTORIAL_PROGRESS") % [1, 5], "el avance de la guía va dentro del objetivo (paso 1 de 5)")
	check(hud.is_help_visible(), "el día 1 la ayuda de teclas se ve completa")
	GameState.day_started.emit(2)
	check(not hud.is_help_visible() and hud._help.text.contains(tr("HELP_COMPACT").split("%s")[1].strip_edges()),
		"desde el día 2 la ayuda empieza recogida en una línea")
	var press := InputEventAction.new()
	press.action = "toggle_help"
	press.pressed = true
	hud._unhandled_input(press)
	check(hud.is_help_visible(), "con F1 se abre completa")
	GameState.day_started.emit(3)
	check(hud.is_help_visible(), "y queda como la dejó el jugador")
	hud._unhandled_input(press)
	check(not hud._help.visible and not hud._help_card.visible, "F1 otra vez la oculta del todo")
	await _close_site(site)
	site = await _open_site()
	check(not site.hud._help.visible, "lo que eligió con F1 se recuerda al cambiar de lugar")
	site.hud._unhandled_input(press)
	check(site.hud._help.visible and not site.hud.is_help_visible(), "y F1 la vuelve a mostrar recogida")
	Settings.set_using_pad(true)
	var pad_text: String = site.hud._help.text
	Settings.set_using_pad(false)
	check(pad_text == tr("HELP_COMPACT") % Settings.get_pad_text("toggle_help") and not pad_text.contains("F1"),
		"con mando, la línea recogida nombra el botón del mando, no F1 (%s)" % pad_text)
	# Partida vieja que nunca abrió la pizarra: la guía dice el paso que falta (el 2), no "5 de 5".
	for step in GameState.tutorial:
		GameState.tutorial[step] = true
	GameState.tutorial["prices"] = false
	site.hud._update_tutorial()
	check(site.hud._tutorial.text == tr("TUTORIAL_PROGRESS") % [2, 5], "en una partida vieja la guía dice el paso que falta (%s)" % site.hud._tutorial.text)
	HUD_SCRIPT.help_mode = -1
	await _close_site(site)


## Avisos en fila: ninguno tapa al que se está leyendo, nada se pierde y lo de una tecla sale al instante.
func _test_toast_queue() -> void:
	print("-- Fase 12: los avisos salen en fila")
	GameState.new_game()
	GameState.day = 2
	var site: Node = await _open_site()
	var hud: Node = site.hud
	hud.clear_toasts()
	var day_text := "Día 2: el mayorista tiene oferta de bagre y anoche se abrió la copia de respaldo de la partida."
	hud.show_toast(day_text, 5.0)
	GameState.notify_important.emit("Explicación importante")
	check(hud.get_toast_text() == day_text, "una explicación no tapa el aviso que se está leyendo")
	hud._process(0.5)
	check(hud.get_toast_text() == day_text, "el aviso del día se alcanza a leer")
	hud._process(hud._read_seconds({"text": day_text, "seconds": 5.0}))
	check(hud.get_toast_text() == "Explicación importante", "después sale la explicación")
	GameState.report("¡Le robaron un pescado!")
	hud._process(2.0)
	check(hud.get_toast_text() == "Explicación importante", "un aviso común no acorta una explicación")
	hud._process(4.5)
	check(hud.get_toast_text() == "¡Le robaron un pescado!", "y el aviso del ladrón sale después (no se pierde)")
	hud.show_toast("Cámara en tercera persona", 2.0, false, true)
	check(hud.get_toast_text() == "Cámara en tercera persona" and hud._toast_queue.size() == 1,
		"lo que responde a una tecla sale de una vez y el aviso interrumpido vuelve a la fila")
	hud.clear_toasts()
	GameState.notify_important.emit("Otra explicación")
	hud.show_toast("Cámara en primera persona", 2.0, false, true)
	check(hud.get_toast_text() == "Otra explicación", "lo de una tecla no tapa una explicación")
	for i in 10:
		GameState.report("Aviso %d" % i)
	GameState.report("Aviso 9")
	check(hud._toast_queue.size() == HUD_SCRIPT.MAX_TOAST_QUEUE and hud._toast_queue.back().text == "Aviso 9"
		and hud._toast_queue.filter(func(t: Dictionary) -> bool: return t.text == "Aviso 9").size() == 1,
		"si se acumulan, se pierden los comunes más viejos y no se repiten")
	hud.clear_toasts()
	hud.show_toast("Aviso que se está leyendo", 3.0)
	GameState.report("Un aviso común")
	GameState.notify_important.emit("Una celebración")
	check(hud._toast_queue[0].text == "Una celebración", "los avisos importantes pasan adelante de los comunes en la fila")
	hud.clear_toasts()
	GameState.hints_seen.clear()
	hud.show_toast("Aviso largo de la tarde", 5.0)
	GameState.hint_once("gave_up")
	hud.clear_toasts()
	check(not GameState.hints_seen.has("gave_up"), "una explicación que no alcanzó a salir (se quitó al empezar el día) vuelve a poder salir")
	GameState.hint_once("gave_up")
	check(GameState.hints_seen.has("gave_up") and hud.get_toast_text() == tr("HINT_GAVE_UP"), "y sale cuando vuelve a aplicar")
	hud.set_photo_mode(true)
	hud._process(10.0)
	hud.set_photo_mode(false)
	check(hud.get_toast_text() == tr("HINT_GAVE_UP"), "en el modo foto los avisos esperan (no se pierde una explicación)")
	hud.clear_toasts()
	await _close_site(site)


## Las explicaciones salen cuando aplican y con las palabras del lugar.
func _test_hints_in_context() -> void:
	print("-- Fase 12: las explicaciones salen cuando aplican")
	GameState.new_game()
	var site: Node = await _open_site()
	var c: Customer = site.spawner.spawn_passerby(true, "habitual")
	site.spawner.on_customer_decide(c)
	check(not GameState.hints_seen.has("nothing"), "con la carretilla vacía no explica que falta variedad")
	GameState.new_game()
	var shown: Array[String] = []
	var listener := func(text: String) -> void: shown.append(text)
	GameState.notify_important.connect(listener)
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "shop"
	for id in ["too_expensive", "spoiled", "bad_fish", "nothing", "gave_up"]:
		GameState.hint_once(id)
	GameState.notify_important.disconnect(listener)
	check(shown == [tr("HINT_TOO_EXPENSIVE_SHOP"), tr("HINT_SPOILED_SHOP"), tr("HINT_BAD_FISH_SHOP"), tr("HINT_NOTHING_SHOP"), tr("HINT_GAVE_UP")]
		and not shown.any(func(t: String) -> bool: return t.contains("carretilla") or t.contains("caneca") or t.contains("pizarra")),
		"en la pescadería las explicaciones hablan de vitrinas y del teléfono, no de la carretilla")
	GameState.new_game()
	await _close_site(site)


## Si el objetivo no cambia en un rato y el jugador está lejos de lo que tiene que usar, una flecha
## dorada lo señala; cerca, o cuando cambia el objetivo, se va.
func _test_guide_arrow() -> void:
	print("-- Fase 12: la flecha dorada cuando el jugador se pierde")
	GameState.new_game()
	var site: Node = await _open_site()
	var wholesaler: Node3D = site.get_node("Wholesaler")
	check(site.get_objective_target() == wholesaler, "sin pescado, el objetivo señala al mayorista")
	site._on_objective_tick()
	check(site.guide_arrow and not site.guide_arrow.visible, "al principio no hay flecha")
	for i in int(DaySite.LOST_SECONDS_DAY1 / 0.3) + 2:
		site._on_objective_tick()
	check(site.guide_arrow.visible and site.guide_arrow.get_target() == wholesaler, "el día 1, a los pocos segundos sin avanzar, la flecha señala al mayorista")
	check(site.guide_arrow.get_height() >= GuideArrow.top_of(wholesaler, true) + GuideArrow.ABOVE - 0.001,
		"la flecha va por encima del letrero del mayorista (no lo tapa)")
	check(site.guide_arrow.get_child(0).get_child_count() == 1, "la flecha tiene borde")
	site.player.global_position = wholesaler.global_position + Vector3(1.5, 0, 0)
	site._on_objective_tick()
	check(not site.guide_arrow.visible, "cerca del mayorista la flecha se va")
	site.player.global_position = site.player_spawn
	for i in int(DaySite.LOST_SECONDS_DAY1 / 0.3) + 2:
		site._on_objective_tick()
	check(not site.guide_arrow.visible, "con el mismo objetivo, la flecha espera más antes de volver a salir")
	for i in int(DaySite.LOST_SECONDS_DAY1 * 2.0 / 0.3) + 2:
		site._on_objective_tick()
	check(site.guide_arrow.visible, "pero si sigue perdido, vuelve a salir")
	for i in int(DaySite.ARROW_SECONDS / 0.3) + 2:
		site._on_objective_tick()
	check(not site.guide_arrow.visible, "y no se queda encima todo el rato")
	for showing in 2:  # ya salió una vez; dos más y no vuelve hoy sobre el mismo camión
		for i in int(DaySite.LOST_SECONDS_DAY1 * (1 + 2 * (showing + 1)) / 0.3) + 2:
			site._on_objective_tick()
		for i in int(DaySite.ARROW_SECONDS / 0.3) + 2:
			site._on_objective_tick()
	for i in int(DaySite.LOST_SECONDS_DAY1 * 8.0 / 0.3):
		site._on_objective_tick()
	check(site.arrow_times_for(wholesaler) == DaySite.ARROW_TIMES and not site.guide_arrow.visible,
		"sobre una misma cosa sale como mucho %d veces al día" % DaySite.ARROW_TIMES)
	site._begin_day()
	check(site._arrow_times.is_empty() and site._lost_seconds == 0.0, "al empezar el día la flecha cuenta desde cero")
	# En el modo foto la flecha no se ve y no gasta su tiempo.
	site.hud.set_photo_mode(true)
	for i in int((DaySite.LOST_SECONDS_DAY1 + DaySite.ARROW_SECONDS) / 0.3) + 4:
		site._on_objective_tick()
	site.hud.set_photo_mode(false)
	site._on_objective_tick()
	site._on_objective_tick()
	check(site.guide_arrow.visible, "después del modo foto la flecha sigue saliendo (no gastó su tiempo)")
	site.guide_arrow.point_at(null)
	# Bajo un toldo (la sombrilla sobre la tabla de cortar) la flecha va por encima, sin tapar el globo del cliente.
	var board: Node3D = site.board
	await get_tree().physics_frame
	await get_tree().physics_frame
	site.guide_arrow.point_at(board)
	check(site.guide_arrow.get_height() > site.guide_arrow.ceiling_above(board),
		"bajo un toldo o un techo la flecha va por encima (altura %.2f, toldo %.2f)" % [site.guide_arrow.get_height(), site.guide_arrow.ceiling_above(board)])
	site.guide_arrow.point_at(null)
	# La mira en el medio del camión del mayorista (en las piezas del furgón) también compra.
	var cargo: Node3D = wholesaler.get_node("Cargo")
	var side := Vector3(0, 0, 1.0 if site.player_spawn.z > cargo.global_position.z else -1.0)
	site.player.global_position = cargo.global_position + side * 2.4 - Vector3(0, site.player.head.position.y + 0.1, 0) + Vector3(0, 0.2, 0)
	site.player.global_position.y = 0.0
	site.player.look_at(Vector3(cargo.global_position.x, site.player.global_position.y, cargo.global_position.z))
	site.player.head.rotation = Vector3.ZERO
	await get_tree().physics_frame
	site.player.interactor._update_focus()
	check(site.player.interactor.focused == wholesaler, "mirando el medio del camión del mayorista, E compra (la mira acepta las piezas del camión)")
	await _close_site(site)
	# Fuera del barrio el mayorista es un puesto, no el camión blanco cruzando la calle.
	GameState.new_game()
	GameState.unlocked_zones.append("plaza")
	GameState.zone_id = "plaza"
	site = await _open_site()
	check(tr("GOAL_BUY_STALL") != "GOAL_BUY_STALL" and site.get_objective_text() == tr("GOAL_BUY_STALL"),
		"en la plaza el objetivo dice 'el puesto del mayorista' (no el camión del barrio)")
	site.cart.buy_fish(GameState.get_species("bocachico"))
	site._on_objective_tick()
	check(not site.guide_arrow.visible and site.get_objective_target() == site.cart.get_node("PriceBoard"),
		"al cambiar el objetivo (revisar precios) la flecha se va y el objetivo señala la pizarra")
	await _close_site(site)


## Revisión 3 del Paso 2: con la mira de verdad (no con give_to, como el robot), desde detrás de la carretilla
## se le entrega el pedido al primer cliente de la fila; los vehículos guardados no chocan.
func _test_deliver_with_aim() -> void:
	print("-- Fase 12: entregar con la mira desde detrás de la carretilla")
	GameState.new_game()
	GameState.weather = GameState.Weather.SUNNY
	GameState.zone_id = "barrio"
	var site: WorkSite = await _open_site()
	site.spawner.auto_spawn = false
	var cart: FishCart = site.cart
	var hidden_solid := []
	for vehicle_name in ["VehicleTricycle", "VehicleStall"]:
		for shape: CollisionShape3D in cart.get_node(vehicle_name).find_children("*", "CollisionShape3D", true, false):
			if not shape.disabled:
				hidden_solid.append(vehicle_name + "/" + str(shape.get_parent().name))
	var cart_solid := cart.get_node("VehicleCart").find_children("*", "CollisionShape3D", true, false).all(
		func(shape: CollisionShape3D) -> bool: return not shape.disabled)
	check(hidden_solid.is_empty() and cart_solid, "los vehículos guardados no chocan; la carretilla sí (%s)" % [hidden_solid])
	cart.buy_fish(GameState.get_species("bocachico"))
	cart.buy_ice()
	GameState.prices_reviewed = true
	var c: Customer = site.spawner.spawn_passerby(true, "habitual")
	site.spawner.add_to_queue(c, FishOrder.new("bocachico", FishOrder.Prep.WHOLE))
	c.max_price_per_kg = 999.0  # que lo compre (aquí no se prueba el precio)
	for i in 20:
		c.global_position = c.queue_target
		await get_tree().physics_frame
	var fish: FishItem = cart.get_fish()[0]
	cart.remove_fish(fish)
	fish.add_step(FishOrder.Step.PACK)  # listo para el pedido (entero y empacado)
	var player: Node3D = site.player
	var it: Interactor = player.interactor
	it.grab(fish)
	# Detrás de la carretilla, donde está la tabla, mirando al cliente a la altura del pecho.
	var from: Vector3 = site.board.global_position + Vector3(0, -site.board.global_position.y, 0.9)
	from.z = cart.global_position.z + (0.9 if c.global_position.z < cart.global_position.z else -0.9)
	player.global_position = from
	var aim := c.global_position + Vector3(0, 1.25, 0)
	var d: Vector3 = aim - (from + Vector3(0, player.head.position.y, 0))
	player.rotation = Vector3(0, atan2(-d.x, -d.z), 0)
	player.head.rotation = Vector3(atan2(d.y, Vector2(d.x, d.z).length()), 0, 0)
	for i in 3:
		await get_tree().physics_frame
	it._update_focus()
	check(it.focused == c, "desde detrás de la carretilla, con el pedido en la mano, la mira toma al primer cliente (%s)" % [it.focused])
	it.try_interact()
	await get_tree().process_frame
	# El pescado entregado puede estar ya liberado: preguntarle a la lista por él daba un error del motor.
	check(it.held_item == null and (c.delivered > 0 or c.state == Customer.State.HAGGLING) and (not is_instance_valid(fish) or not cart.get_fish().has(fish)),
		"al pulsar E el cliente recibe el pedido (lo compra o regatea; no vuelve a la carretilla ni cae al piso) %s" % [c.state])
	# En la pescadería la mira no habla de carretilla.
	var stock := ShopStock.new()
	var other := FishItem.create(GameState.get_species("mojarra"), 0.5, 95.0)
	check(stock.get_receive_text(other) == tr("PROMPT_STORE_FISH_SHOP") and stock.get_receive_text(other) != tr("PROMPT_STORE_FISH"),
		"en la pescadería, con un pescado en la mano, la mira dice dónde se guarda (no 'la carretilla')")
	other.free()
	stock.free()
	# El logro no repite los signos de su nombre.
	check(not (tr("ACHIEVEMENT_UNLOCKED") % tr("ACH_FIRST_SALE")).contains("!!"), "el aviso de logro no repite los signos (%s)" % [tr("ACHIEVEMENT_UNLOCKED") % tr("ACH_FIRST_SALE")])
	await _close_site(site)
	# Sin hielo y con un cliente esperando, el objetivo es su pedido (el hielo, entre cliente y cliente).
	GameState.new_game()
	GameState.weather = GameState.Weather.SUNNY
	site = await _open_site()
	site.spawner.auto_spawn = false
	site.cart.buy_fish(GameState.get_species("bocachico"))
	GameState.prices_reviewed = true
	site._on_objective_tick()
	var without_customer := site.get_objective_text()
	var waiting: Customer = site.spawner.spawn_passerby(true, "habitual")
	site.spawner.add_to_queue(waiting, FishOrder.new("bocachico", FishOrder.Prep.WHOLE))
	for i in 20:
		waiting.global_position = waiting.queue_target
		await get_tree().physics_frame
	check(without_customer == tr("GOAL_ICE") and site.get_objective_text() != tr("GOAL_ICE")
		and site.get_objective_target() == site.cart, "sin hielo pide hielo, pero con un cliente esperando muestra primero su pedido")
	await _close_site(site)


# --- Paso 3: que el trabajo diario se sienta bien ----------------------------------------------

## Cada paso terminado en la tabla responde al instante: sonido (otro al quedar listo), saltito del
## pescado y chispitas; al empacar se ve cuánto pesa.
func _test_step_feedback() -> void:
	print("-- Fase 12: cada paso en la tabla responde con sonido, saltito y chispitas")
	GameState.new_game()
	var site: Node = await _open_site()
	var board: CuttingBoard = site.board
	site.cart.buy_fish(GameState.get_species("bocachico"))
	# Un cliente que pide el bocachico limpio: escamar, eviscerar y empacar.
	var c: Customer = site.spawner.spawn_passerby(true, "habitual")
	site.spawner.add_to_queue(c, FishOrder.new("bocachico", FishOrder.Prep.CLEAN))
	var fish: FishItem = site.cart.get_fish()[0]
	site.player.interactor.grab(fish)
	site.player.interactor.give_to(board)
	Audio.played.clear()
	board.work(board.step_duration(FishOrder.Step.SCALE) * 1.01)
	check(Audio.played.has("step") and fish._visual_root.scale.x > 1.05 and not board.find_children("Sparkle", "CPUParticles3D", false, false).is_empty(),
		"al terminar de escamar: sonido, saltito del pescado y chispitas en el mismo cuadro")
	while board.get_current_step() != FishOrder.Step.PACK and board.needs_work():
		board.work(board.step_duration(board.get_current_step()) * 1.01)
	if board.get_current_step() == FishOrder.Step.PACK:
		Audio.played.clear()
		board.work(board.step_duration(FishOrder.Step.PACK) * 1.01)
	var weighed := site.find_children("*", "MoneyPopup", true, false).any(func(p: MoneyPopup) -> bool:
		return p.text == tr("BOARD_WEIGHED") % fish.weight_kg)
	check(Audio.played.has("done") and weighed, "al empacar suena 'listo' y se ve cuánto pesa")
	Audio.played.clear()
	site.cart.buy_ice()
	check(Audio.played.has("ice") and not site.cart.find_children("Sparkle", "CPUParticles3D", false, false).is_empty(),
		"al reponer hielo suena y salen chispitas blancas sobre la carretilla")
	await _close_site(site)


## Con mejores herramientas el trabajo va más rápido y también el ritmo del sonido y de las manos.
func _test_tools_faster_rhythm() -> void:
	print("-- Fase 12: con mejores herramientas se nota que va más rápido")
	GameState.new_game()
	var board := CuttingBoard.new()
	var base := board.speed_factor(FishOrder.Step.SCALE)
	var base_hands := FpHands.speed_factor(FpHands.Tool.SCALER)
	GameState.tool_levels[ToolData.Category.SCALER] = 3
	check(is_equal_approx(base, 1.0) and board.speed_factor(FishOrder.Step.SCALE) > 1.3 and FpHands.speed_factor(FpHands.Tool.SCALER) > base_hands * 1.3,
		"con un mejor escamador el golpe suena más seguido y las manos van más rápido")
	board.free()
	GameState.new_game()


## Pequeños premios: monedas con la propina y, desde la tercera venta, la mejor venta del día.
func _test_sale_rewards() -> void:
	print("-- Fase 12: premios de las ventas (propina y mejor venta del día)")
	GameState.new_game()
	GameState.mark_tutorial("sold")  # ya no es la primera venta de la partida
	var site: Node = await _open_site()
	var spawner: CustomerSpawner = site.spawner
	Audio.played.clear()
	var gold := Palette.color("dorado_moneda")
	var best_popups := func() -> int:
		return site.find_children("*", "MoneyPopup", true, false).filter(func(p: MoneyPopup) -> bool:
			return Color(p.modulate, 1.0).is_equal_approx(gold)).size()
	site.cart.buy_fish(GameState.get_species("bocachico"))
	spawner._sell_fish(spawner.spawn_passerby(true), site.cart.get_fish()[0], 2.0, 0.5)
	await get_tree().create_timer(0.3).timeout
	check(Audio.played.has("register") and Audio.played.has("coins"), "con propina suenan las monedas, justo después de la caja")
	for amount in [3.0, 2.5]:
		site.cart.buy_fish(GameState.get_species("bocachico"))
		spawner._sell_fish(spawner.spawn_passerby(true), site.cart.get_fish()[0], amount, 0.5)
	check(best_popups.call() == 0, "en las primeras ventas no hay 'mejor venta'")
	# Una venta grande con propina: cifra dorada, un solo aviso con la propina y las monedas de la mejor venta.
	await get_tree().create_timer(0.3).timeout  # que suenen antes las monedas de las propinas anteriores
	Audio.played.clear()
	site.cart.buy_fish(GameState.get_species("bocachico"))
	spawner._sell_fish(spawner.spawn_passerby(true), site.cart.get_fish()[0], 9.0, 1.0)
	var toast: String = site.hud._toast_queue.back().text if not site.hud._toast_queue.is_empty() else site.hud.get_toast_text()
	await get_tree().create_timer(0.6).timeout
	check(best_popups.call() == 1 and toast.contains(tr("SALE_TIP")) and toast.begins_with(tr("BEST_SALE_TOAST").split("%")[0].strip_edges())
		and Audio.played.count("coins") == 2, "la mejor venta del día: cifra dorada, un aviso con la propina y sus monedas aunque haya propina (%d doradas, \"%s\", %s)" % [
		best_popups.call(), toast, Audio.played])
	site.cart.buy_fish(GameState.get_species("bocachico"))
	spawner._sell_fish(spawner.spawn_passerby(true), site.cart.get_fish()[0], 1.0, 0.0)
	check(best_popups.call() == 1, "una más chica, no")
	# La primera venta de la partida también cuenta como récord del día; los domicilios no cuentan como ventas en persona.
	GameState.new_game()
	GameState.stats["fish_sold"] = 5  # cinco pescados por domicilio
	site.cart.buy_fish(GameState.get_species("bocachico"))
	spawner._sell_fish(spawner.spawn_passerby(true), site.cart.get_fish()[0], 10.0, 0.0)
	check(is_equal_approx(float(GameState.stats["best_sale"]), 10.0) and not spawner.is_best_sale(9.0) and not spawner.is_best_sale(30.0),
		"la primera venta marca el récord del día y los domicilios no adelantan la 'mejor venta'")
	await _close_site(site)


## El minijuego de precisión es justo (el borde de la zona cuenta) y claro (puntos de avance y sonidos).
func _test_minigame_fair() -> void:
	print("-- Fase 12: el minijuego de precisión es justo y claro")
	var game := TimingMinigame.new()
	add_child(game)
	game.zone_center = 0.5
	game.zone_width = 0.2
	Audio.played.clear()
	var edge := game.press(0.5 + 0.1 + TimingMinigame.GRACE * 0.75)
	check(edge and game.hits == 1 and game._pips.filled == 1 and Audio.played.has("step"), "pulsar justo en el borde de la zona cuenta, suena y se marca un punto")
	game.zone_center = 0.5
	Audio._last_time.erase("slap")  # la prueba anterior compró pescado (mismo sonido) hace un instante
	var miss := game.press(0.95)
	check(not miss and game.hits == 0 and Audio.played.has("slap"), "un error suena distinto y resta un punto")
	game.free()


## Lo que limpia el aseador no suena "listo" (se confundía con un pescado preparado); lo del jugador sí.
func _test_cleaner_quiet() -> void:
	print("-- Fase 12: el aseador limpia sin el sonido de listo")
	var mess := ShopMess.create()
	add_child(mess)
	Audio.played.clear()
	mess.add_progress(1.0)
	var by_cleaner := Audio.played.has("done")
	var mine := ShopMess.create()
	add_child(mine)
	mine.add_progress(1.0, true)
	check(not by_cleaner and Audio.played.has("done"), "lo que limpia el aseador no suena 'listo'; lo que limpia el jugador, sí")
	await get_tree().process_frame



# --- Paso 4: sonido ------------------------------------------------------------------------------

## Buses separados, variaciones de los efectos que se repiten, música según la zona, la temporada y el
## día (y la del resumen), el ambiente de cada zona, la lluvia encima y la música que baja al celebrar.
func _test_sound_mix() -> void:
	print("-- Fase 12: sonido (buses, variaciones, música, ambientes, lluvia, celebraciones)")
	var buses_ok := ["Music", "SFX", "Ambience", "UI"].all(func(b: String) -> bool:
		var i := AudioServer.get_bus_index(b)
		return i != -1 and AudioServer.get_bus_send(i) == "Master")
	check(buses_ok, "hay buses de música, efectos, ambiente e interfaz, todos al general")
	# De 2 a 4 tomas (si el equipo cambia alguno por un sonido real con menos tomas, igual pasa: ver docs/SONIDOS.md).
	var repeated := ["chop", "scale", "gut", "pack", "scrub", "slap", "click", "coins", "ice", "hammer", "register", "grab", "place", "happy"]
	var few := repeated.filter(func(s: String) -> bool: return Audio.variants_of(s).size() < 2)
	var ok_counts := repeated.all(func(s: String) -> bool: return Audio.variants_of(s).size() in [1, 2, 3, 4])
	check(ok_counts and few.size() <= 3, "los efectos que se repiten tienen de 2 a 4 variaciones (con menos: %s)" % [few])
	# La misma toma no suena dos veces seguidas (con un sonido que tenga varias, sean cuales sean).
	var several: String = repeated.filter(func(s: String) -> bool: return Audio.variants_of(s).size() >= 2)[0]
	Audio._last_time.erase(several)
	Audio.play(several)
	var first := Audio.last_path
	Audio._last_time.erase(several)
	Audio.play(several)
	check(first != Audio.last_path, "la misma variación no suena dos veces seguidas (%s)" % several)
	# Las grabaciones de Kenney (RPG Audio e Interface Sounds) tienen sus tomas.
	check(Audio.variants_of("coins").size() >= 2 and Audio.variants_of("done").size() >= 2 and ResourceLoader.exists("res://audio/sfx/fine.ogg"),
		"monedas, listo y multa tienen sus grabaciones")
	# Grabaciones reales (Kenney, CC0): colocar muebles en 4 variaciones y rotar.
	check(Audio.variants_of("place").size() >= 1 and ResourceLoader.exists("res://audio/sfx/rotate.ogg"),
		"colocar y rotar un mueble tienen su sonido (las grabaciones de Kenney)")
	# El tono que sube con cada paso o cada acierto usa siempre la misma toma (con otra, el tono se perdería).
	var same := true
	for i in range(1, 7):  # como la tabla (1,1; 1,2...) y el minijuego (1,15; 1,3...)
		Audio._last_time.erase("step")
		Audio.play("step", 0.0, 0.0, 0.0, 1.0 + 0.1 * i)
		same = same and Audio.last_path == Audio.variants_of("step")[0]
	check(same, "el tono que sube usa siempre la misma toma")
	# Revisión 3: ese tono tiene nota (casi toda la energía en una frecuencia), para que se oiga subir.
	var step_wave := _decode_ogg_mono("res://audio/sfx/step.ogg")
	check(step_wave.size() > 100 and _tonal_fraction(step_wave) > 0.6,
		"el tono de los pasos y del minijuego tiene nota (%.2f de la energía en su frecuencia)" % _tonal_fraction(step_wave))
	var missing := _missing_sounds()
	check(missing.is_empty(), "cada sonido que pide el juego existe %s" % [missing])
	# Música según el lugar, la temporada y el día.
	GameState.new_game()
	var feria := -1
	var santa := -1
	for d in range(1, 400):
		var season := GameState.active_season(d, "colombia")
		if season and season.id == "feria_bucaramanga" and feria == -1:
			feria = d
		if season and season.id == "semana_santa" and santa == -1:
			santa = d
	var plain := 1
	while GameState.active_season(plain, "colombia") or GameState.active_season(plain + 1, "colombia"):
		plain += 1
	GameState.day = plain
	var a := Audio.music_for_today()
	GameState.day = plain + 1
	var b := Audio.music_for_today()
	check([a, b].has("cumbia") and [a, b].has("cumbia_b"), "en Colombia, dos cumbias que se turnan por día")
	GameState.day = feria
	var music_feria := Audio.music_for_today()
	GameState.day = santa
	var music_santa := Audio.music_for_today()
	check(feria > 0 and santa > 0 and music_feria == "feria" and music_santa == "semana_santa", "la Feria y la Semana Santa tienen su música")
	GameState.unlocked_zones.assign(["barrio", "noruega"])
	GameState.zone_id = "noruega"
	check(Audio.music_for_today().begins_with("nordic"), "en Noruega, la música nórdica")
	# Cada zona tiene sus dos piezas; en la casa, la de su zona aunque ayer se haya trabajado en Noruega.
	GameState.day = plain
	var by_zone := {}
	for z in ["barrio", "plaza", "giron", "floridablanca", "noruega"]:
		GameState.zone_id = z
		by_zone[z] = [Audio.music_for_today()]
		GameState.day = plain + 1
		by_zone[z].append(Audio.music_for_today())
		GameState.day = plain
	var all_tracks: Array = by_zone.values().reduce(func(acc: Array, pair: Array) -> Array: return acc + pair, [])
	check(by_zone.keys().all(func(z: String) -> bool: return by_zone[z][0] != by_zone[z][1])
		and all_tracks.all(func(t: String) -> bool: return Audio.MUSIC.has(t) and ResourceLoader.exists(Audio.MUSIC[t]))
		and by_zone["plaza"].has("plaza") and by_zone["giron"].has("colonial") and by_zone["floridablanca"].has("ciudad"),
		"cada zona tiene su música (dos piezas que se turnan) %s" % [by_zone])
	var home := GameState.get_property("casa_esperanza")
	home["owned"] = true
	home["completed"] = true
	GameState.zone_id = "noruega"
	GameState.activity = "casa_esperanza"
	GameState.activity_mode = "home"
	check(Audio.music_for_today().begins_with("cumbia"), "en la casa suena la música de su zona, aunque ayer se trabajó en Noruega")
	GameState.activity = ""
	GameState.activity_mode = ""
	# Ambiente de cada zona y lluvia en la calle (no adentro).
	var ambiences := {}
	GameState.unlocked_zones.assign(["barrio", "plaza", "giron", "floridablanca", "noruega"])
	for z in ["barrio", "plaza", "giron", "floridablanca", "noruega"]:
		GameState.zone_id = z
		Audio.set_location_mood()
		ambiences[z] = Audio.current_ambience
	check(ambiences == {"barrio": "street", "plaza": "market", "giron": "colonial", "floridablanca": "city", "noruega": "harbor"},
		"cada zona tiene su ambiente (calle, mercado, plaza colonial, ciudad y puerto) %s" % [ambiences])
	GameState.zone_id = "barrio"
	GameState.weather = GameState.Weather.RAIN
	Audio.set_location_mood()
	var rain_street := Audio.raining
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "home"
	Audio.set_location_mood()
	check(rain_street and not Audio.raining, "con lluvia, en la calle suena la lluvia encima del ambiente; adentro no")
	check(Audio.current_ambience == "street" and Audio._ambience_db < Audio.AMBIENCE_DB - 5.0,
		"en la casa (y en el local en obra) se oye la calle de afuera, más bajita")
	# Las dos piezas de la zona se turnan dentro del día (al terminar cada vuelta).
	GameState.activity = ""
	GameState.activity_mode = ""
	GameState.zone_id = "plaza"
	GameState.weather = GameState.Weather.SUNNY
	var list := Audio.music_list_for_today()
	Audio.play_music_list(list)
	var start := Audio.current_music
	Audio.next_piece()
	var next := Audio.current_music
	Audio.next_piece()
	check(list.size() == 2 and next == list[1] and start == list[0] and Audio.current_music == list[0],
		"las dos piezas de la zona se turnan dentro del día %s" % [list])
	# Revisión 3: al turnar, la que entra sube mientras la otra baja (sin cortes ni silencio).
	check(Audio.MUSIC_CROSSFADE >= 1.0 and Audio._music_b != null and Audio._music_b.bus == "Music",
		"al turnar las piezas hay un fundido cruzado en el bus de música (dos reproductores)")
	GameState.activity = "casa_esperanza"
	GameState.activity_mode = "home"
	# Al terminar el día suena la música del resumen.
	GameState.day_ended.emit(GameState.get_summary())
	check(Audio.current_music == "resumen", "al terminar el día suena la música del resumen")
	# En las celebraciones la música baja un momento y vuelve.
	Audio.duck(0.1)
	await get_tree().create_timer(0.25).timeout
	var low := Audio._duck.volume_db
	await get_tree().create_timer(1.2).timeout
	check(low < -5.0 and is_equal_approx(Audio._duck.volume_db, 0.0), "al celebrar la música baja un momento y vuelve")
	GameState.new_game()
	Audio.set_rain(false)


## Sonidos que pide el código (Audio.play("nombre"...)) y que no están en audio/sfx.
func _missing_sounds() -> Array:
	var missing := []
	# Revisión 3: también las dos opciones de una condición ("done" if listo else "step"), los que pide
	# audio.gd por dentro (play("fanfare")) y las listas de sonidos (STEP_SOUNDS).
	var calls := RegEx.create_from_string("Audio\\.play\\(")
	var own_calls := RegEx.create_from_string("[^.\\w]play\\(")
	var lists := RegEx.create_from_string("const [A-Z_]*SOUNDS[^=]*=\\s*\\{([^}]*)\\}")
	var names := RegEx.create_from_string("\"([a-z0-9_]+)\"")
	var inner_lists := RegEx.create_from_string("\\[[^\\]]*\\]")
	var folders := ["res://autoload", "res://world", "res://ui", "res://npc", "res://player", "res://systems"]
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		for sub in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(sub))
		for file in DirAccess.get_files_at(folder):
			if not file.ends_with(".gd"):
				continue
			var code := FileAccess.get_file_as_string(folder.path_join(file))
			var parts: Array[String] = []
			for m in calls.search_all(code):
				parts.append(inner_lists.sub(_first_argument(code, m.get_end()), "", true))
			if file == "audio.gd":
				for m in own_calls.search_all(code):
					parts.append(inner_lists.sub(_first_argument(code, m.get_end()), "", true))
			for m in lists.search_all(code):
				parts.append(m.get_string(1))
			for part in parts:
				for n in names.search_all(part):
					var sound := n.get_string(1)
					if not ResourceLoader.exists(Audio.SFX_DIR + sound + ".ogg") and not missing.has(sound):
						missing.append(sound)
	return missing


## El primer argumento de una llamada que empieza en `start` (hasta la primera coma o el paréntesis que cierra,
## fuera de paréntesis, corchetes y textos).
func _first_argument(code: String, start: int) -> String:
	var depth := 0
	var in_text := false
	var i := start
	while i < code.length():
		var c := code[i]
		if in_text:
			if c == "\\":
				i += 1
			elif c == "\"":
				in_text = false
		elif c == "\"":
			in_text = true
		elif c in ["(", "[", "{"]:
			depth += 1
		elif c in [")", "]", "}"]:
			if depth == 0:
				break
			depth -= 1
		elif c == "," and depth == 0:
			break
		i += 1
	return code.substr(start, i - start)


## Las muestras de un .ogg en mono (para medir el sonido en las pruebas).
func _decode_ogg_mono(path: String) -> PackedFloat32Array:
	var stream := AudioStreamOggVorbis.load_from_file(ProjectSettings.globalize_path(path))
	var out := PackedFloat32Array()
	if stream == null:
		return out
	var playback := stream.instantiate_playback()
	playback.start(0.0)
	var frames := int(stream.get_length() * AudioServer.get_mix_rate()) + 64
	var chunk := playback.mix_audio(1.0, frames)
	for f in chunk:
		out.append((f.x + f.y) * 0.5)
	return out


## Qué parte de la energía está cerca de la frecuencia más fuerte (1 = una nota pura; un golpe o ruido, poco).
func _tonal_fraction(x: PackedFloat32Array) -> float:
	if x.size() < 64:
		return 0.0
	var n := mini(x.size(), 2048)
	var best := 0.0
	var total := 0.0
	var powers: Array[float] = []
	for k in range(1, n / 2):
		var re := 0.0
		var im := 0.0
		for i in n:
			var w := 0.5 - 0.5 * cos(TAU * i / n)
			re += x[i] * w * cos(TAU * k * i / n)
			im -= x[i] * w * sin(TAU * k * i / n)
		var pw := re * re + im * im
		powers.append(pw)
		total += pw
		best = maxf(best, pw)
	var peak := powers.find(best)
	var near := 0.0
	for k in range(maxi(0, peak - 3), mini(powers.size(), peak + 4)):
		near += powers[k]
	return near / maxf(total, 1e-12)


# --- Paso 5: ritmo, progresión y balance --------------------------------------------------------

## Las misiones (con las nuevas del Paso 5) están completas y en orden: textos en español e inglés, un orden
## distinto cada una, una meta que el juego sabe contar y lo que piden existe; las metas grandes van en orden de
## precio dentro de cada etapa; y una partida vieja las sigue sin perder las cumplidas.
func _test_missions_pacing() -> void:
	print("-- Fase 12: misiones y precios del Paso 5")
	var problems := []
	var orders := {}
	var stats := ["shop_days", "kg_norway", "days", "best_day_profit", "profit_streak_best", "tools_count"]
	stats.append_array(GameState.LIFETIME_DAY_KEYS)
	for m: GoalData in GameState.missions:
		if orders.has(m.order):
			problems.append("orden repetido %d (%s y %s)" % [m.order, orders[m.order], m.id])
		orders[m.order] = m.id
		for key in [m.title_key, m.description_key]:
			for lang in ["es", "en"]:
				TranslationServer.set_locale(lang)
				if tr(key) == key:
					problems.append("sin texto %s en %s" % [key, lang])
		TranslationServer.set_locale("es")
		if m.target <= 0.0:
			problems.append("meta vacía en " + m.id)
		match m.kind:
			GoalData.Kind.STAT:
				if not stats.has(m.stat) and not m.stat.begins_with("season_fish_"):
					problems.append("estadística desconocida %s en %s" % [m.stat, m.id])
			GoalData.Kind.ZONE:
				if GameState.get_zone(m.target_id) == null or GameState.get_zone(m.target_id).id != m.target_id:
					problems.append("zona desconocida %s en %s" % [m.target_id, m.id])
			GoalData.Kind.LOCAL_OWNED:
				if m.target_id != "" and GameState.get_local(m.target_id) == null:
					problems.append("local desconocido %s en %s" % [m.target_id, m.id])
	check(problems.is_empty() and GameState.missions.size() >= 25, "las %d misiones están completas y en orden %s" % [GameState.missions.size(), problems])
	# Cada línea de los textos tiene sus columnas (una coma sin comillas partía el inglés: "Serve 2,000...").
	var csv := FileAccess.open("res://translations/textos.csv", FileAccess.READ)
	var columns := csv.get_csv_line().size()
	var broken := []
	while not csv.eof_reached():
		var row := csv.get_csv_line()
		if row.size() > 1 and row.size() != columns:
			broken.append(row[0])
	check(broken.is_empty(), "cada texto tiene sus %d columnas (español e inglés) %s" % [columns, broken])
	# Las compras grandes que piden las misiones, en el orden en que se muestran, y lo que cuestan.
	var costs := {}
	for m: GoalData in GameState.missions:
		if m.kind == GoalData.Kind.ZONE:
			costs[m.id] = GameState.get_zone(m.target_id).unlock_cost
		elif m.kind == GoalData.Kind.LOCAL_OWNED and m.target_id != "":
			costs[m.id] = GameState.get_local(m.target_id).price
	check(costs.get("giron", 0.0) < costs.get("home", 0.0) and costs.get("floridablanca", 0.0) < costs.get("home", 0.0)
		and costs.get("second_shop", 0.0) < costs.get("norway", 0.0) and costs.get("norway", 0.0) <= 2000.0,
		"Girón y Floridablanca cuestan menos que la casa, y Noruega es la meta más cara (%s)" % [costs])
	# Después de la casa, primero las compras (hasta Noruega) y al final las metas de estadísticas (clientes,
	# domicilios, días): esas se cumplen solas por el camino. Una meta de estadísticas antes de una compra la
	# tapaba en el resumen de la noche: pedía domicilios mientras la plata para la compra ya estaba (Paso 5,
	# versión 4), o 2.400 clientes mientras se ahorraba para Noruega (revisión del Paso 5).
	# Revisión 2: "Rey del salmón" (vender en Noruega) va justo después del permiso: la noche en que se compraba
	# Noruega el resumen mostraba una meta de contar y no qué hacer allá.
	var ids := GameState.missions.map(func(m: GoalData) -> String: return m.id)
	var tail: Array = GameState.missions.slice(ids.find("home") + 1)
	var first_stat := tail.find_custom(func(m: GoalData) -> bool: return m.kind == GoalData.Kind.STAT)
	var blocking := tail.slice(maxi(first_stat, 0)).filter(func(m: GoalData) -> bool: return m.kind != GoalData.Kind.STAT).map(
		func(m: GoalData) -> String: return m.id)
	check(first_stat > 0 and blocking.is_empty() and tail.size() >= 5 and ids.find("salmon") == ids.find("norway") + 1,
		"después de la casa van las compras, Noruega incluida; enseguida Rey del salmón y después las metas de contar (ninguna tapa una compra) %s" % [blocking])
	check(ids.find("served_400") < ids.find("regulars_1800") and ids.find("regulars_1800") < ids.find("regulars_2400"),
		"las metas de clientes atendidos van de menor a mayor en la lista (400, 1600, 2100)")
	# En el resumen la misión sale como "Misión: <descripción> (<avance>) · premio": una descripción que termina
	# en paréntesis quedaba con dos seguidos, "(en total) (1540/1600)" (revisión 2).
	for m: GoalData in GameState.missions:
		for lang in ["es", "en"]:
			TranslationServer.set_locale(lang)
			if tr(m.description_key).trim_suffix(".").ends_with(")"):
				problems.append("%s en %s termina en paréntesis" % [m.description_key, lang])
	TranslationServer.set_locale("es")
	check(problems.is_empty(), "ninguna descripción de misión termina en paréntesis (en el resumen quedaban dos seguidos) %s" % [problems])
	# "Local impecable" depende de cuándo llega el inspector (del día 22 al 55 en las corridas del robot): antes de
	# la casa tapaba en el resumen las compras que seguían. Va al final, con las otras metas de contar.
	check(ids.find("inspections") > ids.find("norway"), "Local impecable (3 inspecciones) va al final, después de Noruega")
	# Una partida vieja (con misiones de antes cumplidas) las conserva y sigue con la primera que falta.
	GameState.new_game()
	GameState.missions_done.assign(["first_sales", "reputation_3", "first_tool", "napas", "plaza", "first_local"])
	var data := GameState.to_save_dict()
	GameState.new_game()
	GameState.from_save_dict(data)
	check(GameState.missions_done.size() == 6 and GameState.next_mission() != null and GameState.next_mission().id == "regulars",
		"una partida vieja conserva sus misiones y sigue con la primera que falta (%s)" % [GameState.next_mission().id if GameState.next_mission() else "ninguna"])
	GameState.new_game()


## Paso 5, revisión: comprar lo que pide una misión y venderlo enseguida no deja ganancia (D-072); un local
## vendido cuenta para la misión que lo pedía (una partida vieja no se queda trabada); y el resumen de la noche
## dice qué pide la misión y cuánto cuesta, no solo su nombre.
func _test_mission_purchases() -> void:
	GameState.new_game()
	var profits := {}
	for m: GoalData in GameState.missions:
		if m.kind == GoalData.Kind.LOCAL_OWNED and m.target_id != "" and GameState.get_local(m.target_id).condition == "ready":
			var l := GameState.get_local(m.target_id)
			profits[m.id] = m.reward + GameState.sale_value(l.id) - l.price
	check(profits.size() >= 2 and profits.values().all(func(v: float) -> bool: return v <= 0.001),
		"comprar lo que pide una misión y venderlo enseguida no deja ganancia %s" % [profits])
	var second: GoalData = GameState.missions.filter(func(m: GoalData) -> bool: return m.id == "second_shop")[0]
	check(GameState.goal_progress(second)[0] < 1.0, "en una partida nueva el local de la plaza no cuenta")
	var p := GameState.get_property("local_plaza")
	p["sold"] = true
	p["completed"] = true
	check(GameState.goal_progress(second)[0] >= 1.0, "un local vendido cuenta para la misión que lo pedía (no se traba)")
	var norway: GoalData = GameState.missions.filter(func(m: GoalData) -> bool: return m.id == "norway")[0]
	var line := DaySummary.mission_line(norway)
	var task := Settings.key_text(tr(norway.description_key)).trim_suffix(".")
	check(line.contains(task) and line.contains(GameState.format_money(GameState.get_zone("noruega").unlock_cost))
		and line.contains(GameState.format_money(norway.reward)), "el resumen dice qué pide la misión y cuánto cuesta (%s)" % line)
	var first: GoalData = GameState.missions[0]
	check(DaySummary.mission_line(first).contains(GameState.goal_progress_text(first)),
		"una misión de contar muestra cómo va (%s)" % DaySummary.mission_line(first))
	# Revisión 2: la reputación que pide la compra, si todavía no la tiene (juntaba la plata y el mapa no lo
	# dejaba comprar), y el precio de "Su propio local", que no pide uno en especial.
	var needed := GameState.get_zone("noruega").unlock_reputation
	GameState.reputation = needed - 0.2
	line = DaySummary.mission_line(norway)
	check(line.contains(tr("SUMMARY_MISSION_NEEDS_REPUTATION") % [GameState.format_money(GameState.get_zone("noruega").unlock_cost), needed]),
		"sin la reputación de Noruega, el resumen dice cuánta pide (%s)" % line)
	GameState.reputation = needed
	line = DaySummary.mission_line(norway)
	check(not line.contains(tr("SUMMARY_MISSION_NEEDS_REPUTATION") % [GameState.format_money(GameState.get_zone("noruega").unlock_cost), needed])
		and line.contains(GameState.format_money(GameState.get_zone("noruega").unlock_cost)), "con la reputación, solo el precio (%s)" % line)
	GameState.new_game()
	var own: GoalData = GameState.missions.filter(func(m: GoalData) -> bool: return m.id == "first_local")[0]
	line = DaySummary.mission_line(own)
	check(line.contains(tr("SUMMARY_PRICE_FROM") % GameState.format_money(GameState.get_local("local_esperanza").price)) and not line.contains("0/1"),
		"Su propio local dice desde cuánto cuesta un local (%s)" % line)
	GameState.new_game()
	_test_many_goals_at_once()


## Paso 5, revisión 2: muchas misiones o logros cumplidos de una vez (una partida vieja que cumple de golpe las
## misiones nuevas) se avisan juntos: la fila de avisos guarda 6 y se perdían los demás.
func _test_many_goals_at_once() -> void:
	var notices: Array[String] = []
	var listen := func(text: String) -> void: notices.append(text)
	GameState.notify.connect(listen)
	var nine: Array[GoalData] = []
	nine.assign(GameState.missions.slice(0, 9))
	GameState._report_goals(nine, false)
	var rest_rewards := 0.0
	for i in range(GameState.GOAL_NOTICES_AT_ONCE, 9):
		rest_rewards += nine[i].reward
	check(notices.size() == 3 and notices[0] == tr("MISSION_DONE") % [tr(nine[0].title_key), GameState.format_money(nine[0].reward)]
		and notices[2] == tr("MISSIONS_DONE_MORE") % [9 - GameState.GOAL_NOTICES_AT_ONCE, GameState.format_money(rest_rewards)],
		"9 misiones de una vez: las primeras con su aviso y las demás juntas, con sus premios %s" % [notices])
	notices.clear()
	var three: Array[GoalData] = []
	three.assign(GameState.missions.slice(0, 3))
	GameState._report_goals(three, false)
	check(notices.size() == 3 and notices[2] == tr("MISSION_DONE") % [tr(three[2].title_key), GameState.format_money(three[2].reward)],
		"3 misiones de una vez: cada una con su aviso %s" % [notices])
	notices.clear()
	var five: Array[GoalData] = []
	five.assign(GameState.achievements.slice(0, 5))
	GameState._report_goals(five, true)
	check(notices.size() == 3 and notices[2] == tr("ACHIEVEMENTS_UNLOCKED_MORE") % (5 - GameState.GOAL_NOTICES_AT_ONCE),
		"5 logros de una vez: los primeros con su aviso y los demás juntos %s" % [notices])
	# Una partida vieja que ya hizo mucho: lo que cumple de una vez cabe en la fila de avisos.
	notices.clear()
	GameState.lifetime = {"fish_sold": 2000, "served": 2200, "napas": 60, "shop_days": 40, "deliveries": 120,
		"assistant_served": 300, "inspections_passed": 4}
	GameState.reputation = 4.0
	var before := GameState.missions_done.size()
	# Sin logros (quick_test): se guardan aparte de la partida y las pruebas que siguen empiezan sin ellos.
	var was_quick := GameState.quick_test
	GameState.quick_test = true
	GameState.check_goals()
	GameState.quick_test = was_quick
	check(GameState.missions_done.size() - before >= 8 and notices.size() <= 6,
		"%d misiones cumplidas de una vez caben en la fila de avisos (%d avisos)" % [GameState.missions_done.size() - before, notices.size()])
	GameState.notify.disconnect(listen)
	GameState.new_game()
	GameState.new_game()


# --- Paso 6: variedad ----------------------------------------------------------------------------

## Las temporadas cambian cómo se juega (quién llega, cuánto pide, qué eventos pasan); la quincena es un día
## de pago, y si cae con una fiesta gana la fiesta; los clientes nuevos están en las zonas con sus textos.
func _test_season_variety() -> void:
	print("-- Fase 12: variedad (temporadas, quincena y clientes nuevos)")
	GameState.new_game()
	var quincena := -1
	var both := -1
	var santa := -1
	for d in range(1, 200):
		var ids := GameState.seasons.filter(func(s: SeasonData) -> bool: return s.region == "colombia" and s.is_active_on(d)).map(
			func(s: SeasonData) -> String: return s.id)
		if ids == ["quincena"] and quincena == -1:
			quincena = d
		if ids.has("quincena") and ids.size() > 1 and both == -1:
			both = d
		if ids.has("semana_santa") and santa == -1:
			santa = d
	var on_both := GameState.active_season(both, "colombia")
	check(quincena > 0 and GameState.active_season(quincena, "colombia").id == "quincena" and both > 0 and on_both.id != "quincena",
		"la quincena es un día de pago cada 15 días, y si cae con una fiesta gana la fiesta (día %d: %s)" % [both, on_both.id if on_both else "-"])
	check(tr("SEASON_QUINCENA") != "SEASON_QUINCENA" and tr("SEASON_QUINCENA_DESC") != "SEASON_QUINCENA_DESC", "la quincena tiene su nombre y su explicación")
	# Clientes nuevos con su nombre y en las zonas.
	var missing := []
	for id in ["sancocho", "chef", "semanal"]:
		var t := GameState.get_customer_type(id)
		if t == null or tr(t.name_key) == t.name_key:
			missing.append(id)
	check(missing.is_empty() and float(GameState.get_zone("barrio").customer_weights.get("sancocho", 0.0)) > 0.0
		and float(GameState.get_zone("floridablanca").customer_weights.get("chef", 0.0)) > 0.0,
		"hay clientes con pedidos distintos (señora del sancocho, chef, mercado de la semana) en las zonas %s" % [missing])
	# En Semana Santa llegan más familias que compran para la semana, y cada cliente pide un poco más.
	var spawner := CustomerSpawner.new()
	GameState.zone_id = "barrio"
	var share := func(day: int) -> float:
		GameState.day = day
		var hits := 0
		for i in 3000:
			if spawner.pick_customer_type().id in ["semanal", "sancocho"]:
				hits += 1
		return hits / 3000.0
	var plain := 3
	var normal_share: float = share.call(plain)
	var santa_share: float = share.call(santa)
	GameState.day = santa
	var bonus := GameState.season_quantity_bonus()
	GameState.day = plain
	check(santa_share > normal_share * 1.8 and bonus == 1 and GameState.season_quantity_bonus() == 0,
		"en Semana Santa llegan más familias (%.0f %% contra %.0f %%) y piden un pescado más" % [santa_share * 100, normal_share * 100])
	# El regateador no pide uno más: así en Semana Santa sigue regateando y pidiendo la ñapa (revisión del Paso 6).
	GameState.day = santa
	var extra_habitual := CustomerSpawner.season_extra(GameState.get_customer_type("habitual"))
	var extra_haggler := CustomerSpawner.season_extra(GameState.get_customer_type("regateador"))
	var extra_influencer := CustomerSpawner.season_extra(GameState.get_customer_type("influencer"))
	GameState.day = plain
	check(extra_habitual == 1 and extra_haggler == 0 and extra_influencer == 0,
		"en Semana Santa el regateador y la influenciadora siguen pidiendo uno (regateo y ñapa toda la semana)")
	spawner.free()
	# Cada cliente se reconoce por cómo se ve, no solo por el nombre del globo (revisión del Paso 6).
	var plain_looks := []
	for t in GameState.customer_types:
		if NpcVisuals.Look.random(t.id).extras.is_empty():
			plain_looks.append(t.id)
	var sancocho_look := NpcVisuals.Look.random("sancocho")
	var chef_look := NpcVisuals.Look.random("chef")
	# El chef y el restaurantero llevan chaqueta de cocina y gorro: la del chef es negra (el color del tipo)
	# y la del restaurantero blanca, para no confundirlos de lejos (revisión del Paso 6, ronda 2).
	var chef_jacket := GameState.get_customer_type("chef").color.get_luminance()
	var owner_jacket := GameState.get_customer_type("restaurantero").color.get_luminance()
	check(plain_looks.is_empty() and sancocho_look.extras.has("apron") and not sancocho_look.extras.has("market_bag")
		and chef_look.extras.has("chef_jacket") and chef_jacket < 0.35 and owner_jacket > 0.75
		and chef_look.apron_color.get_luminance() > 0.75
		and NpcVisuals.Look.random("semanal").extras.has("market_bag"),
		"cada tipo de cliente tiene su ropa: delantal la del sancocho, chaqueta negra y delantal blanco el chef (el restaurantero va de blanco), bolsa el del mercado (sin ropa propia: %s)" % [plain_looks])
	# En la Feria hay más ladrones (la ciudad está llena de gente).
	var feria := -1
	for d in range(1, 120):
		var s := GameState.active_season(d, "colombia")
		if s and s.id == "feria_bucaramanga":
			feria = d
			break
	var thieves := func(day: int) -> int:
		GameState.day = day
		var n := 0
		for i in 2000:
			if GameState._roll_street_events().any(func(e: Dictionary) -> bool: return e.type == "thief"):
				n += 1
		return n
	var normal_thieves: int = thieves.call(plain)
	var feria_thieves: int = thieves.call(feria)
	check(feria_thieves > normal_thieves * 1.6, "en la Feria hay más ladrones (%d contra %d de 2000 días)" % [feria_thieves, normal_thieves])
	GameState.new_game()


## En Semana Santa cada cliente pide uno más, pero si no alcanza lleva lo que pensaba llevar: antes bajaba a uno,
## y con la carretilla variada el mercado de la semana compraba menos que un día normal (revisión del Paso 6, ronda 2).
func _test_holy_week_usual_quantity() -> void:
	print("-- Fase 12: en Semana Santa, si no alcanza para el de más, lleva lo de siempre")
	GameState.new_game()
	var santa := -1
	for d in range(1, 200):
		var season := GameState.active_season(d, "colombia")
		if season and season.id == "semana_santa":
			santa = d
			break
	GameState.day = santa
	var site: Node = await _open_site()
	var spawner: CustomerSpawner = site.spawner
	spawner.auto_spawn = false
	spawner.clear_all()
	# Dos pescados frescos de cada especie de la zona, baratos (nadie se va por el precio).
	var species := GameState.get_zone_species()
	for s in species:
		GameState.set_sell_price(s.id, GameState.get_reference_price(s.id) * 0.5)
		for i in 2:
			site.cart.store_fish(FishItem.create(s, 0.5, 95.0))
	var stocked := species.all(func(s: FishSpecies) -> bool: return site.cart.stock_of(s.id) == 2)
	var counts := {}
	for i in 40:
		var c := spawner.spawn_passerby(true, "semanal")
		spawner.on_customer_decide(c)
		if spawner.queue.has(c):
			counts[c.quantity] = int(counts.get(c.quantity, 0)) + 1
			spawner.queue.erase(c)
		spawner.customers.erase(c)
		c.queue_free()
	# Pide 2 o 3 y en Semana Santa 3 o 4: no hay 3 de nada, así que el que pensaba llevar 2 lleva 2.
	check(stocked and int(counts.get(2, 0)) >= 10 and not counts.has(3) and not counts.has(4),
		"en Semana Santa, con 2 de cada especie, el mercado de la semana lleva sus 2 en vez de bajar a uno (%s)" % [counts])
	await _close_site(site)
	GameState.new_game()


## En la pescadería también llegan la organizadora de un matrimonio y la influenciadora (y nada de la calle,
## como el ladrón); el pedido del matrimonio dice que el pescado que falte se pide por el teléfono.
func _test_shop_events() -> void:
	print("-- Fase 12: eventos en la pescadería")
	GameState.new_game()
	GameState.money = 3000.0
	GameState.reputation = 5.0
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
		{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.5, "rot": 0}]
	GameState.day = 12
	var kinds := {}
	for i in 300:
		for e: Dictionary in GameState._roll_shop_events():
			kinds[e.type] = true
	check(kinds.keys().all(func(k: String) -> bool: return k in ["wedding", "influencer"]) and kinds.has("wedding") and kinds.has("influencer"),
		"en la pescadería pueden llegar el matrimonio y la influenciadora (y nada de la calle) %s" % [kinds.keys()])
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
	var site: RenovationSite = await _open_site()
	site.shop.auto_spawn = false
	for s in GameState.get_zone_species():
		site.shop_stock.buy_fish(s)
	var planner: Customer = site.shop_events.fire("wedding")
	# Entra, mira las vitrinas un momento (1,5 a 3,5 s) y hace la fila.
	for i in 600:
		await get_tree().physics_frame
		if planner == null or site.shop.queue.has(planner):
			break
	check(site.shop_events != null and planner != null and site.shop.queue.has(planner) and planner.quantity >= 2,
		"en la pescadería la organizadora del matrimonio hace la fila con su pedido de varios pescados")
	check(tr("WEDDING_ORDER_SHOP").contains("teléfono"),
		"el pedido del matrimonio en la pescadería dice que lo que falte se pide por el teléfono")
	await _close_site(site)
	GameState.new_game()
