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
	_test_factory_prices_rarely_expensive()
	_test_mission_purchases()
	# Paso 6: variedad.
	_test_season_variety()
	await _test_holy_week_usual_quantity()
	await _test_shop_events()
	# Paso 7: comodidad.
	await _test_day_end_autosave()
	await _test_build_undo_and_keys()
	await _test_repeat_order()
	await _test_assistant_orders()
	await _test_assistant_keeps_queue_fish()
	await _test_menus_keys_and_pad()
	await _test_big_text_scrolls_to_focus()
	await _test_board_rows_with_pad()
	# Paso 8: accesibilidad e idiomas.
	_test_accessibility_settings()
	await _test_access_page()
	await _test_colorblind_and_motion()
	await _test_colorblind_menus()
	await _test_pad_sensitivity()
	await _test_captions()
	await _test_english_fits_deck()
	_test_steam_deck_basics()
	_test_map_lots_clear_of_names()
	await _test_summary_width_140()
	# Paso 9: kit de pruebas con jugadores.
	await _test_session_log_consent()
	await _test_session_log_contents()
	await _test_bug_report()
	_test_no_network()
	_test_export_settings()
	# Paso 10: preparar el lanzamiento.
	await _test_demo_end()
	_test_demo_save_full_game()
	await _test_demo_last_day_saved()
	await _test_demo_locked_lots()
	_test_export_without_builds()
	_test_steam_store_page()
	_test_achievements_and_cloud_doc()
	# Modo moderador (pedido después del Paso 11).
	await _test_moderator()
	SaveGame.newer_version_loaded = 0
	GameState.new_game()


## Modo moderador (pedido después del Paso 11): dinero infinito, cualquier día y lugar, el clima y todo abierto;
## nada se guarda ni cuenta para los logros; el panel cabe en la Steam Deck al 120 % en los dos idiomas.
func _test_moderator() -> void:
	print("-- Fase 12: modo moderador")
	check(Moderator.is_available(), "en el editor (versión de depuración) se ofrece el modo moderador")
	GameState.demo_override = true
	check(not Moderator.is_available(), "en la demo no se ofrece (abriría lo que la demo no tiene)")
	GameState.demo_override = false
	GameState.game_active = false
	GameState.new_game()
	GameState.money = 123.0
	SaveGame.save()
	GameState.check_goals()
	var saves_before := _saves_snapshot()
	check(saves_before.values().any(func(h: String) -> bool: return h != ""), "hay una partida del jugador guardada para comparar")
	var achievements_before := GameState.achievements_unlocked.duplicate()
	GameState.game_active = false
	GameState.new_game()
	Moderator.apply(0, 15, 2, 5.0, true, true)
	check(GameState.moderator and GameState.quick_test and GameState.day == 15 and GameState.weather == GameState.Weather.RAIN
		and GameState.zone_id == "barrio" and GameState.activity == "" and is_equal_approx(GameState.reputation, 5.0),
		"entra al barrio el día 15, con lluvia y reputación 5, como moderador (sin guardar)")
	var season := GameState.active_season()
	check(season != null and season.id == "feria_bucaramanga", "el día 15 es la Feria de Bucaramanga (%s)" % [season.id if season else "ninguna"])
	check(GameState.tutorial.values().all(func(done: bool) -> bool: return done) and GameState.prices_reviewed,
		"después del día 1 no sale la guía del primer día")
	var best_tools := true
	for c in ToolData.Category.values():
		for t in GameState.tools:
			if t.category == c and t.level > GameState.get_tool_level(c):
				best_tools = false
	check(GameState.zones.all(func(z: ZoneData) -> bool: return GameState.unlocked_zones.has(z.id))
		and GameState.locals.all(func(l: LocalData) -> bool: return GameState.owns_local(l.id)) and best_tools,
		"todo abierto: las cinco zonas, los locales y la casa, y las mejores herramientas")
	check(GameState.spend(5000.0, "materials") and GameState.money >= GameState.MODERATOR_MONEY
		and GameState.can_afford(1000000.0), "con dinero infinito se compra lo que sea y la plata no baja (%s)" % GameState.format_money(GameState.money))
	GameState.lifetime["fish_sold"] = 100000
	GameState.lifetime["served"] = 100000
	GameState.check_goals()
	check(GameState.achievements_unlocked == achievements_before, "no cuenta para los logros")
	check(RenovationSite.photo_dir() == RenovationSite.TEST_PHOTO_DIR and RenovationSite.photo_dir() != RenovationSite.PHOTO_DIR,
		"las fotos de las obras del moderador van a otra carpeta (no pisan las del jugador)")
	Moderator.apply(6, 3, 0, 5.0, true, false)
	check(GameState.is_shop_open() and GameState.activity == "local_esperanza" and GameState.shop_readiness("local_esperanza").ready,
		"la pescadería del barrio abre amoblada")
	var shop_site: Node = load(GameState.get_location_scene_path()).instantiate()
	shop_site.set("change_scene_on_zone_change", false)
	shop_site.set("autosave", false)
	add_child(shop_site)
	for i in 3:
		await get_tree().process_frame
	var undone: Array = shop_site.objects.filter(func(o: RenoObject) -> bool: return not o.done)
	check(not shop_site.objects.is_empty() and undone.is_empty(), "la pescadería abierta del moderador se ve terminada (sin vidrios rotos, basura ni manchas: %d sin hacer)" % undone.size())
	var walls: Array = shop_site.objects.filter(func(o: RenoObject) -> bool: return o is RenoPaintPanel)
	check(not walls.is_empty() and walls.all(func(w: RenoPaintPanel) -> bool: return w.color_index != -1),
		"y con las paredes pintadas (revisión ronda 2: %d paredes)" % walls.size())
	await _close_site(shop_site)
	Moderator.apply(5, 3, 0, 5.0, true, false)
	check(GameState.activity_mode == "renovate" and not bool(GameState.get_property("local_esperanza").completed)
		and GameState.get_placed_furniture("local_esperanza").is_empty(), "el local del barrio vuelve a estar en obra")
	Moderator.apply(7, 3, 0, 5.0, true, false)
	check(GameState.activity == "local_plaza" and GameState.activity_mode == "renovate" and bool(GameState.get_property("local_plaza").completed)
		and GameState.zone_id == "plaza", "el local de la plaza, listo para amoblar")
	Moderator.apply(8, 3, 0, 5.0, true, false)
	check(GameState.activity == "casa_esperanza" and GameState.activity_mode == "home" and GameState.home_has_bed("casa_esperanza"),
		"la casa, con su cama")
	Moderator.apply(0, 1, 0, 5.0, true, false)
	check(not bool(GameState.tutorial.get("bought", true)) and not GameState.prices_reviewed, "el día 1 se ve con la guía del primer día")
	Moderator.apply(4, 8, 1, 5.0, true, false)
	var skrei := GameState.active_season()
	check(GameState.zone_id == "noruega" and skrei != null and skrei.id == "skrei" and GameState.weather == GameState.Weather.CLOUDY,
		"Noruega el día 8, nublado: el skrei")
	# En la calle, con el guardado de cada noche encendido: los eventos pasan y nada se guarda.
	Moderator.apply(0, 2, 0, 5.0, true, true)
	var site: Node = load(GameState.get_location_scene_path()).instantiate()
	site.set("change_scene_on_zone_change", false)
	add_child(site)
	for i in 3:
		await get_tree().process_frame
	var morning := str(site.hud._toast_current.get("text", ""))
	check(morning.contains(tr("MOD_DAY_NOTE")), "el aviso de la mañana dice que es el modo moderador y que nada se guarda")
	var pause := site.get_node_or_null("PauseMenu")
	check(pause != null and pause.find_child("ModeratorButton", true, false) != null and pause.moderator_panel != null,
		"en la pausa está el botón del modo moderador")
	check(Moderator.events_here().size() == 6 and Moderator.trigger_event("rival"), "en la calle se pueden hacer pasar los seis eventos")
	for i in 3:
		await get_tree().process_frame
	check(site.find_child("RivalStall", true, false) != null, "el evento pasa ahora (aparece el otro vendedor)")
	# F8 en el modo moderador: dice que es el modo moderador y no copia la partida del jugador (revisión ronda 2).
	var report := SessionLog.save_report()
	var version_text := FileAccess.get_file_as_string(report + "/version.txt") if report != "" else ""
	check(report != "" and FileAccess.file_exists(SaveGame.path) and not FileAccess.file_exists(report + "/partida.json")
		and version_text.contains("Modo moderador"), "F8 en el modo moderador lo dice y no copia la partida del jugador")
	var hour := GameState.time_minutes
	Moderator.advance_hours(1.0)
	check(GameState.time_minutes >= hour + 59.0, "una hora más adelanta el reloj")
	pause.open()
	pause.call("_open_moderator")
	await get_tree().process_frame
	(pause.moderator_panel.find_child("EndDay", true, false) as Button).pressed.emit()
	for i in 3:
		await get_tree().process_frame
	check(not GameState.day_running and (site.menus["summary"] as Control).visible and get_tree().paused and not pause.visible,
		"terminar el día desde el panel deja el resumen con el juego en pausa (antes el juego seguía andando detrás)")
	site.start_next_day("")
	for i in 3:
		await get_tree().process_frame
	check(GameState.day == 3 and _saves_snapshot() == saves_before, "nada se guarda: las partidas y los logros del jugador quedan iguales")
	# El panel cabe en la Steam Deck al 120 %, en el menú principal y en la pausa, en español e inglés.
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	root.content_scale_factor = 1.2
	var cut: Array[String] = []
	for loc in ["es", "en"]:
		TranslationServer.set_locale(loc)
		for in_game in [false, true]:
			var panel := ModeratorPanel.new()
			panel.in_game = in_game
			add_child(panel)
			panel.visible = true
			await _expect_fits(panel, "modo moderador %s%s" % [loc, " (pausa)" if in_game else ""], cut)
			if in_game and panel.find_children("Event_*", "Button", true, false).size() != 6:
				cut.append("pausa: faltan eventos")
			if in_game:
				# Izquierda y derecha recorren los eventos de su fila sin saltar a otra (revisión ronda 2).
				var events: Array = panel.find_children("Event_*", "Button", true, false)
				for i in events.size():
					var b := events[i] as Button
					var left := b.get_node_or_null(b.focus_neighbor_left)
					var right := b.get_node_or_null(b.focus_neighbor_right)
					if left == null or right == null or (left != b and left != events[i - 1]) \
							or (right != b and (i + 1 >= events.size() or right != events[i + 1])):
						cut.append("eventos: el foco del %d salta de fila" % i)
			else:
				# Los lugares cambian de idioma al volver a abrir el panel (revisión ronda 2).
				var place := panel.find_child("Place", true, false) as OptionButton
				var before := place.get_item_text(0)
				TranslationServer.set_locale("en" if loc == "es" else "es")
				panel.visible = false
				panel.visible = true
				if place.get_item_text(0) != Moderator.place_name(0) or place.get_item_text(0) == before:
					cut.append("los lugares no cambian de idioma (%s, %s)" % [before, place.get_item_text(0)])
				TranslationServer.set_locale(loc)
			panel.queue_free()
	TranslationServer.set_locale("es")
	root.size = old_size
	root.content_scale_factor = old_scale
	check(cut.is_empty(), "el panel del moderador cabe en la Steam Deck al 120 %%, con todos los eventos, en los dos idiomas %s" % [cut])
	await _close_site(site)
	var no_mod: Array[String] = []
	for key in ["MENU_MODERATOR", "MOD_TITLE", "MOD_INTRO", "MOD_DAY_VALUE", "MOD_EVENT", "MOD_DAY_NOTE", "MOD_NO_SAVE",
			"MOD_PLACE_RENOVATE", "MOD_PLACE_FURNISH", "MOD_PLACE_SHOP"] + Moderator.EVENT_KEYS.values():
		for loc in ["es", "en"]:
			TranslationServer.set_locale(loc)
			if tr(key) == key:
				no_mod.append("%s (%s)" % [key, loc])
	TranslationServer.set_locale("es")
	check(no_mod.is_empty(), "los textos del modo moderador están en español e inglés %s" % [no_mod])
	# Una partida nueva (o cargar una) sale del modo moderador; el menú principal lo ofrece en una esquina, sin
	# cambiar la columna de botones.
	GameState.new_game()
	check(not GameState.moderator and not GameState.quick_test and not GameState.moderator_infinite_money
		and RenovationSite.photo_dir() == RenovationSite.PHOTO_DIR, "una partida nueva sale del modo moderador (y sus fotos vuelven a su carpeta)")
	var menu: Node = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	for i in 3:
		await get_tree().process_frame
	var corner := menu.get("moderator_button") as Button
	check(corner != null and not menu._menu_root.is_ancestor_of(corner), "el menú principal ofrece el modo moderador en una esquina")
	if corner:
		# Con otra página encima (Opciones), el botón no se ve ni se alcanza con Tab (revisión ronda 2).
		menu._open_options()
		await get_tree().process_frame
		menu.open_moderator()
		check(not corner.visible and not menu.moderator_panel.visible, "con Opciones abierta el botón del moderador no está ni abre el panel debajo")
		menu._close_options()
		await get_tree().process_frame
		check(corner.visible, "al volver de Opciones el botón vuelve")
	if corner:
		var quit: Button = menu._quit_button
		quit.grab_focus()
		var down := InputEventAction.new()
		down.action = "ui_down"
		down.pressed = true
		get_viewport().push_input(down)
		var up := down.duplicate() as InputEventAction
		up.pressed = false
		get_viewport().push_input(up)
		check(get_viewport().gui_get_focus_owner() == corner, "con el mando o las flechas, abajo desde \"Salir\" llega al botón del moderador")
	if corner:
		menu.open_moderator()
		await get_tree().process_frame
		check(menu.moderator_panel.visible and not menu._menu_root.visible, "el botón abre el panel del moderador")
		menu.moderator_panel.closed.emit()
		await get_tree().process_frame
		check(menu._menu_root.visible and not menu.moderator_panel.visible, "Volver regresa al menú principal")
	menu.queue_free()
	await get_tree().process_frame
	GameState.new_game()


## Lo que hay guardado del jugador (la partida, cada ranura con su copia y su temporal, y los logros): ruta →
## huella del contenido ("" si no existe). Usa las rutas que de verdad se usan (en las pruebas, las del corredor).
func _saves_snapshot() -> Dictionary:
	var paths: Array[String] = [SaveGame.path, SaveGame.backup_path(), SaveGame.temp_path(), GameState.achievements_path,
		GameState.achievements_path + ".tmp"]
	for n in range(1, SaveGame.SLOTS + 1):
		var slot := SaveGame.path_for_slot(n)
		paths.append_array([slot, slot + ".bak", slot + ".tmp"])
	var out := {}
	for p in paths:
		out[p] = FileAccess.get_md5(p) if FileAccess.file_exists(p) else ""
	return out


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
	# Local en renovación y pescadería: tablero de tareas y empleados; los dos últimos también en inglés (más largo).
	var old_locale := TranslationServer.get_locale()
	for mode_lang: String in ["renovate", "renovate_done", "shop", "renovate_done:en", "shop:en"]:
		var mode := mode_lang.get_slice(":", 0)
		var lang := mode_lang.get_slice(":", 1) if mode_lang.contains(":") else old_locale
		TranslationServer.set_locale(lang)
		GameState.new_game()
		var p := GameState.get_property("local_esperanza")
		p["owned"] = true
		p["completed"] = mode != "renovate"
		if mode == "shop":
			p["furniture"] = [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
				{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.5, "rot": 0}]
		GameState.activity = "local_esperanza"
		GameState.activity_mode = "shop" if mode == "shop" else "renovate"
		if mode == "shop":
			# Con los tres empleados (el ayudante contratado muestra sus órdenes en su fila).
			GameState.reputation = 5.0
			GameState.money = 1000.0
			for e: String in ["aseador", "ayudante", "repartidor"]:
				GameState.hire_employee(e)
		site = await _open_site()
		for key: String in (["staff", "wholesale"] if mode == "shop" else ["reno_board", "staff"]):
			site.open_menu(key)
			await _expect_fits(site.menus[key], "%s (%s, %s)" % [key, mode, lang], cut)
		await _close_site(site)
	TranslationServer.set_locale(old_locale)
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
	menu._options._access.visible = true
	await _expect_fits(menu._options._access, "accesibilidad", cut)
	menu._options._access.visible = false
	menu._close_options()
	menu._open_credits()
	await _expect_fits(menu, "créditos", cut)
	menu.queue_free()
	root.size = old_size
	root.content_scale_factor = old_scale
	get_tree().paused = false
	check(cut.is_empty(), "en 1280×800 con el texto al 120 %% todo cabe en la pantalla %s" % [cut])
	GameState.new_game()


