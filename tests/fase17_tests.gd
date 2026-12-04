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
