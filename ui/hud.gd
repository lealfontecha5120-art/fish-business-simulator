extends CanvasLayer
## Interfaz en pantalla durante el juego (Paso 7, docs/ESTILO.md, sección 5):
## - arriba a la derecha, una tarjeta con íconos: plata, día y hora; lugar, clima y temporada;
##   reputación, energía y ánimo. Debajo, el objetivo en su propia tarjeta;
## - abajo al centro, el aviso de lo que se mira, con cada tecla dibujada como una tecla (o como un
##   botón redondo si se juega con mando);
## - abajo a la derecha, la carretilla (o el avance de la renovación); abajo a la izquierda, la guía
##   del primer día y la ayuda de teclas; arriba al centro, los avisos; arriba a la izquierda, FPS;
## - la mira del centro se vuelve un anillo cuando hay algo que usar.
## Los textos son los mismos de antes (mismas claves de traducción).

const FPS_REFRESH_SECONDS := 0.25
## Fondo de las tarjetas: azul noche de la paleta, un poco transparente.
## Fase 22 (jurado de accesibilidad, ronda 1): casi opaca (antes 0,8): los letreros 3D se veían a través de los avisos.
const CARD_COLOR := Color(0.071, 0.129, 0.184, 0.95)
const KEY_COLOR := Color(0.9569, 0.9373, 0.902)

var _crosshair: Crosshair
var _prompt: Label
var _prompt_card: PanelContainer
var _prompt_anchor: Control
var _root: Control
var _bottom_left: Control
var _top_right: Control
var _toast_anchor: Control
var _ice_icon: HudIcon
var _ice_label: Label
var _prompt_box: VBoxContainer
var _fps: Label
var _fps_card: PanelContainer
var _toast: Label
var _toast_card: PanelContainer
var _help: Label
var _help_card: PanelContainer
## Texto completo del estado (lo usan las pruebas y el modo foto); en pantalla va con íconos.
var _status: Label
var _status_card: PanelContainer
var _money: Label
## Fase 19 (jurado de sensación): la plata de la última vez que se mostró, para que la cifra salte al cobrar.
var _shown_money := -1.0
var _money_tween: Tween
## Fase 18 (revisión del jurado, ronda 2): lo que se le debe al vecino, debajo de la reputación, solo mientras hay deuda.
var _debt: Label
var _day: Label
var _time: Label
var _place: Label
var _weather: Label
var _weather_icon: HudIcon
var _season: Label
var _season_icon: HudIcon
var _reputation: Label
var _energy: Label
var _mood: Label
var _tired: Label
var _objective: Label
var _objective_card: PanelContainer
var _cart_label: Label
var _cart_icon: HudIcon
var _cart_card: PanelContainer
## Fase 25 (P-41, aspecto 7b): la fila en la interfaz (los pedidos de los primeros y la oferta de quien regatea), para
## que se lean aunque un poste, el toldo o la cabeza del jugador tapen los globos 3D.
var _queue_card: PanelContainer
## Espacio que no se parte (el pedido de la tarjeta de la fila va en un solo renglón).
const NBSP := "\u00a0"
var _queue_label: Label
var _queue_title: Label
var _queue_haggle: Label
const QUEUE_ROWS := 3
const QUEUE_WIDTH := 430.0
## Avance de la guía del primer día ("Primer día · paso 2 de 5"), dentro de la tarjeta del objetivo.
var _tutorial: Label
## Desde el día 2 la ayuda de teclas empieza recogida en una línea ("F1: ver los controles").
var _help_full := true
## Lo que eligió el jugador con F1, para toda la sesión aunque cambie de lugar (cada lugar trae su HUD):
## -1 automático (completa el día 1 y recogida después), 0 recogida, 1 completa, 2 oculta.
static var help_mode := -1
var _fps_timer := 0.0
var _status_timer := 0.0
var _toast_time_left := 0.0
## Segundos que se ve un aviso importante (una explicación o la primera venta).
const IMPORTANT_SECONDS := 6.0
## Avisos en fila (Fase 12, Paso 2): ninguno tapa al que se está leyendo. Si hay otros esperando, uno
## común se acorta, pero no antes de alcanzar a leerlo; los importantes duran lo suyo. Lo que responde a
## una tecla (cámara, color de pintura...) sale de una vez, salvo encima de uno importante.
## Fase 18 (P-10): se lee con calma a unas 14 letras por segundo (antes se contaban 25: un aviso de 132 letras
## duraba 2,5 s). Cada aviso dura lo que se pidió, pero nunca menos que darse cuenta de que salió (1,5 s) más
## leerlo así, y la opción "Tiempo de lectura de los avisos" (Accesibilidad) lo estira hasta el doble.
const READ_CHARS_PER_SECOND := 14.0
const NOTICE_SECONDS := 1.5
const MIN_TOAST_SECONDS := 1.5
const MAX_TOAST_QUEUE := 6
var _toast_queue: Array[Dictionary] = []
## Subtítulos en pantalla (tarjetas con metadatos "text" y "left": segundos que le quedan).
var _captions: VBoxContainer
const CAPTION_SECONDS := 3.5
const CAPTION_COLOR := Color(0.04, 0.07, 0.1, 0.92)
const MAX_CAPTIONS := 3
var _toast_current := {}
var _toast_shown_for := 0.0


## Mira del centro: un punto, o un anillo cuando lo que se mira se puede usar.
class Crosshair extends Control:
	var active := false:
		set(value):
			if value != active:
				active = value
				queue_redraw()

	## Fase 22 (P-45): crece con "Tamaño de la mira" (100 a 200 %) y su borde oscuro es más ancho y más opaco (el
	## punto se perdía sobre el hielo, el cielo y las paredes claras).
	func _draw() -> void:
		var c := size * 0.5
		var s := float(Settings.get_value("crosshair_size"))
		var dark := Color(0.071, 0.129, 0.184, 0.9)
		if active:
			draw_arc(c, 11.0 * s, 0.0, TAU, 32, dark, 5.5 * s, true)
			draw_arc(c, 11.0 * s, 0.0, TAU, 32, Color(1.0, 0.9, 0.55), 2.5 * s, true)
		else:
			draw_circle(c, 5.5 * s, dark)
			draw_circle(c, 3.0 * s, Color(0.96, 0.97, 0.98))


