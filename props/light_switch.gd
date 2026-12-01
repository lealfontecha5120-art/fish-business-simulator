class_name LightSwitch
extends StaticBody3D
## Interruptor de ejemplo: enciende y apaga una luz.
## Sirve para probar los objetos "usables" (que no se agarran).

@export var target_light: Light3D
@export var is_on := true

@onready var _mesh: MeshInstance3D = $Mesh

var _on_material := StandardMaterial3D.new()
var _off_material := StandardMaterial3D.new()


func _ready() -> void:
	_on_material.albedo_color = Color(1.0, 0.85, 0.3)
	_on_material.emission_enabled = true
	_on_material.emission = Color(1.0, 0.8, 0.3)
	_off_material.albedo_color = Color(0.3, 0.3, 0.3)
	_refresh()


func get_interaction_text() -> String:
	return tr("PROMPT_SWITCH_OFF") if is_on else tr("PROMPT_SWITCH_ON")


func interact(_player: Node) -> void:
	is_on = not is_on
	_refresh()


func _refresh() -> void:
	if target_light:
		target_light.visible = is_on
	if _mesh:
		_mesh.material_override = _on_material if is_on else _off_material
