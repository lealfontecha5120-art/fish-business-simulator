extends Control
## Menú principal: Continuar (la partida guardada más reciente), Cargar partida, Nueva
## partida, Opciones, Créditos y Salir. Hay SaveGame.SLOTS ranuras de partida.

## Fondo 3D (la calle del barrio); null sin pantalla.
var backdrop: MenuBackdrop
var _continue_button: Button
## Modo moderador (systems/moderator.gd): un botón chico abajo a la izquierda, solo en las versiones de depuración o
## con --moderador (no cambia la columna de botones del jugador).
var moderator_button: Button
var moderator_panel: ModeratorPanel
var _quit_button: Button
var _load_button: Button
var _new_button: Button
var _menu_root: Control
var _confirm_root: Control
var _confirm_text: Label
var _confirm_no: Button
## Qué hacer si se responde "Sí" en la pregunta de confirmación.
var _confirm_action := Callable()
## Pregunta del registro de la sesión (Paso 9), antes de jugar la primera vez.
var _log_root: Control
var _log_no: Button
## Escena a la que se va después de responder.
var _log_scene := ""
## Fase 22 (P-60): la primera vez que se va a jugar, el juego ofrece los subtítulos de los sonidos (antes venían
## apagados y nada lo decía).
var _subs_root: Control
var _subs_no: Button
var _slots_root: Control
var _slots_title: Label
var _slots_box: VBoxContainer
var _slots_back: Button
## "load" (cargar una partida) o "new" (elegir dónde empezar una nueva).
var slots_mode := "load"
var _options: OptionsMenu
var credits: CreditsPage
## Ranura de la partida que abre "Continuar" (-1 si no hay).
var _latest := -1


