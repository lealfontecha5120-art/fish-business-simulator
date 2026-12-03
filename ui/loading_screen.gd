class_name LoadingScreen
extends CanvasLayer
## Pantalla de carga (Fase 12, G2). Al cambiar de lugar:
## 1. carga la escena en segundo plano (en otro hilo: la ventana no se congela) y muestra el avance;
## 2. arma la escena detrás de la pantalla;
## 3. la deja dibujarse unos cuadros con una muestra de lo que aparece después (Warmup): los materiales,
##    partículas y efectos se preparan aquí y no dan un tirón la primera vez que salen en el juego;
## 4. se desvanece.
## Mientras tapa, el juego queda en pausa: la escena vieja no sigue andando (ni corre el reloj del día) y la
## nueva arranca cuando ya se ve. Sin pantalla (pruebas automáticas) cambia de escena como antes.

## Lo mínimo que se ve la pantalla (para que no sea un parpadeo).
const MIN_SECONDS := 0.35
## Cuadros que se dibuja la muestra (las partículas necesitan uno para moverse y otro para dibujarse).
const WARM_FRAMES := 4
const FADE_SECONDS := 0.3

## Ya se ve la escena nueva (empieza a desvanecerse la pantalla).
signal loaded

## true mientras la pantalla tapa la escena.
static var busy := false
## Desde cuándo (ms). Una carga que lleva más de STALE_MS ya no frena otro cambio de escena: nunca se traba.
static var _busy_since := 0
const STALE_MS := 30000

var target_path := ""
var _bar: ProgressBar
var _root: Control


## Cambia a la escena de `path` con la pantalla de carga.
static func change_scene(tree: SceneTree, path: String) -> void:
	if DisplayServer.get_name() == "headless":
		tree.change_scene_to_file(path)
		return
	if busy and Time.get_ticks_msec() - _busy_since < STALE_MS:
		# Ya se está cargando un lugar: el segundo pedido se ignora (G2, ronda 1: antes cambiaba de escena
		# directo y los dos lugares empezaban el día, cobrando el permiso dos veces).
		push_warning("LoadingScreen: ya se está cargando un lugar; no se cambia a %s" % path)
		return
	var screen := LoadingScreen.new()
	screen.target_path = path
	tree.root.add_child(screen)


## Carga `path` en otro hilo, un cuadro a la vez (llama `progress` con el avance, de 0 a 1). Devuelve la
## escena, o null si no se pudo cargar así.
static func load_in_background(tree: SceneTree, path: String, progress := Callable()) -> PackedScene:
	# Un solo hilo de carga: con varios, el orden de carga cambia de una vez a otra.
	if ResourceLoader.load_threaded_request(path) != OK:
		return null
	var done := []
	while true:
		await tree.process_frame
		var status := ResourceLoader.load_threaded_get_status(path, done)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			return ResourceLoader.load_threaded_get(path) as PackedScene
		if status != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return null
		if progress.is_valid() and not done.is_empty():
			progress.call(float(done[0]))
	return null


## Dibuja `frames` cuadros la muestra de lo que sale después en `scene` y la quita (ver Warmup).
static func warm_up(tree: SceneTree, scene: Node, frames := WARM_FRAMES, progress := Callable()) -> void:
	var warm := Warmup.start(scene)
	for i in frames:
		await tree.process_frame
		if progress.is_valid():
			progress.call(float(i + 1) / frames)
	Warmup.finish(warm)
	# Y una vuelta de la cámara: lo que hay alrededor (G2).
	await Warmup.look_around(tree, scene)


func _ready() -> void:
	busy = true
	_busy_since = Time.get_ticks_msec()
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	_root = Control.new()
	_root.theme = UIStyle.get_theme()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = Color(UIStyle.COLOR_PANEL, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 24)
	center.add_child(box)
	var logo := GameLogo.new()
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(logo)
	var label := Label.new()
	label.text = "LOADING"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(minf(560.0, get_viewport().get_visible_rect().size.x * 0.6), 22)
	_bar.max_value = 1.0
	_bar.show_percentage = false
	# Turquesa de la interfaz sobre el azul del panel (el gris de Godot casi no se veía).
	var fill := StyleBoxFlat.new()
	fill.bg_color = UIStyle.COLOR_ACCENT
	fill.set_corner_radius_all(6)
	var back := StyleBoxFlat.new()
	back.bg_color = UIStyle.COLOR_BUTTON
	back.set_corner_radius_all(6)
	_bar.add_theme_stylebox_override("fill", fill)
	_bar.add_theme_stylebox_override("background", back)
	box.add_child(_bar)
	if target_path != "":
		_run.call_deferred()


func _run() -> void:
	var start := Time.get_ticks_msec()
	var tree := get_tree()
	var packed := await load_in_background(tree, target_path, func(v: float) -> void: _bar.value = 0.6 * v)
	if packed == null:
		_fallback()
		return
	_bar.value = 0.65
	await tree.process_frame
	var scene := packed.instantiate()
	if scene == null:
		_fallback()
		return
	_bar.value = 0.75
	tree.change_scene_to_node(scene)
	await tree.process_frame
	await tree.process_frame
	# La escena ya está detrás de la pantalla: se dibuja con la muestra de lo que sale después.
	await warm_up(tree, scene, WARM_FRAMES, func(v: float) -> void: _bar.value = 0.8 + 0.2 * v)
	while Time.get_ticks_msec() - start < MIN_SECONDS * 1000.0:
		await tree.process_frame
	_finish()
	var tween := create_tween()
	tween.tween_property(_root, "modulate:a", 0.0, FADE_SECONDS)
	tween.tween_callback(queue_free)


## Mientras carga no pasa nada de lo que se toque (ni Esc abre la pausa de la escena vieja o de la nueva).
func _input(_event: InputEvent) -> void:
	if busy:
		get_viewport().set_input_as_handled()


func _finish() -> void:
	busy = false
	# Si la escena nueva abrió un menú mientras cargaba (los menús pausan el juego), sigue en pausa.
	var menu_open := false
	for m in get_tree().get_nodes_in_group(GameMenu.GROUP):
		if (m as CanvasItem).is_visible_in_tree():
			menu_open = true
	get_tree().paused = menu_open
	loaded.emit()


## Si la pantalla sale antes de terminar (no debería), no deja la carga marcada ni el juego en pausa.
func _exit_tree() -> void:
	if busy:
		busy = false
		if get_tree():
			get_tree().paused = false


## Si algo falla al cargar en segundo plano, se cambia de escena como antes (nunca se queda trabado).
func _fallback() -> void:
	_finish()
	get_tree().change_scene_to_file(target_path)
	queue_free()