## Con el texto al 140 % en la Steam Deck los menús largos no caben: con el mando o el teclado, el panel se
## desplaza solo hasta el botón enfocado (pendiente del Paso 1, resuelto en el Paso 7).
func _test_big_text_scrolls_to_focus() -> void:
	print("-- Fase 12: con el texto al 140 % los menús largos se desplazan hasta lo enfocado")
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	root.content_scale_factor = 1.4
	GameState.new_game()
	GameState.unlocked_zones.assign(["barrio", "plaza"])
	var site: Node = await _open_site()
	var hidden: Array[String] = []
	site.menus["summary"].show_summary(GameState.get_summary())
	for key: String in ["summary", "tools", "wholesale"]:
		if key != "summary":
			site.open_menu(key)
		var menu: Control = site.menus[key]
		for i in 3:
			await get_tree().process_frame
		var buttons: Array = menu.find_children("*", "Button", true, false).filter(
			func(b: Button) -> bool: return b.is_visible_in_tree() and not b.disabled and b.focus_mode != Control.FOCUS_NONE)
		if buttons.is_empty():
			continue
		var last := buttons.back() as Button
		last.grab_focus()
		for i in 3:
			await get_tree().process_frame
		if not root.get_visible_rect().grow(1.0).encloses(last.get_global_rect()):
			hidden.append("%s: %s" % [key, last.get_global_rect()])
		(menu as GameMenu).close()
		await get_tree().process_frame
	await _close_site(site)
	root.size = old_size
	root.content_scale_factor = old_scale
	get_tree().paused = false
	check(hidden.is_empty(), "al enfocar el último botón del resumen, la ferretería y el mayorista, queda a la vista %s" % [hidden])
	GameState.new_game()


## En el tablero del local terminado, si los botones van en dos filas, izquierda y derecha no saltan de una
## fila a otra con el mando (pendiente del Paso 1, resuelto en el Paso 7).
func _test_board_rows_with_pad() -> void:
	print("-- Fase 12: tablero de dos filas con el mando")
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	root.content_scale_factor = 1.2
	GameState.new_game()
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "renovate"
	var site: Node = await _open_site()
	site.open_menu("reno_board")
	for i in 4:
		await get_tree().process_frame
	var board = site.menus["reno_board"]
	var shown: Array = board._row.get_children().filter(func(b: Control) -> bool: return b.visible)
	var rows := {}
	for b: Control in shown:
		rows[roundi(b.position.y)] = true
	var ok := true
	for i in shown.size():
		var b := shown[i] as Control
		var right := b.get_node_or_null(b.focus_neighbor_right) as Control
		var left := b.get_node_or_null(b.focus_neighbor_left) as Control
		for n: Control in [left, right]:
			if n == null or absf(n.position.y - b.position.y) > 4.0:
				ok = false
	board.close()
	await _close_site(site)
	root.size = old_size
	root.content_scale_factor = old_scale
	get_tree().paused = false
	# Revisión del montaje: la prueba tiene que ver de verdad dos filas (si los botones cupieran en una, no probaría nada).
	check(ok and rows.size() >= 2, "izquierda y derecha se quedan en su fila (%d botones en %d filas)" % [shown.size(), rows.size()])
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
		for clipped in _clipped_texts(panel):
			cut.append("%s: texto cortado %s" % [what, clipped])
		if node is GameMenu:
			(node as GameMenu).close()


