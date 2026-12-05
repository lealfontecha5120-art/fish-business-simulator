extends Node
## Fase 21 (P-04): el texto que flota en el mundo crece con "Tamaño del texto" y tiene un mínimo en pantalla.
## Los globos de los clientes, la pizarra, el avance en la tabla y las indicaciones medían de 4 a 8 px de alto de
## mayúscula a 1280×800 (Valve pide 9 o más). Cada cuadro, cada texto de esos tamaños (los que ArtText pone en el
## grupo GROUP) se agranda lo que le falte para medir MIN_PX en pantalla, multiplicado por la opción del tamaño del
## texto, hasta un tope por tamaño (más grande taparía la fila o la tabla). Los letreros de los negocios no cambian.
## Se cambia `pixel_size` (no la escala del nodo): el texto se agranda entero, con su contorno y su ancho de línea.

const GROUP := &"art_text_min"
const META_BASE := &"art_text_base_pixel"
const MIN_PX := 9.0
## Lo más que crece cada tamaño (hint, bubble, near), con el texto al 100 %; con la opción al 120 % crece eso × 1,2.
const MAX_GROW := {"hint": 1.3, "bubble": 1.4, "near": 2.0}

## Sin pantalla (pruebas y robots) no hay cámara que mida: el texto queda en su tamaño de siempre.
## Para medir el antes: medir_texto con la variable de entorno sin_texto_minimo=1.
var enabled := DisplayServer.get_name() != "headless" and not OS.has_environment("sin_texto_minimo")


## Textos del mundo que se escondieron porque hay un menú abierto (P-52).
var _hidden: Array[Label3D] = []


func _process(_delta: float) -> void:
	if not enabled:
		return
	_hide_behind_menus()
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var height := float(get_window().size.y)
	var focal := height / (2.0 * tan(deg_to_rad(cam.fov) * 0.5))
	var ui := float(Settings.get_value("ui_scale"))
	var to_cam := cam.global_transform.affine_inverse()
	for node in get_tree().get_nodes_in_group(GROUP):
		var label := node as Label3D
		if label == null or not label.is_visible_in_tree():
			continue
		label.pixel_size = float(label.get_meta(META_BASE)) * grow(label, to_cam, focal, ui)


## Cuánto se agranda un texto: lo que le falte para MIN_PX × ui (al menos ui), con su tope.
static func grow(label: Label3D, to_cam: Transform3D, focal: float, ui: float) -> float:
	var depth := maxf(-(to_cam * label.global_position).z, 0.1)
	var base := float(label.get_meta(META_BASE))
	var px := ArtText.cap_height_of(label) / label.pixel_size * base * focal / depth
	var cap := float(MAX_GROW.get(str(label.get_meta(ArtText.META_SIZE)), 1.0)) * maxf(ui, 1.0)
	return clampf(maxf(ui, MIN_PX * ui / maxf(px, 0.01)), minf(ui, 1.0), cap)


## Fase 21 (P-52): con un menú abierto (el resumen, el fin de la demo, la ferretería...), los letreros y globos del mundo
## no se ven detrás (antes el de la carretilla quedaba montado sobre el resumen). Se usa la transparencia del texto,
## no `visible`, que lo maneja cada objeto.
func _hide_behind_menus() -> void:
	var site := get_tree().get_first_node_in_group(&"day_site") as DaySite
	var menu_open := site != null and site.is_any_menu_open()
	if menu_open and _hidden.is_empty():
		for node in site.find_children("*", "Label3D", true, false):
			var label := node as Label3D
			if label.transparency < 1.0:
				label.transparency = 1.0
				_hidden.append(label)
	elif not menu_open and not _hidden.is_empty():
		for label in _hidden:
			if is_instance_valid(label):
				label.transparency = 0.0
		_hidden.clear()
