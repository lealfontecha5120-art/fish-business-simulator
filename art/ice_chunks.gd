class_name IceChunks
extends RefCounted
## Hielo picado (G5): trocitos de hielo sobre una cama de hielo (la carretilla, la vitrina), en una sola malla
## y un solo material (una llamada de dibujo). Bajos: sobresalen como mucho 1,5 cm, así el pescado que se
## acuesta encima los tapa y no queda flotando. Es solo dibujo.


## Malla de trocitos repartidos sobre un rectángulo de `size` (x, z) centrado en el origen, con la base en
## y = 0. `density` es cuántos trozos por metro cuadrado. Siempre igual para la misma semilla.
static func build(size: Vector2, density := 220.0, seed_value := 7) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var mb := MeshBuilder.new()
	var count := clampi(int(size.x * size.y * density), 6, 220)
	var tones: Array[Color] = [Color(0.94, 0.97, 1.0), Color(0.86, 0.93, 1.0), Color(0.8, 0.9, 0.98)]
	for i in count:
		var s := rng.randf_range(0.016, 0.028)
		var pos := Vector3(rng.randf_range(-0.5, 0.5) * size.x * 0.96, s * 0.1, rng.randf_range(-0.5, 0.5) * size.y * 0.96)
		var rot := Vector3(rng.randf_range(-0.35, 0.35), rng.randf_range(0.0, TAU), rng.randf_range(-0.35, 0.35))
		mb.add_box(Vector3(s, s * 0.55, s * 0.8), pos, tones[i % tones.size()], rot)
	return mb.commit(ArtMaterials.ice_chunks())


## Pone el hielo picado como hijo de `parent`, sobre una cama cuya cara de arriba está en `top_center`.
static func place(parent: Node3D, top_center: Vector3, size: Vector2, seed_value := 7) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "IceChunks"
	mi.mesh = build(size, 220.0, seed_value)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = top_center
	parent.add_child(mi)
	return mi
