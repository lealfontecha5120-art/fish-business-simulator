class_name PerformanceReportPanel
extends Control
## Resultado de la Prueba de rendimiento (Fase 12, G1): el informe, dónde quedó guardado y los botones
## "Copiar resultado" (para pegarlo en el chat) y "Volver al menú".

signal back_pressed

var report_text := ""
var report_path := ""
var copy_button: Button
var back_button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UIStyle.get_theme()
	mouse_filter = MOUSE_FILTER_STOP
	process_mode = PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	var column := UIStyle.make_centered_panel(self, 1180.0)
	column.add_child(UIStyle.make_title("PERF_RESULT_TITLE", UIStyle.SIZE_SUBTITLE))
	var text := Label.new()
	text.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	text.text = report_text
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 1100.0
	text.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	column.add_child(text)
	var saved := Label.new()
	saved.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	saved.text = tr("PERF_SAVED_AT") % ProjectSettings.globalize_path(report_path) if report_path != "" \
		else tr("PERF_NOT_SAVED")
	saved.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	saved.custom_minimum_size.x = 1100.0
	saved.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	saved.modulate = UIStyle.COLOR_HIGHLIGHT
	column.add_child(saved)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	column.add_child(buttons)
	copy_button = UIStyle.make_button("PERF_COPY")
	copy_button.pressed.connect(copy_report)
	buttons.add_child(copy_button)
	back_button = UIStyle.make_button("PERF_BACK")
	back_button.pressed.connect(func() -> void: back_pressed.emit())
	buttons.add_child(back_button)
	UIStyle.focus_later(copy_button)


## Copia el informe al portapapeles (para pegarlo en el chat del equipo).
func copy_report() -> void:
	DisplayServer.clipboard_set(report_text)
	copy_button.text = "PERF_COPIED"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		back_pressed.emit()
		get_viewport().set_input_as_handled()
