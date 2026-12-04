class_name FincaBuilder
extends RefCounted
## Arma la finca en gris (Fase 13): el terreno con nieve, el galpón viejo (abierto al frente, con un portón al patio
## de carga), la oficina, la cabaña, el patio de carga y el paisaje del fiordo al fondo. Las líneas y el camión los
## arman PlantLineView y PlantSite.

const BLOCK := preload("res://props/greybox_block.tscn")
## El galpón: de x -13 a 13 y de z -12 a 6, con el techo a 6 m.
const SHED_MIN := Vector3(-13.0, 0.0, -12.0)
const SHED_MAX := Vector3(13.0, 6.0, 6.0)
const WALL := 0.3
## Portón del lado derecho, hacia el patio de carga (de z a z).
const DOCK_GAP := Vector2(-10.0, 1.0)


static func block(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, color: Color,
		finish := ArtMaterials.Kind.MATTE) -> GreyboxBlock:
	var b: GreyboxBlock = BLOCK.instantiate()
	b.name = node_name
	b.size = size
	b.color = color
	b.finish = finish
	b.position = pos
	parent.add_child(b)
	return b


static func build(site: Node3D) -> Dictionary:
	var root := Node3D.new()
	root.name = "Finca"
	site.add_child(root)
	var parts := {}
	parts["ground"] = _ground(root)
	parts["shed"] = _shed(root)
	parts["office"] = _office(root)
	parts["cabin"] = _cabin(root)
	parts["scenery"] = _scenery(root)
	parts["bounds"] = _bounds(root)
	return parts


## Fase 14: el edificio de una etapa (la nave, la planta con muelle o el complejo): paredes, techo y columnas en gris,
## con el frente abierto (lo tapa un portón hasta comprarlo, PlantSite) y su letrero.
static func stage_building(root: Node3D, stage: int) -> Node3D:
	var r: Rect2 = STAGE_RECTS[stage]
	if stage == 5:
		return _quay(root, r)
	var b := Node3D.new()
	b.name = "Stage%d" % stage
	root.add_child(b)
	var wall := Palette.color("rojo_falu").darkened(0.08 * (stage - 1))
	var trim := Palette.color("blanco_nordico")
	var h := SHED_MAX.y
	var cx := r.get_center().x
	var cz := r.get_center().y
	block(b, "WallBack", Vector3(r.size.x, h, WALL), Vector3(cx, 0, r.position.y), wall)
	block(b, "WallLeft", Vector3(WALL, h, r.size.y), Vector3(r.position.x, 0, cz), wall)
	block(b, "WallRight", Vector3(WALL, h, r.size.y), Vector3(r.end.x, 0, cz), wall)
	block(b, "Floor", Vector3(r.size.x, 0.02, r.size.y), Vector3(cx, 0.0, cz), Palette.color("asfalto").lightened(0.25))
	# Los techos no se unen a las demás piezas: la vista desde arriba los esconde (D-287).
	block(b, "Roof", Vector3(r.size.x + 1.2, 0.25, r.size.y + 1.4), Vector3(cx, h, cz), Palette.color("hierro")).set_meta(&"no_merge", true)
	block(b, "Fascia", Vector3(r.size.x + 1.2, 0.5, 0.2), Vector3(cx, h - 0.4, r.end.y + 0.7), trim)
	for i in 4:
		var x := lerpf(r.position.x, r.end.x, i / 3.0)
		block(b, "Column%d" % i, Vector3(0.35, h, 0.35), Vector3(x, 0, r.end.y), trim)
	var sign_label := Label3D.new()
	sign_label.name = "Sign"
	sign_label.text = STAGE_NAMES[stage]
	sign_label.position = Vector3(cx, h - 0.15, r.end.y + 0.82)
	ArtText.apply(sign_label, ArtText.Size.SIGN)
	b.add_child(sign_label)
	return b


