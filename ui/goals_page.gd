class_name GoalsPage
extends Control
## Página "Misiones y logros" (desde la pausa). Las misiones son de la partida y dan
## dinero; los logros son de la computadora (se conectarán con Steam en la Fase 9).

signal closed

var _body: VBoxContainer
var _scroll: ScrollContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UIStyle.get_theme()
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	var column := UIStyle.make_centered_panel(self, 1100.0)
	column.add_child(UIStyle.make_title("GOALS_TITLE", UIStyle.SIZE_SUBTITLE))
	_scroll = ScrollContainer.new()
	_scroll.custom_minimum_size = Vector2(1040, 640)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 6)
	_scroll.add_child(_body)
	var back := UIStyle.make_button("MENU_BACK")
	back.size_flags_horizontal = SIZE_SHRINK_CENTER
	back.pressed.connect(func() -> void: closed.emit())
	column.add_child(back)
	visibility_changed.connect(func() -> void:
		if visible:
			refresh()
			UIStyle.focus_later(back))


func _process(delta: float) -> void:
	if visible:
		UIStyle.scroll_with_gamepad(_scroll, delta, true)


func refresh() -> void:
	for child in _body.get_children():
		child.queue_free()
	# Fase 13: primero las misiones del acto de ahora; en la finca, después las de Colombia (las que quedaron sin
	# hacer ya no se cumplen: son de allá).
	# Fase 21 (P-73): primero los últimos avisos, para releer una explicación que pasó mientras se atendía.
	if not GameState.recent_notices.is_empty():
		_section(tr("GOALS_NOTICES") % GameState.recent_notices.size())
		for n: Array in GameState.recent_notices:
			_row(tr("GOALS_NOTICE_WHEN") % [int(n[0]), int(float(n[1]) / 60.0), int(fmod(float(n[1]), 60.0))],
				Settings.key_text(str(n[2])), Color(0.85, 0.9, 1.0))
	var acts: Array[int] = [GameState.act]
	if GameState.act >= 2:
		acts.append(1)
	for act in acts:
		var list := GameState.missions.filter(func(m: GoalData) -> bool: return m.act == act)
		var done_count := list.filter(func(m: GoalData) -> bool: return GameState.missions_done.has(m.id)).size()
		_section(tr("GOALS_MISSIONS_COLOMBIA" if act == 1 and GameState.act >= 2 else "GOALS_MISSIONS") % [done_count, list.size()])
		for m: GoalData in list:
			var done := GameState.missions_done.has(m.id)
			var status := "✓" if done else ("" if act != GameState.act else GameState.goal_progress_text(m))
			_row("%s   %s" % [tr(m.title_key), status], Settings.key_text(tr(m.description_key)) + "   " + tr("GOALS_REWARD") % GameState.format_money(GameState.mission_reward(m)),
				UIStyle.good(Color(0.6, 1.0, 0.6)) if done else (Color.WHITE if act == GameState.act else Color(0.7, 0.7, 0.7)))
	_section(tr("GOALS_ACHIEVEMENTS") % [GameState.achievements_unlocked.size(), GameState.achievements.size()])
	for a in GameState.achievements:
		var unlocked := GameState.achievements_unlocked.has(a.id)
		_row(("✓ " if unlocked else "") + tr(a.title_key), Settings.key_text(tr(a.description_key)),
			Color(1.0, 0.85, 0.4) if unlocked else Color(0.7, 0.7, 0.7))


func _section(text: String) -> void:
	var title := Label.new()
	title.text = text
	title.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	title.modulate = UIStyle.COLOR_HIGHLIGHT
	title.add_theme_font_size_override("font_size", UIStyle.SIZE_SECTION)
	_body.add_child(title)


func _row(title_text: String, detail: String, color: Color) -> void:
	var title := Label.new()
	title.text = title_text
	title.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	title.modulate = color
	title.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
	_body.add_child(title)
	var text := Label.new()
	text.text = detail
	text.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 1000
	text.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	text.modulate = Color(0.85, 0.85, 0.85)
	_body.add_child(text)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		closed.emit()
		get_viewport().set_input_as_handled()