func _ready() -> void:
	# Un menú: se dibuja a 30 FPS como la pausa (Settings, G1).
	add_to_group("menu_screen")
	# Nunca empieza en pausa (G1, ronda 1: si se llegaba desde una escena que quedó en pausa, el menú no
	# respondía) ni con una medición a medias.
	get_tree().paused = false
	if Settings.measuring:
		Settings.end_measuring()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Audio.play_music("cumbia")
	Audio.play_ambience("")
	Audio.set_rain(false)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UIStyle.get_theme()
	# Las versiones anteriores tenían una sola partida: pasa a la ranura 1.
	SaveGame.migrate_legacy()

	# Fondo: la calle del barrio en 3D (Paso 7). Sin pantalla (pruebas) queda el color de antes.
	if DisplayServer.get_name() != "headless":
		backdrop = MenuBackdrop.new()
		add_child(backdrop)
		var shade := ColorRect.new()
		shade.color = Color(0.071, 0.129, 0.184, 0.28)
		shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		shade.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(shade)
	else:
		var background := ColorRect.new()
		background.color = Color(0.11, 0.37, 0.48)
		background.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		add_child(background)

	_menu_root = Control.new()
	_menu_root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_menu_root)

	var column := UIStyle.make_centered_panel(_menu_root, 680.0)
	if backdrop:
		# El panel va a la izquierda: a la derecha se ven la calle y la carretilla del fondo.
		var scroll := _menu_root.get_node("PanelScroll") as Control
		scroll.anchor_right = 0.6
	var logo := GameLogo.new()
	logo.size_flags_horizontal = SIZE_SHRINK_CENTER
	column.add_child(logo)
	var subtitle := UIStyle.make_title("MENU_SUBTITLE", UIStyle.SIZE_TEXT)
	subtitle.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(subtitle)

	_continue_button = _add_button(column, "MENU_CONTINUE", _on_continue)
	_continue_button.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_load_button = _add_button(column, "MENU_LOAD_GAME", func() -> void: open_slots("load"))
	_new_button = _add_button(column, "MENU_NEW_GAME", _on_new_game)
	_add_button(column, "MENU_OPTIONS", _open_options)
	_add_button(column, "MENU_CREDITS", _open_credits)
	_quit_button = _add_button(column, "MENU_QUIT", func() -> void:
		SessionLog.closing("Sale del juego desde el menú principal")
		Settings.flush()
		get_tree().quit())

	var version := Label.new()
	version.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	version.text = "v%s" % ProjectSettings.get_setting("application/config/version", "")
	if GameState.is_demo():
		version.text = tr("DEMO_TAG") + "  " + version.text
	version.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
	version.offset_left = -240
	version.offset_top = -48
	version.offset_right = -20
	version.offset_bottom = -16
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(version)
	if Moderator.is_available():
		_build_moderator()
		# En las capturas (herramientas), el menú como lo ve el jugador: sin el botón (P-72).
		moderator_button.visible = not Settings.tool_mode

	_build_slots()
	_build_confirm()
	_build_log_question()
	_build_subtitles_question()
	SessionLog.at_main_menu()
	# Entrada (Paso 7): fundido desde el negro y los botones apareciendo uno tras otro.
	if DisplayServer.get_name() != "headless":
		ScreenFade.fade_in(0.7)
		var i := 0
		for b in column.get_children():
			if b is Button:
				(b as Control).modulate.a = 0.0
				create_tween().tween_property(b, "modulate:a", 1.0, 0.25).set_delay(0.25 + i * 0.06)
				i += 1

	_options = OptionsMenu.new()
	_options.visible = false
	_options.allow_performance_test = true
	_options.closed.connect(_close_options)
	_options.performance_test_requested.connect(start_performance_test)
	add_child(_options)
	credits = CreditsPage.new()
	credits.visible = false
	credits.closed.connect(func() -> void:
		credits.visible = false
		_menu_root.visible = true
		_refresh())
	add_child(credits)
	_refresh()
	# Fase 12, G1: la Prueba de rendimiento desde la línea de comandos, o la calidad automática la primera vez.
	if PerformanceTest.requested_from_cmdline():
		PerformanceTest.mark_cmdline_handled()
		start_performance_test.call_deferred()
	elif not bool(Settings.get_value("auto_quality_done")) and backdrop:
		_run_auto_quality.call_deferred()
	elif Settings.deck_preset_applied:
		# La primera vez en la Steam Deck: qué nivel quedó y cómo lograr 40 FPS parejos (G1, ronda 1).
		Settings.deck_preset_applied = false
		_show_notice(tr("DECK_PRESET_NOTICE"), 14.0)


func _add_button(column: VBoxContainer, key: String, action: Callable) -> Button:
	var b := UIStyle.make_button(key)
	b.size_flags_horizontal = SIZE_SHRINK_CENTER
	b.pressed.connect(action)
	column.add_child(b)
	return b


## Da el foco al final del cuadro, si el botón sigue en pantalla (la lista se rehace a veces).
func _grab_later(c: Control) -> void:
	(func() -> void:
		if is_instance_valid(c) and c.is_inside_tree() and c.is_visible_in_tree():
			c.grab_focus()).call_deferred()


func _dimmed_page() -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	root.visible = false
	add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.5)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	root.add_child(dim)
	return root


# --- Ranuras de partida ------------------------------------------------------

func _build_slots() -> void:
	_slots_root = _dimmed_page()
	var column := UIStyle.make_centered_panel(_slots_root, 980.0)
	_slots_title = UIStyle.make_title("", UIStyle.SIZE_SUBTITLE)
	_slots_title.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	column.add_child(_slots_title)
	_slots_box = VBoxContainer.new()
	_slots_box.add_theme_constant_override("separation", 12)
	column.add_child(_slots_box)
	_slots_back = _add_button(column, "MENU_BACK", close_slots)


## Abre la lista de partidas para cargar una ("load") o para elegir dónde empezar ("new").
func open_slots(mode: String) -> void:
	slots_mode = mode
	_menu_root.visible = false
	_confirm_root.visible = false
	_slots_root.visible = true
	_refresh_slots()