## Botones y etiquetas que recortan su texto (clip_text o "…") y no les cabe (Paso 8: nada cortado
## por ser más largo en inglés).
func _clipped_texts(root: Node) -> Array[String]:
	var out: Array[String] = []
	for node in root.find_children("*", "Control", true, false):
		var c := node as Control
		if not c.is_visible_in_tree():
			continue
		var text := ""
		var room := c.size.x
		if c is Button:
			var b := c as Button
			if not b.clip_text and b.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING:
				continue
			text = tr(b.text)
			if c is OptionButton:
				var ob := c as OptionButton
				text = tr(ob.get_item_text(ob.selected)) if ob.selected >= 0 else ""
				room -= ob.get_theme_icon("arrow").get_width() + ob.get_theme_constant("arrow_margin")
			room -= b.get_theme_stylebox("normal").get_minimum_size().x
			if b.icon:
				room -= b.icon.get_width() + b.get_theme_constant("h_separation")
		elif c is Label:
			var l := c as Label
			if l.autowrap_mode != TextServer.AUTOWRAP_OFF or (not l.clip_text and l.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING):
				continue
			text = l.text if l.auto_translate_mode == Node.AUTO_TRANSLATE_MODE_DISABLED else tr(l.text)
		else:
			continue
		if text == "":
			continue
		var font := c.get_theme_font("font")
		var need := 0.0
		for line in text.split("\n"):
			need = maxf(need, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x)
		if need > room + 1.0:
			out.append("«%s» (%d px de %d)" % [text, need, room])
	return out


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
	check(it.held_item == null and (c.delivered > 0 or c.state == Customer.State.HAGGLING)
		and (not is_instance_valid(fish) or not cart.get_fish().has(fish)),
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
	# De 2 a 6 tomas (Fase 21: escamar y eviscerar tienen 5; si el equipo cambia alguno por un sonido real con menos
	# tomas, igual pasa: ver docs/SONIDOS.md).
	var repeated := ["chop", "scale", "gut", "pack", "scrub", "slap", "click", "coins", "ice", "hammer", "register", "grab", "place", "happy"]
	var few := repeated.filter(func(s: String) -> bool: return Audio.variants_of(s).size() < 2)
	var ok_counts := repeated.all(func(s: String) -> bool: return Audio.variants_of(s).size() in [1, 2, 3, 4, 5, 6])
	check(ok_counts and few.size() <= 3, "los efectos que se repiten tienen de 2 a 6 variaciones (con menos: %s)" % [few])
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
	# El tono que sube con cada paso o cada acierto usa tomas con la misma nota (Fase 21: tres, que se turnan; con
	# otra nota el tono se perdería).
	var same := true
	for i in range(1, 7):  # como la tabla (1,1; 1,2...) y el minijuego (1,15; 1,3...)
		Audio._last_time.erase("step")
		Audio.play("step", 0.0, 0.0, 0.0, 1.0 + 0.1 * i)
		same = same and Audio.variants_of("step").has(Audio.last_path)
	check(same, "el tono que sube usa las tomas de la misma nota")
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
	# En las listas de sonidos con nombre (MACHINE_SOUNDS de la Fase 15: la línea → [sonido, tono]) el sonido es el valor,
	# no la clave: cuenta el texto que va después de los dos puntos.
	var values := RegEx.create_from_string(":\\s*\\[?\\s*\"([a-z0-9_]+)\"")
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
			var found: Array[String] = []
			for part in parts:
				for n in names.search_all(part):
					found.append(n.get_string(1))
			for m in lists.search_all(code):
				for n in values.search_all(m.get_string(1)):
					found.append(n.get_string(1))
			for sound in found:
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

## Con los precios de fábrica (el precio de referencia) casi nadie dice "caro": antes, con la tolerancia desde
## 0,95, cerca de 1 de cada 5 clientes del barrio lo decía sin que el jugador hubiera tocado nada. Se calcula
## con los pesos de cada tipo de cliente en cada zona y su multiplicador de precio (sin mejoras ni temporada).
func _test_factory_prices_rarely_expensive() -> void:
	print("-- Fase 12: con los precios de fábrica casi nadie dice caro")
	var b := GameState.balance
	var worst := 0.0
	var worst_zone := ""
	var any := 0.0
	for z: ZoneData in GameState.zones:
		var total := 0.0
		var expensive := 0.0
		for t: CustomerType in GameState.customer_types:
			var w := float(z.customer_weights.get(t.id, 0.0))
			if w <= 0.0:
				continue
			# Dice "caro" si lo máximo que paga (tolerancia × su multiplicador) queda bajo el precio de referencia.
			var limit := 1.0 / maxf(t.price_tolerance_multiplier, 0.01)
			var p := clampf((limit - b.price_tolerance_min) / (b.price_tolerance_max - b.price_tolerance_min), 0.0, 1.0)
			total += w
			expensive += w * p
		if total > 0.0:
			if expensive / total > worst:
				worst = expensive / total
				worst_zone = z.id
			any += expensive
	# Antes (tolerancia desde 0,95) eran 1 de cada 5 en el barrio y en la plaza. Ahora la plaza, con más
	# regateadores, restauranteros y el mercado de la semana, queda en 1 de cada 10 y el barrio en 1 de cada 14.
	check(worst < 0.11 and any > 0.0,
		"con los precios de fábrica dice caro cerca de 1 de cada 10 como mucho (lo más: %.1f %%, en %s); algunos regateadores sí" % [
			worst * 100.0, worst_zone])


## Las misiones (con las nuevas del Paso 5) están completas y en orden: textos en español e inglés, un orden
## distinto cada una, una meta que el juego sabe contar y lo que piden existe; las metas grandes van en orden de
## precio dentro de cada etapa; y una partida vieja las sigue sin perder las cumplidas.
func _test_missions_pacing() -> void:
	print("-- Fase 12: misiones y precios del Paso 5")
	var problems := []
	var orders := {}
	var stats := ["shop_days", "kg_norway", "days", "best_day_profit", "profit_streak_best", "tools_count"]
	stats.append_array(GameState.LIFETIME_DAY_KEYS)
	# Solo las del primer acto (las del acto 2, Fase 13, se prueban en fase13_tests.gd).
	var act1: Array[GoalData] = GameState.missions.filter(func(m: GoalData) -> bool: return m.act == 1)
	for m: GoalData in act1:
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
	check(problems.is_empty() and act1.size() >= 25, "las %d misiones están completas y en orden %s" % [act1.size(), problems])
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
	for m: GoalData in act1:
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
	# Fase 13: "Una nueva vida" (comprar la finca en Noruega) va justo después de "Rey del salmón", antes de las
	# metas de contar: es la compra que cierra el primer acto (D-261) y no la tapa ninguna meta de contar.
	var ids := act1.map(func(m: GoalData) -> String: return m.id)
	var tail: Array = act1.slice(ids.find("home") + 1)
	var first_stat := tail.find_custom(func(m: GoalData) -> bool: return m.kind == GoalData.Kind.STAT)
	var blocking := tail.slice(maxi(first_stat, 0)).filter(func(m: GoalData) -> bool:
		return m.kind != GoalData.Kind.STAT and m.kind != GoalData.Kind.ACT).map(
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
	GameState.mark_tutorial("sold")  # Fase 18: los eventos de la calle llegan después de la primera venta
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
	# Fase 19 (D-333): un día común después del 10, cuando ya llegan todos los tipos de cliente.
	var plain := 12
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


# --- Paso 7: comodidad -------------------------------------------------------------------------

const P7_SHOP_LAYOUT := [
	{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
	{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.0, "rot": 0},
]


func _p7_key(code: Key) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = true
	return ev


func _p7_pad(button: JoyButton) -> InputEventJoypadButton:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	ev.pressed = true
	return ev


## Manda una tecla o un botón del mando (apretar y soltar) como si viniera del jugador.
func _p7_push(ev: InputEvent) -> void:
	var pad := Settings.using_pad
	get_viewport().push_input(ev)
	var up := ev.duplicate() as InputEvent
	if up is InputEventKey:
		(up as InputEventKey).pressed = false
	elif up is InputEventJoypadButton:
		(up as InputEventJoypadButton).pressed = false
	get_viewport().push_input(up)
	Settings.set_using_pad(pad)


func _p7_focus_in(node: Node) -> bool:
	var owner := get_viewport().gui_get_focus_owner()
	return owner != null and node.is_ancestor_of(owner)


func _p7_shop_property() -> void:
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = P7_SHOP_LAYOUT.duplicate(true)


## Al terminar el día la partida se guarda antes del resumen: si el juego se cierra ahí (o se va la luz), al
## cargar se sigue con el día siguiente en el mismo lugar y con la plata del día, sin contar el día dos veces.
## Las partidas de antes cargan en su día; en la demo, el último día no se guarda así.
func _test_day_end_autosave() -> void:
	print("-- Fase 12: autoguardado al terminar el día")
	_clean_slot()
	GameState.new_game()
	var site: Node = await _open_site()
	site.set("autosave", true)
	GameState.money = 321.0
	var day := GameState.day
	var zone := GameState.zone_id
	GameState.end_day()
	await get_tree().process_frame
	var money := GameState.money
	check(FileAccess.file_exists(SaveGame.path) and site.menus["summary"].visible and not GameState.day_finished,
		"al terminar el día se guarda la partida, antes del resumen")
	check(site.menus["summary"]._tomorrow.text.contains(tr("SUMMARY_AUTOSAVE")), "el resumen dice que el día ya quedó guardado")
	await _close_site(site)
	GameState.new_game()
	check(SaveGame.load_into_game() and GameState.day == day + 1 and GameState.zone_id == zone
		and not GameState.day_finished and is_equal_approx(GameState.money, money),
		"si el juego se cierra en el resumen, al cargar se sigue con el día siguiente (día %d, %s)"
			% [GameState.day, GameState.format_money(GameState.money)])
	check(GameState.history.size() == 1 and int(GameState.lifetime.get("days", 0)) == 1,
		"ese día queda una sola vez en el libro de cuentas y en las estadísticas")
	var finished := SaveGame.read_slot(SaveGame.slot)
	finished["day_finished"] = true
	finished["day"] = 4
	var slot_line: String = load("res://ui/main_menu.gd").slot_text(1, finished, true)
	check(slot_line.contains(tr("SLOT_INFO").get_slice("%d", 1).strip_edges() + " 5"),
		"en la lista de partidas, la guardada al terminar el día 4 dice Día 5 (%s)" % slot_line)
	check(load("res://ui/main_menu.gd").shown_day(finished) == 5,
		"Continuar y las preguntas de reemplazar y borrar dicen el mismo día que la lista (5)")
	# Al seguir, el lugar es el que proponía el resumen: después de un día en la casa, la calle (no otra vez la
	# casa); con la pescadería sin lo necesario para abrir, la calle; con la obra sin terminar, la obra.
	var resumed := GameState.to_save_dict()
	var home := GameState.get_property("casa_esperanza")
	home["owned"] = true
	home["completed"] = true
	GameState.activity = "casa_esperanza"
	GameState.activity_mode = "home"
	GameState.day_finished = true
	# La lista de partidas dice el lugar que abre al seguir (la calle), no la casa del día que terminó
	# (revisión del Paso 7, ronda 2).
	var home_line: String = load("res://ui/main_menu.gd").slot_text(1, GameState.to_save_dict(), true)
	check(home_line.contains(tr(GameState.get_zone().name_key)) and not home_line.contains(tr(GameState.get_local("casa_esperanza").name_key)),
		"en la lista de partidas, la guardada al terminar un día en la casa dice el lugar de mañana (%s)" % home_line)
	check(GameState.resume_finished_day() and GameState.activity == "" and GameState.activity_mode == "",
		"después de un día en la casa sigue en la calle (%s)" % GameState.activity_mode)
	var shop := GameState.get_property("local_esperanza")
	shop["owned"] = true
	shop["completed"] = true
	shop["furniture"] = []
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "shop"
	GameState.day_finished = true
	check(GameState.resume_finished_day() and GameState.activity == "", "con la pescadería sin muebles para abrir, sigue en la calle")
	shop["completed"] = false
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "renovate"
	GameState.day_finished = true
	check(GameState.resume_finished_day() and GameState.activity == "local_esperanza" and GameState.activity_mode == "renovate",
		"con la obra sin terminar, sigue en la obra")
	GameState.from_save_dict(resumed)
	SaveGame.save()
	GameState.new_game()
	check(SaveGame.load_into_game() and GameState.day == day + 1, "la partida guardada al empezar el día carga en ese mismo día")
	var old := GameState.to_save_dict()
	for k: String in ["day_finished", "last_order", "assistant_order", "next_market_news", "next_place"]:
		old.erase(k)
	GameState.new_game()
	GameState.from_save_dict(old)
	check(GameState.day == day + 1 and not GameState.day_finished and GameState.last_order.is_empty()
		and GameState.assistant_order == "line_deliveries", "una partida de antes (sin los datos nuevos) carga igual")
	# Si no se pudo guardar al terminar el día, el resumen no dice que quedó guardado.
	_clean_slot()
	GameState.new_game()
	site = await _open_site()
	site.set("autosave", true)
	var real_path := SaveGame.path
	SaveGame.path = "user://carpeta_que_no_existe/partida.json"
	GameState.end_day()
	await get_tree().process_frame
	SaveGame.path = real_path
	var plan: String = site.menus["summary"]._tomorrow.text
	check(plan.contains(tr("SUMMARY_AUTOSAVE_RETRY")) and not plan.contains(tr("SUMMARY_AUTOSAVE")),
		"si no se pudo guardar al terminar el día, el resumen dice que se intentará otra vez")
	await _close_site(site)
	# Demo: el último día también se guarda al terminar (revisión del Paso 10: el juego completo sigue en el día 8).
	_clean_slot()
	GameState.new_game()
	GameState.demo_override = true
	GameState.day = GameState.balance.demo_days
	site = await _open_site()
	site.set("autosave", true)
	GameState.end_day()
	await get_tree().process_frame
	check(FileAccess.file_exists(SaveGame.path) and bool(SaveGame.read().get("day_finished", false)),
		"en la demo, el último día también se guarda al terminar (el juego completo sigue en el día siguiente)")
	check(site.menus["summary"]._tomorrow.text.contains(tr("SUMMARY_AUTOSAVE")), "y su resumen dice que el día quedó guardado")
	await _close_site(site)
	# Revisión del Paso 10, ronda 2: si no se pudo guardar el último día de la demo, el resumen lo dice y
	# "Terminar la demo" lo intenta otra vez; si vuelve a fallar, la página del final lo dice.
	for second_try_works in [true, false]:
		_clean_slot()
		GameState.new_game()
		GameState.day = GameState.balance.demo_days
		site = await _open_site()
		site.set("autosave", true)
		var real := SaveGame.path
		SaveGame.path = "user://carpeta_que_no_existe/partida.json"
		GameState.end_day()
		await get_tree().process_frame
		var demo_summary: DaySummary = site.menus["summary"]
		check(demo_summary._tomorrow.text.contains(tr("DEMO_SAVE_RETRY")) and not demo_summary._tomorrow.text.contains(tr("SUMMARY_AUTOSAVE")),
			"si no se pudo guardar el último día de la demo, el resumen dice que se intentará otra vez al terminarla")
		if second_try_works:
			SaveGame.path = real
		demo_summary._on_next_day()
		SaveGame.path = real
		var end_page := demo_summary.demo_end
		if second_try_works:
			check(end_page != null and end_page.visible and not end_page._save_note.visible and FileAccess.file_exists(SaveGame.path)
				and bool(SaveGame.read().get("day_finished", false)),
				"\"Terminar la demo\" lo guarda otra vez (el juego completo sigue en el día siguiente) y la página no avisa nada")
		else:
			check(end_page != null and end_page.visible and end_page._save_note.visible and not FileAccess.file_exists(SaveGame.path),
				"si vuelve a fallar, la página del fin de la demo dice que no se pudo guardar el último día")
		await _close_site(site)
	GameState.demo_override = false
	_clean_slot()


## Modo construir: deshacer la compra, la venta, el movimiento y el piso sin perder plata; lo recién comprado
## se devuelve completo y lo de antes, al 80 %. Con el teclado solo (sin ratón) se elige, se coloca, se
## cancela y se deshace.
func _test_build_undo_and_keys() -> void:
	print("-- Fase 12: modo construir: deshacer y teclado sin ratón")
	GameState.new_game()
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	GameState.activity = "local_esperanza"
	GameState.activity_mode = "renovate"
	var site: Node = await _open_site()
	var build: BuildMode = site.build_mode
	GameState.money = 1000.0
	check(build.enter() and not build.can_undo(), "al entrar al modo construir no hay nada que deshacer")
	var fridge := GameState.get_furniture("fridge")
	build.select_item(fridge)
	build.set_ghost_center(Vector2(4.0, -2.0))
	check(build.place() and is_equal_approx(GameState.money, 1000.0 - fridge.price), "comprar la nevera cobra su precio")
	check(build.undo() and build.placed.is_empty() and is_equal_approx(GameState.money, 1000.0)
		and is_zero_approx(float(GameState.stats.get("furniture", 0.0))),
		"deshacer la compra la quita y devuelve todo (no queda como gasto del día)")
	build.select_item(fridge)
	build.set_ghost_center(Vector2(4.0, -2.0))
	build.place()
	build.cancel()
	check(is_equal_approx(build.sell(build.placed.back()), fridge.price) and is_equal_approx(GameState.money, 1000.0),
		"vender lo recién comprado devuelve todo lo que costó")
	check(build.undo() and build.placed.size() == 1 and is_equal_approx(GameState.money, 1000.0 - fridge.price),
		"deshacer la venta la pone otra vez donde estaba (y la cobra)")
	var placed_fridge: PlacedFurniture = build.placed.back()
	var from := placed_fridge.center
	build.pick_up(placed_fridge)
	build.set_ghost_center(Vector2(-1.5, -3.0))
	check(build.place() and not placed_fridge.center.is_equal_approx(from), "mover la nevera")
	check(build.undo() and placed_fridge.center.is_equal_approx(from) and is_equal_approx(GameState.money, 1000.0 - fridge.price),
		"deshacer el movimiento la devuelve a su lugar sin cobrar")
	var floor_node := site.get_node("Room/Floor") as GreyboxBlock
	var old_color := floor_node.color
	var before_floor := GameState.money
	check(build.apply_floor(GameState.get_furniture("floor_blue")) and GameState.money < before_floor, "cambiar el piso cobra")
	check(build.undo() and is_equal_approx(GameState.money, before_floor) and floor_node.color == old_color
		and str(GameState.get_property("local_esperanza").get("floor", "")) == "",
		"deshacer el piso devuelve la plata y el color de antes")
	check(build.undo() and build.placed.is_empty() and is_equal_approx(GameState.money, 1000.0),
		"deshacer otra vez quita la nevera (la primera compra) y devuelve todo")
	check(not build.undo() and build.message == tr("BUILD_UNDO_NOTHING"), "sin nada más, avisa que no hay qué deshacer")
	build.select_item(fridge)
	build.set_ghost_center(Vector2(4.0, -2.0))
	build.place()
	build.exit()
	check(build.enter() and not build.can_undo(), "al salir y volver a entrar se empieza sin nada que deshacer")
	var money := GameState.money
	check(is_equal_approx(build.sell(build.placed.back()), snappedf(fridge.price * BuildMode.SELL_BACK, 0.01)),
		"lo comprado antes de entrar se vende al 80 %")
	check(build.undo() and build.placed.size() == 1 and is_equal_approx(GameState.money, money),
		"deshacer esa venta devuelve la nevera y descuenta lo recibido")
	# Teclado sin ratón.
	build.cancel()
	build._unhandled_input(_p7_key(KEY_PERIOD))
	var first: FurnitureData = build.selected
	check(build.using_keys and build.uses_center() and first != null,
		"con el punto se elige un mueble, que sigue el centro de la pantalla (como con el mando)")
	build.ui.refresh()
	check(build.ui._top.text.ends_with(Settings.key_text(tr("BUILD_HELP_KEYS"), true)), "la ayuda de arriba explica las teclas")
	build._unhandled_input(_p7_key(KEY_PERIOD))
	check(build.selected != null and build.selected != first, "el punto pasa al mueble siguiente")
	build._unhandled_input(_p7_key(KEY_COMMA))
	check(build.selected == first, "la coma vuelve al anterior")
	var category: int = build.ui.category
	build._unhandled_input(_p7_key(KEY_PAGEDOWN))
	check(build.ui.category != category, "Av Pág cambia de categoría")
	build._unhandled_input(_p7_key(KEY_PAGEUP))
	check(build.ui.category == category, "Re Pág vuelve a la categoría de antes")
	build._unhandled_input(_p7_key(KEY_BACKSPACE))
	check(build.selected == null and build.active, "Retroceso cancela (sin salir del modo construir)")
	build.select_item(GameState.get_furniture("register"))
	build.set_ghost_center(Vector2(-1.5, 1.0))
	var count := build.placed.size()
	build._unhandled_input(_p7_key(KEY_ENTER))
	check(build.placed.size() == count + 1, "Enter coloca el mueble en el centro")
	await get_tree().process_frame
	Input.action_press("build_undo")
	await get_tree().process_frame
	Input.action_release("build_undo")
	check(build.placed.size() == count, "Z deshace (quita la caja recién puesta)")
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(100, 100)
	motion.screen_relative = Vector2(80, 0)
	build._unhandled_input(motion)
	check(not build.using_keys and not build.uses_center(), "al mover el ratón, el mueble vuelve a seguir el ratón")
	var unnamed: Array[String] = []
	for action: String in Settings.REBINDABLE_ACTIONS + Settings.RESERVED_ACTIONS + Settings.BUILD_FIXED_ACTIONS:
		if tr("ACTION_" + action.to_upper()) == "ACTION_" + action.to_upper():
			unnamed.append(action)
	check(unnamed.is_empty(), "todas las acciones tienen nombre (para avisar con cuál choca una tecla) %s" % [unnamed])
	check(Settings.binding_conflict("move_forward", _p7_key(KEY_ENTER)) == "build_place",
		"avanzar no puede usar Enter (en el modo construir coloca el mueble)")
	# La Z es fija (deshacer): el aviso no pide cambiarla primero, porque no se puede.
	var panel := ControlsPanel.new()
	add_child(panel)
	panel._waiting_for = "move_forward"
	panel.try_assign(_p7_key(KEY_Z))
	check(panel._message.text == tr("CONTROLS_CONFLICT_FIXED") % tr("ACTION_BUILD_UNDO") and Settings.bindings.get("move_forward") == null,
		"avanzar no puede usar la Z, y el aviso dice que esa tecla es fija (%s)" % panel._message.text)
	panel.queue_free()
	# Unas opciones de una versión anterior con avanzar en la Z (ahora fija): se descarta y vuelve a la W.
	var real_path: String = Settings.save_path
	var real_values: Dictionary = Settings.values.duplicate(true)
	Settings.save_path = "user://prueba_teclas_viejas.cfg"
	var old_cfg := ConfigFile.new()
	old_cfg.set_value(Settings.CONTROLS_SECTION, "move_forward", Settings.event_to_dict(_p7_key(KEY_Z)))
	old_cfg.set_value(Settings.CONTROLS_SECTION, "move_back", Settings.event_to_dict(_p7_key(KEY_K)))
	old_cfg.save(Settings.save_path)
	Settings.load_settings()
	check(not Settings.bindings.has("move_forward") and Settings._primary_dict("move_forward") == Settings.event_to_dict(_p7_key(KEY_W))
		and Settings._primary_dict("move_back") == Settings.event_to_dict(_p7_key(KEY_K)),
		"una tecla vieja que ahora es fija se descarta al cargar (las demás se quedan)")
	# Se avisa una vez, en el aviso de la mañana, y el archivo queda sin esa tecla (revisión del Paso 7, ronda 2).
	var keys_note := Settings.dropped_keys_note()
	var saved_cfg := ConfigFile.new()
	saved_cfg.load(Settings.save_path)
	check(keys_note.contains(tr("ACTION_MOVE_FORWARD")) and not keys_note.contains(tr("ACTION_MOVE_BACK"))
		and not saved_cfg.has_section_key(Settings.CONTROLS_SECTION, "move_forward")
		and saved_cfg.has_section_key(Settings.CONTROLS_SECTION, "move_back"),
		"la tecla descartada se avisa (%s) y las opciones se guardan sin ella" % keys_note)
	Settings.load_settings()
	check(Settings.dropped_keys_note() == "", "al abrir otra vez el juego ya no hay aviso (sale una sola vez)")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Settings.save_path))
	Settings.save_path = real_path
	Settings.values = real_values
	Settings.bindings.clear()
	Settings._apply_bindings()
	build.exit()
	await _close_site(site)


## "Repetir el último pedido" en el mayorista: lo comprado en el día queda como el último pedido (se guarda con
## la partida) y al otro día se compra igual con un botón, hasta donde alcance la plata o el espacio.
func _test_repeat_order() -> void:
	print("-- Fase 12: repetir el último pedido del mayorista")
	GameState.new_game()
	GameState.money = 500.0
	var site: Node = await _open_site()
	site.open_menu("wholesale")
	var menu: WholesaleMenu = site.menus["wholesale"]
	check(not menu._repeat_row.visible, "el primer día no hay pedido para repetir")
	menu._on_buy(GameState.get_species("mojarra"), 3)
	menu._on_buy_ice()
	menu._on_buy_lemons()
	var expected := {"mojarra": 3, "ice": 1, "lemons": 1}
	check(GameState.today_order == expected, "lo que se compra queda anotado como el pedido de hoy %s" % [GameState.today_order])
	menu.close()
	GameState.end_day()
	check(GameState.last_order == expected and GameState.today_order.is_empty(), "al terminar el día queda como el último pedido")
	var saved := GameState.to_save_dict()
	GameState.last_order = {}
	GameState.from_save_dict(saved)
	check(GameState.last_order == expected, "el último pedido se guarda con la partida")
	var damaged := saved.duplicate(true)
	damaged["last_order"] = {"no_existe": 2, "mojarra": -1, "ice": 500, "bagre": "x"}
	GameState.from_save_dict(damaged)
	check(GameState.last_order == {"ice": 99}, "un pedido dañado en la partida se limpia (%s)" % [GameState.last_order])
	GameState.from_save_dict(saved)
	site.menus["summary"].close()
	site.start_next_day()
	for i in 3:
		await get_tree().process_frame
	site.open_menu("wholesale")
	check(menu._repeat_row.visible and menu._repeat_label.text.contains(tr(GameState.get_species("mojarra").name_key) + " ×3"),
		"al otro día el mayorista ofrece repetirlo (%s)" % menu._repeat_label.text)
	var fish_before: int = site.cart.get_fish().size()
	var ice_before: float = site.cart.ice_level
	# Los limones que sobran quedan en la carretilla: repetir compra solo los que faltan para el pedido.
	site.cart.lemons = 0
	var lemons_before: int = site.cart.lemons
	var money := GameState.money
	menu._on_repeat()
	check(site.cart.get_fish().size() == fish_before + 3 and site.cart.ice_level > ice_before and site.cart.lemons > lemons_before
		and GameState.money < money, "con un botón se compra igual: 3 mojarras, el hielo y los limones")
	check(GameState.today_order == expected, "y queda anotado otra vez como el pedido de hoy")
	# Un doble clic no compra dos veces: el botón se apaga hasta la próxima visita (revisión del Paso 7, ronda 2).
	fish_before = site.cart.get_fish().size()
	money = GameState.money
	menu._on_repeat()
	check(menu._repeat_button.disabled and site.cart.get_fish().size() == fish_before and is_equal_approx(GameState.money, money)
		and GameState.today_order == expected, "un doble clic en repetir no compra dos veces (el botón queda apagado)")
	menu.close()
	site.open_menu("wholesale")
	check(not menu._repeat_button.disabled and menu._first_focus == menu._repeat_button,
		"al volver a abrir el mayorista se puede repetir otra vez (y es lo primero con el mando)")
	GameState.money = 0.5
	fish_before = site.cart.get_fish().size()
	menu._on_repeat()
	check(site.cart.get_fish().size() == fish_before and menu._message.text.contains(tr("NOT_ENOUGH_MONEY"))
		and not menu._repeat_button.disabled, "sin plata no compra nada y lo dice (y el botón sigue para cuando haya)")
	# Con poca plata, primero el hielo: sin hielo, el pescado se daña en la tarde.
	site.cart.ice_level = 0.0
	GameState.money = GameState.balance.ice_bag_price + 1.0
	menu._on_repeat()
	check(site.cart.ice_level > 0.0, "con poca plata, repetir compra primero el hielo (%.0f %%)" % site.cart.ice_level)
	# Repetir en dos visitas no duplica los limones (se compran hasta tener los de un pedido).
	GameState.money = 500.0
	var lemons_now: int = site.cart.lemons
	for visit in 2:
		menu.close()
		site.open_menu("wholesale")
		menu._on_repeat()
	check(lemons_now >= GameState.balance.lemon_pack_size and site.cart.lemons == lemons_now and int(GameState.today_order.get("lemons", 0)) == 1,
		"repetir dos veces no compra limones de más (%d limones, pedido de hoy %s)" % [site.cart.lemons, GameState.today_order])
	# Si sobran limones no se compran, pero siguen en el pedido: mañana el pedido los trae (antes se perdían).
	GameState.today_order = {}
	site.cart.lemons = 30
	menu.close()
	site.open_menu("wholesale")
	menu._on_repeat()
	check(site.cart.lemons == 30 and int(GameState.today_order.get("lemons", 0)) == 1,
		"con limones de sobra no los compra, pero siguen en el pedido de hoy (%s)" % [GameState.today_order])
	var stock := ShopStock.new()
	menu.cart = stock
	check(menu.order_items().all(func(item: Array) -> bool: return item[0] != "ice"), "en la pescadería el pedido no lleva hielo")
	check(menu._full_text() == tr("SHOP_STORAGE_FULL"), "en la pescadería, si no cabe más, dice que las neveras y vitrinas están llenas")
	menu.cart = site.cart
	stock.free()
	check(menu._full_text() == tr("CART_FULL"), "en la calle dice que la carretilla está llena")
	# Después de un día en la pescadería el último pedido no trae hielo: en la calle, repetir compra el que
	# falta para llenar la carretilla.
	GameState.last_order = {"mojarra": 2}
	site.cart.ice_level = 0.0
	menu.close()
	site.open_menu("wholesale")
	var bags := ceili(100.0 / GameState.balance.ice_per_bag)
	var with_ice := menu.order_items().filter(func(item: Array) -> bool: return item[0] == "ice")
	check(with_ice.size() == 1 and int(with_ice[0][1]) == bags and menu._repeat_label.text.contains(tr("WHOLESALE_ORDER_ICE")),
		"en la calle, un pedido de la pescadería (sin hielo) lleva el hielo que falta (%s)" % menu._repeat_label.text)
	menu._on_repeat()
	check(site.cart.ice_level >= 99.0, "y repetir llena la carretilla de hielo (%.0f %%)" % site.cart.ice_level)
	menu.close()
	await _close_site(site)


## Las órdenes del ayudante (solo la fila, o la fila y los domicilios) y el domiciliario que dice qué hace.
func _test_assistant_orders() -> void:
	print("-- Fase 12: órdenes del ayudante y el domiciliario")
	GameState.new_game()
	for m in GameState.missions:
		GameState.missions_done.append(m.id)
	GameState.money = 1000.0
	GameState.reputation = 4.5
	_p7_shop_property()
	check(GameState.hire_employee("ayudante") and GameState.hire_employee("repartidor"), "se contratan el ayudante y el domiciliario")
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
	var site: Node = await _open_site()
	for i in 20:
		await get_tree().physics_frame
	site.shop.auto_spawn = false
	var desk: DeliveryDesk = site.delivery_desk
	desk.auto_orders = false
	desk.orders.clear()
	check(desk.get_courier_text() == tr("STAFF_COURIER_IDLE"), "sin pedidos, el domiciliario dice que espera pedidos")
	for i in 2:
		site.shop_stock.buy_fish(GameState.get_species("mojarra"))
	var order := {"species": "mojarra", "prep": FishOrder.Prep.WHOLE, "delivered": 0, "paid": 0.0, "restaurant": false,
		"quantity": 1, "minutes_left": 90.0}
	desk.orders.append(order)
	check(desk.get_courier_text() == tr("STAFF_COURIER_WAITING") % 1, "con un pedido, dice que espera que se lo preparen")
	GameState.assistant_order = "line"
	check(not site.assistant.try_start(), "con la orden 'solo la fila', el ayudante no prepara domicilios")
	GameState.assistant_order = "line_deliveries"
	check(site.assistant.try_start() and not site.assistant.delivery.is_empty()
		and site.assistant.get_status_text() == tr("STAFF_ASSISTANT_DELIVERY") % tr(GameState.get_species("mojarra").name_key),
		"con 'la fila y los domicilios', sin nadie en la fila, el ayudante prepara el domicilio (y lo dice)")
	check(site.get_objective_text() == tr("GOAL_SHOP_ASSISTANT_DELIVERY") % desk.order_text(order),
		"el objetivo no le pide al jugador el domicilio que ya prepara el ayudante (%s)" % site.get_objective_text())
	var second := {"species": "bagre", "prep": FishOrder.Prep.WHOLE, "delivered": 0, "paid": 0.0, "restaurant": false,
		"quantity": 1, "minutes_left": 120.0}
	desk.orders.append(second)
	check(site.get_objective_text() == tr("GOAL_SHOP_DELIVERY") % desk.order_text(second),
		"y si hay otro domicilio, le pide ese")
	desk.orders.erase(second)
	var completed := desk.completed
	site.assistant.time_left = 0.0
	site.assistant.finish()
	check(desk.completed == completed + 1 and not desk.orders.has(order) and site.assistant.deliveries_prepared == 1
		and site.assistant.state == ShopAssistant.State.IDLE, "el ayudante lo prepara y lo deja listo para el domiciliario")
	check(desk.get_courier_text().begins_with(tr("STAFF_COURIER_AWAY").get_slice("%", 0)), "el domiciliario sale a entregar y dice cuándo vuelve (%s)" % desk.get_courier_text())
	check(desk.get_board_text().contains(desk.get_courier_text()),
		"mientras reparte no se ve (ni su letrero): el tablero de domicilios dice cuándo vuelve (%s)" % desk.get_board_text())
	site.open_menu("staff")
	var staff: StaffMenu = site.menus["staff"]
	check(staff._order_buttons.size() == 2 and (staff._order_buttons["line_deliveries"] as Button).is_visible_in_tree()
		and (staff._order_buttons["line_deliveries"] as Button).button_pressed and staff._message.text == tr("STAFF_ORDER_LINE_DELIVERIES_HELP"),
		"en Empleados se ve la orden del ayudante (marcada la de ahora)")
	(staff._order_buttons["line"] as Button).pressed.emit()
	check(GameState.assistant_order == "line" and staff._message.text.contains(tr("STAFF_ORDER_LINE_HELP"))
		and not (staff._order_buttons["line_deliveries"] as Button).button_pressed, "se cambia la orden con un botón (y dice lo que hace)")
	check(staff._message.text == "%s %s" % [tr("STAFF_ORDER_SET") % tr("STAFF_ORDER_LINE"), tr("STAFF_ORDER_LINE_HELP")]
		and tr("STAFF_ORDER_SET").ends_with("."), "el mensaje de la orden separa la orden de lo que hace con un punto (%s)" % staff._message.text)
	var saved := GameState.to_save_dict()
	GameState.assistant_order = "line_deliveries"
	GameState.from_save_dict(saved)
	check(GameState.assistant_order == "line", "la orden se guarda con la partida")
	saved["assistant_order"] = "hacer_todo"
	GameState.from_save_dict(saved)
	check(GameState.assistant_order == "line_deliveries", "una orden desconocida en la partida vuelve a la de siempre")
	staff.close()
	await _close_site(site)


## El ayudante no se lleva para un domicilio un pescado que la fila todavía necesita, aunque el domicilio pida otro
## corte (revisión del Paso 7: la organizadora del matrimonio se quedaba sin uno).
func _test_assistant_keeps_queue_fish() -> void:
	print("-- Fase 12: el ayudante no se lleva el pescado que necesita la fila")
	GameState.new_game()
	for m in GameState.missions:
		GameState.missions_done.append(m.id)
	GameState.money = 1000.0
	GameState.reputation = 4.5
	_p7_shop_property()
	GameState.hire_employee("ayudante")
	GameState.hire_employee("repartidor")
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
	var site: Node = await _open_site()
	site.shop.auto_spawn = false
	var desk: DeliveryDesk = site.delivery_desk
	desk.auto_orders = false
	desk.orders.clear()
	# El ayudante quieto: aquí se le pregunta directamente qué haría.
	site.assistant.set_process(false)
	site.assistant.set_physics_process(false)
	var planner: Customer = site.shop_events.fire("wedding")
	for i in 900:
		await get_tree().physics_frame
		if planner == null or (site.shop.queue.has(planner) and planner.state == Customer.State.WAITING):
			break
	if planner == null or planner.state != Customer.State.WAITING:
		check(false, "la organizadora del matrimonio hace la fila")
		await _close_site(site)
		return
	var species := GameState.get_species(planner.order.species_id)
	for i in planner.remaining():
		site.shop_stock.buy_fish(species)
	var other_prep := FishOrder.Prep.WHOLE if planner.order.prep != FishOrder.Prep.WHOLE else FishOrder.Prep.CLEAN
	var delivery := {"species": species.id, "prep": other_prep, "delivered": 0, "paid": 0.0, "restaurant": false,
		"quantity": 1, "minutes_left": 90.0}
	desk.orders.append(delivery)
	check(site.assistant._spare_fish(species.id, site.assistant._queue_needs()) == 0 and not site.assistant._try_start_delivery(),
		"con lo justo para el matrimonio (%d), el ayudante no se lleva uno para un domicilio de otro corte" % planner.remaining())
	# También cuenta a quien todavía va caminando a la fila: ya pidió (revisión del Paso 7, ronda 2).
	planner.state = Customer.State.TO_QUEUE
	var walking_needs := int(site.assistant._queue_needs().get(species.id, 0))
	planner.state = Customer.State.WAITING
	check(walking_needs == planner.remaining(),
		"mientras la clienta camina a la fila, el ayudante ya le guarda su pescado (%d de %d)" % [walking_needs, planner.remaining()])
	site.shop_stock.buy_fish(species)
	check(site.assistant._try_start_delivery() and not site.assistant.delivery.is_empty(), "con uno de sobra, sí prepara el domicilio")
	await _close_site(site)


## Todos los menús se manejan con el teclado y con el mando: al abrir, el foco queda en el menú; las flechas y
## la cruceta no lo sacan del menú; Esc y B cierran (menos el resumen del día, que se cierra con su botón).
func _test_menus_keys_and_pad() -> void:
	print("-- Fase 12: todos los menús con teclado y con mando")
	var problems: Array[String] = []
	GameState.new_game()
	GameState.unlocked_zones.assign(["barrio", "plaza"])
	GameState.money = 500.0
	var site: Node = await _open_site()
	for key: String in ["tools", "map", "wholesale", "prices", "property"]:
		await _p7_check_menu(site, key, problems)
	await _close_site(site)
	for mode: String in ["renovate", "shop"]:
		GameState.new_game()
		GameState.reputation = 4.5
		GameState.money = 1000.0
		_p7_shop_property()
		if mode == "renovate":
			GameState.get_property("local_esperanza")["completed"] = false
		GameState.activity = "local_esperanza"
		GameState.activity_mode = mode
		site = await _open_site()
		for key: String in (["staff", "wholesale", "reno_board"] if mode == "shop" else ["reno_board"]):
			await _p7_check_menu(site, key, problems)
		await _close_site(site)
	# El resumen del día: el foco llega después de un momento (para no pasar el día con un salto) y no se
	# cierra con Esc ni con B (se elige a dónde ir con su botón).
	GameState.new_game()
	site = await _open_site()
	var summary: GameMenu = site.menus["summary"]
	summary.show_summary(GameState.get_summary())
	await get_tree().create_timer(summary.focus_delay + 0.2, true).timeout
	if not _p7_focus_in(summary):
		problems.append("summary: sin foco")
	for ev: InputEvent in [_p7_key(KEY_DOWN), _p7_pad(JOY_BUTTON_DPAD_DOWN), _p7_key(KEY_UP), _p7_pad(JOY_BUTTON_DPAD_UP)]:
		_p7_push(ev)
		await get_tree().process_frame
	if not _p7_focus_in(summary):
		problems.append("summary: el foco se salió")
	_p7_push(_p7_key(KEY_ESCAPE))
	_p7_push(_p7_pad(JOY_BUTTON_B))
	await get_tree().process_frame
	if not summary.visible:
		problems.append("summary: se cerró con Esc o B")
	summary.close()
	# La pausa.
	var pause: Node = site.get_node("PauseMenu")
	pause.open()
	for i in 3:
		await get_tree().process_frame
	if not _p7_focus_in(pause):
		problems.append("pausa: sin foco")
	_p7_push(_p7_pad(JOY_BUTTON_B))
	await get_tree().process_frame
	if pause.is_open():
		problems.append("pausa: B no la cierra")
	pause.open()
	await get_tree().process_frame
	_p7_push(_p7_key(KEY_ESCAPE))
	await get_tree().process_frame
	if pause.is_open():
		problems.append("pausa: Esc no la cierra")
	await _close_site(site)
	# El menú principal y la lista de partidas.
	var main_menu: Node = load("res://ui/main_menu.tscn").instantiate()
	add_child(main_menu)
	for i in 3:
		await get_tree().process_frame
	if not _p7_focus_in(main_menu):
		problems.append("menú principal: sin foco")
	main_menu.open_slots("load")
	for i in 3:
		await get_tree().process_frame
	if not _p7_focus_in(main_menu):
		problems.append("partidas: sin foco")
	_p7_push(_p7_pad(JOY_BUTTON_B))
	await get_tree().process_frame
	if main_menu._slots_root.visible:
		problems.append("partidas: B no vuelve al menú")
	main_menu.queue_free()
	get_tree().paused = false
	check(problems.is_empty(), "todos los menús se manejan con teclado y con mando (foco, flechas, Esc y B) %s" % [problems])


func _p7_check_menu(site: Node, key: String, problems: Array[String]) -> void:
	for close_ev: InputEvent in [_p7_key(KEY_ESCAPE), _p7_pad(JOY_BUTTON_B)]:
		if key == "property":
			site.open_property_menu("local_esperanza")
		else:
			site.open_menu(key)
		var menu: GameMenu = site.menus[key]
		for i in 3:
			await get_tree().process_frame
		if not menu.visible:
			problems.append("%s: no abrió" % key)
			return
		if not _p7_focus_in(menu):
			problems.append("%s: sin foco al abrir" % key)
		for ev: InputEvent in [_p7_key(KEY_DOWN), _p7_key(KEY_DOWN), _p7_key(KEY_RIGHT), _p7_pad(JOY_BUTTON_DPAD_DOWN),
				_p7_pad(JOY_BUTTON_DPAD_UP), _p7_key(KEY_TAB)]:
			_p7_push(ev)
			await get_tree().process_frame
			if not _p7_focus_in(menu):
				problems.append("%s: el foco se salió del menú (%s)" % [key, ev.as_text()])
				menu.focus_first()
		_p7_push(close_ev)
		await get_tree().process_frame
		if menu.visible:
			problems.append("%s: %s no lo cierra" % [key, close_ev.as_text()])
			menu.close()


# --- Paso 8: accesibilidad e idiomas -----------------------------------------------------------

## Las opciones nuevas: valores de fábrica, límites y opciones viejas (sin las claves nuevas) que cargan.
func _test_accessibility_settings() -> void:
	print("-- Fase 12: opciones de accesibilidad (daltonismo, movimiento, subtítulos, mando)")
	check(Settings.DEFAULTS.colorblind == false and Settings.DEFAULTS.reduce_motion == false
		and Settings.DEFAULTS.subtitles == false and is_equal_approx(Settings.DEFAULTS.pad_sensitivity, 1.0),
		"de fábrica: colores de siempre, con movimiento, sin subtítulos y la cámara del mando a 1,0")
	var path := "user://prueba_opciones_viejas.cfg"
	var old := ConfigFile.new()
	old.set_value(Settings.SECTION, "fov", 80.0)
	old.set_value(Settings.SECTION, "ui_scale", 1.2)
	old.save(path)
	var s: Node = load("res://autoload/settings.gd").new()
	s.save_path = path
	s.load_settings()
	check(is_equal_approx(s.get_value("fov"), 80.0) and s.get_value("colorblind") == false and s.get_value("subtitles") == false
		and is_equal_approx(s.get_value("pad_sensitivity"), 1.0), "unas opciones de antes (sin las nuevas) cargan y las nuevas quedan de fábrica")
	s.set_value("pad_sensitivity", 10.0)
	var high := float(s.get_value("pad_sensitivity"))
	s.set_value("pad_sensitivity", -2.0)
	check(is_equal_approx(high, 3.0) and is_equal_approx(s.get_value("pad_sensitivity"), 0.3), "la sensibilidad del mando queda entre 0,3 y 3")
	s.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var menu := OptionsMenu.new()
	add_child(menu)
	var labels: Array[String] = []
	for l in menu.find_children("*", "Label", true, false):
		labels.append((l as Label).text)
	check(labels.has("OPT_COLORBLIND") and labels.has("OPT_REDUCE_MOTION") and labels.has("OPT_SUBTITLES")
		and labels.has("OPT_PAD_SENSITIVITY") and labels.has("OPT_UI_SCALE"), "Opciones tiene daltonismo, movimiento, subtítulos, mando y tamaño del texto")
	menu.free()


## La página Accesibilidad se abre desde Opciones y se cierra con B (o Esc), y el foco vuelve a su botón.
func _test_access_page() -> void:
	var menu := OptionsMenu.new()
	add_child(menu)
	await get_tree().process_frame
	menu._access_button.pressed.emit()
	for i in 2:
		await get_tree().process_frame
	var focus_inside := menu._access.is_ancestor_of(get_viewport().gui_get_focus_owner()) if get_viewport().gui_get_focus_owner() else false
	_p7_push(_p7_pad(JOY_BUTTON_B))
	for i in 2:
		await get_tree().process_frame
	check(focus_inside and not menu._access.visible and menu.visible and get_viewport().gui_get_focus_owner() == menu._access_button,
		"Accesibilidad se abre con el foco adentro, B la cierra y el foco vuelve a su botón (Opciones sigue abierta)")
	menu.queue_free()
	await get_tree().process_frame


## Colores para daltonismo: verde y rojo de estado pasan a azul y naranja (y sin la opción quedan igual).
## Menos movimiento: la flecha no flota, el minijuego no destella y los menús no rebotan.
func _test_colorblind_and_motion() -> void:
	print("-- Fase 12: colores para daltonismo y menos movimiento")
	var ok := Color(0.3, 1.0, 0.45, 0.45)
	var bad := Color(1.0, 0.3, 0.3, 0.45)
	check(UIStyle.good(ok) == ok and UIStyle.bad(bad) == bad, "sin la opción, los colores de estado no cambian")
	Settings.set_value("colorblind", true)
	check(UIStyle.good(ok) == Color(UIStyle.COLOR_GOOD_CB, 0.45) and UIStyle.bad(bad) == Color(UIStyle.COLOR_BAD_CB, 0.45),
		"con la opción, bien es azul y mal es naranja (con la misma transparencia)")
	check(absf(UIStyle.COLOR_GOOD_CB.h - UIStyle.COLOR_BAD_CB.h) > 0.3, "azul y naranja: tonos opuestos")
	var game := TimingMinigame.new()
	add_child(game)
	game.zone_center = 0.5
	game.zone_width = 0.2
	game.press(0.95)
	check(game._zone.color == Color(UIStyle.COLOR_BAD_CB, 1.0), "con daltonismo, un error en el minijuego destella en naranja")
	Settings.set_value("colorblind", false)
	Settings.set_value("reduce_motion", true)
	game._zone.color = Color(0.3, 0.8, 0.4)
	game._flash = 0.0
	game.press(0.5)
	check(game._zone.color == Color(0.3, 0.8, 0.4) and game._flash == 0.0 and game.hits == 1,
		"con menos movimiento, el minijuego no destella (el acierto se cuenta igual)")
	game.free()
	var target := Node3D.new()
	add_child(target)
	var arrow := GuideArrow.new()
	add_child(arrow)
	arrow.point_at(target)
	var positions: Array[Vector3] = []
	for i in 4:
		await get_tree().process_frame
		positions.append(arrow.global_position)
	check(positions[0] == positions[3], "con menos movimiento, la flecha se queda quieta")
	Settings.set_value("reduce_motion", false)
	positions.clear()
	for i in 4:
		await get_tree().process_frame
		positions.append(arrow.global_position)
	check(positions[0] != positions[3], "sin la opción, la flecha flota")
	arrow.free()
	target.free()


## Revisión del Paso 8: con colores para daltonismo también cambian la pizarra de precios (y su ayuda), los
## pines del mapa, la escasez del mayorista y la ayuda del modo construir; sin la opción quedan como antes.
func _test_colorblind_menus() -> void:
	print("-- Fase 12: colores para daltonismo en la pizarra, el mapa, el mayorista y la ayuda")
	GameState.new_game()
	var site: Node = await _open_site()
	var species: FishSpecies = GameState.get_zone_species()[0]
	for cb: bool in [false, true]:
		Settings.set_value("colorblind", cb)
		var what := "con daltonismo" if cb else "sin la opción"
		site.open_menu("prices")
		var prices: PriceMenu = site.menus["prices"]
		check(prices._help.text == ("PRICES_HELP_CB" if cb else "PRICES_HELP"),
			"%s, la ayuda de la pizarra nombra sus colores (%s)" % [what, tr(prices._help.text)])
		var reference := GameState.get_reference_price(species.id)
		GameState.set_sell_price(species.id, reference * 2.0)
		prices._update_row(species.id)
		var expensive: Color = prices._price_labels[species.id].modulate
		GameState.set_sell_price(species.id, reference)
		prices._update_row(species.id)
		var fair: Color = prices._price_labels[species.id].modulate
		if cb:
			check(expensive == Color(UIStyle.COLOR_BAD_CB, 1.0) and fair == Color(UIStyle.COLOR_GOOD_CB, 1.0),
				"con daltonismo, en la pizarra lo muy caro sale naranja y lo justo azul")
		else:
			check(expensive == Color(1.0, 0.5, 0.45) and fair == Color(0.6, 1.0, 0.6),
				"sin la opción, la pizarra sigue en rojo y verde")
		prices.close()
		GameState.market_news = [{"species": species.id, "type": "shortage"}]
		site.open_menu("wholesale")
		var wholesale: WholesaleMenu = site.menus["wholesale"]
		var shortage: Label = null
		for child in wholesale._grid.get_children():
			if child is Label and (child as Label).text.contains(tr("WHOLESALE_TAG_SHORTAGE")):
				shortage = child
		check(shortage != null and shortage.modulate == (Color(UIStyle.COLOR_BAD_CB, 1.0) if cb else Color(1.0, 0.55, 0.45)),
			"%s, la escasez del mayorista sale %s" % [what, "naranja" if cb else "roja"])
		wholesale.close()
		check(UIStyle.color_key("HOWTO_BUILD") == ("HOWTO_BUILD_CB" if cb else "HOWTO_BUILD")
			and UIStyle.color_key("MINIGAME_HELP") == "MINIGAME_HELP",
			"%s, la ayuda del modo construir dice los colores que se ven (el minijuego no cambia: su zona es siempre verde)" % what)
	check(tr("HOWTO_BUILD_CB").contains("azul") and tr("PRICES_HELP_CB").contains("Naranja"), "las ayudas con daltonismo dicen azul y naranja")
	var map := CityMapMenu.new()
	add_child(map)  # Revisión del Paso 8, ronda 3: sin esto, select() se caía y la prueba del anillo no corría.
	# Con reputación y plata de sobra, el local del barrio se puede comprar y el de la plaza todavía no (falta el permiso).
	GameState.reputation = 5.0
	GameState.money = 100000.0
	var available := ""
	var blocked := ""
	for l in GameState.locals:
		var problem := GameState.local_purchase_problem(l.id)
		if problem in ["", "NOT_ENOUGH_MONEY"]:
			if available == "":
				available = l.id
		elif problem != "LOCAL_ALREADY_OWNED" and blocked == "":
			blocked = l.id
	check(available != "" and blocked != "", "al empezar hay un local que se puede comprar y otro que todavía no")
	check(map._pin_color(available) == Color(UIStyle.COLOR_GOOD_CB, 1.0) and map._pin_color(blocked) == Color(UIStyle.COLOR_BAD_CB, 1.0),
		"con daltonismo, en el mapa lo que se puede comprar sale azul y lo que todavía no, naranja")
	GameState.get_property(available).owned = true
	var owned_cb := map._pin_color(available)
	Settings.set_value("colorblind", false)
	var owned := map._pin_color(available)
	check(owned_cb == Color(0.95, 0.95, 0.95) and owned == Color(0.4, 0.7, 1.0),
		"lo suyo sale blanco con daltonismo (el azul ya es \"se puede comprar\") y azul sin la opción")
	GameState.get_property(available).owned = false
	check(map._pin_color(available) == Color(0.4, 1.0, 0.5) and map._pin_color(blocked) == Color(1.0, 0.75, 0.4),
		"sin la opción, el mapa sigue en verde y naranja claro")
	# Ronda 2: el lote elegido conserva el color de su estado y lo marca un anillo (antes se pintaba dorado, casi
	# igual al naranja de "todavía no").
	for cb in [true, false]:
		Settings.set_value("colorblind", cb)
		map.select(blocked)
		var chosen: Button = null
		for pin: Node in map._map.get_children():
			if pin is Button and not pin.is_queued_for_deletion() and (pin as Button).custom_minimum_size.x > 50.0:
				chosen = pin
		check(chosen != null and chosen.modulate == map._pin_color(blocked)
			and map._map.selected_rect == Rect2(chosen.position, chosen.custom_minimum_size),
			"%s: el lote elegido sigue con el color de \"todavía no\" y lo marca un anillo" % ("con daltonismo" if cb else "sin la opción"))
	map.free()
	await _close_site(site)
	GameState.new_game()


## La sensibilidad del mando cambia cuánto gira la cámara con el stick derecho.
func _test_pad_sensitivity() -> void:
	print("-- Fase 12: sensibilidad de la cámara con el mando")
	GameState.new_game()
	var site: Node = await _open_site()
	var player: Player = site.player
	var turns: Array[float] = []
	for sens: float in [1.0, 2.0]:
		Settings.set_value("pad_sensitivity", sens)
		var before := player.rotation.y
		Input.action_press("look_right", 1.0)
		for i in 10:
			await get_tree().physics_frame
		Input.action_release("look_right")
		await get_tree().physics_frame
		turns.append(absf(angle_difference(before, player.rotation.y)))
	Settings.set_value("pad_sensitivity", 1.0)
	check(turns[0] > 0.0 and turns[1] > turns[0] * 1.6, "al doble de sensibilidad la cámara gira cerca del doble (%.3f y %.3f rad)" % turns)
	await _close_site(site)


## Subtítulos: los sonidos importantes salen escritos abajo (uno por sonido, por unos segundos), solo con
## la opción; los de cada venta no.
func _test_captions() -> void:
	print("-- Fase 12: subtítulos de los sonidos importantes")
	GameState.new_game()
	var site: Node = await _open_site()
	var hud: Node = site.hud
	Audio._last_time.clear()
	Audio.play("phone")
	check(hud.get_captions().is_empty(), "sin la opción no salen subtítulos")
	Settings.set_value("subtitles", true)
	Audio._last_time.clear()
	Audio.play("phone")
	Audio.play("coins")
	Audio._last_time.clear()
	Audio.play("phone")
	var shown: Array[String] = hud.get_captions()
	check(shown.size() == 1 and shown[0] == tr("CAPTION_PHONE"), "con la opción, el teléfono sale escrito una vez (las monedas no) %s" % [shown])
	for sound: String in ["whistle", "angry", "fine", "fanfare"]:
		Audio.play(sound)
	var consts: Dictionary = hud.get_script().get_script_constant_map()
	shown = hud.get_captions()
	check(shown.size() == consts.MAX_CAPTIONS and shown[-1] == tr("CAPTION_FANFARE"),
		"se ven los %d más nuevos, el último abajo %s" % [consts.MAX_CAPTIONS, shown])
	for key: String in Audio.CAPTIONS.values():
		check(tr(key) != key and tr(key).begins_with("["), "%s tiene texto entre corchetes" % key)
	hud._age_captions(float(consts.CAPTION_SECONDS) + 0.1)
	await get_tree().process_frame
	check(hud.get_captions().is_empty(), "a los pocos segundos se van")
	Settings.set_value("subtitles", false)
	await _close_site(site)


## Los menús en inglés también caben en la Steam Deck al 120 % y ningún texto sale cortado.
func _test_english_fits_deck() -> void:
	Settings.set_value("language", "en")
	await _test_menus_fit_steam_deck()
	Settings.set_value("language", "es")


## Steam Deck: la primera vez, pantalla completa y texto al 120 %; botones del mando con nombre; y en el
## juego no hay donde escribir (no hace falta el teclado en pantalla).
## Revisión del Paso 8, ronda 3: en el mapa, ningún lote tapa el nombre de su barrio (ni lo que pide para
## abrirse), en español ni en inglés ("La Esperanza neighborhood" ocupa dos renglones), tampoco el elegido con
## su anillo. Las medidas son las del dibujo (ui/city_map_view.gd y ui/city_map_menu.gd).
func _test_map_lots_clear_of_names() -> void:
	print("-- Fase 12: los lotes del mapa no tapan los nombres de los barrios")
	GameState.new_game()
	# La misma letra con la que se dibuja el mapa (la del proyecto).
	var probe := Control.new()
	var font := probe.get_theme_default_font()
	probe.free()
	var covered: Array[String] = []
	for lang in ["es", "en"]:
		TranslationServer.set_locale(lang)
		for area in CityMapView.AREAS:
			var area_rect: Rect2 = area[1]
			var r := Rect2(area_rect.position * CityMapMenu.MAP_SIZE, area_rect.size * CityMapMenu.MAP_SIZE)
			var text := tr(area[0])
			var zone := GameState.get_zone(area[3])
			if CityMapView.is_area_locked(area) and zone and zone.id == area[3]:
				text += "\n" + tr("MAP_UNLOCK_INFO") % [zone.unlock_reputation, GameState.format_money(zone.unlock_cost)]
			var text_size := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 20, 20)
			var label := Rect2(r.position + Vector2(10, 28 - font.get_ascent(20)), text_size)
			for l in GameState.locals:
				# El pin elegido mide 56 y el anillo lo agranda 8 por lado.
				var pin := Rect2(l.map_position * CityMapMenu.MAP_SIZE - Vector2(28, 28), Vector2(56, 56)).grow(8.0)
				if pin.intersects(label):
					covered.append("%s: %s tapa \"%s\"" % [lang, l.id, text.replace("\n", " / ")])
	TranslationServer.set_locale("es")
	check(covered.is_empty(), "ningún lote, ni el elegido con su anillo, tapa el nombre de un barrio %s" % [covered])


