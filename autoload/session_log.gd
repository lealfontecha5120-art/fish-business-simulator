extends Node
## Registro de la sesión y reporte de errores para las pruebas con jugadores (autoload "SessionLog",
## Fase 12, Paso 9; ver docs/PRUEBAS_JUGADORES.md).
## - Registro: solo si el jugador lo aceptó (se pregunta una vez antes de jugar; se cambia en Opciones).
##   Escribe un archivo de texto en la carpeta del juego (user://registro/): cuánto dura cada día, qué
##   objetivo tenía, dónde se atasca (el mismo objetivo varios minutos, la flecha dorada) y cuándo cierra el
##   juego. Si el juego se cae, la última línea dice dónde iba (cada línea se escribe al momento).
## - F8 (tecla fija): guarda en user://reportes/ una carpeta con la captura de la pantalla, el registro, la
##   versión y el registro del motor.
## Nada se envía por internet: el equipo le pide los archivos al jugador y él decide si los comparte.
## Las líneas del registro van en español: son para el equipo, no se muestran en el juego.

const LOG_DIR := "user://registro"
const REPORT_DIR := "user://reportes"
## Archivos de registro que se guardan (los más viejos se borran).
const KEEP_LOGS := 20
## Carpetas de F8 que se guardan (las más viejas se borran) y el tiempo en que otra F8 no hace otro reporte:
## así no se llena el disco aunque se deje pulsada o se pulse muchas veces (revisión del Paso 9).
const KEEP_REPORTS := 20
const REPORT_COOLDOWN_MSEC := 2000
## Con el mismo objetivo este tiempo jugando (sin pausa), cuenta como atascado; después, el doble.
const STUCK_SECONDS := 180.0
const TOAST_SECONDS := 5.0

## Carpetas de esta sesión (las pruebas usan otras para no tocar las del jugador).
var log_dir := LOG_DIR
var report_dir := REPORT_DIR
## Archivo de esta sesión ("" si el registro está apagado).
var path := ""
## Carpeta del último reporte (F8).
var last_report := ""
var _last_report_msec := -1
var _file: FileAccess
var _objective := ""
var _objective_key := ""
var _objective_seconds := 0.0
var _next_stuck := STUCK_SECONDS
var _day_msec := -1
var _day_paused := 0.0
var _closing_written := false
## true mientras corre la Prueba de rendimiento (G1): sus "días" no son del jugador y no se anotan (revisión del
## montaje de los Pasos 5 a 11: ensuciaban el registro con cinco días falsos).
var _benchmark_noted := false
## Aviso de F8: una tarjeta arriba a la izquierda (ahí no hay nada del HUD ni de los avisos).
var _toast_card: PanelContainer
var _toast: Label
var _toast_left := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.day_started.connect(_on_day_started)
	GameState.day_ended.connect(_on_day_ended)
	GameState.goal_completed.connect(func(goal: GoalData, is_achievement: bool) -> void:
		write("%s: %s" % ["Logro" if is_achievement else "Misión cumplida", tr(goal.title_key)]))
	Settings.settings_changed.connect(_sync)
	var layer := CanvasLayer.new()
	layer.layer = 101
	add_child(layer)
	_toast_card = PanelContainer.new()
	_toast_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = UIStyle.COLOR_PANEL
	box.set_corner_radius_all(10)
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 10
	box.content_margin_bottom = 10
	box.border_width_left = 6
	box.border_color = UIStyle.COLOR_HIGHLIGHT
	_toast_card.add_theme_stylebox_override("panel", box)
	_toast_card.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_toast_card.offset_left = 16
	_toast_card.offset_top = 16
	_toast_card.visible = false
	layer.add_child(_toast_card)
	_toast = Label.new()
	_toast.custom_minimum_size.x = 600
	_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_toast.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
	_toast_card.add_child(_toast)
	_sync()


func enabled() -> bool:
	return int(Settings.get_value("session_log")) == 1


func _sync() -> void:
	if enabled() and _file == null:
		_open()
	elif not enabled() and _file:
		write("El jugador apagó el registro")
		_file.close()
		_file = null
		path = ""


func _open() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(log_dir))
	path = "%s/sesion_%s.txt" % [log_dir, _stamp()]
	_file = FileAccess.open(path, FileAccess.WRITE)
	if _file == null:
		path = ""
		return
	_prune(log_dir, KEEP_LOGS, path.get_file())
	_closing_written = false
	write("Empieza la sesión · %s" % version_line())
	if GameState.day_running:
		write("Ya va el día %d en %s" % [GameState.day, GameState.get_location_name()])


## Una línea del registro, con la hora de la sesión (si el registro está apagado, no hace nada).
func write(line: String) -> void:
	if _file == null:
		return
	var s := Time.get_ticks_msec() / 1000
	_file.store_line("%02d:%02d:%02d  %s" % [s / 3600, s / 60 % 60, s % 60, line])
	_file.flush()


