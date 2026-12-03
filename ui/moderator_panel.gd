class_name ModeratorPanel
extends Control
## Panel del modo moderador (ver systems/moderator.gd). Desde el menú principal arma la partida de prueba: lugar,
## día (con su temporada), clima, reputación, dinero infinito y todo abierto. Desde la pausa cambia lo mismo (y se
## vuelve a entrar al lugar), adelanta la hora, termina el día o hace que pase un evento ahora.

signal closed
## Se pidió entrar o ir a otro día o lugar: quien abrió el panel cambia de escena.
signal go_requested
## Se pidió algo para ahora (la hora, el fin del día o un evento): quien abrió el panel sigue el juego.
signal resume_requested

## true en la pausa (con las acciones de "Ahora"); se pone antes de agregar el panel.
var in_game := false

var _place: OptionButton
var _day: HSlider
var _day_label: Label
var _weather: OptionButton
var _reputation: HSlider
var _reputation_label: Label
var _money: CheckButton
var _unlock: CheckButton
var _go: Button
var _now_box: VBoxContainer
var _events: HFlowContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UIStyle.get_theme()
	mouse_filter = MOUSE_FILTER_STOP
	process_mode = PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	var column := UIStyle.make_centered_panel(self, 860.0)
	column.add_child(UIStyle.make_title("MOD_TITLE", UIStyle.SIZE_SUBTITLE))
	var intro := Label.new()
	intro.text = "MOD_INTRO"
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.custom_minimum_size.x = 780
	intro.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	column.add_child(intro)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	_place = OptionButton.new()
	_place.name = "Place"
	_place.custom_minimum_size.x = 440
	for i in Moderator.PLACES.size():
		_place.add_item(Moderator.place_name(i))
	_place.item_selected.connect(func(_i: int) -> void: _update_labels())
	_add_row(grid, "MOD_PLACE", _place)
	var day_row := HBoxContainer.new()
	day_row.custom_minimum_size.x = 440
	_day = HSlider.new()
	_day.name = "Day"
	_day.min_value = 1
	_day.max_value = Moderator.MAX_DAY
	_day.step = 1
	_day.size_flags_horizontal = SIZE_EXPAND_FILL
	_day.size_flags_vertical = SIZE_SHRINK_CENTER
	_day.scrollable = false
	_day.value_changed.connect(func(_v: float) -> void: _update_labels())
	day_row.add_child(_day)
	_add_row(grid, "MOD_DAY", day_row)
	# Qué día de la semana es y qué temporada o fiesta trae (en la región del lugar elegido).
	grid.add_child(Control.new())
	_day_label = Label.new()
	_day_label.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_day_label.custom_minimum_size.x = 440
	_day_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_day_label.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	_day_label.modulate = UIStyle.COLOR_HIGHLIGHT
	grid.add_child(_day_label)
	_weather = OptionButton.new()
	_weather.name = "Weather"
	for k: String in GameState.WEATHER_KEYS:
		_weather.add_item(k)
	_add_row(grid, "MOD_WEATHER", _weather)
	var rep_row := HBoxContainer.new()
	rep_row.custom_minimum_size.x = 440
	_reputation = HSlider.new()
	_reputation.name = "Reputation"
	_reputation.min_value = 0.0
	_reputation.max_value = 5.0
	_reputation.step = 0.5
	_reputation.size_flags_horizontal = SIZE_EXPAND_FILL
	_reputation.size_flags_vertical = SIZE_SHRINK_CENTER
	_reputation.scrollable = false
	_reputation_label = Label.new()
	_reputation_label.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_reputation_label.custom_minimum_size.x = 70
	_reputation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_reputation.value_changed.connect(func(v: float) -> void: _reputation_label.text = "%.1f" % v)
	rep_row.add_child(_reputation)
	rep_row.add_child(_reputation_label)
	_add_row(grid, "MOD_REPUTATION", rep_row)
	_money = CheckButton.new()
	_money.name = "InfiniteMoney"
	_add_row(grid, "MOD_INFINITE_MONEY", _money)
	_unlock = CheckButton.new()
	_unlock.name = "UnlockAll"
	_add_row(grid, "MOD_UNLOCK_ALL", _unlock)

	_go = UIStyle.make_button("MOD_GO" if in_game else "MOD_START")
	_go.name = "Go"
	_go.size_flags_horizontal = SIZE_SHRINK_CENTER
	_go.pressed.connect(_on_go)
	column.add_child(_go)

	if in_game:
		_now_box = VBoxContainer.new()
		_now_box.add_theme_constant_override("separation", 8)
		column.add_child(_now_box)
		_now_box.add_child(UIStyle.make_title("MOD_NOW", UIStyle.SIZE_SECTION))
		var now_row := HBoxContainer.new()
		now_row.alignment = BoxContainer.ALIGNMENT_CENTER
		now_row.add_theme_constant_override("separation", 12)
		_now_box.add_child(now_row)
		var hour := UIStyle.make_button("MOD_HOUR")
		hour.name = "Hour"
		hour.pressed.connect(func() -> void:
			Moderator.advance_hours(1.0)
			resume_requested.emit())
		now_row.add_child(hour)
		var end := UIStyle.make_button("MOD_END_DAY")
		end.name = "EndDay"
		end.pressed.connect(func() -> void:
			Moderator.end_day_now()
			resume_requested.emit())
		now_row.add_child(end)
		_events = HFlowContainer.new()
		_events.name = "Events"
		_events.alignment = FlowContainer.ALIGNMENT_CENTER
		_events.add_theme_constant_override("h_separation", 10)
		_events.add_theme_constant_override("v_separation", 8)
		_now_box.add_child(_events)

	var back := UIStyle.make_button("MENU_BACK")
	back.name = "Back"
	back.size_flags_horizontal = SIZE_SHRINK_CENTER
	back.pressed.connect(func() -> void: closed.emit())
	column.add_child(back)
	visibility_changed.connect(_on_visibility_changed)
	refresh()


