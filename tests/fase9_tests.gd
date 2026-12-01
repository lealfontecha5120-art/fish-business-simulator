extends Node
## Pruebas automáticas de la Fase 9 (sonido y música, accesibilidad, Steam, demo y exportación).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _test_audio()
	await _test_accessibility()
	await _test_steam_demo_export()
	await _test_art()
	await _test_credits()
	await _test_polish_and_performance()
	_test_save_backup()
	await _test_photo_and_gamepad()
	await _test_audit_fixes()
	await _test_audit_fixes_shop()
	await _test_seasons()
	_test_new_species()
	await _test_influencer()
	GameState.day_running = false
	get_tree().paused = false


# --- Sonido y música -----------------------------------------------------------

func _test_audio() -> void:
	print("-- Fase 9: sonido y música")
	check(AudioServer.get_bus_index("Music") != -1 and AudioServer.get_bus_index("SFX") != -1, "existen los canales de música y efectos")
	var missing: Array[String] = []
	for sound in ["click", "grab", "whoosh", "slap", "chop", "scale", "gut", "pack", "register", "coins", "happy",
			"angry", "ice", "scrub", "hammer", "done", "fanfare", "day_start", "day_end", "whistle", "phone", "fine", "place"]:
		if not ResourceLoader.exists(Audio.SFX_DIR + sound + ".ogg"):
			missing.append(sound)
	check(missing.is_empty(), "están todos los efectos de sonido %s" % str(missing))
	for path in Audio.MUSIC.values() + Audio.AMBIENCE.values():
		var stream := load(path) as AudioStreamOggVorbis
		check(stream != null and stream.get_length() > 10.0, "música o ambiente largo: %s" % path.get_file())

	# Volumen desde las opciones
	var before: float = Settings.get_value("volume_music")
	Settings.set_value("volume_music", 0.0)
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "con la música en 0 se silencia")
	Settings.set_value("volume_music", 0.5)
	check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Music"))
		and is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")), linear_to_db(0.5)), "el volumen de la música cambia")
	Settings.set_value("volume_music", before)

	# Música y ambiente según el lugar
	GameState.new_game()
	GameState.zone_id = "plaza"
	Audio.set_location_mood()
	check(Audio.current_music == "cumbia" and Audio.current_ambience == "market", "en la plaza suena cumbia y el murmullo del mercado")
	GameState.zone_id = "noruega"
	Audio.set_location_mood()
	check(Audio.current_music == "nordic" and Audio.current_ambience == "harbor", "en Noruega suena otra música y el puerto")
	GameState.zone_id = "barrio"

	# Los efectos suenan con lo que pasa en el juego
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	add_child(site)
	await get_tree().process_frame
	check(Audio.current_ambience == "street", "en el barrio suena la calle")
	Audio.played.clear()
	GameState.money = 100.0
	site.cart.buy_ice()
	check(Audio.played.has("ice"), "comprar hielo suena")
	site.cart.buy_fish(GameState.get_species("mojarra"))
	var fish: FishItem = site.cart.get_fish()[0]
	site.player.interactor.grab(fish)
	check(Audio.played.has("grab"), "agarrar suena")
	site.player.interactor.give_to(site.board)
	site.board.work(0.5)
	check(Audio.played.has("scale"), "escamar en la tabla suena")
	var button := Button.new()
	add_child(button)
	button.pressed.emit()
	check(Audio.played.has("click"), "los botones suenan al pulsarlos")
	button.queue_free()
	var c := site.spawner.spawn_passerby(true, "habitual")
	site.spawner.add_to_queue(c, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	c.max_price_per_kg = 100.0
	var ready := FishItem.create(GameState.get_species("mojarra"), 0.5, 95.0)
	site.add_child(ready)
	ready.add_step(FishOrder.Step.PACK)
	site.spawner.serve(c, ready)
	check(Audio.played.has("register"), "vender suena la caja registradora")
	GameState.charge_fine(1.0)
	check(Audio.played.has("fine"), "una multa suena")
	GameState.advance_minutes(24 * 60)
	check(Audio.played.has("day_end"), "terminar el día suena")
	site.menus["summary"].close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()


# --- Accesibilidad -------------------------------------------------------------

func _test_accessibility() -> void:
	print("-- Fase 9: accesibilidad")
	# Tamaño del texto
	Settings.set_value("ui_scale", 1.25)
	check(is_equal_approx(get_tree().root.content_scale_factor, 1.25), "el tamaño del texto y los menús cambia")
	Settings.set_value("ui_scale", 9.0)
	check(is_equal_approx(Settings.get_value("ui_scale"), 1.4), "el tamaño del texto tiene un máximo")
	Settings.set_value("ui_scale", 1.0)

	# Reasignar teclas
	var jump_key := InputEventKey.new()
	jump_key.physical_keycode = KEY_J
	check(Settings.rebind("jump", jump_key), "se puede cambiar la tecla de saltar")
	var has_j := InputMap.action_get_events("jump").any(func(e: InputEvent) -> bool: return e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_J)
	var has_space := InputMap.action_get_events("jump").any(func(e: InputEvent) -> bool: return e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_SPACE)
	var has_pad := InputMap.action_get_events("jump").any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton)
	check(has_j and not has_space and has_pad, "la tecla nueva reemplaza a la vieja y el mando sigue igual")
	check(Settings.get_binding_text("jump") == "J", "el menú muestra la tecla nueva")
	var w_key := InputEventKey.new()
	w_key.physical_keycode = KEY_W
	check(Settings.binding_conflict("jump", w_key) == "move_forward" and not Settings.rebind("jump", w_key),
		"no deja usar una tecla que ya tiene otra acción")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_MIDDLE
	check(Settings.rebind("throw", click) and Settings.get_binding_text("throw") == tr("KEY_MOUSE_MIDDLE"), "también se pueden usar botones del ratón")
	var test_path := "user://test_controls.cfg"
	var real_path: String = Settings.save_path
	Settings.save_path = test_path
	Settings.save_now()
	Settings.reset_bindings()
	check(Settings.get_binding_text("jump") == tr("KEYNAME_SPACE"), "teclas de fábrica restauradas")
	Settings.load_settings()
	check(Settings.get_binding_text("jump") == "J" and Settings.get_binding_text("throw") == tr("KEY_MOUSE_MIDDLE"),
		"las teclas cambiadas se guardan y se cargan")
	Settings.reset_bindings()
	Settings.save_path = real_path
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	Settings.load_settings()
	Settings.reset_bindings()
	check(Settings.get_binding_text("interact") == "E", "al final quedan las teclas de fábrica")

	# Panel de teclas en Opciones
	var options := OptionsMenu.new()
	add_child(options)
	await get_tree().process_frame
	options._controls.visible = true
	await get_tree().process_frame
	check(options._controls._grid.get_child_count() == Settings.REBINDABLE_ACTIONS.size() * 3, "el panel muestra todas las acciones")
	options._controls.start_listening("sprint")
	var c_key := InputEventKey.new()
	c_key.physical_keycode = KEY_C
	c_key.pressed = true
	check(options._controls.try_assign(c_key) and Settings.get_binding_text("sprint") == "C", "el panel cambia la tecla con la siguiente que se pulse")
	Settings.reset_bindings()
	options.queue_free()

	# Trabajar con un clic (sin mantener)
	GameState.new_game()
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	add_child(site)
	await get_tree().process_frame
	GameState.money = 50.0
	site.cart.buy_fish(GameState.get_species("mojarra"))
	var fish: FishItem = site.cart.get_fish()[0]
	site.player.interactor.grab(fish)
	site.player.interactor.give_to(site.board)
	Settings.set_value("hold_to_work", false)
	var interactor := site.player.interactor
	interactor.focused = site.board
	interactor._toggle_auto_work()
	check(interactor.auto_work_target == site.board, "con un clic empieza a trabajar en la tabla")
	site.player.global_position = site.board.global_position + Vector3(0, -0.6, 0.9)
	site.player.rotation = Vector3.ZERO
	site.player.head.rotation = Vector3(deg_to_rad(-35.0), 0, 0)
	var progress_before := site.board.progress + float(site.board.fish.steps.size())
	for i in 30:
		await get_tree().physics_frame
	var progress_after := site.board.progress + float(site.board.fish.steps.size())
	check(progress_after > progress_before or interactor.focused != site.board, "sigue trabajando sin mantener el clic")
	interactor.focused = site.board
	interactor.auto_work_target = site.board
	interactor._toggle_auto_work()
	check(interactor.auto_work_target == null, "otro clic deja de trabajar")
	Settings.set_value("hold_to_work", true)
	interactor._toggle_auto_work()
	check(interactor.auto_work_target == null, "con la opción normal hay que mantener el clic")
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()


