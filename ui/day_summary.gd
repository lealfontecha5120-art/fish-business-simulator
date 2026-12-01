class_name DaySummary
extends GameMenu
## Resumen al final del día: ventas, gastos, ganancia, clientes y reputación.

signal next_day_requested

var _title: Label
var _body: Label


func _init() -> void:
	closable = false
	panel_width = 700.0


func _build(column: VBoxContainer) -> void:
	_title = make_label("", 0, false)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 36)
	column.add_child(_title)
	_body = make_label("", 0, false)
	column.add_child(_body)
	var next := UIStyle.make_button("SUMMARY_NEXT_DAY")
	next.size_flags_horizontal = SIZE_SHRINK_CENTER
	next.pressed.connect(func() -> void:
		close()
		next_day_requested.emit())
	column.add_child(next)
	_first_focus = next


func show_summary(s: Dictionary) -> void:
	_title.text = tr("SUMMARY_TITLE") % s["day"]
	var lines: PackedStringArray = [
		tr("SUMMARY_SALES") % _money(s["revenue"]),
		tr("SUMMARY_TIPS") % _money(s["tips"]),
		tr("SUMMARY_FISH_COST") % _money(s["fish_cost"]),
		tr("SUMMARY_ICE_COST") % _money(s["ice_cost"]),
		tr("SUMMARY_PERMIT") % _money(s["permit"]),
		"",
		tr("SUMMARY_PROFIT") % _money(s["profit"]),
		tr("SUMMARY_MONEY") % _money(s["money"]),
		"",
		tr("SUMMARY_SERVED") % [s["served"], s["kg_sold"]],
		tr("SUMMARY_LOST") % s["lost"],
		tr("SUMMARY_EXPENSIVE") % s["too_expensive"],
		tr("SUMMARY_BAD_FISH") % s["bad_fish"],
		tr("SUMMARY_LEFTOVER") % s.get("leftover", 0),
		tr("SUMMARY_REPUTATION") % [s["reputation_start"], s["reputation"]],
	]
	_body.text = "\n".join(lines)
	open()


func _money(amount: float) -> String:
	return GameState.format_money(amount)
