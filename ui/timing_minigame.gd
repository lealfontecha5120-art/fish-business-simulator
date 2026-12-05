class_name TimingMinigame
extends GameMenu
## Minijuego de precisión para reparaciones (tubería, electricidad): una aguja va y viene;
## hay que pulsar E (o clic) cuando está en la zona verde. Se necesitan 3 aciertos;
## un error resta uno. Las mejores herramientas hacen la zona más ancha.

signal finished(success: bool)

const BAR_WIDTH := 640.0
const HITS_NEEDED := 3
## Margen justo a cada lado de la zona verde (fracción de la barra): media aguja (4 px), así cuenta
## cuando la aguja toca la zona (con 0,02 contaba hasta con la aguja entera afuera).
const GRACE := 4.0 / BAR_WIDTH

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
## Aciertos como puntos grandes, además del texto (dibujados: las fuentes del juego no traen ● ni ○).
var _pips: Pips


func _init() -> void:
	# Pausa el juego pero es de reflejos: con 30 FPS la aguja saltaba el doble y era más difícil (G1).
	add_to_group(Settings.FULL_FPS_GROUP)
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
	_needle.size = Vector2(8, 56)
	bar.add_child(_needle)
	_pips = Pips.new()
	column.add_child(_pips)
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
	# Fase 22 (P-06): con "Ayuda en los minijuegos" la aguja va a la mitad, la zona es más ancha y fallar no resta
	# (era obligatorio para abrir el local y pedía reflejos de 0,15 a 0,3 s).
	if assisted():
		speed *= 0.5
		zone_width = minf(zone_width * 1.6, 0.5)
	_new_zone()
	open()


static func assisted() -> bool:
	return bool(Settings.get_value("minigame_assist"))


func refresh() -> void:
	if target == null:
		return
	_title.text = tr(LocalData.TASK_KEYS[target.task])
	_update_view()


func _new_zone() -> void:
	zone_center = randf_range(zone_width, 1.0 - zone_width)


func _update_view() -> void:
	_help.text = Settings.key_text(tr("MINIGAME_HELP")) % [hits, HITS_NEEDED]
	_pips.set_state(hits, HITS_NEEDED)
	_zone.position = Vector2((zone_center - zone_width * 0.5) * BAR_WIDTH, 0)
	_zone.size = Vector2(zone_width * BAR_WIDTH, 44)
	_needle.position = Vector2(needle * BAR_WIDTH - 4, -6)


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
	var hit := absf(pos - zone_center) <= zone_width * 0.5 + GRACE
	# Cada acierto suena un poco más agudo; el error, un golpe sordo (Fase 12, Paso 3).
	# El destello de la zona (claro al acertar, rojo al fallar) no sale con "Reducir movimiento y
	# destellos"; los aciertos se ven igual en los puntos y el texto, y se oyen.
	var flash := not UIStyle.reduce_motion()
	if hit:
		hits += 1
		if flash:
			_zone.color = UIStyle.good(Color(0.6, 1.0, 0.6))
		_new_zone()
		Audio.play("done" if hits >= HITS_NEEDED else "step", -4.0, 0.02, 0.05, 1.0 + 0.15 * hits)
	else:
		if not assisted():
			hits = maxi(hits - 1, 0)
		if flash:
			_zone.color = UIStyle.bad(Color(1.0, 0.4, 0.35))
		Audio.play("slap", -6.0, 0.0, 0.05, 0.7)
	if flash:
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


## Puntos de avance: llenos los aciertos y vacíos los que faltan.
class Pips extends Control:
	var filled := 0
	var total := 3

	func _init() -> void:
		custom_minimum_size = Vector2(0, 32)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_state(f: int, t: int) -> void:
		if f != filled or t != total:
			filled = f
			total = t
			queue_redraw()

	func _draw() -> void:
		var r := 11.0
		var gap := 16.0
		var width := total * r * 2.0 + (total - 1) * gap
		var x0 := (size.x - width) * 0.5 + r
		for i in total:
			var c := Vector2(x0 + i * (r * 2.0 + gap), size.y * 0.5)
			if i < filled:
				draw_circle(c, r, UIStyle.COLOR_HIGHLIGHT, true, -1.0, true)
			else:
				draw_arc(c, r - 1.5, 0.0, TAU, 32, UIStyle.COLOR_HIGHLIGHT, 3.0, true)
