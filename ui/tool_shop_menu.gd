class_name ToolShopMenu
extends GameMenu
## Ferretería: comprar el siguiente nivel de cada herramienta o mejora.
## Muestra lo que tiene, lo que sigue, qué hace, cuánto cuesta y qué necesita.

var _grid: GridContainer
var _info: Label
var _message: Label


func _init() -> void:
	panel_width = 1560.0


func _build(column: VBoxContainer) -> void:
	column.add_child(UIStyle.make_title("SHOP_TITLE", UIStyle.SIZE_SUBTITLE))
	var subtitle := UIStyle.make_title("SHOP_SUBTITLE", UIStyle.SIZE_DETAIL)
	subtitle.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(subtitle)
	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 22)
	_grid.add_theme_constant_override("v_separation", 8)
	column.add_child(_grid)
	# El dinero y el mensaje de la compra en una sola línea (cada línea cuenta en la Steam Deck).
	var info_row := HBoxContainer.new()
	info_row.alignment = BoxContainer.ALIGNMENT_CENTER
	info_row.add_theme_constant_override("separation", 24)
	column.add_child(info_row)
	_info = make_label("", 0, false)
	info_row.add_child(_info)
	_message = make_label("", 0, false)
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	info_row.add_child(_message)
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
		# Lo más ancha que quepa (hasta 640) para que lo que hace cada mejora ocupe pocas líneas: con el
		# texto al 120 % el menú cabe en la Steam Deck, y con el texto más grande no se sale por los lados.
		var next_label := make_label("", _next_width(), false)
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
			# Lo que falta va en el botón (sin otra línea en la fila) y completo al pasar el ratón.
			match problem:
				"TOOL_NEEDS_REPUTATION":
					button.text = tr("TOOL_NEEDS_REPUTATION_SHORT") % next.required_reputation
					button.tooltip_text = tr("TOOL_NEEDS_REPUTATION") % next.required_reputation
				"TOOL_NEEDS_ZONE":
					button.text = tr("TOOL_NEEDS_ZONE_SHORT")
					button.tooltip_text = tr("TOOL_NEEDS_ZONE") % tr(GameState.get_zone(next.requires_zone).name_key)
			next_label.text = "\n".join(lines)
			price_label.text = GameState.format_money(next.price)
			button.disabled = problem != "" and problem != "NOT_ENOUGH_MONEY"
			if button.tooltip_text != "":
				# Con mando no sale el globo de ayuda: lo que falta se lee junto al dinero.
				var why := button.tooltip_text
				button.focus_entered.connect(func() -> void: _message.text = why)
				button.mouse_entered.connect(func() -> void: _message.text = why)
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


## Ancho de la columna "Siguiente mejora": lo que sobra de la pantalla después de las demás columnas,
## entre 360 y 640.
func _next_width() -> float:
	var others := 170.0 + 290.0 + 110.0 + 160.0 + 4 * 22.0 + 64.0 + 2.0 * SCREEN_MARGIN
	return clampf(get_viewport_rect().size.x - others, 360.0, 640.0)