func version_line() -> String:
	return "versión %s%s · Godot %s · %s · idioma %s · ventana %s · texto %d %% · calidad %d" % [
		ProjectSettings.get_setting("application/config/version", "?"), " (demo)" if GameState.is_demo() else "",
		Engine.get_version_info().string, OS.get_name(), Settings.get_value("language"),
		DisplayServer.window_get_size() if DisplayServer.get_name() != "headless" else Vector2i.ZERO,
		roundi(float(Settings.get_value("ui_scale")) * 100.0), int(Settings.get_value("quality"))]


func place_name() -> String:
	var scene := get_tree().current_scene
	return scene.scene_file_path.get_file().get_basename() if scene else "?"


## El objetivo de la pantalla (lo llama el lugar cada 0,3 s). Se anota cuando cambia; los números
## (minutos que faltan, cuántos clientes) no cuentan como cambio.
func objective(text: String) -> void:
	if _in_benchmark():
		return
	var key := RegEx.create_from_string("[0-9]+").sub(text, "#", true)
	if key == _objective_key:
		return
	_objective_key = key
	_objective = text
	_objective_seconds = 0.0
	_next_stuck = STUCK_SECONDS
	if text != "":
		write("Objetivo: «%s»" % text)


## La Prueba de rendimiento (o la calidad automática) está midiendo: lo que pasa no es del jugador. Solo mientras
## mide (revisión de G3 a G8, ronda 2: con quick_test, abrir un lugar con F6 en el editor también se anotaba como
## Prueba de rendimiento).
static func _in_benchmark() -> bool:
	return Settings.measuring


## La flecha dorada salió (el jugador no avanza hacia el objetivo).
func arrow(target: Node) -> void:
	if _in_benchmark():
		return
	write("Sale la flecha dorada sobre «%s» (objetivo: «%s»)" % [target.name if target else "?", _objective])


func _process(delta: float) -> void:
	if _toast_left > 0.0:
		_toast_left -= delta
		_toast_card.visible = _toast_left > 0.0
	_note_benchmark_end()
	if _file == null or not GameState.day_running or _in_benchmark():
		return
	if get_tree().paused:
		_day_paused += delta
		return
	_objective_seconds += delta
	if _objective_seconds >= _next_stuck:
		write("Atascado: %d min jugando con el mismo objetivo: «%s»" % [roundi(_objective_seconds / 60.0), _objective])
		_next_stuck *= 2.0


## La Prueba de rendimiento terminó: se anota una vez (antes de lo que venga después).
func _note_benchmark_end() -> void:
	if _benchmark_noted and not _in_benchmark():
		_benchmark_noted = false
		write("Termina la Prueba de rendimiento")


func _on_day_started(day: int) -> void:
	_note_benchmark_end()
	if _in_benchmark():
		if not _benchmark_noted:
			_benchmark_noted = true
			write("Empieza la Prueba de rendimiento (sus recorridos no son días de juego)")
		_day_msec = -1
		return
	_day_msec = Time.get_ticks_msec()
	_day_paused = 0.0
	write("Empieza el día %d en %s (dinero %s, reputación %.1f)" % [day, GameState.get_location_name(),
		GameState.format_money(GameState.money), GameState.reputation])


func _on_day_ended(summary: Dictionary) -> void:
	if _day_msec < 0 or _in_benchmark():
		return
	var seconds := (Time.get_ticks_msec() - _day_msec) / 1000.0
	write("Termina el día %d: duró %d min %02d s (%d s en pausa o menús) · ganancia %s · atendidos %d" % [
		GameState.day, int(seconds) / 60, int(seconds) % 60, roundi(_day_paused),
		GameState.format_money(float(summary.get("profit", 0.0))), int(summary.get("served", 0))])
	_day_msec = -1


## Cómo iba la partida (para el cierre y el reporte).
func context_line() -> String:
	var scene := place_name()
	if scene == "main_menu":
		return "en el menú principal (la última partida iba en el día %d)" % GameState.day
	var m := int(GameState.time_minutes)
	return "día %d, %02d:%02d%s, %s%s, objetivo «%s»" % [GameState.day, m / 60, m % 60,
		"" if GameState.day_running else " (el día no ha empezado o ya terminó)", GameState.get_location_name(),
		"" if scene == "?" else " (escena %s)" % scene, _objective]


## En qué momento cierra el juego (una sola vez: la ventana, el botón Salir o, si no, al cerrarse).
func closing(how: String) -> void:
	if _closing_written:
		return
	_closing_written = true
	write("%s: %s" % [how, context_line()])


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		closing("Cierra la ventana del juego")
	elif what == NOTIFICATION_EXIT_TREE and _file:
		closing("Sale del juego")
		_file.close()
		_file = null