func _ready() -> void:
	# Jurado de sensación (ronda 2): la plata salta en el mismo cuadro del cobro (el estado se refresca cada 0,2 s).
	GameState.money_changed.connect(_on_money_changed)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_root = root
	# Con un menú abierto el HUD se esconde (G6): antes asomaba cortado por los bordes del panel.
	var watcher := MenuWatcher.new()
	watcher.name = "MenuWatcher"
	watcher.hud = self
	add_child(watcher)

	_crosshair = Crosshair.new()
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_crosshair.custom_minimum_size = Vector2(64, 64)
	_crosshair.offset_left = -32
	_crosshair.offset_top = -32
	_crosshair.offset_right = 32
	_crosshair.offset_bottom = 32
	root.add_child(_crosshair)
	Settings.settings_changed.connect(_crosshair.queue_redraw)

	# Aviso de lo que se mira: abajo al centro, en una píldora con las teclas dibujadas.
	# Texto completo del aviso (oculto: en pantalla va en la píldora de abajo).
	_prompt = _make_label(root, "", UIStyle.SIZE_SECTION)
	_prompt.visible = false
	var prompt_anchor := CenterContainer.new()
	prompt_anchor.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt_anchor.offset_left = -700
	prompt_anchor.offset_right = 700
	prompt_anchor.offset_top = -250
	prompt_anchor.offset_bottom = -150
	prompt_anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(prompt_anchor)
	_prompt_anchor = prompt_anchor
	_prompt_card = _card(prompt_anchor, 22)
	_prompt_box = VBoxContainer.new()
	_prompt_box.add_theme_constant_override("separation", 6)
	_prompt_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_card.add_child(_prompt_box)
	_prompt_card.visible = false

	# Subtítulos de los sonidos importantes (Opciones, Fase 12 Paso 8): encima del aviso de abajo, el
	# más nuevo abajo; cada uno dura unos segundos.
	_captions = VBoxContainer.new()
	_captions.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_captions.offset_left = -560
	_captions.offset_right = 560
	_captions.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_captions.alignment = BoxContainer.ALIGNMENT_END
	_captions.add_theme_constant_override("separation", 6)
	_captions.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_captions)
	Audio.captioned.connect(show_caption)

	# Avisos: arriba, centrados en el espacio libre a la izquierda del estado y el objetivo (si no,
	# con el texto al 120 % se montaban debajo de la tarjeta de estado). Los largos saltan de línea.
	var toast_anchor := CenterContainer.new()
	toast_anchor.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	toast_anchor.offset_left = 20
	toast_anchor.offset_right = -680
	toast_anchor.offset_top = 28
	toast_anchor.offset_bottom = 160
	toast_anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(toast_anchor)
	_toast_anchor = toast_anchor
	_toast_card = _card(toast_anchor, 20)
	_toast = _make_label(_toast_card, "", UIStyle.SIZE_SECTION)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast.modulate = UIStyle.COLOR_HIGHLIGHT
	_toast_card.visible = false

	# FPS: arriba a la izquierda.
	_fps_card = _card(root, 10)
	_fps_card.position = Vector2(16, 14)
	_fps = _make_label(_fps_card, "", UIStyle.SIZE_DETAIL)
	_fps.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

	# Abajo a la izquierda: la ayuda de teclas. (La guía del primer día va dentro del objetivo: una sola
	# indicación a la vez, Fase 12.)
	var bottom_left := VBoxContainer.new()
	bottom_left.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	bottom_left.offset_left = 20
	bottom_left.offset_bottom = -16
	bottom_left.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_left.add_theme_constant_override("separation", 10)
	root.add_child(bottom_left)
	_bottom_left = bottom_left
	_help_card = _card(bottom_left, 12)
	(_help_card.get_theme_stylebox("panel") as StyleBoxFlat).bg_color.a = 0.6
	_help = _make_label(_help_card, "", UIStyle.SIZE_DETAIL)
	_help.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

	# Estado y objetivo apilados arriba a la derecha: el objetivo siempre queda debajo del estado.
	var top_right := VBoxContainer.new()
	top_right.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	top_right.offset_left = -660
	top_right.offset_right = -20
	top_right.offset_top = 16
	top_right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	top_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_right.alignment = BoxContainer.ALIGNMENT_BEGIN
	top_right.add_theme_constant_override("separation", 10)
	root.add_child(top_right)
	_top_right = top_right
	_status = _make_label(top_right, "", UIStyle.SIZE_TEXT)
	_status.visible = false
	_status.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_status_card = _card(top_right, 14)
	_status_card.size_flags_horizontal = Control.SIZE_SHRINK_END
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_card.add_child(rows)
	var row1 := _row(rows)
	_money = _chip(row1, HudIcon.Kind.MONEY, UIStyle.SIZE_SECTION, true)
	_day = _chip(row1, HudIcon.Kind.DAY, UIStyle.SIZE_TEXT)
	_time = _chip(row1, HudIcon.Kind.CLOCK, UIStyle.SIZE_TEXT)
	var row2 := _row(rows)
	_place = _chip(row2, HudIcon.Kind.PLACE, UIStyle.SIZE_TEXT)
	_weather = _chip(row2, HudIcon.Kind.SUN, UIStyle.SIZE_TEXT)
	_weather_icon = _weather.get_parent().get_child(0) as HudIcon
	_season = _chip(row2, HudIcon.Kind.SEASON, UIStyle.SIZE_TEXT)
	_season_icon = _season.get_parent().get_child(0) as HudIcon
	var row3 := _row(rows)
	_reputation = _chip(row3, HudIcon.Kind.STAR, UIStyle.SIZE_TEXT)
	_energy = _chip(row3, HudIcon.Kind.ENERGY, UIStyle.SIZE_TEXT)
	_mood = _chip(row3, HudIcon.Kind.MOOD, UIStyle.SIZE_TEXT)
	_tired = _make_label(row3, "", UIStyle.SIZE_TEXT)
	_tired.modulate = Palette.color("coral").lightened(0.2)
	_tired.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var row4 := _row(rows)
	_debt = _chip(row4, HudIcon.Kind.MONEY, UIStyle.SIZE_TEXT)
	row4.visible = false

	_objective_card = _card(top_right, 12, UIStyle.COLOR_HIGHLIGHT)
	_objective_card.size_flags_horizontal = Control.SIZE_SHRINK_END
	var goal_box := VBoxContainer.new()
	goal_box.add_theme_constant_override("separation", 2)
	goal_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_objective_card.add_child(goal_box)
	_tutorial = _make_label(goal_box, "", UIStyle.SIZE_DETAIL)
	_tutorial.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_tutorial.modulate = Color(1, 1, 1, 0.8)
	var goal_row := HBoxContainer.new()
	goal_row.add_theme_constant_override("separation", 10)
	goal_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	goal_box.add_child(goal_row)
	goal_row.add_child(HudIcon.make(HudIcon.Kind.GOAL, 28))
	_objective = _make_label(goal_row, "", UIStyle.SIZE_TEXT)
	# Ancho fijo: con salto de línea automático, una etiqueta sin ancho parte cada letra.
	_objective.custom_minimum_size.x = 460
	_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective.modulate = UIStyle.COLOR_HIGHLIGHT
	_objective.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_objective_card.visible = false

	# Carretilla (o renovación): abajo a la derecha.
	var bottom_right := HBoxContainer.new()
	bottom_right.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	bottom_right.offset_left = -640
	bottom_right.offset_right = -20
	bottom_right.offset_top = -70
	bottom_right.offset_bottom = -16
	bottom_right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	bottom_right.alignment = BoxContainer.ALIGNMENT_END
	bottom_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bottom_right)
	_cart_card = _card(bottom_right, 12)
	var cart_row := HBoxContainer.new()
	cart_row.add_theme_constant_override("separation", 10)
	cart_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cart_card.add_child(cart_row)
	_cart_icon = HudIcon.make(HudIcon.Kind.FISH, 30)
	cart_row.add_child(_cart_icon)
	_cart_label = _make_label(cart_row, "", UIStyle.SIZE_TEXT)
	_cart_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	# El hielo, con su ícono (el texto de la carretilla trae "pescado · hielo").
	_ice_icon = HudIcon.make(HudIcon.Kind.ICE, 26)
	cart_row.add_child(_ice_icon)
	_ice_label = _make_label(cart_row, "", UIStyle.SIZE_TEXT)
	_ice_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_cart_card.visible = false

	# La fila: encima de la carretilla, abajo a la derecha (crece hacia arriba).
	var queue_anchor := VBoxContainer.new()
	queue_anchor.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	queue_anchor.offset_left = -QUEUE_WIDTH - 60.0
	queue_anchor.offset_right = -20
	queue_anchor.offset_bottom = -80
	queue_anchor.offset_top = -80
	queue_anchor.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	queue_anchor.grow_vertical = Control.GROW_DIRECTION_BEGIN
	queue_anchor.alignment = BoxContainer.ALIGNMENT_END
	queue_anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(queue_anchor)
	_queue_card = _card(queue_anchor, 12)
	_queue_card.size_flags_horizontal = Control.SIZE_SHRINK_END
	var queue_box := VBoxContainer.new()
	queue_box.add_theme_constant_override("separation", 2)
	queue_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_queue_card.add_child(queue_box)
	_queue_title = _make_label(queue_box, "HUD_QUEUE_TITLE", UIStyle.SIZE_DETAIL)
	_queue_title.modulate = UIStyle.COLOR_HIGHLIGHT
	_queue_haggle = _make_label(queue_box, "", UIStyle.SIZE_DETAIL)
	_queue_haggle.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_queue_haggle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_queue_haggle.custom_minimum_size.x = QUEUE_WIDTH
	_queue_haggle.modulate = UIStyle.COLOR_HIGHLIGHT
	_queue_label = _make_label(queue_box, "", UIStyle.SIZE_DETAIL)
	_queue_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_queue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_queue_label.custom_minimum_size.x = QUEUE_WIDTH
	_queue_card.visible = false

	GameState.notify.connect(func(text: String) -> void: show_toast(text, 2.5))
	GameState.notify_important.connect(func(text: String) -> void: show_toast(text, IMPORTANT_SECONDS, true))
	GameState.day_started.connect(_apply_help_mode)
	GameState.goal_completed.connect(func(goal: GoalData, _is_achievement: bool) -> void:
		if goal.id == "first_sale" and help_mode < 0:
			_apply_help_mode(GameState.day))
	Settings.settings_changed.connect(_refresh)
	_refresh()
	if help_mode >= 0:
		_apply_help_mode(GameState.day)


