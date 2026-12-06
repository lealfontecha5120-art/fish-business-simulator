extends CanvasLayer
## Menú de pausa (tecla Esc o botón Start). Detiene el juego mientras está abierto.

const MAIN_MENU_SCENE := "res://ui/main_menu.tscn"

## Fase 25 (P-50): "Cerrar el día ahora".
var end_day_button: Button
const END_DAY_CONFIRM_MIN_MSEC := 500
const END_DAY_CONFIRM_MAX_MSEC := 6000
var _end_day_asked_at := -100000
var _root: Control
var _resume_button: Button
var _options: OptionsMenu
var _how_to: HowToPlay
var _goals: GoalsPage
var ledger: LedgerPage
## Modo moderador (systems/moderator.gd): cambiar de día, lugar o clima, la hora y los eventos (solo en ese modo).
var moderator_panel: ModeratorPanel


func _ready() -> void:
	layer = 10
	process_mode = PROCESS_MODE_ALWAYS

	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UIStyle.get_theme()
	add_child(_root)

	var dim := ColorRect.new()
	# Fase 29 (P-81): 65 % (con 45 % el subtítulo y el objetivo de atrás se leían cortados por el borde del panel).
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)

	var column := UIStyle.make_centered_panel(_root)
	column.add_child(UIStyle.make_title("PAUSE_TITLE"))
	_resume_button = UIStyle.make_button("MENU_RESUME")
	_resume_button.pressed.connect(resume)
	column.add_child(_resume_button)
	var options_button := UIStyle.make_button("MENU_OPTIONS")
	options_button.pressed.connect(_open_options)
	column.add_child(options_button)
	var how_button := UIStyle.make_button("MENU_HOW_TO_PLAY")
	how_button.pressed.connect(_open_how_to)
	column.add_child(how_button)
	var goals_button := UIStyle.make_button("MENU_GOALS")
	goals_button.pressed.connect(_open_goals)
	column.add_child(goals_button)
	var ledger_button := UIStyle.make_button("MENU_LEDGER")
	ledger_button.pressed.connect(_open_ledger)
	column.add_child(ledger_button)
	if GameState.moderator:
		var moderator_button := UIStyle.make_button("MENU_MODERATOR")
		moderator_button.name = "ModeratorButton"
		moderator_button.pressed.connect(_open_moderator)
		column.add_child(moderator_button)
	# Fase 21 (P-67): el modo foto, el reporte de errores y los FPS también con el mando o el ratón (antes solo con
	# F10, F8 y F3). Una fila de botones chicos, para que la pausa siga cabiendo en 1280×800 con el texto al 120 %.
	var tools := HBoxContainer.new()
	tools.name = "ToolsRow"
	tools.alignment = BoxContainer.ALIGNMENT_CENTER
	tools.add_theme_constant_override("separation", 10)
	for pair in [["PAUSE_PHOTO", "photo_mode"], ["PAUSE_BUG_REPORT", "bug_report"], ["PAUSE_FPS", "toggle_fps"]]:
		var b := Button.new()
		b.text = pair[0]
		b.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		b.custom_minimum_size = Vector2(170, 48)
		b.pressed.connect(_tool_action.bind(str(pair[1])))
		tools.add_child(b)
	column.add_child(tools)
	# Fase 25 (P-50): cerrar el día ahora (sale el resumen y se guarda) para salir sin perder lo hecho hoy.
	end_day_button = UIStyle.make_button("MENU_END_DAY_NOW")
	end_day_button.name = "EndDayNow"
	end_day_button.custom_minimum_size.x = 520
	# Jurado de la Fase 25 (A4): pide una segunda pulsada (no se deshace y está junto a "Menú principal").
	# Ronda 2 (R5): la segunda pulsada cuenta entre 0,5 y 6 s después de la primera (dos pulsadas seguidas del
	# mando no cierran el día; si pasa mucho rato, vuelve a preguntar).
	end_day_button.pressed.connect(func() -> void:
		var now := Time.get_ticks_msec()
		var waited := now - _end_day_asked_at
		if end_day_button.text != "MENU_END_DAY_CONFIRM" or waited > END_DAY_CONFIRM_MAX_MSEC:
			end_day_button.text = "MENU_END_DAY_CONFIRM"
			_end_day_asked_at = now
			return
		if waited < END_DAY_CONFIRM_MIN_MSEC:
			return
		end_day_button.text = "MENU_END_DAY_NOW"
		resume()
		GameState.close_day_now())
	column.add_child(end_day_button)
	var main_menu_button := UIStyle.make_button("MENU_MAIN_MENU_LOSE_DAY")
	main_menu_button.custom_minimum_size.x = 520
	main_menu_button.pressed.connect(_go_to_main_menu)
	column.add_child(main_menu_button)
	# Se guarda al empezar cada día: si sale ahora, el día de hoy se pierde (se avisa igual que en el menú principal).
	var quit_button := UIStyle.make_button("MENU_QUIT_LOSE_DAY")
	quit_button.custom_minimum_size.x = 520
	quit_button.pressed.connect(func() -> void:
		SessionLog.closing("Sale del juego desde la pausa")
		Settings.flush()
		get_tree().quit())
	column.add_child(quit_button)

	_options = OptionsMenu.new()
	_options.visible = false
	_options.closed.connect(_close_options)
	add_child(_options)
	_how_to = HowToPlay.new()
	_how_to.visible = false
	_how_to.closed.connect(_close_options)
	add_child(_how_to)
	_goals = GoalsPage.new()
	_goals.visible = false
	_goals.closed.connect(_close_options)
	add_child(_goals)
	ledger = LedgerPage.new()
	ledger.visible = false
	ledger.closed.connect(_close_options)
	add_child(ledger)
	if GameState.moderator:
		moderator_panel = ModeratorPanel.new()
		moderator_panel.in_game = true
		moderator_panel.visible = false
		moderator_panel.closed.connect(_close_options)
		moderator_panel.resume_requested.connect(resume)
		moderator_panel.summary_shown.connect(_hide_keep_paused)
		moderator_panel.go_requested.connect(func() -> void:
			get_tree().paused = false
			LoadingScreen.change_scene(get_tree(), GameState.get_location_scene_path()))
		add_child(moderator_panel)

	visible = false


