class_name PickableItem
extends RigidBody3D
## Objeto que el jugador puede agarrar, soltar y lanzar (pescado, caja, hielo...).

## Clave de traducción del nombre que se muestra (ver translations/textos.csv).
@export var item_name_key := "ITEM_FISH"

var is_held := false


func get_interaction_text() -> String:
	return tr("PROMPT_GRAB") % tr(item_name_key)


func on_grabbed() -> void:
	is_held = true
	freeze = false
	gravity_scale = 0.0
	sleeping = false


func on_released() -> void:
	is_held = false
	gravity_scale = 1.0
