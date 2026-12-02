class_name TimingMinigame
extends GameMenu
## Minijuego de precisión para reparaciones (tubería, electricidad): una aguja va y viene;
## hay que pulsar E (o clic) cuando está en la zona verde. Se necesitan 3 aciertos;
## un error resta uno. Las mejores herramientas hacen la zona más ancha.

signal finished(success: bool)

const BAR_WIDTH := 640.0
const HITS_NEEDED := 3

var target: RenoObject
var hits := 0
var needle := 0.0
var zone_center := 0.5
var zone_width := 0.18
var speed := 0.9

var _direction := 1.0
var _title: Label
var _help: Label
var _zone: ColorRect
var _needle: ColorRect
var _flash := 0.0
var _cancel: Button


func _init() -> void:
	panel_width = 760.0


func _build(column: VBoxContainer) -> void:
	_title = make_label("", 0, false)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", UIStyle.SIZE_SUBTITLE)
	_title.add_theme_font_override("font", UIStyle.font_title(700))  # títulos en Baloo 2
	column.add_child(_title)
	_help = make_label("", 0, false)
	_help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_help)
	var bar := ColorRect.new()
	bar.color = Color(0.2, 0.22, 0.26)
	bar.custom_minimum_size = Vector2(BAR_WIDTH, 44)
	bar.size_flags_horizontal = SIZE_SHRINK_CENTER
	column.add_child(bar)
	_zone = ColorRect.new()
	_zone.color = Color(0.3, 0.8, 0.4)
	bar.add_child(_zone)
	_needle = ColorRect.new()
	_needle.color = Color(1, 1, 1)
	_needle.size = Vector2(6, 56)
	bar.add_child(_needle)
	_cancel = UIStyle.make_button("MINIGAME_CANCEL")
	_cancel.size_flags_horizontal = SIZE_SHRINK_CENTER
	# Sin foco: A o Espacio son aciertos, no "Cancelar" (B o Esc cancelan; el ratón también).
	_cancel.focus_mode = FOCUS_NONE
	_cancel.pressed.connect(close)
	column.add_child(_cancel)


func start_for(o: RenoObject) -> void:
	target = o
	hits = 0
	needle = 0.0
	_direction = 1.0
	var skill := GameState.tool_effect("repair_speed")
	zone_width = clampf(0.16 * skill, 0.12, 0.4)
	speed = 1.1 if o.task == "electric" else 0.8
	_new_zone()
	open()


func refresh() -> void:
	if target == null:
		return
	_title.text = tr(LocalData.TASK_KEYS[target.task])
	_update_view()


func _new_zone() -> void:
	zone_center = randf_range(zone_width, 1.0 - zone_width)


func _update_view() -> void:
	_help.text = Settings.key_text(tr("MINIGAME_HELP")) % [hits, HITS_NEEDED]
	_zone.position = Vector2((zone_center - zone_width * 0.5) * BAR_WIDTH, 0)
	_zone.size = Vector2(zone_width * BAR_WIDTH, 44)
	_needle.position = Vector2(needle * BAR_WIDTH - 3, -6)


func _process(delta: float) -> void:
	if not visible:
		return
	needle += _direction * speed * delta
	if needle >= 1.0 or needle <= 0.0:
		needle = clampf(needle, 0.0, 1.0)
		_direction = -_direction
	if _flash > 0.0:
		_flash -= delta
		if _flash <= 0.0:
			_zone.color = Color(0.3, 0.8, 0.4)
	_update_view()


## Pulsar en la posición actual de la aguja (o en `at`, para las pruebas).
func press(at := -1.0) -> bool:
	var pos := needle if at < 0.0 else at
	var hit := absf(pos - zone_center) <= zone_width * 0.5
	if hit:
		hits += 1
		_zone.color = Color(0.6, 1.0, 0.6)
		_new_zone()
	else:
		hits = maxi(hits - 1, 0)
		_zone.color = Color(1.0, 0.4, 0.35)
	_flash = 0.25
	if hits >= HITS_NEEDED:
		var o := target
		close()
		if o:
			o.finish()
		finished.emit(true)
	_update_view()
	return hit


## El clic izquierdo en cualquier parte (menos en "Cancelar") también cuenta: la interfaz se
## lo quedaría antes de llegar a _unhandled_input.
func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventMouseButton:
		return
	var mb := event as InputEventMouseButton
	if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and not _cancel.get_global_rect().has_point(_cancel.get_global_mouse_position()):
		press()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("interact") or event.is_action_pressed("jump")):
		press()
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)
