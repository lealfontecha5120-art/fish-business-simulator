class_name RenovationBoardMenu
extends GameMenu
## Tablero de tareas del local: avance, tareas, costos, recompensas, fotos de antes y
## después, terminar el día y, al completar, quedarse el local o venderlo.

var _title: Label
var _progress: ProgressBar
var _grid: GridContainer
var _info: Label
var _before: TextureRect
var _after: TextureRect
var _message: Label
var _keep: Button
var _staff: Button
var _sell: Button
## Jurado de la Fase 23 (D-417): vender el local pide una segunda pulsada entre 0,5 y 6 s después de la primera
## (como "Cerrar el día ahora"): no se deshace y vender la pescadería cierra el camino a Noruega hasta tener otra.
const SELL_CONFIRM_MIN_MSEC := 500
const SELL_CONFIRM_MAX_MSEC := 6000
var _sell_asked_at := -100000


## Ancho del tablero: al menos 1.400, y lo justo para tener todos sus botones en una fila (terminado
## tiene cuatro o cinco); si no cabe, como en la Steam Deck al 120 %, pasan a dos filas.
const WIDTH := 1400.0
var _row: HFlowContainer


func _init() -> void:
	panel_width = WIDTH


func _site() -> RenovationSite:
	return get_tree().get_first_node_in_group(RenovationSite.GROUP) as RenovationSite


func _build(column: VBoxContainer) -> void:
	_title = make_label("", 0, false)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", UIStyle.SIZE_SUBTITLE)
	_title.add_theme_font_override("font", UIStyle.font_title(700))  # títulos en Baloo 2
	column.add_child(_title)
	_progress = ProgressBar.new()
	_progress.custom_minimum_size = Vector2(0, 28)
	column.add_child(_progress)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 30)
	column.add_child(columns)
	_grid = GridContainer.new()
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", 22)
	_grid.add_theme_constant_override("v_separation", 6)
	columns.add_child(_grid)
	var photos := VBoxContainer.new()
	photos.add_theme_constant_override("separation", 6)
	columns.add_child(photos)
	photos.add_child(make_label("RENO_PHOTO_BEFORE"))
	_before = _make_photo()
	photos.add_child(_before)
	photos.add_child(make_label("RENO_PHOTO_AFTER"))
	_after = _make_photo()
	photos.add_child(_after)

	_info = make_label("", 0, false)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_info)
	_message = make_label("", 0, false)
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(_message)

	var row := HFlowContainer.new()
	_row = row
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 16)
	row.add_theme_constant_override("v_separation", 12)
	column.add_child(row)
	_keep = UIStyle.make_button("RENO_KEEP")
	_keep.pressed.connect(func() -> void: _message.text = Settings.key_text(tr("RENO_KEPT")))
	row.add_child(_keep)
	_sell = UIStyle.make_button("")
	_sell.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_sell.pressed.connect(_on_sell)
	row.add_child(_sell)
	_staff = UIStyle.make_button("BOARD_STAFF")
	_staff.pressed.connect(func() -> void: get_tree().call_group("menu_host", "open_menu", "staff"))
	row.add_child(_staff)
	var end_day := UIStyle.make_button("RENO_END_DAY")
	end_day.pressed.connect(_on_end_day)
	row.add_child(end_day)
	var close_button := UIStyle.make_button("MENU_CLOSE")
	close_button.pressed.connect(close)
	row.add_child(close_button)
	_first_focus = close_button


func _make_photo() -> TextureRect:
	var rect := TextureRect.new()
	rect.custom_minimum_size = Vector2(400, 225)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return rect


func open() -> void:
	_message.text = ""
	super.open()