## Fase 15: el muelle de la flota y la acuicultura: un piso de tablas a lo largo del fiordo con un espigón hacia el
## agua, bitas y una grúa chica, y su letrero. Los barcos y las jaulas los pone la finca según cuántos se compraron.
static func _quay(root: Node3D, r: Rect2) -> Node3D:
	var b := Node3D.new()
	b.name = "Stage5"
	root.add_child(b)
	var planks := Palette.color("madera_oscura")
	var mb := MeshBuilder.new()
	mb.add_box(Vector3(r.size.x, 0.3, r.size.y), Vector3(r.get_center().x, 0.15, r.get_center().y), planks)
	# El espigón hacia el agua, con sus pilotes.
	mb.add_box(Vector3(4.0, 0.3, 14.0), Vector3(r.get_center().x, 0.15, r.position.y - 7.0), planks)
	for i in 4:
		for side in [-1.8, 1.8]:
			mb.add_cylinder(0.18, 2.4, Vector3(r.get_center().x + side, -0.9, r.position.y - 2.0 - 3.6 * i), Palette.color("madera_oscura").darkened(0.3))
	for i in 7:
		mb.add_cylinder(0.16, 0.5, Vector3(lerpf(r.position.x + 2.0, r.end.x - 2.0, i / 6.0), 0.55, r.position.y + 0.4), Palette.color("hierro"))
	# Una grúa chica de muelle.
	mb.add_box(Vector3(0.5, 5.0, 0.5), Vector3(r.end.x - 4.0, 2.8, r.position.y + 1.5), Palette.color("dorado_moneda"))
	mb.add_box(Vector3(5.0, 0.4, 0.4), Vector3(r.end.x - 5.8, 5.2, r.position.y + 1.5), Palette.color("dorado_moneda"))
	mb.commit_to(b, "Quay")
	var sign_label := Label3D.new()
	sign_label.name = "Sign"
	sign_label.text = STAGE_NAMES[5]
	sign_label.position = Vector3(r.get_center().x, 3.2, r.end.y - 0.2)
	ArtText.apply(sign_label, ArtText.Size.SIGN)
	# El muelle no tiene pared: su letrero va en el aire (las capturas de la tienda lo esconden).
	sign_label.set_meta(&"floating", true)
	b.add_child(sign_label)
	return b


## Un barco de la flota (Fase 15): casco, cabina y mástil, para la escena (sin choque).
static func boat(parent: Node3D, index: int) -> Node3D:
	var b := Node3D.new()
	b.name = "Boat%d" % index
	parent.add_child(b)
	var hulls: Array[Color] = [Palette.color("rojo_falu"), Palette.color("azul_noche"), Palette.color("verde_colonial"), Palette.color("dorado_moneda")]
	var hull: Color = hulls[index % hulls.size()]
	var mb := MeshBuilder.new()
	mb.add_box(Vector3(2.6, 1.2, 7.0), Vector3(0, 0.3, 0), hull)
	mb.add_box(Vector3(2.4, 0.2, 6.6), Vector3(0, 0.95, 0), Palette.color("madera_clara"))
	mb.add_box(Vector3(1.8, 1.4, 2.0), Vector3(0, 1.75, 1.2), Palette.color("blanco_nordico"))
	mb.add_box(Vector3(1.6, 0.4, 1.8), Vector3(0, 2.6, 1.2), Palette.color("hierro"))
	mb.add_cylinder(0.08, 4.0, Vector3(0, 3.0, -1.5), Palette.color("hierro"))
	mb.commit_to(b, "Model")
	return b


## Una jaula de salmón en el agua (Fase 15): un aro flotante con su red.
static func cage(parent: Node3D, index: int) -> Node3D:
	var c := Node3D.new()
	c.name = "Cage%d" % index
	parent.add_child(c)
	var mb := MeshBuilder.new()
	for k in 16:
		var a := TAU * k / 16.0
		mb.add_box(Vector3(1.3, 0.25, 0.3), Vector3(cos(a) * 4.0, 0.15, sin(a) * 4.0), Palette.color("hierro"), Vector3(0, -a + PI * 0.5, 0))
	mb.add_cylinder(3.9, 0.05, Vector3(0, 0.02, 0), Palette.color("mar").darkened(0.35))
	mb.commit_to(c, "Model")
	return c


