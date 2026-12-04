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
	# Lo de "partida de un juego más nuevo" era de la ranura anterior (lo vuelve a poner load_into_game).
	newer_version_loaded = 0


## Datos guardados de una ranura ({} si está vacía o dañada sin copia).
static func read_slot(n: int) -> Dictionary:
	var previous := path
	path = path_for_slot(n)
	var data := read()
	path = previous
	return data


static func slot_exists(n: int) -> bool:
	var p := path_for_slot(n)
	return FileAccess.file_exists(p) or FileAccess.file_exists(p + ".bak") or FileAccess.file_exists(p + ".tmp")


## La ranura que se guardó por última vez y se puede abrir (-1 si no hay ninguna). Con `can_open`, solo
## entre las partidas que esa función acepta (la demo salta las que ya pasaron sus días).
## Usa la hora exacta guardada en la partida; las partidas viejas, la hora del archivo.
static func latest_slot(can_open := Callable()) -> int:
	var best := -1
	var best_time := -1.0
	for n in range(1, SLOTS + 1):
		var data := read_slot(n)
		if data.is_empty() or (can_open.is_valid() and not can_open.call(data)):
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


## Archivo que se escribe antes de reemplazar la partida (si el juego se cierra justo al guardar,
## queda este o la partida anterior: nunca un archivo a medias).
static func temp_path() -> String:
	return path + ".tmp"


## Carpeta donde se apartan las partidas dañadas en vez de borrarlas (por si se pueden rescatar).
const DAMAGED_DIR := "user://partidas_danadas"


static func exists() -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(backup_path()) or FileAccess.file_exists(temp_path())


## Guarda la partida de forma segura:
## 1. escribe un archivo temporal y lo vuelve a leer para comprobar que quedó completo;
## 2. la partida anterior (si estaba bien) pasa a ser la copia de respaldo;
## 3. el temporal reemplaza a la partida.
## Si algo falla, la partida anterior queda como estaba. Si la partida que se abrió era de una versión
## más nueva del juego, antes de sobrescribirla se guarda una copia con su versión en el nombre.
static func save() -> bool:
	var data := sanitized(GameState.to_save_dict())
	if corrected:
		# Casi imposible (ganar y cobrar ya ignoran los números imposibles), pero si pasa se avisa.
		push_warning("Al guardar se corrigieron números imposibles de la partida")
		GameState.overnight_notes.append(TranslationServer.translate("SAVE_REPAIRED"))
	var text := JSON.stringify(data, "\t")
	var tmp := temp_path()
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_warning("No se pudo guardar la partida (%s)" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(text)
	file.close()
	var check := _read_file(tmp)
	if not is_valid(check) or int(check.get("day", -1)) != int(data.day):
		push_warning("La partida no se guardó completa (¿disco lleno o archivo bloqueado?): se deja la anterior")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
		return false
	if newer_version_loaded > 0 and FileAccess.file_exists(path):
		var keep := "%s.v%d" % [path, newer_version_loaded]
		if not FileAccess.file_exists(keep):
			DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(keep))
	# La partida anterior queda como copia de respaldo (si estaba bien); si estaba dañada, se aparta en vez
	# de sobrescribirla (quizá se pueda rescatar).
	if FileAccess.file_exists(path):
		if is_valid(_read_file(path)):
			DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(backup_path()))
		else:
			set_aside_damaged(path)
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path))
	return err == OK


## Escribe un archivo de texto de forma segura (los logros): primero un temporal que se vuelve a leer
## para comprobarlo y después reemplaza al archivo. Si el juego se cierra a mitad, queda el anterior entero.
static func write_safely(file_path: String, text: String) -> bool:
	var tmp := file_path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_warning("No se pudo guardar %s (%s)" % [file_path.get_file(), error_string(FileAccess.get_open_error())])
		return false
	file.store_string(text)
	file.close()
	if FileAccess.get_file_as_string(tmp) != text:
		push_warning("%s no se guardó completo (¿disco lleno?): se deja el anterior" % file_path.get_file())
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
		return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(file_path)) == OK


## Aparta un archivo dañado en DAMAGED_DIR (con la fecha en el nombre) en vez de borrarlo.
static func set_aside_damaged(file_path: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DAMAGED_DIR))
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	var target := "%s/%s.%s" % [DAMAGED_DIR, file_path.get_file(), stamp]
	DirAccess.rename_absolute(ProjectSettings.globalize_path(file_path), ProjectSettings.globalize_path(target))


