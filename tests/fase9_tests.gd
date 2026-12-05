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
	await _test_audit_fixes_ui()
	await _test_cleaner()
	await _test_ledger()
	await _test_audit4_fixes()
	await _test_save_slots()
	_test_records()
	await _test_audit5_fixes()
	await _test_seasons()
	await _test_season_decor()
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
	# Fase 22: con la G (la J es ahora "mirar a la izquierda").
	var jump_key := InputEventKey.new()
	jump_key.physical_keycode = KEY_G
	check(Settings.rebind("jump", jump_key), "se puede cambiar la tecla de saltar")
	var has_j := InputMap.action_get_events("jump").any(func(e: InputEvent) -> bool: return e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_G)
	var has_space := InputMap.action_get_events("jump").any(func(e: InputEvent) -> bool: return e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_SPACE)
	var has_pad := InputMap.action_get_events("jump").any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton)
	check(has_j and not has_space and has_pad, "la tecla nueva reemplaza a la vieja y el mando sigue igual")
	check(Settings.get_binding_text("jump") == "G", "el menú muestra la tecla nueva")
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
	check(Settings.get_binding_text("jump") == "G" and Settings.get_binding_text("throw") == tr("KEY_MOUSE_MIDDLE"),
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
	check(FileAccess.file_exists("res://marketing/.gdignore"), "las imágenes de la tienda de Steam no van dentro del juego exportado")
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
	var player_skeleton := player.get_node_or_null("Person/Model/Skeleton") as Skeleton3D
	check(player_skeleton != null and player_skeleton.find_bone("LegL") >= 0 and not player.body_mesh.visible,
		"el jugador es un pescadero con brazos y piernas")
	var meshes := player.get_node("Person").find_children("*", "MeshInstance3D", true, false)
	check(meshes.all(func(m: MeshInstance3D) -> bool: return m.layers == Player.BODY_VISUAL_LAYER),
		"en primera persona el jugador no ve su propio cuerpo")
	var c := site.spawner.spawn_passerby(true, "turista")
	await get_tree().process_frame
	var skeleton := c.get_node_or_null("Model/Skeleton") as Skeleton3D
	check(skeleton != null and skeleton.find_bone("LegL") >= 0 and skeleton.find_bone("ArmR") >= 0 and c.has_node("Animator"),
		"los clientes son personas que mueven brazos y piernas")
	# Una persona de prueba que caminamos a mano hacia +X, delante de la cámara (desde la Fase 12, G2, la
	# gente que no se ve se anima unas pocas veces por segundo).
	var walker := AnimatableBody3D.new()
	walker.sync_to_physics = false
	site.add_child(walker)
	var cam := site.player.get_active_camera()
	var ahead := cam.global_position - cam.global_basis.z * 4.0
	walker.global_position = Vector3(ahead.x, 0.0, ahead.z)
	NpcVisuals.build(walker, Color.RED, CustomerType.Hat.NONE, Color.WHITE)
	await get_tree().process_frame
	var animator := walker.get_node("Animator") as NpcAnimator
	var max_swing := 0.0
	for i in 30:
		walker.position.x += 0.04
		await get_tree().process_frame
		max_swing = maxf(max_swing, absf(animator.get_angle("LegL")))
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
	for child in menu.credits.body.find_children("*", "Label", true, false):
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
	# Fase 11: la carretilla se dibuja con modelos propios por vehículo (sus bloques solo chocan),
	# y no se une a las mallas fijas: sus partes cambian con las mejoras.
	var merged_meshes := merged.find_children("*", "MeshInstance3D", true, false)
	check(site.cart.get_node_or_null("VehicleCart/Model") != null and site.cart.get_node_or_null("VehicleTricycle/Model") != null
		and merged_meshes.all(func(m: MeshInstance3D) -> bool: return not site.cart.is_ancestor_of(m)),
		"la carretilla no se une (sus partes cambian con las mejoras)")
	var person := site.find_children("*VendorPerson", "", true, false)[0] as Node3D
	# Fase 11: cada persona es una sola malla con esqueleto (antes, 5 piezas).
	var pieces := person.find_children("*", "MeshInstance3D", true, false).filter(func(m: MeshInstance3D) -> bool:
		return m.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY)
	check(pieces.size() == 1 and (pieces[0] as MeshInstance3D).skin != null,
		"cada persona se dibuja de una vez (una malla con esqueleto)")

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
	key.physical_keycode = KEY_G
	Settings.rebind("jump", key)
	check(site.hud.get_help_text().contains("G: ") and not site.hud.get_help_text().contains("%s"), "la ayuda en pantalla muestra la tecla nueva")
	Settings.reset_bindings()
	check(site.hud.get_help_text().contains(tr("KEYNAME_SPACE")), "la ayuda vuelve a las teclas de fábrica")
	Settings.set_value("hold_to_work", false)
	var shown_dirt := Settings.key_text(Settings.adapt_hold_text(tr("RENO_ACTION_DIRT")))
	check(shown_dirt.begins_with("Haga clic") or shown_dirt.begins_with("Click"),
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


# --- Errores de la revisión: menús, mando y opciones -------------------------------------

func _release(ev: InputEvent) -> InputEvent:
	var up := ev.duplicate() as InputEvent
	if up is InputEventKey:
		(up as InputEventKey).pressed = false
	elif up is InputEventJoypadButton:
		(up as InputEventJoypadButton).pressed = false
	elif up is InputEventMouseButton:
		(up as InputEventMouseButton).pressed = false
	return up


func _push(ev: InputEvent) -> void:
	# Lo que se simula con el mando no cambia las ayudas para las pruebas siguientes.
	var pad := Settings.using_pad
	get_viewport().push_input(ev)
	get_viewport().push_input(_release(ev))
	Settings.set_using_pad(pad)


func _key_event(code: Key) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = true
	return ev


func _test_menu() -> GameMenu:
	var m := GameMenu.new()
	add_child(m)
	for i in 3:
		var b := Button.new()
		b.text = "B%d" % i
		m._column.add_child(b)
		if i == 0:
			m._first_focus = b
	return m


func _focus_in(node: Node) -> bool:
	var owner := get_viewport().gui_get_focus_owner()
	return owner != null and node.is_ancestor_of(owner)


func _test_audit_fixes_ui() -> void:
	print("-- Fase 9: errores de la revisión (menús, mando y opciones)")
	GameState.new_game()
	# A acepta y B vuelve en todos los menús (Godot no los trae para el mando)
	check(InputMap.action_get_events("ui_accept").any(func(e: InputEvent) -> bool:
		return e is InputEventJoypadButton and (e as InputEventJoypadButton).button_index == JOY_BUTTON_A),
		"A del mando acepta en los menús")
	check(InputMap.action_get_events("ui_cancel").any(func(e: InputEvent) -> bool:
		return e is InputEventJoypadButton and (e as InputEventJoypadButton).button_index == JOY_BUTTON_B),
		"B del mando vuelve en los menús")
	var holder := Control.new()
	add_child(holder)
	var button := Button.new()
	holder.add_child(button)
	var presses := [0]
	button.pressed.connect(func() -> void: presses[0] += 1)
	await get_tree().process_frame
	button.grab_focus()
	_push(_pad(JOY_BUTTON_A))
	check(presses[0] == 1, "A pulsa el botón que tiene el foco")
	holder.queue_free()

	# Menús uno encima de otro: B cierra el de arriba y el de abajo recupera el foco
	var under := _test_menu()
	var over := _test_menu()
	under.open()
	await get_tree().process_frame
	over.open()
	await get_tree().process_frame
	check(_focus_in(over), "al abrir un menú, su primer botón tiene el foco")
	_push(_pad(JOY_BUTTON_B))
	check(not over.visible and under.visible and get_tree().paused, "B cierra el menú de arriba (el de abajo sigue abierto)")
	await get_tree().process_frame
	check(_focus_in(under), "el menú de abajo recupera el foco")
	var focused := get_viewport().gui_get_focus_owner()
	focused.get_parent().remove_child(focused)
	focused.queue_free()
	check(get_viewport().gui_get_focus_owner() == null, "(prueba) se borró el botón que tenía el foco")
	_push(_key_event(KEY_DOWN))
	check(_focus_in(under), "si se pierde el foco, la primera flecha (o la cruceta) lo devuelve")
	under.close()
	over.queue_free()
	under.queue_free()
	check(not get_tree().paused, "al cerrar el último menú el juego sigue")

	# Resumen del día: elegir zona no deja el teclado/mando sin foco; el panel se desplaza con la interfaz grande
	GameState.money = 1000.0
	GameState.reputation = 5.0
	GameState.unlock_zone("plaza")
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site.spawner.auto_spawn = false
	await get_tree().process_frame
	Settings.set_value("ui_scale", 1.4)
	GameState.advance_minutes(24 * 60)
	var summary: DaySummary = site.menus["summary"]
	await get_tree().process_frame
	var work_here: Button = null
	for b in summary._zones_box.find_children("*", "Button", true, false):
		if (b as Button).text == tr("ZONE_WORK_HERE") and not (b as Button).disabled:
			work_here = b
	check(work_here != null, "(prueba) el resumen tiene el botón 'Trabajar aquí' de la plaza")
	if work_here:
		work_here.grab_focus()
		work_here.pressed.emit()
		check(get_viewport().gui_get_focus_owner() == summary._next_button, "al elegir zona, el foco pasa a 'Siguiente día'")
	check(summary.find_child("PanelScroll", true, false) is ScrollContainer and (summary.find_child("PanelScroll", true, false) as ScrollContainer).follow_focus,
		"los menús se desplazan si no caben en la pantalla (y siguen al botón con el foco)")
	# Un panel alto en una pantalla pequeña: al dar el foco al último botón, se desplaza hasta él.
	var small := Control.new()
	small.size = Vector2(700, 300)
	add_child(small)
	var tall := UIStyle.make_centered_panel(small, 500.0)
	var last: Button = null
	for i in 12:
		last = UIStyle.make_button("MENU_BACK")
		tall.add_child(last)
	for i in 2:
		await get_tree().process_frame
	last.grab_focus()
	for i in 3:
		await get_tree().process_frame
	var area := (small.get_node("PanelScroll") as Control).get_global_rect()
	check(area.encloses(last.get_global_rect().grow(-1.0)), "si el panel no cabe, se desplaza hasta el botón con el foco (como 'Siguiente día' con la interfaz grande)")
	small.queue_free()
	Settings.set_value("ui_scale", 1.0)
	summary.close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false

	# Las opciones cambiadas con el juego en pausa se guardan (y al salir se guarda lo pendiente)
	var test_path := "user://test_settings_pause.cfg"
	var real_path: String = Settings.save_path
	var music: float = Settings.get_value("volume_music")
	Settings.save_path = test_path
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	get_tree().paused = true
	Settings.set_value("volume_music", 0.3)
	await get_tree().create_timer(0.8, true).timeout
	check(FileAccess.file_exists(test_path), "las opciones cambiadas desde la pausa se guardan")
	get_tree().paused = false
	Settings.set_value("volume_music", 0.45)
	Settings.flush()
	var cfg := ConfigFile.new()
	cfg.load(test_path)
	check(is_equal_approx(float(cfg.get_value(Settings.SECTION, "volume_music", 0.0)), 0.45), "al salir del juego se guarda el último cambio")
	Settings.set_value("volume_music", music)
	Settings.flush()
	Settings.save_path = real_path
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))

	# Ventana: no se restaura una ventana maximizada al mover una opción
	check(Settings.window_mode_for(Settings.WindowMode.WINDOWED, DisplayServer.WINDOW_MODE_MAXIMIZED) == DisplayServer.WINDOW_MODE_MAXIMIZED,
		"en modo ventana, una ventana maximizada se queda maximizada")
	check(Settings.window_mode_for(Settings.WindowMode.WINDOWED, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN) == DisplayServer.WINDOW_MODE_WINDOWED
		and Settings.window_mode_for(Settings.WindowMode.FULLSCREEN, DisplayServer.WINDOW_MODE_WINDOWED) == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN,
		"pantalla completa y ventana siguen funcionando")

	# Minijuego: el clic cuenta aunque la interfaz esté encima
	var game := TimingMinigame.new()
	add_child(game)
	await get_tree().process_frame
	game.visible = true
	for i in 2:
		await get_tree().process_frame
	game._flash = 0.0
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	_push(click)
	check(not game._cancel.get_global_rect().has_point(game.get_global_mouse_position()) and game._flash > 0.0,
		"en el minijuego de reparar, el clic también cuenta")
	game.visible = false
	game.queue_free()

	# Menú principal: el foco no se pierde y la pregunta de nueva partida se responde con teclado o mando
	GameState.new_game()
	var suite_path := SaveGame.path
	SaveGame.select_slot(1)
	SaveGame.save()
	var menu: Control = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	menu._open_credits()
	await get_tree().process_frame
	check(_focus_in(menu.credits), "en los créditos el botón Volver tiene el foco")
	_push(_pad(JOY_BUTTON_B))
	await get_tree().process_frame
	check(not menu.credits.visible and _focus_in(menu._menu_root), "al cerrar los créditos un botón del menú tiene el foco")
	menu._on_new_game()
	await get_tree().process_frame
	check(_focus_in(menu._slots_root), "al elegir dónde empezar, un botón de la lista tiene el foco")
	menu.choose_new_slot(1)
	await get_tree().process_frame
	check(get_viewport().gui_get_focus_owner() == menu._confirm_no, "al preguntar si reemplaza la partida, 'No' tiene el foco")
	_push(_pad(JOY_BUTTON_B))
	check(not menu._confirm_root.visible and menu._slots_root.visible, "B (o Esc) responde que no y vuelve a la lista")
	_push(_pad(JOY_BUTTON_B))
	check(not menu._slots_root.visible and menu._menu_root.visible, "otra vez B vuelve al menú")
	menu.queue_free()
	await get_tree().process_frame
	SaveGame.delete()
	SaveGame.path = suite_path

	# Créditos en el idioma nuevo sin reiniciar
	var credits := CreditsPage.new()
	add_child(credits)
	await get_tree().process_frame
	var locale := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	await get_tree().process_frame
	var text_en := (credits.body.get_child(0) as Label).text
	TranslationServer.set_locale("es")
	await get_tree().process_frame
	var text_es := (credits.body.get_child(0) as Label).text
	check(text_en != text_es and text_es == tr("CREDITS_TEAM"), "los créditos cambian de idioma sin volver a abrir el juego")
	TranslationServer.set_locale(locale)
	credits.queue_free()

	# Páginas de solo texto: se desplazan con el stick derecho
	var goals := GoalsPage.new()
	add_child(goals)
	goals.visible = false
	goals.visible = true
	for i in 3:
		await get_tree().process_frame
	check(_focus_in(goals), "en Metas el botón Volver tiene el foco")
	goals.set_process(false)
	Input.action_press("look_down", 1.0)
	goals._process(0.5)
	Input.action_release("look_down")
	check(goals._scroll.scroll_vertical > 0, "el stick derecho desplaza las páginas de Metas, Cómo jugar y Créditos")
	goals.queue_free()

	# Teclas reasignadas: el clic se mantiene, los textos muestran la tecla nueva, teclas fijas protegidas
	var f_key := _key_event(KEY_F)
	check(Settings.rebind("interact", f_key), "se puede cambiar la tecla de usar")
	var events := InputMap.action_get_events("interact")
	var has_f := events.any(func(e: InputEvent) -> bool: return e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_F)
	var has_e := events.any(func(e: InputEvent) -> bool: return e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_E)
	var has_click := events.any(func(e: InputEvent) -> bool: return e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT)
	check(has_f and has_click and not has_e, "al cambiar la E por la F, el clic izquierdo sigue sirviendo para usar")
	check(Settings.get_bindings_text("interact").contains("F") and Settings.get_bindings_text("interact").contains(tr("KEY_MOUSE_LEFT")),
		"el panel de teclas muestra la tecla y el clic")
	check(Settings.key_text(tr("PROMPT_HOLDING")).begins_with("F:") and Settings.key_text(tr("HAGGLE_PROMPT")).begins_with("F:"),
		"las ayudas en pantalla muestran la tecla nueva")
	var how := HowToPlay.new()
	add_child(how)
	await get_tree().process_frame
	var controls_text := ""
	for label: Label in how._texts:
		if how._texts[label] == "HOWTO_CONTROLS":
			controls_text = label.text
	check(controls_text != "" and not controls_text.contains("{") and controls_text.contains("F "),
		"Cómo jugar explica los controles con las teclas actuales")
	how.queue_free()
	Input.parse_input_event(_key_event(KEY_F))
	Input.flush_buffered_events()
	check(Interactor._interact_key_or_pad_pressed(), "mantener la tecla nueva cuenta para trabajar (también con el ratón suelto)")
	Input.parse_input_event(_release(_key_event(KEY_F)))
	Input.flush_buffered_events()
	check(not Interactor._interact_key_or_pad_pressed(), "al soltarla deja de trabajar")
	var left := InputEventMouseButton.new()
	left.button_index = MOUSE_BUTTON_LEFT
	check(Settings.rebind("interact", left), "se puede dejar solo el clic para usar")
	var kb_mouse := InputMap.action_get_events("interact").filter(func(e: InputEvent) -> bool:
		return e is InputEventKey or e is InputEventMouseButton)
	check(kb_mouse.size() == 1, "sin repetir el clic")
	check(Settings.binding_conflict("toggle_help", _key_event(KEY_F10)) == "photo_mode" and not Settings.rebind("toggle_help", _key_event(KEY_F10)),
		"no deja usar las teclas fijas (pausa, F3, F4, F10, F12)")
	check(tr("ACTION_PHOTO_MODE") != "ACTION_PHOTO_MODE", "el aviso dice qué tecla fija es")
	Settings.reset_bindings()
	check(Settings.key_text("{interact}: x") == "E: x" and Settings.key_text("sin teclas") == "sin teclas", "con las teclas de fábrica vuelve la E")

	# Panel de teclas: B cancela la espera y el foco no se pierde
	var options := OptionsMenu.new()
	add_child(options)
	await get_tree().process_frame
	options._controls.visible = true
	await get_tree().process_frame
	check(_focus_in(options._controls), "al abrir el panel de teclas hay un botón con el foco")
	options._controls.start_listening("jump")
	check(options._controls.try_assign(_pad(JOY_BUTTON_B)) and options._controls._waiting_for == "", "B del mando cancela el cambio de tecla")
	options.queue_free()
	await get_tree().process_frame

	# Modo foto y modo construir, y el dinero flotante en el modo foto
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
	var camera_notices := [0]
	local_site.player.camera_mode_changed.connect(func(_tp: bool) -> void: camera_notices[0] += 1)
	# Modo construir con mando: la lista de muebles sigue al elegido con la cruceta
	Settings.set_value("ui_scale", 1.4)
	var build_ui: BuildModeUI = local_site.build_mode.ui
	local_site.build_mode.enter()
	# Hoy caben todos; con más muebles (por ejemplo, packs CC0) la lista se desborda: se simulan 10 más.
	var biggest: int = build_ui.categories[0]
	var base: FurnitureData = null
	for f in GameState.furniture:
		if f.category == biggest and not f.is_floor() and f.required_reputation <= GameState.reputation:
			base = f
	var extra: Array[FurnitureData] = []
	for i in 10:
		var copy := base.duplicate() as FurnitureData
		copy.id = "%s_prueba_%d" % [base.id, i]
		extra.append(copy)
		GameState.furniture.append(copy)
	var most := build_ui.items_in_category().size() if build_ui.category == biggest else 0
	build_ui._set_category(biggest)
	most = build_ui.items_in_category().size()
	build_ui.cycle_item(-1)
	for i in 3:
		await get_tree().process_frame
	var picked: Button = null
	for card in build_ui._cards.get_children():
		if (card as Control).visible and (card as Control).modulate == UIStyle.COLOR_HIGHLIGHT:
			picked = card
	check(picked != null and build_ui._cards_scroll.get_global_rect().grow(1.0).encloses(picked.get_global_rect()),
		"con la cruceta, la lista de muebles se desplaza hasta el elegido (%d muebles, lista de %.0f px)" % [most, build_ui._cards_scroll.size.x])
	check(picked != null and picked.focus_mode == Control.FOCUS_NONE and (build_ui._tabs.get_child(0) as Control).focus_mode == Control.FOCUS_NONE,
		"las tarjetas y pestañas no toman el foco (la cruceta y A son del modo construir, también después de usar el ratón)")
	local_site.build_mode.exit()
	for copy in extra:
		GameState.furniture.erase(copy)
	Settings.set_value("ui_scale", 1.0)
	local_site.hud.set_photo_mode(true)
	local_site.build_mode.enter()
	local_site.build_mode.exit()
	check(not local_site.hud.visible and local_site.hud.photo_mode, "salir de construir no muestra el HUD si el modo foto sigue encendido")
	check(camera_notices[0] == 0, "salir de construir no muestra el aviso de cambio de cámara")
	var popup := MoneyPopup.spawn(local_site, Vector3(0, 1, 0), "+$1.00")
	check(popup != null and not popup.visible, "en el modo foto no aparece el dinero flotante")
	local_site.hud.set_photo_mode(false)
	check(local_site.hud.visible, "al apagar el modo foto vuelve el HUD")
	# Pausa: B sigue el juego
	var pause := local_site.get_node("PauseMenu")
	pause.open()
	_push(_pad(JOY_BUTTON_B))
	check(not pause.visible and not get_tree().paused, "B en la pausa vuelve al juego")
	local_site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false

	# Otros
	check(MeshBuilder.vertex_color_material().vertex_color_is_srgb, "lo unido se ve del mismo color que los bloques sueltos (sRGB)")
	check(SteamService.init_ex_args(["retrieve_stats", "app_id"], 480) == [false, 480]
		and SteamService.init_ex_args(["app_id", "embed_callbacks"], 480) == [480, false],
		"Steam se inicia bien con GodotSteam viejo y nuevo")
	check(not FileAccess.get_file_as_string("res://.gitignore").contains("export_presets.cfg"),
		"la configuración de exportación se sube a GitHub")
	GameState.new_game()


