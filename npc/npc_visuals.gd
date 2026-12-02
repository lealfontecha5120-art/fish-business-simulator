class_name NpcVisuals
extends RefCounted
## Modelo provisional de una persona: cápsula de color, sombrero según el tipo
## y un globo de texto encima. Lo usan clientes, inspector y ladrón.


## Grupo de los globos de texto de las personas (el modo foto los oculta).
const BUBBLE_GROUP := "npc_bubble"
## El globo de texto va anclado por abajo, justo encima de la cabeza (o del sombrero): las líneas
## crecen hacia arriba y la primera (el pedido) queda a la altura de siempre. BUBBLE_Y es la altura
## por defecto de la base del globo. En la fila de la tienda, el globo de los puestos impares empieza
## encima del globo del vecino de adelante (así no se enciman, D-113).
const BUBBLE_Y := 1.86
## Espacio entre lo más alto de la persona y la base del globo.
const BUBBLE_GAP := 0.07
## Alto de una línea del globo (para no montar un globo sobre el del vecino).
const BUBBLE_LINE := 0.1
## Contorno de los globos de las personas, en píxeles de una letra de 64 (más grueso que el de los
## nombres de objetos: se leen sobre cualquier fondo, D-123).
const BUBBLE_OUTLINE := 20
## Metadato del cuerpo con la altura de la base de su globo.
const META_BUBBLE_Y := &"bubble_y"
## Lo más alto de la persona según su sombrero (metros).
const HAT_TOP := {CustomerType.Hat.NONE: 1.7, CustomerType.Hat.CAP: 1.74, CustomerType.Hat.CHEF: 1.95,
	CustomerType.Hat.SUN_HAT: 1.8, CustomerType.Hat.SCARF: 1.7}
## A menos de esta distancia de la cámara el globo se desvanece (no tapa media pantalla).
const BUBBLE_NEAR := 1.6

const SKIN_TONES: Array[Color] = [Color(0.96, 0.8, 0.69), Color(0.87, 0.67, 0.52), Color(0.74, 0.55, 0.4),
	Color(0.56, 0.39, 0.27), Color(0.42, 0.29, 0.2)]
const HAIR_COLORS: Array[Color] = [Color(0.1, 0.08, 0.07), Color(0.25, 0.16, 0.1), Color(0.45, 0.3, 0.15),
	Color(0.6588, 0.4549, 0.2471), Color(0.549, 0.5804, 0.6118)]
const PANTS_COLORS: Array[Color] = [Color(0.1804, 0.3059, 0.5608), Color(0.2, 0.2196, 0.2471), Color(0.4824, 0.3529, 0.2353),
	Color(0.2902, 0.3137, 0.3451)]


## Agrega cuerpo, colisión, sombrero y globo a `body`. Devuelve el globo (Label3D).
## Si se da `model` (una escena .glb/.tscn, por ejemplo de un pack CC0), se usa en lugar
## de la persona hecha con figuras; el modelo debe medir unos 1.7 m y mirar hacia -Z.
static func build(body: CollisionObject3D, color: Color, hat: int, hat_color: Color, model: PackedScene = null) -> Label3D:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.7
	shape.shape = capsule
	shape.position.y = 0.85
	body.add_child(shape)

	if model:
		var instance := model.instantiate()
		instance.name = "Model"
		body.add_child(instance)
	else:
		var mb := _build_person(body, color)
		match hat:
			CustomerType.Hat.CAP:
				mb.add_cylinder(0.15, 0.07, Vector3(0, 1.69, 0), hat_color)
				mb.add_box(Vector3(0.2, 0.025, 0.14), Vector3(0, 1.66, -0.17), hat_color)
			CustomerType.Hat.CHEF:
				mb.add_cylinder(0.15, 0.3, Vector3(0, 1.8, 0), hat_color)
			CustomerType.Hat.SUN_HAT:
				mb.add_cylinder(0.32, 0.025, Vector3(0, 1.67, 0), hat_color)
				mb.add_cylinder(0.15, 0.12, Vector3(0, 1.73, 0), hat_color)
			CustomerType.Hat.SCARF:
				mb.add_cylinder(0.16, 0.08, Vector3(0, 1.4, 0), hat_color)
		mb.commit_to(body, "BodyMesh").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var top: float = HAT_TOP.get(hat, 1.7) if model == null else 1.8
	body.set_meta(META_BUBBLE_Y, top + BUBBLE_GAP)
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	label.position.y = top + BUBBLE_GAP
	ArtText.apply(label, ArtText.Size.BUBBLE)
	label.outline_size = roundi(BUBBLE_OUTLINE * label.font_size / 64.0)
	label.visibility_range_begin = BUBBLE_NEAR
	label.visibility_range_begin_margin = 0.4
	label.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	label.no_depth_test = true
	label.add_to_group(BUBBLE_GROUP)
	# Si se crea durante el modo foto, nace oculto.
	label.visible = not body.get_tree().get_nodes_in_group("photo_mode_on").size() > 0 if body.is_inside_tree() else true
	body.add_child(label)
	return label


