class_name NpcVisuals
extends RefCounted
## Personas del juego (clientes, empleados, inspector, ladrón, vendedores y el pescadero del
## jugador), hechas en el proyecto con figuras simples en estilo bajo en polígonos.
## Cada persona es **una sola malla con esqueleto** (piernas, brazos, antebrazos, pecho y cabeza
## se mueven con huesos): cuesta una llamada de dibujo. La sombra la proyecta una cápsula sencilla
## (la malla con huesos costaba demasiados triángulos en la sombra).
## Cada tipo de cliente tiene su ropa y sus cosas (el turista con morral y cámara, el
## restaurantero con chaqueta de chef, la vecina con bolsa de mercado...), y cada persona sale
## con piel, pelo, peinado, ropa y estatura (1,55 a 1,85 m) al azar. La cápsula de choque no cambia.
## El azar del aspecto es propio (no el del juego): así la gente aparece en los mismos lugares que
## antes con la misma semilla, y las capturas y la medición se pueden comparar.
## (Kenney Mini Characters o los personajes de Quaternius no se pudieron bajar desde el servidor:
## ver la lista de descargas pendientes en docs/fases/FASE_11.md.)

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
## A menos de esta distancia de la cámara el globo se desvanece (no tapa media pantalla).
const BUBBLE_NEAR := 1.6
## Metadato del cuerpo con la altura de la base de su globo.
const META_BUBBLE_Y := &"bubble_y"

const SKIN_TONES: Array[Color] = [Color(0.96, 0.8, 0.69), Color(0.87, 0.67, 0.52), Color(0.74, 0.55, 0.4),
	Color(0.56, 0.39, 0.27), Color(0.42, 0.29, 0.2)]
const HAIR_COLORS: Array[Color] = [Color(0.1, 0.08, 0.07), Color(0.25, 0.16, 0.1), Color(0.45, 0.3, 0.15),
	Color(0.6588, 0.4549, 0.2471), Color(0.549, 0.5804, 0.6118)]
const PANTS_COLORS: Array[Color] = [Color(0.1804, 0.3059, 0.5608), Color(0.2, 0.2196, 0.2471), Color(0.4824, 0.3529, 0.2353),
	Color(0.2902, 0.3137, 0.3451)]
## Telas de faldas y vestidos (de la paleta: coral, lila, azul añil, verde colonial, teja).
const SKIRT_COLORS: Array[Color] = [Color(0.9333, 0.5569, 0.5255), Color(0.7255, 0.6392, 0.8392),
	Color(0.1804, 0.3059, 0.5608), Color(0.1843, 0.4196, 0.3098), Color(0.7098, 0.3294, 0.2275)]
const SHOES := Color(0.2, 0.2196, 0.2471)
## Boca (G4): color, altura y medio ancho (persona de 1,70 m).
const MOUTH := Color(0.42, 0.16, 0.16)
const MOUTH_Y := 1.547
const MOUTH_HALF_WIDTH := 0.026
## Expresiones de la cara (formas de mezcla de la malla): sonrisa, enojo y boca abierta.
const EXPRESSIONS: Array[StringName] = [&"smile", &"frown", &"open"]
const DARK := Color(0.071, 0.129, 0.184)  # azul noche: ojos, gafas, celular
const WHITE := Color(0.9569, 0.9373, 0.902)  # cal blanca

## Azar del aspecto de las personas (separado del azar del juego, con semilla fija).
static var look_rng := _seeded_rng()


static func _seeded_rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 20261
	return r


static func _pick(options: Array) -> Variant:
	return options[look_rng.randi() % options.size()]


## Huesos del esqueleto: nombre, posición de reposo (persona de 1,70 m) y padre.
enum Bone { ROOT, HIPS, CHEST, HEAD, LEG_L, LEG_R, ARM_L, ARM_R, FOREARM_L, FOREARM_R }
const BONE_NAMES: Array[String] = ["Root", "Hips", "Chest", "Head", "LegL", "LegR", "ArmL", "ArmR", "ForearmL", "ForearmR"]
const BONE_POS: Array[Vector3] = [Vector3.ZERO, Vector3(0, 0.82, 0), Vector3(0, 1.1, 0), Vector3(0, 1.45, 0),
	Vector3(-0.09, 0.82, 0), Vector3(0.09, 0.82, 0), Vector3(-0.235, 1.37, 0), Vector3(0.235, 1.37, 0),
	Vector3(-0.235, 1.11, 0), Vector3(0.235, 1.11, 0)]
const BONE_PARENT: Array[int] = [-1, 0, 1, 2, 1, 1, 2, 2, 6, 7]
## Estatura de la persona de base (los modelos se escalan para variar entre 1,55 y 1,85 m).
const BASE_HEIGHT := 1.7


## Agrega cuerpo, colisión, sombrero y globo a `body`. Devuelve el globo (Label3D).
## `style` es el tipo de persona (id del tipo de cliente o "asistente", "aseador", "inspector",
## "domiciliario", "ladron") y decide su ropa y sus cosas.
## Si se da `model` (una escena .glb/.tscn, por ejemplo de un pack CC0), se usa en lugar
## de la persona hecha con figuras; el modelo debe medir unos 1.7 m y mirar hacia -Z.
static func build(body: CollisionObject3D, color: Color, hat: int, hat_color: Color, model: PackedScene = null,
		style := "") -> Label3D:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.7
	shape.shape = capsule
	shape.position.y = 0.85
	body.add_child(shape)

	var top := 1.8
	if model:
		var instance := model.instantiate()
		instance.name = "Model"
		body.add_child(instance)
	else:
		var look := Look.random(style)
		look.shirt = color
		look.hat = hat
		look.hat_color = hat_color
		vary(look, style)
		var person := build_person(body, look)
		top = person.get_meta(&"top", BASE_HEIGHT)
	# El globo va justo encima de lo más alto de la persona (cabeza, gorra o gorro de chef).
	body.set_meta(META_BUBBLE_Y, top + BUBBLE_GAP)

	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	label.position.y = body.get_meta(META_BUBBLE_Y)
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


