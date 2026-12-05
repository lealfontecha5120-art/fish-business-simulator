extends Node
## Pruebas de la Fase 23 (candidata a lanzamiento): lo que se arregla de `docs/beta/PROBLEMAS.md` para la versión final.

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _run()


func _run() -> void:
	print("== Pruebas de la Fase 23 ==")
	await _test_credits_license_folded()
	await _test_captures_without_moderator()
	_test_owner_list()


## P-66: en Créditos, el aviso de copyright de cada una de las tres fuentes a la vista y el texto de la licencia OFL
## una sola vez, recogido detrás de un botón que lo muestra y lo vuelve a ocultar.
func _test_credits_license_folded() -> void:
	print("-- Fase 23: créditos con la licencia de las fuentes recogida (P-66)")
	var parts := CreditsPage.font_license_parts("﻿Copyright 2019 X\r\n\r\nThis Font Software is licensed under Y\r\nZ")
	check(parts[0] == "Copyright 2019 X" and parts[1].begins_with("This Font Software is licensed") and not parts[1].contains("\r"),
		"el archivo de la licencia se separa en el aviso y el texto")
	var page: CreditsPage = (load("res://ui/credits_page.gd") as GDScript).new()
	add_child(page)
	await get_tree().process_frame
	var shown := ""
	var all := ""
	var license_copies := 0
	for node: Label in page.find_children("*", "Label", true, false):
		all += node.text + "\n"
		if node.is_visible_in_tree():
			shown += node.text + "\n"
		if node.text.contains("PERMISSION & CONDITIONS"):
			license_copies += 1
	check(shown.contains("Copyright 2019 The Baloo 2 Project Authors") and shown.contains("Copyright 2014 The Nunito Project Authors")
		and shown.contains("Copyright 2022 The Noto Project Authors"), "se ven los avisos de copyright de las tres fuentes")
	check(license_copies == 1, "el texto de la licencia OFL va una sola vez (antes, tres)")
	check(not shown.contains("PERMISSION & CONDITIONS"), "el texto de la licencia empieza recogido")
	check(all.contains("SIL Open Font License") and all.contains("Noto Sans Symbols 2"), "los créditos nombran la licencia y la fuente de los símbolos")
	page.license_toggle.pressed.emit()
	await get_tree().process_frame
	check(page.license_label.is_visible_in_tree() and page.license_toggle.text == tr("CREDITS_LICENSE_HIDE"),
		"el botón muestra el texto completo de la licencia")
	page.license_toggle.pressed.emit()
	check(not page.license_label.visible and page.license_toggle.text == tr("CREDITS_LICENSE_SHOW"), "y lo vuelve a ocultar")
	page.queue_free()
	await get_tree().process_frame


## P-72: las capturas (las herramientas usan Settings.use_tool_defaults) muestran el menú sin el botón del modo
## moderador; fuera de ellas, en la versión de depuración, el botón sigue (la exportación final no es de depuración:
## Moderator.is_available() es falso). La versión del menú es la 1.0.0.
func _test_captures_without_moderator() -> void:
	print("-- Fase 23: capturas sin el botón del moderador y con la versión final (P-72)")
	var before := Settings.tool_mode
	for tool in [false, true]:
		Settings.tool_mode = tool
		var menu: Control = load("res://ui/main_menu.tscn").instantiate()
		add_child(menu)
		await get_tree().process_frame
		var button := menu.get("moderator_button") as Button
		if tool:
			check(button == null or not button.visible, "en las capturas no se ve el botón del modo moderador")
		else:
			check(button != null and button.visible == Moderator.is_available(), "fuera de las capturas, el botón sigue en la versión de depuración")
		var version_found := false
		for label: Label in menu.find_children("*", "Label", true, false):
			if label.text.contains("1.0.0") and not label.text.contains("beta"):
				version_found = true
		check(version_found, "el menú muestra la versión 1.0.0, sin \"beta\"")
		menu.queue_free()
		await get_tree().process_frame
	Settings.tool_mode = before


## Sección 10 del encargo: la lista del dueño cabe en una página, tiene solo las seis tareas permitidas, en orden, con
## su tiempo (menos de 3 horas sin la prueba con personas) y enlaces a guías que existen. Desde la Fase 28 (sección 9 de
## docs/PROMPT_FASES_24_A_28.md) la prueba con personas es la tarea 2 y es obligatoria antes de enviar la demo.
func _test_owner_list() -> void:
	print("-- Fase 23: la lista del dueño")
	var text := FileAccess.get_file_as_string("res://docs/TAREAS_DEL_DUENO.md")
	check(not text.is_empty() and text.split("\n").size() <= 40, "docs/TAREAS_DEL_DUENO.md existe y cabe en una página")
	var rows: Array[String] = []
	for line in text.split("\n"):
		if line.begins_with("| ") and line.substr(2, 1).is_valid_int():
			rows.append(line)
	check(rows.size() == 6, "tiene exactamente seis tareas (%d)" % rows.size())
	var minutes := 0
	var regex := RegEx.create_from_string("\\| (?:(\\d+) h ?)?(\\d+) min \\|")
	for i in rows.size():
		check(rows[i].begins_with("| %d |" % (i + 1)), "la tarea %d va en su orden" % (i + 1))
		var m := regex.search(rows[i])
		check(m != null, "la tarea %d dice su tiempo" % (i + 1))
		if m and i != 1:
			minutes += int(m.get_string(1)) * 60 + int(m.get_string(2))
	check(minutes > 0 and minutes < 180, "las cinco tareas sin la prueba con personas suman menos de 3 horas (%d min)" % minutes)
	check(rows.size() > 1 and rows[1].contains("Obligatoria") and rows[1].contains("10 de mayo de 2027"),
		"la prueba con personas es obligatoria antes de enviar la demo (10 de mayo de 2027)")
	var keywords := ["Steamworks", "PRUEBAS_JUGADORES", "guía", "SteamPipe", "Next Fest", "borradores"]
	for i in mini(rows.size(), keywords.size()):
		check(rows[i].contains(keywords[i]), "la tarea %d es la que pide el encargo (%s)" % [i + 1, keywords[i]])
	var links := RegEx.create_from_string("\\]\\(([^)#]+)")
	for m in links.search_all(text):
		var target := "res://docs/" + m.get_string(1)
		check(FileAccess.file_exists(target) or DirAccess.dir_exists_absolute(target), "el enlace %s lleva a algo que existe" % m.get_string(1))
