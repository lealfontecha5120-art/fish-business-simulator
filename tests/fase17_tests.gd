extends Node
## Pruebas de la Fase 17 (estilo caricatura): la piel de caricatura de los pescados (bandas de luz, gota de
## brillo y coleteo) y el estirar y aplastar al agarrarlos, soltarlos y ponerlos en su lugar.

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	print("== Pruebas de la Fase 17 ==")
	_test_skin_shader()
	await _test_bounce()
	await _test_fish_squash()
	await _test_wiggle()
	# Paso 2 (beta congelada).
	_test_beta_version()
	await _test_saves_10_to_16()


## El pescado usa la piel de caricatura y el shader compila con sus parámetros.
func _test_skin_shader() -> void:
	print("-- Fase 17: la piel de caricatura")
	var shader := load("res://art/materials/pez_caricatura.gdshader") as Shader
	check(shader != null and shader.get_mode() == Shader.MODE_SPATIAL, "el shader de la piel de caricatura carga")
	var names: Array = shader.get_shader_uniform_list().map(func(u: Dictionary) -> String: return u.name)
	var needed := ["tint", "shade_floor", "mid_light", "gloss", "gloss_size", "rim", "wiggle", "body_length"]
	var missing := needed.filter(func(n: String) -> bool: return not names.has(n))
	check(missing.is_empty(), "el shader trae las bandas, el brillo, la silueta y el coleteo %s" % [missing])


## El resorte: estira y aplasta conservando el volumen, vuelve solo a su forma y se apaga quieto.
func _test_bounce() -> void:
	print("-- Fase 17: estirar y aplastar")
	var holder := Node3D.new()
	add_child(holder)
	var bounce := Rebote.new()
	holder.add_child(bounce)
	await get_tree().process_frame
	check(not bounce.is_active() and bounce.transform.is_equal_approx(Transform3D.IDENTITY), "quieto, el rebote no hace nada")
	bounce.squash(-0.3)
	var b := bounce.transform.basis
	check(b.get_scale().y < 0.75 and b.get_scale().x > 1.15, "aplastado, baja y se ensancha (%s)" % b.get_scale())
	check(absf(b.determinant() - 1.0) < 0.01, "el aplastón conserva el volumen (%.3f)" % b.determinant())
	# Girado (como un pescado de lado), el aplastón sigue siendo hacia abajo en el mundo.
	holder.rotation = Vector3(0, 0, PI * 0.5)
	bounce.squash(-0.3)
	var world_up := (holder.global_basis * bounce.transform.basis * holder.global_basis.inverse()) * Vector3.UP
	check(world_up.length() < 0.75, "girado, se aplasta hacia abajo en el mundo (%.2f)" % world_up.length())
	bounce.pivot = Vector3(0, -0.1, 0)
	bounce.squash(-0.3)
	check((bounce.transform * bounce.pivot).is_equal_approx(bounce.pivot), "el punto de apoyo no se mueve al aplastarse")
	# Se espera en tiempo real (sin pantalla los cuadros son muy cortos).
	await get_tree().create_timer(1.6).timeout
	check(not bounce.is_active() and bounce.transform.is_equal_approx(Transform3D.IDENTITY), "el resorte vuelve a su forma y se apaga")
	# Con "menos movimiento" el aplastón es mucho más pequeño.
	var before: bool = Settings.get_value("reduce_motion")
	Settings.set_value("reduce_motion", true)
	bounce.squash(-0.3)
	check(absf(bounce.amount) < 0.12, "con menos movimiento, el aplastón es pequeño (%.2f)" % bounce.amount)
	Settings.set_value("reduce_motion", before)
	holder.queue_free()


## El pescado se estira al agarrarlo, se aplasta al caer o al ponerlo en su lugar, y el dibujo vuelve a su sitio.
func _test_fish_squash() -> void:
	print("-- Fase 17: el pescado rebota")
	var fish := FishItem.create(GameState.get_species("mojarra"), 1.0, 100.0)
	fish.freeze = true
	add_child(fish)
	await get_tree().process_frame
	check(fish._visual_root.get_parent() == fish._bounce, "el dibujo del pescado va dentro del rebote")
	fish.on_grabbed()
	for i in 4:
		await get_tree().process_frame
	check(fish._bounce.amount > 0.03, "al agarrarlo se estira (%.2f)" % fish._bounce.amount)
	fish.is_held = false
	fish.land(6.0)
	check(fish._bounce.amount < -0.3, "al caer rápido se aplasta (%.2f)" % fish._bounce.amount)
	var soft := FishItem.create(GameState.get_species("mojarra"), 1.0, 100.0)
	add_child(soft)
	await get_tree().process_frame
	soft.land(1.5)
	check(soft._bounce.amount > fish._bounce.amount, "una caída suave aplasta menos que una fuerte")
	soft.queue_free()
	fish.set_rest_height(0.1)
	check(fish._bounce.amount < 0.0, "al ponerlo en su lugar se aplasta un poquito")
	await get_tree().create_timer(1.6).timeout
	check(fish._bounce.transform.is_equal_approx(Transform3D.IDENTITY), "después del rebote el dibujo queda en su sitio")
	# Al cambiar el dibujo (un paso en la tabla), el rebote se calma de una vez.
	fish.set_rest_height(-1.0)
	fish.add_step(FishOrder.Step.STEAKS)
	check(not fish._bounce.is_active(), "al cambiar el dibujo el rebote se calma")
	fish.queue_free()