## Lee la partida y la pasa al formato de hoy. En orden:
## 1. el temporal, si está entero y es más nuevo que la partida (el juego se cerró justo antes de
##    reemplazarla, o en Windows entre borrar la vieja y poner la nueva): es la partida más reciente;
## 2. la partida;
## 3. la copia de respaldo (se le avisa al jugador);
## 4. si ninguna está entera pero alguna se puede leer, se rescata lo que hay: los números que faltan
##    vuelven a los de partida nueva (también se le avisa).
static func read() -> Dictionary:
	restored_from_backup = false
	repaired = false
	var main := _read_file(path)
	var tmp := _read_file(temp_path())
	# Un valor vacío por dentro (un pescado o una línea del libro) vuelve a 0: no rompe al jugar.
	if is_valid(tmp) and (not is_valid(main) or _newer(tmp, main)):
		return migrate(_clean_nulls(tmp))
	if is_valid(main):
		return migrate(_clean_nulls(main))
	var bak := _read_file(backup_path())
	if is_valid(bak):
		push_warning("La partida principal no se pudo leer: se usó la copia de respaldo")
		restored_from_backup = true
		return migrate(_clean_nulls(bak))
	for data: Dictionary in [main, bak, tmp]:
		if not data.is_empty():
			push_warning("La partida tenía datos dañados: se recuperó lo que se pudo")
			repaired = true
			# El dinero, la reputación, la energía y el ánimo que falten, los de partida nueva; lo demás, 0.
			return migrate(_clean_nulls(sanitized(data)))
	return {}


## Una partida completa: el día y el dinero son números de verdad (no NaN, infinito ni vacíos).
static func is_valid(data: Dictionary) -> bool:
	return not data.is_empty() and _is_number(data.get("day")) and _is_number(data.get("money"))


static func _is_number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))


static func _newer(a: Dictionary, b: Dictionary) -> bool:
	var ta := float(a.get("saved_at", 0.0)) if _is_number(a.get("saved_at")) else 0.0
	var tb := float(b.get("saved_at", 0.0)) if _is_number(b.get("saved_at")) else 0.0
	return ta > tb or (is_equal_approx(ta, tb) and int(a.day) > int(b.day))


## La partida lista para escribir: un número imposible (NaN o infinito, que en el archivo quedaría vacío)
## vuelve al valor de partida nueva (dinero, reputación, energía y ánimo) o a 0 en lo demás.
static func sanitized(data: Dictionary) -> Dictionary:
	corrected = false
	var fallbacks := {"money": GameState.balance.starting_money, "reputation": GameState.balance.starting_reputation,
		"energy": 100.0, "mood": GameState.balance.mood_base}
	for key: String in fallbacks:
		if data.has(key) and not _is_number(data[key]):
			data[key] = fallbacks[key]
			corrected = true
	# Un precio imposible vuelve al de referencia (no al mínimo).
	var prices: Variant = data.get("sell_prices")
	if prices is Dictionary:
		for id in prices:
			var species := GameState.get_species(str(id))
			if species and not _is_number(prices[id]):
				prices[id] = species.reference_price_per_kg
				corrected = true
	return _clean_numbers(data)


## true si el último `sanitized()` tuvo que corregir algún número (se avisa al jugador).
static var corrected := false


static func _clean_numbers(value: Variant) -> Variant:
	if value is float and not is_finite(value):
		corrected = true
		return 0.0
	if value is Dictionary:
		for key in value:
			value[key] = _clean_numbers(value[key])
	elif value is Array:
		for i in (value as Array).size():
			value[i] = _clean_numbers(value[i])
	return value


## Un valor vacío dentro de la partida (un número imposible que se escribió así) vuelve a 0.
static func _clean_nulls(value: Variant) -> Variant:
	if value == null:
		return 0.0
	if value is Dictionary:
		for key in value:
			value[key] = _clean_nulls(value[key])
	elif value is Array:
		for i in (value as Array).size():
			value[i] = _clean_nulls(value[i])
	return value


## true si la última lectura tuvo que usar la copia de respaldo.
static var restored_from_backup := false
## true si la última lectura rescató una partida con datos dañados.
static var repaired := false
## Versión de la partida abierta si es de un juego más nuevo (0 si no): se protege al guardar.
static var newer_version_loaded := 0
## Versión que traía la última partida leída (antes de pasarla al formato de hoy).
static var last_read_version := 0


