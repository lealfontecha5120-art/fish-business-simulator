class_name PlantStageMenu
extends GameMenu
## Comprar una etapa de la empresa (Fase 14): la nave, la planta con muelle o el complejo industrial. Dice qué trae y
## su precio. Las etapas van en orden.

var stage := 2
var _title: Label
var _text: Label
var _buy: Button
var _message: Label


func _init() -> void:
	panel_width = 820.0


func open_for(st: int) -> void:
	stage = st
	_message.text = ""
	open()


func _build(column: VBoxContainer) -> void:
	_title = UIStyle.make_title("", UIStyle.SIZE_SUBTITLE)
	_title.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	column.add_child(_title)
	_text = make_label("", 0, false)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = 700
	column.add_child(_text)
	_message = make_label("", 0, false)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(_message)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	column.add_child(row)
	_buy = UIStyle.make_button("")
	_buy.name = "Buy"
	_buy.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_buy.pressed.connect(_on_buy)
	row.add_child(_buy)
	var back := UIStyle.make_button("MENU_BACK")
	back.name = "Back"
	back.pressed.connect(close)
	row.add_child(back)
	_first_focus = back


func refresh() -> void:
	var p := GameState.plant
	if p == null:
		return
	var stage_name := FincaBuilder.stage_name(stage)
	_title.text = tr("STAGE_TITLE") % FincaBuilder.stage_name(stage, true)
	_text.text = tr("STAGE_TEXT_%d" % stage)
	var price := p.stage_price(stage)
	_buy.text = tr("STAGE_BUY") % GameState.format_money(price)
	_buy.disabled = p.next_stage() != stage or not GameState.can_afford(price)
	if p.stage >= stage:
		_message.text = tr("STAGE_BOUGHT") % FincaBuilder.stage_name(stage, true)
	elif p.next_stage() != stage and p.stage + 1 == stage and p.next_door() >= 0:
		# Revisión ronda 1 de la Fase 15: es la etapa que sigue, pero faltan líneas de la de ahora (no "compre la misma").
		_message.text = tr("PLANT_PROMPT_STAGE_LINES") % [stage_name, p.next_door() + 1]
	elif p.next_stage() != stage:
		_message.text = tr("PLANT_PROMPT_STAGE_LATER") % [stage_name, FincaBuilder.stage_name(p.stage + 1, true)]
	elif not GameState.can_afford(price):
		_message.text = tr("BOARD_MISSING") % [_buy.text, GameState.format_money(price - GameState.money)]
	_first_focus = _buy if not _buy.disabled else (find_child("Back", true, false) as Control)


func _on_buy() -> void:
	if GameState.buy_plant_stage():
		Audio.play("fanfare", -3.0)
		var site := get_tree().get_first_node_in_group("menu_host")
		if site and site.get("hud"):
			site.hud.show_toast(tr("STAGE_BOUGHT") % FincaBuilder.stage_name(stage, true), 4.0, true)
		close()
	else:
		refresh()