## El barco de carga de la exportadora (Fase 15), amarrado al espigón.
static func cargo_ship(parent: Node3D) -> Node3D:
	var b := Node3D.new()
	b.name = "CargoShip"
	parent.add_child(b)
	var mb := MeshBuilder.new()
	mb.add_box(Vector3(5.0, 2.2, 22.0), Vector3(0, 0.6, 0), Palette.color("azul_noche"))
	mb.add_box(Vector3(4.6, 0.3, 21.0), Vector3(0, 1.8, 0), Palette.color("rojo_falu"))
	mb.add_box(Vector3(4.0, 3.0, 3.0), Vector3(0, 3.4, 8.0), Palette.color("blanco_nordico"))
	var colors: Array[Color] = [Palette.color("rojo_falu"), Palette.color("dorado_moneda"), Palette.color("verde_colonial"), Palette.color("azul_noche").lightened(0.3)]
	for i in 6:
		mb.add_box(Vector3(2.0, 1.6, 4.0), Vector3(-1.1 + 2.2 * (i % 2), 2.75, -6.5 + 4.4 * int(i / 2)), colors[i % colors.size()])
	mb.commit_to(b, "Model")
	return b


## Paredes que no se ven alrededor de la finca (revisión ronda 1: se podía caminar fuera del piso y caer al vacío).
## Encierran la finca, el patio de carga y el camino a la cabaña; el camión sale por el camino sin chocar (no es un
## cuerpo físico).
const BOUNDS := Rect2(-52.0, -58.0, 92.0, 86.0)
## Fase 14: los edificios de las etapas 2 a 4 (x, z, ancho, fondo), con el frente abierto hacia +z como el galpón:
## la nave detrás del galpón, la planta con muelle a su izquierda y el complejo detrás de la planta.
const STAGE_RECTS := {2: Rect2(-13.0, -40.0, 26.0, 22.0), 3: Rect2(-47.0, -12.0, 30.0, 18.0), 4: Rect2(-47.0, -40.0, 30.0, 22.0),
	# Fase 15: el muelle de la flota y la acuicultura, a lo largo del fiordo detrás de los edificios, y la exportadora,
	# al lado del patio de carga.
	5: Rect2(-47.0, -56.0, 60.0, 8.0), 6: Rect2(16.0, -40.0, 22.0, 16.0)}
const STAGE_NAMES := {2: "STAGE_NAVE", 3: "STAGE_PLANTA", 4: "STAGE_COMPLEJO", 5: "STAGE_FLOTA", 6: "STAGE_EXPORT"}
## Capa de dibujo de los techos: la vista desde arriba no la dibuja (así se ven las líneas por dentro).
const ROOF_LAYER := 1 << 19


## El nombre de una etapa en el idioma de ahora; en medio de una frase, con minúscula ("Comprar la nave").
static func stage_name(st: int, mid_sentence := false) -> String:
	var n := TranslationServer.translate(STAGE_NAMES.get(st, "STAGE_NAVE"))
	return n.substr(0, 1).to_lower() + n.substr(1) if mid_sentence else n


static func _bounds(root: Node3D) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "Bounds"
	body.collision_layer = PlantLineView.LAYER_WORLD
	body.collision_mask = 0
	root.add_child(body)
	var r := BOUNDS
	var walls := [
		[Vector3(r.size.x + 2.0, 6.0, 1.0), Vector3(r.get_center().x, 3.0, r.position.y)],
		[Vector3(r.size.x + 2.0, 6.0, 1.0), Vector3(r.get_center().x, 3.0, r.end.y)],
		[Vector3(1.0, 6.0, r.size.y + 2.0), Vector3(r.position.x, 3.0, r.get_center().y)],
		[Vector3(1.0, 6.0, r.size.y + 2.0), Vector3(r.end.x, 3.0, r.get_center().y)],
	]
	for w in walls:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = w[0]
		shape.shape = box
		shape.position = w[1]
		body.add_child(shape)
	return body


