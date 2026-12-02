class_name ShopCleaner
extends AnimatableBody3D
## Aseador (empleado). Mantiene limpio el piso de la pescadería: camina hasta la mancha de
## escamas más cercana, la limpia (más lento que el jugador) y sigue con la siguiente.
## Cuando todo está limpio, espera cerca de la entrada sin estorbar.

enum State { IDLE, WALKING, CLEANING }

const SPEED := 1.3
## Distancia a la que se para de la mancha para limpiarla.
const STAND_OFF := 0.45
## Cada cuánto busca manchas nuevas mientras espera (segundos reales).
const THINK_SECONDS := 0.5

var data: EmployeeData
var manager: ShopManager
var inspection: ShopInspection
var state := State.IDLE
var target: ShopMess
## Dónde espera cuando no hay nada que limpiar.
var home := Vector3.ZERO
## Manchas que limpió hoy.
var cleaned := 0
var path: PackedVector3Array = []
var _label: Label3D
var _think := 0.0


func _ready() -> void:
	sync_to_physics = false
	# Sin capa de choque: el rayo de la mirada del jugador lo atraviesa (no tapa la tabla).
	collision_layer = 0
	collision_mask = 0
	var color := data.color if data else Color(0.3, 0.62, 0.38)
	_label = NpcVisuals.build(self, color, CustomerType.Hat.CAP, Color(0.95, 0.85, 0.3), null, "aseador")
	_update_label()


func _physics_process(delta: float) -> void:
	if not GameState.day_running or manager == null or inspection == null:
		return
	match state:
		State.IDLE:
			_think -= delta
			if _think <= 0.0:
				_think = THINK_SECONDS
				if not try_start() and not path.is_empty():
					_follow_path(delta)
			elif not path.is_empty():
				_follow_path(delta)
		State.WALKING:
			if not _target_valid():
				_go_home()
			elif _follow_path(delta):
				state = State.CLEANING
		State.CLEANING:
			if not _target_valid():
				_go_home()
			else:
				clean(delta)
	_update_label()


## Busca la mancha más cercana y camina hacia ella. Devuelve true si encontró una.
func try_start() -> bool:
	var best: ShopMess = null
	for m in inspection.get_messes():
		if best == null or global_position.distance_to(m.global_position) < global_position.distance_to(best.global_position):
			best = m
	if best == null:
		return false
	target = best
	path = manager.path_between(global_position, best.global_position)
	# Se para al lado de la mancha (no encima) y la mira mientras limpia.
	var before := path[path.size() - 2] if path.size() >= 2 else global_position
	var away := Vector3(before.x - best.global_position.x, 0.0, before.z - best.global_position.z)
	if away.length() > 0.05:
		path[path.size() - 1] = best.global_position + away.normalized() * minf(STAND_OFF, away.length())
	state = State.WALKING
	return true


## Hacia dónde mira cuando está quieto (lo usa NpcAnimator): la mancha que limpia.
func get_look_target() -> Variant:
	return target.global_position if _target_valid() else null


## Limpia la mancha actual durante `delta` segundos. Devuelve true si la terminó.
func clean(delta: float) -> bool:
	if not _target_valid():
		return false
	target.add_progress(delta / work_seconds())
	if target.cleaned:
		cleaned += 1
		GameState.stats["cleaner_cleaned"] = int(GameState.stats.get("cleaner_cleaned", 0)) + 1
		target = null
		state = State.IDLE
		_think = 0.0
		return true
	return false


## Segundos que tarda en limpiar una mancha (usa los implementos de limpieza del jugador).
func work_seconds() -> float:
	var speed := maxf(data.work_speed if data else 0.6, 0.1)
	return GameState.balance.shop_mess_clean_seconds / (GameState.tool_effect("clean_speed") * speed)


func _target_valid() -> bool:
	return target != null and is_instance_valid(target) and not target.cleaned and not target.is_queued_for_deletion()


func _go_home() -> void:
	target = null
	state = State.IDLE
	_think = THINK_SECONDS
	path = manager.path_between(global_position, home) if global_position.distance_to(home) > 0.3 else PackedVector3Array()


## Camina por el camino. Devuelve true al llegar al final.
func _follow_path(delta: float) -> bool:
	var step := SPEED * delta
	while not path.is_empty() and step > 0.0:
		var point := path[0]
		point.y = global_position.y
		var dist := global_position.distance_to(point)
		if dist <= step:
			global_position = point
			path.remove_at(0)
			step -= dist
		else:
			global_position += (point - global_position).normalized() * step
			step = 0.0
	return path.is_empty()


## Después de mover muebles: si está esperando, vuelve a su lugar (puede haber quedado dentro de un mueble).
func return_home() -> void:
	if state == State.IDLE and manager:
		_go_home()


func get_status_text() -> String:
	if state == State.CLEANING and _target_valid():
		return tr("STAFF_CLEANER_WORKING") % int(target.progress * 100)
	if state == State.WALKING:
		return tr("STAFF_CLEANER_GOING")
	return tr("STAFF_CLEANER_IDLE")


func get_interaction_text() -> String:
	return get_status_text()


func _update_label() -> void:
	if _label:
		_label.text = get_status_text()
		_label.modulate = Color(0.75, 1.0, 0.8)

## Ánimo para las animaciones (solo dibujo, Paso 6): trapea mientras limpia.
func get_mood() -> StringName:
	return &"work_mop" if state == State.CLEANING else &""