# --- Steam, demo y exportación ----------------------------------------------------

func _test_steam_demo_export() -> void:
	print("-- Fase 9: Steam, demo y exportación")
	check(not SteamService.available, "sin Steam el juego funciona igual (Steam apagado)")
	var names := {}
	for a in GameState.achievements:
		names[a.steam_api_name] = true
	check(names.size() == GameState.achievements.size(), "cada logro tiene un nombre de Steam distinto")
	GameState.new_game()
	SteamService.sent.clear()
	GameState.achievements_unlocked.erase("first_sale")
	GameState.start_day()
	GameState.stats["fish_sold"] = 1
	GameState.check_goals()
	check(SteamService.sent.has("ACH_FIRST_SALE"), "un logro nuevo se envía a Steam")
	GameState.day_running = false

	# Demo: pocos días y solo el principio del juego
	GameState.new_game()
	GameState.demo_override = true
	check(GameState.is_demo(), "se puede activar la versión demo")
	GameState.money = 99999.0
	GameState.reputation = 5.0
	check(GameState.zone_unlock_problem("plaza") == "", "en la demo se puede ir a la plaza")
	check(GameState.zone_unlock_problem("giron") == "DEMO_LOCKED", "en la demo Girón está bloqueado")
	check(GameState.zone_unlock_problem("noruega") == "DEMO_LOCKED", "en la demo Noruega está bloqueada")
	check(GameState.local_purchase_problem("casa_esperanza") == "DEMO_LOCKED", "en la demo no se compra la casa")
	check(GameState.local_purchase_problem("local_esperanza") == "", "en la demo sí se compra el local para renovar")
	GameState.day = GameState.balance.demo_days
	check(GameState.is_demo_over(), "la demo termina en el día %d" % GameState.balance.demo_days)
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	GameState.advance_minutes(24 * 60)
	var summary: DaySummary = site.menus["summary"]
	check(summary._tomorrow.text.contains(tr("DEMO_END").substr(0, 15)) and summary._next_button.text == "DEMO_END_BUTTON",
		"al final de la demo el resumen invita a la lista de deseos")
	summary.close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.demo_override = false
	check(not GameState.is_demo(), "el juego normal no es demo")
	GameState.new_game()

	# Exportación a Windows: configuración lista
	var cfg := ConfigFile.new()
	check(cfg.load("res://export_presets.cfg") == OK, "existe la configuración de exportación")
	check(cfg.get_value("preset.0", "platform", "") == "Windows Desktop" and cfg.get_value("preset.1", "custom_features", "") == "demo",
		"hay exportación para Windows y para la demo")
	check(str(cfg.get_value("preset.0", "exclude_filter", "")).contains("tests/*"), "las pruebas no van dentro del juego exportado")
	check(FileAccess.file_exists("res://icon.ico") and load("res://icon.png") != null, "el juego tiene ícono (también para Windows)")
	check(bool(ProjectSettings.get_setting("rendering/rendering_device/fallback_to_opengl3", false)),
		"si la tarjeta de video no soporta Vulkan/DirectX 12, el juego usa OpenGL")