## Variantes de gorro de cada tipo de cliente (G4): probabilidad de llevarlo y colores (el primero es el del
## tipo). Antes todas las vecinas llevaban la misma pañoleta amarilla y parecían copias.
const HAT_VARIANTS := {
	"habitual": [0.5, [Color(0.95, 0.85, 0.3), Color(0.9569, 0.9373, 0.902), Color(0.7255, 0.6392, 0.8392), Color(0.6196, 0.8353, 0.7216)]],
	"boda": [0.6, [Color(0.98, 0.9, 0.95), Color(0.9059, 0.6471, 0.7216), Color(0.9569, 0.9373, 0.902)]],
	"exigente": [0.5, [Color(0.1, 0.1, 0.1), Color(0.1804, 0.3059, 0.5608), Color(0.2902, 0.3137, 0.3451)]],
	"regateador": [0.7, [Color(0.2, 0.25, 0.5), Color(0.4196, 0.2667, 0.1608), Color(0.2902, 0.3137, 0.3451)]],
	"influencer": [0.6, [Color(0.98, 0.98, 0.98), Color(0.9059, 0.6471, 0.7216), Color(0.9451, 0.8667, 0.698)]],
	"turista": [0.8, [Color(0.98, 0.9, 0.6), Color(0.9569, 0.9373, 0.902), Color(0.9098, 0.7137, 0.3529)]],
}
## Tipos de cliente que pueden llevar la camisa a rayas (G4).
const STRIPES_STYLES: Array[String] = ["habitual", "regateador", "boda", "exigente", "influencer"]


## Cuánto más oscura o más clara puede salir la camisa de un cliente (G4). Poco: con más, la señora del sancocho y
## la influenciadora, o el matrimonio y el exigente, se parecían (revisión de G3 a G8).
const SHADE_DARK := 0.05
const SHADE_LIGHT := 0.06

## Cada persona de un tipo de cliente sale distinta (G4) sin perder lo que dice qué tipo es: la camisa
## sigue siendo del color del tipo (es un color de juego, D-098), pero con un tono un poco más claro u
## oscuro y a veces a rayas; el gorro o la pañoleta a veces no va y cambia de color.
## Los empleados, el inspector, el domiciliario y el ladrón no cambian: llevan uniforme.
static func vary(look: Look, style: String) -> void:
	if not (HAT_VARIANTS.has(style) or style == "restaurantero"):
		return
	var shade := look_rng.randf_range(-SHADE_DARK, SHADE_LIGHT)
	look.shirt = look.shirt.lightened(shade) if shade > 0.0 else look.shirt.darkened(-shade)
	if style in STRIPES_STYLES and look_rng.randf() < 0.35:
		look.extras.append("stripes")
	var variants: Array = HAT_VARIANTS.get(style, [])
	if not variants.is_empty():
		if look_rng.randf() >= float(variants[0]):
			look.hat = CustomerType.Hat.NONE
		else:
			look.hat_color = _pick(variants[1])


## Cómo se ve una persona: colores, ropa, peinado, estatura y las cosas que lleva.
class Look:
	var shirt := Color(0.9333, 0.5569, 0.5255)
	var skin: Color = SKIN_TONES[0]
	var hair: Color = HAIR_COLORS[0]
	var pants: Color = PANTS_COLORS[0]
	var hat := CustomerType.Hat.NONE
	var hat_color := Color.WHITE
	## "short", "long", "bun", "bald", "ponytail", "curly" (rizos) o "braids" (trenzas).
	var hairstyle := "short"
	## "pants", "shorts" o "skirt".
	var lower := "pants"
	var skirt_color: Color = SKIRT_COLORS[0]
	var long_sleeves := false
	## Estatura en metros (1,55 a 1,85).
	var height := BASE_HEIGHT
	## Cosas: "apron", "chef_jacket", "backpack", "camera", "sunglasses", "glasses", "mustache",
	## "market_bag", "folder", "phone", "vest", "clipboard", "helmet", "delivery_box", "hood", "bucket",
	## "boots", "belly" y, desde G4, "collar" (cuello blanco), "print_shirt" (camisa estampada), "suspenders"
	## (tirantes), "tie" (corbata), "necklace" (collar), "badge" (carné), "reflective" (cintas reflectivas) y
	## "stripes" (camisa a rayas).
	var extras: Array = []
	var apron_color := Color(0.1804, 0.3059, 0.5608)
	var boots_color := Color(0.9608, 0.7725, 0.2588)

	## Persona al azar del tipo `style`.
	static func random(style: String) -> Look:
		var l := Look.new()
		l.skin = NpcVisuals._pick(SKIN_TONES)
		l.hair = NpcVisuals._pick(HAIR_COLORS)
		l.pants = NpcVisuals._pick(PANTS_COLORS)
		l.skirt_color = NpcVisuals._pick(SKIRT_COLORS)
		# Sin calvos en general (G4: salían vecinas calvas); solo algunos regateadores.
		l.hairstyle = NpcVisuals._pick(["short", "short", "long", "bun", "ponytail", "curly", "braids"])
		l.long_sleeves = NpcVisuals.look_rng.randf() < 0.3
		l.height = NpcVisuals.look_rng.randf_range(1.58, 1.82)
		match style:
			"habitual":
				# Vecina o vecino del barrio que viene por su pescado: bolsa de mercado.
				l.lower = "skirt" if NpcVisuals.look_rng.randf() < 0.6 else "pants"
				if l.lower == "skirt":
					l.hairstyle = NpcVisuals._pick(["long", "bun", "ponytail"])
				l.extras = ["market_bag", "collar"]
			"restaurantero":
				l.extras = ["chef_jacket", "apron"]
				l.apron_color = WHITE
				l.pants = Color(0.2, 0.2196, 0.2471)
				l.long_sleeves = true
				l.hairstyle = "short"
			"sancocho":
				# Señora que viene por el pescado del sancocho: delantal de cocina terracota (la vecina habitual
				# trae bolsa de mercado).
				l.lower = "skirt"
				l.hairstyle = NpcVisuals._pick(["bun", "long"])
				l.extras = ["apron"]
				l.apron_color = Color(0.7098, 0.3294, 0.2275)
			"chef":
				# Chef de restaurante: chaqueta negra (el color del tipo, en los datos) con botones claros y
				# delantal blanco; el restaurantero va todo de blanco.
				l.extras = ["chef_jacket", "apron"]
				l.apron_color = WHITE
				l.pants = Color(0.2, 0.2196, 0.2471)
				l.long_sleeves = true
				l.hairstyle = "short"
			"semanal":
				# El mercado de la semana: bolsa de mercado, pantalón y manga larga (sombrero en los datos).
				l.lower = "pants"
				l.extras = ["market_bag"]
				l.long_sleeves = true
			"turista":
				l.lower = "shorts"
				l.extras = ["backpack", "camera", "sunglasses", "print_shirt"]
			"regateador":
				l.extras = ["mustache", "belly", "suspenders"] if NpcVisuals.look_rng.randf() < 0.7 else ["belly", "suspenders"]
				l.hairstyle = NpcVisuals._pick(["short", "bald"])
			"exigente":
				l.extras = ["glasses", "tie"]
				l.long_sleeves = true
			"boda":
				l.lower = "skirt"
				l.hairstyle = NpcVisuals._pick(["bun", "long"])
				l.extras = ["folder", "bouquet", "necklace"]
			"influencer":
				l.lower = NpcVisuals._pick(["shorts", "skirt", "pants"])
				l.hairstyle = NpcVisuals._pick(["long", "ponytail"])
				l.extras = ["phone", "sunglasses"]
			"asistente":
				# Delantal verde y botas negras (el del pescadero es azul y el del aseador, turquesa).
				l.extras = ["apron", "boots"]
				l.apron_color = Color(0.1843, 0.4196, 0.3098)
				l.boots_color = Color(0.2, 0.2196, 0.2471)
			"aseador":
				l.extras = ["apron", "boots", "bucket"]
				l.apron_color = Color(0.1176, 0.6157, 0.7098)
			"inspector":
				l.extras = ["vest", "clipboard", "glasses", "badge"]
				l.long_sleeves = true
			"domiciliario":
				l.extras = ["helmet", "delivery_box", "reflective"]
				l.long_sleeves = true
			"ladron":
				l.extras = ["hood"]
				l.long_sleeves = true
				l.pants = Color(0.2, 0.2196, 0.2471)
		if cold_here():
			winterize(l)
		return l

	## Fase 21 (P-44): en Noruega (el puerto del primer acto y la finca) hace frío: nadie va en pantaloneta ni con
	## gafas de sol junto a las montañas nevadas.
	static func cold_here() -> bool:
		return GameState.current_region() == "norway" or GameState.is_plant()

	static func winterize(l: Look) -> void:
		l.long_sleeves = true
		if l.lower == "shorts":
			l.lower = "pants"
		l.extras = l.extras.filter(func(e: String) -> bool: return e not in ["sunglasses", "print_shirt"])


