class_name EndingMenu
extends GameMenu
## El final del segundo acto (Fase 15): "La mayor empresa de pescado de Noruega". Sale una sola vez, en el resumen de
## la noche en que se llega a la meta: cuenta el camino (desde la carretilla en Bucaramanga), dice que se puede seguir
## jugando (modo infinito) o vender la empresa a los socios, y da las gracias.

## Se pide guardar la partida al cerrarla (para que no vuelva a salir).
var save_now: Callable
var _text: Label
## Fase 21 (P-34): los números de toda la partida, en una tabla (antes iban dentro de un párrafo).
var _stats: GridContainer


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
	_stats = GridContainer.new()
	_stats.name = "Stats"
	_stats.columns = 2
	_stats.add_theme_constant_override("h_separation", 40)
	_stats.add_theme_constant_override("v_separation", 4)
	_stats.size_flags_horizontal = SIZE_SHRINK_CENTER
	column.add_child(_stats)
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
	_text.text = tr("ENDING_STORY")
	for child in _stats.get_children():
		_stats.remove_child(child)
		child.queue_free()
	for row in stats_rows():
		var name_label := make_label(str(row[0]), 0, false)
		name_label.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		var value := make_label(str(row[1]), 0, false)
		value.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		value.modulate = UIStyle.COLOR_HIGHLIGHT
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_stats.add_child(name_label)
		_stats.add_child(value)


## Las filas de la tabla del final: [qué, cuánto].
static func stats_rows() -> Array:
	var count := func(key: String) -> String:
		return GameState.group_thousands(int(GameState.lifetime_value(key)), "." if TranslationServer.get_locale().begins_with("es") else ",")
	return [
		[TranslationServer.translate("ENDING_STAT_DAYS"), str(GameState.day)],
		[TranslationServer.translate("ENDING_STAT_FISH"), count.call("fish_sold")],
		[TranslationServer.translate("ENDING_STAT_SERVED"), count.call("served")],
		[TranslationServer.translate("ENDING_STAT_BOXES"), count.call("boxes_sold")],
		[TranslationServer.translate("ENDING_STAT_EARNED"), GameState.format_money(float(GameState.lifetime.get("company_earned", 0.0)))],
		[TranslationServer.translate("ENDING_STAT_ACHIEVEMENTS"), "%d / %d" % [GameState.achievements_unlocked.size(), GameState.achievements.size()]],
	]


func close() -> void:
	var was_open := visible
	super.close()
	if was_open and bool(GameState.company.get("final_pending", false)):
		GameState.company["final_pending"] = false
		if save_now.is_valid():
			save_now.call()
