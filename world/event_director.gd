class_name EventDirector
extends Node3D
## Dispara los eventos de la calle a la hora programada (GameState.street_events):
## inspector sanitario, ladrón y bus de turistas.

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
			Audio.play("phone", -4.0, 0.0)
			return spawner.spawn_passerby(true, "influencer")
	return null


func _cart_x() -> float:
	return cart.global_position.x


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
