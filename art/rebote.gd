class_name Rebote
extends Node3D
## Estirar y aplastar (Fase 17, estilo caricatura). Va entre un objeto y su dibujo: escala a sus hijos a
## lo largo del "arriba" del mundo (aunque el objeto esté girado) y conserva el volumen, así lo que se
## estira se adelgaza y lo que se aplasta se ensancha. Un resorte con poca amortiguación lo devuelve a
## su forma con un par de rebotes. Solo es dibujo: no toca la forma de choque ni la física.
##
## - kick(velocidad): empuje (positivo estira hacia arriba, negativo aplasta), por ejemplo al agarrar;
## - squash(cantidad): pone la forma de una vez (al caer al piso, aplastado) y deja que el resorte vuelva.
## Quieto no gasta nada: el proceso se apaga solo cuando el resorte se calma.

## Rigidez y amortiguación del resorte: unos 2,5 rebotes por segundo y se calma en menos de un segundo.
const STIFFNESS := 260.0
const DAMPING := 11.0
## Cuánto se puede estirar o aplastar como máximo (fracción del alto).
const LIMIT := 0.45
## Con "menos movimiento" (Opciones, accesibilidad) los rebotes son mucho más pequeños.
const REDUCED_MOTION_FACTOR := 0.3
const SUBSTEP := 1.0 / 120.0

## Estado del resorte: > 0 estirado hacia arriba, < 0 aplastado.
var amount := 0.0
var _speed := 0.0
## Punto que no se mueve al escalar, en el espacio del padre (la cara que toca la superficie al caer;
## el centro cuando va en la mano).
var pivot := Vector3.ZERO


func _ready() -> void:
	set_process(false)


func kick(speed: float) -> void:
	_speed += speed * _motion_factor()
	set_process(true)


func squash(value: float) -> void:
	amount = clampf(value * _motion_factor(), -LIMIT, LIMIT)
	set_process(true)
	_apply()


func is_active() -> bool:
	return is_processing()


## Vuelve a la forma normal de una vez (por ejemplo, al cambiar el dibujo).
func settle() -> void:
	amount = 0.0
	_speed = 0.0
	transform = Transform3D.IDENTITY
	set_process(false)


func _process(delta: float) -> void:
	# Pasos pequeños: con un cuadro largo (carga, pausa) el resorte no se dispara.
	var dt := minf(delta, 1.0 / 20.0)
	var steps := maxi(ceili(dt / SUBSTEP), 1)
	var h := dt / steps
	for i in steps:
		_speed += (-STIFFNESS * amount - DAMPING * _speed) * h
		amount = clampf(amount + _speed * h, -LIMIT, LIMIT)
	if absf(amount) < 0.002 and absf(_speed) < 0.05:
		settle()
		return
	_apply()


func _apply() -> void:
	var up := Vector3.UP
	var parent := get_parent() as Node3D
	if parent != null and parent.is_inside_tree():
		up = (parent.global_basis.orthonormalized().inverse() * Vector3.UP).normalized()
	var s_up := 1.0 + amount
	var s_side := 1.0 / sqrt(s_up)
	# Escala s_up a lo largo de "up" y s_side de lado: M = s_side·I + (s_up − s_side)·up·upᵀ.
	var k := s_up - s_side
	var b := Basis(
		Vector3(s_side + k * up.x * up.x, k * up.y * up.x, k * up.z * up.x),
		Vector3(k * up.x * up.y, s_side + k * up.y * up.y, k * up.z * up.y),
		Vector3(k * up.x * up.z, k * up.y * up.z, s_side + k * up.z * up.z))
	transform = Transform3D(b, pivot - b * pivot)


func _motion_factor() -> float:
	return REDUCED_MOTION_FACTOR if UIStyle.reduce_motion() else 1.0