## Revisión del Paso 8, ronda 3: con el texto al 140 % (el máximo) en la Steam Deck, el resumen del día cabe a lo
## ancho en español e inglés (la columna de resultados parte renglones); con el texto normal queda como antes.
func _test_summary_width_140() -> void:
	print("-- Fase 12: el resumen del día cabe a lo ancho con el texto al 140 %")
	GameState.new_game()
	var site: Node = await _open_site()
	var summary: DaySummary = site.menus["summary"]
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	var results: Array[String] = []
	var wide := false
	var wrapped_normal := false
	for ui_scale: float in [1.0, 1.4]:
		for lang in ["es", "en"]:
			# El idioma primero: cambiar una opción vuelve a poner el tamaño del texto guardado en Opciones.
			Settings.set_value("language", lang)
			root.content_scale_factor = ui_scale
			summary.show_summary(GameState.get_summary())
			for i in 5:
				await get_tree().process_frame
			var over := summary._over_width()
			results.append("%s %d %%: %+.0f" % [lang, int(ui_scale * 100), over])
			wide = wide or over > 0.0
			if ui_scale == 1.0 and summary._body.autowrap_mode != TextServer.AUTOWRAP_OFF:
				wrapped_normal = true
			summary.close()
	Settings.set_value("language", "es")
	root.size = old_size
	root.content_scale_factor = old_scale
	check(not wide, "el resumen cabe a lo ancho en la Steam Deck, también con el texto al 140 %% (lo que sobra o falta: %s)" % [results])
	check(not wrapped_normal, "con el texto normal la columna de resultados no parte renglones (queda como antes)")
	await _close_site(site)
	GameState.new_game()


