class_name RenoPaintPanel
extends RenoObject
## Una pared que se puede pintar. Antes hay que limpiar sus manchas y resanar sus grietas.
## R (o clic derecho) cambia el color; mantener clic pinta. Se puede volver a pintar.

## Color elegido para esta pared (-1 = sin pintar).
var color_index := -1
var _from_color := Color.WHITE


func _ready() -> void:
	super._ready()
	collision_layer = 17  # pared sólida (mundo) + objeto de renovación
	task = "paint"


func apply_done() -> void:
	done = true
	if particles_color.a > 0.0 and _particles:
		_particles.emitting = false


## Aplica un color guardado (al cargar) o recién pintado.
func set_paint(index: int) -> void:
	color_index = index
	_material.albedo_color = RenovationSite.PAINT_COLORS[index]
	progress = 0.0


func _target_index() -> int:
	return site.paint_color_index if site else 0


## Las manchas y grietas de esta pared tienen panel_id igual al nombre de la pared.
func is_blocked() -> bool:
	return site != null and not site.is_panel_clean(get_object_id())


func needs_work() -> bool:
	return _target_index() != color_index and not is_blocked() and GameState.can_afford(material_cost())


func work(delta: float) -> void:
	if not needs_work():
		return
	if progress <= 0.0:
		_from_color = _material.albedo_color
	progress = minf(progress + delta / work_seconds(), 1.0)
	_material.albedo_color = _from_color.lerp(RenovationSite.PAINT_COLORS[_target_index()], progress)
	if progress >= 1.0:
		_finish_paint()


func _finish_paint() -> void:
	if not GameState.spend_materials(material_cost()):
		_material.albedo_color = _from_color
		progress = 0.0
		return
	var first_time := not done
	set_paint(_target_index())
	if site:
		site.on_panel_painted(self, first_time)


func finish() -> bool:
	return false


func offer_extra_interact(_player: Node) -> void:
	if site:
		site.cycle_paint_color(1)


func secondary_interact(_player: Node) -> void:
	if site:
		site.cycle_paint_color(-1)


func get_interaction_text() -> String:
	if is_blocked():
		return tr("RENO_PAINT_BLOCKED")
	var color_name := tr(RenovationSite.PAINT_COLOR_KEYS[_target_index()])
	if _target_index() == color_index:
		return tr("RENO_PAINT_SAME") % color_name
	var cost := material_cost()
	if not GameState.can_afford(cost):
		return tr("RENO_NEEDS_MONEY") % GameState.format_money(cost)
	return Settings.key_text(tr("RENO_ACTION_PAINT")) % [color_name, int(progress * 100)] + "    " \
		+ tr("RENO_COST") % GameState.format_money(cost)
