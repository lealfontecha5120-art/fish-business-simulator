class_name SaveGame
extends RefCounted
## Guarda y carga la partida en un archivo JSON (user://partida.json).
## Se guarda automáticamente cada noche, al pasar al día siguiente.
## En Windows queda en %APPDATA%/Godot/app_userdata/Fish Business Simulator/.

static var path := "user://partida.json"


static func exists() -> bool:
	return FileAccess.file_exists(path)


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
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path))
	return err == OK


static func read() -> Dictionary:
	if not exists():
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		push_warning("La partida guardada está dañada: %s" % json.get_error_message())
		return {}
	return json.data if json.data is Dictionary else {}


## Carga la partida en GameState. Devuelve false si no hay o está dañada.
static func load_into_game() -> bool:
	var data := read()
	return not data.is_empty() and GameState.from_save_dict(data)


static func delete() -> void:
	if exists():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
