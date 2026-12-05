extends Node
## Pruebas de la Fase 26: el paquete para la prueba con personas (aspecto 11).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _run()


func _run() -> void:
	print("== Pruebas de la Fase 26 ==")
	_test_log_lines_match_summary()
	_test_summary_tool()


## Lo que busca `tools/prueba_personas/resumir_sesiones.py` sigue siendo lo que escribe el registro de la sesión.
func _test_log_lines_match_summary() -> void:
	print("-- Fase 26: el registro y el resumen hablan igual")
	var log_code := FileAccess.get_file_as_string("res://autoload/session_log.gd")
	for start in ["Termina el día %d: duró %d min %02d s", "Atascado: %d min jugando con el mismo objetivo: «%s»",
			"Sale la flecha dorada sobre", "F8: reporte de error guardado", "\"Logro\" if is_achievement else \"Misión cumplida\"",
			"closing(\"Cierra la ventana del juego\")", "closing(\"Sale del juego\")"]:
		check(log_code.contains(start), "el registro escribe «%s»" % start)


## La herramienta corre con los registros de ejemplo (`tests/datos/sesiones_ejemplo/`) y cuenta bien.
func _test_summary_tool() -> void:
	print("-- Fase 26: la herramienta que resume las sesiones")
	var script := ProjectSettings.globalize_path("res://tools/prueba_personas/resumir_sesiones.py")
	var folder := ProjectSettings.globalize_path("res://tests/datos/sesiones_ejemplo")
	var dest := ProjectSettings.globalize_path("user://resumen_prueba.md")
	var output: Array = []
	var code := OS.execute("python3", [script, folder, dest], output, true)
	if code == -1:
		check(true, "(sin python3 en esta máquina: la herramienta no se probó aquí)")
		return
	var text := FileAccess.get_file_as_string("user://resumen_prueba.md")
	check(code == 0 and text.contains("| ana | 1 | 31,1 | 3,2 | 2 | 1 | 1 | 1 | 0 | 0 |"),
		"ana: 31 min, primera venta a los 3,2, dos días, un atasco, una flecha")
	check(text.contains("| luis | 1 | 12,0 | 7,5 | 0 | 1 | 0 | 1 | 1 | 1 |"), "luis: un F8 y se cerró solo (sin línea de cierre)")
	check(text.contains("| Prepare el pedido del cliente | 2 (ana, luis) |"), "el atasco que se repite sale arriba, con los dos")
	DirAccess.remove_absolute(dest)
