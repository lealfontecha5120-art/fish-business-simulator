class_name EventDirector
extends Node3D
## Dispara los eventos de la calle a la hora programada (GameState.street_events):
## inspector sanitario, ladrón, bus de turistas, influenciadora, matrimonio y competencia.

@export var cart: FishCart
@export var spawner: CustomerSpawner

var npcs: Array[Node3D] = []


func _process(_delta: float) -> void:
	if not GameState.day_running:
		return
	for ev: Dictionary in GameState.street_events:
		if not ev["fired"] and GameState.time_minutes >= ev["minute"]:
			ev["fired"] = true
			fire(ev["type"])


func fire(event_type: String) -> Node3D:
	match event_type:
		"inspection":
			GameState.report(tr("EVENT_INSPECTOR"))
			return spawn_inspector()
		"thief":
			GameState.report(tr("EVENT_THIEF"))
			return spawn_thief()
		"tourist_bus":
			GameState.report(tr("EVENT_TOURIST_BUS"))
			spawner.spawn_tourist_bus(GameState.balance.tourist_bus_size)
		"influencer":
			GameState.report(tr("EVENT_INFLUENCER"))
			Audio.play("phone", -4.0, 0.0, 0.05, 1.0, "SFX", "CAPTION_PHONE_INFLUENCER")
			return spawner.spawn_passerby(true, "influencer")
		"wedding":
			GameState.report(tr("EVENT_WEDDING"))
			Audio.play("phone", -4.0, 0.0, 0.05, 1.0, "SFX", "CAPTION_PHONE_WEDDING")
			return spawner.spawn_passerby(true, "boda")
		"rival":
			GameState.day_price_factor = GameState.balance.rival_price_factor
			GameState.stats["rival"] = 1
			GameState.report(tr("EVENT_RIVAL"))
			return spawn_rival_stall()
	return null


func _cart_x() -> float:
	return cart.global_position.x


## Puesto de otro vendedor de pescado, un poco más allá en la misma acera (se va al terminar el día).
func spawn_rival_stall() -> Node3D:
	var stall := Node3D.new()
	stall.name = "RivalStall"
	var mb := MeshBuilder.new()
	var body := BoxMesh.new()
	body.size = Vector3(1.6, 0.8, 0.9)
	mb.add(body, Transform3D(Basis(), Vector3(0, 0.75, 0)), Color(0.7098, 0.3294, 0.2275))
	var ice := BoxMesh.new()
	ice.size = Vector3(1.5, 0.08, 0.8)
	mb.add(ice, Transform3D(Basis(), Vector3(0, 1.19, 0)), Color(0.9569, 0.9373, 0.902))
	var leg := BoxMesh.new()
	leg.size = Vector3(0.08, 2.2, 0.08)
	for x in [-0.75, 0.75]:
		for z in [-0.4, 0.4]:
			mb.add(leg, Transform3D(Basis(), Vector3(x, 1.1, z)), Color(0.2902, 0.3137, 0.3451))
	var roof := BoxMesh.new()
	roof.size = Vector3(1.9, 0.08, 1.2)
	mb.add(roof, Transform3D(Basis(), Vector3(0, 2.2, 0)), Color(0.9569, 0.9373, 0.902))
	var fish := CapsuleMesh.new()
	fish.radius = 0.08
	fish.height = 0.45
	for i in 5:
		# Acostados a lo ancho del puesto, uno al lado del otro.
		mb.add(fish, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.56 + i * 0.28, 1.3, 0.0)), Color(0.549, 0.5804, 0.6118))
	mb.commit_to(stall, "Stall")
	var sign_label := Label3D.new()
	sign_label.text = tr("RIVAL_SIGN")
	sign_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	sign_label.position = Vector3(0, 2.6, 0)
	sign_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	ArtText.apply(sign_label, ArtText.Size.SIGN, 3.0)
	sign_label.modulate = Color(1.0, 0.85, 0.3)
	stall.add_child(sign_label)
	var vendor := Node3D.new()
	vendor.position = Vector3(0, 0, -0.9)
	vendor.rotation.y = PI  # mirando hacia la acera, como el jugador en su carretilla
	stall.add_child(vendor)
	NpcVisuals.build_vendor(vendor)
	# Más allá de la carretilla, del lado que tenga más calle.
	var side := 1.0 if _cart_x() < 0.0 else -1.0
	stall.position = Vector3(_cart_x() + side * 14.0, cart.global_position.y, cart.global_position.z)
	return _add(stall)


func spawn_inspector() -> Inspector:
	var npc := Inspector.new()
	npc.cart = cart
	npc.walk_direction = 1.0 if randf() < 0.5 else -1.0
	npc.street_half_length = spawner.street_half_length
	npc.position = Vector3(-npc.walk_direction * (spawner.street_half_length - 1.0), spawner.walk_y, spawner.sidewalk_z - 0.4)
	npc.target = Vector3(_cart_x() - 1.9, spawner.walk_y, spawner.sidewalk_z - 0.6)
	return _add(npc)


func spawn_thief() -> Thief:
	var npc := Thief.new()
	npc.cart = cart
	npc.flee_direction = 1.0 if randf() < 0.5 else -1.0
	npc.street_half_length = spawner.street_half_length
	npc.position = Vector3(npc.flee_direction * (spawner.street_half_length - 1.0), spawner.walk_y, spawner.sidewalk_z - 0.3)
	npc.target = Vector3(_cart_x() + npc.flee_direction * 1.3, spawner.walk_y, spawner.sidewalk_z - 0.7)
	return _add(npc)


func _add(npc: Node3D) -> Node3D:
	add_child(npc)
	npcs.append(npc)
	npc.tree_exited.connect(func() -> void: npcs.erase(npc))
	return npc


func clear_all() -> void:
	for npc in npcs.duplicate():
		if is_instance_valid(npc):
			npc.queue_free()
	npcs.clear()
