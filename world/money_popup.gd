class_name MoneyPopup
extends Label3D
## Texto que sube y se desvanece donde pasó algo de dinero ("+$4.96" al vender).

const RISE := 0.9
const SECONDS := 1.3
## Verde de las ventas comunes (la mejor venta del día sale dorada).
const DEFAULT_COLOR := Color(0.45, 1.0, 0.5)

var _age := 0.0
var _rise := RISE


static func spawn(parent: Node, at: Vector3, text: String, color := DEFAULT_COLOR, rise := RISE) -> MoneyPopup:
	if parent == null or not parent.is_inside_tree():
		return null
	var popup := MoneyPopup.new()
	popup.text = text
	popup.modulate = color
	popup.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	popup.no_depth_test = true
	ArtText.apply(popup, ArtText.Size.BUBBLE, 0.0)
	# Borde más grueso: la cifra se lee también sobre la sombrilla naranja o una fachada amarilla.
	popup.outline_size = roundi(popup.outline_size * 1.8)
	# Fase 22 (P-59): con "Menos movimiento" la cifra apenas sube.
	popup._rise = rise * UIStyle.motion_scale()
	popup.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	parent.add_child(popup)
	popup.global_position = at
	# En el modo foto no aparece (como los globos de texto).
	popup.add_to_group(NpcVisuals.BUBBLE_GROUP)
	popup.visible = popup.get_tree().get_nodes_in_group("photo_mode_on").is_empty()
	return popup


func _process(delta: float) -> void:
	_age += delta
	position.y += _rise * delta / SECONDS
	modulate.a = clampf(1.0 - (_age / SECONDS) ** 2, 0.0, 1.0)
	if _age >= SECONDS:
		queue_free()
