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
	return true