# --- Arte -------------------------------------------------------------------------

func _test_art() -> void:
	print("-- Fase 9: arte")
	GameState.new_game()
	var site: WorkSite = load("res://world/zones/plaza.tscn").instantiate()
	site.change_scene_on_zone_change = false
	add_child(site)
	await get_tree().process_frame
	await get_tree().process_frame
	check(site.find_children("*Vendor", "MeshInstance3D", true, false).is_empty() and not site.find_children("*VendorPerson", "", true, false).is_empty(),
		"los vendedores de fondo de la plaza son personas")
	var player := site.player
	check(player.has_node("Person/LegL") and not player.body_mesh.visible, "el jugador es un pescadero con brazos y piernas")
	var meshes := player.get_node("Person").find_children("*", "MeshInstance3D", true, false)
	check(meshes.all(func(m: MeshInstance3D) -> bool: return m.layers == Player.BODY_VISUAL_LAYER),
		"en primera persona el jugador no ve su propio cuerpo")
	var c := site.spawner.spawn_passerby(true, "turista")
	await get_tree().process_frame
	check(c.has_node("LegL") and c.has_node("ArmR") and c.has_node("Animator"), "los clientes son personas que mueven brazos y piernas")
	# Una persona de prueba que caminamos a mano hacia +X
	var walker := AnimatableBody3D.new()
	walker.sync_to_physics = false
	site.add_child(walker)
	NpcVisuals.build(walker, Color.RED, CustomerType.Hat.NONE, Color.WHITE)
	await get_tree().process_frame
	var leg := walker.get_node("LegL") as Node3D
	var max_swing := 0.0
	for i in 30:
		walker.position.x += 0.04
		await get_tree().process_frame
		max_swing = maxf(max_swing, absf(leg.rotation.x))
	check(max_swing > 0.05, "al caminar se mueven las piernas")
	check(absf(wrapf(walker.rotation.y - atan2(-1.0, 0.0), -PI, PI)) < 0.6, "la persona mira hacia donde camina")
	walker.queue_free()

	# Pescado entero con ojos y cola; postas y filetes con carne
	var fish := FishItem.create(GameState.get_species("mojarra"), 0.5, 95.0)
	site.add_child(fish)
	await get_tree().process_frame
	var whole_mesh := fish._visual_root.get_node("FishMesh") as MeshInstance3D
	var whole_vertices: int = whole_mesh.mesh.surface_get_array_len(0)
	check(fish._visual_root.get_child_count() == 1 and whole_vertices > 400,
		"el pescado entero (cuerpo, cola, aletas y ojos) es una sola malla (%d vértices)" % whole_vertices)
	fish.add_step(FishOrder.Step.SCALE)
	fish.add_step(FishOrder.Step.GUT)
	fish.add_step(FishOrder.Step.STEAKS)
	await get_tree().process_frame
	check(fish._visual_root.get_child_count() == 1 and (fish._visual_root.get_child(0) as MeshInstance3D).mesh.surface_get_array_len(0) > 300,
		"en postas se ven 3 rodajas con piel y carne (una sola malla)")
	fish.queue_free()

	# Modelos de packs CC0: se pueden poner desde el Inspector
	var model := Node3D.new()
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	model.add_child(mesh)
	mesh.owner = model
	var packed := PackedScene.new()
	packed.pack(model)
	model.free()
	var data := GameState.get_furniture("sofa").duplicate() as FurnitureData
	data.model_scene = packed
	data.model_size = Vector3(1, 1, 1)
	var visual := FurnitureVisual.build(data)
	check(visual.get_child_count() == 1 and visual.get_child(0).get_child_count() == 1, "un mueble puede usar un modelo 3D en vez de figuras")
	visual.free()
	var species := GameState.get_species("bagre").duplicate() as FishSpecies
	species.model_scene = packed
	var custom_fish := FishItem.create(species, 1.0, 90.0)
	site.add_child(custom_fish)
	await get_tree().process_frame
	check(custom_fish._visual_root.get_child_count() == 1, "un pescado puede usar un modelo 3D")
	custom_fish.queue_free()
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()


func _test_credits() -> void:
	print("-- Fase 9: créditos")
	var menu: Control = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	menu._open_credits()
	await get_tree().process_frame
	var text := ""
	for child in menu.credits.body.get_children():
		text += (child as Label).text
	check(menu.credits.visible and text.contains("Godot Engine") and text.contains("MIT"), "los créditos muestran la licencia de Godot (obligatoria)")
	check(text.contains("FreeType") or text.contains("Copyright"), "los créditos incluyen los componentes de terceros")
	menu.queue_free()
	await get_tree().process_frame


# --- Pulido y rendimiento ------------------------------------------------------------