## Arma la persona dentro de `parent`: un nodo "Model" (escalado a su estatura) con el esqueleto y
## la malla. Devuelve el nodo Model (con el metadato "top": altura de la cabeza o del gorro).
static func build_person(parent: Node3D, look: Look, turn_with_movement := true) -> Node3D:
	var model := Node3D.new()
	model.name = "Model"
	var s := look.height / BASE_HEIGHT
	model.scale = Vector3.ONE * s
	parent.add_child(model)
	var skel := _skeleton()
	model.add_child(skel)
	var mb := MeshBuilder.new()
	var top := _add_body(mb, look)
	top = maxf(top, _add_hat(mb, look))
	_add_extras(mb, look)
	var mi := MeshInstance3D.new()
	mi.name = "BodyMesh"
	# Una sola malla y un solo material, con las expresiones de la cara como formas de mezcla (G4).
	mi.mesh = mb.commit_with_shapes({&"smile": _smile, &"frown": _frown, &"open": _open})
	skel.add_child(mi)
	mi.skeleton = NodePath("..")
	mi.skin = skel.create_skin_from_rest_transforms()
	# La sombra la proyecta una cápsula sencilla que no se ve (D-109): cuesta una llamada por corte
	# de sombra, igual que la malla, pero con muchos menos triángulos.
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	# Lejos no proyecta sombra (G3: hasta dónde, según la calidad).
	Settings.follow_person_shadow(shadow)
	model.add_child(shadow)
	model.set_meta(&"top", top * s)
	# Lo que lleva en las manos (el animador lo usa para no ponerle la bolsa encima de otra cosa).
	model.set_meta(&"extras", look.extras.duplicate())
	var animator := NpcAnimator.new()
	animator.name = "Animator"
	animator.turn_with_movement = turn_with_movement
	parent.add_child(animator)
	return model


static func _skeleton() -> Skeleton3D:
	var skel := Skeleton3D.new()
	skel.name = "Skeleton"
	for i in BONE_NAMES.size():
		skel.add_bone(BONE_NAMES[i])
	for i in BONE_NAMES.size():
		skel.set_bone_parent(i, BONE_PARENT[i])
		var parent_pos := BONE_POS[BONE_PARENT[i]] if BONE_PARENT[i] >= 0 else Vector3.ZERO
		skel.set_bone_rest(i, Transform3D(Basis.IDENTITY, BONE_POS[i] - parent_pos))
	skel.reset_bone_poses()
	return skel


