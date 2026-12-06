extends Node
## Pruebas de la Fase 28 (la segunda candidata).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _run()


func _run() -> void:
	print("== Pruebas de la Fase 28 ==")
	_test_saves_10_to_27()
	await _test_newest_saves_open()


## Las partidas guardadas con el código de las Fases 10 a 27 (tests/datos/partidas_faseN; las de la 17 a la 27, hechas
## por los robots en la rama de cada fase: el primer acto en el día 8 y la finca en su día 4) cargan: se pasan al
## formato de hoy, quedan con su día y su plata, tienen su lugar y se vuelven a guardar iguales.
func _test_saves_10_to_27() -> void:
	print("-- Fase 28: cargan las partidas de las Fases 10 a 27")
	var bad: Array[String] = []
	var total := 0
	var phases := 0
	for phase in range(10, 28):
		var dir := "res://tests/datos/partidas_fase%d" % phase
		var files := Array(DirAccess.get_files_at(dir)).filter(func(f: String) -> bool: return f.ends_with(".json"))
		if files.is_empty():
			bad.append("Fase %d: no hay partidas" % phase)
			continue
		phases += 1
		for f: String in files:
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(f)))
			var raw: Dictionary = parsed if parsed is Dictionary else {}
			var ok := not raw.is_empty() and GameState.from_save_dict(SaveGame.migrate(raw.duplicate(true)))
			ok = ok and GameState.day == int(raw["day"]) and is_equal_approx(GameState.money, float(raw["money"]))
			ok = ok and ResourceLoader.exists(GameState.get_location_scene_path())
			var day := GameState.day
			var money := GameState.money
			var again := JSON.parse_string(JSON.stringify(GameState.to_save_dict())) as Dictionary
			ok = ok and int(again.get("version", 0)) == GameState.SAVE_VERSION and GameState.from_save_dict(SaveGame.migrate(again))
			ok = ok and GameState.day == day and is_equal_approx(GameState.money, money)
			if not ok:
				bad.append("Fase %d: %s" % [phase, f])
			total += 1
	check(bad.is_empty() and phases == 18,
		"las %d partidas de las Fases 10 a 27 (%d fases) cargan con su día y su plata, tienen su lugar y se vuelven a guardar en la versión %d %s"
		% [total, phases, GameState.SAVE_VERSION, bad])
	GameState.new_game()
	GameState.game_active = false


## Las dos partidas más nuevas (la Fase 27) abren su escena: la calle del primer acto y la finca del segundo.
func _test_newest_saves_open() -> void:
	print("-- Fase 28: las partidas de la Fase 27 abren su escena")
	for f: String in ["acto1_dia8.json", "acto2_finca_dia4.json"]:
		var path := "res://tests/datos/partidas_fase27/" + f
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		var raw: Dictionary = parsed if parsed is Dictionary else {}
		var ok := not raw.is_empty() and GameState.from_save_dict(SaveGame.migrate(raw))
		var site: Node = null
		if ok:
			site = load(GameState.get_location_scene_path()).instantiate()
			if "change_scene_on_zone_change" in site:
				site.set("change_scene_on_zone_change", false)
			if "autosave" in site:
				site.set("autosave", false)
			add_child(site)
			for i in 5:
				await get_tree().process_frame
		var expected_plant := f.begins_with("acto2")
		check(ok and site != null and site.is_inside_tree() and GameState.is_plant() == expected_plant,
			"la partida %s de la Fase 27 abre %s" % [f, "la finca" if expected_plant else "su lugar del primer acto"])
		if site:
			site.queue_free()
			await get_tree().process_frame
			await get_tree().process_frame
	GameState.new_game()
	GameState.game_active = false