static func _ground(root: Node3D) -> int:
	var snow := Palette.color("blanco_nordico")
	block(root, "Ground", Vector3(140, 0.1, 140), Vector3(0, -0.1, -10), snow.darkened(0.04))
	block(root, "ShedFloor", Vector3(SHED_MAX.x - SHED_MIN.x, 0.02, SHED_MAX.z - SHED_MIN.z),
		Vector3(0, 0.0, (SHED_MIN.z + SHED_MAX.z) * 0.5), Palette.color("asfalto").lightened(0.25))
	# El camino del patio de carga y el sendero a la cabaña.
	block(root, "DockYard", Vector3(12, 0.02, 14), Vector3(19, 0.0, -4.5), Palette.color("asfalto").lightened(0.1))
	block(root, "Road", Vector3(40, 0.02, 5), Vector3(44, 0.0, -4.5), Palette.color("asfalto").lightened(0.1))
	block(root, "Path", Vector3(2.2, 0.02, 9), Vector3(-17, 0.0, 9), Palette.color("tierra").lightened(0.2))
	return 5


static func _shed(root: Node3D) -> int:
	var wall := Palette.color("rojo_falu")
	var trim := Palette.color("blanco_nordico")
	var w := SHED_MAX.x - SHED_MIN.x
	var d := SHED_MAX.z - SHED_MIN.z
	var cz := (SHED_MIN.z + SHED_MAX.z) * 0.5
	var h := SHED_MAX.y
	var shed := Node3D.new()
	shed.name = "Shed"
	root.add_child(shed)
	# La pared de atrás tiene una puerta a la izquierda (x de -12,5 a -9,5) que lleva a la nave (Fase 14).
	block(shed, "WallBackLeft", Vector3(0.5, h, WALL), Vector3(SHED_MIN.x + 0.25, 0, SHED_MIN.z), wall)
	block(shed, "WallBackRight", Vector3(SHED_MAX.x + 9.5, h, WALL), Vector3((SHED_MAX.x - 9.5) * 0.5, 0, SHED_MIN.z), wall)
	block(shed, "WallBackLintel", Vector3(3.0, h - 2.6, WALL), Vector3(-11.0, 2.6, SHED_MIN.z), wall)
	block(shed, "WallLeft", Vector3(WALL, h, d), Vector3(SHED_MIN.x, 0, cz), wall)
	# El lado derecho tiene el portón al patio de carga.
	var back_len := DOCK_GAP.x - SHED_MIN.z
	block(shed, "WallRightBack", Vector3(WALL, h, back_len), Vector3(SHED_MAX.x, 0, SHED_MIN.z + back_len * 0.5), wall)
	var front_len := SHED_MAX.z - DOCK_GAP.y
	block(shed, "WallRightFront", Vector3(WALL, h, front_len), Vector3(SHED_MAX.x, 0, DOCK_GAP.y + front_len * 0.5), wall)
	block(shed, "DockLintel", Vector3(WALL, 1.6, DOCK_GAP.y - DOCK_GAP.x), Vector3(SHED_MAX.x, h - 1.6, (DOCK_GAP.x + DOCK_GAP.y) * 0.5), wall)
	# Columnas del frente abierto y el techo (un poco por encima de las paredes).
	for x in [-13.0, -6.5, 0.0, 6.5, 13.0]:
		block(shed, "Column", Vector3(0.35, h, 0.35), Vector3(x, 0, SHED_MAX.z), trim)
	block(shed, "Roof", Vector3(w + 1.2, 0.25, d + 1.4), Vector3(0, h, cz), Palette.color("hierro")).set_meta(&"no_merge", true)
	block(shed, "Fascia", Vector3(w + 1.2, 0.5, 0.2), Vector3(0, h - 0.4, SHED_MAX.z + 0.7), trim)
	# El letrero del galpón, al frente.
	var sign_label := Label3D.new()
	sign_label.name = "ShedSign"
	# Las claves se traducen solas (al cambiar el idioma, también).
	sign_label.text = "PLANT_NAME"
	sign_label.position = Vector3(0, h - 0.15, SHED_MAX.z + 0.82)
	ArtText.apply(sign_label, ArtText.Size.SIGN)
	shed.add_child(sign_label)
	var dock_label := Label3D.new()
	dock_label.name = "DockSign"
	dock_label.text = "SIGN_LOADING_DOCK"
	dock_label.position = Vector3(SHED_MAX.x + 0.2, h - 0.9, (DOCK_GAP.x + DOCK_GAP.y) * 0.5)
	dock_label.rotation.y = PI * 0.5
	ArtText.apply(dock_label, ArtText.Size.HINT)
	shed.add_child(dock_label)
	return 12