# --- Aseador -------------------------------------------------------------------------

## Mueve al aseador paso a paso (sin esperar el tiempo real) hasta que se cumpla la condición.
func _step_cleaner(cleaner: ShopCleaner, until: Callable, max_steps := 600) -> int:
	var steps := 0
	while not until.call() and steps < max_steps:
		cleaner._physics_process(0.1)
		steps += 1
	return steps


func _test_cleaner() -> void:
	print("-- Fase 9: aseador")
	GameState.new_game()
	var data := GameState.get_employee("aseador")
	check(data != null and data.role == EmployeeData.Role.CLEANER, "existe el aseador para contratar")
	var site := await _open_esperanza_shop(false)
	check(site.cleaner == null, "sin contratar no hay aseador")
	GameState.reputation = 4.0
	GameState.money = 500.0
	GameState.missions_done.assign(GameState.missions.map(func(m: GoalData) -> String: return m.id))  # sin premios de misiones
	check(GameState.hire_employee("aseador") and is_equal_approx(GameState.money, 500.0 - data.hire_cost),
		"se contrata al aseador (con su pago único)")
	check(is_equal_approx(GameState.total_wages(), data.wage_per_day), "su sueldo se suma a los del día")
	site.refresh_staff()
	var cleaner := site.cleaner
	check(cleaner != null and cleaner.is_inside_tree(), "el aseador aparece en la pescadería")
	check(not site.shop.grid.is_point_solid(site.shop.cell_of(cleaner.home)), "espera en un lugar libre cerca de la puerta")
	cleaner.set_physics_process(false)
	GameState.day_running = true
	cleaner._physics_process(0.6)
	check(cleaner.state == ShopCleaner.State.IDLE, "con el piso limpio no hace nada")

	# Una mancha: camina hasta ella, se para al lado y la limpia
	site.shop_stock.buy_fish(GameState.get_species("mojarra"))
	var insp := site.inspection
	var mess := insp.on_prep_step(FishOrder.Step.SCALE, Vector3(1.0, 0.0, -1.6), 0.0)
	var cleaned_before := int(GameState.stats.get("cleaner_cleaned", 0))
	_step_cleaner(cleaner, func() -> bool: return cleaner.state == ShopCleaner.State.WALKING)
	check(cleaner.target == mess, "ve la mancha y va hacia ella")
	check(site.get_objective_text() == tr("GOAL_SHOP_CLEANER") % 1, "el objetivo dice que el aseador se encarga de las manchas")
	var start_dist := cleaner.global_position.distance_to(mess.global_position)
	_step_cleaner(cleaner, func() -> bool: return cleaner.state == ShopCleaner.State.CLEANING)
	var flat := Vector2(cleaner.global_position.x - mess.global_position.x, cleaner.global_position.z - mess.global_position.z)
	check(cleaner.state == ShopCleaner.State.CLEANING and flat.length() <= ShopCleaner.STAND_OFF + 0.05,
		"camina hasta la mancha (estaba a %.1f m) y se para al lado" % start_dist)
	check(cleaner.get_look_target() is Vector3, "mira la mancha mientras limpia")
	var steps := _step_cleaner(cleaner, func() -> bool: return mess.cleaned)
	check(mess.cleaned, "limpia la mancha")
	check(steps * 0.1 >= cleaner.work_seconds() - 0.15 and cleaner.work_seconds() > GameState.balance.shop_mess_clean_seconds,
		"limpia más lento que el jugador (%.1f s por mancha)" % cleaner.work_seconds())
	check(cleaner.cleaned == 1 and int(GameState.stats["cleaner_cleaned"]) == cleaned_before + 1, "cuenta las manchas que limpia")
	check(tr("SUMMARY_CLEANER") != "SUMMARY_CLEANER" and tr("STAFF_CLEANER_WORKING") != "STAFF_CLEANER_WORKING",
		"el resumen y el letrero dicen lo que hizo")

	# Dos manchas: primero la más cercana, luego la otra
	await get_tree().process_frame
	var near := insp.on_prep_step(FishOrder.Step.GUT, cleaner.global_position + Vector3(0.6, 0, 0), 0.0)
	var far := insp.on_prep_step(FishOrder.Step.GUT, cleaner.global_position + Vector3(-3.0, 0, 1.5), 0.0)
	_step_cleaner(cleaner, func() -> bool: return cleaner.state != ShopCleaner.State.IDLE)
	check(cleaner.target == near, "va primero a la mancha más cercana")
	_step_cleaner(cleaner, func() -> bool: return near.cleaned and far.cleaned, 1200)
	check(near.cleaned and far.cleaned and insp.get_messes().is_empty(), "sigue con la siguiente hasta dejar todo limpio")

	# Si el jugador limpia la mancha antes, vuelve a esperar
	await get_tree().process_frame
	var other := insp.on_prep_step(FishOrder.Step.SCALE, cleaner.global_position + Vector3(2.0, 0, 0), 0.0)
	_step_cleaner(cleaner, func() -> bool: return cleaner.state == ShopCleaner.State.WALKING)
	other.add_progress(1.0)
	cleaner._physics_process(0.1)
	check(cleaner.state == ShopCleaner.State.IDLE and cleaner.target == null, "si el jugador la limpia primero, el aseador vuelve a esperar")
	_step_cleaner(cleaner, func() -> bool: return cleaner.path.is_empty())
	check(cleaner.global_position.distance_to(cleaner.home) < 0.4, "vuelve a su lugar cerca de la puerta")

	# Despedirlo lo quita de la pescadería
	GameState.fire_employee("aseador")
	site.refresh_staff()
	check(site.cleaner == null, "al despedirlo ya no aparece")
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()