func close_slots() -> void:
	_slots_root.visible = false
	_menu_root.visible = true
	_refresh()


func _refresh_slots() -> void:
	_slots_title.text = tr("SLOTS_TITLE_LOAD" if slots_mode == "load" else "SLOTS_TITLE_NEW")
	for child in _slots_box.get_children():
		_slots_box.remove_child(child)
		child.queue_free()
	var first: Button = null
	for n in range(1, SaveGame.SLOTS + 1):
		var data := SaveGame.read_slot(n)
		var used := SaveGame.slot_exists(n)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		var info := Label.new()
		info.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		info.custom_minimum_size.x = 560
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.text = slot_text(n, data, used)
		var blocked := slots_mode == "load" and demo_blocks(data)
		if blocked:
			info.text += "\n" + tr("SLOT_DEMO_FULL_GAME") % GameState.balance.demo_days
		row.add_child(info)
		var main := Button.new()
		main.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		main.custom_minimum_size = Vector2(200, 50)
		if slots_mode == "load":
			main.text = tr("SLOT_LOAD")
			main.disabled = data.is_empty() or blocked
			main.pressed.connect(load_slot.bind(n))
		else:
			main.text = tr("SLOT_REPLACE") if used else tr("SLOT_START")
			main.pressed.connect(choose_new_slot.bind(n))
		main.set_meta("slot", n)
		row.add_child(main)
		if slots_mode == "load" and used:
			var delete := Button.new()
			delete.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
			delete.text = tr("SLOT_DELETE")
			delete.custom_minimum_size = Vector2(140, 50)
			delete.pressed.connect(ask_delete_slot.bind(n))
			row.add_child(delete)
		_slots_box.add_child(row)
		if first == null and not main.disabled:
			first = main
	_grab_later(first if first else _slots_back)


## Texto de una ranura: "Partida 1 — Día 12 · $450.00 · Plaza de mercado", vacía o dañada.
static func slot_text(n: int, data: Dictionary, used: bool) -> String:
	if data.is_empty():
		return TranslationServer.translate("SLOT_BROKEN" if used else "SLOT_EMPTY") % n
	var place := str(data.get("activity", ""))
	var entry := {"place": place if place != "" else str(data.get("zone_id", "barrio")), "mode": str(data.get("activity_mode", ""))}
	# Guardada al terminar el día: el lugar que abre al seguir, no el del día que terminó (revisión del Paso 7).
	var next: Variant = data.get("next_place", {})
	if bool(data.get("day_finished", false)) and next is Dictionary and str(next.get("place", "")) != "":
		entry = {"place": str(next.place), "mode": str(next.get("mode", ""))}
	return TranslationServer.translate("SLOT_INFO") % [n, shown_day(data),
		GameState.format_money(float(data.get("money", 0.0))), GameState.history_place_name(entry)]


## En la demo, una partida que sigue después del último día de la demo (del juego completo, o la de la demo
## ya terminada) no se abre: se sigue en el juego completo (revisión del Paso 10).
static func demo_blocks(data: Dictionary) -> bool:
	return GameState.is_demo() and not data.is_empty() and shown_day(data) > GameState.balance.demo_days


## El día con que sigue una partida: si se guardó al terminar el día (Paso 7), el siguiente. Es el que se muestra
## en Continuar, en la lista de partidas y en las preguntas de reemplazar y borrar.
static func shown_day(data: Dictionary) -> int:
	return int(data.get("day", 1)) + (1 if bool(data.get("day_finished", false)) else 0)


func load_slot(n: int) -> void:
	if demo_blocks(SaveGame.read_slot(n)):
		return
	SaveGame.select_slot(n)
	if SaveGame.load_into_game():
		# Al lugar de hoy: la zona, o el local / la pescadería / la casa si eso se eligió al dormir.
		go_play(GameState.get_location_scene_path())
	else:
		_refresh_slots()