## Cuerpo: piernas (o falda), cadera, tronco, brazos y manos, cuello, cabeza, cara y pelo.
## Devuelve la altura de la cabeza (o del pelo recogido).
static func _add_body(mb: MeshBuilder, l: Look) -> float:
	var belly := "belly" in l.extras
	var boots := "boots" in l.extras
	for side: float in [-1.0, 1.0]:
		var x := 0.09 * side
		mb.bone = Bone.LEG_L if side < 0 else Bone.LEG_R
		match l.lower:
			"shorts":
				mb.add_capsule(0.075, 0.34, Vector3(x, 0.66, 0), l.pants)
				mb.add_capsule(0.06, 0.5, Vector3(x, 0.3, 0), l.skin)
			"skirt":
				mb.add_capsule(0.058, 0.56, Vector3(x, 0.3, 0), l.skin)
			_:
				mb.add_capsule(0.072, 0.8, Vector3(x, 0.42, 0), l.pants)
		if boots:
			mb.add_cone(0.075, 0.085, 0.3, Vector3(x, 0.17, 0), l.boots_color)
		_add_shoe(mb, x, l)
	mb.bone = Bone.HIPS
	if l.lower == "skirt":
		mb.add_cone(0.17, 0.27, 0.48, Vector3(0, 0.6, 0), l.skirt_color)
	else:
		mb.add_sphere(1.0, Vector3(0, 0.84, 0), l.pants, Vector3(0.19, 0.11, 0.13), 10, 5)
		# Correa (G4): separa la camisa del pantalón.
		if not belly and not "apron" in l.extras:
			mb.add_cylinder(0.185, 0.03, Vector3(0, 0.915, 0), l.pants.darkened(0.45), Vector3.ZERO, Vector3(1.0, 1.0, 0.7))
	# Tronco: pecho y barriga (más grande en el regateador).
	mb.bone = Bone.CHEST
	var waist := 1.12 if belly else 1.0
	mb.add_capsule(0.195, 0.6, Vector3(0, 1.12, 0), l.shirt, Vector3(waist, 1.0, 0.72 * waist))
	if belly:
		mb.add_sphere(1.0, Vector3(0, 1.0, -0.04), l.shirt, Vector3(0.21, 0.19, 0.18), 10, 5)
	# Cuello del vestido o de la camisa.
	mb.add_cylinder(0.075, 0.06, Vector3(0, 1.42, 0), l.shirt)
	for side: float in [-1.0, 1.0]:
		var x := 0.235 * side
		mb.bone = Bone.ARM_L if side < 0 else Bone.ARM_R
		mb.add_sphere(0.065, Vector3(x * 0.93, 1.37, 0), l.shirt, Vector3.ONE, 8, 4)
		mb.add_capsule(0.052, 0.3, Vector3(x, 1.24, 0), l.shirt)
		mb.bone = Bone.FOREARM_L if side < 0 else Bone.FOREARM_R
		mb.add_capsule(0.046, 0.27, Vector3(x, 0.99, 0), l.shirt if l.long_sleeves else l.skin)
		if l.long_sleeves:
			# Puño de la manga (un poco más oscuro).
			mb.add_cylinder(0.05, 0.025, Vector3(x, 0.87, 0), l.shirt.darkened(0.12))
		_add_hand(mb, Vector3(x, 0.855, -0.005), side, l.skin)
	# Cabeza: cuello, cara, nariz, orejas, ojos, cejas, boca y pelo.
	mb.bone = Bone.HEAD
	mb.add_cylinder(0.048, 0.1, Vector3(0, 1.47, 0), l.skin)
	mb.add_sphere(1.0, Vector3(0, 1.585, 0), l.skin, Vector3(0.118, 0.132, 0.12), 12, 6)
	mb.add_sphere(0.022, Vector3(0, 1.57, -0.12), l.skin.darkened(0.08), Vector3(0.9, 1.0, 1.0), 6, 3)
	for side: float in [-1.0, 1.0]:
		mb.add_sphere(0.017, Vector3(0.043 * side, 1.6, -0.108), DARK, Vector3.ONE, 6, 3)
		# Orejas (G4).
		mb.add_sphere(1.0, Vector3(0.116 * side, 1.585, 0.004), l.skin.darkened(0.04), Vector3(0.016, 0.03, 0.022), 8, 4)
	_add_face(mb, l)
	var top := 1.73
	# Con gorra, gorro o sombrero el pelo queda debajo (antes lo atravesaba): solo se ve atrás.
	if l.hat in [CustomerType.Hat.CAP, CustomerType.Hat.CHEF, CustomerType.Hat.SUN_HAT] and l.hairstyle != "bald":
		mb.add_sphere(1.0, Vector3(0, 1.6, 0.03), l.hair, Vector3(0.124, 0.07, 0.11), 10, 5)
		if l.hairstyle in ["long", "braids"]:
			mb.add_box(Vector3(0.23, 0.3, 0.07), Vector3(0, 1.48, 0.085), l.hair)
		elif l.hairstyle == "ponytail":
			mb.add_capsule(0.04, 0.26, Vector3(0, 1.53, 0.14), l.hair, Vector3(1.0, 1.0, 1.0))
		return top
	_add_hair(mb, l)
	match l.hairstyle:
		"bald":
			top = 1.72
		"bun":
			top = 1.77
		"curly":
			top = 1.76
	return top


## Mano (G4): palma, cuatro dedos juntos un poco doblados y el pulgar al frente. En reposo la palma mira
## hacia la pierna. `wrist` es la muñeca y `side` -1 la izquierda, 1 la derecha.
static func _add_hand(mb: MeshBuilder, wrist: Vector3, side: float, skin: Color) -> void:
	# Palma (delgada de lado: mira hacia el cuerpo).
	mb.add_sphere(1.0, wrist + Vector3(0, -0.032, -0.004), skin, Vector3(0.021, 0.042, 0.038), 8, 4)
	# Dedos: cuatro cápsulas delgadas una al lado de la otra, apenas doblados hacia el cuerpo.
	for k in 4:
		var z := -0.024 + k * 0.0155
		var length := 0.048 - absf(k - 1.4) * 0.006
		mb.add_capsule_rotated(0.0072, length, wrist + Vector3(-0.003 * side, -0.083 + absf(k - 1.4) * 0.004, z),
			skin, Vector3(0, 0, 0.18 * side))
	# Pulgar: sale del frente de la palma, hacia adelante y abajo.
	mb.add_capsule_rotated(0.0085, 0.046, wrist + Vector3(-0.008 * side, -0.045, -0.036), skin,
		Vector3(0.75, 0, 0.35 * side))