# --- Libro de cuentas ----------------------------------------------------------------

func _test_ledger() -> void:
	print("-- Fase 9: libro de cuentas")
	GameState.new_game()
	check(GameState.history.is_empty(), "una partida nueva empieza sin días anotados")
	# Un día real: al terminar se anota con su ganancia
	GameState.missions_done.assign(GameState.missions.map(func(m: GoalData) -> String: return m.id))  # sin premios de misiones
	GameState.start_day()
	GameState.stats["revenue"] = 80.0
	GameState.stats["fish_cost"] = 30.0
	GameState.stats["served"] = 9
	var expected: float = GameState.get_summary()["profit"]
	GameState.end_day()
	check(GameState.history.size() == 1 and is_equal_approx(float(GameState.history[0]["profit"]), expected)
		and int(GameState.history[0]["served"]) == 9 and str(GameState.history[0]["place"]) == "barrio",
		"al terminar el día se anota la ganancia, los clientes y el lugar")
	check(GameState.history_place_name(GameState.history[0]) == tr(GameState.get_zone("barrio").name_key), "el libro dice dónde trabajó")
	# Se guardan los últimos 60 días
	for i in 70:
		GameState.day += 1
		GameState.record_history({"day": GameState.day, "weekday": GameState.get_weekday(), "income": 50.0 + i,
			"expenses": 40.0, "profit": 10.0 + i - (30.0 if i % 5 == 0 else 0.0), "served": 5})
	check(GameState.history.size() == GameState.HISTORY_MAX and int(GameState.history[-1]["day"]) == GameState.day,
		"el libro guarda los últimos %d días" % GameState.HISTORY_MAX)
	# Se guarda con la partida (y una partida vieja sin libro carga bien)
	var data: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save_dict()))
	var last_profit := float(GameState.history[-1]["profit"])
	GameState.new_game()
	check(GameState.from_save_dict(data) and GameState.history.size() == GameState.HISTORY_MAX
		and is_equal_approx(float(GameState.history[-1]["profit"]), last_profit), "el libro de cuentas se guarda con la partida")
	data.erase("history")
	check(GameState.from_save_dict(data) and GameState.history.is_empty(), "una partida guardada sin libro carga bien")
	data["history"] = [{"day": 3, "profit": 12.5}, "basura", {"sin": "datos"}]
	check(GameState.from_save_dict(data) and GameState.history.size() == 1, "si el libro guardado tiene datos dañados, se ignoran")

	# La página: totales, gráfica de 14 días y la lista
	GameState.new_game()
	for i in 20:
		GameState.record_history({"day": i + 1, "weekday": i % 7, "income": 60.0, "expenses": 40.0 + (50.0 if i == 18 else 0.0),
			"profit": 20.0 - (50.0 if i == 18 else 0.0) + (40.0 if i == 9 else 0.0), "served": 6})
	var page := LedgerPage.new()
	add_child(page)
	page.visible = false
	page.visible = true
	for i in 3:
		await get_tree().process_frame
	check(page.chart.values.size() == LedgerPage.CHART_DAYS, "la gráfica muestra los últimos %d días" % LedgerPage.CHART_DAYS)
	check(page.summary_label.text.contains(tr("LEDGER_BEST") % [10, GameState.format_money(60.0)]), "dice cuál fue el mejor día")
	check(page._body.get_child_count() == 40, "la lista tiene todos los días anotados")
	var loss_index := page.chart.values.find(-30.0)
	var gain_bar := page.chart.bar_rect(0)
	var loss_bar := page.chart.bar_rect(loss_index)
	check(loss_index != -1 and gain_bar.end.y <= page.chart.zero_y() + 0.5 and loss_bar.position.y >= page.chart.zero_y() - 0.5 and loss_bar.size.y > 0.0,
		"las ganancias van hacia arriba y las pérdidas hacia abajo")
	check(_focus_in(page), "el botón Volver tiene el foco")
	page.queue_free()
	GameState.history.clear()
	var empty_page := LedgerPage.new()
	add_child(empty_page)
	empty_page.visible = false
	empty_page.visible = true
	check(empty_page.summary_label.text == tr("LEDGER_EMPTY") and empty_page.chart.values.is_empty(), "sin días anotados explica qué va a aparecer")
	empty_page.queue_free()
	await get_tree().process_frame
	GameState.new_game()