static func _office(root: Node3D) -> PlantSpot:
	# La oficina: un escritorio con el computador de la empresa, adelante a la derecha del galpón.
	var office := PlantSpot.new()
	office.name = "Office"
	office.kind = "office"
	office.position = Vector3(10.5, 0, 3.6)
	office.collision_layer = PlantLineView.LAYER_WORLD | PlantLineView.LAYER_USABLE
	office.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.8, 1.1, 0.9)
	shape.shape = box
	shape.position = Vector3(0, 0.55, 0)
	office.add_child(shape)
	root.add_child(office)
	var mb := MeshBuilder.new()
	mb.add_box(Vector3(1.8, 0.06, 0.9), Vector3(0, 0.76, 0), Palette.color("madera_clara"))
	for x in [-0.8, 0.8]:
		mb.add_box(Vector3(0.06, 0.74, 0.8), Vector3(x, 0.37, 0), Palette.color("madera_oscura"))
	mb.add_box(Vector3(0.6, 0.4, 0.04), Vector3(0, 1.05, -0.2), Palette.color("azul_noche"), Vector3.ZERO, ArtMaterials.Kind.GLASS)
	mb.add_box(Vector3(0.08, 0.2, 0.08), Vector3(0, 0.86, -0.2), Palette.color("hierro"))
	mb.add_box(Vector3(0.5, 0.02, 0.18), Vector3(0, 0.8, 0.15), Palette.color("hierro"))
	# Una pared baja detrás, con el letrero.
	mb.add_box(Vector3(3.0, 2.2, 0.15), Vector3(0, 1.1, -0.9), Palette.color("blanco_nordico"))
	mb.commit_to(office, "Model")
	var label := Label3D.new()
	label.name = "Label"
	label.text = "SIGN_OFFICE"
	label.position = Vector3(0, 1.85, -0.8)
	ArtText.apply(label, ArtText.Size.HINT)
	label.modulate = Palette.color("azul_noche")
	label.outline_modulate = Palette.color("blanco_nordico")
	office.add_child(label)
	return office