## Zapato (G4): suela oscura y capellada redondeada, del largo del pie. Con botas, solo la suela y la
## punta (la bota cubre el resto).
static func _add_shoe(mb: MeshBuilder, x: float, l: Look) -> void:
	var color := SHOES
	if l.lower == "shorts":
		color = WHITE.darkened(0.08)  # tenis claros con pantaloneta
	elif l.lower == "skirt":
		color = l.skirt_color.darkened(0.45)
	if "boots" in l.extras:
		color = l.boots_color.darkened(0.15)
	mb.add_box(Vector3(0.088, 0.022, 0.2), Vector3(x, 0.011, -0.035), SHOES.darkened(0.3))
	mb.add_sphere(1.0, Vector3(x, 0.035, -0.055), color, Vector3(0.046, 0.034, 0.1), 10, 5)
	mb.add_sphere(1.0, Vector3(x, 0.05, 0.02), color, Vector3(0.045, 0.045, 0.06), 8, 4)


## Cara (G4): cejas y boca, marcadas para las expresiones (formas de mezcla "smile", "frown" y "open").
static func _add_face(mb: MeshBuilder, l: Look) -> void:
	var brow := l.hair.darkened(0.25) if l.hairstyle != "bald" else l.hair.darkened(0.1)
	mb.mark_begin("brows")
	for side: float in [-1.0, 1.0]:
		mb.add_box(Vector3(0.036, 0.0085, 0.009), Vector3(0.044 * side, 1.629, -0.111), brow, Vector3(0, 0, -0.12 * side))
	mb.mark_end("brows")
	# Boca: una tira de 7 puntos sobre la cara (de derecha a izquierda, así mira hacia afuera).
	var tops := PackedVector3Array()
	var bottoms := PackedVector3Array()
	for i in 7:
		var x := MOUTH_HALF_WIDTH - 2.0 * MOUTH_HALF_WIDTH * i / 6.0
		var z := _face_z(x, MOUTH_Y) - 0.003
		tops.append(Vector3(x, MOUTH_Y + 0.0042, z))
		bottoms.append(Vector3(x, MOUTH_Y - 0.0042, z))
	mb.mark_begin("mouth")
	mb.add_strip(tops, bottoms, MOUTH, MOUTH)
	mb.mark_end("mouth")


## Dónde está la superficie de la cara (z, hacia adelante es negativo) en el punto (x, y) de la cabeza.
static func _face_z(x: float, y: float) -> float:
	var dx := x / 0.118
	var dy := (y - 1.585) / 0.132
	return -0.12 * sqrt(maxf(1.0 - dx * dx - dy * dy, 0.0))


## Pelo (G4): un casquete que deja ver la frente y las cejas, y la forma de cada peinado.
static func _add_hair(mb: MeshBuilder, l: Look) -> void:
	var cap := Vector3(0.127, 0.075, 0.127)
	match l.hairstyle:
		"bald":
			# Calvo: solo la franja de pelo de atrás (de lado parecía una mancha).
			mb.add_sphere(1.0, Vector3(0, 1.575, 0.035), l.hair, Vector3(0.121, 0.045, 0.1), 10, 5)
			return
		"curly":
			# Rizos: bolitas sobre la cabeza y atrás (el casquete, más pequeño, queda debajo).
			mb.add_sphere(1.0, Vector3(0, 1.655, 0.014), l.hair, Vector3(0.124, 0.07, 0.124), 10, 5)
			var curls := [Vector3(0, 1.73, 0.0), Vector3(0.06, 1.715, -0.045), Vector3(-0.06, 1.715, -0.045),
				Vector3(0.085, 1.69, 0.03), Vector3(-0.085, 1.69, 0.03), Vector3(0.0, 1.705, 0.07),
				Vector3(0.05, 1.65, 0.09), Vector3(-0.05, 1.65, 0.09), Vector3(0.0, 1.73, -0.06)]
			for c: Vector3 in curls:
				mb.add_sphere(0.045, c, l.hair, Vector3.ONE, 8, 4)
			return
	mb.add_sphere(1.0, Vector3(0, 1.658, 0.012), l.hair, cap, 12, 6)
	match l.hairstyle:
		"long":
			mb.add_box(Vector3(0.23, 0.3, 0.07), Vector3(0, 1.48, 0.085), l.hair)
			for side: float in [-1.0, 1.0]:
				mb.add_capsule(0.032, 0.22, Vector3(0.108 * side, 1.535, 0.035), l.hair)
		"bun":
			mb.add_sphere(0.06, Vector3(0, 1.705, 0.085), l.hair, Vector3.ONE, 8, 4)
		"ponytail":
			mb.add_capsule(0.04, 0.26, Vector3(0, 1.53, 0.14), l.hair, Vector3(1.0, 1.0, 1.0))
			mb.add_cylinder(0.043, 0.02, Vector3(0, 1.645, 0.13), l.shirt.darkened(0.1))
		"braids":
			# Dos trenzas atrás, cada una de bolitas.
			for side: float in [-1.0, 1.0]:
				for k in 5:
					mb.add_sphere(0.028, Vector3(0.06 * side, 1.58 - k * 0.05, 0.11), l.hair, Vector3.ONE, 6, 3)
		_:
			# Corto: patillas junto a las orejas.
			for side: float in [-1.0, 1.0]:
				mb.add_box(Vector3(0.014, 0.045, 0.03), Vector3(0.114 * side, 1.605, -0.006), l.hair)