## Pasa una partida de cualquier versión anterior al formato de hoy (GameState.SAVE_VERSION). Cada
## cambio de formato agrega su paso aquí; los campos que faltan los completa GameState con valores
## de partida nueva. Una partida de un juego más nuevo se abre igual (lo que no se conoce se ignora).
static func migrate(data: Dictionary) -> Dictionary:
	var version := int(data.get("version", 0))
	last_read_version = version
	if version < 1:
		# Antes de la versión 1 (Fases 4 a 6) no se guardaba la versión ni algunos campos nuevos.
		if not data.has("unlocked_zones"):
			data["unlocked_zones"] = ["barrio"]
	if version < 2:
		# La versión 2 (Fase 13) agrega el segundo acto: las partidas de antes son del primero (D-280).
		data["act"] = 1
		data["company"] = {}
	# La versión 3 (Fase 14) agrega campos a la planta; lo que no está queda como en una planta de la Fase 13
	# (Plant.from_dict lo completa).
	# La versión 4 (Fase 15) agrega a la planta la flota, las jaulas, las rutas, los socios y la temporada, y a la
	# empresa el final y las ventas: lo que no está queda en cero (como en una empresa de la Fase 14).
	if version < 4 and int(_number(data.get("act"), 1.0)) >= 2:
		_estimate_company_earnings(data)
	if version < GameState.SAVE_VERSION:
		data["version"] = GameState.SAVE_VERSION
	return data


## Revisión ronda 1 de la Fase 15: antes de la versión 4 no se anotaba lo ganado por la empresa (de ahí salen los socios
## al venderla, D-274); se estima con lo que pagaron los camiones en los días de la finca del libro de cuentas (los
## últimos 60 días que guarda). Así una empresa grande de la Fase 14 no ofrece 2 socios.
static func _estimate_company_earnings(data: Dictionary) -> void:
	var lifetime: Dictionary = data.get("lifetime") if data.get("lifetime") is Dictionary else {}
	if lifetime.has("company_earned"):
		return
	var earned := 0.0
	var best := 0.0
	var history: Variant = data.get("history", [])
	if history is Array:
		for e: Variant in history:
			if e is Dictionary and str((e as Dictionary).get("place", "")) == GameState.PLANT_ID:
				var sales := clampf(_number((e as Dictionary).get("sales"), 0.0), 0.0, 1.0e12)
				earned += sales
				best = maxf(best, sales)
	lifetime["company_earned"] = snappedf(earned, 0.01)
	lifetime["best_company_day"] = maxf(_number(lifetime.get("best_company_day"), 0.0), snappedf(best, 0.01))
	data["lifetime"] = lifetime


## Un número de un archivo (NaN, infinito o texto valen lo de por defecto).
static func _number(value: Variant, fallback: float) -> float:
	if value is int or value is float:
		var f := float(value)
		return f if is_finite(f) else fallback
	return fallback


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
	if data.is_empty() or not GameState.from_save_dict(data):
		return false
	newer_version_loaded = last_read_version if last_read_version > GameState.SAVE_VERSION else 0
	# Guardada al terminar el día (el juego se cerró en el resumen): sigue en el día siguiente (Paso 7).
	GameState.resume_finished_day()
	# Se le cuenta al jugador al empezar el día.
	if restored_from_backup:
		GameState.overnight_notes.append(TranslationServer.translate("SAVE_RESTORED_BACKUP"))
	elif repaired:
		GameState.overnight_notes.append(TranslationServer.translate("SAVE_REPAIRED"))
	return true


## Borra la partida de la ranura actual. Si estaba dañada (no se puede leer ni su copia), sus
## archivos se apartan en DAMAGED_DIR en vez de borrarse: quizá se puedan rescatar.
static func delete() -> void:
	var damaged := read().is_empty() and (FileAccess.file_exists(path) or FileAccess.file_exists(backup_path()))
	var files: Array[String] = [path, backup_path(), temp_path()]
	# También las copias de partidas de un juego más nuevo (partida_1.json.v2...): son de esta ranura.
	for f in DirAccess.get_files_at(path.get_base_dir()):
		if f.begins_with(path.get_file() + ".v"):
			files.append(path.get_base_dir().path_join(f))
	for file_path in files:
		if not FileAccess.file_exists(file_path):
			continue
		if damaged:
			set_aside_damaged(file_path)
		else:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))