## Sombra de la persona: una sola figura simple que solo proyecta sombra. Las piezas que se ven
## (cuerpo, brazos y piernas) no proyectan: así una persona cuesta 1 llamada de dibujo por corte
## de sombra en vez de 5 (con 4 cortes en calidad Media, D-109).
static func _add_shadow(body: Node3D) -> void:
	var shadow := MeshInstance3D.new()
	shadow.name = "Shadow"
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.2
	capsule.height = 1.7
	capsule.radial_segments = 8
	capsule.rings = 2
	shadow.mesh = capsule
	shadow.position.y = 0.85
	shadow.scale = Vector3(1.0, 1.0, 0.7)
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	body.add_child(shadow)


## Persona de figuras simples (estilo bajo en polígonos): piernas, cuerpo, brazos y cabeza.
## Cada una sale con piel, pelo y pantalón al azar. Brazos y piernas se mueven al caminar.
## Para dibujar rápido, cada parte es una sola malla: cuerpo, 2 brazos y 2 piernas.
## Devuelve la malla del cuerpo sin terminar, para agregarle sombrero o delantal.
static func _build_person(body: Node3D, shirt: Color, turn_with_movement := true, boots := Color(0, 0, 0, 0)) -> MeshBuilder:
	var skin: Color = SKIN_TONES.pick_random()
	var hair: Color = HAIR_COLORS.pick_random()
	var pants: Color = PANTS_COLORS.pick_random()
	var shoes := Color(0.2, 0.2196, 0.2471)
	for side in [-1, 1]:
		var hip := Node3D.new()
		hip.name = "LegL" if side < 0 else "LegR"
		hip.position = Vector3(0.09 * side, 0.8, 0)
		body.add_child(hip)
		var leg := MeshBuilder.new()
		leg.add_capsule(0.075, 0.78, Vector3(0, -0.39, 0), pants)
		leg.add_box(Vector3(0.12, 0.07, 0.22), Vector3(0, -0.77, -0.04), shoes)
		if boots.a > 0.0:
			leg.add_box(Vector3(0.14, 0.26, 0.2), Vector3(0, -0.66, -0.02), boots)
		leg.commit_to(hip).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var shoulder := Node3D.new()
		shoulder.name = "ArmL" if side < 0 else "ArmR"
		shoulder.position = Vector3(0.24 * side, 1.36, 0)
		body.add_child(shoulder)
		var arm := MeshBuilder.new()
		arm.add_capsule(0.055, 0.5, Vector3(0, -0.24, 0), shirt)
		arm.add_sphere(0.055, Vector3(0, -0.5, 0), skin)
		arm.commit_to(shoulder).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mb := MeshBuilder.new()
	mb.add_capsule(0.2, 0.68, Vector3(0, 1.1, 0), shirt, Vector3(1.0, 1.0, 0.75))
	mb.add_sphere(0.13, Vector3(0, 1.56, 0), skin)
	mb.add_sphere(0.135, Vector3(0, 1.6, 0.02), hair, Vector3(1.0, 0.7, 1.0))
	for side in [-1, 1]:
		mb.add_sphere(0.018, Vector3(0.045 * side, 1.58, -0.12), Color(0.08, 0.08, 0.1), Vector3.ONE, 6, 3)
	_add_shadow(body)
	var animator := NpcAnimator.new()
	animator.name = "Animator"
	animator.turn_with_movement = turn_with_movement
	body.add_child(animator)
	return mb


## Vendedor de fondo (quieto): persona con camisa de color al azar.
static func build_vendor(parent: Node3D) -> void:
	var shirts: Array[Color] = [Color(0.7098, 0.3294, 0.2275), Color(0.1176, 0.6157, 0.7098), Color(0.9608, 0.7725, 0.2588), Color(0.5176, 0.7529, 0.3843)]
	_build_person(parent, shirts.pick_random(), false).commit_to(parent, "BodyMesh").cast_shadow = \
		GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Modelo del jugador: pescadero con camisa blanca, delantal azul, botas y gorra.
## No gira solo (el jugador gira con el ratón); brazos y piernas se mueven al caminar.
static func build_fishmonger(parent: Node3D) -> void:
	var blue := Color(0.1804, 0.3059, 0.5608)
	var mb := _build_person(parent, Color(0.9569, 0.9373, 0.902), false, Color(0.9608, 0.7725, 0.2588))
	mb.add_box(Vector3(0.36, 0.62, 0.04), Vector3(0, 1.02, -0.17), blue)
	mb.add_cylinder(0.15, 0.07, Vector3(0, 1.69, 0), blue)
	mb.add_box(Vector3(0.2, 0.025, 0.14), Vector3(0, 1.66, -0.17), blue)
	mb.commit_to(parent, "BodyMesh").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Hace que un objeto quede "en las manos" de una persona (sin física ni colisión).
static func hold_item(holder: Node3D, item: PickableItem) -> void:
	item.is_held = false
	item.freeze = true
	item.collision_layer = 0
	if item.get_parent():
		item.reparent(holder)
	else:
		holder.add_child(item)
	item.position = Vector3(0.3, 0.95, -0.25)
	item.rotation = Vector3.ZERO


## Suelta un objeto al suelo para que el jugador lo pueda recoger.
static func drop_item(holder: Node3D, item: PickableItem) -> void:
	var world := holder.get_parent()
	item.reparent(world)
	item.collision_layer = 4
	item.freeze = false
	item.gravity_scale = 1.0
	item.linear_velocity = Vector3(0, 1.5, 0)