# --- Errores de la cuarta revisión ---------------------------------------------------------

func _test_audit4_fixes() -> void:
	print("-- Fase 9: errores de la cuarta revisión")
	check(SaveGame.path != "user://partida.json" and Settings.save_path != Settings.DEFAULT_SAVE_PATH,
		"las pruebas no tocan la partida ni las opciones del jugador")
	GameState.new_game()

	# Minijuego: A o Espacio cuentan como intento, no cancelan
	var game := TimingMinigame.new()
	add_child(game)
	await get_tree().process_frame
	game.open()
	for i in 2:
		await get_tree().process_frame
	game._flash = 0.0
	_push(_pad(JOY_BUTTON_A))
	check(game.visible and game._flash > 0.0, "en el minijuego, A cuenta como intento (no cancela)")
	game._flash = 0.0
	_push(_key_event(KEY_SPACE))
	check(game.visible and game._flash > 0.0, "Espacio también (no cancela)")
	_push(_pad(JOY_BUTTON_B))
	check(not game.visible, "B cancela el minijuego")
	game.queue_free()
	get_tree().paused = false

	# Opciones: B en el panel de teclas devuelve el foco; la rueda no cambia deslizadores ni se asigna
	var options := OptionsMenu.new()
	add_child(options)
	await get_tree().process_frame
	var sliders := options.find_children("*", "HSlider", true, false)
	check(not sliders.is_empty() and sliders.all(func(sl: HSlider) -> bool: return not sl.scrollable),
		"la rueda del ratón desplaza Opciones, no cambia los deslizadores")
	options._controls.visible = true
	await get_tree().process_frame
	options._controls.start_listening("interact")
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	check(not options._controls.try_assign(wheel) and options._controls._waiting_for == "interact" and Settings.get_binding_text("interact") == "E",
		"la rueda del ratón no se asigna como tecla")
	options._controls.try_assign(_pad(JOY_BUTTON_B))
	_push(_pad(JOY_BUTTON_B))
	await get_tree().process_frame
	check(not options._controls.visible and get_viewport().gui_get_focus_owner() == options._controls_button,
		"al cerrar el panel de teclas, 'Cambiar teclas' tiene el foco")
	options._controls.visible = true
	options.visible = false
	check(not options._controls.visible, "al cerrar Opciones también se cierra el panel de teclas")
	options.queue_free()

	# Teclas del modo construir protegidas
	var x_key := _key_event(KEY_X)
	check(Settings.binding_conflict("build_mode", x_key) == "build_sell" and not Settings.rebind("build_mode", x_key),
		"no deja poner en 'modo construir' la tecla de vender muebles")
	check(Settings.binding_conflict("move_forward", _key_event(KEY_Q)) == "camera_left", "ni mover con la tecla de girar la cámara")
	check(Settings.binding_conflict("interact", x_key) == "", "las demás acciones sí pueden usar la X")
	check(tr("ACTION_BUILD_SELL") != "ACTION_BUILD_SELL", "el aviso dice qué tecla del modo construir es")

	# Aseador: no tapa la vista del jugador
	var cleaner := ShopCleaner.new()
	add_child(cleaner)
	check(cleaner.collision_layer == 0, "el rayo de la mirada atraviesa al aseador (no tapa la tabla)")
	cleaner.queue_free()

	# Temporadas: la de la región donde está hoy
	GameState.new_game()
	GameState.zone_id = "noruega"
	var home := GameState.get_property("casa_esperanza")
	home["owned"] = true
	GameState.activity = "casa_esperanza"
	GameState.activity_mode = "home"
	var skrei_day := 0
	for season: SeasonData in GameState.seasons:
		if season.id == "skrei":
			skrei_day = season.start_day
	GameState.day = skrei_day
	check(GameState.current_region() == "colombia" and (GameState.active_season() == null or GameState.active_season().region == "colombia"),
		"en la casa de Bucaramanga no sale la temporada de Noruega")
	GameState.activity = ""
	GameState.activity_mode = ""
	check(GameState.active_season() != null and GameState.active_season().id == "skrei", "en Noruega sí")
	check(GameState.region_of_choice("noruega") == "norway" and GameState.region_of_choice("local:casa_esperanza") == "colombia"
		and GameState.region_of_choice("") == "norway", "el resumen mira la región del lugar elegido para mañana")
	GameState.new_game()

	# Textos con la tecla actual en avisos, objetivos, letreros y el botón del mapa
	check(Settings.rebind("interact", _key_event(KEY_F)), "(prueba) usar con la F")
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	site.hud.set_objective(tr("GOAL_DELIVER"))
	check(site.hud._objective.text.contains("(F)") and not site.hud._objective.text.contains("{"), "los objetivos muestran la tecla actual")
	var raw_target: Node = null
	for n in site.find_children("*", "", true, false):
		if n.has_method("get_interaction_text") and n.has_method("interact") and str(n.get_interaction_text()).contains("{interact}"):
			raw_target = n
			break
	if raw_target:
		site.player.interactor.focused = raw_target
		site.player.interactor._update_prompt()
		check(site.player.interactor._last_prompt.begins_with("F:"), "los avisos al mirar algo muestran la tecla actual (%s)" % site.player.interactor._last_prompt)
	else:
		check(false, "(prueba) hay algo en la calle con aviso de tecla")
	var hints := site.find_children("Hint", "Label3D", true, false)
	check(not hints.is_empty() and hints.all(func(h: Label3D) -> bool: return not h.text.contains("{")),
		"los letreros de indicaciones muestran la tecla actual")
	site.hud.clear_toasts()
	site.hud.show_toast(tr("RENO_KEPT"))
	check(not site.hud._toast.text.contains("{") and site.hud._toast.text.contains("B"), "los avisos emergentes también")
	Settings.reset_bindings()
	# Resumen del día: el foco llega después de un momento
	GameState.advance_minutes(24 * 60)
	var summary: DaySummary = site.menus["summary"]
	await get_tree().process_frame
	check(summary.visible and get_viewport().gui_get_focus_owner() == null, "al aparecer el resumen ningún botón tiene el foco (un salto no lo pasa)")
	check(summary._map_button.text.contains("Tab") and not summary._map_button.text.contains("{"), "el botón del mapa dice la tecla actual")
	await get_tree().create_timer(summary.focus_delay + 0.15, true).timeout
	check(get_viewport().gui_get_focus_owner() == summary._next_button, "un momento después 'Siguiente día' tiene el foco")
	summary.close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false

	# Teclas extra de fábrica: se pueden usar en otra acción (se le quitan a la primera)
	var up := _key_event(KEY_UP)
	check(Settings.binding_conflict("jump", up) == "" and Settings.rebind("jump", up), "la flecha arriba (extra de 'avanzar') se puede usar para saltar")
	var forward_has_up := InputMap.action_get_events("move_forward").any(func(e: InputEvent) -> bool:
		return e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_UP)
	check(not forward_has_up and Settings.get_bindings_text("move_forward") == "W", "'avanzar' queda solo con la W")
	var real_settings: String = Settings.save_path
	Settings.save_path = "user://test_teclas_extra.cfg"
	Settings.save_now()
	Settings.reset_bindings()
	Settings.load_settings()
	check(Settings.get_binding_text("jump") == tr("KEYNAME_UP") or Settings.get_binding_text("jump").to_lower().contains("up")
		or Settings.get_binding_text("jump").contains("arriba"), "se guarda y se carga igual (%s)" % Settings.get_binding_text("jump"))
	check(Settings.get_bindings_text("move_forward") == "W", "al cargar, 'avanzar' sigue sin la flecha")
	check(Settings.binding_conflict("move_forward", _key_event(KEY_W)) == "" and Settings.binding_conflict("jump", _key_event(KEY_W)) == "move_forward",
		"la tecla principal de otra acción sigue protegida")
	Settings.reset_bindings()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Settings.save_path))
	Settings.save_path = real_settings
	Settings.save_now()

	# Una mancha a medio limpiar sigue igual al día siguiente
	GameState.new_game()
	var shop := await _open_esperanza_shop(false)
	var half := shop.inspection.on_prep_step(FishOrder.Step.SCALE, Vector3(1.0, 0, -1.5), 0.0)
	half.add_progress(0.5)
	var saved := shop.inspection.export_messes()
	shop.inspection.start_day(saved)
	await get_tree().process_frame
	var again := shop.inspection.get_messes()
	check(again.size() == 1 and is_equal_approx(again[0].progress, 0.5), "una mancha a medio limpiar sigue a medio limpiar al día siguiente")
	shop.inspection.start_day([[0.5, -1.0]])
	await get_tree().process_frame
	check(shop.inspection.get_messes().size() == 1 and shop.inspection.get_messes()[0].progress == 0.0, "las manchas de partidas viejas (sin avance) cargan bien")
	shop.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()


