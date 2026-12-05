class_name ShopInspection
extends Node3D
## Higiene e inspección sanitaria de la pescadería abierta.
## - Escamar y eviscerar en el local puede dejar escamas y sangre en el piso (manchas).
##   Se limpian manteniendo clic, como la suciedad de la renovación. Quedan de un día a otro.
## - Algunos días llega el inspector sanitario: revisa las manchas y el pescado dañado
##   del inventario. Si aprueba, sube la reputación; si no, multa y baja la reputación.

const MAX_MESSES := 10

var site: RenovationSite
var manager: ShopManager
var stock: ShopStock
## Minuto del día en que llega el inspector hoy (-1 = hoy no viene).
var minute := -1.0
## Resultado de hoy (-1 = no hubo inspección).
var score := -1
var inspector: ShopInspectorNpc
var _messes_root: Node3D


func setup(p_site: RenovationSite, p_manager: ShopManager, p_stock: ShopStock) -> void:
	site = p_site
	manager = p_manager
	stock = p_stock
	if _messes_root == null:
		_messes_root = Node3D.new()
		_messes_root.name = "Messes"
		add_child(_messes_root)


## Al empezar el día: decide si viene el inspector y restaura las manchas guardadas.
func start_day(saved_messes: Array) -> void:
	var b := GameState.balance
	score = -1
	if is_instance_valid(inspector):
		inspector.queue_free()
	inspector = null
	minute = randf_range(b.shop_inspection_earliest_hour * 60.0, b.shop_inspection_latest_hour * 60.0) \
		if randf() < b.shop_inspection_chance else -1.0
	for m in get_messes():
		m.queue_free()
	# Cada mancha: [x, z] o [x, z, avance de la limpieza] (las partidas viejas no tienen el avance).
	for pos in saved_messes:
		if pos is Array and (pos as Array).size() >= 2:
			var mess := _add_mess(Vector3(float(pos[0]), 0.0, float(pos[1])))
			if (pos as Array).size() >= 3:
				mess.add_progress(clampf(float(pos[2]), 0.0, 0.99))


func _process(_delta: float) -> void:
	if GameState.day_running and minute >= 0.0 and score < 0 and not is_instance_valid(inspector) and GameState.time_minutes >= minute:
		start_inspection()


# --- Manchas ----------------------------------------------------------------

func get_messes() -> Array[ShopMess]:
	var result: Array[ShopMess] = []
	if _messes_root:
		for child in _messes_root.get_children():
			if child is ShopMess and not (child as ShopMess).cleaned and not child.is_queued_for_deletion():
				result.append(child)
	return result


## Se llama cuando se hace un paso de preparación en el local (jugador o ayudante).
func on_prep_step(step: int, near: Vector3, roll := -1.0) -> ShopMess:
	if step != FishOrder.Step.SCALE and step != FishOrder.Step.GUT:
		return null
	if roll < 0.0:
		roll = randf()
	if roll >= GameState.balance.shop_mess_chance or get_messes().size() >= MAX_MESSES:
		return null
	var offset := Vector3(randf_range(-0.5, 0.5), 0.0, randf_range(-0.5, 0.5))
	return _add_mess(near + offset)


func _add_mess(pos: Vector3) -> ShopMess:
	var l := site.local if site else null
	if l:
		pos.x = clampf(pos.x, l.room_min.x + 0.3, l.room_max.x - 0.3)
		pos.z = clampf(pos.z, l.room_min.y + 0.3, l.room_max.y - 0.3)
	var mess := ShopMess.create()
	_messes_root.add_child(mess)
	mess.position = Vector3(pos.x, 0.0, pos.z)
	return mess


func export_messes() -> Array:
	var result := []
	for m in get_messes():
		result.append([snappedf(m.position.x, 0.01), snappedf(m.position.z, 0.01), snappedf(m.progress, 0.01)])
	return result


# --- Inspección -------------------------------------------------------------

func start_inspection() -> void:
	inspector = ShopInspectorNpc.new()
	inspector.name = "Inspector"
	add_child(inspector)
	var target: Vector3 = manager.register_spot if manager.register_spot != null else manager.entrance
	inspector.position = manager.entrance
	inspector.walk(manager.path_between(manager.entrance, target))
	inspector.arrived.connect(_on_inspector_arrived, CONNECT_ONE_SHOT)
	GameState.report(tr("SHOP_INSPECTOR_ARRIVES"))


func _on_inspector_arrived() -> void:
	evaluate()
	inspector.show_result(score, score >= GameState.balance.shop_inspection_pass_score)
	inspector.walk(manager.path_to_exit(inspector.position), GameState.balance.shop_inspection_seconds)


## Puntaje de 0 a 100 según las manchas y el pescado dañado. Aplica premio o multa.
func evaluate() -> int:
	var b := GameState.balance
	var bad := 0
	for f in stock.get_fish():
		if f.get_quality() == Economy.Quality.BAD:
			bad += 1
	score = clampi(100 - get_messes().size() * b.shop_inspection_mess_penalty - bad * b.shop_inspection_bad_fish_penalty, 0, 100)
	GameState.stats["shop_inspection"] = score
	if score >= b.shop_inspection_pass_score:
		GameState.change_reputation(b.rep_shop_inspection_pass)
		GameState.stats["inspections_passed"] = int(GameState.stats.get("inspections_passed", 0)) + 1
		GameState.report(tr("SHOP_INSPECTION_PASS") % score)
		GameState.check_goals()
	else:
		var paid := GameState.charge_fine(b.shop_inspection_fine)
		GameState.change_reputation(b.rep_shop_inspection_fail)
		GameState.stats["inspection_rep"] = float(GameState.stats.get("inspection_rep", 0.0)) - b.rep_shop_inspection_fail
		GameState.report(tr("SHOP_INSPECTION_FAIL") % [score, GameState.fine_text(b.shop_inspection_fine, paid)])
	return score
