class_name ToolShopMenu
extends GameMenu
## Ferretería: comprar el siguiente nivel de cada herramienta o mejora.
## Muestra lo que tiene, lo que sigue, qué hace, cuánto cuesta y qué necesita.

var _grid: GridContainer
var _info: Label
var _message: Label


func _init() -> void:
	panel_width = 1450.0


func _build(column: VBoxContainer) -> void:
	column.add_child(UIStyle.make_title("SHOP_TITLE", UIStyle.SIZE_SUBTITLE))
	var subtitle := UIStyle.make_title("SHOP_SUBTITLE", UIStyle.SIZE_DETAIL)
	subtitle.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(subtitle)
	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 22)
	_grid.add_theme_constant_override("v_separation", 12)
	column.add_child(_grid)
	_info = make_label("", 0, false)
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_info)
	_message = make_label("", 0, false)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(_message)
	var close_button := UIStyle.make_button("MENU_CLOSE")
	close_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	close_button.pressed.connect(close)
	column.add_child(close_button)


func open() -> void:
	_message.text = ""
	super.open()


func refresh() -> void:
	for child in _grid.get_children():
		child.queue_free()
	for header in ["SHOP_CATEGORY", "SHOP_CURRENT", "SHOP_NEXT", "SHOP_PRICE", ""]:
		var h := make_label(header)
		h.modulate = UIStyle.COLOR_HIGHLIGHT
		_grid.add_child(h)
	_first_focus = null
	for c in ToolData.Category.values():
		var current := GameState.get_tool(c)
		var next := GameState.get_next_tool(c)
		_grid.add_child(make_label(ToolData.CATEGORY_KEYS[c], 170))
		# Espacios fijos dentro del paréntesis: "(nivel 1)" no se parte en dos líneas.
		var current_label := make_label("%s (%s\u00a0%d)" % [tr(current.name_key), tr("SHOP_LEVEL"), current.level], 290, false)
		current_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_grid.add_child(current_label)
		var next_label := make_label("", 520, false)
		next_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		next_label.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		var price_label := make_label("", 110, false)
		var button := make_small_button("SHOP_BUY")
		button.custom_minimum_size.x = 160
		if next == null:
			next_label.text = tr("TOOL_MAX_LEVEL")
			button.disabled = true
		else:
			var lines: PackedStringArray = [tr(next.name_key)]
			lines.append("  " + ", ".join(next.describe(self)))
			var problem := GameState.tool_purchase_problem(c)
			match problem:
				"TOOL_NEEDS_REPUTATION":
					lines.append("  " + tr("TOOL_NEEDS_REPUTATION") % next.required_reputation)
				"TOOL_NEEDS_ZONE":
					lines.append("  " + tr("TOOL_NEEDS_ZONE") % tr(GameState.get_zone(next.requires_zone).name_key))
			next_label.text = "\n".join(lines)
			price_label.text = GameState.format_money(next.price)
			button.disabled = problem != "" and problem != "NOT_ENOUGH_MONEY"
			button.pressed.connect(_buy.bind(c))
			if _first_focus == null and not button.disabled:
				_first_focus = button
		_grid.add_child(next_label)
		_grid.add_child(price_label)
		_grid.add_child(button)
	_info.text = tr("SHOP_INFO") % [GameState.format_money(GameState.money), GameState.reputation]


func _buy(category: int) -> void:
	var next := GameState.get_next_tool(category)
	var problem := GameState.tool_purchase_problem(category)
	if problem == "" and GameState.buy_tool(category):
		_message.text = tr("SHOP_BOUGHT") % tr(next.name_key)
	else:
		_message.text = tr(problem)
	refresh()
