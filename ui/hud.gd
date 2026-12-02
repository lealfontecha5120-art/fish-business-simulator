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
const CARD_COLOR := Color(0.071, 0.129, 0.184, 0.8)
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
var _tutorial: Label
var _tutorial_card: PanelContainer
var _fps_timer := 0.0
var _status_timer := 0.0
var _toast_time_left := 0.0


## Mira del centro: un punto, o un anillo cuando lo que se mira se puede usar.
class Crosshair extends Control:
	var active := false:
		set(value):
			if value != active:
				active = value
				queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var dark := Color(0.071, 0.129, 0.184, 0.75)
		if active:
			draw_arc(c, 11.0, 0.0, TAU, 28, dark, 5.0, true)
			draw_arc(c, 11.0, 0.0, TAU, 28, Color(1.0, 0.9, 0.55), 2.5, true)
		else:
			draw_circle(c, 4.5, dark)
			draw_circle(c, 3.0, Color(0.96, 0.97, 0.98))


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_root = root

	_crosshair = Crosshair.new()
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_crosshair.custom_minimum_size = Vector2(32, 32)
	_crosshair.offset_left = -16
	_crosshair.offset_top = -16
	_crosshair.offset_right = 16
	_crosshair.offset_bottom = 16
	root.add_child(_crosshair)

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

	# Abajo a la izquierda, de arriba abajo: la guía del primer día y la ayuda de teclas. Arriba de
	# la pantalla quedan los globos de los clientes de la fila (ahí la guía se les montaba).
	var bottom_left := VBoxContainer.new()
	bottom_left.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	bottom_left.offset_left = 20
	bottom_left.offset_bottom = -16
	bottom_left.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_left.add_theme_constant_override("separation", 10)
	root.add_child(bottom_left)
	_bottom_left = bottom_left
	_tutorial_card = _card(bottom_left, 12, UIStyle.COLOR_HIGHLIGHT)
	_tutorial = _make_label(_tutorial_card, "", UIStyle.SIZE_TEXT)
	_tutorial.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_tutorial.modulate = UIStyle.COLOR_HIGHLIGHT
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

	_objective_card = _card(top_right, 12, UIStyle.COLOR_HIGHLIGHT)
	_objective_card.size_flags_horizontal = Control.SIZE_SHRINK_END
	var goal_row := HBoxContainer.new()
	goal_row.add_theme_constant_override("separation", 10)
	goal_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_objective_card.add_child(goal_row)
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

	GameState.notify.connect(func(text: String) -> void: show_toast(text, 2.5))
	Settings.settings_changed.connect(_refresh)
	_refresh()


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
	show_toast(tr("HUD_CAMERA_THIRD") if third_person else tr("HUD_CAMERA_FIRST"))


func show_toast(text: String, seconds := 2.0) -> void:
	_toast.text = Settings.key_text(text)
	var font := _toast.get_theme_font("font")
	_toast_wide = font.get_string_size(_toast.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _toast.get_theme_font_size("font_size")).x + 4.0
	_place_cards()
	_fit_toast()
	_toast_card.visible = true
	_toast.visible = true
	_toast_time_left = seconds


func is_help_visible() -> bool:
	return _help.visible


func _refresh() -> void:
	_fps_card.visible = bool(Settings.get_value("show_fps"))
	_fps.visible = _fps_card.visible
	_help.text = get_help_text()
	_update_fps_text()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("photo_mode"):
		set_photo_mode(not photo_mode)
	elif event.is_action_pressed("toggle_fps"):
		Settings.set_value("show_fps", not Settings.get_value("show_fps"))
	elif event.is_action_pressed("toggle_help"):
		_help.visible = not _help.visible
		_help_card.visible = _help.visible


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
		show_toast(tr("HUD_PHOTO_MODE_OFF"), 2.0)


## Texto de "qué hacer ahora" (lo calcula la calle).
func set_objective(text: String) -> void:
	_objective.text = Settings.key_text(Settings.adapt_hold_text(text))
	_objective_card.visible = _objective.text != ""