static func _cabin(root: Node3D) -> PlantSpot:
	# La cabaña donde se duerme (usar la puerta termina el día), afuera a la izquierda del galpón.
	var cabin := Node3D.new()
	cabin.name = "Cabin"
	cabin.position = Vector3(-19, 0, 13)
	root.add_child(cabin)
	block(cabin, "Walls", Vector3(6, 2.8, 4.5), Vector3(0, 0, 0), Palette.color("rojo_falu").darkened(0.1))
	var mb := MeshBuilder.new()
	mb.add_prism(Vector3(6.6, 1.8, 5.1), Vector3(0, 3.7, 0), Palette.color("hierro"), Vector3(0, PI * 0.5, 0))
	mb.add_box(Vector3(6.4, 0.25, 0.2), Vector3(0, 2.75, 2.3), Palette.color("blanco_nordico"))
	mb.add_box(Vector3(0.9, 0.9, 0.06), Vector3(1.6, 1.5, 2.27), Palette.color("azul_noche"), Vector3.ZERO, ArtMaterials.Kind.GLASS)
	mb.add_box(Vector3(1.0, 1.04, 0.06), Vector3(1.6, 1.5, 2.26), Palette.color("blanco_nordico"))
	mb.add_box(Vector3(1.6, 0.1, 1.0), Vector3(-1.2, 3.9, 0.8), Palette.color("blanco_nordico"))
	mb.commit_to(cabin, "Model")
	var door := PlantSpot.new()
	door.name = "Door"
	door.kind = "cabin"
	door.position = Vector3(-1.2, 0, 2.3)
	door.collision_layer = PlantLineView.LAYER_WORLD | PlantLineView.LAYER_USABLE
	door.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.1, 2.1, 0.2)
	shape.shape = box
	shape.position = Vector3(0, 1.05, 0.05)
	door.add_child(shape)
	cabin.add_child(door)
	var door_mb := MeshBuilder.new()
	door_mb.add_box(Vector3(1.0, 2.0, 0.08), Vector3(0, 1.0, 0.04), Palette.color("madera_oscura"))
	door_mb.add_sphere(0.05, Vector3(0.35, 1.0, 0.11), Palette.color("dorado_moneda"))
	door_mb.commit_to(door, "Model")
	var label := Label3D.new()
	label.name = "Label"
	label.text = "SIGN_CABIN"
	label.position = Vector3(0, 2.35, 0.15)
	ArtText.apply(label, ArtText.Size.HINT)
	door.add_child(label)
	return door


static func _scenery(root: Node3D) -> int:
	# El fiordo al fondo: agua, montañas con nieve y pinos alrededor de la finca.
	var mb := MeshBuilder.new()
	mb.add_box(Vector3(220, 0.05, 44), Vector3(0, -0.02, -80), Palette.color("mar"))
	var rock := Palette.color("roca")
	var snow := Palette.color("blanco_nordico")
	var peaks := [Vector3(-60, 0, -110), Vector3(-25, 0, -120), Vector3(10, 0, -112), Vector3(45, 0, -118),
		Vector3(80, 0, -108), Vector3(-90, 0, -95), Vector3(105, 0, -96)]
	for i in peaks.size():
		var p: Vector3 = peaks[i]
		var hgt := 30.0 + float((i * 37) % 23)
		mb.add_cone(0.0, 26.0 + float((i * 13) % 9), hgt, p + Vector3(0, hgt * 0.5, 0), rock)
		mb.add_cone(0.0, 9.0, hgt * 0.32, p + Vector3(0, hgt - hgt * 0.16, 0), snow)
	var pine := Palette.color("verde_colonial").darkened(0.25)
	var spots := [Vector3(-50, 0, 12), Vector3(-44, 0, 20), Vector3(-36, 0, 22), Vector3(22, 0, -30), Vector3(28, 0, -16),
		Vector3(31, 0, -8), Vector3(29, 0, 4), Vector3(-12, 0, 22), Vector3(-28, 0, 18), Vector3(8, 0, 24), Vector3(30, 0, 12),
		Vector3(18, 0, -38), Vector3(32, 0, -40), Vector3(18, 0, -22), Vector3(-50, 0, -44)]
	for i in spots.size():
		var s: Vector3 = spots[i]
		var in_lot := false
		for st: int in STAGE_RECTS:
			in_lot = in_lot or (STAGE_RECTS[st] as Rect2).grow(2.0).has_point(Vector2(s.x, s.z))
		if in_lot:
			continue
		var t := 4.5 + float((i * 7) % 4)
		mb.add_cylinder(0.25, 1.2, s + Vector3(0, 0.6, 0), Palette.color("madera_oscura"))
		mb.add_cone(0.0, 1.8, t, s + Vector3(0, 1.2 + t * 0.5, 0), pine)
		mb.add_cone(0.0, 0.9, t * 0.3, s + Vector3(0, 1.2 + t * 0.85, 0), snow)
	var mi := mb.commit_to(root, "Scenery")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return peaks.size() + spots.size()
