class_name StressTest
extends Node3D
## Prueba de rendimiento (tecla F4): llena las aceras de peatones simples
## para medir los FPS con mucha gente en pantalla.
##
## Los peatones son cápsulas sin animación; los clientes reales (Fase 2-3)
## serán más pesados, así que esta prueba es una referencia optimista.

@export var count := 150
@export var street_half_length := 36.0
## Rango de Z (distancia al centro de la calle) donde caminan, en cada acera.
@export var sidewalk_z_range := Vector2(4.6, 6.6)

const COLORS: Array[Color] = [
	Color(0.9, 0.35, 0.3), Color(0.3, 0.55, 0.9), Color(0.95, 0.8, 0.3),
	Color(0.4, 0.75, 0.45), Color(0.75, 0.45, 0.8), Color(0.95, 0.6, 0.35),
]

var active := false

var _walkers: Array[MeshInstance3D] = []
var _speeds: PackedFloat32Array = []


func toggle() -> void:
	if active:
		clear()
	else:
		spawn()


func spawn() -> void:
	clear()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.28
	mesh.height = 1.7
	var materials: Array[StandardMaterial3D] = []
	for c in COLORS:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = c
		materials.append(mat)

	for i in count:
		var walker := MeshInstance3D.new()
		walker.mesh = mesh
		walker.material_override = materials[i % materials.size()]
		var side := 1.0 if i % 2 == 0 else -1.0
		walker.position = Vector3(
			randf_range(-street_half_length, street_half_length),
			1.0,
			side * randf_range(sidewalk_z_range.x, sidewalk_z_range.y))
		add_child(walker)
		_walkers.append(walker)
		_speeds.append(randf_range(0.8, 1.6) * (1.0 if randf() > 0.5 else -1.0))
	active = true


func clear() -> void:
	for walker in _walkers:
		walker.queue_free()
	_walkers.clear()
	_speeds.clear()
	active = false


func get_walker_count() -> int:
	return _walkers.size()


func _process(delta: float) -> void:
	for i in _walkers.size():
		var walker := _walkers[i]
		walker.position.x += _speeds[i] * delta
		if absf(walker.position.x) > street_half_length:
			walker.position.x = signf(walker.position.x) * street_half_length
			_speeds[i] = -_speeds[i]