func _test_steam_deck_basics() -> void:
	print("-- Fase 12: Steam Deck (primera vez, botones y sin campos de texto)")
	var s: Node = load("res://autoload/settings.gd").new()
	s.apply_first_run_defaults(1280, "en")
	check(is_equal_approx(s.get_value("ui_scale"), 1.2) and s.get_value("window_mode") == Settings.WindowMode.BORDERLESS
		and s.get_value("language") == "en", "en la pantalla de la Deck empieza en pantalla completa, con el texto al 120 %")
	s.free()
	for key in ["PAD_A", "PAD_B", "PAD_X", "PAD_Y", "PAD_LB", "PAD_RB", "PAD_LT", "PAD_RT", "PAD_START", "PAD_BACK"]:
		check(tr(key) != key, "%s tiene nombre (%s)" % [key, tr(key)])
	# Revisión del Paso 8: en la Steam Deck (Steam pone SteamDeck=1) los botones salen con sus nombres.
	var was_deck: bool = Settings.on_steam_deck
	Settings.on_steam_deck = false
	var xbox := [Settings.get_pad_text("camera_left"), Settings.get_pad_text("throw"), Settings.get_pad_text("build_undo"),
		Settings.get_pad_text("pause"), Settings.get_pad_text("tablet"), Settings.get_pad_text("interact")]
	Settings.on_steam_deck = true
	var deck := [Settings.get_pad_text("camera_left"), Settings.get_pad_text("throw"), Settings.get_pad_text("build_undo"),
		Settings.get_pad_text("pause"), Settings.get_pad_text("tablet"), Settings.get_pad_text("interact")]
	check(xbox == ["LB", "RB", "LT", "Start", "Back", "X"], "con un mando de Xbox, sus nombres %s" % [xbox])
	check(deck == ["L1", "R1", "L2", tr("PAD_DECK_MENU"), tr("PAD_DECK_VIEW"), "X"] and tr("PAD_DECK_MENU") != "PAD_DECK_MENU",
		"en la Steam Deck, los de la Deck (L1, R1, L2, Menú, Vista; A, B, X, Y son iguales) %s" % [deck])
	var was_pad := Settings.using_pad
	Settings.set_using_pad(true)
	check(Settings.key_text("{right_click}: x") == "R1: x", "las ayudas con el mando usan esos nombres (R1 en vez del clic derecho)")
	# Ronda 2: las ayudas que nombran botones sin acción reasignable (la ayuda en pantalla con el mando, la del
	# modo construir y "Cómo jugar") también dicen los de la Deck, en los dos idiomas.
	var locale := TranslationServer.get_locale()
	var bad_words := RegEx.create_from_string("(^|[^A-Za-z])(LB|RB|LT|RT|Start|Back)([^A-Za-z]|$)")
	for lang in ["es", "en"]:
		TranslationServer.set_locale(lang)
		var menu := tr("PAD_DECK_MENU")
		var view := tr("PAD_DECK_VIEW")
		Settings.on_steam_deck = false
		var help_x := Settings.key_text(tr("HELP_PAD"))
		var build_x := Settings.key_text(tr("BUILD_HELP_PAD"))
		var howto_x := Settings.key_text(tr("HOWTO_CONTROLS"), true)
		check(help_x.contains("RB: ") and help_x.contains("Start: ") and help_x.contains("Back: ")
			and build_x.contains("LT: ") and build_x.contains("LB/RB: ") and build_x.contains("Start: ")
			and howto_x.contains(", Back ") and howto_x.contains(", Start "),
			"(%s) con un mando de Xbox, las ayudas dicen RB, LT, LB, Start y Back" % lang)
		Settings.on_steam_deck = true
		var help_d := Settings.key_text(tr("HELP_PAD"))
		var build_d := Settings.key_text(tr("BUILD_HELP_PAD"))
		var howto_d := Settings.key_text(tr("HOWTO_CONTROLS"), true)
		check(help_d.contains("R1: ") and help_d.contains(menu + ": ") and help_d.contains(view + ": ")
			and bad_words.search(help_d) == null and not help_d.contains("{"),
			"(%s) en la Deck, la ayuda del mando dice R1, %s y %s: %s" % [lang, menu, view, help_d.replace("\n", " / ")])
		check(build_d.contains("L2: ") and build_d.contains("L1/R1: ") and build_d.contains(menu + ": ")
			and bad_words.search(build_d) == null and not build_d.contains("{"),
			"(%s) en la Deck, la ayuda del modo construir dice L2, L1/R1 y %s" % [lang, menu])
		check(howto_d.contains(", %s " % view) and howto_d.contains(", %s " % menu) and bad_words.search(howto_d.get_slice("\n", 3)) == null
			and not howto_d.contains("{"), "(%s) en la Deck, \"Cómo jugar\" dice %s y %s para el mando" % [lang, view, menu])
	TranslationServer.set_locale(locale)
	Settings.set_using_pad(was_pad)
	Settings.on_steam_deck = was_deck
	var typing: Array[String] = []
	for dir in ["res://ui", "res://world", "res://npc", "res://player", "res://autoload"]:
		for path in _p8_files(dir):
			var text := FileAccess.get_file_as_string(path)
			for word in ["LineEdit", "TextEdit", "SpinBox"]:
				if text.contains(word):
					typing.append("%s (%s)" % [path, word])
	check(typing.is_empty(), "no hay campos para escribir (si se agrega uno, debe abrir el teclado de Steam) %s" % [typing])


