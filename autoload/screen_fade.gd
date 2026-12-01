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


## Carpeta donde se guardan las capturas (F12).
const SCREENSHOT_DIR := "user://capturas"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("screenshot"):
		var path := save_screenshot()
		if path != "":
			GameState.report(tr("HUD_SCREENSHOT_SAVED") % ProjectSettings.globalize_path(path))
		get_viewport().set_input_as_handled()


## Guarda lo que se ve en pantalla como PNG. Devuelve la ruta ("" si no se pudo).
func save_screenshot() -> String:
	if DisplayServer.get_name() == "headless":
		return ""  # Sin pantalla no hay imagen (pruebas automáticas).
	var image := get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		return ""
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SCREENSHOT_DIR))
	var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var path := "%s/captura_%s_%d.png" % [SCREENSHOT_DIR, stamp, Time.get_ticks_msec() % 1000]
	if image.save_png(path) != OK:
		return ""
	Audio.play("click", 0.0, 0.0)
	return path