# --- Ranuras de partida ----------------------------------------------------------------

func _test_save_slots() -> void:
	print("-- Fase 9: ranuras de partida")
	var suite_path := SaveGame.path
	check(SaveGame.SLOTS >= 3 and SaveGame.path_for_slot(2) != SaveGame.path_for_slot(1), "hay %d ranuras de partida" % SaveGame.SLOTS)
	for n in range(1, SaveGame.SLOTS + 1):
		SaveGame.delete_slot(n)
	# La partida de antes (un solo archivo) pasa a la ranura 1
	var legacy := SaveGame.base + ".json"
	GameState.new_game()
	GameState.day = 7
	SaveGame.path = legacy
	SaveGame.save()
	check(SaveGame.migrate_legacy() and SaveGame.slot_exists(1) and not FileAccess.file_exists(legacy)
		and int(SaveGame.read_slot(1).get("day", 0)) == 7, "la partida guardada de antes pasa a la ranura 1")
	check(not SaveGame.migrate_legacy(), "solo se pasa una vez")
	# Dos partidas: Continuar abre la más reciente
	SaveGame.select_slot(3)
	GameState.new_game()
	GameState.day = 21
	GameState.money = 345.0
	SaveGame.save()
	check(SaveGame.latest_slot() == 3 and SaveGame.first_free_slot() == 2, "la más reciente es la 3 y la 2 está libre")
	var menu: Control = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	check(menu._continue_button.visible and menu._continue_button.text.contains("21") and menu._load_button.visible,
		"Continuar abre la partida más reciente (día 21) y aparece Cargar partida")
	menu.open_slots("load")
	await get_tree().process_frame
	var rows: Array = menu._slots_box.get_children().filter(func(r: Node) -> bool: return not r.is_queued_for_deletion())
	var texts: Array[String] = []
	for r in rows:
		texts.append(((r as Node).get_child(0) as Label).text)
	check(rows.size() == SaveGame.SLOTS and texts[0].contains("7") and texts[1] == tr("SLOT_EMPTY") % 2
		and texts[2].contains("21") and texts[2].contains(GameState.format_money(345.0)), "la lista muestra el día, el dinero y las vacías")
	var load_buttons: Array = rows.map(func(r: Node) -> Button: return (r as Node).get_child(1) as Button)
	check(not (load_buttons[0] as Button).disabled and (load_buttons[1] as Button).disabled, "una ranura vacía no se puede cargar")
	# Borrar con confirmación
	menu.ask_delete_slot(1)
	check(menu._confirm_root.visible and SaveGame.slot_exists(1), "borrar pide confirmación")
	menu._cancel_confirm()
	check(SaveGame.slot_exists(1) and menu._slots_root.visible, "con 'No' no se borra")
	menu.ask_delete_slot(1)
	menu._confirm_action.call()
	check(not SaveGame.slot_exists(1), "con 'Sí' se borra")
	# Datos dañados
	var broken := FileAccess.open(SaveGame.path_for_slot(2), FileAccess.WRITE)
	broken.store_string("{ no es json")
	broken.close()
	check(menu.slot_text(2, SaveGame.read_slot(2), SaveGame.slot_exists(2)) == tr("SLOT_BROKEN") % 2, "una partida dañada se muestra como dañada")
	menu.queue_free()
	await get_tree().process_frame
	for n in range(1, SaveGame.SLOTS + 1):
		SaveGame.delete_slot(n)
	SaveGame.select_slot(1)
	SaveGame.path = suite_path
	GameState.new_game()