func _p8_files(dir_path: String) -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return out
	for sub in dir.get_directories():
		out.append_array(_p8_files(dir_path.path_join(sub)))
	for f in dir.get_files():
		if f.get_extension() in ["gd", "tscn"]:
			out.append(dir_path.path_join(f))
	return out


# --- Paso 9: kit de pruebas con jugadores ----------------------------------------------------------

const P9_LOG_DIR := "user://test_registro"
const P9_REPORT_DIR := "user://test_reportes"


## Las pruebas escriben el registro y los reportes en carpetas aparte (no tocan las del jugador).
func _p9_dirs(on: bool) -> void:
	SessionLog.log_dir = P9_LOG_DIR if on else SessionLog.LOG_DIR
	SessionLog.report_dir = P9_REPORT_DIR if on else SessionLog.REPORT_DIR
	if not on:
		for dir_path in [P9_LOG_DIR, P9_REPORT_DIR]:
			_p9_remove_tree(ProjectSettings.globalize_path(dir_path))


func _p9_remove_tree(abs_path: String) -> void:
	var dir := DirAccess.open(abs_path)
	if dir == null:
		return
	for sub in dir.get_directories():
		_p9_remove_tree(abs_path.path_join(sub))
	for f in dir.get_files():
		dir.remove(f)
	DirAccess.remove_absolute(abs_path)


func _p9_report_folders() -> Array:
	var dir := DirAccess.open(P9_REPORT_DIR)
	return [] if dir == null else Array(dir.get_directories()).filter(func(n: String) -> bool: return n.begins_with("reporte_"))


func _p9_log_text() -> String:
	return FileAccess.get_file_as_string(SessionLog.path) if SessionLog.path != "" else ""


## Antes de jugar la primera vez se pregunta si se guarda el registro; sin aceptar no se escribe nada.
## B (o Esc) es "No"; la respuesta queda en Opciones y ahí se cambia.
func _test_session_log_consent() -> void:
	print("-- Fase 12: registro de la sesión solo si el jugador acepta")
	_p9_dirs(true)
	check(int(Settings.DEFAULTS.session_log) == -1, "de fábrica el registro está sin preguntar")
	Settings.set_value("session_log", -1)
	check(not SessionLog.enabled() and SessionLog.path == "", "sin preguntar no hay registro")
	var menu: Node = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	# Una escena vacía: en las pruebas no se cambia de escena al responder.
	menu.go_play("")
	await get_tree().process_frame
	check(menu._log_root.visible and not menu._menu_root.visible and get_viewport().gui_get_focus_owner() == menu._log_no,
		"al ir a jugar por primera vez sale la pregunta, con el foco en 'No, gracias'")
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	root.content_scale_factor = 1.2
	var cut: Array[String] = []
	for lang in ["es", "en"]:
		Settings.set_value("language", lang)
		root.content_scale_factor = 1.2  # Cambiar una opción vuelve a poner el tamaño del texto de Opciones.
		await _expect_fits(menu._log_root, "pregunta del registro (%s)" % lang, cut)
	Settings.set_value("language", "es")
	root.size = old_size
	root.content_scale_factor = old_scale
	check(cut.is_empty(), "la pregunta cabe en la Steam Deck en español e inglés %s" % [cut])
	_p7_push(_p7_pad(JOY_BUTTON_B))
	await get_tree().process_frame
	check(not menu._log_root.visible and int(Settings.get_value("session_log")) == 0 and SessionLog.path == "",
		"B responde que no: no se guarda nada")
	Settings.set_value("session_log", -1)
	menu.go_play("")
	await get_tree().process_frame
	var yes: Button = menu._log_root.find_children("*", "Button", true, false).filter(
		func(b: Button) -> bool: return b.text == "SESSION_LOG_YES")[0]
	yes.pressed.emit()
	check(int(Settings.get_value("session_log")) == 1 and SessionLog.path.begins_with(P9_LOG_DIR)
		and FileAccess.file_exists(SessionLog.path), "al aceptar se abre un archivo de registro en la carpeta del juego")
	check(_p9_log_text().contains("Empieza la sesión") and _p9_log_text().contains(str(ProjectSettings.get_setting("application/config/version"))),
		"el registro empieza con la versión del juego")
	menu.queue_free()
	await get_tree().process_frame
	# Opciones: la casilla muestra la respuesta y la cambia.
	var options := OptionsMenu.new()
	add_child(options)
	var box: CheckButton = null
	var labels := options.find_children("*", "Label", true, false)
	for l in labels:
		if (l as Label).text == "OPT_SESSION_LOG":
			var parent := l.get_parent()
			box = parent.get_child(l.get_index() + 1) as CheckButton
	check(box != null and box.button_pressed, "en Opciones está la casilla del registro, marcada")
	if box:
		var old_path := SessionLog.path
		box.button_pressed = false
		check(int(Settings.get_value("session_log")) == 0 and SessionLog.path == "", "al desmarcarla se deja de escribir")
		check(FileAccess.get_file_as_string(old_path).contains("El jugador apagó el registro"), "el archivo dice que se apagó")
		box.button_pressed = true
		check(SessionLog.path != "" and SessionLog.path != old_path, "al marcarla otra vez empieza otro archivo")
	options.free()
	Settings.set_value("session_log", 0)
	_p9_dirs(false)


