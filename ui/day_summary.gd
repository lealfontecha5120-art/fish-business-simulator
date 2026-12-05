class_name DaySummary
extends GameMenu
## Fin del día: resultados (izquierda) y planear mañana (derecha):
## día de la semana, pronóstico del clima, noticias del mayorista y zona de trabajo.

signal next_day_requested(zone_id: String)

var selected_zone := ""
## Si el día quedó guardado al terminar (lo pone el lugar antes de mostrar el resumen; si falló, el resumen
## dice que se intentará otra vez al empezar mañana).
var day_saved := true
## Guarda otra vez el día terminado (lo pone el lugar). Sirve en el último día de la demo, que no tiene
## mañana: si guardar falló, se intenta otra vez al pulsar "Terminar la demo" (revisión del Paso 10).
var retry_save: Callable

var _title: Label
var _body: Label
## Revisión ronda 1 de la Fase 14: con la empresa grande (8 líneas) los resultados no cabían en la Steam Deck; van
## en una lista que se desplaza (rueda del ratón o stick derecho) cuando no entran.
var _body_scroll: ScrollContainer
## La columna de la derecha (planear mañana): en la finca es más angosta (ahí solo hay unos pocos renglones) para que
## cada línea de la planta quepa en una fila (revisión ronda 2 de la Fase 14).
var _right: VBoxContainer
const RIGHT_WIDTH := 600.0
const RIGHT_WIDTH_PLANT := 420.0
var _tomorrow: Label
## Fase 21 (P-77): el aviso de poca plata (o de la reputación que baja) va aparte, arriba del plan y en color de aviso;
## antes iba en blanco en medio del plan y se perdía.
var warning: Label
## Fase 22 (P-62): la oferta de la finca (la mitad del juego) en su propia tarjeta, arriba del plan de mañana (antes
## era un renglón dentro de la lista de lugares, que se desplaza).
var finca_card: PanelContainer
var _finca_info: Label
var _zones_box: VBoxContainer
var _zones_scroll: ScrollContainer
## Alto de la lista "¿Dónde trabajar mañana?"; con un plan largo y el texto grande se achica (se
## desplaza) hasta ZONES_MIN_HEIGHT para que el resumen quepa entero en la pantalla.
const ZONES_HEIGHT := 300.0
const ZONES_MIN_HEIGHT := 140.0
var _next_button: Button
var _map_button: Button
var _message: Label
var _plan_title: Label
var _zones_title: Label
## Página del fin de la demo (se crea al terminar el último día de la demo).
var demo_end: DemoEndPage


func _init() -> void:
	closable = false
	panel_width = 1240.0
	# Aparece solo al terminar el día: el foco llega un momento después para que un salto
	# (A o Espacio) no pase al día siguiente sin querer.
	focus_delay = 0.6


func _build(column: VBoxContainer) -> void:
	_title = make_label("", 0, false)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", UIStyle.SIZE_SUBTITLE)
	_title.add_theme_font_override("font", UIStyle.font_title(700))  # títulos en Baloo 2
	column.add_child(_title)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 40)
	column.add_child(columns)

	_body = make_label("", BODY_WIDTH, false)
	_body.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
	_body_scroll = ScrollContainer.new()
	_body_scroll.name = "BodyScroll"
	_body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body_scroll.add_child(_body)
	# Fase 22 (jurado de accesibilidad, ronda 1): la tarjeta de la finca va debajo de los resultados, en la columna de
	# la izquierda (que tiene espacio); en la derecha, con el texto al 120 %, el resumen no cabía en la Steam Deck.
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 12)
	left.add_child(_body_scroll)
	columns.add_child(left)
	_build_finca_card(left)

	var right := VBoxContainer.new()
	_right = right
	right.custom_minimum_size.x = RIGHT_WIDTH
	right.add_theme_constant_override("separation", 10)
	columns.add_child(right)
	var plan_title := make_label("SUMMARY_PLAN")
	plan_title.add_theme_font_size_override("font_size", UIStyle.SIZE_SECTION)
	plan_title.add_theme_font_override("font", UIStyle.font_title(700))
	plan_title.modulate = UIStyle.COLOR_HIGHLIGHT
	right.add_child(plan_title)
	_plan_title = plan_title
	warning = make_label("", 0, false)
	warning.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
	warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning.modulate = UIStyle.COLOR_HIGHLIGHT
	warning.visible = false
	right.add_child(warning)
	_tomorrow = make_label("", 0, false)
	_tomorrow.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
	_tomorrow.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_tomorrow)
	var zones_title := make_label("SUMMARY_WHERE")
	zones_title.modulate = UIStyle.COLOR_HIGHLIGHT
	right.add_child(zones_title)
	_zones_title = zones_title
	# Con muchas zonas y propiedades la lista se desplaza (rueda del ratón o mando). 300 de alto: con el
	# texto al 120 % en la Steam Deck el resumen cabe entero en la pantalla.
	var zones_scroll := ScrollContainer.new()
	zones_scroll.custom_minimum_size = Vector2(0, ZONES_HEIGHT)
	_zones_scroll = zones_scroll
	zones_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	zones_scroll.follow_focus = true
	right.add_child(zones_scroll)
	_zones_box = VBoxContainer.new()
	_zones_box.add_theme_constant_override("separation", 8)
	_zones_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zones_scroll.add_child(_zones_box)
	_message = make_label("", 0, false)
	_message.modulate = UIStyle.COLOR_HIGHLIGHT
	# Parte renglones (revisión ronda 2: el aviso del día delegado era de una línea y ensanchaba el resumen).
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_message)
	var map_button := make_small_button("SUMMARY_OPEN_MAP")
	map_button.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_map_button = map_button
	Settings.input_device_changed.connect(func(_pad: bool) -> void:
		if is_instance_valid(_map_button):
			_map_button.text = Settings.key_text(tr("SUMMARY_OPEN_MAP")))
	map_button.custom_minimum_size.x = 300
	map_button.pressed.connect(func() -> void: get_tree().call_group("menu_host", "open_menu", "map"))
	right.add_child(map_button)

	_next_button = UIStyle.make_button("SUMMARY_NEXT_DAY")
	_next_button.custom_minimum_size.x = 520
	_next_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	_next_button.pressed.connect(_on_next_day)
	column.add_child(_next_button)
	_first_focus = _next_button