## Gorra, gorro de chef, sombrero o pañoleta. Devuelve la altura de lo más alto.
static func _add_hat(mb: MeshBuilder, l: Look) -> float:
	mb.bone = Bone.HEAD
	match l.hat:
		CustomerType.Hat.CAP:
			# Un poco más arriba que antes (G4): se ven las cejas.
			mb.add_sphere(1.0, Vector3(0, 1.672, 0.005), l.hat_color, Vector3(0.13, 0.075, 0.13), 10, 5)
			mb.add_box(Vector3(0.19, 0.02, 0.13), Vector3(0, 1.66, -0.165), l.hat_color)
			return 1.75
		CustomerType.Hat.CHEF:
			mb.add_cylinder(0.12, 0.08, Vector3(0, 1.68, 0), l.hat_color)
			mb.add_sphere(1.0, Vector3(0, 1.82, 0), l.hat_color, Vector3(0.15, 0.13, 0.15), 10, 5)
			return 1.95
		CustomerType.Hat.SUN_HAT:
			mb.add_cylinder(0.3, 0.02, Vector3(0, 1.67, 0), l.hat_color)
			mb.add_cylinder(0.13, 0.11, Vector3(0, 1.73, 0), l.hat_color)
			mb.add_cylinder(0.135, 0.025, Vector3(0, 1.69, 0), l.hat_color.darkened(0.35))
			return 1.79
		CustomerType.Hat.SCARF:
			# Pañoleta al cuello.
			mb.bone = Bone.CHEST
			mb.add_cylinder(0.11, 0.07, Vector3(0, 1.41, 0), l.hat_color)
			mb.add_prism(Vector3(0.14, 0.12, 0.02), Vector3(0, 1.33, -0.13), l.hat_color, Vector3(PI, 0, 0))
	return 0.0


