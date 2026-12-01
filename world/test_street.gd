extends Node3D
## Calle de pruebas (greybox) de la Fase 1.
## Aquí se prueba el movimiento, la cámara, la interacción y el rendimiento.

@onready var player: Player = $Player
@onready var hud: CanvasLayer = $HUD
@onready var stress_test: StressTest = $StressTest


func _ready() -> void:
	Settings.apply_world_quality()
	hud.bind_player(player)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.show_toast(tr("HUD_WELCOME"), 5.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("stress_test"):
		toggle_stress_test()
	elif event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not get_tree().paused:
		# Si la ventana perdió el ratón (Alt+Tab), un clic lo vuelve a capturar.
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func toggle_stress_test() -> void:
	stress_test.toggle()
	if stress_test.active:
		hud.show_toast(tr("HUD_STRESS_ON") % stress_test.count, 3.0)
	else:
		hud.show_toast(tr("HUD_STRESS_OFF"), 2.0)
