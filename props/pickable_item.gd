class_name PickableItem
extends RigidBody3D
## Objeto que el jugador puede agarrar, soltar y lanzar (pescado, caja, hielo...).

## Se emite cuando el jugador lo agarra (la carretilla o la tabla lo sueltan).
signal grabbed

## Clave de traducción del nombre que se muestra (ver translations/textos.csv).
@export var item_name_key := "ITEM_FISH"

var is_held := false


func get_interaction_text() -> String:
	return tr("PROMPT_GRAB") % get_display_name()


## Nombre que se muestra al mirarlo. Las subclases (pescado) lo amplían.
func get_display_name() -> String:
	return tr(item_name_key)


func on_grabbed() -> void:
	is_held = true
	freeze = false
	gravity_scale = 0.0
	sleeping = false
	grabbed.emit()


func on_released() -> void:
	is_held = false
	gravity_scale = 1.0
