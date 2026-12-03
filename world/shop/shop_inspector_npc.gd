class_name ShopInspectorNpc
extends AnimatableBody3D
## Inspector sanitario que visita la pescadería: entra, revisa, da el resultado y sale.

signal arrived

const SPEED := 1.4

var path: PackedVector3Array = []
var _wait := 0.0
var _leaving := false
var _label: Label3D


func _ready() -> void:
	sync_to_physics = false
	collision_layer = 8
	collision_mask = 0
	_label = NpcVisuals.build(self, Color(0.95, 0.95, 0.97), CustomerType.Hat.CAP, Color(0.15, 0.3, 0.6), null, "inspector")
	_label.text = tr("SHOP_INSPECTOR_NAME")
	_label.modulate = Color(0.7, 0.85, 1.0)


## Camina por el camino; si `wait_first` > 0, espera esos segundos antes de salir (y al final se va).
func walk(points: PackedVector3Array, wait_first := 0.0) -> void:
	path = points
	_wait = wait_first
	_leaving = wait_first > 0.0


func _physics_process(delta: float) -> void:
	if _wait > 0.0:
		_wait -= delta
		return
	if path.is_empty():
		return
	var step := SPEED * delta
	while not path.is_empty() and step > 0.0:
		var target := path[0]
		var dist := position.distance_to(target)
		if dist <= step:
			position = target
			path.remove_at(0)
			step -= dist
		else:
			position = position.move_toward(target, step)
			step = 0.0
	if path.is_empty():
		if _leaving:
			queue_free()
		else:
			arrived.emit()


func show_result(score: int, passed: bool) -> void:
	_label.text = tr("SHOP_INSPECTOR_RESULT") % score
	_label.modulate = UIStyle.good(Color(0.5, 1.0, 0.5)) if passed else UIStyle.bad(Color(1.0, 0.45, 0.4))


func get_interaction_text() -> String:
	return _label.text if _label else ""


## Ánimo para las animaciones (solo dibujo, Paso 6): anota en su tabla mientras revisa (quieto).
func get_mood() -> StringName:
	return &"inspect" if path.is_empty() and not _leaving else &""