## Lo que pide el Paso 9: tiempo por día, dónde se atasca y en qué momento cierra el juego.
func _test_session_log_contents() -> void:
	print("-- Fase 12: qué anota el registro de la sesión")
	_p9_dirs(true)
	GameState.new_game()
	Settings.set_value("session_log", 1)
	GameState.day_started.emit(GameState.day)
	SessionLog.objective("Venda 3 pescados más")
	SessionLog.objective("Venda 2 pescados más")
	SessionLog.objective("Prepare el pedido del cliente")
	var arrow_target := Node3D.new()
	arrow_target.name = "Mesa"
	SessionLog.arrow(arrow_target)
	arrow_target.free()
	# Atascado: el mismo objetivo mucho rato jugando (sin pausa).
	GameState.day_running = true
	SessionLog._objective_seconds = SessionLog.STUCK_SECONDS - 0.001
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().paused = true
	var stuck_seconds := SessionLog._objective_seconds
	await get_tree().process_frame
	await get_tree().process_frame
	check(is_equal_approx(SessionLog._objective_seconds, stuck_seconds), "en pausa no cuenta como atascado")
	get_tree().paused = false
	GameState.day_running = false
	# Un fin de día completo (con un resumen a medias, un resumen abierto de otra prueba se caía).
	var day_end := GameState.get_summary()
	day_end["profit"] = 42.0
	day_end["served"] = 7
	GameState.day_ended.emit(day_end)
	SessionLog._notification(NOTIFICATION_WM_CLOSE_REQUEST)
	var text := _p9_log_text()
	var lines := text.split("\n", false)
	check(text.contains("Empieza el día 1 en "), "anota cuándo empieza cada día y dónde")
	check(text.count("Objetivo: «Venda") == 1 and text.contains("Objetivo: «Prepare el pedido del cliente»"),
		"anota el objetivo cuando cambia (si solo cambia un número, no)")
	check(text.contains("Sale la flecha dorada sobre «Mesa»"), "anota cuándo sale la flecha dorada")
	check(text.contains("Atascado: 3 min jugando con el mismo objetivo: «Prepare el pedido del cliente»"), "anota dónde se atasca")
	check(text.contains("Termina el día 1: duró ") and text.contains("en pausa o menús") and text.contains("atendidos 7"),
		"anota cuánto duró el día (y cuánto en pausa)")
	check(lines.size() > 0 and lines[-1].contains("Cierra la ventana del juego: día 1"), "la última línea dice en qué momento cerró el juego")
	var stamp := RegEx.create_from_string("^[0-9]{2}:[0-9]{2}:[0-9]{2}  ")
	var line_ok := Array(lines).all(func(l: String) -> bool: return stamp.search(l) != null)
	check(line_ok, "cada línea empieza con la hora de la sesión")
	# Solo se guardan los últimos registros.
	for i in SessionLog.KEEP_LOGS + 3:
		var f := FileAccess.open("%s/sesion_2000-01-01_00-00-%02d_000.txt" % [P9_LOG_DIR, i], FileAccess.WRITE)
		f.store_line("viejo")
		f.close()
	SessionLog._prune(P9_LOG_DIR, SessionLog.KEEP_LOGS)
	var left := DirAccess.get_files_at(P9_LOG_DIR)
	check(left.size() == SessionLog.KEEP_LOGS and not Array(left).has("sesion_2000-01-01_00-00-00_000.txt"),
		"se guardan solo los últimos %d registros (se borran los más viejos)" % SessionLog.KEEP_LOGS)
	# Revisión del Paso 9, ronda 2: con el reloj del PC atrás (registros con fecha "del futuro"), el registro
	# que se acaba de abrir no se borra al podar.
	for i in SessionLog.KEEP_LOGS:
		var future := FileAccess.open("%s/sesion_2099-01-01_00-00-%02d_000.txt" % [P9_LOG_DIR, i], FileAccess.WRITE)
		future.store_line("del futuro")
		future.close()
	SessionLog._open()
	left = DirAccess.get_files_at(P9_LOG_DIR)
	check(SessionLog.path != "" and FileAccess.file_exists(SessionLog.path) and _p9_log_text().contains("Empieza la sesión")
		and left.size() == SessionLog.KEEP_LOGS,
		"con el reloj del PC atrás, el registro nuevo no se borra al podar (quedan %d)" % left.size())
	# Ronda 3: la sesión siguiente tampoco borra la anterior (primero se van los "del futuro"), y lo que no es un
	# registro no se toca.
	for other in ["LEEME.txt", "notas_de_la_prueba.txt"]:
		FileAccess.open(P9_LOG_DIR.path_join(other), FileAccess.WRITE).store_string("del equipo")
	var first_session := SessionLog.path
	await get_tree().create_timer(0.05).timeout
	SessionLog._open()
	left = DirAccess.get_files_at(P9_LOG_DIR)
	var sessions := Array(left).filter(func(n: String) -> bool: return n.begins_with("sesion_"))
	check(SessionLog.path != first_session and FileAccess.file_exists(first_session) and FileAccess.file_exists(SessionLog.path)
		and sessions.size() == SessionLog.KEEP_LOGS and Array(left).has("LEEME.txt") and Array(left).has("notas_de_la_prueba.txt"),
		"la sesión siguiente no borra la anterior (se van primero los \"del futuro\": quedan %d registros) y lo que no es un registro queda" % sessions.size())
	# La Prueba de rendimiento (G1) no anota días ni objetivos en el registro del jugador (revisión del montaje de
	# los Pasos 5 a 11: eran cinco "Empieza el día" falsos): una línea al empezar y otra al terminar.
	SessionLog._open()
	Settings.begin_measuring()
	GameState.quick_test = true  # como en la Prueba: nada se guarda
	GameState.day_started.emit(GameState.day)
	SessionLog.objective("Venda 3 pescados más")
	GameState.day_ended.emit(GameState.get_summary())
	GameState.quick_test = false
	Settings.end_measuring()
	await get_tree().process_frame
	GameState.day_started.emit(GameState.day)
	var bench_text := _p9_log_text()
	check(bench_text.contains("Empieza la Prueba de rendimiento") and bench_text.contains("Termina la Prueba de rendimiento")
		and not bench_text.contains("Objetivo: «Venda") and bench_text.count("Empieza el día") == 1,
		"la Prueba de rendimiento no anota días ni objetivos en el registro (solo cuándo empieza y termina) %s" % [
			bench_text.replace("\n", " | ").right(400)])
	# Un lugar abierto con F6 en el editor (quick_test, sin medir) es un día normal, no la Prueba (ronda 2).
	SessionLog._open()
	GameState.quick_test = true
	GameState.day_started.emit(GameState.day)
	GameState.quick_test = false
	var quick_text := _p9_log_text()
	check(not quick_text.contains("Prueba de rendimiento") and quick_text.count("Empieza el día") == 1,
		"un lugar abierto con F6 en el editor se anota como un día normal, no como la Prueba de rendimiento")
	Settings.set_value("session_log", 0)
	_p9_dirs(false)
	GameState.new_game()


## F8: una carpeta con la captura, el registro, la versión (y la partida y el registro del motor).
func _test_bug_report() -> void:
	print("-- Fase 12: F8 guarda un reporte de error")
	_p9_dirs(true)
	check(Settings.RESERVED_ACTIONS.has("bug_report") and InputMap.has_action("bug_report"), "F8 es una tecla fija")
	var f8 := InputEventKey.new()
	f8.physical_keycode = KEY_F8
	f8.keycode = KEY_F8
	check(Settings.binding_conflict("interact", f8) == "bug_report", "F8 no se puede usar para otra acción")
	GameState.new_game()
	SaveGame.save()
	Settings.set_value("session_log", 0)
	var folder := SessionLog.save_report()
	check(folder.begins_with(P9_REPORT_DIR) and DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(folder)), "se crea la carpeta del reporte")
	var version := FileAccess.get_file_as_string(folder + "/version.txt")
	check(version.contains(str(ProjectSettings.get_setting("application/config/version"))) and version.contains("Tarjeta de video")
		and version.contains("Partida: ranura"), "version.txt dice la versión, la tarjeta de video y cómo iba la partida")
	check(FileAccess.get_file_as_string(folder + "/registro.txt").contains("apagado"), "con el registro apagado, registro.txt lo dice (y cómo iba)")
	check(FileAccess.file_exists(folder + "/partida.json"), "el reporte lleva una copia de la partida")
	Settings.set_value("session_log", 1)
	SessionLog.write("Línea de prueba antes de F8")
	var before := SessionLog.last_report
	f8.pressed = true
	Input.parse_input_event(f8)
	await get_tree().process_frame
	var release := f8.duplicate() as InputEventKey
	release.pressed = false
	Input.parse_input_event(release)
	await get_tree().process_frame
	var pressed_folder := SessionLog.last_report
	check(pressed_folder != before and FileAccess.get_file_as_string(pressed_folder + "/registro.txt").contains("Línea de prueba antes de F8"),
		"al pulsar F8 se guarda el reporte con el registro de la sesión")
	check(SessionLog._toast_card.visible and SessionLog._toast.text.contains(ProjectSettings.globalize_path(pressed_folder)),
		"un aviso dice dónde quedó el reporte")
	check(_p9_log_text().contains("F8: reporte de error guardado"), "el registro anota el reporte")
	# Revisión del Paso 9: otra F8 enseguida no hace otro reporte, y quedan solo los últimos 20.
	var reports := _p9_report_folders().size()
	Input.parse_input_event(f8)
	await get_tree().process_frame
	Input.parse_input_event(release)
	await get_tree().process_frame
	check(_p9_report_folders().size() == reports and SessionLog.last_report == pressed_folder,
		"otra F8 enseguida no hace otro reporte (se pulsó dos veces)")
	var base := ProjectSettings.globalize_path(P9_REPORT_DIR)
	for i in 25:
		var old_folder := base.path_join("reporte_2000-01-01_00-00-%02d_000" % i)
		DirAccess.make_dir_recursive_absolute(old_folder)
		FileAccess.open(old_folder.path_join("captura.png"), FileAccess.WRITE).store_string("x")
	DirAccess.make_dir_recursive_absolute(base.path_join("otra_carpeta"))
	FileAccess.open(base.path_join("otra_carpeta/nota.txt"), FileAccess.WRITE).store_string("x")
	var newest := SessionLog.save_report()
	var folders := _p9_report_folders()
	check(folders.size() == SessionLog.KEEP_REPORTS and folders.has(newest.get_file()) and not folders.has("reporte_2000-01-01_00-00-00_000")
		and DirAccess.dir_exists_absolute(base.path_join("otra_carpeta")),
		"quedan los últimos %d reportes (se borran los más viejos; lo que no es un reporte no se toca): %d" % [SessionLog.KEEP_REPORTS, folders.size()])
	# Revisión del Paso 9, ronda 2: con el reloj del PC atrás (reportes con fecha "del futuro"), el reporte
	# que se acaba de hacer no se borra al podar.
	for i in SessionLog.KEEP_REPORTS:
		var future := base.path_join("reporte_2099-01-01_00-00-%02d_000" % i)
		DirAccess.make_dir_recursive_absolute(future)
		FileAccess.open(future.path_join("captura.png"), FileAccess.WRITE).store_string("x")
	var behind := SessionLog.save_report()
	folders = _p9_report_folders()
	check(behind != "" and DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(behind))
		and FileAccess.file_exists(behind + "/version.txt") and folders.has(behind.get_file())
		and folders.size() == SessionLog.KEEP_REPORTS,
		"con el reloj del PC atrás, el reporte nuevo no se borra al podar (quedan %d)" % folders.size())
	# Ronda 3: los reportes siguientes tampoco borran los anteriores (primero se van los "del futuro").
	var later_reports: Array[String] = [behind]
	for i in 2:
		await get_tree().create_timer(0.05).timeout
		later_reports.append(SessionLog.save_report())
	folders = _p9_report_folders()
	check(later_reports.all(func(f: String) -> bool: return f != "" and folders.has(f.get_file()))
		and folders.size() == SessionLog.KEEP_REPORTS,
		"con el reloj atrás, tres F8 seguidas quedan las tres (se van primero los \"del futuro\"; quedan %d)" % folders.size())
	SessionLog._toast_left = 0.0
	SessionLog._toast_card.visible = false
	Settings.set_value("session_log", 0)
	SaveGame.delete()
	_p9_dirs(false)
	GameState.new_game()


## Nada se envía por internet: el código del juego no usa clases de red (Steam lo maneja su cliente).
func _test_no_network() -> void:
	print("-- Fase 12: el juego no envía nada por internet")
	var found: Array[String] = []
	for dir in ["res://ui", "res://world", "res://npc", "res://player", "res://autoload", "res://data"]:
		for path in _p8_files(dir):
			var text := FileAccess.get_file_as_string(path)
			for word in ["HTTPRequest", "HTTPClient", "StreamPeerTCP", "StreamPeerTLS", "TCPServer", "PacketPeerUDP", "UDPServer",
					"WebSocketPeer", "WebRTC", "ENetConnection", "ENetMultiplayerPeer", "shell_open"]:
				if text.contains(word):
					found.append("%s (%s)" % [path, word])
	check(found.is_empty(), "sin clases de red ni enlaces que abran otros programas %s" % [found])


## El juego exportado: los recursos van como texto. Convertidos a binario, la paleta de colores
## (art/palette.tres) perdía sus datos y en el .exe todo lo que la usa salía magenta (D-214). La prueba
## de humo del juego exportado es tools/exportar/prueba_humo.sh.
func _test_export_settings() -> void:
	print("-- Fase 12: ajustes de la exportación")
	check(ProjectSettings.get_setting("editor/export/convert_text_resources_to_binary", true) == false,
		"al exportar, los recursos de texto no se convierten a binario (la paleta perdía sus colores)")
	var presets := ConfigFile.new()
	check(presets.load("res://export_presets.cfg") == OK, "existe export_presets.cfg")
	var names: Array[String] = []
	for section in presets.get_sections():
		if presets.has_section_key(section, "name"):
			names.append(str(presets.get_value(section, "name")))
			var exclude := str(presets.get_value(section, "exclude_filter", ""))
			check(exclude.contains("tests/*") and exclude.contains("docs/*"), "%s: no lleva las pruebas ni los documentos" % presets.get_value(section, "name"))
	check(names.has("Windows") and names.has("Windows Demo"), "hay versión de Windows y demo (%s)" % [names])


# --- Paso 10: la demo, Steam y la nube --------------------------------------------------------------

## Steam de mentira para probar el overlay de la tienda (GodotSteam pide el App ID y un flag).
class P10FakeSteam:
	var calls: Array = []
	var overlay := true

	func activateGameOverlayToStore(app_id: int = 0, flag: int = 0) -> void:
		calls.append([app_id, flag])

	func isOverlayEnabled() -> bool:
		return overlay

	func run_callbacks() -> void:
		pass


## La demo (Paso 10): el resumen dice cuántos días quedan; el último día lo avisa al empezar; su resumen
## no planea mañana (ni el mapa ni dónde trabajar) y su botón lleva a la página del fin de la demo, con
## lo logrado, el juego completo y la lista de deseados, que cabe en la Steam Deck en español e inglés.
func _test_demo_end() -> void:
	print("-- Fase 12: el final de la demo")
	GameState.new_game()
	GameState.demo_override = true
	var days := GameState.balance.demo_days
	var site: Node = await _open_site()
	var summary: DaySummary = site.menus["summary"]
	GameState.day = 2
	summary.show_summary(GameState.get_summary())
	check(summary._tomorrow.text.contains(tr("DEMO_DAYS_LEFT") % (days - 2)) and summary._zones_scroll.visible
		and summary._map_button.visible, "en la demo, el resumen dice cuántos días quedan y deja elegir dónde trabajar")
	summary.close()
	GameState.day = days - 1
	GameState.end_day()
	await get_tree().process_frame
	check(summary.visible and summary._tomorrow.text.contains(tr("DEMO_TOMORROW_LAST")) and summary._next_button.text == "SUMMARY_NEXT_DAY",
		"el penúltimo día avisa que mañana es el último")
	summary.close()
	site.start_next_day("barrio")
	check(GameState.day == days and site.hud.get_toast_text().contains(tr("DEMO_LAST_DAY")),
		"el último día lo dice el aviso de la mañana (%s)" % site.hud.get_toast_text().replace("\n", " / "))
	GameState.lifetime["served"] = 57
	GameState.end_day()
	await get_tree().process_frame
	check(summary.visible and summary._plan_title.text == "DEMO_END_PLAN_TITLE" and summary._tomorrow.text.begins_with(tr("DEMO_END"))
		and summary._tomorrow.text.contains(tr("SUMMARY_AUTOSAVE")) and not summary._zones_scroll.visible and not summary._zones_title.visible and not summary._map_button.visible
		and summary._next_button.text == "DEMO_END_BUTTON",
		"el resumen del último día no planea mañana: dice que terminó la demo, que el día quedó guardado y su botón la termina")
	summary._focus_blocked_until = 0
	var tablet := InputEventAction.new()
	tablet.action = "tablet"
	tablet.pressed = true
	summary._input(tablet)
	check(not site.menus["map"].visible, "al final de la demo la tecla del mapa no abre el mapa")
	summary._on_next_day()
	var page: DemoEndPage = summary.demo_end
	check(page != null and page.visible and not summary.visible and get_tree().paused, "\"Terminar la demo\" abre la página del fin de la demo")
	if page == null:
		GameState.demo_override = false
		await _close_site(site)
		return
	check(page._stats.text.contains(str(days)) and page._stats.text.contains("57") and page._stats.text.contains(GameState.format_money(GameState.money)),
		"la página dice lo que logró: días, clientes y dinero (%s)" % page._stats.text.replace("\n", " / "))
	check(not page._store_button.visible, "sin Steam no sale el botón de la tienda (solo la invitación escrita)")
	check(page._back_button.pressed.get_connections().any(func(c: Dictionary) -> bool: return (c.callable as Callable).get_method() == "_back_to_menu"),
		"\"Volver al menú principal\" está conectado")
	await get_tree().create_timer(page.focus_delay + 0.1, true).timeout
	check(get_viewport().gui_get_focus_owner() == page._back_button, "el foco llega a \"Volver al menú principal\" (con mando o teclado)")
	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	page._unhandled_input(ev)
	check(page.visible, "Esc o B no la cierran (hay que elegir)")
	var root := get_tree().root
	var old_size := root.size
	var old_scale := root.content_scale_factor
	root.size = Vector2i(1280, 800)
	root.content_scale_factor = 1.2
	var cut: Array[String] = []
	page.save_failed = true
	for lang in ["es", "en"]:
		Settings.set_value("language", lang)
		root.content_scale_factor = 1.2  # Cambiar una opción vuelve a poner el tamaño del texto de Opciones.
		page.open()
		await _expect_fits(page, "fin de la demo con la nota de que no se guardó (%s)" % lang, cut)
	page.save_failed = false
	Settings.set_value("language", "es")
	root.size = old_size
	root.content_scale_factor = old_scale
	check(cut.is_empty(), "la página del fin de la demo cabe en la Steam Deck en español e inglés %s" % [cut])
	for key in ["DEMO_END_TITLE", "DEMO_END_FULL", "DEMO_END_WISHLIST", "DEMO_END_STORE", "DEMO_END_BACK"]:
		TranslationServer.set_locale("en")
		var en := tr(key)
		TranslationServer.set_locale("es")
		check(en != key and en != tr(key), "%s está en inglés y en español" % key)
	check(tr("DEMO_END_WISHLIST").contains("lista de deseados"), "la invitación habla de la lista de deseados de Steam")
	GameState.demo_override = false
	await _close_site(site)
	GameState.new_game()