func choose_new_slot(n: int) -> void:
	if SaveGame.slot_exists(n):
		_ask(tr("SLOT_CONFIRM_REPLACE") % [n, shown_day(SaveGame.read_slot(n))], _start_new_game.bind(n))
	else:
		_start_new_game(n)


func ask_delete_slot(n: int) -> void:
	_ask(tr("SLOT_CONFIRM_DELETE") % [n, shown_day(SaveGame.read_slot(n))], func() -> void:
		SaveGame.delete_slot(n)
		open_slots("load"))


# --- Pregunta de confirmación --------------------------------------------------

func _build_confirm() -> void:
	_confirm_root = _dimmed_page()
	var column := UIStyle.make_centered_panel(_confirm_root, 620.0)
	_confirm_text = UIStyle.make_title("", UIStyle.SIZE_TEXT)
	_confirm_text.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_confirm_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_confirm_text)
	_add_button(column, "MENU_CONFIRM_YES", func() -> void:
		var action := _confirm_action
		_confirm_action = Callable()
		_confirm_root.visible = false
		if action.is_valid():
			action.call())
	_confirm_no = _add_button(column, "MENU_CONFIRM_NO", _cancel_confirm)


func _ask(text: String, action: Callable) -> void:
	_confirm_text.text = text
	_confirm_action = action
	_slots_root.visible = false
	_menu_root.visible = false
	_confirm_root.visible = true
	# "No" tiene el foco para no borrar una partida por accidente.
	_grab_later(_confirm_no)


## "No": vuelve a la lista de partidas.
func _cancel_confirm() -> void:
	_confirm_action = Callable()
	_confirm_root.visible = false
	open_slots(slots_mode)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	# Esc o B: en la pregunta es "No"; en la lista de partidas, volver.
	if _log_root.visible:
		answer_log_question(false)
		get_viewport().set_input_as_handled()
	elif _subs_root.visible:
		answer_subtitles_question(false)
		get_viewport().set_input_as_handled()
	elif _confirm_root.visible:
		_cancel_confirm()
		get_viewport().set_input_as_handled()
	elif _slots_root.visible:
		close_slots()
		get_viewport().set_input_as_handled()


# --- Menú ----------------------------------------------------------------------

## Actualiza Continuar (la partida más reciente) y Cargar partida.
func _refresh() -> void:
	# En la demo, "Continuar" lleva a la última partida que la demo puede abrir.
	_latest = SaveGame.latest_slot(func(data: Dictionary) -> bool: return not demo_blocks(data))
	var data := SaveGame.read_slot(_latest) if _latest != -1 else {}
	_continue_button.visible = not data.is_empty()
	_continue_button.disabled = false
	# Visible si hay alguna partida, aunque esté dañada (así se puede borrar).
	_load_button.visible = _any_slot_used()
	if not data.is_empty():
		_continue_button.text = tr("MENU_CONTINUE_DAY") % shown_day(data)
		_grab_later(_continue_button)
	else:
		_grab_later(_new_button)


func _on_continue() -> void:
	if _latest == -1:
		return
	SaveGame.select_slot(_latest)
	if SaveGame.load_into_game():
		go_play(GameState.get_location_scene_path())
	else:
		_continue_button.text = tr("MENU_SAVE_BROKEN")
		_continue_button.disabled = true


func _any_slot_used() -> bool:
	for n in range(1, SaveGame.SLOTS + 1):
		if SaveGame.slot_exists(n):
			return true
	return false


## Sin partidas guardadas empieza en la ranura 1; si hay, se elige dónde.
func _on_new_game() -> void:
	if not _any_slot_used():
		_start_new_game(1)
	else:
		open_slots("new")


func _start_new_game(n: int) -> void:
	# Al reemplazar, la partida vieja no queda ni como copia de respaldo.
	SaveGame.delete_slot(n)
	SaveGame.select_slot(n)
	GameState.new_game()
	SaveGame.save()
	go_play(GameState.get_zone().scene_path)


