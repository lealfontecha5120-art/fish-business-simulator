extends CanvasLayer
## Fundido a negro al empezar cada día (autoload "ScreenFade"). Solo es visual: no retrasa
## nada del juego, así que la lógica del día sigue igual.

var _rect: ColorRect
var _tween: Tween


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.color = Color(0.02, 0.05, 0.08, 0.0)
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)


## Empieza en negro y se aclara (al empezar un día o al llegar a otra escena).
func fade_in(seconds := 0.8) -> void:
	if _tween:
		_tween.kill()
	_rect.color.a = 1.0
	_tween = create_tween()
	_tween.tween_property(_rect, "color:a", 0.0, seconds).set_trans(Tween.TRANS_SINE)


func get_alpha() -> float:
	return _rect.color.a