func _build_finca_card(parent: Control) -> void:
	finca_card = PanelContainer.new()
	finca_card.name = "FincaCard"
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.09, 0.16, 0.22, 0.95)
	box.border_color = Palette.color("dorado_moneda")
	box.set_border_width_all(3)
	box.set_corner_radius_all(10)
	box.set_content_margin_all(12)
	finca_card.add_theme_stylebox_override("panel", box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	finca_card.add_child(v)
	var title := make_label("FINCA_TITLE")
	title.add_theme_font_size_override("font_size", UIStyle.SIZE_SECTION)
	title.add_theme_font_override("font", UIStyle.font_title(700))
	title.modulate = UIStyle.COLOR_HIGHLIGHT
	v.add_child(title)
	_finca_info = make_label("", 0, false)
	_finca_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_finca_info.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	v.add_child(_finca_info)
	var see := Button.new()
	see.name = "SeeFinca"
	see.custom_minimum_size = Vector2(220, 48)
	see.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	see.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	see.text = "SUMMARY_FINCA_SEE"
	see.pressed.connect(func() -> void: get_tree().call_group("menu_host", "open_menu", "finca"))
	v.add_child(see)
	finca_card.visible = false
	parent.add_child(finca_card)


## La tecla del mapa (Tab o Back) también abre el mapa desde el resumen, como dice su botón.
## Va en _input porque Tab también sirve para pasar de botón y la interfaz se lo quedaría.
## En la finca no hay mapa (no se viaja; revisión ronda 2 de la Fase 13: abría el de Colombia y dejaba comprar locales).
func _input(event: InputEvent) -> void:
	# Revisión ronda 2 de la Fase 14: con teclado, Av Pág, Re Pág, Inicio y Fin desplazan los resultados largos.
	# Solo con el resumen arriba (no con vender la empresa o la escena del final encima; revisión ronda 2 de la Fase 15).
	var top: GameMenu = _top_other_menu() if visible else null
	if visible and (top == null or not top.is_greater_than(self)) and _body_scroll \
			and _body_scroll.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED \
			and event is InputEventKey and (event as InputEventKey).pressed:
		var step := 0
		match (event as InputEventKey).keycode:
			KEY_PAGEDOWN:
				step = 220
			KEY_PAGEUP:
				step = -220
			KEY_END:
				step = 100000
			KEY_HOME:
				step = -100000
		if step != 0:
			_body_scroll.scroll_vertical += step
			get_viewport().set_input_as_handled()
			return
	if not visible or not event.is_action_pressed("tablet") or Time.get_ticks_msec() < _focus_blocked_until \
			or GameState.is_demo_over() or GameState.is_plant():
		return
	if top and top.is_greater_than(self):
		return  # Ya hay otro menú encima (por ejemplo, el mapa).
	get_tree().call_group("menu_host", "open_menu", "map")
	get_viewport().set_input_as_handled()


func _on_next_day() -> void:
	close()
	if GameState.is_demo_over():
		if not day_saved and retry_save.is_valid():
			day_saved = retry_save.call()
		# Fin de la demo: lo logrado, el juego completo y la lista de deseados; de ahí, al menú principal.
		if demo_end == null:
			demo_end = DemoEndPage.new()
			get_parent().add_child(demo_end)
		demo_end.save_failed = not day_saved
		demo_end.open()
		return
	next_day_requested.emit(selected_zone)


func show_summary(s: Dictionary) -> void:
	selected_zone = GameState.default_next_choice()
	_message.text = ""
	_body.add_theme_font_size_override("font_size", UIStyle.SIZE_TEXT)
	_body.autowrap_mode = TextServer.AUTOWRAP_OFF
	_body.custom_minimum_size.x = BODY_WIDTH
	_right.custom_minimum_size.x = RIGHT_WIDTH_PLANT if s.get("activity_mode", "") == GameState.PLANT_MODE else RIGHT_WIDTH
	# Alto de los resultados: el de su texto (se ajusta en _fit_height si no cabe).
	_body_scroll.custom_minimum_size = Vector2.ZERO
	_body_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body_scroll.scroll_vertical = 0
	_title.text = tr("SUMMARY_TITLE") % [s["day"], GameState.get_weekday_name(s["day"]),
		s.get("location_name", tr(GameState.get_zone(s["zone"]).name_key))]
	if s.get("activity_mode", "") == GameState.PLANT_MODE:
		_show_plant_summary(s)
		return
	if s.get("activity_mode", "") in ["renovate", "home"]:
		_show_renovation_summary(s)
		return
	var lines: PackedStringArray = [
		tr("SUMMARY_SALES") % _money(s["revenue"]),
		tr("SUMMARY_TIPS") % _money(s["tips"]),
	]
	if s.get("mission_rewards", 0.0) > 0.0:
		lines.append(tr("SUMMARY_MISSION_REWARDS") % _money(s["mission_rewards"]))
	if s.get("delivery_revenue", 0.0) > 0.0:
		lines.append(tr("SUMMARY_DELIVERY_REVENUE") % _money(s["delivery_revenue"]))
	lines.append_array([
		tr("SUMMARY_FISH_COST") % _money(s["fish_cost"]),
		tr("SUMMARY_ICE_COST") % _money(s["ice_cost"]),
		tr("SUMMARY_PERMIT") % _money(s["permit"]),
	])
	if s["fines"] > 0.0:
		lines.append(tr("SUMMARY_FINES") % _money(s["fines"]))
	if s.get("wages", 0.0) + s.get("staff_hiring", 0.0) > 0.0:
		lines.append(tr("SUMMARY_WAGES") % _money(s.get("wages", 0.0) + s.get("staff_hiring", 0.0)))
	# Fase 18 (revisión del jurado, ronda 2): quién faltó hoy porque no se le pudo pagar.
	var absent: PackedStringArray = []
	for id in GameState.absent_today:
		var e := GameState.get_employee(id)
		if e:
			absent.append(tr(e.name_key))
	if not absent.is_empty():
		lines.append(tr("SUMMARY_STAFF_ABSENT_ONE" if absent.size() == 1 else "SUMMARY_STAFF_ABSENT") % ", ".join(absent))
	if s.get("assistant_served", 0) > 0:
		lines.append(tr("SUMMARY_ASSISTANT") % s["assistant_served"])
	if s.get("cleaner_cleaned", 0) > 0:
		lines.append(tr("SUMMARY_CLEANER") % s["cleaner_cleaned"])
	var wedding := int(s.get("wedding", 0))
	if wedding != 0:
		lines.append(tr("SUMMARY_WEDDING_DONE" if wedding > 0 else "SUMMARY_WEDDING_LOST"))
	if int(s.get("rival", 0)) > 0:
		lines.append(tr("SUMMARY_RIVAL"))
	var review := int(s.get("influencer_review", 0))
	if review != 0:
		lines.append(tr(["SUMMARY_INFLUENCER_BAD", "", "SUMMARY_INFLUENCER_OK", "SUMMARY_INFLUENCER_GOOD"][review + 1]))
	if s.get("shop_inspection", -1) >= 0:
		var passed: bool = s["shop_inspection"] >= GameState.balance.shop_inspection_pass_score
		lines.append(tr("SUMMARY_SHOP_INSPECTION_PASS" if passed else "SUMMARY_SHOP_INSPECTION_FAIL") % s["shop_inspection"])
	if s.get("deliveries", 0) + s.get("deliveries_lost", 0) > 0:
		lines.append(tr("SUMMARY_DELIVERIES") % [s.get("deliveries", 0), _money(s.get("delivery_revenue", 0.0)), s.get("deliveries_lost", 0)])
	var profit_line := tr("SUMMARY_PROFIT") % _money(s["profit"])
	if s.has("profit_yesterday"):
		profit_line += "   " + tr("SUMMARY_YESTERDAY") % _money(float(s["profit_yesterday"]))
	lines.append(profit_line)
	if s.get("record", false):
		lines.append(tr("SUMMARY_RECORD"))
	lines.append_array(loan_lines(s))
	lines.append_array([
		tr("SUMMARY_MONEY") % _money(s["money"]),
		"",
		tr("SUMMARY_SERVED") % [s["served"], s["kg_sold"]],
		tr("SUMMARY_LOST") % s["lost"],
		tr("SUMMARY_EXPENSIVE") % s["too_expensive"],
		tr("SUMMARY_BAD_FISH") % s["bad_fish"],
	])
	if s["haggles"] > 0:
		lines.append(tr("SUMMARY_HAGGLES") % s["haggles"])
	if s.get("napas", 0) > 0:
		lines.append(tr("SUMMARY_NAPAS") % s["napas"])
	if s["stolen"] > 0:
		lines.append(tr("SUMMARY_STOLEN") % s["stolen"])
	if s["discarded"] > 0:
		lines.append(tr("SUMMARY_DISCARDED") % s["discarded"])
	lines.append(tr("SUMMARY_LEFTOVER_SHOP" if s.get("activity_mode", "") == "shop" else "SUMMARY_LEFTOVER") % s.get("leftover", 0))
	# Fase 19 (jurado, jugador nuevo): un día "en rojo" con pescado guardado no es plata perdida.
	if int(s.get("leftover", 0)) > 0 and float(s.get("leftover_value", 0.0)) >= 0.01:
		lines.append(tr("SUMMARY_LEFTOVER_VALUE") % GameState.format_money(float(s["leftover_value"])))
	lines.append(tr("SUMMARY_REPUTATION") % [s["reputation_start"], s["reputation"]])
	var why := reputation_reason(s)
	if why != "":
		lines.append(why)
	_body.text = "\n".join(lines)
	_refresh_plan()
	open()


func _show_renovation_summary(s: Dictionary) -> void:
	var lines: PackedStringArray = []
	# La casa (o un local listo, sin nada que renovar) no muestra avance de renovación.
	var local := GameState.get_local(str(s.get("activity", "")))
	if s.get("activity_mode", "") != "home" and local and local.total_objects() > 0:
		lines.append_array([
			tr("SUMMARY_RENO_PROGRESS") % [int(float(s["reno_start"]) * 100), int(float(s["renovation"]) * 100)],
			tr("SUMMARY_RENO_MATERIALS") % _money(s["materials"]),
			tr("SUMMARY_RENO_REWARDS") % _money(s["reno_rewards"]),
			"",
		])
	if s.get("mission_rewards", 0.0) > 0.0:
		lines.append(tr("SUMMARY_MISSION_REWARDS") % _money(s["mission_rewards"]))
	lines.append(tr("SUMMARY_PROFIT") % _money(s["profit"]))
	lines.append_array(loan_lines(s))
	lines.append_array([
		tr("SUMMARY_MONEY") % _money(s["money"]),
		tr("SUMMARY_REPUTATION") % [s["reputation_start"], s["reputation"]],
	])
	_body.text = "\n".join(lines)
	_refresh_plan()
	open()


## La noche en la finca (Fase 13): por línea, las cajas hechas y vendidas, lo que pagaron y qué la frenó; las
## remesas de las pescaderías, los sueldos, lo invertido y la ganancia del día.
func _show_plant_summary(s: Dictionary) -> void:
	var lines: PackedStringArray = []
	var plant: Dictionary = s.get("plant", {})
	var plant_lines: Array = plant.get("lines", [])
	# Con más de dos líneas, una fila por línea (con qué la frenó al final) para que el resumen quepa.
	var compact := plant_lines.size() > 2
	for entry: Dictionary in plant_lines:
		var li := int(entry.get("index", 0))
		var data: LineData = GameState.lines_data[li]
		var line_name := tr("SIGN_LINE") % [li + 1, tr(data.name_key)]
		var row := tr("SUMMARY_PLANT_LINE") % [line_name, int(entry.get("boxes", 0)), int(entry.get("sold", 0)),
			_money(float(entry.get("sales", 0.0)))]
		if compact:
			match str(entry.get("bottleneck", "none")):
				"cold":
					row += " · " + tr("SUMMARY_PLANT_SLOW_COLD_SHORT")
				"station":
					row += " · " + tr("SUMMARY_PLANT_SLOW_SHORT") % tr(data.station_keys[int(entry.get("station", 0))])
			lines.append(row)
			continue
		lines.append(row)
		match str(entry.get("bottleneck", "none")):
			"cold":
				lines.append(tr("SUMMARY_PLANT_SLOW_COLD"))
			"station":
				var station := tr(data.station_keys[int(entry.get("station", 0))])
				lines.append(tr("SUMMARY_PLANT_SLOW" if bool(entry.get("station_has_operator", true)) else "SUMMARY_PLANT_SLOW_NO_OPERATOR") % station)
			_:
				lines.append(tr("SUMMARY_PLANT_NO_SLOW"))
	lines.append(tr("SUMMARY_PLANT_TRIPS") % int(plant.get("trips", 0)))
	# Fase 14: los grados, los subproductos, el pedido, la inspección y la libreta.
	var grades: Array = plant.get("grades", [0, 0, 0])
	if grades.size() == 3 and int(grades[1]) + int(grades[2]) > 0:
		lines.append(tr("SUMMARY_PLANT_GRADES") % [int(grades[1]), int(grades[2])])
	if float(plant.get("byproducts", 0.0)) > 0.0:
		lines.append(tr("SUMMARY_PLANT_BYPRODUCTS") % _money(float(plant["byproducts"])))
	var contract: Dictionary = plant.get("contract", {})
	if not contract.is_empty():
		if int(contract.get("done", 0)) >= int(contract.get("need", 1)):
			lines.append(tr("SUMMARY_PLANT_CONTRACT_OK") % int(contract["need"]))
		else:
			lines.append(tr("SUMMARY_PLANT_CONTRACT_OPEN") % [int(contract.get("done", 0)), int(contract.get("need", 0))])
	match str(plant.get("inspection", "")):
		"pass":
			lines.append(tr("SUMMARY_PLANT_INSPECTION_PASS") % int(plant.get("seal_days", 0)))
		"fail":
			lines.append(tr("SUMMARY_PLANT_INSPECTION_FAIL"))
	if float(s.get("notebook_rewards", 0.0)) > 0.0:
		lines.append(tr("SUMMARY_PLANT_NOTEBOOK") % _money(float(s["notebook_rewards"])))
	# Fase 15: la flota, lo exportado y la temporada.
	if int(plant.get("fleet_boxes", 0)) > 0:
		lines.append(tr("SUMMARY_FLEET") % int(plant["fleet_boxes"]))
	if int(plant.get("exported", 0)) > 0:
		lines.append(tr("SUMMARY_EXPORTED") % [int(plant["exported"]), _money(float(plant.get("exported_sales", 0.0)))])
	var season_id := str(plant.get("season", ""))
	if season_id != "":
		for season in GameState.seasons:
			if season.id == season_id:
				lines.append(tr("SUMMARY_SEASON") % [tr(season.name_key), tr(season.description_key)])
	if float(s.get("remittance", 0.0)) > 0.0:
		lines.append(tr("SUMMARY_PLANT_REMITTANCE") % _money(s["remittance"]))
	if s.get("mission_rewards", 0.0) > 0.0:
		lines.append(tr("SUMMARY_MISSION_REWARDS") % _money(s["mission_rewards"]))
	if s.get("wages", 0.0) > 0.0:
		lines.append(tr("SUMMARY_PLANT_WAGES") % _money(s["wages"]))
	if s.get("plant_hiring", 0.0) > 0.0:
		lines.append(tr("SUMMARY_PLANT_HIRING") % _money(s["plant_hiring"]))
	if s.get("plant_upgrades", 0.0) > 0.0:
		lines.append(tr("SUMMARY_PLANT_INVESTED") % _money(s["plant_upgrades"]))
	# Fase 21 (P-21): la ganancia del día, la plata y el récord van arriba (antes quedaban al final de la lista, debajo
	# de cada línea, los grados, el pedido...). Después, el detalle.
	var profit_line := tr("SUMMARY_PROFIT") % _money(s["profit"])
	if s.has("profit_yesterday"):
		profit_line += "   " + tr("SUMMARY_YESTERDAY") % _money(float(s["profit_yesterday"]))
	var top: PackedStringArray = [profit_line]
	if s.get("record", false):
		top.append(tr("SUMMARY_RECORD"))
	top.append(tr("SUMMARY_MONEY") % _money(s["money"]))
	top.append("")
	lines = top + lines
	lines.append_array(loan_lines(s))
	_body.text = "\n".join(lines)
	_refresh_plan()
	open()
	# Fase 15: la noche en que se llega al final, la escena de cierre (una sola vez).
	if bool(GameState.company.get("final_pending", false)):
		(func() -> void: get_tree().call_group("menu_host", "open_menu", "ending")).call_deferred()


## La próxima misión en el plan de mañana: qué hay que hacer (su descripción, no solo el nombre) y, si pide
## comprar una zona o un local, cuánto cuesta (y la reputación que pide, si todavía no la tiene: revisión 2
## del Paso 5, juntaba la plata y el mapa no lo dejaba comprar); si no, cómo va.
static func mission_line(mission: GoalData) -> String:
	var task := Settings.key_text(TranslationServer.translate(mission.description_key)).trim_suffix(".")
	var status := GameState.goal_progress_text(mission)
	var reputation_needed := mission_reputation_needed(mission)
	if mission.kind == GoalData.Kind.ZONE and GameState.get_zone(mission.target_id):
		status = GameState.format_money(GameState.get_zone(mission.target_id).unlock_cost)
	elif mission.kind == GoalData.Kind.LOCAL_OWNED:
		var local := _mission_local(mission)
		if local:
			status = GameState.format_money(local.price)
			if mission.target_id == "":
				status = TranslationServer.translate("SUMMARY_PRICE_FROM") % status
	if reputation_needed > GameState.reputation + 0.001:
		status = TranslationServer.translate("SUMMARY_MISSION_NEEDS_REPUTATION") % [status, reputation_needed]
	return TranslationServer.translate("SUMMARY_NEXT_MISSION") % [task, status, GameState.format_money(GameState.mission_reward(mission))]


## Fase 18 (revisión del jurado, ronda 2): el préstamo del vecino de hoy y lo que se le devolvió en la noche, justo antes
## del dinero total, para que las cuentas cuadren (ganancia + préstamo − devuelto).
static func loan_lines(s: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	if float(s.get("loan", 0.0)) > 0.0:
		out.append(TranslationServer.translate("SUMMARY_LOAN_TODAY") % GameState.format_money(float(s["loan"])))
	var repaid := float(s.get("loan_repaid", 0.0))
	if repaid <= 0.0 and GameState.loan_debt > 0.005:
		out.append(TranslationServer.translate("HUD_DEBT") % GameState.format_money(GameState.loan_debt))
	if repaid > 0.0:
		if GameState.loan_debt > 0.005:
			out.append(TranslationServer.translate("SUMMARY_LOAN_REPAID") % [GameState.format_money(repaid),
				GameState.format_money(GameState.loan_debt)])
		else:
			out.append(TranslationServer.translate("SUMMARY_LOAN_DONE") % GameState.format_money(repaid))
	return out


## Fase 19 (P-29): los tres últimos días fueron en la calle de otra zona de Colombia y en cada uno la reputación terminó
## más baja que el día anterior (lo dice el libro de cuentas: no hace falta guardar nada nuevo).
static func rep_falling_away_from_barrio() -> bool:
	var h := GameState.history
	if h.size() < 4:
		return false
	for i in range(h.size() - 3, h.size()):
		var e: Dictionary = h[i]
		var zone := GameState.get_zone(str(e.get("place", ""))) if GameState.unlocked_zones.has(str(e.get("place", ""))) else null
		if zone == null or zone.id == "barrio" or zone.region != "colombia" or str(e.get("mode", "")) != "":
			return false
		if float(e.get("reputation", 0.0)) >= float((h[i - 1] as Dictionary).get("reputation", 0.0)) - 0.005:
			return false
	return true


## Revisión del jurado, ronda 2: si mañana trabaja en la calle de otra zona y la plata no alcanza para el permiso y tres
## pescados baratos, el resumen sugiere La Esperanza (allá el permiso es el más barato). Antes nada lo decía y, en
## Noruega, el préstamo del vecino se iba en el permiso cada noche.
static func street_low_money(choice: String) -> bool:
	var zone := GameState.get_zone(choice) if GameState.unlocked_zones.has(choice) else null
	if zone == null or choice == "barrio" or GameState.get_zone("barrio") == null:
		return false
	return GameState.money < zone.daily_cost + GameState.cheapest_fish_cost() * 3.0


## Lo que hace falta guardar para comprar pescado en esa pescadería: nada si sus neveras y vitrinas tienen 5 o más
## pescados que se pueden vender; si no, lo de tres pescados baratos (como al pagar los sueldos en la mañana).
static func _fish_reserve(shop_id: String) -> float:
	# Los que seguirán vendibles mañana (antes contaba los de esta noche y el aviso no cuadraba con la mañana).
	return 0.0 if GameState.shop_sellable_after_night(shop_id) >= 5 else GameState.cheapest_fish_cost() * 3.0


## El local de una misión de comprar local ("Su propio local" no pide uno en especial: el más barato que todavía no es
## suyo).
static func _mission_local(mission: GoalData) -> LocalData:
	var local := GameState.get_local(mission.target_id)
	if mission.target_id == "":
		for l in GameState.locals:
			if l.kind == "shop" and not GameState.get_property(l.id).get("owned", false) and (local == null or l.price < local.price):
				local = l
	return local


## La reputación que pide la próxima misión (la de llegar a una reputación, o la zona o el local que hay que comprar), o 0.
static func mission_reputation_needed(mission: GoalData) -> float:
	if mission.kind == GoalData.Kind.REPUTATION:
		return mission.target
	if mission.kind == GoalData.Kind.ZONE and GameState.get_zone(mission.target_id):
		return GameState.get_zone(mission.target_id).unlock_reputation
	if mission.kind == GoalData.Kind.LOCAL_OWNED:
		var local := _mission_local(mission)
		return local.required_reputation if local else 0.0
	return 0.0


## Fase 18 (P-08): si la reputación bajó hoy, por qué (lo que más la bajó entre los clientes que se cansaron de
## esperar, los que encontraron caro, el pescado dañado y los domicilios vencidos) y qué hacer. Antes el resumen
## decía "Perdidos: 5" y "Reputación 2,1 → 1,6" en renglones separados, sin unirlos. Vacío si no bajó.
static func reputation_reason(s: Dictionary) -> String:
	if float(s.get("reputation", 0.0)) >= float(s.get("reputation_start", 0.0)) - 0.01:
		return ""
	var b := GameState.balance
	var causes := [
		["lost", int(s.get("lost", 0)) * -b.rep_lost_customer, "SUMMARY_REP_WHY_LOST"],
		# Fase 19 (D-332): lo que de verdad bajó (solo los primeros de cada especie en el día quitan reputación).
		["too_expensive", float(s.get("too_expensive_rep", int(s.get("too_expensive", 0)) * -b.rep_too_expensive)), "SUMMARY_REP_WHY_EXPENSIVE"],
		["bad_fish", int(s.get("bad_fish", 0)) * -b.rep_bad_fish, "SUMMARY_REP_WHY_BAD_FISH"],
		["deliveries_lost", int(s.get("deliveries_lost", 0)) * -b.rep_delivery_expired, "SUMMARY_REP_WHY_DELIVERIES"],
		# Fase 22 (P-78): la inspección reprobada y la mala reseña de la influenciadora también son causas.
		["inspection_rep", float(s.get("inspection_rep", 0.0)), "SUMMARY_REP_WHY_INSPECTION"],
		["influencer_review", -b.influencer_rep_bad if int(s.get("influencer_review", 0)) == -1 else 0.0, "SUMMARY_REP_WHY_REVIEW"],
	]
	causes.sort_custom(func(x: Array, y: Array) -> bool: return float(x[1]) > float(y[1]))
	var top: Array = causes[0]
	# Solo si esa causa explica al menos la mitad de lo que bajó (si no, fue otra cosa: la inspección, una reseña…).
	var drop := float(s.get("reputation_start", 0.0)) - float(s.get("reputation", 0.0))
	if float(top[1]) <= 0.0 or float(top[1]) < drop * 0.5:
		return ""
	var text := Settings.key_text(TranslationServer.translate(str(top[2])))
	if text.contains("%d"):
		text = text % int(s.get(str(top[0]), 0))
	# Si fue por los clientes cansados y trabaja en la calle de otra zona de Colombia, que La Esperanza es más tranquila.
	if top[0] == "lost" and quieter_tip_applies():
		text += " " + TranslationServer.translate("SUMMARY_REP_QUIETER")
	return text


## El consejo de ir al barrio sirve en la calle de otra zona de Colombia (no en la pescadería ni en Noruega).
static func quieter_tip_applies() -> bool:
	return not GameState.is_at_property() and GameState.zone_id != "barrio" and GameState.get_zone() \
		and GameState.get_zone().region == "colombia"


func _refresh_plan() -> void:
	# Último día de la demo: no hay mañana que planear; el botón lleva a la página del fin de la demo.
	var demo_over := GameState.is_demo_over()
	warning.visible = false
	# La tarjeta de la finca se vuelve a mostrar más abajo solo si sigue en oferta (comprada, el plan es otro).
	var focus_in_card := finca_card.is_ancestor_of(get_viewport().gui_get_focus_owner()) if is_inside_tree() and get_viewport().gui_get_focus_owner() else false
	finca_card.visible = false
	if focus_in_card and visible:
		_next_button.grab_focus()
	_plan_title.text = "DEMO_END_PLAN_TITLE" if demo_over else "SUMMARY_PLAN"
	for c: Control in [_zones_title, _zones_scroll, _map_button]:
		c.visible = not demo_over
	if demo_over:
		# También aquí dice si el día quedó guardado (con el juego completo se sigue en el día siguiente).
		_tomorrow.text = tr("DEMO_END")
		if not GameState.quick_test:
			_tomorrow.text += "\n\n" + tr("SUMMARY_AUTOSAVE" if day_saved else "DEMO_SAVE_RETRY")
		_next_button.text = "DEMO_END_BUTTON"
		_fit_height.call_deferred()
		return
	if GameState.is_plant():
		_refresh_plant_plan()
		return
	for c: Control in [_zones_title, _zones_scroll, _map_button]:
		c.visible = true
	var tomorrow := GameState.day + 1
	var plan: PackedStringArray = [tr("SUMMARY_TOMORROW") % [GameState.get_weekday_name(tomorrow),
		GameState.get_weather_name(GameState.forecast)]]
	plan.append(tr(["SUMMARY_WEATHER_TIP_SUNNY", "SUMMARY_WEATHER_TIP_CLOUDY", "SUMMARY_WEATHER_TIP_RAIN"][GameState.forecast]))
	if GameState.get_weekday(tomorrow) == 4:
		plan.append(tr("SUMMARY_FRIDAY_TIP"))
	# La temporada del lugar elegido para mañana (puede ser otra región).
	var region_tomorrow := GameState.region_of_choice(selected_zone)
	var season_tomorrow := GameState.active_season(tomorrow, region_tomorrow)
	if season_tomorrow and GameState.active_season() != season_tomorrow:
		plan.append(tr("SEASON_STARTS_TOMORROW") % [tr(season_tomorrow.name_key), tr(season_tomorrow.description_key)])
	elif season_tomorrow:
		plan.append(tr("SEASON_CONTINUES") % tr(season_tomorrow.name_key))
	else:
		# Aviso con tiempo: la próxima temporada en esta región (para comprar y preparar).
		for ahead in range(2, 6):
			var upcoming := GameState.active_season(GameState.day + ahead, region_tomorrow)
			if upcoming:
				plan.append(tr("SEASON_SOON") % [tr(upcoming.name_key), ahead])
				break
	var news := GameState.get_news_texts(GameState.next_market_news)
	if news.is_empty():
		plan.append(tr("SUMMARY_NO_NEWS"))
	else:
		plan.append_array(news)
	plan.append("")
	# Fase 18 (P-07): si mañana trabaja en su pescadería con empleados y la plata no alcanza para los servicios, los
	# sueldos y algo de pescado, se avisa esta noche (antes se podía gastar todo en el resumen y amanecer sin con qué
	# comprar pescado). En la calle no se pagan sueldos y el permiso es poco.
	# Revisión del jurado, ronda 2: la cifra que se dice es la que cuenta en la mañana (los gastos y, si las neveras están
	# casi vacías, lo de tres pescados); antes decía solo los gastos y el aviso de la mañana parecía contradecirlo.
	var needed := GameState.fixed_costs_for_choice(selected_zone)
	if selected_zone.begins_with(GameState.SHOP_CHOICE_PREFIX):
		needed += _fish_reserve(selected_zone.trim_prefix(GameState.SHOP_CHOICE_PREFIX))
	var warn := ""
	if selected_zone.begins_with(GameState.SHOP_CHOICE_PREFIX) and GameState.total_wages() > 0.0 and GameState.money < needed:
		warn = tr("SUMMARY_LOW_MONEY") % [GameState.format_money(GameState.money), GameState.format_money(needed)]
	elif rep_falling_away_from_barrio() and selected_zone != "barrio":
		warn = tr("SUMMARY_REP_FALLING") % tr(GameState.get_zone().name_key)
	elif street_low_money(selected_zone):
		warn = tr("SUMMARY_LOW_MONEY_STREET") % [GameState.format_money(GameState.money),
			GameState.format_money(GameState.get_zone(selected_zone).daily_cost), GameState.format_money(GameState.get_zone("barrio").daily_cost)]
	warning.text = warn
	warning.visible = warn != ""
	plan.append(GameState.get_next_goal_text())
	var mission := GameState.next_mission()
	if mission:
		plan.append(mission_line(mission))
		# Fase 18 (P-08): si la misión pide más reputación de la que tiene, cómo subirla.
		if mission_reputation_needed(mission) > GameState.reputation + 0.001:
			plan.append(tr("SUMMARY_REP_HOW") + (" " + tr("SUMMARY_REP_QUIETER") if quieter_tip_applies() else ""))
	if GameState.quick_test:
		plan.append(tr("MOD_NO_SAVE" if GameState.moderator else "QUICK_TEST_NO_SAVE"))
	else:
		plan.append(tr("SUMMARY_AUTOSAVE") if day_saved else tr("SUMMARY_AUTOSAVE_RETRY"))
	if GameState.is_demo():
		var left := GameState.balance.demo_days - GameState.day
		plan.append(tr("DEMO_TOMORROW_LAST") if left == 1 else tr("DEMO_DAYS_LEFT") % left)
	_next_button.text = "SUMMARY_NEXT_DAY"
	_map_button.text = Settings.key_text(tr("SUMMARY_OPEN_MAP"))
	_tomorrow.text = "\n".join(plan)
	_fit_height.call_deferred()

	# Si el foco estaba en un botón de la lista, pasa a "Siguiente día" (los botones se rehacen).
	var focus := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	var had_focus := focus != null and (_zones_box.is_ancestor_of(focus) or finca_card.is_ancestor_of(focus))
	for child in _zones_box.get_children():
		_zones_box.remove_child(child)
		child.queue_free()
	if had_focus and visible:
		_next_button.grab_focus()
	# Fase 13: con la pescadería abierta y el permiso de Noruega, la finca (el segundo acto, D-261). Fase 22 (P-62): en
	# su tarjeta, arriba del plan.
	finca_card.visible = GameState.finca_offered() and not GameState.is_plant()
	if finca_card.visible:
		_finca_info.text = tr("SUMMARY_FINCA_OFFER") % _money(GameState.plant_balance.finca_price)
	for z in GameState.zones:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		var info := make_label("", 360, false)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var details := tr(z.description_key) + "\n" + tr("ZONE_DAILY_COST") % _money(z.daily_cost)
		if not GameState.is_zone_unlocked(z.id) and GameState.zone_unlock_problem(z.id) == "ZONE_NEEDS_REPUTATION":
			details = tr("ZONE_DAILY_COST") % _money(z.daily_cost)
		info.text = "%s\n%s" % [tr(z.name_key), details]
		info.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		row.add_child(info)
		var button := Button.new()
		button.custom_minimum_size = Vector2(220, 48)
		button.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		if GameState.is_zone_unlocked(z.id):
			button.text = tr("ZONE_SELECTED") if z.id == selected_zone else tr("ZONE_WORK_HERE")
			button.disabled = z.id == selected_zone
			if button.disabled:
				_mark_chosen(button)
			button.pressed.connect(_select_zone.bind(z.id))
		else:
			button.text = tr("ZONE_UNLOCK") % _money(z.unlock_cost)
			var problem := GameState.zone_unlock_problem(z.id)
			if problem == "ZONE_NEEDS_REPUTATION":
				button.disabled = true
				info.text += "\n" + tr("ZONE_NEEDS_REPUTATION") % z.unlock_reputation
			elif problem != "":
				button.disabled = true
				info.text += "\n" + tr(problem)
			button.pressed.connect(_unlock_zone.bind(z.id))
		row.add_child(button)
		_zones_box.add_child(row)
	for l in GameState.locals:
		var p := GameState.get_property(l.id)
		if not p.owned:
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var info := make_label("", 330, false)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		row.add_child(info)
		var local_choice := GameState.LOCAL_CHOICE_PREFIX + l.id
		if l.kind == "home":
			info.text = "%s\n%s" % [tr(l.name_key), tr("SUMMARY_HOME_INFO") % GameState.home_comfort(l.id)]
			row.add_child(_choice_button(local_choice, "SUMMARY_GO_HOME"))
		elif p.completed:
			var ready: bool = GameState.shop_readiness(l.id).ready
			info.text = "%s\n%s" % [tr(l.name_key), tr("SUMMARY_SHOP_READY") if ready else tr("SUMMARY_LOCAL_DONE")]
			row.add_child(_choice_button(local_choice, "SUMMARY_FURNISH"))
			if ready:
				row.add_child(_choice_button(GameState.SHOP_CHOICE_PREFIX + l.id, "SUMMARY_OPEN_SHOP"))
		else:
			info.text = "%s\n%s" % [tr(l.name_key), tr("SUMMARY_LOCAL_PROGRESS") % int(GameState.renovation_progress(l.id) * 100)]
			row.add_child(_choice_button(local_choice, "SUMMARY_RENOVATE"))
		_zones_box.add_child(row)


## El plan de mañana en la finca: siempre la finca (no se viaja), el clima, la misión de ahora y si el día quedó
## guardado. Sin la lista de lugares ni el mapa.
func _refresh_plant_plan() -> void:
	for c: Control in [_zones_title, _zones_scroll, _map_button]:
		c.visible = false
	var tomorrow := GameState.day + 1
	var plan: PackedStringArray = [tr("SUMMARY_TOMORROW") % [GameState.get_weekday_name(tomorrow),
		GameState.weather_name_on(GameState.forecast, tomorrow)]]
	var moved_tonight := int(GameState.company.get("moved_day", -1)) == GameState.day and GameState.history.size() > 0 \
		and str(GameState.history[GameState.history.size() - 1].get("place", "")) != GameState.PLANT_ID
	plan.append(tr("SUMMARY_FINCA_BOUGHT" if moved_tonight else "SUMMARY_PLANT_TOMORROW"))
	# Fase 15: la venta de esta noche y la temporada de mañana.
	if int(GameState.company.get("sold_day", -1)) == GameState.day:
		plan.append(tr("SUMMARY_SOLD") % [GameState.plant.partners, roundi(GameState.plant_balance.partner_bonus * 100.0 * GameState.plant.partners)])
	var tomorrow_season := GameState.active_season(tomorrow, "plant")
	if tomorrow_season:
		plan.append(tr("SUMMARY_SEASON") % [tr(tomorrow_season.name_key), tr(tomorrow_season.description_key)])
	plan.append("")
	var mission := GameState.next_mission()
	if mission:
		plan.append(mission_line(mission))
	if GameState.quick_test:
		plan.append(tr("MOD_NO_SAVE" if GameState.moderator else "QUICK_TEST_NO_SAVE"))
	else:
		plan.append(tr("SUMMARY_AUTOSAVE") if day_saved else tr("SUMMARY_AUTOSAVE_RETRY"))
	_next_button.text = "SUMMARY_NEXT_DAY"
	_tomorrow.text = "\n".join(plan)
	_update_delegate_button()
	_update_sell_button()
	_fit_height.call_deferred()


## Fase 14: con el jefe de planta, "Que el jefe de planta lleve mañana" (un día delegado: 60 %, sin eventos).
var _delegate_button: Button


func _update_delegate_button() -> void:
	var can := GameState.is_plant() and GameState.plant and GameState.plant.manager and not GameState.day_running
	if _delegate_button == null:
		if not can:
			return
		_delegate_button = make_small_button("SUMMARY_DELEGATE")
		_delegate_button.name = "Delegate"
		_delegate_button.custom_minimum_size.x = 360
		_delegate_button.size_flags_horizontal = SIZE_SHRINK_CENTER
		_delegate_button.pressed.connect(_on_delegate)
		_next_button.get_parent().add_child(_delegate_button)
		_next_button.get_parent().move_child(_delegate_button, _next_button.get_index())
	_delegate_button.visible = can


## Fase 15: desde el complejo, "Vender la empresa (N socios)": abre la ventana de vender (D-274).
var _sell_button: Button


func _update_sell_button() -> void:
	var can := GameState.is_plant() and GameState.plant and GameState.plant.stage >= 4 and not GameState.day_running
	if _sell_button == null:
		if not can:
			return
		_sell_button = make_small_button("")
		_sell_button.name = "SellCompany"
		_sell_button.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
		_sell_button.custom_minimum_size.x = 360
		_sell_button.size_flags_horizontal = SIZE_SHRINK_CENTER
		_sell_button.pressed.connect(func() -> void: get_tree().call_group("menu_host", "open_menu", "sell"))
		_next_button.get_parent().add_child(_sell_button)
		_next_button.get_parent().move_child(_sell_button, _next_button.get_index())
	_sell_button.visible = can
	if can:
		_sell_button.text = tr("SUMMARY_SELL_COMPANY") % GameState.partners_if_sold()


func _on_delegate() -> void:
	var result := GameState.delegate_day()
	if result.is_empty():
		return
	Audio.play("register", -3.0)
	if retry_save.is_valid():
		day_saved = retry_save.call()
	var s := GameState.get_summary()
	show_summary(s)
	_message.text = tr("SUMMARY_DELEGATED") % [GameState.day, _money(float(result["sales"])), _money(float(result["paid"])),
		roundi(GameState.plant_balance.delegate_share * 100.0)]
	# Con el aviso puesto, el resumen se vuelve a acomodar (revisión ronda 2: después de delegar no cabía).
	_fit_height.call_deferred()


func _choice_button(choice: String, key: String) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(150, 48)
	button.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	button.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
	button.text = tr("ZONE_SELECTED") if selected_zone == choice else tr(key)
	button.disabled = selected_zone == choice
	if button.disabled:
		_mark_chosen(button)
	button.pressed.connect(_select_zone.bind(choice))
	return button


## El botón de lo elegido no se aprieta, pero no debe verse apagado (G6: era gris sobre gris, contraste de 4,1
## a 1): letra clara sobre el turquesa oscuro, con una raya clara abajo. Fase 21 (P-42): sin el borde dorado, que es
## el del foco: con el mando no se sabía si el borde marcaba lo elegido o dónde estaba el foco.
static func _mark_chosen(button: Button) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = UIStyle.COLOR_ACCENT_DARK
	box.border_color = UIStyle.COLOR_TEXT
	box.border_width_bottom = 4
	box.set_corner_radius_all(8)
	box.set_content_margin_all(8)
	button.add_theme_stylebox_override("disabled", box)
	button.add_theme_color_override("font_disabled_color", UIStyle.COLOR_TEXT)


func _select_zone(zone_id: String) -> void:
	selected_zone = zone_id
	_refresh_plan()


func _unlock_zone(zone_id: String) -> void:
	if GameState.unlock_zone(zone_id):
		selected_zone = zone_id
		_message.text = tr("ZONE_UNLOCKED_MSG") % tr(GameState.get_zone(zone_id).name_key)
	_refresh_plan()


func _money(amount: float) -> String:
	return GameState.format_money(amount)


## Con un plan largo (noticias, temporada, consejo del clima) o un día con muchas cifras (la pescadería
## con empleados) y el texto grande (Steam Deck al 120 %), el resumen se ajusta para caber entero (el
## botón de dormir siempre se ve): primero se achica la lista de lugares y, si no basta, las cifras del
## día van con la letra de detalle.
func _fit_height() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	# A lo ancho: si el resumen no cabe (texto al 140 % en la Steam Deck), la columna de resultados parte
	# renglones en vez de salirse de la pantalla (revisión del Paso 8, ronda 3). Con el texto normal no cambia.
	var over_w := _over_width()
	if over_w > 0.0 and _body.autowrap_mode == TextServer.AUTOWRAP_OFF:
		_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body.custom_minimum_size.x = maxf(BODY_MIN_WIDTH, floorf(_body.size.x - over_w) - 4.0)  # 4: por el redondeo
		await get_tree().process_frame
		if not is_inside_tree():
			return
	# Desde como está ahora (al elegir otro lugar no se vuelve a armar alto por un cuadro): si se pasa,
	# se achica la lista; si sobra espacio, la lista vuelve a crecer hasta su alto normal.
	var over := _over_height()
	var h := _zones_scroll.custom_minimum_size.y
	if over > 0.0:
		h = maxf(ZONES_MIN_HEIGHT, h - over)
	elif h < ZONES_HEIGHT:
		h = minf(ZONES_HEIGHT, h - over)
	_zones_scroll.custom_minimum_size.y = h
	if over > 0.0 and (h <= ZONES_MIN_HEIGHT or not _zones_scroll.visible) and _over_height() > 0.0:
		_body.add_theme_font_size_override("font_size", UIStyle.SIZE_DETAIL)
		await get_tree().process_frame
		if not is_inside_tree():
			return
	# Si con la letra chica todavía no cabe, los resultados se desplazan (rueda o stick derecho).
	_body_scroll.custom_minimum_size.y = _body.get_combined_minimum_size().y
	var still := _over_height()
	if still > 0.0:
		_body_scroll.custom_minimum_size.y = maxf(BODY_MIN_HEIGHT, _body.get_combined_minimum_size().y - still)
		_body_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO


func _process(delta: float) -> void:
	if visible and _body_scroll and _body_scroll.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		UIStyle.scroll_with_gamepad(_body_scroll, delta, false)


## Margen arriba y abajo del resumen (en la Steam Deck cada línea cuenta).
const HEIGHT_MARGIN := 8.0
## Ancho de la columna de resultados; si no cabe, se achica hasta BODY_MIN_WIDTH y parte renglones.
const BODY_WIDTH := 520.0
const BODY_MIN_WIDTH := 360.0
## Alto mínimo de los resultados cuando se desplazan.
const BODY_MIN_HEIGHT := 200.0


## Cuánto se pasa el resumen del ancho que se ve (negativo si cabe).
func _over_width() -> float:
	var panel := _column.get_parent() as Control
	return panel.get_combined_minimum_size().x - (get_viewport_rect().size.x - 2.0 * HEIGHT_MARGIN)


## Cuánto se pasa el resumen del alto que se ve (negativo si cabe).
func _over_height() -> float:
	var panel := _column.get_parent() as Control
	return panel.get_combined_minimum_size().y - (get_viewport_rect().size.y - 2.0 * HEIGHT_MARGIN)
