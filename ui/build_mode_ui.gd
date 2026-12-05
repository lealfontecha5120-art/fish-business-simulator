class_name BuildModeUI
extends CanvasLayer
## Interfaz del modo construir: barra superior con ayuda, lista "lista para abrir",
## pestañas de categorías y tarjetas del catálogo con precio.

var build: BuildMode
var category := FurnitureData.Category.COLD
## Categorías que se muestran (pescadería o casa).
var categories: Array[int] = FurnitureData.SHOP_CATEGORIES

var _top: Label
var _message: Label
var _checklist: Label
var _tabs: HBoxContainer
var _cards: HBoxContainer
var _cards_scroll: ScrollContainer
var _info: Label
var _top_panel: PanelContainer
var _side: PanelContainer
var _bottom: PanelContainer


## Ancho del texto de arriba (la barra se ajusta a él; el texto salta de línea).
const TOP_WIDTH := 940.0
## Ancho más angosto del texto de arriba (con el texto grande, para que no llegue a la lista de la derecha).
const TOP_MIN_WIDTH := 420.0
## Ancho de la lista de la derecha y separación entre las tarjetas y con el borde de la pantalla.
const SIDE_WIDTH := 350.0
const GAP := 10.0
## Altura de la lista respecto del centro de la pantalla, cuando cabe ahí (la de siempre).
const SIDE_TOP_FROM_CENTER := -215.0


func _ready() -> void:
	layer = 9
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UIStyle.get_theme()
	add_child(root)

	# G6: las barras no van de lado a lado: arriba una tarjeta centrada del ancho del texto y abajo una del
	# ancho de las pestañas (antes, dos franjas enteras con mucho espacio vacío tapaban el local).
	var top_panel := PanelContainer.new()
	top_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	top_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	top_panel.offset_top = 10
	root.add_child(top_panel)
	_top_panel = top_panel
	var top_box := VBoxContainer.new()
	top_panel.add_child(top_box)
	_top = Label.new()
	_top.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_top.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_top.custom_minimum_size.x = TOP_WIDTH
	top_box.add_child(_top)
	_message = Label.new()
	_message.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	top_box.add_child(_message)

	# La lista de la derecha se acomoda en _layout (revisión de G3 a G8, ronda 2): con el texto al 120 o 140 %
	# la pantalla es más angosta y se montaba sobre la tarjeta de arriba o sobre el catálogo.
	var side := PanelContainer.new()
	side.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	side.offset_left = -SIDE_WIDTH - GAP
	side.offset_right = -GAP
	side.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	root.add_child(side)
	_side = side
	_checklist = Label.new()
	_checklist.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_checklist.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_checklist.custom_minimum_size = Vector2(320, 0)
	_checklist.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	side.add_child(_checklist)

	var bottom := PanelContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bottom.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bottom.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom.offset_bottom = -10
	root.add_child(bottom)
	_bottom = bottom
	var bottom_box := VBoxContainer.new()
	bottom.add_child(bottom_box)
	_tabs = HBoxContainer.new()
	bottom_box.add_child(_tabs)
	if build and build.local and build.local.kind == "home":
		categories = FurnitureData.HOME_CATEGORIES
	category = categories[0] as FurnitureData.Category
	for c in categories:
		var tab := Button.new()
		# Sin foco: con el mando la cruceta y A son del modo construir, no de los botones.
		tab.focus_mode = Control.FOCUS_NONE
		tab.text = FurnitureData.CATEGORY_KEYS[c]
		tab.custom_minimum_size = Vector2(150, 40)
		tab.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		tab.pressed.connect(_set_category.bind(c))
		_tabs.add_child(tab)
	_cards_scroll = ScrollContainer.new()
	_cards_scroll.custom_minimum_size = Vector2(0, 120)
	_cards_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	bottom_box.add_child(_cards_scroll)
	_cards = HBoxContainer.new()
	_cards.add_theme_constant_override("separation", 10)
	_cards_scroll.add_child(_cards)
	_info = Label.new()
	_info.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	bottom_box.add_child(_info)
	# Cada vez que cambia el tamaño de la pantalla o de una tarjeta, se acomoda la lista otra vez.
	for panel: Control in [root, top_panel, side, bottom]:
		panel.resized.connect(_queue_layout)
	get_viewport().size_changed.connect(_queue_layout)
	_queue_layout()