## Vuelve al menú principal (lo llama el menú al abrirse).
func at_main_menu() -> void:
	write("En el menú principal")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("bug_report"):
		get_viewport().set_input_as_handled()
		if _last_report_msec >= 0 and Time.get_ticks_msec() - _last_report_msec < REPORT_COOLDOWN_MSEC:
			return
		_last_report_msec = Time.get_ticks_msec()
		var folder := save_report()
		show_message(tr("BUG_REPORT_SAVED") % ProjectSettings.globalize_path(folder) if folder != "" else tr("BUG_REPORT_FAILED"))


## F8: carpeta con la captura, el registro, la versión, el registro del motor y la partida. Devuelve la
## carpeta ("" si no se pudo).
func save_report() -> String:
	var folder := "%s/reporte_%s" % [report_dir, _stamp()]
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder)) != OK:
		return ""
	# La captura primero, antes de que salga el aviso.
	if DisplayServer.get_name() != "headless":
		var image := get_viewport().get_texture().get_image()
		if image and not image.is_empty():
			image.save_png(folder + "/captura.png")
	var info := FileAccess.open(folder + "/version.txt", FileAccess.WRITE)
	if info == null:
		return ""
	info.store_line("Fish Business Simulator · %s" % version_line())
	info.store_line("Tarjeta de video: %s (%s)" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_method()])
	info.store_line("Procesador: %s · %d núcleos" % [OS.get_processor_name(), OS.get_processor_count()])
	if GameState.moderator:
		info.store_line("Modo moderador: no es la partida del jugador (nada se guarda); %s" % context_line())
	else:
		info.store_line("Partida: ranura %d, %s, dinero %s" % [SaveGame.slot, context_line(), GameState.format_money(GameState.money)])
	info.close()
	write("F8: reporte de error guardado en %s" % folder)
	var log_copy := FileAccess.open(folder + "/registro.txt", FileAccess.WRITE)
	if log_copy:
		if path != "" and FileAccess.file_exists(path):
			log_copy.store_string(FileAccess.get_file_as_string(path))
		else:
			log_copy.store_line("El registro de la sesión está apagado (Opciones → Registro de la sesión).")
			log_copy.store_line("Cómo iba: %s" % context_line())
		log_copy.close()
	var engine_log := "user://logs/godot.log"
	if FileAccess.file_exists(engine_log):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(engine_log), ProjectSettings.globalize_path(folder + "/godot.log"))
	var save := SaveGame.path
	# En el modo moderador la partida del jugador no tiene que ver con lo que se reporta: no se copia.
	if FileAccess.file_exists(save) and not GameState.moderator:
		DirAccess.copy_absolute(ProjectSettings.globalize_path(save), ProjectSettings.globalize_path(folder + "/partida.json"))
	last_report = folder
	_prune_reports(report_dir, KEEP_REPORTS, folder.get_file())
	return folder


func show_message(text: String) -> void:
	_toast.text = text
	_toast_card.visible = true
	_toast_left = TOAST_SECONDS


static func _stamp() -> String:
	return "%s_%03d" % [Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_"), Time.get_ticks_msec() % 1000]


## Deja solo las últimas `keep` carpetas de F8 (las que empiezan con "reporte_"; lo demás no se toca).
## `keep_name` (la carpeta recién hecha) nunca se borra: los nombres llevan la fecha del PC, y si el reloj
## quedó atrás la nueva sería la "más vieja" (revisión del Paso 9, ronda 2).
static func _prune_reports(dir_path: String, keep: int, keep_name := "") -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	var folders := _prune_order(Array(dir.get_directories()).filter(
		func(n: String) -> bool: return n.begins_with("reporte_") and n != keep_name), keep_name)
	var room := keep - (1 if keep_name != "" and dir.dir_exists(keep_name) else 0)
	while folders.size() > room:
		var old: String = folders.pop_front()
		var inner := DirAccess.open(dir_path.path_join(old))
		if inner:
			for f in inner.get_files():
				inner.remove(f)
		dir.remove(old)


## Deja solo los últimos `keep` registros (los archivos que empiezan con "sesion_": lo demás de la carpeta no se
## toca, revisión del Paso 9, ronda 3); `keep_name` (el de esta sesión) nunca se borra, por la misma razón.
static func _prune(dir_path: String, keep: int, keep_name := "") -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	var files := _prune_order(Array(dir.get_files()).filter(
		func(n: String) -> bool: return n.begins_with("sesion_") and n != keep_name), keep_name)
	var room := keep - (1 if keep_name != "" and dir.file_exists(keep_name) else 0)
	while files.size() > room:
		dir.remove(files.pop_front())


## Orden en que se borran: primero los de nombre "mayor" que el recién hecho (son de cuando el reloj del PC iba
## adelante, así que de verdad son los más viejos), después los demás, del más viejo al más nuevo. Así, con el
## reloj atrás, un reporte nuevo no borra al anterior (revisión del Paso 9, ronda 3).
static func _prune_order(names: Array, keep_name: String) -> Array:
	names.sort()
	if keep_name == "":
		return names
	var later := names.filter(func(n: String) -> bool: return n > keep_name)
	var earlier := names.filter(func(n: String) -> bool: return n < keep_name)
	return later + earlier
