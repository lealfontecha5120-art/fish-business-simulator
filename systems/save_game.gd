class_name SaveGame
extends RefCounted
## Guarda y carga la partida en un archivo JSON. Hay SLOTS ranuras (partida_1.json,
## partida_2.json...): se juega en una a la vez y se guarda automáticamente cada noche.
## En Windows quedan en %APPDATA%/Godot/app_userdata/Fish Business Simulator/.

## Cuántas partidas se pueden tener guardadas a la vez.
const SLOTS := 3

## Comienzo del nombre de los archivos (las pruebas usan otro para no tocar los del jugador).
static var base := "user://partida"
## Ranura en la que se juega ahora.
static var slot := 1
## Archivo de la ranura actual.
static var path := "user://partida_1.json"


static func path_for_slot(n: int) -> String:
	return "%s_%d.json" % [base, n]


## Elige la ranura donde se carga y se guarda la partida.
static func select_slot(n: int) -> void:
	slot = clampi(n, 1, SLOTS)
	path = path_for_slot(slot)


## Datos guardados de una ranura ({} si está vacía o dañada sin copia).
static func read_slot(n: int) -> Dictionary:
	var previous := path
	path = path_for_slot(n)
	var data := read()
	path = previous
	return data


static func slot_exists(n: int) -> bool:
	var p := path_for_slot(n)
	return FileAccess.file_exists(p) or FileAccess.file_exists(p + ".bak")


## La ranura que se guardó por última vez y se puede abrir (-1 si no hay ninguna).
## Usa la hora exacta guardada en la partida; las partidas viejas, la hora del archivo.
static func latest_slot() -> int:
	var best := -1
	var best_time := -1.0
	for n in range(1, SLOTS + 1):
		var data := read_slot(n)
		if data.is_empty():
			continue
		var p := path_for_slot(n)
		var t := float(data.get("saved_at", FileAccess.get_modified_time(p if FileAccess.file_exists(p) else p + ".bak")))
		if t > best_time:
			best_time = t
			best = n
	return best


## La primera ranura vacía (-1 si están todas ocupadas).
static func first_free_slot() -> int:
	for n in range(1, SLOTS + 1):
		if not slot_exists(n):
			return n
	return -1


static func delete_slot(n: int) -> void:
	var previous := path
	path = path_for_slot(n)
	delete()
	path = previous


## Las versiones anteriores guardaban una sola partida en partida.json (y su copia .bak):
## pasa a la ranura 1, o a la primera libre si la 1 ya está usada.
static func migrate_legacy() -> bool:
	var legacy := base + ".json"
	var has_main := FileAccess.file_exists(legacy)
	var has_backup := FileAccess.file_exists(legacy + ".bak")
	if not has_main and not has_backup:
		return false
	var n := 1 if not slot_exists(1) else first_free_slot()
	if n == -1:
		return false  # Todas las ranuras ocupadas: se deja el archivo viejo como está.
	var target := path_for_slot(n)
	if has_main:
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(legacy), ProjectSettings.globalize_path(target)) != OK:
			return false  # Si no se pudo mover la principal, no se mueve la copia (se intenta otra vez).
	if has_backup:
		DirAccess.rename_absolute(ProjectSettings.globalize_path(legacy + ".bak"), ProjectSettings.globalize_path(target + ".bak"))
	return true


## Copia de la partida anterior (por si el archivo principal se daña).
static func backup_path() -> String:
	return path + ".bak"


static func exists() -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(backup_path())


static func save() -> bool:
	var text := JSON.stringify(GameState.to_save_dict(), "\t")
	# Se escribe primero un archivo temporal para no dañar la partida si algo falla.
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_warning("No se pudo guardar la partida (%s)" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(text)
	file.close()
	# La partida anterior queda como copia de respaldo (solo si estaba bien).
	if FileAccess.file_exists(path) and not _read_file(path).is_empty():
		DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(backup_path()))
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path))
	return err == OK


## Lee la partida. Si el archivo principal está dañado o no sirve, usa la copia de respaldo.
static func read() -> Dictionary:
	var data := _read_file(path)
	if data.is_empty() and FileAccess.file_exists(backup_path()):
		data = _read_file(backup_path())
		if not data.is_empty():
			push_warning("La partida principal no se pudo leer: se usó la copia de respaldo")
			restored_from_backup = true
	return data


## true si la última lectura tuvo que usar la copia de respaldo.
static var restored_from_backup := false


static func _read_file(file_path: String) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(file_path)) != OK:
		push_warning("La partida guardada está dañada: %s" % json.get_error_message())
		return {}
	var data: Variant = json.data
	if not data is Dictionary or not (data as Dictionary).has("day") or not (data as Dictionary).has("money"):
		return {}
	return data


## Carga la partida en GameState. Devuelve false si no hay o está dañada.
static func load_into_game() -> bool:
	var data := read()
	return not data.is_empty() and GameState.from_save_dict(data)


static func delete() -> void:
	for file_path in [path, backup_path()]:
		if FileAccess.file_exists(file_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))