## El coleteo: en la mano colea si está fresco, el dañado y lo cortado no colean, y quieto se calma.
func _test_wiggle() -> void:
	print("-- Fase 17: el coleteo")
	var fresh := FishItem.create(GameState.get_species("pargo"), 1.0, 100.0)
	var spoiled := FishItem.create(GameState.get_species("pargo"), 1.0, 10.0)
	for f: FishItem in [fresh, spoiled]:
		f.freeze = true
		add_child(f)
	await get_tree().process_frame
	check(fresh.liveliness() > 0.99 and spoiled.liveliness() == 0.0, "el fresco está vivo y el dañado quieto")
	fresh.on_grabbed()
	spoiled.on_grabbed()
	await get_tree().create_timer(0.5).timeout
	check(fresh.get_wiggle() > 0.4, "en la mano, el pescado fresco colea (%.2f)" % fresh.get_wiggle())
	check(is_zero_approx(spoiled.get_wiggle()), "el pescado dañado no colea")
	check(is_equal_approx(float(fresh._body_material.get_shader_parameter("wiggle")), fresh.get_wiggle()),
		"el coleteo llega a la piel")
	fresh.on_released()
	fresh.freeze = true
	await get_tree().create_timer(1.2).timeout
	check(fresh.get_wiggle() < 0.05, "suelto, el coleteo se calma (%.2f)" % fresh.get_wiggle())
	fresh.add_step(FishOrder.Step.FILLET)
	fresh.flop()
	check(fresh.liveliness() == 0.0 and is_zero_approx(fresh.get_wiggle()), "los filetes no colean")
	var before: bool = Settings.get_value("reduce_motion")
	Settings.set_value("reduce_motion", true)
	var other := FishItem.create(GameState.get_species("pargo"), 1.0, 100.0)
	check(other.liveliness() == 0.0, "con menos movimiento, ningún pescado colea")
	other.free()
	Settings.set_value("reduce_motion", before)
	fresh.queue_free()
	spoiled.queue_free()


## Paso 2: la versión, en el juego (el menú y el registro de la sesión, que también va en el informe de errores de F8)
## y en las dos exportaciones de Windows. Era la beta (1.0.0-beta.1, archivo 1.0.0.1); desde la Fase 23 (D-400) es la
## candidata a lanzamiento, que se llama ya 1.0.0 (archivo 1.0.0.2: el cuarto número cuenta las compilaciones; la
## segunda candidata, Fase 28, es 1.0.0.3).
func _test_beta_version() -> void:
	print("-- Fase 17: la versión (la candidata a lanzamiento desde la Fase 23)")
	var v := str(ProjectSettings.get_setting("application/config/version", ""))
	check(v == "1.0.0", "la versión es la 1.0.0 (%s)" % v)
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	check(presets.count('application/file_version="1.0.0.3"') == 2 and presets.count('application/product_version="1.0.0.3"') == 2,
		"las dos exportaciones de Windows llevan el número de la segunda candidata (1.0.0.3)")
	check(SessionLog.version_line().contains(v), "el registro de la sesión (y el informe de errores) dicen la versión")


## Paso 2: las partidas guardadas con el código de las Fases 10 a 16 (tests/datos/partidas_faseN, hechas en las ramas
## de cada fase) cargan: se pasan al formato de hoy, quedan con su día y su plata, tienen su lugar y se vuelven a
## guardar iguales. Las dos más nuevas (la empresa vendida con socios de la Fase 15 y la del final de la Fase 16)
## además abren la finca.
func _test_saves_10_to_16() -> void:
	print("-- Fase 17: cargan las partidas de las Fases 10 a 16")
	var bad: Array[String] = []
	var total := 0
	var phases := 0
	for phase in range(10, 17):
		var dir := "res://tests/datos/partidas_fase%d" % phase
		var files := Array(DirAccess.get_files_at(dir)).filter(func(f: String) -> bool: return f.ends_with(".json"))
		if files.is_empty():
			bad.append("Fase %d: no hay partidas" % phase)
			continue
		phases += 1
		for f: String in files:
			var raw := JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(f))) as Dictionary
			var ok := raw != null and GameState.from_save_dict(SaveGame.migrate(raw.duplicate(true)))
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
	check(bad.is_empty() and phases == 7, "las %d partidas de las Fases 10 a 16 cargan con su día y su plata, tienen su lugar y se vuelven a guardar en la versión %d %s" % [total, GameState.SAVE_VERSION, bad])
	# Las del segundo acto más nuevas abren la finca con todo lo que tenían.
	var sold := await _open_saved_finca("res://tests/datos/partidas_fase15/empresa_vendida_con_socios.json")
	check(sold != null and GameState.plant.partners == 24 and GameState.plant.stage == 1 and int(GameState.company.get("sold_times", 0)) == 1,
		"la partida de la Fase 15 (la empresa vendida) abre la finca de nuevo, con sus 24 socios")
	if sold:
		sold.queue_free()
		await get_tree().process_frame
	var final_site := await _open_saved_finca("res://tests/datos/partidas_fase16/exportadora_y_final.json")
	check(final_site != null and GameState.plant.stage == 6 and GameState.plant.open_lines() == 8 and bool(GameState.company.get("final", false))
		and final_site.line_views.size() == 8 and final_site.fleet_root.get_child_count() > 0,
		"la partida de la Fase 16 (la exportadora, ocho líneas y el final) abre la finca con todo")
	if final_site:
		final_site.queue_free()
		await get_tree().process_frame
	GameState.new_game()
	GameState.game_active = false


## Carga una partida guardada y abre su finca (sin cambiar de escena ni guardar). Devuelve la escena o null.
func _open_saved_finca(path: String) -> PlantSite:
	var raw := JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary
	if raw == null or not GameState.from_save_dict(SaveGame.migrate(raw)) or not GameState.is_plant():
		return null
	var site: PlantSite = load(GameState.get_location_scene_path()).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	for i in 5:
		await get_tree().process_frame
	return site
