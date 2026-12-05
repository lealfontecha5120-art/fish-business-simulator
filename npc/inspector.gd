class_name Inspector
extends AnimatableBody3D
## Inspector sanitario (evento). Llega a la carretilla, revisa el pescado y se va.
## Multa si encuentra pescado dañado; felicita si todo está bien.

enum State { ARRIVING, INSPECTING, LEAVING }

const INSPECT_SECONDS := 3.0

var cart: FishCart
var target := Vector3.ZERO
var walk_direction := 1.0
var street_half_length := 40.0
var speed := 1.5
var state: State = State.ARRIVING
var result_key := ""

var _timer := 0.0
var _label: Label3D


func _ready() -> void:
	sync_to_physics = false
	collision_layer = 8
	collision_mask = 0
	_label = NpcVisuals.build(self, Color(0.2, 0.32, 0.6), CustomerType.Hat.CAP, Color(0.12, 0.16, 0.35), null, "inspector")
	_label.text = tr("INSPECTOR_NAME")


func _physics_process(delta: float) -> void:
	match state:
		State.ARRIVING:
			position = position.move_toward(target, speed * delta)
			if position.distance_to(target) < 0.05:
				state = State.INSPECTING
				_timer = INSPECT_SECONDS
				_label.text = tr("INSPECTOR_CHECKING")
		State.INSPECTING:
			_timer -= delta
			if _timer <= 0.0:
				inspect()
		State.LEAVING:
			position.x += walk_direction * speed * delta
			if absf(position.x) > street_half_length:
				queue_free()


## Revisa la carretilla y la tabla. Devuelve la clave del resultado.
func inspect() -> String:
	var b := GameState.balance
	var fish_list: Array[FishItem] = cart.get_fish() if cart else []
	var board := cart.get_node_or_null("CuttingBoard") as CuttingBoard if cart else null
	if board and board.fish:
		fish_list.append(board.fish)
	var bad := fish_list.filter(func(f: FishItem) -> bool: return f.get_quality() == Economy.Quality.BAD).size()
	if bad > 0:
		result_key = "INSPECTION_FAIL"
		# Fase 18: la multa se cobra hasta $0; el aviso dice lo que se cobró y si el resto se perdonó.
		var paid := GameState.charge_fine(b.inspection_fine)
		GameState.change_reputation(b.rep_inspection_fail)
		# Fase 22 (P-78): para que el resumen pueda decir que la reputación bajó por la inspección.
		GameState.stats["inspection_rep"] = float(GameState.stats.get("inspection_rep", 0.0)) - b.rep_inspection_fail
		GameState.report(tr(result_key) % [bad, GameState.fine_text(b.inspection_fine, paid)])
	elif not fish_list.is_empty() and cart.ice_level <= 0.0:
		result_key = "INSPECTION_WARN_ICE"
		GameState.report(tr(result_key))
	else:
		result_key = "INSPECTION_PASS"
		var bonus := 2.0 if GameState.has_tool_flag("inspection_bonus") else 1.0
		GameState.change_reputation(b.rep_inspection_pass * bonus)
		GameState.report(tr(result_key))
	_label.text = tr(result_key + "_SHORT")
	state = State.LEAVING
	return result_key


func get_interaction_text() -> String:
	return tr("INSPECTOR_NAME")

## Ánimo para las animaciones (solo dibujo, Paso 6): anota en su tabla mientras inspecciona.
func get_mood() -> StringName:
	return &"inspect" if state == State.INSPECTING else &""