func is_open() -> bool:
	return visible


func _unhandled_input(event: InputEvent) -> void:
	# B (o Esc) en la pausa sigue el juego; las páginas de opciones, ayuda y metas manejan su propio "volver".
	if visible and _root.visible and event.is_action_pressed("ui_cancel"):
		resume()
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("pause"):
		return
	if _options.visible or _how_to.visible or _goals.visible or ledger.visible \
			or (moderator_panel and moderator_panel.visible):
		_close_options()
	elif visible:
		resume()
	else:
		open()
	get_viewport().set_input_as_handled()


func open() -> void:
	# Cerrar el día solo tiene sentido con el día andando (no en el resumen ni en el menú).
	if end_day_button:
		end_day_button.visible = GameState.day_running
		end_day_button.text = "MENU_END_DAY_NOW"
	visible = true
	_root.visible = true
	UIStyle.appear(_root)
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	UIStyle.focus_later(_resume_button)


## Cierra la pausa y hace lo mismo que la tecla (el HUD y el registro de la sesión lo escuchan).
func _tool_action(action: String) -> void:
	resume()
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)


func resume() -> void:
	visible = false
	_options.visible = false
	_how_to.visible = false
	_goals.visible = false
	ledger.visible = false
	if moderator_panel:
		moderator_panel.visible = false
	get_tree().paused = false
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _open_options() -> void:
	_root.visible = false
	_options.visible = true


func _open_how_to() -> void:
	_root.visible = false
	_how_to.visible = true


func _open_goals() -> void:
	_root.visible = false
	_goals.visible = true


func _open_ledger() -> void:
	_root.visible = false
	ledger.visible = true


## Cierra la pausa sin quitarla ni capturar el ratón: el resumen del día ya está encima y lo maneja él.
func _hide_keep_paused() -> void:
	_close_options()
	visible = false


func _open_moderator() -> void:
	_root.visible = false
	moderator_panel.visible = true


func _close_options() -> void:
	_options.visible = false
	_how_to.visible = false
	_goals.visible = false
	ledger.visible = false
	if moderator_panel:
		moderator_panel.visible = false
	_root.visible = true
	UIStyle.focus_later(_resume_button)


func _go_to_main_menu() -> void:
	SessionLog.write("Sale al menú principal desde la pausa: %s" % SessionLog.context_line())
	get_tree().paused = false
	LoadingScreen.change_scene(get_tree(), MAIN_MENU_SCENE)