func refresh() -> void:
	var site := _site()
	if site == null:
		return
	var local := site.local
	var p := GameState.get_property(local.id)
	_title.text = tr(local.name_key)
	var progress := GameState.renovation_progress(local.id)
	_progress.value = progress * 100.0
	for child in _grid.get_children():
		child.queue_free()
	for header in ["RENO_COL_TASK", "RENO_COL_PROGRESS", "RENO_COL_COST", "RENO_COL_REWARD"]:
		var h := make_label(header)
		h.modulate = UIStyle.COLOR_HIGHLIGHT
		_grid.add_child(h)
	for task in LocalData.TASKS:
		var total := int(local.task_counts.get(task, 0))
		if total == 0:
			continue
		var done := mini(GameState.task_done_count(local.id, task), total)
		var name_label := make_label(LocalData.TASK_KEYS[task], 300)
		if done >= total:
			name_label.modulate = UIStyle.good(Color(0.6, 1.0, 0.6))
		_grid.add_child(name_label)
		_grid.add_child(make_label("%d / %d" % [done, total], 110, false))
		var cost := float(local.material_costs.get(task, 0.0))
		_grid.add_child(make_label(tr("RENO_EACH") % GameState.format_money(cost) if cost > 0.0 else "—", 140, false))
		var reward := float(local.task_rewards.get(task, 0.0))
		var paid := (p.rewarded as Array).has(task)
		_grid.add_child(make_label(("✓ " if paid else "") + GameState.format_money(reward), 110, false))
	_info.text = tr("RENO_INFO") % [int(progress * 100), GameState.format_money(GameState.sale_value(local.id)),
		GameState.format_money(GameState.money)]
	_before.texture = RenovationSite.load_photo(str(p.get("photo_before", "")))
	_after.texture = RenovationSite.load_photo(str(p.get("photo_after", "")))
	_keep.visible = p.completed and p.owned and local.total_objects() > 0
	_sell.visible = p.completed and p.owned
	_staff.visible = p.completed and p.owned and local.kind == "shop"
	var buttons := _row.get_children().filter(func(b: Control) -> bool: return b.visible).size()
	panel_width = maxf(WIDTH, buttons * 340.0 + (buttons - 1) * 16.0 + 70.0)
	if visible:
		_fit_width()
	_sell_asked_at = -100000
	_sell.text = tr("RENO_SELL") % GameState.format_money(GameState.sale_value(local.id))
	# Después de acomodar los botones (en el cuadro que viene se sabe en qué fila quedó cada uno).
	if is_inside_tree() and not get_tree().process_frame.is_connected(_link_row_focus):
		get_tree().process_frame.connect(_link_row_focus, CONNECT_ONE_SHOT)


## Con mando, si los botones quedan en dos filas (la Steam Deck al 120 % o más), izquierda y derecha se quedan
## en su fila (antes, en la punta de una fila saltaban a la otra); arriba y abajo cambian de fila.
func _link_row_focus() -> void:
	if not is_instance_valid(_row):
		return
	var shown: Array = _row.get_children().filter(func(b: Control) -> bool: return b.visible)
	for i in shown.size():
		var b := shown[i] as Control
		var left := shown[i - 1] as Control if i > 0 else null
		var right := shown[i + 1] as Control if i < shown.size() - 1 else null
		var same_row := func(other: Control) -> bool:
			return other != null and absf(other.position.y - b.position.y) < 4.0
		b.focus_neighbor_left = b.get_path_to(left if same_row.call(left) else b)
		b.focus_neighbor_right = b.get_path_to(right if same_row.call(right) else b)


func _on_sell() -> void:
	var now := Time.get_ticks_msec()
	var waited := now - _sell_asked_at
	if waited > SELL_CONFIRM_MAX_MSEC:
		_sell_asked_at = now
		_sell.text = tr("RENO_SELL_CONFIRM") % GameState.format_money(GameState.sale_value(_site().local.id))
		return
	if waited < SELL_CONFIRM_MIN_MSEC:
		return
	_sell_asked_at = -100000
	var site := _site()
	var amount := GameState.sell_local(site.local.id)
	if amount > 0.0:
		_message.text = tr("RENO_SOLD") % GameState.format_money(amount)
	refresh()


## Termina el día antes de tiempo (pasa directo al resumen).
func _on_end_day() -> void:
	close()
	var site := _site()
	if site:
		site.end_day_early()
