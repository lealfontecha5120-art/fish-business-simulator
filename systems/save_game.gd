class_name SaveGame
extends RefCounted
## Guarda y carga la partida en un archivo JSON (user://partida.json).
## Se guarda automáticamente cada noche, al pasar al día siguiente.
## En Windows queda en %APPDATA%/Godot/app_userdata/Fish Business Simulator/.

static var path := "user://partida.json"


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
