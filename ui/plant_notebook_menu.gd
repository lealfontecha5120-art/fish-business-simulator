class_name PlantNotebookMenu
extends GameMenu
## La libreta de la planta (Fase 14): cada especie con sus tres grados (normal, de primera y ejemplar trofeo) y cada
## máquina. Cada casilla nueva da un premio (GameState._on_notebook_entry). Se abre desde la oficina.

var _title: Label
var _grid: GridContainer
var _scroll: ScrollContainer


func _init() -> void:
	panel_width = 980.0


func _build(column: VBoxContainer) -> void:
	_title = UIStyle.make_title("", UIStyle.SIZE_SUBTITLE)
	_title.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	column.add_child(_title)
	var help := make_label("NOTEBOOK_HELP")
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	help.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(help)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.custom_minimum_size.y = 360
	column.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 18)
	_grid.add_theme_constant_override("v_separation", 6)
	_scroll.add_child(_grid)
	var close_button := UIStyle.make_button("MENU_CLOSE")
	close_button.name = "Close"
	close_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	close_button.pressed.connect(close)
	column.add_child(close_button)
	_first_focus = close_button


func refresh() -> void:
	var p := GameState.plant
	if p == null:
		return
	_title.text = tr("NOTEBOOK_TITLE") % [p.notebook.size(), p.notebook_total()]
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for header in ["", "GRADE_NORMAL", "GRADE_PRIME", "GRADE_TROPHY", "NOTEBOOK_MACHINE_COL"]:
		# Los encabezados con mayúscula (los grados van en minúscula en medio de una frase).
		var text := tr(header) if header != "" else ""
		var h := make_label(text.substr(0, 1).to_upper() + text.substr(1), 0, false)
		h.modulate = UIStyle.COLOR_HIGHLIGHT
		h.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		_grid.add_child(h)
	for line in p.lines:
		var d: LineData = line.data
		var species_id: String = d.species.id if d.species else d.id
		_grid.add_child(make_label(tr(d.species.name_key) if d.species else d.id, 220, false))
		for grade in 3:
			_grid.add_child(_cell(p.notebook.has("%s:%d" % [species_id, grade])))
		var machine := _cell(p.notebook.has("machine:" + d.id))
		machine.text = ("✓ " + tr(d.machine_key)) if p.notebook.has("machine:" + d.id) else tr("NOTEBOOK_UNKNOWN")
		_grid.add_child(machine)


func _cell(found: bool) -> Label:
	var l := make_label("✓" if found else tr("NOTEBOOK_UNKNOWN"), 120, false)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.modulate = UIStyle.good(Color(0.6, 1.0, 0.6)) if found else Color(0.6, 0.6, 0.6)
	return l