var _layout_queued := false


func _queue_layout() -> void:
	if not _layout_queued:
		_layout_queued = true
		_layout.call_deferred()


## Acomoda la tarjeta de arriba y la lista de la derecha para que no se monten: la de arriba no llega a la
## columna de la lista (con el texto grande, más angosta y más alta) y la lista va a su altura de siempre si
## cabe, si no entre la tarjeta de arriba y el catálogo.
func _layout() -> void:
	_layout_queued = false
	if _side == null or not is_inside_tree():
		return
	var view := (_side.get_parent() as Control).size
	# El ancho de verdad de la lista (con los bordes de su tarjeta es más que SIDE_WIDTH).
	var side_w := maxf(SIDE_WIDTH, _side.get_combined_minimum_size().x)
	var pad := _top_panel.get_theme_stylebox("panel").get_minimum_size().x
	_top.custom_minimum_size.x = clampf(view.x - 2.0 * (side_w + 2.0 * GAP) - pad, TOP_MIN_WIDTH, TOP_WIDTH)
	var side_left := view.x - side_w - GAP
	var lo := GAP
	var top_rect := _top_panel.get_rect()
	if top_rect.end.x > side_left - GAP + 1.0:
		lo = top_rect.end.y + GAP
	var hi := view.y - GAP
	var bottom_rect := _bottom.get_rect()
	if bottom_rect.end.x > side_left - GAP + 1.0:
		hi = bottom_rect.position.y - GAP
	var h := _side.get_combined_minimum_size().y
	var y := clampf(view.y * 0.5 + SIDE_TOP_FROM_CENTER, lo, maxf(lo, hi - h))
	_side.offset_top = y
	_side.offset_bottom = y + h


func _set_category(c: int) -> void:
	category = c as FurnitureData.Category
	refresh()


func refresh() -> void:
	if build == null:
		return
	_top.text = "%s    %s %s\n%s" % [tr("BUILD_TITLE"), tr("BUILD_MONEY"), GameState.format_money(GameState.money), Settings.key_text(tr(_help_key()), not build.using_pad)]
	_message.text = build.message
	for i in _tabs.get_child_count():
		(_tabs.get_child(i) as Button).modulate = UIStyle.COLOR_HIGHLIGHT if categories[i] == category else Color.WHITE
	for child in _cards.get_children():
		# Se ocultan ya (no se acomodan con las nuevas) y se borran al final del cuadro.
		(child as Control).visible = false
		child.queue_free()
	var selected_card: Button = null
	for f in GameState.furniture:
		if f.category != category:
			continue
		var card := Button.new()
		card.focus_mode = Control.FOCUS_NONE
		card.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		card.custom_minimum_size = Vector2(210, 110)
		card.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		var price := GameState.format_money(f.price) + (tr("BUILD_PER_M2") if f.is_floor() else "")
		card.text = "%s\n%s" % [tr(f.name_key), price]
		if GameState.reputation + 0.0001 < f.required_reputation:
			card.text += "\n" + tr("BUILD_NEEDS_REPUTATION") % f.required_reputation
			card.disabled = true
		if build.selected == f:
			card.modulate = UIStyle.COLOR_HIGHLIGHT
			selected_card = card
		card.pressed.connect(_on_card.bind(f))
		card.mouse_entered.connect(_show_info.bind(f))
		_cards.add_child(card)
	# Con el mando, la lista se desplaza hasta el mueble elegido (después de acomodar las tarjetas).
	if selected_card:
		_cards_scroll.ensure_control_visible.call_deferred(selected_card)
	_update_checklist()


## Muebles de la categoría actual (en el orden de las tarjetas).
func items_in_category() -> Array[FurnitureData]:
	var result: Array[FurnitureData] = []
	for f in GameState.furniture:
		if f.category == category:
			result.append(f)
	return result


