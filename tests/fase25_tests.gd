extends Node
## Pruebas de la Fase 25: el texto que hay que leer también en la interfaz (aspecto 7b) y la comodidad (P-50, P-80).

var runner: Node


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _run()


func _run() -> void:
	print("== Pruebas de la Fase 25 ==")
	await _test_queue_card()


## P-41: la tarjeta "Fila" dice el pedido de los primeros de la fila y la oferta de quien regatea, aunque los globos 3D
## queden tapados; se apaga con la opción y no sale en la finca.
func _test_queue_card() -> void:
	print("-- Fase 25: la fila en la interfaz")
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	var site: WorkSite = load("res://world/zones/barrio.tscn").instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	await get_tree().process_frame
	site.spawner.auto_spawn = false
	var hud: Node = site.get("hud")
	check(hud.call("queue_text") == "", "sin nadie en la fila, la tarjeta no sale")
	var orders: Array[FishOrder] = []
	for i in 5:
		var c := site.spawner.spawn_passerby(true, "habitual")
		var order := FishOrder.new("mojarra", FishOrder.Prep.WHOLE)
		orders.append(order)
		site.spawner.add_to_queue(c, order)
	for c in site.spawner.queue:
		c.state = Customer.State.WAITING
	var text: String = hud.call("queue_text")
	var first := site.spawner.queue[0]
	check(text.begins_with(tr("HUD_QUEUE_TITLE")) and text.contains(tr("HUD_QUEUE_ROW") % [1, first.get_type_name(), first.get_order_text()]),
		"la tarjeta dice el pedido del primero de la fila")
	check(text.contains(tr("HUD_QUEUE_ROW") % [3, site.spawner.queue[2].get_type_name(), site.spawner.queue[2].get_order_text()])
		and not text.contains("4. ") and text.contains(tr("HUD_QUEUE_MORE") % 2), "muestra tres y cuenta los demás")
	var fish := FishItem.create(GameState.get_species("mojarra"), 1.0, 100.0)
	add_child(fish)
	first.start_haggle(fish, 10.0, 8.0, 0.0)
	text = hud.call("queue_text")
	check(text.contains(tr("HUD_QUEUE_HAGGLE") % [first.get_type_name(), GameState.format_money(8.0), GameState.format_money(10.0)]),
		"quien regatea sale con su oferta y el precio de la pizarra")
	hud.call("_update_status")
	check(hud.get("_queue_card").visible, "la tarjeta se ve")
	var before: bool = Settings.get_value("queue_card")
	Settings.set_value("queue_card", false)
	check(hud.call("queue_text") == "", "con la opción apagada, no sale")
	Settings.set_value("queue_card", before)
	site.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
