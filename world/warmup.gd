class_name Warmup
extends RefCounted
## Precalentado de lo que aparece mientras se juega (Fase 12, G2). La primera vez que se dibuja un material,
## una partícula o un efecto, la tarjeta de video tiene que preparar ("compilar") cómo dibujarlo, y en un
## PC eso da un tirón justo cuando aparece. Mientras la pantalla de carga tapa la escena, esto pone delante
## de la cámara, unos cuadros, una muestra de cada cosa que sale después: el pescado (entero y en postas),
## una persona, los destellos, el confeti, el dinero que sube, la flecha dorada, el contorno de lo que se
## mira, las manos con sus herramientas y la lluvia. Después lo quita todo: no cambia nada del juego.

## Distancia frente a la cámara a la que se pone la muestra (cerca, para que se dibuje grande).
const AHEAD := 2.2


## Pone la muestra en `site` frente a su cámara y devuelve el nodo que la contiene (para quitarla con
## `finish`). Solo en los lugares donde se juega (zonas e interiores): el menú principal no la necesita.
## Devuelve null si no hay nada que precalentar.
static func start(site: Node) -> Node3D:
	if not (site is DaySite) or not site.is_inside_tree():
		return null
	var vp := site.get_viewport()
	var cam := vp.get_camera_3d() if vp else null
	if cam == null:
		return null
	var holder := Node3D.new()
	holder.name = "Precalentado"
	# Se mueve aunque el juego esté en pausa (la pantalla de carga pausa): las partículas tienen que
	# moverse para dibujarse.
	holder.process_mode = Node.PROCESS_MODE_ALWAYS
	site.add_child(holder)
	holder.global_transform = Transform3D(cam.global_basis, cam.global_position - cam.global_basis.z * AHEAD)
	# Los pescados de la zona (cada especie entera, porque algunas traen su propio modelo, y unas postas
	# empacadas en su bolsa): pescados de verdad, quietos en el aire y sin chocar con nada.
	var species := GameState.get_zone_species()
	for i in (species.size() + 1 if not species.is_empty() else 0):
		var fish := FishItem.create(species[mini(i, species.size() - 1)], 1.0, 100.0)
		if i == species.size():
			fish.steps.append(FishOrder.Step.STEAKS)
			fish.steps.append(FishOrder.Step.PACK)
		fish.freeze = true
		holder.add_child(fish)
		fish.collision_layer = 0
		fish.collision_mask = 0
		fish.process_mode = Node.PROCESS_MODE_DISABLED
		fish.position = Vector3(-1.1 + 0.3 * (i % 3), 0.25 - 0.22 * (i / 3), 0.0)
	# Una persona (el cuerpo con esqueleto y su material).
	var person := Node3D.new()
	holder.add_child(person)
	person.position = Vector3(1.0, -1.6, -0.6)
	NpcVisuals.build_person(person, NpcVisuals.Look.random("habitual"), false)
	# Destellos y confeti (partículas).
	var sparkle := AmbientFx.sparkle(Color.WHITE)
	holder.add_child(sparkle)
	sparkle.position = Vector3(0.2, 0.2, 0.0)
	var confetti := AmbientFx.confetti()
	holder.add_child(confetti)
	confetti.position = Vector3(-0.2, 0.2, 0.0)
	# El dinero que sube (texto 3D con contorno).
	var money := MoneyPopup.spawn(holder, holder.global_position + holder.global_basis.y * 0.4, "+$0.00")
	if money:
		money.name = "Dinero"
	# La flecha dorada (se ve a través de las cosas).
	var arrow := GuideArrow.new()
	holder.add_child(arrow)
	arrow.point_at(person)
	# La lluvia y sus salpicaduras (las mismas partículas del ciclo del día).
	var cycle := site.get_node_or_null("DayCycle")
	if cycle:
		for name in ["rain", "rain_splash"]:
			var src := cycle.get(name) as CPUParticles3D
			if src:
				# Unas partículas nuevas con la misma gota (lo que se prepara es su malla con su material). No se
				# duplica la de la lluvia: si está lloviendo, la copia se encendería fuera de la escena.
				var copy := CPUParticles3D.new()
				copy.name = "Muestra_" + name
				holder.add_child(copy)
				copy.position = Vector3(0.6, 0.6, 0.0)
				copy.mesh = src.mesh
				copy.amount = 12
				copy.lifetime = 0.5
				copy.local_coords = true
				copy.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
				copy.emission_box_extents = Vector3(0.5, 0.2, 0.5)
				copy.color = src.color
				copy.emitting = true
	# Las manos con todas sus herramientas.
	var player := site.get("player") as Player
	if player:
		var hands := player.get_active_camera().get_node_or_null("Hands") if player.get_active_camera() else null
		if hands:
			for hand in hands.get_children():
				var copy := (hand as Node3D).duplicate() as Node3D
				holder.add_child(copy)
				copy.position = Vector3(0.0, -0.3, 0.6) + (hand as Node3D).position
				for part in copy.find_children("*", "MeshInstance3D", true, false):
					(part as MeshInstance3D).visible = true
	# El contorno de lo que se mira (su sombreador con "stencil").
	var outline := FocusOutline.new()
	outline.set_target(person)
	holder.set_meta(&"outline", outline)
	return holder


## Cuadros de la vuelta de la cámara (de 90° en 90°): lo que está alrededor del jugador también se prepara
## (en G0, la primera vuelta mirando alrededor daba 4 compilaciones al dibujar).
const LOOK_STEPS := 4


## Gira la cámara de `site` una vuelta completa, un cuadro por cada cuarto de vuelta, y la deja como estaba.
## Solo la cámara (no el jugador): no cambia nada del juego.
static func look_around(tree: SceneTree, site: Node) -> void:
	if not (site is DaySite) or not site.is_inside_tree():
		return
	var cam := site.get_viewport().get_camera_3d()
	if cam == null:
		return
	var local := cam.transform
	var basis := cam.global_basis
	for i in LOOK_STEPS - 1:
		if not is_instance_valid(cam):
			return
		cam.global_basis = Basis(Vector3.UP, TAU * (i + 1) / LOOK_STEPS) * basis
		await tree.process_frame
	if is_instance_valid(cam):
		cam.transform = local


## Quita la muestra (y el contorno).
static func finish(holder: Node3D) -> void:
	if holder == null or not is_instance_valid(holder):
		return
	var outline: FocusOutline = holder.get_meta(&"outline", null)
	if outline:
		outline.clear()
	holder.get_parent().remove_child(holder)
	holder.queue_free()