## Ropa y cosas que distinguen a cada tipo de persona.
static func _add_extras(mb: MeshBuilder, l: Look) -> void:
	for e in l.extras:
		match e:
			"apron":
				# Peto pegado al pecho (no en el chef: lleva el delantal solo de la cintura abajo)
				# y la falda del delantal por delante de las piernas.
				if not "chef_jacket" in l.extras:
					mb.bone = Bone.CHEST
					mb.add_box(Vector3(0.2, 0.3, 0.015), Vector3(0, 1.17, -0.143), l.apron_color)
					for side: float in [-1.0, 1.0]:
						mb.add_box(Vector3(0.025, 0.14, 0.012), Vector3(0.085 * side, 1.37, -0.115), l.apron_color, Vector3(0.5, 0, 0))
				mb.bone = Bone.HIPS
				# Cinta delgada a la cintura (al frente) y la falda un poco abierta abajo.
				mb.add_box(Vector3(0.34, 0.025, 0.015), Vector3(0, 0.86, -0.142), l.apron_color.darkened(0.15))
				mb.add_box(Vector3(0.33, 0.44, 0.012), Vector3(0, 0.64, -0.15), l.apron_color, Vector3(-0.08, 0, 0))
			"chef_jacket":
				mb.bone = Bone.CHEST
				# Botones oscuros en la chaqueta blanca y claros en la negra.
				var button := WHITE if l.shirt.get_luminance() < 0.5 else Color(0.2, 0.2196, 0.2471)
				for k in 3:
					for side: float in [-1.0, 1.0]:
						mb.add_sphere(0.012, Vector3(0.05 * side, 1.3 - k * 0.09, -0.145), button, Vector3.ONE, 6, 3)
			"backpack":
				mb.bone = Bone.CHEST
				mb.add_box(Vector3(0.28, 0.36, 0.14), Vector3(0, 1.17, 0.19), Color(0.7098, 0.3294, 0.2275))
				mb.add_box(Vector3(0.22, 0.12, 0.05), Vector3(0, 1.06, 0.27), Color(0.6588, 0.4549, 0.2471))
			"camera":
				mb.bone = Bone.CHEST
				mb.add_box(Vector3(0.12, 0.08, 0.06), Vector3(0, 1.2, -0.17), DARK)
				mb.add_cylinder(0.025, 0.04, Vector3(0, 1.2, -0.21), Color(0.549, 0.5804, 0.6118), Vector3(PI * 0.5, 0, 0))
			"sunglasses", "glasses":
				mb.bone = Bone.HEAD
				var lens := DARK if e == "sunglasses" else Color(0.5569, 0.7725, 0.902)
				for side: float in [-1.0, 1.0]:
					mb.add_box(Vector3(0.055, 0.035, 0.012), Vector3(0.045 * side, 1.6, -0.132), lens)
				mb.add_box(Vector3(0.16, 0.012, 0.012), Vector3(0, 1.612, -0.134), DARK)
			"mustache":
				mb.bone = Bone.HEAD
				# Entre la nariz y la boca (G4: la boca está en 1,547).
				mb.add_box(Vector3(0.07, 0.016, 0.02), Vector3(0, 1.5605, -0.121), l.hair.darkened(0.2))
			"market_bag":
				# Bolsa de mercado (de fique) colgada de la mano derecha.
				mb.bone = Bone.FOREARM_R
				mb.add_cone(0.11, 0.09, 0.22, Vector3(0.26, 0.7, 0), Color(0.6588, 0.4549, 0.2471))
				mb.add_box(Vector3(0.012, 0.12, 0.012), Vector3(0.26, 0.85, 0), Color(0.4196, 0.2667, 0.1608))
			"folder":
				mb.bone = Bone.FOREARM_L
				mb.add_box(Vector3(0.03, 0.26, 0.2), Vector3(-0.27, 0.86, -0.04), Color(0.9333, 0.5569, 0.5255))
			"phone":
				mb.bone = Bone.FOREARM_R
				mb.add_box(Vector3(0.02, 0.13, 0.07), Vector3(0.26, 0.86, -0.06), DARK)
			"vest":
				mb.bone = Bone.CHEST
				mb.add_capsule(0.2, 0.5, Vector3(0, 1.16, 0), Color(0.9608, 0.7725, 0.2588), Vector3(1.04, 1.0, 0.76))
			"clipboard":
				# Tabla con la hoja mirando al frente: al subir el antebrazo para anotar queda acostada
				# delante del pecho, con la hoja hacia arriba.
				mb.bone = Bone.FOREARM_L
				mb.add_box(Vector3(0.18, 0.26, 0.02), Vector3(-0.29, 0.86, -0.07), Color(0.6588, 0.4549, 0.2471))
				mb.add_box(Vector3(0.14, 0.2, 0.024), Vector3(-0.29, 0.85, -0.072), WHITE)
			"helmet":
				mb.bone = Bone.HEAD
				mb.add_sphere(1.0, Vector3(0, 1.67, 0.01), Color(0.9490, 0.5490, 0.1569), Vector3(0.145, 0.12, 0.15), 12, 6)
			"delivery_box":
				mb.bone = Bone.CHEST
				mb.add_box(Vector3(0.38, 0.38, 0.3), Vector3(0, 1.2, 0.27), Color(0.9490, 0.5490, 0.1569))
				mb.add_box(Vector3(0.39, 0.06, 0.31), Vector3(0, 1.28, 0.27), WHITE)
			"hood":
				mb.bone = Bone.HEAD
				mb.add_sphere(1.0, Vector3(0, 1.62, 0.05), l.shirt, Vector3(0.145, 0.145, 0.15), 12, 6)
			"bouquet":
				# Ramo de flores en la mano y una flor en el pelo (organizadora de bodas).
				mb.bone = Bone.FOREARM_R
				var flowers: Array[Color] = [Color(0.9333, 0.5569, 0.5255), Color(0.9059, 0.6471, 0.7216), WHITE]
				for i in 5:
					var a := TAU * i / 5.0
					mb.add_sphere(0.035, Vector3(0.27 + cos(a) * 0.04, 0.88 + sin(a) * 0.03, -0.06), flowers[i % 3], Vector3.ONE, 6, 3)
				mb.add_cylinder(0.012, 0.16, Vector3(0.27, 0.8, -0.06), Color(0.3098, 0.6039, 0.2902))
				mb.bone = Bone.HEAD
				mb.add_sphere(0.03, Vector3(0.1, 1.66, 0.02), flowers[0], Vector3.ONE, 6, 3)
			"bucket":
				# El balde lo pone el animador: en la mano al caminar y en el piso al trapear.
				pass
			"stripes":
				# Camisa a rayas (G4): tres franjas de un tono más claro alrededor del pecho, en la parte recta
				# del tronco (ahí la camisa es un cilindro: las franjas no flotan ni se hunden).
				mb.bone = Bone.CHEST
				var waist := 1.12 if "belly" in l.extras else 1.0
				for k in 3:
					mb.add_cylinder(0.198, 0.035, Vector3(0, 1.05 + k * 0.075, 0), l.shirt.lightened(0.38), Vector3.ZERO,
						Vector3(waist, 1.0, 0.72 * waist))
			"collar":
				# Cuello blanco de la blusa o la camisa (G4): dos puntas hacia abajo, pegadas al pecho.
				mb.bone = Bone.CHEST
				_add_collar(mb)
			"print_shirt":
				# Camisa estampada de turista (G4): flores de colores adelante y atrás.
				mb.bone = Bone.CHEST
				# Flores de dos colores repartidas en filas, planas sobre la tela (de lejos se lee "estampado").
				var prints: Array[Color] = [Color(0.9608, 0.7725, 0.2588), WHITE]
				for row in 4:
					for col in 3:
						var x := (col - 1) * 0.09 + (0.045 if row % 2 == 1 else 0.0)
						var y := 0.98 + row * 0.1
						var depth := _torso_depth(x, y)
						for front: float in [-1.0, 1.0]:
							mb.add_sphere(0.026, Vector3(x, y, front * depth), prints[(row + col) % 2], Vector3(1.0, 1.0, 0.25), 6, 3)
			"suspenders":
				# Tirantes sobre la camisa (G4).
				mb.bone = Bone.CHEST
				for side: float in [-1.0, 1.0]:
					mb.add_box(Vector3(0.025, 0.5, 0.012), Vector3(0.075 * side, 1.15, -0.158), Color(0.4196, 0.2667, 0.1608), Vector3(-0.1, 0, 0))
					mb.add_box(Vector3(0.025, 0.5, 0.012), Vector3(0.075 * side, 1.15, 0.148), Color(0.4196, 0.2667, 0.1608), Vector3(0.1, 0, 0))
			"tie":
				# Cuello y corbata (G4).
				mb.bone = Bone.CHEST
				_add_collar(mb)
				# Nudo y corbata pegados a la camisa (la camisa está a unos 14 cm del centro a esa altura).
				mb.add_box(Vector3(0.03, 0.028, 0.016), Vector3(0, 1.372, -0.092), Color(0.1804, 0.3059, 0.5608), Vector3(-0.35, 0, 0))
				mb.add_prism(Vector3(0.045, 0.24, 0.01), Vector3(0, 1.235, -0.143), Color(0.1804, 0.3059, 0.5608), Vector3(-0.12, 0, PI))
			"necklace":
				mb.bone = Bone.CHEST
				for k in 9:
					var a := PI * (0.15 + 0.7 * k / 8.0)
					mb.add_sphere(0.011, Vector3(cos(a) * 0.085, 1.38 - sin(a) * 0.05, -0.095 - sin(a) * 0.03), WHITE, Vector3.ONE, 6, 3)
			"badge":
				# Carné del inspector, prendido al chaleco (G4).
				mb.bone = Bone.CHEST
				mb.add_box(Vector3(0.06, 0.08, 0.01), Vector3(-0.08, 1.27, -0.155), WHITE)
				mb.add_box(Vector3(0.04, 0.015, 0.012), Vector3(-0.08, 1.29, -0.157), Color(0.1804, 0.3059, 0.5608))
			"reflective":
				# Cintas reflectivas de la chaqueta del domiciliario (G4).
				mb.bone = Bone.CHEST
				mb.add_cylinder(0.198, 0.03, Vector3(0, 1.05, 0), Color(0.85, 0.87, 0.85), Vector3.ZERO, Vector3(1.0, 1.0, 0.73))
				for side: float in [-1.0, 1.0]:
					mb.bone = Bone.ARM_L if side < 0 else Bone.ARM_R
					mb.add_cylinder(0.055, 0.025, Vector3(0.235 * side, 1.2, 0), Color(0.85, 0.87, 0.85))
				mb.bone = Bone.CHEST


