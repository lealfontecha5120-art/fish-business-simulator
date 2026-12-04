class_name TrashCan
extends StaticBody3D
## Caneca de basura: aquí se bota el pescado dañado (para que el inspector no multe).


func get_interaction_text() -> String:
	return tr("TRASH_NAME")


func interact(_player: Node) -> void:
	pass


func can_receive(item: PickableItem) -> bool:
	return item is FishItem


func get_receive_text(item: PickableItem) -> String:
	return tr("PROMPT_TRASH") if item is FishItem else ""


func receive(item: PickableItem) -> bool:
	if not can_receive(item):
		return false
	GameState.stats["discarded"] += 1
	GameState.report(tr("TRASH_DONE"))
	item.queue_free()
	# Fase 19 (aspecto 3): un poco de polvo y la caneca que se sacude (antes no respondía nada más que el golpe).
	AmbientFx.sparkle_at(self, to_global(Vector3(0, 0.95, 0)), Color(0.78, 0.74, 0.62), 12, 1.8)
	_shake()
	return true


## La tapa salta (o, si no hay tapa, la caneca se aplasta un poco) y vuelve: solo dibujo, no la forma de choque.
func _shake() -> void:
	var lid := get_node_or_null("Lid") as Node3D
	var piece: Node3D = lid
	if piece == null:
		for child in get_children():
			if child is MeshInstance3D:
				piece = child
				break
	if piece == null:
		return
	var tween := create_tween()
	if lid:
		# La posición de reposo se guarda una vez: si se bota otro pescado a media sacudida, la tapa no se va subiendo.
		if not lid.has_meta("rest"):
			lid.set_meta("rest", lid.position)
		var rest: Vector3 = lid.get_meta("rest")
		lid.position = rest + Vector3(0, 0.14 * UIStyle.motion_scale(), 0)
		tween.tween_property(lid, "position", rest, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	else:
		var m := UIStyle.motion_scale()
		piece.scale = Vector3(1.0 + 0.06 * m, 1.0 - 0.06 * m, 1.0 + 0.06 * m)
		tween.tween_property(piece, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
