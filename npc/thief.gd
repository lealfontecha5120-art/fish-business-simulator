class_name Thief
extends AnimatableBody3D
## Ladrón (evento). Se acerca a la carretilla, roba un pescado y sale corriendo.
## El jugador lo puede atrapar mirándolo y pulsando E antes de que escape.

enum State { APPROACHING, STEALING, FLEEING, LEAVING }

const STEAL_SECONDS := 1.2

var cart: FishCart
var target := Vector3.ZERO
## Dirección en X hacia donde huye.
var flee_direction := 1.0
var street_half_length := 40.0
var walk_speed := 1.6
var state: State = State.APPROACHING
var stolen: FishItem = null

var _timer := 0.0
var _label: Label3D


func _ready() -> void:
	sync_to_physics = false
	collision_layer = 8
	collision_mask = 0
	_label = NpcVisuals.build(self, Color(0.16, 0.16, 0.2), CustomerType.Hat.NONE, Color(0.05, 0.05, 0.05), null, "ladron")


func _physics_process(delta: float) -> void:
	match state:
		State.APPROACHING:
			position = position.move_toward(target, walk_speed * delta)
			if position.distance_to(target) < 0.05:
				state = State.STEALING
				_timer = STEAL_SECONDS
		State.STEALING:
			_timer -= delta
			if _timer <= 0.0:
				steal()
		State.FLEEING:
			position.x += flee_direction * GameState.balance.thief_speed * delta
			if absf(position.x) > street_half_length:
				_escape()
		State.LEAVING:
			position.x += flee_direction * GameState.balance.thief_speed * delta
			if absf(position.x) > street_half_length:
				queue_free()


func steal() -> void:
	Audio.play("whistle", -4.0, 0.0)
	var options: Array[FishItem] = cart.get_fish() if cart else []
	if options.is_empty():
		_label.text = tr("THIEF_NOTHING")
		state = State.LEAVING
		return
	stolen = options[randi() % options.size()]
	cart.remove_fish(stolen)
	NpcVisuals.hold_item(self, stolen)
	_label.text = tr("THIEF_LABEL")
	_label.modulate = Color(1, 0.4, 0.35)
	state = State.FLEEING
	GameState.report(tr("THIEF_STOLE"))


func _escape() -> void:
	GameState.stats["stolen"] += 1
	GameState.report(tr("THIEF_ESCAPED"))
	if stolen:
		stolen.queue_free()
	queue_free()


func get_interaction_text() -> String:
	return tr("PROMPT_CATCH_THIEF") if state == State.FLEEING and stolen else ""


## E: atrapar al ladrón. Suelta el pescado y sale corriendo sin nada.
func interact(_player: Node) -> void:
	if state != State.FLEEING or stolen == null:
		return
	NpcVisuals.drop_item(self, stolen)
	stolen = null
	GameState.change_reputation(0.05)
	GameState.report(tr("THIEF_CAUGHT"))
	_label.text = tr("THIEF_CAUGHT_SHORT")
	state = State.LEAVING

## Ánimo para las animaciones (solo dibujo, Paso 6): corre inclinado cuando huye.
func get_mood() -> StringName:
	return &"run" if state == State.FLEEING else &""