## Vendedor de fondo (quieto): persona con camisa de color al azar.
static func build_vendor(parent: Node3D) -> void:
	# Gente decorativa (G8): la opción "Gente decorativa" puede esconder una parte.
	parent.add_to_group(Settings.CROWD_GROUP)
	var shirts: Array[Color] = [Color(0.7098, 0.3294, 0.2275), Color(0.1176, 0.6157, 0.7098), Color(0.9608, 0.7725, 0.2588), Color(0.5176, 0.7529, 0.3843)]
	var look := Look.random("")
	look.shirt = _pick(shirts)
	if look_rng.randf() < 0.5:
		look.extras = ["apron"]
		look.apron_color = WHITE
	build_person(parent, look, false)


## Modelo del jugador: pescadero con camisa blanca, delantal azul, botas y gorra.
## No gira solo (el jugador gira con el ratón); brazos y piernas se mueven al caminar.
static func build_fishmonger(parent: Node3D) -> void:
	var look := Look.new()
	look.shirt = WHITE
	look.skin = SKIN_TONES[2]
	look.hair = HAIR_COLORS[0]
	look.pants = PANTS_COLORS[1]
	look.hat = CustomerType.Hat.CAP
	look.hat_color = Color(0.1804, 0.3059, 0.5608)
	look.extras = ["apron", "boots"]
	look.apron_color = Color(0.1804, 0.3059, 0.5608)
	build_person(parent, look, false)


## Hace que un objeto quede "en las manos" de una persona (sin física ni colisión). G6: va en la mano
## izquierda y la sigue (antes quedaba flotando a la altura de la cadera); mientras regatea, la persona lo
## muestra al frente (NpcAnimator). Sin esqueleto (un modelo de un pack), queda delante como antes.
static func hold_item(holder: Node3D, item: PickableItem) -> void:
	item.is_held = false
	item.freeze = true
	item.collision_layer = 0
	var hand := _hold_point(holder)
	var parent: Node3D = hand if hand else holder
	if item.get_parent():
		item.reparent(parent, false)
	else:
		parent.add_child(item)
	if hand:
		# Atravesado en la palma, un poco hacia adelante (el pescado queda a lo largo del brazo extendido).
		item.transform = Transform3D(Basis.from_euler(Vector3(0, PI * 0.5, 0)), Vector3(0, -0.03, -0.02))
	else:
		item.position = Vector3(0.3, 0.95, -0.25)
		item.rotation = Vector3.ZERO


## Punto de la mano izquierda que sigue al antebrazo (lo crea la primera vez), o null sin esqueleto.
static func _hold_point(holder: Node3D) -> Node3D:
	var skel := holder.get_node_or_null("Model/Skeleton") as Skeleton3D
	if skel == null:
		return null
	var existing := skel.get_node_or_null("HoldAttachment/Hold") as Node3D
	if existing:
		return existing
	var bone := skel.find_bone("ForearmL")
	if bone < 0:
		return null
	var attach := BoneAttachment3D.new()
	attach.name = "HoldAttachment"
	attach.bone_name = "ForearmL"
	skel.add_child(attach)
	var point := Node3D.new()
	point.name = "Hold"
	attach.add_child(point)
	# La mano izquierda en reposo (como NpcAnimator.HAND_L), en el espacio del hueso.
	point.transform = skel.get_bone_global_rest(bone).affine_inverse() * Transform3D(Basis.IDENTITY, Vector3(-0.26, 0.78, -0.02))
	return point


## Suelta un objeto al suelo para que el jugador lo pueda recoger.
static func drop_item(holder: Node3D, item: PickableItem) -> void:
	var world := holder.get_parent()
	item.reparent(world)
	item.collision_layer = 4
	item.freeze = false
	item.gravity_scale = 1.0
	item.linear_velocity = Vector3(0, 1.5, 0)


# --- Expresiones de la cara (G4) ---------------------------------------------------------------
# Cada una dice dónde queda cada vértice de la boca y las cejas cuando la forma está al 100 %.

## Sonrisa: las puntas de la boca suben (y se estira un poco) y las cejas suben un poco.
static func _smile(p: Vector3, part: String) -> Vector3:
	if part == "mouth":
		var t := p.x / MOUTH_HALF_WIDTH
		return Vector3(p.x * 1.1, p.y + 0.011 * t * t - 0.003, p.z)
	if part == "brows":
		return p + Vector3(0, 0.004, 0)
	return p


## Enojo: las puntas de la boca bajan y las cejas bajan por dentro (hacia la nariz).
static func _frown(p: Vector3, part: String) -> Vector3:
	if part == "mouth":
		var t := p.x / MOUTH_HALF_WIDTH
		return Vector3(p.x * 0.92, p.y - 0.009 * t * t + 0.003, p.z)
	if part == "brows":
		var inner := clampf((0.07 - absf(p.x)) / 0.05, 0.0, 1.0)
		return p + Vector3(0, -0.009 * inner + 0.002, 0)
	return p


## Boca abierta (hablando, regateando, corriendo): baja el labio de abajo, más en el medio.
static func _open(p: Vector3, part: String) -> Vector3:
	if part == "mouth":
		var t := p.x / MOUTH_HALF_WIDTH
		if p.y < MOUTH_Y:
			return p + Vector3(0, -0.016 * (1.0 - 0.7 * t * t), 0)
		return p + Vector3(0, 0.002, 0)
	if part == "brows":
		return p + Vector3(0, 0.003, 0)
	return p


## Cuello de camisa (G4): dos puntas blancas hacia abajo y un poco hacia afuera, sobre el pecho.
static func _add_collar(mb: MeshBuilder) -> void:
	for side: float in [-1.0, 1.0]:
		mb.add_prism(Vector3(0.042, 0.055, 0.01), Vector3(0.03 * side, 1.392, -0.087), WHITE, Vector3(-0.35, 0, PI + 0.3 * side))


## Distancia del centro del pecho a la tela de la camisa (adelante o atrás) en (x, y), para pegar cosas a
## la ropa (la camisa es una cápsula de radio 0,195 aplastada a 0,72 de adelante hacia atrás).
static func _torso_depth(x: float, y: float) -> float:
	var r := 0.195
	var cy := clampf(y, 0.82 + r, 1.42 - r)
	var d := Vector2(x, y - cy).length() / r
	return 0.72 * r * sqrt(maxf(1.0 - d * d, 0.0)) + 0.004