## Mando: siguiente o anterior mueble de la categoría (se elige de una vez).
func cycle_item(direction: int) -> void:
	# Los pisos se cobran al elegirlos: con el mando no se recorren (se eligen con el ratón).
	var items := items_in_category().filter(func(f: FurnitureData) -> bool:
		return not f.is_floor() and GameState.reputation + 0.0001 >= f.required_reputation)
	if items.is_empty():
		return
	var index := items.find(build.selected) if build.selected else -1
	index = wrapi(index + direction, 0, items.size()) if index != -1 else (0 if direction > 0 else items.size() - 1)
	_on_card(items[index])


## Mando: siguiente o anterior categoría.
func cycle_category(direction: int) -> void:
	var index := categories.find(category)
	_set_category(categories[wrapi(index + direction, 0, categories.size())])
	build.cancel()


func _on_card(f: FurnitureData) -> void:
	build.select_item(f)
	_show_info(f)
	refresh()


func _show_info(f: FurnitureData) -> void:
	var parts: PackedStringArray = [tr(f.name_key)]
	if not f.is_floor():
		parts.append(tr("BUILD_SIZE") % [f.cells.x * 0.5, f.cells.y * 0.5])
	for fn in f.functions:
		parts.append(tr(FurnitureData.FUNCTION_KEYS.get(fn, fn)))
	if f.decor_points > 0:
		parts.append(tr("BUILD_DECOR") % f.decor_points)
	if f.rest > 0:
		parts.append(tr("BUILD_REST"))
	if f.comfort > 0:
		parts.append(tr("BUILD_COMFORT") % f.comfort)
	_info.text = " · ".join(parts)


func _update_checklist() -> void:
	if build.local.kind == "home":
		var comfort := GameState.home_comfort(build.local.id)
		var mood := clampf(GameState.balance.mood_base + comfort * GameState.balance.mood_per_comfort, 0.0, 100.0)
		_checklist.text = "\n".join([tr("BUILD_HOME_TITLE"),
			"%s %s" % ["✓" if GameState.home_has_bed(build.local.id) else "✗", tr("BUILD_HOME_BED")],
			tr("BUILD_HOME_COMFORT") % comfort, tr("BUILD_HOME_MOOD") % int(mood)])
		return
	var r := GameState.shop_readiness(build.local.id)
	var lines: PackedStringArray = [tr("BUILD_CHECKLIST")]
	for fn in ["cold", "display", "prep", "register", "sink"]:
		var line := "%s %s" % ["✓" if int(r[fn]) >= 1 else "✗", tr(FurnitureData.FUNCTION_KEYS[fn])]
		# Fase 24 (aspecto 4b): lo que falta, con el mueble más barato que lo cumple.
		var cheapest := GameState.cheapest_furniture_for(fn) if int(r[fn]) < 1 else null
		if cheapest:
			line = tr("BUILD_CHEAPEST") % [line, GameState.format_money(cheapest.price)]
		lines.append(line)
	lines.append(tr("BUILD_ATTRACTIVENESS") % int(r.decor))
	lines.append("")
	if r.ready:
		lines.append(tr("BUILD_READY"))
	else:
		lines.append(tr("BUILD_MISSING_COST") % GameState.format_money(GameState.shop_missing_cost(build.local.id)))
	_checklist.text = "\n".join(lines)


func _process(_delta: float) -> void:
	if visible and build:
		_top.text = "%s    %s %s\n%s" % [tr("BUILD_TITLE"), tr("BUILD_MONEY"), GameState.format_money(GameState.money), Settings.key_text(tr(_help_key()), not build.using_pad)]
		_message.text = build.message


## La ayuda de arriba según el control que se está usando: mando, teclado sin ratón (Paso 7) o ratón.
func _help_key() -> String:
	if build.using_pad:
		return "BUILD_HELP_PAD"
	return "BUILD_HELP_KEYS" if build.using_keys else "BUILD_HELP"