## Va a jugar. La primera vez pregunta antes si se guarda el registro de la sesión (Paso 9).
func go_play(scene_path: String) -> void:
	if int(Settings.get_value("session_log")) < 0:
		_log_scene = scene_path
		_slots_root.visible = false
		_menu_root.visible = false
		_confirm_root.visible = false
		_subs_root.visible = false
		_log_root.visible = true
		_grab_later(_log_no)
		return
	if not bool(Settings.get_value("subtitles_asked")):
		_log_scene = scene_path
		_slots_root.visible = false
		_menu_root.visible = false
		_confirm_root.visible = false
		_subs_root.visible = true
		_grab_later(_subs_no)
		return
	# Con la pantalla de carga (G2).
	LoadingScreen.change_scene(get_tree(), scene_path)


func _build_log_question() -> void:
	_log_root = _dimmed_page()
	var column := UIStyle.make_centered_panel(_log_root, 760.0)
	column.add_child(UIStyle.make_title("SESSION_LOG_TITLE", UIStyle.SIZE_SECTION))
	var text := UIStyle.make_title("SESSION_LOG_ASK", UIStyle.SIZE_TEXT)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 700
	column.add_child(text)
	_add_button(column, "SESSION_LOG_YES", answer_log_question.bind(true))
	_log_no = _add_button(column, "SESSION_LOG_NO", answer_log_question.bind(false))


func answer_log_question(yes: bool) -> void:
	Settings.set_value("session_log", 1 if yes else 0)
	_log_root.visible = false
	if not bool(Settings.get_value("subtitles_asked")):
		_subs_root.visible = true
		_grab_later(_subs_no)
		return
	if _log_scene != "":
		LoadingScreen.change_scene(get_tree(), _log_scene)


func _build_subtitles_question() -> void:
	_subs_root = _dimmed_page()
	_subs_root.name = "SubtitlesQuestion"
	var column := UIStyle.make_centered_panel(_subs_root, 760.0)
	column.add_child(UIStyle.make_title("SUBTITLES_ASK_TITLE", UIStyle.SIZE_SECTION))
	var text := UIStyle.make_title("SUBTITLES_ASK", UIStyle.SIZE_TEXT)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 700
	column.add_child(text)
	_add_button(column, "SUBTITLES_ASK_YES", answer_subtitles_question.bind(true))
	_subs_no = _add_button(column, "SUBTITLES_ASK_NO", answer_subtitles_question.bind(false))


func answer_subtitles_question(yes: bool) -> void:
	Settings.set_value("subtitles", yes)
	Settings.set_value("subtitles_asked", true)
	_subs_root.visible = false
	if _log_scene != "":
		LoadingScreen.change_scene(get_tree(), _log_scene)


func _build_moderator() -> void:
	moderator_button = Button.new()
	moderator_button.name = "ModeratorButton"
	moderator_button.text = "MENU_MODERATOR"
	moderator_button.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	moderator_button.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT)
	moderator_button.offset_left = 20
	moderator_button.offset_top = -64
	moderator_button.offset_right = 260
	moderator_button.offset_bottom = -16
	moderator_button.grow_vertical = GROW_DIRECTION_BEGIN
	moderator_button.pressed.connect(open_moderator)
	add_child(moderator_button)
	# Revisión ronda 2: el botón se ve (y se alcanza con Tab) solo con la columna del menú a la vista. Antes, desde
	# Opciones, Créditos o las ranuras, Tab llegaba al botón que seguía detrás y abría el panel debajo de la página.
	_menu_root.visibility_changed.connect(func() -> void:
		moderator_button.visible = _menu_root.visible)
	# Con el mando y las flechas: abajo desde "Salir" (revisión: solo se llegaba con Tab o el ratón).
	_quit_button.focus_neighbor_bottom = _quit_button.get_path_to(moderator_button)
	moderator_button.focus_neighbor_top = moderator_button.get_path_to(_quit_button)
	for side in ["focus_neighbor_left", "focus_neighbor_right", "focus_neighbor_bottom"]:
		moderator_button.set(side, NodePath("."))
	moderator_panel = ModeratorPanel.new()
	moderator_panel.visible = false
	moderator_panel.closed.connect(func() -> void:
		moderator_panel.visible = false
		_menu_root.visible = true
		moderator_button.visible = true
		_grab_later(moderator_button))
	moderator_panel.go_requested.connect(func() -> void:
		# Sin la pregunta del registro de la sesión: es para revisar el juego, no una partida.
		LoadingScreen.change_scene(get_tree(), GameState.get_location_scene_path()))
	add_child(moderator_panel)