## La partida de la demo sigue en el juego completo: es la misma partida, en la misma carpeta; sin la
## demo se carga y se sigue jugando sin el límite de días ni de lugares.
func _test_demo_save_full_game() -> void:
	print("-- Fase 12: la partida de la demo sigue en el juego completo")
	_clean_slot()
	GameState.new_game()
	GameState.demo_override = true
	GameState.day = GameState.balance.demo_days - 1
	GameState.money = 4321.0
	GameState.lifetime["served"] = 75
	check(SaveGame.save(), "en la demo la partida se guarda")
	GameState.demo_override = false
	GameState.new_game()
	check(SaveGame.load_into_game() and GameState.day == GameState.balance.demo_days - 1 and is_equal_approx(GameState.money, 4321.0)
		and int(GameState.lifetime.get("served", 0)) == 75, "el juego completo carga la partida de la demo")
	GameState.day = GameState.balance.demo_days + 3
	GameState.reputation = 5.0
	check(not GameState.is_demo_over() and GameState.zone_unlock_problem("giron") != "DEMO_LOCKED"
		and GameState.local_purchase_problem("casa_esperanza") != "DEMO_LOCKED", "y sigue sin el límite de días ni de lugares de la demo")
	_clean_slot()
	GameState.new_game()


## Revisión del Paso 10, ronda 2: en la demo, el mapa dice por qué no se puede comprar (y el menú del letrero SE
## VENDE, por si algún día la casa o el local de la plaza tienen uno: hoy solo lo tiene el local del barrio)
## lo que no está en la demo (la casa y el local de la plaza), aunque alcance la plata y la reputación.
func _test_demo_locked_lots() -> void:
	print("-- Fase 12: en la demo, el mapa dice qué no está en la demo")
	GameState.new_game()
	GameState.demo_override = true
	GameState.reputation = 5.0
	GameState.money = 100000.0
	GameState.unlocked_zones = ["barrio", "plaza"] as Array[String]
	var map := CityMapMenu.new()
	add_child(map)
	var for_sale := PropertyMenu.new()
	add_child(for_sale)
	var locked: Array[String] = []
	for l in GameState.locals:
		if not GameState.DEMO_LOCALS.has(l.id):
			locked.append(l.id)
	check(locked.size() >= 2, "hay lotes que no están en la demo (%s)" % [locked])
	for id in locked:
		map.open()
		map.select(id)
		var map_ok := map._buy.disabled and map._message.text == tr("DEMO_LOCKED")
		map.close()
		for_sale.open_for(id)
		check(map_ok and for_sale._buy.disabled and for_sale._message.text == tr("DEMO_LOCKED"),
			"%s: en el mapa (y en el menú del letrero), \"Comprar\" apagado y \"%s\"" % [id, tr("DEMO_LOCKED")])
		for_sale.close()
	map.open()
	map.select(GameState.DEMO_LOCALS[0])
	check(not map._buy.disabled and map._message.text == "", "el local del barrio sí se compra en la demo")
	map.close()
	map.free()
	for_sale.free()
	get_tree().paused = false
	GameState.demo_override = false
	GameState.new_game()


## Revisión del Paso 10: el último día de la demo se guarda al terminar (con el juego completo se sigue en el
## día 8) y la demo no abre partidas que ya pasaron sus días: ni la suya terminada ni una del juego completo.
func _test_demo_last_day_saved() -> void:
	print("-- Fase 12: el último día de la demo se guarda y la demo no abre partidas de más días")
	var days := GameState.balance.demo_days
	for n in range(1, SaveGame.SLOTS + 1):
		SaveGame.select_slot(n)
		_clean_slot()
	# Ranura 1: la demo terminada (el último día, guardado al terminar como lo deja el resumen).
	SaveGame.select_slot(1)
	GameState.new_game()
	GameState.demo_override = true
	var site: Node = await _open_site()
	GameState.day = days
	site.set("autosave", true)
	var saved: bool = site._save_finished_day()
	site.set("autosave", false)
	await _close_site(site)
	var menu_script: GDScript = load("res://ui/main_menu.gd")
	var demo_done := SaveGame.read_slot(1)
	check(saved and int(demo_done.get("day", 0)) == days and bool(demo_done.get("day_finished", false))
		and menu_script.shown_day(demo_done) == days + 1, "el último día de la demo se guarda al terminar (sigue en el día %d)" % (days + 1))
	# Ranura 2: una partida de la demo en el día 3; ranura 3: una del juego completo en el día 12 (la más reciente).
	GameState.new_game()
	GameState.day = 3
	SaveGame.select_slot(2)
	SaveGame.save()
	GameState.new_game()
	GameState.day = 12
	SaveGame.select_slot(3)
	SaveGame.save()
	check(menu_script.demo_blocks(SaveGame.read_slot(1)) and menu_script.demo_blocks(SaveGame.read_slot(3))
		and not menu_script.demo_blocks(SaveGame.read_slot(2)),
		"la demo no abre la suya terminada (día %d) ni la del juego completo (día 12); la del día 3 sí" % (days + 1))
	var menu: Node = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	for i in 3:
		await get_tree().process_frame
	check(SaveGame.latest_slot() == 3 and menu._latest == 2 and menu._continue_button.text == tr("MENU_CONTINUE_DAY") % 3,
		"en la demo, Continuar lleva a la última partida que la demo puede abrir (%s)" % menu._continue_button.text)
	menu.open_slots("load")
	await get_tree().process_frame
	var rows: Array = menu._slots_box.get_children()
	var note := tr("SLOT_DEMO_FULL_GAME") % days
	check(rows.size() == 3 and (rows[0].get_child(1) as Button).disabled and (rows[0].get_child(0) as Label).text.contains(note)
		and not (rows[1].get_child(1) as Button).disabled and not (rows[1].get_child(0) as Label).text.contains(note)
		and (rows[2].get_child(1) as Button).disabled and (rows[2].get_child(0) as Label).text.contains(note),
		"en la lista, esas dos no se cargan y dicen que se siguen en el juego completo")
	SaveGame.select_slot(2)
	menu.load_slot(3)
	check(SaveGame.slot == 2, "cargar una de esas en la demo no hace nada")
	menu.queue_free()
	await get_tree().process_frame
	# El juego completo abre todas; la de la demo terminada sigue en el día 8.
	GameState.demo_override = false
	check(not menu_script.demo_blocks(SaveGame.read_slot(1)) and not menu_script.demo_blocks(SaveGame.read_slot(3)),
		"el juego completo abre todas las partidas")
	SaveGame.select_slot(1)
	GameState.new_game()
	check(SaveGame.load_into_game() and GameState.day == days + 1 and not GameState.is_demo_over(),
		"con el juego completo, la partida de la demo sigue en el día %d (día %d)" % [days + 1, GameState.day])
	for n in range(1, SaveGame.SLOTS + 1):
		SaveGame.select_slot(n)
		_clean_slot()
	SaveGame.select_slot(1)
	GameState.new_game()


## Revisión del Paso 10: las versiones exportadas no llevan builds/ (los cuadros del tráiler subían el paquete de
## 5,8 a 29 MB) y la grabación del tráiler deja builds/ fuera de lo que importa Godot.
func _test_export_without_builds() -> void:
	print("-- Fase 12: la exportación no lleva los cuadros del tráiler")
	var cfg := ConfigFile.new()
	check(cfg.load("res://export_presets.cfg") == OK, "se lee export_presets.cfg")
	var presets: Array[String] = []
	var missing: Array[String] = []
	for section in cfg.get_sections():
		if section.begins_with("preset.") and not section.ends_with(".options"):
			presets.append(str(cfg.get_value(section, "name", section)))
			if not str(cfg.get_value(section, "exclude_filter", "")).contains("builds/*"):
				missing.append(str(cfg.get_value(section, "name", section)))
	check(presets.size() >= 2 and missing.is_empty(), "las versiones %s dejan fuera builds/ %s" % [presets, missing])
	check(FileAccess.get_file_as_string("res://tools/marketing/grabar_trailer.sh").contains("touch builds/.gdignore"),
		"grabar_trailer.sh pone builds/.gdignore (Godot no importa los cuadros)")


## Al final de la demo, el botón de la tienda abre la página del juego completo en el overlay de Steam:
## solo con Steam abierto, el overlay activo y el App ID del juego completo. La demo exportada usa su
## propio App ID (fish_business/steam_app_id.demo).
func _test_steam_store_page() -> void:
	print("-- Fase 12: la página de la tienda en el overlay de Steam")
	check(not SteamService.can_open_store() and not SteamService.open_store_page(), "sin Steam no se abre nada")
	var fake := P10FakeSteam.new()
	var old_steam: Object = SteamService._steam
	var old_available := SteamService.available
	var old_id: Variant = ProjectSettings.get_setting(SteamService.FULL_GAME_APP_ID_SETTING, 0)
	SteamService._steam = fake
	SteamService.available = true
	ProjectSettings.set_setting(SteamService.FULL_GAME_APP_ID_SETTING, 0)
	check(not SteamService.can_open_store(), "sin el App ID del juego completo tampoco")
	ProjectSettings.set_setting(SteamService.FULL_GAME_APP_ID_SETTING, 1234560)
	fake.overlay = false
	check(not SteamService.can_open_store(), "con el overlay de Steam apagado tampoco (el botón no haría nada)")
	fake.overlay = true
	check(SteamService.can_open_store() and SteamService.open_store_page() and fake.calls == [[1234560, 0]],
		"con Steam abre la página del juego completo en el overlay (%s)" % [fake.calls])
	SteamService._steam = old_steam
	SteamService.available = old_available
	ProjectSettings.set_setting(SteamService.FULL_GAME_APP_ID_SETTING, old_id)
	var cfg := ConfigFile.new()
	check(cfg.load("res://project.godot") == OK and cfg.has_section_key("fish_business", "steam_app_id.demo")
		and cfg.has_section_key("fish_business", "steam_full_game_app_id"),
		"la demo tiene su propio App ID y el del juego completo en la configuración del proyecto")
	ProjectSettings.set_setting("fish_business/p10_prueba", 5)
	ProjectSettings.set_setting("fish_business/p10_prueba." + OS.get_name().to_lower(), 9)
	check(SteamService.setting_int("fish_business/p10_prueba") == 9 and SteamService.setting_int("fish_business/no_existe") == 0,
		"el App ID se lee con la variante de la característica (así la demo exportada usa el suyo)")
	ProjectSettings.set_setting("fish_business/p10_prueba." + OS.get_name().to_lower(), null)
	ProjectSettings.set_setting("fish_business/p10_prueba", null)


## Los 16 logros y la nube de Steam, como dice docs/STEAM.md: los mismos nombres de API y títulos que
## el juego, sus textos en español e inglés y sus íconos; la nube lleva las partidas y los logros (los archivos
## que escribe el juego) y nunca las opciones (son de cada computadora: revisión del Paso 10), el registro de la
## sesión ni los reportes.
func _test_achievements_and_cloud_doc() -> void:
	print("-- Fase 12: logros y nube según docs/STEAM.md")
	var doc := FileAccess.get_file_as_string("res://docs/STEAM.md")
	var table := {}
	var regex := RegEx.create_from_string("^\\| (ACH_[A-Z_]+) \\| (.+?) \\|$")
	for line in doc.split("\n"):
		var m := regex.search(line.strip_edges())
		if m:
			table[m.get_string(1)] = m.get_string(2)
	var problems: Array[String] = []
	# 16 del primer acto y, desde las Fases 13 y 14, 8 del segundo.
	check(GameState.achievements.size() == 26 and table.size() == 26, "26 logros en el juego y en docs/STEAM.md (%d y %d)" % [GameState.achievements.size(), table.size()])
	for a in GameState.achievements:
		if not table.has(a.steam_api_name):
			problems.append("%s no está en docs/STEAM.md" % a.steam_api_name)
		elif table[a.steam_api_name] != tr(a.title_key):
			problems.append("%s: «%s» en el documento y «%s» en el juego" % [a.steam_api_name, table[a.steam_api_name], tr(a.title_key)])
		for key in [a.title_key, a.description_key]:
			for lang in ["es", "en"]:
				TranslationServer.set_locale(lang)
				if tr(key) == key or tr(key).strip_edges() == "":
					problems.append("%s sin texto en %s" % [key, lang])
			TranslationServer.set_locale("es")
		for icon in ["res://marketing/logros/%s.png", "res://marketing/logros/%s_bloqueado.png"]:
			if not FileAccess.file_exists(icon % a.steam_api_name):
				problems.append("falta el ícono " + (icon % a.steam_api_name).get_file())
	check(problems.is_empty(), "cada logro coincide con docs/STEAM.md, tiene textos en español e inglés y sus dos íconos %s" % [problems])
	# Nube: los patrones del documento son los archivos que escribe el juego.
	var cloud := ""
	for line in doc.split("\n"):
		if line.contains("Auto-Cloud"):
			cloud = line
	# Los nombres de fábrica (las pruebas usan otros para no tocar los del jugador), leídos del código.
	var save_base := _p10_default("res://systems/save_game.gd", "base").get_file()
	var achievements := _p10_default("res://autoload/game_state.gd", "achievements_path").get_file()
	var settings := Settings.DEFAULT_SAVE_PATH.get_file()
	var missing: Array[String] = []
	for slot in range(1, SaveGame.SLOTS + 1):
		var file := "%s_%d.json" % [save_base, slot]
		for file_name: String in [file, file + ".bak"]:
			if not (file_name.match("partida_*.json") or file_name.match("partida_*.json.bak")):
				missing.append(file_name)
	for pattern in ["`partida_*.json`", "`partida_*.json.bak`", "`%s`" % achievements]:
		if not cloud.contains(pattern):
			missing.append(pattern)
	check(cloud != "" and missing.is_empty() and achievements == "logros.json",
		"la nube de docs/STEAM.md lleva las 3 partidas con sus copias y los logros %s" % [missing])
	check(settings == "settings.cfg" and not cloud.contains(settings) and doc.contains("**No** suban las opciones (`%s`)" % settings),
		"las opciones no van a la nube (en la Steam Deck, unas opciones del PC quitarían la pantalla completa y el texto grande)")
	for folder: String in [SessionLog.LOG_DIR, SessionLog.REPORT_DIR]:
		var dir_name := folder.get_file()
		check(not cloud.contains("`%s" % dir_name) and doc.contains("`%s/`" % dir_name), "la nube no lleva %s/ (y el documento lo dice)" % dir_name)
	check(not ProjectSettings.get_setting("application/config/use_custom_user_dir", false),
		"la carpeta del juego es Godot/app_userdata/<nombre> (la que dice docs/STEAM.md)")


## El valor de fábrica de una variable de texto de un script (`var nombre := "..."`).
func _p10_default(script_path: String, var_name: String) -> String:
	var m := RegEx.create_from_string("(?m)^(static )?var %s := \"([^\"]*)\"" % var_name).search(FileAccess.get_file_as_string(script_path))
	return m.get_string(2) if m else ""