## Tarjeta con fondo azul noche y esquinas redondeadas. Con `accent`, una franja de ese color a
## la izquierda (objetivo y guía).
func _card(parent: Control, radius: int, accent := Color(0, 0, 0, 0)) -> PanelContainer:
	var card := PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = CARD_COLOR
	box.set_corner_radius_all(radius)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	box.shadow_color = Color(0, 0, 0, 0.22)
	box.shadow_size = 6
	box.shadow_offset = Vector2(0, 3)
	if accent.a > 0.0:
		box.border_width_left = 6
		box.border_color = accent
		box.content_margin_left = 18
	card.add_theme_stylebox_override("panel", box)
	parent.add_child(card)
	return card


func _row(parent: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 18)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)
	return row


## Ícono y texto juntos. Devuelve el texto.
func _chip(parent: Control, kind: HudIcon.Kind, font_size: int, title := false) -> Label:
	var chip := HBoxContainer.new()
	chip.add_theme_constant_override("separation", 7)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(chip)
	chip.add_child(HudIcon.make(kind, 30 if title else 26))
	var label := _make_label(chip, "", font_size)
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	if title:
		label.add_theme_font_override("font", UIStyle.font_title(700))
	return label


func _make_label(parent: Control, text: String, font_size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("outline_size", 4)
	parent.add_child(l)
	return l


func bind_player(player: Player) -> void:
	player.interactor.prompt_changed.connect(_on_prompt_changed)
	player.camera_mode_changed.connect(_on_camera_mode_changed)


func _on_prompt_changed(text: String) -> void:
	_prompt.text = text
	_crosshair.active = text != ""
	_build_prompt(text)


## Arma el aviso: cada parte "TECLA: acción" lleva la tecla dibujada como una tecla; las partes
## van separadas por cuatro espacios y las líneas por saltos de línea (como en los textos).
func _build_prompt(text: String) -> void:
	for child in _prompt_box.get_children():
		child.queue_free()
	_prompt_card.visible = text != ""
	if text == "":
		return
	for line in text.split("\n"):
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_prompt_box.add_child(row)
		var parts := line.split("    ", false)
		for i in parts.size():
			var part := parts[i].strip_edges()
			if i > 0:
				var gap := Control.new()
				gap.custom_minimum_size.x = 16
				gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
				row.add_child(gap)
			# Solo lo que es una tecla o un botón de verdad sale dibujado como tecla (no "Vecina
			# habitual: ..." ni "Tabla de cortar: ...").
			var colon := part.find(": ")
			var key := _key_parts(part.substr(0, colon)) if colon > 0 else []
			if not key.is_empty():
				if key[0] != "":
					_make_label(row, key[0], UIStyle.SIZE_SECTION)
				row.add_child(_key_glyph(key[1], key[2]))
				_make_label(row, part.substr(colon + 2), UIStyle.SIZE_SECTION)
			else:
				_make_label(row, part, UIStyle.SIZE_SECTION)


## Si lo de antes de ": " es una tecla o un botón de verdad, devuelve [palabra, tecla, tipo]: la
## palabra de "Mantenga clic" o "Pulse X" va como texto y la tecla, dibujada. Si no es una tecla
## (un nombre de cliente, "Tabla de cortar"...), devuelve [].
func _key_parts(prefix: String) -> Array:
	var keys := Settings.key_names()
	if keys.has(prefix):
		return ["", prefix, keys[prefix]]
	var space := prefix.find(" ")
	if space > 0 and keys.has(prefix.substr(space + 1)):
		return [prefix.substr(0, space), prefix.substr(space + 1), keys[prefix.substr(space + 1)]]
	return []


## Tecla dibujada: tapa clara con borde de abajo más oscuro (o botón redondo con mando). Los clics
## del ratón van con el dibujo del ratón (el botón que se usa, resaltado).
func _key_glyph(key: String, kind := "key") -> PanelContainer:
	var glyph := PanelContainer.new()
	glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glyph.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var box := StyleBoxFlat.new()
	box.bg_color = KEY_COLOR
	var round_button := Settings.using_pad and key.length() <= 2
	box.set_corner_radius_all(20 if round_button else 7)
	box.border_width_bottom = 4
	box.border_color = KEY_COLOR.darkened(0.35)
	box.content_margin_left = 10 if not round_button else 12
	box.content_margin_right = 10 if not round_button else 12
	box.content_margin_top = 1
	box.content_margin_bottom = 1
	glyph.add_theme_stylebox_override("panel", box)
	if kind == "mouse_left" or kind == "mouse_right":
		glyph.add_child(HudIcon.make(HudIcon.Kind.MOUSE_LEFT if kind == "mouse_left" else HudIcon.Kind.MOUSE_RIGHT, 32))
		return glyph
	var l := Label.new()
	l.text = key
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", UIStyle.font_text(900))
	l.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
	l.add_theme_color_override("font_color", Color(0.071, 0.129, 0.184))
	glyph.add_child(l)
	return glyph


func _on_camera_mode_changed(third_person: bool) -> void:
	show_toast(tr("HUD_CAMERA_THIRD") if third_person else tr("HUD_CAMERA_FIRST"), 2.0, false, true)


## Muestra un aviso arriba. `important`: una explicación o una celebración (dura más y no se acorta).
## `feedback`: responde a una tecla que se acaba de pulsar (sale de una vez).
## queue_if_blocked: una respuesta que no puede perderse (cómo volver de la vista desde arriba) espera a que termine
## el aviso importante que está en pantalla, en vez de descartarse (revisión ronda 3 de la Fase 14).
func show_toast(text: String, seconds := 2.0, important := false, feedback := false, queue_if_blocked := false) -> void:
	var entry := {"text": text, "seconds": seconds, "important": important, "feedback": feedback}
	if _toast_time_left <= 0.0:
		_display_toast(entry)
		return
	if feedback:
		if bool(_toast_current.get("important", false)):
			if queue_if_blocked and text != str(_toast_current.get("text", "")) \
					and not _toast_queue.any(func(t: Dictionary) -> bool: return t.text == text):
				_toast_queue.push_front(entry)
			return
		# El aviso que se estaba leyendo vuelve a la fila si no alcanzó a leerse.
		if not bool(_toast_current.get("feedback", false)) and _toast_shown_for < _read_seconds(_toast_current):
			_toast_queue.push_front(_toast_current)
		_display_toast(entry)
		return
	if text == str(_toast_current.get("text", "")) or _toast_queue.any(func(t: Dictionary) -> bool: return t.text == text):
		return
	# Los importantes pasan adelante de los comunes (la celebración de la primera venta no espera a los
	# avisos de la venta y del logro).
	var first_common := _toast_queue.find_custom(func(t: Dictionary) -> bool: return not t.important)
	if important and first_common != -1:
		_toast_queue.insert(first_common, entry)
	else:
		_toast_queue.append(entry)
	# Si se acumulan muchos, se pierden primero los comunes más viejos (nunca los importantes).
	while _toast_queue.size() > MAX_TOAST_QUEUE:
		var common := _toast_queue.find_custom(func(t: Dictionary) -> bool: return not t.important)
		_toast_queue.remove_at(maxi(common, 0))


## Muestra un subtítulo ("[Suena el teléfono]"). Si ya está en pantalla, solo dura más.
## Fase 22 (P-60): el subtítulo dura lo que se tarda en leerlo (como los avisos, D-319), con "Tiempo de lectura de
## los avisos", va más oscuro detrás (se lee sobre el cielo y el hielo), crece con "Tamaño de los subtítulos" y queda
## en los últimos avisos de la pausa.
func show_caption(text: String) -> void:
	var seconds := caption_seconds(text)
	for card in _captions.get_children():
		if str(card.get_meta("text", "")) == text and not card.is_queued_for_deletion():
			card.set_meta("left", seconds)
			return
	GameState._remember_notice(text)
	var card := _card(_captions, 10)
	(card.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = CAPTION_COLOR
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	card.set_meta("text", text)
	card.set_meta("left", seconds)
	var label := _make_label(card, text, roundi(UIStyle.SIZE_TEXT * float(Settings.get_value("subtitle_size"))))
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var live := _captions.get_children().filter(func(c: Node) -> bool: return not c.is_queued_for_deletion())
	while live.size() > MAX_CAPTIONS:
		var oldest: Node = live.pop_front()
		_captions.remove_child(oldest)
		oldest.queue_free()


static func caption_seconds(text: String) -> float:
	return maxf(CAPTION_SECONDS, NOTICE_SECONDS + text.length() / READ_CHARS_PER_SECOND) * float(Settings.get_value("toast_time"))


## Textos de los subtítulos que se ven ahora (para las pruebas).
func get_captions() -> Array[String]:
	var out: Array[String] = []
	for card in _captions.get_children():
		if not card.is_queued_for_deletion():
			out.append(str(card.get_meta("text", "")))
	return out


func _age_captions(delta: float) -> void:
	# En el modo foto esperan, como los avisos.
	if photo_mode:
		return
	for card in _captions.get_children():
		var left := float(card.get_meta("left", 0.0)) - delta
		card.set_meta("left", left)
		if left <= 0.0 and not card.is_queued_for_deletion():
			_captions.remove_child(card)
			card.queue_free()


## Deja la pantalla sin avisos ni avisos en fila (al empezar el día, pruebas y capturas). Una explicación
## que no alcanzó a salir vuelve a poder salir después, cuando aplique (revisión 2: salía en la mañana,
## fuera de contexto).
## Quita un aviso que ya no hace falta (en pantalla o en la fila) sin tocar los demás: si estaba en pantalla, sale el
## siguiente de la fila (revisión ronda 3 de la Fase 14: al volver de la vista desde arriba se borraban todos).
func dismiss_toast(text: String) -> void:
	for i in range(_toast_queue.size() - 1, -1, -1):
		if str(_toast_queue[i].text) == text:
			_toast_queue.remove_at(i)
	if str(_toast_current.get("text", "")) != text:
		return
	if _toast_queue.is_empty():
		_toast_current = {}
		_toast_time_left = 0.0
		_toast.visible = false
		_toast_card.visible = false
	else:
		_display_toast(_toast_queue.pop_front())


func clear_toasts() -> void:
	for t: Dictionary in _toast_queue:
		GameState.forget_hint_text(str(t.text))
	_toast_queue.clear()
	_toast_current = {}
	_toast_time_left = 0.0
	_toast.visible = false
	_toast_card.visible = false


func get_toast_text() -> String:
	return _toast.text if _toast_time_left > 0.0 else ""


## Lo que tarda en leerse un aviso con calma (con la opción de tiempo de lectura), sin pasar de lo que dura.
func _read_seconds(entry: Dictionary) -> float:
	var reading := str(entry.get("text", "")).length() / READ_CHARS_PER_SECOND * float(Settings.get_value("toast_time"))
	return clampf(reading, MIN_TOAST_SECONDS, maxf(toast_seconds(entry), MIN_TOAST_SECONDS))


## Fase 18 (P-10): cuánto se ve un aviso. Lo que responde a una tecla dura lo que se pidió; los demás, nunca menos que
## darse cuenta de que salió y leerlo con calma, y la opción de tiempo de lectura lo estira.
static func toast_seconds(entry: Dictionary) -> float:
	var seconds := float(entry.get("seconds", 2.0))
	if bool(entry.get("feedback", false)):
		return seconds
	var calm := NOTICE_SECONDS + str(entry.get("text", "")).length() / READ_CHARS_PER_SECOND
	return maxf(seconds, calm) * float(Settings.get_value("toast_time"))


func _display_toast(entry: Dictionary) -> void:
	GameState.hint_shown(str(entry.text))
	_toast_current = entry
	_toast_shown_for = 0.0
	_toast.text = Settings.key_text(entry.text)
	var font := _toast.get_theme_font("font")
	_toast_wide = font.get_string_size(_toast.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _toast.get_theme_font_size("font_size")).x + 4.0
	_place_cards()
	_fit_toast()
	_toast_card.visible = true
	_toast.visible = true
	_toast_time_left = toast_seconds(entry)


func is_help_visible() -> bool:
	return _help.visible and _help_full


func _refresh() -> void:
	_fps_card.visible = bool(Settings.get_value("show_fps"))
	_fps.visible = _fps_card.visible
	# Con mando, la línea recogida nombra el botón del mando (Cruceta ↓), no F1.
	_help.text = get_help_text() if _help_full else tr("HELP_COMPACT") % Settings.get_binding_text("toggle_help")
	_update_fps_text()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("photo_mode"):
		set_photo_mode(not photo_mode)
	elif event.is_action_pressed("toggle_fps"):
		Settings.set_value("show_fps", not Settings.get_value("show_fps"))
	elif event.is_action_pressed("toggle_help"):
		# F1: recogida → completa → oculta → recogida (se recuerda al cambiar de lugar).
		var current := 2 if not _help.visible else (1 if _help_full else 0)
		help_mode = [1, 2, 0][current]
		_apply_help_mode(GameState.day)


## Modo foto (F10): oculta toda la interfaz para tomar capturas limpias (F12 las guarda).
var photo_mode := false


func set_photo_mode(enabled: bool) -> void:
	photo_mode = enabled
	visible = not enabled
	# También se ocultan los globos de texto de clientes y empleados.
	get_tree().call_group(NpcVisuals.BUBBLE_GROUP, "set_visible", not enabled)
	if enabled:
		add_to_group("photo_mode_on")
	elif is_in_group("photo_mode_on"):
		remove_from_group("photo_mode_on")
	if not enabled:
		show_toast(tr("HUD_PHOTO_MODE_OFF"), 2.0, false, true)


## Texto de "qué hacer ahora" (lo calcula la calle).
func set_objective(text: String) -> void:
	_objective.text = Settings.key_text(Settings.adapt_hold_text(text))
	_objective_card.visible = _objective.text != ""


## Ayuda en pantalla con las teclas que el jugador tiene ahora (cambian en Opciones).
func get_help_text() -> String:
	# Con mando, la ayuda muestra sus botones (los del mando no se reasignan).
	if Settings.using_pad:
		# En la finca (acto 2, Fase 13) no hay ñapa ni modo construir, y Tab abre la oficina.
		return Settings.key_text(Settings.adapt_hold_text(tr("HELP_PAD_PLANT" if GameState.is_plant() else "HELP_PAD")))
	var b := func(action: String) -> String: return Settings.get_binding_text(action, false)
	var move: Array[String] = [b.call("move_forward"), b.call("move_left"), b.call("move_back"), b.call("move_right")]
	var move_text := "".join(move) if move.all(func(k: String) -> bool: return k.length() == 1) else "/".join(move)
	if GameState.is_plant():
		return "\n".join([
			tr("HELP_MOVE") % [move_text, b.call("sprint"), b.call("jump")],
			tr("HELP_CAMERA") % b.call("toggle_camera"),
			Settings.key_text(Settings.adapt_hold_text(tr("HELP_INTERACT_PLANT") % Settings.get_bindings_text("interact"))),
			tr("HELP_SYSTEM_PLANT") % [b.call("tablet"), b.call("build_mode"), b.call("toggle_help")],
		])
	return "\n".join([
		tr("HELP_MOVE") % [move_text, b.call("sprint"), b.call("jump")],
		tr("HELP_CAMERA") % b.call("toggle_camera"),
		tr("HELP_INTERACT") % [Settings.get_bindings_text("interact"), b.call("throw"), b.call("offer_extra")],
		tr("HELP_SYSTEM") % [b.call("tablet"), b.call("build_mode"), b.call("toggle_help")],
	])


func get_status_text() -> String:
	return _status.text


const TUTORIAL_STEPS: Array[String] = ["bought", "prices", "prepared", "sold", "day_done"]


## Guía del primer día: solo el avance ("Primer día · paso 2 de 5") encima del objetivo, que ya dice
## qué hacer ahora (antes eran dos tarjetas que a veces decían cosas distintas). Se oculta al completarla.
func _update_tutorial() -> void:
	# El paso que toca es el primero sin hacer (en una partida vieja puede faltar uno del medio).
	var current := TUTORIAL_STEPS.find_custom(func(step: String) -> bool: return not bool(GameState.tutorial.get(step, true)))
	_tutorial.visible = current != -1 and not GameState.is_at_property()
	# Fase 18 (P-37): el último paso dice cuál es (antes salía "paso 5 de 5" con la primera venta y parecía terminado).
	_tutorial.text = tr("TUTORIAL_LAST_STEP" if current == TUTORIAL_STEPS.size() - 1 else "TUTORIAL_PROGRESS") \
		% [current + 1, TUTORIAL_STEPS.size()]


## Oculta la ayuda de teclas sin cambiar lo que eligió el jugador (la Prueba de rendimiento, G1: ahí Esc
## cancela la prueba, no pausa).
func hide_key_help() -> void:
	_help.visible = false
	_help_card.visible = false
	_place_cards()


## Ayuda de teclas completa o recogida en una línea (F1). El día 1 empieza completa; después, recogida.
func set_help_full(full: bool) -> void:
	_help_full = full
	_help.visible = true
	_help_card.visible = true
	_refresh()
	_place_cards()


## La ayuda según lo que eligió el jugador (o según el día, si no eligió nada).
func _apply_help_mode(day: int) -> void:
	match help_mode:
		0, 1:
			set_help_full(help_mode == 1)
		2:
			_help_full = false
			_help.visible = false
			_help_card.visible = false
			_place_cards()
		_:
			# Fase 21 (P-40): completa solo el primer día y hasta la primera venta (antes, todo el día: cuatro renglones
			# que tapaban la calle con el texto al 120 %). Después, recogida en una línea (F1 la abre).
			set_help_full(day <= 1 and int(GameState.stats.get("fish_sold", 0)) == 0)


func is_tutorial_visible() -> bool:
	return _tutorial.visible


func _update_status() -> void:
	_update_tutorial()
	_status.text = "%s    %s %d · %s    %s\n%s · %s\n%s %.1f / 5" % [
		GameState.format_money(GameState.money), tr("HUD_DAY"), GameState.day, GameState.get_weekday_name(),
		GameState.format_time(), GameState.get_location_name(), GameState.get_weather_name(),
		tr("HUD_REPUTATION"), GameState.reputation]
	var season := GameState.active_season()
	if season:
		_status.text = _status.text.replace(GameState.get_weather_name(), GameState.get_weather_name() + " · " + tr(season.name_key))
	var energy_mood := tr("HUD_ENERGY_MOOD") % [int(GameState.energy), int(GameState.mood)]
	_status.text += "\n" + energy_mood
	if GameState.is_tired():
		_status.text += "  " + tr("HUD_TIRED")
	# En pantalla: cada dato con su ícono.
	_money.text = GameState.format_money(GameState.money)
	_pulse_money()
	_day.text = "%s %d · %s" % [tr("HUD_DAY"), GameState.day, GameState.get_weekday_name()]
	_time.text = GameState.format_time()
	_place.text = GameState.get_location_name()
	_weather.text = GameState.get_weather_name()
	_weather_icon.kind = [HudIcon.Kind.SUN, HudIcon.Kind.CLOUD, HudIcon.Kind.RAIN][clampi(int(GameState.weather), 0, 2)]
	if GameState.weather == GameState.Weather.SUNNY and GameState.polar_night_now():
		_weather_icon.kind = HudIcon.Kind.STAR
	_season.get_parent().visible = season != null
	_season.text = tr(season.name_key) if season else ""
	_reputation.text = "%s %.1f / 5" % [tr("HUD_REPUTATION"), GameState.reputation]
	_debt.text = tr("HUD_DEBT") % GameState.format_money(GameState.loan_debt)
	_debt.get_parent().get_parent().visible = GameState.loan_debt > 0.005
	# En la finca la reputación no cuenta: se quedó con la pescadería (D-263).
	_reputation.get_parent().visible = not GameState.is_plant()
	var halves := energy_mood.split(" · ")
	_energy.text = halves[0] if halves.size() == 2 else energy_mood
	_mood.text = halves[1] if halves.size() == 2 else ""
	_mood.get_parent().visible = halves.size() == 2
	_tired.text = tr("HUD_TIRED") if GameState.is_tired() else ""
	_tired.visible = GameState.is_tired()
	var cart := get_tree().get_first_node_in_group(FishCart.GROUP) as FishCart
	if cart:
		var parts := cart.get_status_text().split(" · ", true, 1)
		_cart_label.text = parts[0]
		_ice_label.text = parts[1] if parts.size() > 1 else ""
		_cart_icon.kind = HudIcon.Kind.FISH
	elif GameState.activity_mode == "renovate":
		_cart_label.text = tr("HUD_RENOVATION") % int(GameState.renovation_progress(GameState.activity) * 100)
		_ice_label.text = ""
		_cart_icon.kind = HudIcon.Kind.RENOVATION
	elif GameState.is_plant() and GameState.plant:
		# La finca (Fase 13): las cajas de hoy y lo que pagaron los camiones.
		var boxes := 0
		for line in GameState.plant.lines:
			boxes += line.today_boxes
		_cart_label.text = tr("HUD_PLANT_STATUS") % [boxes, GameState.format_money(float(GameState.stats.get("plant_sales", 0.0)))]
		_ice_label.text = ""
		_cart_icon.kind = HudIcon.Kind.FISH
	_cart_card.visible = _cart_label.text != ""
	var queue := queue_text()
	var rows := queue.split("\n").slice(1) if queue != "" else PackedStringArray()
	var haggle: PackedStringArray = []
	var rest: PackedStringArray = []
	for row in rows:
		(haggle if row.begins_with(_haggle_prefix()) else rest).append(row)
	_queue_haggle.text = "\n".join(haggle)
	_queue_haggle.visible = not haggle.is_empty()
	_queue_label.text = "\n".join(rest)
	_queue_label.visible = not rest.is_empty()
	_queue_card.visible = queue != ""
	_ice_label.visible = _ice_label.text != ""
	_ice_icon.visible = _ice_label.visible


func _process(delta: float) -> void:
	_place_cards()
	_status_timer -= delta
	if _status_timer <= 0.0:
		_status_timer = 0.2
		_update_status()
	# En el modo foto los avisos esperan (con la interfaz oculta, una explicación se perdía).
	if _toast_time_left > 0.0 and not photo_mode:
		_toast_time_left -= delta
		_toast_shown_for += delta
		# Con avisos esperando, uno común se acorta apenas se alcance a leer.
		if not _toast_queue.is_empty() and not bool(_toast_current.get("important", false)) \
				and _toast_shown_for >= _read_seconds(_toast_current):
			_toast_time_left = 0.0
		if _toast_time_left <= 0.0:
			if _toast_queue.is_empty():
				_toast_current = {}
				_toast.visible = false
				_toast_card.visible = false
			else:
				_display_toast(_toast_queue.pop_front())
	_age_captions(delta)
	if _fps.visible:
		_fps_timer -= delta
		if _fps_timer <= 0.0:
			_fps_timer = FPS_REFRESH_SECONDS
			_update_fps_text()


## Acomoda las tarjetas que se podían montar: el aviso de abajo sube por encima de la guía y la
## ayuda (abajo a la izquierda) si se cruzan, y los avisos de arriba usan el espacio libre a la
## izquierda del estado y el objetivo.
## El texto de la tarjeta "Fila" (vacío si no hay fila, en la finca o con la opción apagada): quien regatea primero,
## con su oferta, y después los primeros de la fila con su pedido.
func queue_text() -> String:
	if not bool(Settings.get_value("queue_card")) or GameState.is_plant():
		return ""
	var spawner := get_tree().get_first_node_in_group(CustomerSpawner.GROUP) as CustomerSpawner if is_inside_tree() else null
	if spawner == null:
		return ""
	var lines: PackedStringArray = []
	for c: Customer in spawner.customers:
		if is_instance_valid(c) and c.state == Customer.State.HAGGLING:
			var fish_name := tr(c.pending_fish.species.name_key) if c.pending_fish and is_instance_valid(c.pending_fish) \
				else c.get_order_text()
			lines.append(tr("HUD_QUEUE_HAGGLE") % [c.get_type_name(), fish_name, GameState.format_money(c.haggle_offer),
				GameState.format_money(c.haggle_full)])
	var waiting: Array[Customer] = []
	for c: Customer in spawner.queue:
		if is_instance_valid(c) and c.is_waiting() and c.order != null:
			waiting.append(c)
	for i in mini(waiting.size(), QUEUE_ROWS):
		# El pedido no se parte en dos renglones (en inglés quedaba "2 × Red snapper · / whole"; P-81): espacios duros.
		lines.append(tr("HUD_QUEUE_ROW") % [i + 1, waiting[i].get_type_name(),
			waiting[i].get_order_text().replace(" ", NBSP)])
	if waiting.size() > QUEUE_ROWS:
		lines.append(tr("HUD_QUEUE_MORE") % (waiting.size() - QUEUE_ROWS))
	if lines.is_empty():
		return ""
	return tr("HUD_QUEUE_TITLE") + "\n" + "\n".join(lines)


## El comienzo del renglón de quien regatea (va aparte, en dorado, encima de la lista).
func _haggle_prefix() -> String:
	return tr("HUD_QUEUE_HAGGLE").get_slice("%s", 0)


func _place_cards() -> void:
	var stack := _bottom_left.get_combined_minimum_size()
	var lift := 150.0
	if _prompt_card.visible and stack.y > 0.0:
		var left_edge := _root.size.x * 0.5 - _prompt_card.size.x * 0.5
		if left_edge < _bottom_left.position.x + stack.x + 12.0:
			lift = maxf(lift, stack.y + 16.0 + 14.0)
	_prompt_anchor.offset_bottom = -lift
	_prompt_anchor.offset_top = -lift - 100.0
	# Los subtítulos, justo encima del aviso de abajo (o de donde iría).
	_captions.offset_bottom = -lift - 110.0
	_captions.offset_top = _captions.offset_bottom - _captions.get_combined_minimum_size().y
	# Espacio libre arriba: desde el contador de FPS (si se ve) hasta el estado y el objetivo. El aviso
	# va centrado en la pantalla si cabe; si no, centrado en ese espacio (y salta de línea).
	var w := _root.size.x
	var left := 20.0 + (_fps_card.size.x + 12.0 if _fps.visible else 0.0)
	var right := w - (_top_right.get_combined_minimum_size().x + 40.0)
	var half := minf(w * 0.5 - left, right - w * 0.5)
	if half > 0.0 and _toast_wide <= half * 2.0 - 48.0:
		left = w * 0.5 - half
		right = w * 0.5 + half
	if not is_equal_approx(_toast_anchor.offset_left, left) or not is_equal_approx(_toast_anchor.offset_right, right - w):
		_toast_anchor.offset_left = left
		_toast_anchor.offset_right = right - w
		_fit_toast()


## El aviso de arriba toma el ancho de su texto, sin pasarse del espacio libre (salta de línea).
func _fit_toast() -> void:
	var room := maxf(160.0, _root.size.x + _toast_anchor.offset_right - _toast_anchor.offset_left - 48.0)
	_toast.custom_minimum_size.x = minf(_toast_wide, room)


## Ancho del aviso de arriba en una sola línea (se mide al cambiar el texto).
var _toast_wide := 0.0


## Muestra FPS, milisegundos por cuadro, la tarjeta gráfica, la calidad, la resolución y la escala 3D.
## Pídale al equipo que copie estos datos en sus reportes.
func _update_fps_text() -> void:
	var fps := Engine.get_frames_per_second()
	var ms := 1000.0 / maxf(fps, 1.0)
	var gpu := RenderingServer.get_video_adapter_name()
	var quality_key: String = Settings.QUALITY_KEYS[int(Settings.get_value("quality"))]
	# Resolución de la ventana, escala 3D y cómo se agranda la imagen (para comparar mediciones).
	var win := DisplayServer.window_get_size()
	var scale_3d := float(Settings.get_value("render_scale"))
	var line := "%d×%d · 3D %d %%" % [win.x, win.y, roundi(scale_3d * 100.0)]
	if scale_3d < 0.999:
		# El método que de verdad se usa (en OpenGL siempre es el básico).
		var used := {Viewport.SCALING_3D_MODE_FSR: 1, Viewport.SCALING_3D_MODE_FSR2: 2}.get(get_viewport().scaling_3d_mode, 0) as int
		line += " · " + tr(Settings.UPSCALER_KEYS[used])
	_fps.text = "%d FPS  (%.1f ms)\n%s\n%s: %s\n%s" % [fps, ms, gpu, tr("OPT_QUALITY"), tr(quality_key), line]


## Esconde el HUD mientras haya un menú del juego abierto (el resumen, el mayorista, el mapa...) y lo vuelve a
## mostrar al cerrarlo. Anda aunque el juego esté en pausa (los menús lo pausan). Solo deshace lo que hizo
## él: si el HUD ya estaba oculto (modo foto, modo construir), no lo toca.
class MenuWatcher extends Node:
	var hud: CanvasLayer
	var _hid := false

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _process(_delta: float) -> void:
		if hud == null:
			return
		var open := false
		for m in get_tree().get_nodes_in_group(GameMenu.GROUP):
			if (m as CanvasItem).is_visible_in_tree():
				open = true
				break
		if open and not _hid and hud.visible:
			hud.visible = false
			_hid = true
		elif not open and _hid:
			_hid = false
			if not bool(hud.get("photo_mode")):
				hud.visible = true


## Fase 19 (jurado de sensación): al entrar plata, la cifra del HUD se pone dorada un instante y da un saltito (sin el
## saltito con "menos movimiento"). Antes el dinero cambiaba sin que se notara.
func _on_money_changed(_money_now: float) -> void:
	if _money:
		_money.text = GameState.format_money(GameState.money)
		_pulse_money()


func _pulse_money() -> void:
	var now := GameState.money
	var grew := _shown_money >= 0.0 and now > _shown_money + 0.005
	_shown_money = now
	if not grew or _money == null or not _money.is_inside_tree():
		return
	if _money_tween and _money_tween.is_valid():
		_money_tween.kill()
	_money.pivot_offset = _money.size * 0.5
	_money.modulate = Palette.color("dorado_moneda").lightened(0.2)
	_money.scale = Vector2.ONE * (1.0 + 0.18 * UIStyle.motion_scale())
	_money_tween = create_tween().set_parallel()
	_money_tween.tween_property(_money, "modulate", Color.WHITE, 0.45)
	_money_tween.tween_property(_money, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
