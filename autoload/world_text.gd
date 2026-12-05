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


func _ready() -> void:
	# Los menús pausan el juego: este nodo sigue trabajando para esconder los letreros detrás de ellos (jurado de
	# accesibilidad de la Fase 21, ronda 2: con el juego en pausa no se escondían).
	process_mode = Node.PROCESS_MODE_ALWAYS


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
	if _hidden.is_empty():
		_declutter(cam)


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
	# Con el menú abierto se revisa cada medio segundo: los letreros que aparecen después (las líneas de la finca, un
	# cliente nuevo) también se esconden (jurado de accesibilidad de la Fase 21, A11).
	if menu_open and (_hidden.is_empty() or Engine.get_process_frames() % 30 == 0):
		for node in site.find_children("*", "Label3D", true, false):
			var label := node as Label3D
			if label.transparency < 1.0 or _faded.has(label):
				label.transparency = 1.0
				_hidden.append(label)
	elif not menu_open and not _hidden.is_empty():
		for label in _hidden:
			if is_instance_valid(label):
				label.transparency = 0.0
		_hidden.clear()
		_faded.clear()


## Fase 21, segunda vuelta (jurado: A1, A4, A7; J1, J2; P-41, P-74): los textos del mundo no se encima. Cada cuadro,
## el que importa más (los globos de los clientes, después lo escrito de cerca, después las indicaciones) y, entre
## iguales, el más cercano, se ve entero; el que queda debajo de otro, debajo del aviso de arriba o cortado por el borde
## de la pantalla se atenúa (FADED) hasta que quede espacio.
## Escondido: atenuado (al 80 % y al 92 %) todavía cruzaba el texto que gana (jurado, rondas 2 y 3).
const FADED := 1.0
## Lo que dice un cliente (su pedido, su oferta) gana; después lo escrito de cerca (el pedido en la tabla, la pizarra);
## al final los nombres de los objetos ("Caneca de basura") y las indicaciones.
static func rank(label: Label3D) -> int:
	var node: Node = label.get_parent()
	for i in 3:
		if node == null:
			break
		if node is Customer:
			return 0
		node = node.get_parent()
	return 1 if str(label.get_meta(ArtText.META_SIZE)) == "near" else 2
var _faded: Array[Label3D] = []


func _declutter(cam: Camera3D) -> void:
	var view := get_viewport().get_visible_rect()
	var focal := view.size.y / (2.0 * tan(deg_to_rad(cam.fov) * 0.5))
	var to_cam := cam.global_transform.affine_inverse()
	var taken: Array[Rect2] = []
	var site := get_tree().get_first_node_in_group(&"day_site")
	var hud: Node = site.get("hud") if site else null
	if hud and hud.get("_toast_card") and (hud._toast_card as Control).is_visible_in_tree():
		taken.append((hud._toast_card as Control).get_global_rect())
	var items: Array = []
	for node in get_tree().get_nodes_in_group(GROUP):
		var label := node as Label3D
		if label == null or not label.is_visible_in_tree() or label.text.strip_edges() == "":
			continue
		var depth := -(to_cam * label.global_position).z
		if depth < 0.1:
			continue
		var r := screen_rect(label, cam, focal, depth)
		items.append([rank(label), depth, label, r])
	items.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var faded: Array[Label3D] = []
	for item in items:
		var r: Rect2 = item[3]
		var label: Label3D = item[2]
		if not view.encloses(r) or taken.any(func(o: Rect2) -> bool: return overlaps(o, r)):
			faded.append(label)
			label.transparency = FADED
		else:
			taken.append(r)
	# Los que este nodo escondió y ya no se tapan vuelven a verse (se lleva la lista: la transparencia sola no dice
	# quién la puso).
	for label in _faded:
		if is_instance_valid(label) and not faded.has(label):
			label.transparency = 0.0
	_faded = faded


## El rectángulo que ocupa un texto en la pantalla (en las coordenadas de la interfaz).
## Se mide con la letra (la caja de Godot de un texto que mira a la cámara es un cubo más grande que el texto).
static func screen_rect(label: Label3D, cam: Camera3D, focal: float, depth: float) -> Rect2:
	var font := label.font if label.font else ThemeDB.fallback_font
	var wrap := label.width if label.autowrap_mode != TextServer.AUTOWRAP_OFF else -1.0
	# El texto que se ve (traducido), no la clave: "TRASH_NAME" mide la mitad que "Caneca de basura" (ronda 2, B2).
	var shown := label.atr(label.text) if label.auto_translate_mode != Node.AUTO_TRANSLATE_MODE_DISABLED else label.text
	var text_size := font.get_multiline_string_size(shown, HORIZONTAL_ALIGNMENT_CENTER, wrap, label.font_size)
	var world := text_size * label.pixel_size * label.global_basis.get_scale().x
	var center := cam.unproject_position(label.global_position)
	var half := world * focal / depth * 0.5
	return Rect2(center - half, half * 2.0)


## Se encima si se cruzan en más de una quinta parte del más chico.
static func overlaps(a: Rect2, b: Rect2) -> bool:
	var i := a.intersection(b)
	return i.get_area() > 0.2 * minf(a.get_area(), b.get_area())