## Ayuda en pantalla con las teclas que el jugador tiene ahora (cambian en Opciones).
func get_help_text() -> String:
	# Con mando, la ayuda muestra sus botones (los del mando no se reasignan).
	if Settings.using_pad:
		return Settings.key_text(Settings.adapt_hold_text(tr("HELP_PAD")))
	var b := func(action: String) -> String: return Settings.get_binding_text(action, false)
	var move: Array[String] = [b.call("move_forward"), b.call("move_left"), b.call("move_back"), b.call("move_right")]
	var move_text := "".join(move) if move.all(func(k: String) -> bool: return k.length() == 1) else "/".join(move)
	return "\n".join([
		tr("HELP_MOVE") % [move_text, b.call("sprint"), b.call("jump")],
		tr("HELP_CAMERA") % b.call("toggle_camera"),
		tr("HELP_INTERACT") % [Settings.get_bindings_text("interact"), b.call("throw"), b.call("offer_extra")],
		tr("HELP_SYSTEM") % [b.call("tablet"), b.call("build_mode"), b.call("toggle_help")],
	])


func get_status_text() -> String:
	return _status.text


const TUTORIAL_STEPS: Array[String] = ["bought", "prices", "prepared", "sold", "day_done"]


## Guía del primer día, compacta: el título con el avance (2/5) y el paso que sigue (se oculta al
## completarla).
func _update_tutorial() -> void:
	var done := 0
	var next := ""
	for step in TUTORIAL_STEPS:
		var ok := bool(GameState.tutorial.get(step, true))
		if ok:
			done += 1
		elif next == "":
			next = tr("TUTORIAL_" + step.to_upper())
	_tutorial.visible = done < TUTORIAL_STEPS.size() and not GameState.is_at_property()
	_tutorial_card.visible = _tutorial.visible
	_tutorial.text = "%s (%d/%d)\n○ %s" % [tr("TUTORIAL_TITLE"), done, TUTORIAL_STEPS.size(), next]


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
	_day.text = "%s %d · %s" % [tr("HUD_DAY"), GameState.day, GameState.get_weekday_name()]
	_time.text = GameState.format_time()
	_place.text = GameState.get_location_name()
	_weather.text = GameState.get_weather_name()
	_weather_icon.kind = [HudIcon.Kind.SUN, HudIcon.Kind.CLOUD, HudIcon.Kind.RAIN][clampi(int(GameState.weather), 0, 2)]
	_season.get_parent().visible = season != null
	_season.text = tr(season.name_key) if season else ""
	_reputation.text = "%s %.1f / 5" % [tr("HUD_REPUTATION"), GameState.reputation]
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
	_cart_card.visible = _cart_label.text != ""
	_ice_label.visible = _ice_label.text != ""
	_ice_icon.visible = _ice_label.visible


func _process(delta: float) -> void:
	_place_cards()
	_status_timer -= delta
	if _status_timer <= 0.0:
		_status_timer = 0.2
		_update_status()
	if _toast_time_left > 0.0:
		_toast_time_left -= delta
		if _toast_time_left <= 0.0:
			_toast.visible = false
			_toast_card.visible = false
	if _fps.visible:
		_fps_timer -= delta
		if _fps_timer <= 0.0:
			_fps_timer = FPS_REFRESH_SECONDS
			_update_fps_text()


## Acomoda las tarjetas que se podían montar: el aviso de abajo sube por encima de la guía y la
## ayuda (abajo a la izquierda) si se cruzan, y los avisos de arriba usan el espacio libre a la
## izquierda del estado y el objetivo.
func _place_cards() -> void:
	var stack := _bottom_left.get_combined_minimum_size()
	var lift := 150.0
	if _prompt_card.visible and stack.y > 0.0:
		var left_edge := _root.size.x * 0.5 - _prompt_card.size.x * 0.5
		if left_edge < _bottom_left.position.x + stack.x + 12.0:
			lift = maxf(lift, stack.y + 16.0 + 14.0)
	_prompt_anchor.offset_bottom = -lift
	_prompt_anchor.offset_top = -lift - 100.0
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
