class_name StaffMenu
extends GameMenu
## Empleados de la pescadería: contratar y despedir. Se abre desde el tablero del local.
## Los empleados trabajan (y cobran) solo los días que la pescadería abre.
## Fase 12, Paso 7: la orden del ayudante (solo la fila, o la fila y los domicilios), con lo que hace cada una.
## Con el ayudante contratado, sus dos órdenes van en su fila, en vez de su descripción (así el menú cabe en la
## Steam Deck con el texto grande), y lo que hace cada orden sale abajo, en el mensaje.

## Las órdenes del ayudante (Fase 12, Paso 7) y sus textos.
const ORDER_KEYS := {"line": "STAFF_ORDER_LINE", "line_deliveries": "STAFF_ORDER_LINE_DELIVERIES"}
const ORDER_HELP_KEYS := {"line": "STAFF_ORDER_LINE_HELP", "line_deliveries": "STAFF_ORDER_LINE_DELIVERIES_HELP"}

var _grid: GridContainer
var _info: Label
var _message: Label
var _order_buttons := {}


func _init() -> void:
	panel_width = 1150.0


func _build(column: VBoxContainer) -> void:
	column.add_child(UIStyle.make_title("STAFF_TITLE", UIStyle.SIZE_SUBTITLE))
	var help := UIStyle.make_title("STAFF_HELP", UIStyle.SIZE_DETAIL)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(help)
	_grid = GridContainer.new()
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", 20)
	_grid.add_theme_constant_override("v_separation", 12)
	column.add_child(_grid)
	_info = make_label("", 0, false)
	column.add_child(_info)
	_message = make_label("", 0, false)
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_message)
	var close_button := UIStyle.make_button("MENU_CLOSE")
	close_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	close_button.pressed.connect(close)
	column.add_child(close_button)
	_first_focus = close_button


func open() -> void:
	_message.text = ""
	super.open()
	if GameState.has_employee_role(EmployeeData.Role.ASSISTANT):
		_message.text = tr(ORDER_HELP_KEYS[GameState.assistant_order])


func refresh() -> void:
	for child in _grid.get_children():
		child.queue_free()
	_order_buttons.clear()
	for header in ["STAFF_COL_NAME", "STAFF_COL_WAGE", "STAFF_COL_HIRE", ""]:
		var h := make_label(header)
		h.modulate = UIStyle.COLOR_HIGHLIGHT
		_grid.add_child(h)
	for e in GameState.employee_types:
		_grid.add_child(_employee_cell(e))
		_grid.add_child(make_label(tr("STAFF_PER_DAY") % GameState.format_money(e.wage_per_day), 140, false))
		_grid.add_child(make_label(GameState.format_money(e.hire_cost), 110, false))
		var button := make_small_button("")
		button.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		button.custom_minimum_size.x = 230
		if GameState.is_hired(e.id):
			button.text = tr("STAFF_FIRE")
			button.pressed.connect(_on_fire.bind(e.id))
		else:
			button.text = tr("STAFF_HIRE")
			var problem := GameState.hire_problem(e.id)
			if problem == "EMPLOYEE_NEEDS_REPUTATION":
				button.text = tr(problem) % e.required_reputation
				button.disabled = true
			elif problem != "":
				button.text = tr(problem)
				button.disabled = true
			button.pressed.connect(_on_hire.bind(e.id))
		_grid.add_child(button)
	_info.text = tr("STAFF_INFO") % [GameState.format_money(GameState.money), GameState.format_money(GameState.total_wages())]


## El nombre y lo que hace cada empleado; el ayudante contratado, en vez de su descripción, muestra sus dos
## órdenes ("Orden: [Solo la fila] [La fila y los domicilios]").
func _employee_cell(e: EmployeeData) -> Control:
	if e.role != EmployeeData.Role.ASSISTANT or not GameState.is_hired(e.id):
		var info := make_label("", 520, false)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.text = "%s\n%s" % [tr(e.name_key), tr(e.description_key)]
		if GameState.absent_today.has(e.id):
			info.text += "\n" + tr("STAFF_ABSENT_TODAY")
		return info
	var cell := VBoxContainer.new()
	cell.custom_minimum_size.x = 520
	cell.add_child(make_label(tr(e.name_key), 0, false))
	if GameState.absent_today.has(e.id):
		var absent := make_label(tr("STAFF_ABSENT_TODAY"), 0, false)
		absent.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		absent.modulate = UIStyle.COLOR_HIGHLIGHT
		cell.add_child(absent)
	var title := make_label("STAFF_ORDERS_ASSISTANT", 0, true)
	title.modulate = UIStyle.COLOR_HIGHLIGHT
	cell.add_child(title)
	var group := ButtonGroup.new()
	for order: String in GameState.ASSISTANT_ORDERS:
		var b := make_small_button(ORDER_KEYS[order])
		b.toggle_mode = true
		b.button_group = group
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.set_pressed_no_signal(order == GameState.assistant_order)
		b.pressed.connect(_on_order.bind(order))
		# Con el mando o el teclado, enfocar una orden dice lo que hace (como al pasar el ratón).
		b.focus_entered.connect(_show_order_help.bind(order))
		b.mouse_entered.connect(_show_order_help.bind(order))
		cell.add_child(b)
		_order_buttons[order] = b
	return cell


func _show_order_help(order: String) -> void:
	_message.text = tr(ORDER_HELP_KEYS[order])


func _on_order(order: String) -> void:
	GameState.assistant_order = order
	for o: String in _order_buttons:
		(_order_buttons[o] as Button).set_pressed_no_signal(o == order)
	_message.text = "%s %s" % [tr("STAFF_ORDER_SET") % tr(ORDER_KEYS[order]), tr(ORDER_HELP_KEYS[order])]


func _on_hire(id: String) -> void:
	if GameState.hire_employee(id):
		_message.text = tr("STAFF_HIRED") % tr(GameState.get_employee(id).name_key)
		_notify_site()
	refresh()


func _on_fire(id: String) -> void:
	GameState.fire_employee(id)
	_message.text = tr("STAFF_FIRED") % tr(GameState.get_employee(id).name_key)
	_notify_site()
	refresh()


func _notify_site() -> void:
	get_tree().call_group("menu_host", "refresh_staff")
