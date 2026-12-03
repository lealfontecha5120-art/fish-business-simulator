class_name DemoEndPage
extends GameMenu
## Fin de la demo (Fase 12, Paso 10): lo que logró el jugador, lo que trae el juego completo y la
## invitación a agregarlo a la lista de deseados de Steam. Sale al pulsar "Terminar la demo" en el
## resumen del último día; de aquí se vuelve al menú principal (la partida queda guardada).
## El botón de la tienda solo aparece con Steam abierto y el App ID del juego completo puesto: abre la
## página en el overlay de Steam, sin navegador ni programas aparte (ver docs/STEAM.md).

const MAIN_MENU_SCENE := "res://ui/main_menu.tscn"

## Si el último día no se pudo guardar (ni al terminar el día ni al pulsar "Terminar la demo").
var save_failed := false

var _stats: Label
var _save_note: Label
var _store_button: Button
var _back_button: Button


func _init() -> void:
	closable = false
	panel_width = 1040.0
	# Sale justo después de pulsar el botón del resumen: el foco llega un momento después, para que una
	# segunda pulsación no se salte la página sin leerla.
	focus_delay = 0.6


func _build(column: VBoxContainer) -> void:
	column.add_child(UIStyle.make_title("DEMO_END_TITLE", UIStyle.SIZE_SUBTITLE))
	# Lo logrado: una lista corta, centrada como bloque.
	var center := CenterContainer.new()
	column.add_child(center)
	_stats = make_label("", 0, false)
	_stats.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
	center.add_child(_stats)
	_save_note = make_label("DEMO_END_SAVE_FAILED")
	_save_note.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
	_save_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_save_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_save_note)
	var full_title := UIStyle.make_title("DEMO_END_FULL_TITLE", UIStyle.SIZE_SECTION)
	full_title.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(full_title)
	var full := make_label("DEMO_END_FULL")
	full.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
	full.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(full)
	var wishlist := make_label("DEMO_END_WISHLIST")
	wishlist.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
	wishlist.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wishlist.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wishlist.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(wishlist)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	column.add_child(buttons)
	_store_button = UIStyle.make_button("DEMO_END_STORE")
	_store_button.pressed.connect(func() -> void: SteamService.open_store_page())
	buttons.add_child(_store_button)
	_back_button = UIStyle.make_button("DEMO_END_BACK")
	_back_button.pressed.connect(_back_to_menu)
	buttons.add_child(_back_button)


func refresh() -> void:
	_stats.text = tr("DEMO_END_STATS") % [GameState.day, int(GameState.lifetime_value("served")),
		GameState.lifetime_value("kg_sold"), GameState.missions_done.size(), GameState.format_money(GameState.money)]
	_save_note.visible = save_failed
	_save_note.modulate = UIStyle.bad(Color(1.0, 0.5, 0.45))
	_store_button.visible = SteamService.can_open_store()
	_first_focus = _store_button if _store_button.visible else _back_button
	SessionLog.write("Fin de la demo: %s" % SessionLog.context_line())


func _back_to_menu() -> void:
	SessionLog.write("Sale al menú principal desde el fin de la demo")
	get_tree().paused = false
	# Con la pantalla de carga, como las demás vueltas al menú (G2).
	LoadingScreen.change_scene(get_tree(), MAIN_MENU_SCENE)