# --- Récords y logros nuevos --------------------------------------------------------------

## Juega un día "de mentira" con esa ganancia (ventas menos pescado) y devuelve el resumen.
func _fake_day(profit: float, mode := "") -> Dictionary:
	GameState.activity_mode = mode
	GameState.activity = "casa_esperanza" if mode == "home" else ""
	GameState.start_day()
	GameState.stats["revenue"] = maxf(profit, 0.0) + 20.0
	GameState.stats["fish_cost"] = 20.0 - minf(profit, 0.0)
	var result := {}
	var catch := func(s: Dictionary) -> void: result.merge(s, true)
	GameState.day_ended.connect(catch)
	GameState.end_day()
	GameState.day_ended.disconnect(catch)
	GameState.day += 1
	return result


func _test_records() -> void:
	print("-- Fase 9: récords y logros nuevos")
	for id in ["profit_streak", "record_day", "feria"]:
		var found := GameState.achievements.filter(func(a: GoalData) -> bool: return a.id == id)
		check(found.size() == 1 and tr(found[0].title_key) != found[0].title_key and tr(found[0].description_key) != found[0].description_key,
			"existe el logro '%s' con sus textos" % id)
	GameState.new_game()
	GameState.missions_done.assign(GameState.missions.map(func(m: GoalData) -> String: return m.id))  # sin premios de misiones
	GameState.achievements_unlocked.erase("profit_streak")
	GameState.achievements_unlocked.erase("record_day")
	GameState.achievements_unlocked.erase("feria")
	var d1 := _fake_day(10.0)
	check(not d1.get("record", false) and not d1.has("profit_yesterday"), "el primer día no hay récord ni comparación")
	var d2 := _fake_day(20.0)
	var d3 := _fake_day(50.0)
	check(d3.get("record", false) and is_equal_approx(float(d3.get("profit_yesterday", 0.0)), float(d2["profit"])),
		"el tercer día, el mejor hasta ahora es récord y se compara con ayer")
	var d4 := _fake_day(30.0)
	check(not d4.get("record", false), "un día peor no es récord")
	check(int(GameState.lifetime["profit_streak"]) == 4, "cuatro días seguidos con ganancia")
	_fake_day(0.0, "home")
	check(int(GameState.lifetime["profit_streak"]) == 4, "un día en casa no corta la racha")
	for i in 2:
		_fake_day(15.0)
	check(not GameState.achievements_unlocked.has("profit_streak"), "con seis días todavía no hay logro")
	_fake_day(15.0)
	check(GameState.achievements_unlocked.has("profit_streak"), "siete días seguidos con ganancia: logro 'Semana redonda'")
	_fake_day(-5.0)
	check(int(GameState.lifetime["profit_streak"]) == 0 and int(GameState.lifetime["profit_streak_best"]) == 7, "un día con pérdida corta la racha (el récord queda)")
	_fake_day(320.0)
	check(GameState.achievements_unlocked.has("record_day"), "un día de $300 o más: logro 'Día de récord'")
	var record_goal: GoalData = GameState.achievements.filter(func(a: GoalData) -> bool: return a.id == "record_day")[0]
	check(GameState.goal_progress_text(record_goal).begins_with("$"), "el avance del logro se muestra en dólares")
	GameState.lifetime["season_fish_feria_bucaramanga"] = 30
	GameState.check_goals()
	check(GameState.achievements_unlocked.has("feria"), "30 pescados en la Feria: logro 'Fiestero'")
	# El resumen lo muestra
	var summary := DaySummary.new()
	add_child(summary)
	var s := GameState.get_summary()
	s["record"] = true
	s["profit_yesterday"] = 12.0
	summary.show_summary(s)
	check(summary._body.text.contains(tr("SUMMARY_RECORD")) and summary._body.text.contains(tr("SUMMARY_YESTERDAY") % GameState.format_money(12.0)),
		"el resumen dice si es récord y cuánto ganó ayer")
	summary.close()
	summary.queue_free()
	get_tree().paused = false
	GameState.new_game()