func _add_row(grid: GridContainer, label_key: String, control: Control) -> void:
	var label := Label.new()
	label.text = label_key
	label.custom_minimum_size.x = 300
	grid.add_child(label)
	grid.add_child(control)
	# Izquierda y derecha no sacan el foco de la lista (los deslizadores las usan para su valor).
	if not (control is Container):
		control.focus_neighbor_left = NodePath(".")
		control.focus_neighbor_right = NodePath(".")


## Pone cada opción como está ahora: en la pausa, lo de hoy; en el menú principal, lo de siempre (el barrio, el
## día 1, soleado, reputación 5, dinero infinito y todo abierto).
func refresh() -> void:
	if in_game and GameState.moderator:
		_place.selected = Moderator.current_place()
		_day.value = GameState.day
		_weather.selected = int(GameState.weather)
		_reputation.value = GameState.reputation
		_money.button_pressed = GameState.moderator_infinite_money
		_unlock.button_pressed = false
	else:
		_place.selected = 0
		_day.value = 1
		_weather.selected = 0
		_reputation.value = 5.0
		_money.button_pressed = true
		_unlock.button_pressed = true
	_reputation_label.text = "%.1f" % _reputation.value
	_update_labels()
	_rebuild_events()


## El día elegido: el día de la semana y la temporada o fiesta de ese día en la región del lugar elegido.
func _update_labels() -> void:
	var d := int(_day.value)
	var text := tr("MOD_DAY_VALUE") % [d, GameState.get_weekday_name(d)]
	var season := GameState.active_season(d, Moderator.place_region(_place.selected))
	if season:
		text += " · " + tr(season.name_key)
	_day_label.text = text


func _rebuild_events() -> void:
	if _events == null:
		return
	for child in _events.get_children():
		_events.remove_child(child)
		child.queue_free()
	var here := Moderator.events_here() if GameState.day_running else ([] as Array[String])
	if here.is_empty():
		var none := Label.new()
		none.text = "MOD_NO_EVENTS"
		none.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		_events.add_child(none)
		return
	for ev in here:
		var b := Button.new()
		b.name = "Event_" + ev
		b.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		b.text = tr("MOD_EVENT") % tr(Moderator.EVENT_KEYS[ev])
		b.custom_minimum_size = Vector2(0, 48)
		b.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		b.pressed.connect(func() -> void:
			Moderator.trigger_event(ev)
			resume_requested.emit())
		_events.add_child(b)


func _on_go() -> void:
	Moderator.apply(_place.selected, int(_day.value), _weather.selected, _reputation.value, _money.button_pressed,
		_unlock.button_pressed)
	go_requested.emit()


func _on_visibility_changed() -> void:
	if visible:
		refresh()
		UIStyle.appear(self)
		UIStyle.focus_later(_place)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		closed.emit()
		get_viewport().set_input_as_handled()