func open_moderator() -> void:
	# Solo desde la columna del menú (con otra página encima no se abre debajo de ella).
	if not _menu_root.visible:
		return
	_menu_root.visible = false
	_slots_root.visible = false
	_confirm_root.visible = false
	moderator_button.visible = false
	moderator_panel.visible = true


func _open_credits() -> void:
	_menu_root.visible = false
	credits.visible = true


func _open_options() -> void:
	_menu_root.visible = false
	_options.visible = true


func _close_options() -> void:
	_options.visible = false
	_menu_root.visible = true
	_refresh()


## Prueba de rendimiento (G1): cambia a su escena; al terminar vuelve aquí.
func start_performance_test() -> void:
	Settings.flush()
	get_tree().change_scene_to_file(PerformanceTest.SCENE_PATH)


## Calidad automática de la primera vez (G1): unos segundos midiendo el fondo del menú, con un aviso de
## lo que se hace; después dice qué calidad quedó y que se puede cambiar en Opciones.
func _run_auto_quality() -> void:
	_menu_root.visible = false
	# El botón del moderador tampoco, mientras mide (revisión del modo moderador).
	if moderator_button:
		moderator_button.visible = false
	var card := PanelContainer.new()
	card.theme = UIStyle.get_theme()
	card.set_anchors_and_offsets_preset(PRESET_CENTER)
	card.grow_horizontal = GROW_DIRECTION_BOTH
	card.grow_vertical = GROW_DIRECTION_BOTH
	add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	card.add_child(box)
	var label := Label.new()
	label.text = "AUTO_QUALITY_RUNNING"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(520, 24)
	bar.max_value = 1.0
	bar.show_percentage = false
	box.add_child(bar)
	var q := await AutoQuality.run(get_tree(), func(p: float) -> void:
		if is_instance_valid(bar):
			bar.value = p)
	card.queue_free()
	if not (moderator_panel and moderator_panel.visible):
		_menu_root.visible = true
		if moderator_button:
			moderator_button.visible = true
		_refresh()
	show_auto_quality_notice(q)


## Aviso de la calidad elegida (unos segundos arriba, sin tapar el menú). Si también se bajó la escala 3D,
## lo dice.
func show_auto_quality_notice(quality: int) -> void:
	var key := "AUTO_QUALITY_DONE_SCALE" if AutoQuality.last_lower_scale else "AUTO_QUALITY_DONE"
	_show_notice(tr(key) % tr(Settings.QUALITY_KEYS[clampi(quality, 0, 3)]), 10.0)


func _show_notice(text: String, seconds: float) -> void:
	var notice := Label.new()
	notice.name = "AutoQualityNotice"
	notice.theme = UIStyle.get_theme()
	notice.text = text
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.custom_minimum_size.x = minf(1100.0, get_viewport_rect().size.x - 64.0)
	notice.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	notice.grow_horizontal = GROW_DIRECTION_BOTH
	notice.offset_top = 24
	notice.add_theme_color_override("font_outline_color", UIStyle.COLOR_PANEL)
	notice.add_theme_constant_override("outline_size", 8)
	notice.modulate = UIStyle.COLOR_HIGHLIGHT
	add_child(notice)
	var tween := notice.create_tween()
	tween.tween_interval(seconds)
	tween.tween_property(notice, "modulate:a", 0.0, 1.0)
	tween.tween_callback(notice.queue_free)
