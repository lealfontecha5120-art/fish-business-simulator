class_name EndingMenu
extends GameMenu
## El final del segundo acto (Fase 15): "La mayor empresa de pescado de Noruega". Sale una sola vez, en el resumen de
## la noche en que se llega a la meta: cuenta el camino (desde la carretilla en Bucaramanga), dice que se puede seguir
## jugando (modo infinito) o vender la empresa a los socios, y da las gracias.

## Se pide guardar la partida al cerrarla (para que no vuelva a salir).
var save_now: Callable
var _text: Label


func _init() -> void:
	panel_width = 900.0
	focus_delay = 0.8


func _build(column: VBoxContainer) -> void:
	var title := UIStyle.make_title("ENDING_TITLE", UIStyle.SIZE_TITLE)
	title.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(title)
	_text = make_label("", 0, false)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = 800
	column.add_child(_text)
	var infinite := make_label("ENDING_INFINITE")
	infinite.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(infinite)
	var thanks := UIStyle.make_title("ENDING_THANKS", UIStyle.SIZE_SUBTITLE)
	column.add_child(thanks)
	var keep := UIStyle.make_button("ENDING_CONTINUE")
	keep.name = "Continue"
	keep.size_flags_horizontal = SIZE_SHRINK_CENTER
	keep.custom_minimum_size.x = 360
	keep.pressed.connect(close)
	column.add_child(keep)
	_first_focus = keep


func refresh() -> void:
	_text.text = tr("ENDING_TEXT") % [GameState.day, "%d" % int(GameState.lifetime.get("boxes_sold", 0)),
		GameState.format_money(float(GameState.lifetime.get("company_earned", 0.0)))]


func close() -> void:
	var was_open := visible
	super.close()
	if was_open and bool(GameState.company.get("final_pending", false)):
		GameState.company["final_pending"] = false
		if save_now.is_valid():
			save_now.call()