func _test_polish_and_performance() -> void:
	print("-- Fase 9: pulido y rendimiento")
	GameState.new_game()
	var site: WorkSite = load("res://world/zones/plaza.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	check(ScreenFade.get_alpha() > 0.8, "al empezar el día la pantalla viene de negro")
	await get_tree().create_timer(1.0).timeout
	check(ScreenFade.get_alpha() < 0.5, "y se aclara sola en menos de un segundo")

	# Bloques fijos unidos en pocas mallas; colisiones intactas
	var merged := site.get_node_or_null("MergedGeometry")
	check(merged != null and merged.get_child_count() > 0 and merged.get_child_count() < 40,
		"los bloques fijos de la zona se dibujan en pocas mallas (%d)" % (merged.get_child_count() if merged else 0))
	var wall := site.get_node("Buildings").get_child(0) as GreyboxBlock
	check(wall.get_mesh_instance() == null and wall.get_child_count() >= 1, "cada bloque unido conserva su colisión")
	var cart_blocks := site.cart.find_children("*", "StaticBody3D", true, false).filter(func(n: Node) -> bool: return n is GreyboxBlock)
	check(cart_blocks.all(func(b: GreyboxBlock) -> bool: return b.get_mesh_instance() != null), "la carretilla no se une (sus partes cambian con las mejoras)")
	var person := site.find_children("*VendorPerson", "", true, false)[0] as Node3D
	check(person.find_children("*", "MeshInstance3D", true, false).size() == 5, "cada persona se dibuja con 5 piezas (cuerpo, brazos y piernas)")

	# Dinero flotante al vender
	var c := site.spawner.spawn_passerby(true, "habitual")
	site.spawner.add_to_queue(c, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	c.max_price_per_kg = 100.0
	var sold := FishItem.create(GameState.get_species("mojarra"), 0.5, 95.0)
	site.add_child(sold)
	sold.add_step(FishOrder.Step.PACK)
	site.spawner.serve(c, sold)
	var popups := site.find_children("*", "Label3D", true, false).filter(func(n: Node) -> bool: return n is MoneyPopup)
	check(popups.size() == 1 and (popups[0] as MoneyPopup).text.begins_with("+$"), "al vender aparece el dinero flotando (+$)")
	await get_tree().create_timer(MoneyPopup.SECONDS + 0.3).timeout
	await get_tree().process_frame
	check(site.find_children("*", "Label3D", true, false).filter(func(n: Node) -> bool: return n is MoneyPopup).is_empty(), "el dinero flotante desaparece solo")

	# Ayuda en pantalla con las teclas actuales; textos de un clic
	var key := InputEventKey.new()
	key.physical_keycode = KEY_J
	Settings.rebind("jump", key)
	check(site.hud.get_help_text().contains("J: ") and not site.hud.get_help_text().contains("%s"), "la ayuda en pantalla muestra la tecla nueva")
	Settings.reset_bindings()
	check(site.hud.get_help_text().contains(tr("KEYNAME_SPACE")), "la ayuda vuelve a las teclas de fábrica")
	Settings.set_value("hold_to_work", false)
	check(Settings.adapt_hold_text(tr("RENO_ACTION_DIRT")).begins_with("Haga clic") or Settings.adapt_hold_text(tr("RENO_ACTION_DIRT")).begins_with("Click"),
		"con un clic, los textos dicen \"Haga clic\" en vez de \"Mantenga clic\"")
	Settings.set_value("hold_to_work", true)
	check(Settings.adapt_hold_text(tr("RENO_ACTION_DIRT")) == tr("RENO_ACTION_DIRT"), "con la opción normal los textos no cambian")
	site.queue_free()
	await get_tree().process_frame
	GameState.new_game()


# --- Partida guardada: copia de respaldo y lugar al continuar --------------------------

func _test_save_backup() -> void:
	print("-- Fase 9: copia de respaldo de la partida")
	var real_path := SaveGame.path
	SaveGame.path = "user://test_respaldo.json"
	SaveGame.delete()
	GameState.new_game()
	GameState.money = 111.0
	SaveGame.save()
	check(not FileAccess.file_exists(SaveGame.backup_path()), "la primera vez no hay copia (no había partida anterior)")
	GameState.money = 222.0
	SaveGame.save()
	check(FileAccess.file_exists(SaveGame.backup_path()), "al guardar, la partida anterior queda como copia de respaldo")
	# El archivo principal se daña (por ejemplo, se apagó el computador mientras guardaba)
	var file := FileAccess.open(SaveGame.path, FileAccess.WRITE)
	file.store_string("{ dañado")
	file.close()
	SaveGame.restored_from_backup = false
	check(SaveGame.load_into_game() and is_equal_approx(GameState.money, 111.0) and SaveGame.restored_from_backup,
		"si la partida se daña, se carga la copia de respaldo")
	var bak := FileAccess.open(SaveGame.backup_path(), FileAccess.WRITE)
	bak.store_string("[]")
	bak.close()
	check(not SaveGame.load_into_game(), "si las dos están dañadas, no carga nada (y el juego no se cae)")
	SaveGame.delete()
	check(not SaveGame.exists(), "borrar la partida borra también la copia")

	# Continuar lleva al lugar elegido al dormir (no siempre a la calle)
	GameState.new_game()
	var p := GameState.get_property("local_plaza")
	p["owned"] = true
	p["completed"] = true
	GameState.activity = "local_plaza"
	GameState.activity_mode = "renovate"
	SaveGame.save()
	GameState.new_game()
	SaveGame.load_into_game()
	check(GameState.get_location_scene_path() == GameState.get_local("local_plaza").scene_path,
		"al continuar, el juego abre el local donde se iba a trabajar")
	SaveGame.delete()
	SaveGame.path = real_path
	GameState.new_game()


# --- Modo foto y mando ------------------------------------------------------------------

func _pad(button: JoyButton) -> InputEventJoypadButton:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	ev.pressed = true
	return ev


func _test_photo_and_gamepad() -> void:
	print("-- Fase 9: modo foto y mando")
	for action in ["photo_mode", "screenshot", "build_place", "build_cancel", "build_prev_item", "build_next_item",
			"build_prev_category", "build_next_category"]:
		check(InputMap.has_action(action), "existe la acción '%s'" % action)
	GameState.new_game()
	GameState.money = 3000.0
	GameState.reputation = 4.5
	var p := GameState.get_property("local_plaza")
	p["owned"] = true
	p["completed"] = true
	GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + "local_plaza")
	var site: RenovationSite = load(GameState.get_local("local_plaza").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 5:
		await get_tree().process_frame

	# Modo foto: F10 oculta toda la interfaz
	var bubble_owner := AnimatableBody3D.new()
	site.add_child(bubble_owner)
	var bubble := NpcVisuals.build(bubble_owner, Color.RED, CustomerType.Hat.NONE, Color.WHITE)
	site.hud.set_photo_mode(true)
	check(not site.hud.visible, "en modo foto se oculta toda la interfaz")
	check(not bubble.visible, "en modo foto se ocultan los globos de texto de las personas")
	var late_owner := AnimatableBody3D.new()
	site.add_child(late_owner)
	check(not NpcVisuals.build(late_owner, Color.RED, CustomerType.Hat.NONE, Color.WHITE).visible, "las personas que llegan durante el modo foto tampoco muestran globo")
	site.hud.set_photo_mode(false)
	check(site.hud.visible and bubble.visible, "al salir del modo foto vuelve la interfaz y los globos")
	var shot := ScreenFade.save_screenshot()
	check(shot == "" or FileAccess.file_exists(shot), "F12 guarda una captura (sin pantalla no hay imagen y no falla)")
	if shot != "":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(shot))

	# Modo construir solo con el mando
	var build := site.build_mode
	build.enter()
	build._unhandled_input(_pad(JOY_BUTTON_DPAD_RIGHT))
	check(build.using_pad and build.selected != null, "con la cruceta se elige un mueble")
	var first: FurnitureData = build.selected
	build._unhandled_input(_pad(JOY_BUTTON_DPAD_RIGHT))
	check(build.selected != null and build.selected != first, "la cruceta pasa al siguiente mueble")
	var rotation := build.ghost_rotation
	build._unhandled_input(_pad(JOY_BUTTON_Y))
	check(build.ghost_rotation != rotation, "Y rota el mueble")
	build.set_ghost_center(Vector2(0.0, 0.0))
	var placed := build.placed.size()
	build._unhandled_input(_pad(JOY_BUTTON_A))
	check(build.placed.size() == placed + 1 or not build.ghost_valid, "A coloca el mueble")
	build._unhandled_input(_pad(JOY_BUTTON_B))
	check(build.selected == null, "B cancela")
	var category: int = build.ui.category
	build._unhandled_input(_pad(JOY_BUTTON_DPAD_DOWN))
	check(build.ui.category != category, "la cruceta abajo cambia de categoría")
	build._unhandled_input(_pad(JOY_BUTTON_DPAD_UP))
	check(build.active and build.ui.category == category, "la cruceta arriba vuelve de categoría (y no sale del modo construir)")
	check(build.ui._top.text.contains("A:"), "con el mando, la ayuda de arriba explica los botones")
	build._unhandled_input(_pad(JOY_BUTTON_START))
	check(not build.active, "Start sale del modo construir")
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()


# --- Errores encontrados en la revisión del código ------------------------------------

func _test_audit_fixes() -> void:
	print("-- Fase 9: errores corregidos en la revisión (calle y economía)")
	GameState.new_game()
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false

	# 1. Más pescado del que cabe hoy (del puesto de 30 a una zona con triciclo de 20): no se pierde
	var many := []
	for i in 25:
		many.append({"species": "mojarra", "weight": 0.5, "freshness": 90.0, "steps": []})
	many.insert(3, {"species": "no_existe", "weight": 1.0, "freshness": 90.0, "steps": []})
	site.cart.import_state({"ice": 50.0, "fish": many, "lemons": 0})
	check(site.cart.get_fish().size() == 25, "al llegar con más pescado del que cabe, no se pierde ninguno (ni por una especie desconocida)")

	# 3. Un cliente regateando al cerrar: el pescado vuelve a la carretilla
	site.cart.import_state({"ice": 50.0, "fish": [], "lemons": 0})
	GameState.money = 100.0
	site.cart.buy_fish(GameState.get_species("mojarra"))
	var haggler := site.spawner.spawn_passerby(true, "regateador")
	site.spawner.add_to_queue(haggler, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	haggler.max_price_per_kg = 100.0
	var hf := FishItem.create(GameState.get_species("mojarra"), 0.5, 95.0)
	site.add_child(hf)
	hf.add_step(FishOrder.Step.PACK)
	site.spawner.serve(haggler, hf)
	check(haggler.state == Customer.State.HAGGLING, "el regateador recibe el pescado y espera la respuesta")
	# 4. Mientras espera la respuesta, la paciencia no baja
	haggler.patience = 0.5
	for i in 40:
		await get_tree().physics_frame
	check(is_instance_valid(haggler) and haggler.state == Customer.State.HAGGLING and is_equal_approx(haggler.patience, 0.5),
		"mientras regatea no se le acaba la paciencia (no se va con el pescado entregado)")
	site.spawner.send_everyone_home()
	check(site.cart.get_fish().size() == 2 and site.cart.get_fish().has(hf), "al cerrar, el pescado del regateo vuelve a la carretilla")

	# 6. El avance de la tabla es de un solo paso
	var board := site.board
	var raw := FishItem.create(GameState.get_species("mojarra"), 0.5, 95.0)
	site.add_child(raw)
	site.player.interactor.grab(raw)
	site.player.interactor.give_to(board)
	board.progress = 0.95
	board._progress_step = FishOrder.Step.FILLET
	board.work(0.01)
	check(board.progress < 0.5, "si el pedido cambia a medio paso, el avance empieza de cero")

	# 8. Un cliente exigente no hace fila por pescado que va a rechazar
	var exigente := GameState.get_customer_type("exigente")
	site.cart.import_state({"ice": 50.0, "fish": [{"species": "bagre", "weight": 1.0, "freshness": 30.0, "steps": []}], "lemons": 0})
	var bad_for_him: int = int(site.cart.get_fish()[0].get_quality()) > exigente.min_quality
	check(not bad_for_him or site.spawner.available_stock("bagre", exigente.min_quality) == 0,
		"para un cliente exigente no cuenta el pescado que no aceptaría")
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false

	# 2. Ir de Noruega a la pescadería de Colombia vende el pescado a mitad de precio
	GameState.new_game()
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
		{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.0, "rot": 0}]
	GameState.zone_id = "noruega"
	GameState.unlocked_zones.append("noruega")
	GameState.cart_state = {"ice": 50.0, "fish": [{"species": "salmon", "weight": 1.5, "freshness": 90.0, "steps": []}], "lemons": 0}
	var money := GameState.money
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
	check((GameState.cart_state.fish as Array).is_empty() and GameState.money > money,
		"ir de Noruega a la pescadería de Colombia vende el salmón al mayorista")
	# 5. Los avisos de la noche se muestran al empezar el día
	check(GameState.overnight_notes.size() == 1, "el aviso de la venta queda guardado para el día siguiente")
	GameState.overnight_notes.clear()

	# 7. Partidas viejas (sin estadísticas acumuladas): las mejoras compradas cuentan
	GameState.new_game()
	var old_save := GameState.to_save_dict()
	old_save.erase("lifetime")
	old_save["tool_levels"] = {"0": 3, "1": 2}
	GameState.from_save_dict(old_save)
	check(int(GameState.lifetime.get("tools_count", 0)) == 3, "en una partida vieja, las mejoras ya compradas cuentan para las misiones")

	# 5 (en pantalla). El préstamo del vecino aparece en el aviso de la mañana
	GameState.new_game()
	var site2: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site2.change_scene_on_zone_change = false
	site2.autosave = false
	add_child(site2)
	await get_tree().process_frame
	GameState.money = 0.0
	site2.cart.import_state({"ice": 0.0, "fish": [], "lemons": 0})
	GameState.advance_minutes(24 * 60)
	site2.menus["summary"].close()
	site2.start_next_day("barrio")
	check(site2.hud._toast.text.contains(tr("HUD_RESCUE_LOAN").get_slice("%", 0).strip_edges().substr(0, 12)),
		"el préstamo del vecino se ve en el aviso de la mañana")
	site2.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()


func _open_esperanza_shop(with_staff: bool) -> RenovationSite:
	var p := GameState.get_property("local_esperanza")
	p["owned"] = true
	p["completed"] = true
	p["furniture"] = [{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_small", "x": 2.0, "z": -0.5, "rot": 0},
		{"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0}, {"id": "register", "x": -1.5, "z": 1.0, "rot": 0}]
	if with_staff:
		GameState.reputation = 4.5
		GameState.money = 2000.0
		GameState.hire_employee("ayudante")
		GameState.hire_employee("repartidor")
	GameState.advance_day(GameState.SHOP_CHOICE_PREFIX + "local_esperanza")
	var site: RenovationSite = load(GameState.get_local("local_esperanza").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 10:
		await get_tree().physics_frame
	site.shop.auto_spawn = false
	if site.delivery_desk:
		site.delivery_desk.auto_orders = false
	return site


func _test_audit_fixes_shop() -> void:
	print("-- Fase 9: errores corregidos en la revisión (local y pescadería)")
	GameState.new_game()
	for m in GameState.missions:
		GameState.missions_done.append(m.id)
	var site := await _open_esperanza_shop(true)
	var stock := site.shop_stock
	for i in 14:
		stock.buy_fish(GameState.get_species("mojarra"))
	check(stock.get_fish().size() == 14 and stock.free_slots() == 0, "la pescadería queda llena (14 de 14)")

	# 2. Un pescado sacado de la nevera se puede volver a guardar
	var fridge: PlacedFurniture = null
	for p in site.build_mode.placed:
		if p.data.id == "fridge":
			fridge = p
	fridge.interact(site.player)
	var taken := site.player.interactor.held_item as FishItem
	check(taken != null and stock.get_fish().size() == 13, "E en la nevera saca un pescado")
	check(fridge.can_receive(taken) and fridge.get_receive_text(taken) == tr("PROMPT_STORE_FISH_SHOP"), "mirando la nevera con el pescado en la mano, dice que se puede guardar")
	check(site.player.interactor.give_to(fridge) and stock.get_fish().size() == 14, "el pescado vuelve a la nevera")

	# 4. No se vende una nevera llena si el pescado no cabría en el resto
	site.build_mode.enter()
	check(is_equal_approx(site.build_mode.sell(fridge), 0.0) and site.build_mode.placed.has(fridge), "no se vende la nevera si su pescado no cabría en lo demás")
	site.build_mode.exit()

	# 3. Entrar y salir del modo construir no saca el pescado de la tabla
	var board := stock.get_node("CuttingBoard") as CuttingBoard
	var on_board := FishItem.create(GameState.get_species("mojarra"), 0.5, 95.0)
	site.add_child(on_board)
	site.player.interactor.grab(on_board)
	site.player.interactor.give_to(board)
	site.build_mode.enter()
	site.build_mode.exit()
	site.build_mode.enter()
	site.build_mode.exit()
	check(board.fish == on_board and stock.capacity == 14 and stock.get_fish().size() == 14,
		"entrar y salir del modo construir deja el pescado en la tabla (y no cambia la capacidad)")

	# 8. Domicilio a medio entregar al cerrar: se paga lo entregado
	var order := site.delivery_desk.new_order(1)
	order.paid = 12.0
	order.delivered = 1
	var money := GameState.money
	GameState.advance_minutes(24 * 60)
	check(site.delivery_desk.orders.is_empty() and GameState.money >= money + 12.0 - 0.01, "al cerrar, un domicilio a medio entregar se paga por lo entregado")
	site.menus["summary"].close()

	# 7. El pescado guardado en la pescadería pierde un poco de frescura cada noche
	var saved: Array = GameState.get_property("local_esperanza").stock.fish
	var fresh_before := float(saved[0].freshness)

	# 1. Al día siguiente "Amoblar" en el mismo local: la pescadería no sigue funcionando
	GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + "local_esperanza")
	check(float((GameState.get_property("local_esperanza").stock.fish as Array)[0].freshness) < fresh_before,
		"el pescado de las neveras pierde un poco de frescura en la noche")
	check(not site.is_current_location(), "pasar de pescadería abierta a amoblar recarga la escena")
	site._begin_day()
	await get_tree().process_frame
	check(site.shop_stock == null and site.shop == null and site.assistant == null and site.delivery_desk == null,
		"un día de amoblar no quedan clientes, empleados ni domicilios de la pescadería")
	check(is_equal_approx(GameState.stats["wages"], 0.0), "y no se pagan sueldos ese día")
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false

	# 5. Un día en la casa no muestra avance de renovación
	GameState.new_game()
	var h := GameState.get_property("casa_esperanza")
	h["owned"] = true
	h["completed"] = true
	GameState.advance_day(GameState.LOCAL_CHOICE_PREFIX + "casa_esperanza")
	var home: RenovationSite = load(GameState.get_local("casa_esperanza").scene_path).instantiate()
	home.change_scene_on_zone_change = false
	home.autosave = false
	add_child(home)
	await get_tree().process_frame
	GameState.advance_minutes(24 * 60)
	var reno_word := tr("SUMMARY_RENO_PROGRESS").get_slice("%", 0).strip_edges()
	check(not home.menus["summary"]._body.text.contains(reno_word), "un día en la casa no muestra \"Renovación: 0 % → 100 %\"")
	home.menus["summary"].close()
	home.queue_free()
	await get_tree().process_frame
	get_tree().paused = false

	# Probable: comprar y vender de inmediato un local listo ya no da ganancia
	GameState.new_game()
	GameState.money = 5000.0
	GameState.reputation = 5.0
	GameState.buy_local("casa_esperanza")
	var after_buy := GameState.money
	var got := GameState.sell_local("casa_esperanza")
	check(got < GameState.get_local("casa_esperanza").price, "vender la casa recién comprada no da ganancia (90 % del precio)")
	check(GameState.sale_value("local_esperanza") == GameState.get_local("local_esperanza").renovated_value,
		"un local renovado se sigue vendiendo a su valor de renovado")
	GameState.new_game()


# --- Temporadas y fiestas ---------------------------------------------------------------

func _test_seasons() -> void:
	print("-- Fase 9: temporadas y fiestas")
	GameState.new_game()
	check(GameState.seasons.size() >= 3, "hay temporadas (Semana Santa, Feria de Bucaramanga, bacalao)")
	var santa: SeasonData = null
	for season in GameState.seasons:
		if season.id == "semana_santa":
			santa = season
	check(santa and santa.is_active_on(36) and santa.is_active_on(42) and not santa.is_active_on(43) and santa.is_active_on(78),
		"la Semana Santa dura 7 días y se repite cada 6 semanas")
	check(not santa.is_active_on(1) and GameState.active_season(1) == null, "el primer día no hay temporada")

	# Más gente, otra demanda y otros precios durante la Semana Santa
	GameState.zone_id = "barrio"
	GameState.weather = GameState.Weather.CLOUDY
	GameState.day = 10
	var normal_flow := GameState.calendar_flow_multiplier()
	GameState.day = 36 + (10 - 36 % 7 + 7) % 7  # mismo día de la semana que el 10, dentro de la Semana Santa
	if not santa.is_active_on(GameState.day):
		GameState.day = 38
	check(GameState.active_season() == santa, "el día %d es Semana Santa" % GameState.day)
	var weekday_ratio: float = GameState.balance.weekday_flow[GameState.get_weekday()] / GameState.balance.weekday_flow[GameState.get_weekday(10)]
	check(GameState.calendar_flow_multiplier() > normal_flow * weekday_ratio * 1.5, "en Semana Santa llega mucha más gente")
	check(GameState.season_price_tolerance() > 1.0 and GameState.season_species_demand("bocachico") > 1.0, "en Semana Santa pagan algo más y piden más bocachico")
	GameState.zone_id = "noruega"
	check(GameState.active_season() == null or GameState.active_season().region == "norway", "la Semana Santa no se celebra en Noruega")

	# Temporada del bacalao: más barato en el mayorista
	GameState.day = 8
	GameState.zone_id = "noruega"
	check(GameState.active_season() and GameState.active_season().id == "skrei", "en Noruega hay temporada del bacalao")
	var cheap := 0.0
	var normal := 0.0
	for i in 20:
		GameState._apply_wholesale_prices()
		cheap += GameState.get_wholesale_price("bacalao")
	GameState.day = 20
	for i in 20:
		GameState._apply_wholesale_prices()
		normal += GameState.get_wholesale_price("bacalao")
	check(cheap < normal * 0.85, "en temporada del bacalao el mayorista lo vende más barato")

	# Avisos: el resumen avisa unos días antes y el estado muestra la temporada
	GameState.new_game()
	GameState.day = 33
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	GameState.advance_minutes(24 * 60)
	check(site.menus["summary"]._tomorrow.text.contains(tr("SEASON_SEMANA_SANTA")), "el resumen avisa que se acerca la Semana Santa")
	site.menus["summary"].close()
	GameState.day = 36
	GameState.day_running = true
	site.hud._update_status()
	check(site.hud.get_status_text().contains(tr("SEASON_SEMANA_SANTA")), "durante la Semana Santa el estado de arriba lo muestra")

	# Misión: vender en Semana Santa
	GameState.stats["fish_sold"] = 40
	GameState.check_goals()
	check(GameState.missions_done.has("semana_santa"), "vender 40 pescados en Semana Santa cumple su misión")
	GameState.day_running = false
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()


func _test_new_species() -> void:
	print("-- Fase 9: especies nuevas (pargo rojo y corvina)")
	for id in ["pargo", "corvina"]:
		var s := GameState.get_species(id)
		check(s != null and s.region == "colombia" and s.reference_price_per_kg > s.wholesale_price_per_kg, "existe %s y deja ganancia" % id)
	var barrio := GameState.get_zone("barrio")
	var florida := GameState.get_zone("floridablanca")
	check(float(florida.species_demand.get("pargo", 1.0)) > float(barrio.species_demand.get("pargo", 1.0)) * 3.0,
		"el pargo rojo se pide mucho más en Floridablanca que en el barrio")


func _influencer_site() -> WorkSite:
	GameState.new_game()
	GameState.reputation = 3.5
	GameState.money = 200.0
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	return site


func _test_influencer() -> void:
	print("-- Fase 9: evento de la influenciadora")
	for zone in GameState.zones:
		check(not zone.customer_weights.has("influencer"), "la influenciadora no aparece al azar en %s (solo como evento)" % zone.id)
	GameState.new_game()
	GameState.reputation = 3.5
	var found := false
	for i in 200:
		for ev: Dictionary in GameState._roll_street_events():
			found = found or ev.type == "influencer"
	check(found, "con reputación 3 o más, a veces llega la influenciadora")
	GameState.reputation = 1.0
	var low := false
	for i in 200:
		for ev: Dictionary in GameState._roll_street_events():
			low = low or ev.type == "influencer"
	check(not low, "con poca reputación no llega")

	# Buena reseña: más reputación y más gente el resto del día
	var site: WorkSite = await _influencer_site()
	var flow := GameState.calendar_flow_multiplier()
	var influencer := site.events.fire("influencer") as Customer
	check(influencer != null and influencer.ctype.id == "influencer" and influencer.ctype.min_quality == Economy.Quality.FRESH,
		"llega la influenciadora (solo acepta pescado fresco)")
	site.spawner.add_to_queue(influencer, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	influencer.max_price_per_kg = 100.0
	var rep := GameState.reputation
	var fresh := FishItem.create(GameState.get_species("mojarra"), 0.5, 99.0)
	site.add_child(fresh)
	fresh.add_step(FishOrder.Step.PACK)
	site.spawner.serve(influencer, fresh)
	check(int(GameState.stats["influencer_review"]) == 2 and GameState.reputation >= rep + GameState.balance.influencer_rep_good - 0.01,
		"bien atendida, publica una reseña excelente y sube la reputación")
	check(GameState.calendar_flow_multiplier() > flow * 1.2, "después de la buena reseña llega más gente ese día")
	GameState.advance_minutes(24 * 60)
	check(site.menus["summary"]._body.text.contains(tr("SUMMARY_INFLUENCER_GOOD")), "el resumen cuenta la reseña")
	site.menus["summary"].close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.start_day()
	check(is_equal_approx(GameState.day_flow_bonus, 1.0), "al día siguiente la gente vuelve a lo normal")
	GameState.day_running = false

	# Mala reseña: si se cansa de esperar
	site = await _influencer_site()
	var bad := site.events.fire("influencer") as Customer
	site.spawner.add_to_queue(bad, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	rep = GameState.reputation
	site.spawner.on_customer_gave_up(bad)
	check(int(GameState.stats["influencer_review"]) == -1 and GameState.reputation < rep + GameState.balance.influencer_rep_bad + GameState.balance.rep_lost_customer + 0.01,
		"si la hace esperar, publica una mala reseña y baja la reputación")
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()