# --- Errores de la quinta revisión -------------------------------------------------------

func _test_audit5_fixes() -> void:
	print("-- Fase 9: errores de la quinta revisión")
	# Teclas: intercambiar dos teclas da lo mismo durante la partida y al volver a abrir
	Settings.reset_bindings()
	check(Settings.rebind("offer_extra", _key_event(KEY_T)) and Settings.rebind("interact", _key_event(KEY_R))
		and Settings.rebind("offer_extra", _key_event(KEY_E)), "(prueba) intercambiar E y R entre usar y ñapa")
	var live := Settings.get_bindings_text("interact")
	check(live.contains("R") and live.contains(tr("KEY_MOUSE_LEFT")) and Settings.get_bindings_text("offer_extra") == "E",
		"usar queda con R y el clic izquierdo; la ñapa con E (%s)" % live)
	var real_settings: String = Settings.save_path
	Settings.save_path = "user://test_intercambio.cfg"
	Settings.save_now()
	Settings.reset_bindings()
	Settings.load_settings()
	check(Settings.get_bindings_text("interact") == live and Settings.get_bindings_text("offer_extra") == "E",
		"al volver a abrir el juego las teclas son las mismas (usar sigue con el clic)")
	Settings.reset_bindings()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Settings.save_path))
	Settings.save_path = real_settings
	Settings.save_now()

	# Libro de cuentas y récords: incluyen los domicilios que se cobran al cerrar el día
	GameState.new_game()
	GameState.missions_done.assign(GameState.missions.map(func(m: GoalData) -> String: return m.id))  # sin premios de misiones
	var shop := await _open_esperanza_shop(true)
	shop.delivery_desk.orders.append({"species": "mojarra", "prep": 0, "delivered": 1, "paid": 25.0, "restaurant": true,
		"quantity": 3, "minutes_left": 60.0})
	var ended := {}
	var catch := func(s: Dictionary) -> void: ended.merge(s, true)
	GameState.day_ended.connect(catch)
	GameState.advance_minutes(24 * 60)
	GameState.day_ended.disconnect(catch)
	check(float(ended.get("delivery_revenue", 0.0)) >= 25.0 and is_equal_approx(float(GameState.history[-1]["profit"]), float(ended["profit"])),
		"el libro de cuentas anota lo mismo que el resumen (con los domicilios a medio entregar)")
	var summary: DaySummary = shop.menus["summary"]
	summary.close()
	shop.queue_free()
	await get_tree().process_frame
	get_tree().paused = false

	# El resumen del día: dos toques rápidos de Espacio o A no pasan el día; el mapa encima conserva el foco
	GameState.new_game()
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	var day_before := GameState.day
	GameState.advance_minutes(24 * 60)
	summary = site.menus["summary"]
	await get_tree().process_frame
	_push(_key_event(KEY_SPACE))
	_push(_key_event(KEY_SPACE))
	_push(_pad(JOY_BUTTON_A))
	await get_tree().process_frame
	check(summary.visible and GameState.day == day_before, "tocar Espacio o A varias veces al aparecer el resumen no pasa el día")
	site.open_menu("map")
	await get_tree().create_timer(summary.focus_delay + 0.15, true).timeout
	check(not _focus_in(summary), "si se abre el mapa encima, el resumen no le quita el foco")
	site.menus["map"].close()
	await get_tree().process_frame
	check(_focus_in(summary), "al cerrar el mapa, el resumen recupera el foco")
	summary.close()
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false

	# Ranuras de partida: reemplazar no deja copia; migración completa; Continuar salta las dañadas
	var suite_path := SaveGame.path
	for n in range(1, SaveGame.SLOTS + 1):
		SaveGame.delete_slot(n)
	GameState.new_game()
	GameState.day = 41
	SaveGame.select_slot(1)
	SaveGame.save()
	SaveGame.save()
	check(FileAccess.file_exists(SaveGame.backup_path()), "(prueba) la ranura 1 tiene copia de respaldo")
	var menu: Control = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	SaveGame.delete_slot(1)  # lo mismo que hace _start_new_game antes de guardar
	check(not FileAccess.file_exists(SaveGame.path_for_slot(1) + ".bak"), "al reemplazar una partida no queda ni su copia")
	var legacy := SaveGame.base + ".json"
	GameState.new_game()
	GameState.day = 9
	SaveGame.path = legacy + ".bak"
	SaveGame.save()
	check(SaveGame.migrate_legacy() and int(SaveGame.read_slot(1).get("day", 0)) == 9, "si de la partida vieja solo queda la copia, también pasa")
	GameState.day = 12
	SaveGame.path = legacy
	SaveGame.save()
	check(SaveGame.migrate_legacy() and int(SaveGame.read_slot(2).get("day", 0)) == 12, "si la ranura 1 está ocupada, la partida vieja va a la siguiente libre")
	GameState.new_game()
	GameState.day = 30
	SaveGame.select_slot(3)
	SaveGame.save()
	var broken := FileAccess.open(SaveGame.path_for_slot(3), FileAccess.WRITE)
	broken.store_string("dañada")
	broken.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveGame.path_for_slot(3) + ".bak"))
	check(SaveGame.latest_slot() == 2, "Continuar salta una partida dañada (abre la última que sí sirve)")
	SaveGame.select_slot(1)
	SaveGame.save()
	check(SaveGame.latest_slot() == 1, "Continuar abre la que se guardó por última vez (aunque sea en el mismo segundo)")
	menu.queue_free()
	await get_tree().process_frame
	for n in range(1, SaveGame.SLOTS + 1):
		SaveGame.delete_slot(n)
	# Solo partidas dañadas: "Cargar partida" sigue visible para poder borrarlas
	broken = FileAccess.open(SaveGame.path_for_slot(2), FileAccess.WRITE)
	broken.store_string("dañada")
	broken.close()
	menu = load("res://ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	check(not menu._continue_button.visible and menu._load_button.visible, "con solo partidas dañadas se puede entrar a Cargar partida para borrarlas")
	menu.queue_free()
	await get_tree().process_frame
	for n in range(1, SaveGame.SLOTS + 1):
		SaveGame.delete_slot(n)
	SaveGame.select_slot(1)
	SaveGame.path = suite_path

	# El ayudante no tapa la tabla
	var helper := ShopAssistant.new()
	add_child(helper)
	check(helper.collision_layer == 0, "el rayo de la mirada atraviesa al ayudante (no tapa la tabla)")
	helper.queue_free()
	GameState.new_game()


# --- Decoración de temporada -----------------------------------------------------------

func _decor_site(zone: String, day: int) -> WorkSite:
	GameState.new_game()
	GameState.zone_id = zone
	if not GameState.unlocked_zones.has(zone):
		GameState.unlocked_zones.append(zone)
	GameState.day = day
	var site: WorkSite = load(GameState.get_zone(zone).scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	return site


func _test_season_decor() -> void:
	print("-- Fase 9: decoración de temporada")
	var expected := {"feria_bucaramanga": ["barrio", "bunting"], "semana_santa": ["giron", "bunting"], "skrei": ["noruega", "fish_racks"]}
	for season: SeasonData in GameState.seasons:
		if not expected.has(season.id):
			continue
		check(season.decor == expected[season.id][1], "%s tiene decoración (%s)" % [season.id, season.decor])
		var site := await _decor_site(expected[season.id][0], season.start_day)
		var decor := site.season_decor
		var meshes := decor.get_children().filter(func(n: Node) -> bool: return n is MeshInstance3D and not n.is_queued_for_deletion())
		check(decor.current == season.id and decor.pieces > 50 and meshes.size() == 1,
			"en %s la calle se decora (%d piezas en una sola malla)" % [season.id, decor.pieces])
		site.queue_free()
		await get_tree().process_frame
	# Sin temporada no hay decoración, y se quita cuando la temporada termina
	var plain := await _decor_site("barrio", 2)
	check(plain.season_decor.current == "" and plain.season_decor.get_child_count() == 0, "sin temporada la calle queda normal")
	var feria: SeasonData = null
	for season: SeasonData in GameState.seasons:
		if season.id == "feria_bucaramanga":
			feria = season
	GameState.day = feria.start_day
	plain.season_decor.refresh()
	check(plain.season_decor.current == "feria_bucaramanga", "al empezar la Feria aparecen los banderines")
	GameState.day = feria.start_day + feria.duration_days
	plain.season_decor.refresh()
	await get_tree().process_frame
	check(plain.season_decor.current == "" and plain.season_decor.get_child_count() == 0, "cuando termina la temporada se quitan")
	# En el modo foto se ocultan los letreros de estado (no los letreros pintados)
	plain.hud.set_photo_mode(true)
	var status := plain.cart.get_node("StatusLabel") as Label3D
	var trash_label: Label3D = null
	for t in plain.find_children("*", "TrashCan", true, false):
		trash_label = t.get_node_or_null("Label")
	check(not status.visible and (trash_label == null or not trash_label.visible), "en el modo foto se ocultan los letreros de la carretilla y la caneca")
	plain.hud.set_photo_mode(false)
	check(status.visible, "al salir del modo foto vuelven")
	plain.queue_free()
	await get_tree().process_frame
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
	GameState.mark_tutorial("sold")  # Fase 18: los eventos de la calle llegan después de la primera venta
	GameState.reputation = 3.5
	GameState.day = 2  # Fase 18 (P-28): el día 1 no trae eventos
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

	# Si se va sin probar (fila llena o sin el pescado que busca), el jugador sabe por qué;
	# con precios muy altos, mala reseña
	site = await _influencer_site()
	var messages: Array[String] = []
	var catch := func(t: String) -> void: messages.append(t)
	GameState.notify.connect(catch)
	for i in GameState.balance.max_queue:
		var filler := site.spawner.spawn_passerby(true, "habitual")
		site.spawner.add_to_queue(filler, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	site.spawner.on_customer_decide(site.events.fire("influencer") as Customer)
	check(messages.has(tr("INFLUENCER_LEFT_QUEUE")), "si la fila está llena, avisa que la influenciadora se fue sin probar")
	site.spawner.clear_all()
	await get_tree().process_frame
	site.spawner.on_customer_decide(site.events.fire("influencer") as Customer)
	check(messages.has(tr("INFLUENCER_LEFT_NOTHING")), "si no hay pescado fresco, avisa que se fue sin probar")
	for sp in GameState.get_zone_species():
		site.cart.buy_fish(sp)
		GameState.set_sell_price(sp.id, 999.0)
	site.spawner.on_customer_decide(site.events.fire("influencer") as Customer)
	check(int(GameState.stats["influencer_review"]) == -1, "con precios muy altos publica una mala reseña")
	GameState.notify.disconnect(catch)
	site.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	GameState.new_game()
