extends Node
## Estado de la partida: dinero, día, reloj, zona, clima, eventos, reputación,
## precios, estadísticas y lo que queda en la carretilla entre días.
## Es un autoload: se usa desde cualquier script como `GameState`.

signal money_changed(money: float)
signal clock_minute(minutes: int)
signal day_started(day: int)
signal day_ended(summary: Dictionary)
## Justo antes de calcular el resumen del día: la escena cobra lo pendiente (por ejemplo,
## los domicilios a medio entregar) para que el resumen y el libro de cuentas lo incluyan.
signal day_closing
signal reputation_changed(reputation: float)
signal zone_unlocked(zone_id: String)
signal tool_bought(tool: ToolData)
## Mensaje corto para mostrar en pantalla (lo muestra el HUD).
signal notify(text: String)
## Aviso que no se tapa con los comunes por unos segundos: explicaciones de la primera vez y la primera venta.
signal notify_important(text: String)
## Se cumplió una misión o se desbloqueó un logro.
signal goal_completed(goal: GoalData, is_achievement: bool)
## Se compró algo en la planta (operario, mejora, puerta) o se vendió una pescadería desde la finca.
signal plant_changed

enum Weather { SUNNY, CLOUDY, RAIN }

const WEATHER_KEYS: Array[String] = ["WEATHER_SUNNY", "WEATHER_CLOUDY", "WEATHER_RAIN"]
const WEEKDAY_KEYS: Array[String] = ["DAY_MON", "DAY_TUE", "DAY_WED", "DAY_THU", "DAY_FRI", "DAY_SAT", "DAY_SUN"]
const BALANCE_PATH := "res://data/balance.tres"
const SPECIES_DIR := "res://data/species/"
const ZONES_DIR := "res://data/zones/"
const CUSTOMERS_DIR := "res://data/customers/"
const TOOLS_DIR := "res://data/tools/"
const LOCALS_DIR := "res://data/locals/"
const FURNITURE_DIR := "res://data/furniture/"
const EMPLOYEES_DIR := "res://data/employees/"
const MISSIONS_DIR := "res://data/missions/"
const ACHIEVEMENTS_DIR := "res://data/achievements/"
const SEASONS_DIR := "res://data/seasons/"
## Estadísticas del día que se suman a las acumuladas de la partida al terminar cada día.
const LIFETIME_DAY_KEYS: Array[String] = ["fish_sold", "served", "kg_sold", "napas", "haggles", "deliveries",
	"inspections_passed", "messes_cleaned", "assistant_served", "boxes_sold"]
## Prefijo de la opción "renovar un local" al elegir el día siguiente.
const LOCAL_CHOICE_PREFIX := "local:"
## Prefijo de la opción "abrir la pescadería" de un local.
const SHOP_CHOICE_PREFIX := "shop:"
## Versión del formato de la partida guardada. La 2 (Fase 13) agrega el acto y la empresa de Noruega; las
## partidas de la versión 1 cargan como primer acto sin perder nada (D-280). La 3 (Fase 14) agrega a la planta las
## etapas, el tanque de subproductos, el personal, la marca, el laboratorio, el sello y la libreta (lo que falta en
## una partida de la versión 2 queda como en una planta de la Fase 13).
const SAVE_VERSION := 4
## El segundo acto (Fase 13): la finca en Noruega con su planta. Es el lugar de todos los días del acto 2.
const PLANT_ID := "finca"
const PLANT_MODE := "plant"
const PLANT_SCENE := "res://world/tycoon/finca.tscn"
## Opción del día siguiente en el acto 2 (siempre la finca: el viaje es de ida, D-263).
const PLANT_CHOICE := "plant:finca"
const LINES_DIR := "res://data/lines/"
const PLANT_BALANCE_PATH := "res://data/plant_balance.tres"
## Comodidad de la cabaña de la finca (para el ánimo de la mañana, como los muebles de la casa).
const CABIN_COMFORT := 6
## 1 = Colombia (de la carretilla a la pescadería); 2 = la empresa en Noruega.
var act := 1
## La planta del acto 2 (null en el acto 1).
var plant: Plant = null
var plant_balance: PlantBalance
var lines_data: Array[LineData] = []
## Lo demás del acto 2: {"shops": {id del local: remesa por noche}, "moved_day": día de la mudanza}.
var company := {}

var balance: GameBalance
var species: Array[FishSpecies] = []
var zones: Array[ZoneData] = []
var customer_types: Array[CustomerType] = []
var tools: Array[ToolData] = []
var locals: Array[LocalData] = []
var furniture: Array[FurnitureData] = []
var employee_types: Array[EmployeeData] = []
var missions: Array[GoalData] = []
var achievements: Array[GoalData] = []
var seasons: Array[SeasonData] = []

## true desde que se empieza una partida (menú principal → Jugar).
var game_active := false
## Prueba rápida: una escena abierta directamente con F6 desde el editor. Da dinero de
## prueba y NO guarda, para no dañar la partida real del equipo. No se guarda en el archivo.
var quick_test := false
## Modo moderador (systems/moderator.gd): va con quick_test (nada se guarda ni cuenta para los logros), con dinero
## infinito si se pide y con las explicaciones de la primera vez (la prueba rápida no las muestra). No se guarda.
var moderator := false
var moderator_infinite_money := false
## Lo que tiene el moderador con dinero infinito: la plata nunca baja de esto.
const MODERATOR_MONEY := 99999.0
var money := 0.0
var day := 1
## Minutos desde la medianoche (360 = 06:00).
var time_minutes := 0.0
var reputation := 2.5
var day_running := false
var zone_id := "barrio"
var unlocked_zones: Array[String] = []
var weather: Weather = Weather.SUNNY
var forecast: Weather = Weather.SUNNY
## Noticias del mayorista de hoy y de mañana: [{"type": "deal"/"shortage", "species": id}]
var market_news: Array = []
var next_market_news: Array = []
## Fase 12, Paso 7: la partida también se guarda al terminar el día (antes del resumen) con esta marca;
## al abrirla se sigue en el día siguiente, en el mismo lugar (ver resume_finished_day). Solo es true
## mientras se escribe ese archivo.
var day_finished := false
## Fase 12, Paso 7: lo que se compró hoy en el mayorista ({id de especie: pescados, "ice": bolsas, "lemons":
## paquetes}) y el último pedido de un día anterior, para "Repetir el último pedido".
var today_order := {}
var last_order := {}
## Fase 12, Paso 7: la orden del ayudante: "line" (solo la fila) o "line_deliveries" (la fila y, cuando no
## hay a quién atender, los domicilios).
const ASSISTANT_ORDERS: Array[String] = ["line", "line_deliveries"]
var assistant_order := "line_deliveries"
## Eventos en la calle de hoy: [{"type": "inspection"/"thief"/"tourist_bus", "minute": int, "fired": bool}]
var street_events: Array = []
## Precio del mayorista hoy, por id de especie (US$/kg).
var wholesale_prices := {}
## Precio de venta que puso el jugador, por id de especie (US$/kg).
var sell_prices := {}
## Estadísticas del día actual.
var stats := {}
## Se vuelve true cuando el jugador abre la pizarra de precios (para el tutorial).
var prices_reviewed := false
## Contenido de la carretilla entre días: {"ice": float, "fish": [diccionarios de FishItem]}
var cart_state := {"ice": 0.0, "fish": [], "lemons": 0}
## Nivel de herramienta que tiene el jugador por categoría (ToolData.Category → nivel).
var tool_levels := {}
## Actividad de hoy: "" = vender en zone_id; si no, el id del local o casa donde se está.
var activity := ""
## Qué se hace en esa propiedad: "renovate" (renovar o amoblar), "shop" (pescadería abierta) o "home" (casa).
var activity_mode := ""
## Energía (0–100): baja al trabajar y se recupera al dormir. Ánimo (0–100): depende de la casa.
var energy := 100.0
var mood := 40.0
## Guía del primer día: pasos cumplidos.
var tutorial := {}
## Empleados contratados (ids de data/employees/). Trabajan los días que abre la pescadería.
var employees: Array[String] = []
## Estadísticas acumuladas de toda la partida (para misiones y logros).
var lifetime := {}
var missions_done: Array[String] = []
## Libro de cuentas: un resumen por día (los últimos HISTORY_MAX días), del más viejo al más nuevo.
var history: Array[Dictionary] = []
const HISTORY_MAX := 60
## Misiones (o logros) cumplidas de una vez que se avisan una por una; las demás van juntas en un aviso.
const GOAL_NOTICES_AT_ONCE := 2
## Versión demo: se activa al exportar con la característica "demo" (o con la opción
## fish_business/demo del proyecto). Pocos días y solo el principio del juego.
const DEMO_ZONES: Array[String] = ["barrio", "plaza"]
const DEMO_LOCALS: Array[String] = ["local_esperanza"]
var demo_override := false

## Logros desbloqueados: son de la computadora (no de la partida) y no se borran al empezar otra.
var achievements_unlocked: Array[String] = []
var achievements_path := "user://logros.json"
## Más gente por el resto del día (por ejemplo, después de una buena reseña). Vuelve a 1 cada día.
var day_flow_bonus := 1.0
## Multiplica lo que aceptan pagar los clientes hoy (la competencia lo baja).
var day_price_factor := 1.0
## Avisos de la noche (préstamo de un vecino, venta del pescado al viajar): se muestran al
## empezar el día siguiente, porque durante la noche se cambia de escena.
var overnight_notes: Array[String] = []
## Explicaciones que ya salieron en esta partida (cada una una sola vez, la primera vez que pasa algo).
var hints_seen: Array[String] = []
## Fase 21 (P-73): los últimos avisos importantes (las explicaciones salen una sola vez): se releen en la pausa,
## en "Misiones y logros". Son de la sesión (no se guardan). Cada uno: [día, hora en minutos, texto].
const RECENT_NOTICES := 10
var recent_notices: Array = []
## Explicaciones en la fila del HUD que todavía no salieron en pantalla (texto → id).
var _hint_texts := {}
## Todas las explicaciones (HINT_<ID> en las traducciones).
const HINT_IDS: Array[String] = ["too_expensive", "gave_up", "spoiled", "bad_fish", "nothing"]
## Estado de cada local: {id: {owned, sold, completed, done: {tarea: [ids]}, paint: {pared: color},
## rewarded: [tareas pagadas], photo_before, photo_after}}
var properties := {}


func _ready() -> void:
	notify_important.connect(_remember_notice)
	_load_achievements()
	_load_data()


func _load_data() -> void:
	balance = load(BALANCE_PATH)
	species.assign(_load_dir(SPECIES_DIR))
	species.sort_custom(func(a: FishSpecies, b: FishSpecies) -> bool: return a.demand_weight > b.demand_weight)
	zones.assign(_load_dir(ZONES_DIR))
	zones.sort_custom(func(a: ZoneData, b: ZoneData) -> bool: return a.order < b.order)
	customer_types.assign(_load_dir(CUSTOMERS_DIR))
	locals.assign(_load_dir(LOCALS_DIR))
	furniture.assign(_load_dir(FURNITURE_DIR))
	furniture.sort_custom(func(a: FurnitureData, b: FurnitureData) -> bool:
		return a.category < b.category or (a.category == b.category and a.price < b.price))
	employee_types.assign(_load_dir(EMPLOYEES_DIR))
	missions.assign(_load_dir(MISSIONS_DIR))
	missions.sort_custom(func(a: GoalData, b: GoalData) -> bool: return a.order < b.order)
	achievements.assign(_load_dir(ACHIEVEMENTS_DIR))
	seasons.assign(_load_dir(SEASONS_DIR))
	# Si dos caen el mismo día, gana la de mayor prioridad (active_season devuelve la primera activa).
	seasons.sort_custom(func(a: SeasonData, b: SeasonData) -> bool: return a.priority > b.priority)
	achievements.sort_custom(func(a: GoalData, b: GoalData) -> bool: return a.order < b.order)
	tools.assign(_load_dir(TOOLS_DIR))
	tools.sort_custom(func(a: ToolData, b: ToolData) -> bool:
		return a.category < b.category or (a.category == b.category and a.level < b.level))
	plant_balance = load(PLANT_BALANCE_PATH)
	lines_data.assign(_load_dir(LINES_DIR))
	lines_data.sort_custom(func(a: LineData, b: LineData) -> bool: return a.order < b.order)


func _load_dir(path: String) -> Array:
	var result := []
	var dir := DirAccess.open(path)
	if dir == null:
		push_error("No se encontró la carpeta %s" % path)
		return result
	var files := dir.get_files()
	files.sort()
	for f in files:
		# En el juego exportado los .tres pueden aparecer como .tres.remap
		var file_name := f.trim_suffix(".remap")
		if file_name.get_extension() == "tres":
			var res := load(path + file_name)
			if res:
				result.append(res)
	return result


# --- Partida y días -----------------------------------------------------

func new_game() -> void:
	# Fase 21 (jurado A13): los avisos de otra partida no se releen en esta.
	recent_notices.clear()
	money = balance.starting_money
	day = 1
	reputation = balance.starting_reputation
	prices_reviewed = false
	zone_id = "barrio"
	unlocked_zones = ["barrio"]
	cart_state = {"ice": 0.0, "fish": [], "lemons": 0}
	tool_levels.clear()
	for c in ToolData.Category.values():
		tool_levels[c] = 1
	activity = ""
	activity_mode = ""
	properties = {}
	energy = 100.0
	mood = balance.mood_base
	tutorial = {"bought": false, "prices": false, "prepared": false, "sold": false, "day_done": false}
	employees = []
	# Fase 18: con el contador de mejoras en 0 desde el comienzo, al abrir una partida guardada antes de la primera
	# mejora no se corre la migración de las partidas viejas (agregaba "tools_count" y la partida no quedaba igual).
	lifetime = {"tools_count": 0}
	history = []
	missions_done = []
	hints_seen = []
	_hint_texts.clear()
	# La ayuda de teclas vuelve a ser automática en una partida nueva (revisión 2 del Paso 2).
	load("res://ui/hud.gd").help_mode = -1
	sell_prices.clear()
	for s in species:
		sell_prices[s.id] = s.reference_price_per_kg
	# Fase 18 (revisión del jurado): el primer día, el de la guía, no llueve (con lluvia llega un 40 % menos de gente).
	weather = _roll_weather()
	if weather == Weather.RAIN:
		weather = Weather.CLOUDY
	forecast = _roll_weather()
	loan_debt = 0.0
	absent_today.clear()
	_loan_for_fish = false
	market_news = []
	next_market_news = []
	day_finished = false
	today_order = {}
	last_order = {}
	assistant_order = "line_deliveries"
	stats = _empty_stats()
	day_running = false
	act = 1
	_set_plant(null)
	company = {}
	game_active = true
	quick_test = false
	moderator = false
	moderator_infinite_money = false


## Empieza la jornada en la zona actual (lo llama la escena de la zona al cargar).
func start_day() -> void:
	time_minutes = balance.day_start_hour * 60.0
	stats = _empty_stats()
	expensive_today.clear()
	day_flow_bonus = 1.0
	day_price_factor = 1.0
	_apply_wholesale_prices()
	if is_plant():
		# La finca (acto 2): sin eventos de la calle; los operarios cobran en la mañana, como los empleados.
		street_events = []
		plant.start_day(day)
		# Fase 15: la temporada de hoy en la planta (qué línea paga más, camiones más rápidos).
		plant.season = plant_season_effects()
		var wages := plant.daily_wages()
		if wages > 0.0:
			# La finca nunca se atasca (el pescado llega sin pagarlo antes y el primer camión repone la plata): sus
			# sueldos se cobran siempre, como antes (revisión del jurado de la Fase 18).
			_charge(wages, "wages")
	elif is_at_property():
		# En la pescadería también llegan la organizadora de un matrimonio y la influenciadora (Paso 6).
		street_events = _roll_shop_events() if is_shop_open() else []
		if is_shop_open():
			_charge_up_to(get_local(activity).utilities_per_day, "permit")
			_pay_staff()
	else:
		street_events = _roll_street_events()
		_charge_up_to(get_zone().daily_cost, "permit")
	# La reserva del préstamo de anoche solo vale para los sueldos de esta mañana.
	_loan_for_fish = false
	# Fase 18 (P-07): si no alcanzó para los gastos fijos, se pagó lo que había y se avisa en la mañana.
	if float(stats.get("unpaid", 0.0)) > 0.005:
		overnight_notes.append(tr("HUD_UNPAID_TODAY") % format_money(float(stats["unpaid"])))
	day_running = true
	day_started.emit(day)
	money_changed.emit(money)
	reputation_changed.emit(reputation)


func end_day() -> void:
	if not day_running:
		return
	day_running = false
	tutorial["day_done"] = true
	# El pedido de hoy queda como "el último pedido" (si hoy no se compró nada, sigue el de antes).
	if not today_order.is_empty():
		last_order = today_order.duplicate()
	today_order = {}
	next_market_news = _roll_market_news()
	day_closing.emit()
	if is_plant():
		# El último camión se lleva lo del cuarto frío y llegan las remesas de las pescaderías (D-262).
		plant.end_day()
		# Fase 14: la inspección de hoy (si vino) y su sello de calidad.
		stats["plant_inspection"] = plant.inspection_result()
		# Misión "Ojo de pescador": cuántas veces pasó la inspección (y ganó el sello de calidad).
		if stats["plant_inspection"] == "pass":
			lifetime["plant_seals"] = int(lifetime.get("plant_seals", 0)) + 1
		var remittance := total_remittance()
		if remittance > 0.0:
			earn(remittance, "remittance")
		_track_company_day()
	_merge_day_into_lifetime()
	check_goals()
	# Fase 18 (revisión del jurado, ronda 2): la deuda con el vecino se paga en la noche, con la mitad de la ganancia del
	# día (antes, con la mitad de cada venta: con el pescado barato quedaba menos de lo que costaba y la plata se achicaba
	# mientras se debía). Los premios de las misiones de hoy ya cuentan en la ganancia.
	_repay_neighbor(float(get_summary()["profit"]))
	var summary := get_summary()
	record_history(summary)
	_update_records(summary)
	# Los récords pueden desbloquear logros (no dan dinero, así que el resumen no cambia).
	check_goals()
	day_ended.emit(summary)


## Récords del libro de cuentas (para logros y el resumen): el mejor día y la racha de días
## seguidos con ganancia. Los días en casa no suman ni cortan la racha.
func _update_records(summary: Dictionary) -> void:
	var profit := float(summary.get("profit", 0.0))
	var best := float(lifetime.get("best_day_profit", 0.0))
	if not lifetime.has("best_day_profit"):
		# Partida de antes de los récords: el mejor día sale del libro de cuentas.
		for e: Dictionary in history.slice(0, history.size() - 1):
			best = maxf(best, float(e.get("profit", 0.0)))
	summary["record"] = int(lifetime.get("days", 0)) >= 3 and profit > best and profit > 0.0
	lifetime["best_day_profit"] = maxf(best, profit)
	if str(summary.get("activity_mode", "")) != "home":
		var streak := int(lifetime.get("profit_streak", 0)) + 1 if profit > 0.0 else 0
		lifetime["profit_streak"] = streak
		lifetime["profit_streak_best"] = maxi(int(lifetime.get("profit_streak_best", 0)), streak)
	if history.size() >= 2:
		summary["profit_yesterday"] = float(history[history.size() - 2].get("profit", 0.0))


## Anota el día en el libro de cuentas (solo lo necesario para la gráfica y la lista).
func record_history(summary: Dictionary) -> void:
	history.append({
		"day": int(summary.get("day", day)), "weekday": int(summary.get("weekday", 0)),
		"place": activity if activity != "" else zone_id, "mode": activity_mode,
		"income": snappedf(float(summary.get("income", 0.0)), 0.01),
		"expenses": snappedf(float(summary.get("expenses", 0.0)), 0.01),
		"profit": snappedf(float(summary.get("profit", 0.0)), 0.01),
		"served": int(summary.get("served", 0)), "reputation": snappedf(reputation, 0.01),
	})
	if is_plant():
		# Lo que pagaron los camiones (para el premio de las misiones del acto 2, D-277).
		history[history.size() - 1]["sales"] = snappedf(float(summary.get("plant_sales", 0.0)), 0.01)
	while history.size() > HISTORY_MAX:
		history.remove_at(0)


## Nombre del lugar de un día del libro de cuentas (zona, local, pescadería o casa).
func history_place_name(entry: Dictionary) -> String:
	var place := str(entry.get("place", ""))
	if place == PLANT_ID:
		return tr("PLANT_NAME")
	var l := get_local(place)
	if l:
		if str(entry.get("mode", "")) == "shop" and l.renovated_name_key != "":
			return tr(l.renovated_name_key)
		return tr(l.name_key)
	var z := get_zone(place)
	return tr(z.name_key) if z and z.id == place else place


## Pasa al día siguiente: noche, clima, noticias y zona elegida.
## Después la escena de la zona debe llamar a start_day().
func advance_day(next_choice := "") -> void:
	day += 1
	if is_plant():
		# En el acto 2 todos los días son en la finca (el viaje es de ida, D-263).
		_go_to_plant()
	elif next_choice.begins_with(LOCAL_CHOICE_PREFIX):
		var local_id := next_choice.trim_prefix(LOCAL_CHOICE_PREFIX)
		if owns_local(local_id):
			activity = local_id
			activity_mode = "home" if get_local(local_id).kind == "home" else "renovate"
	elif next_choice.begins_with(SHOP_CHOICE_PREFIX):
		var shop_id := next_choice.trim_prefix(SHOP_CHOICE_PREFIX)
		if owns_local(shop_id) and shop_readiness(shop_id).ready:
			var shop_zone := get_local(shop_id).zone_id
			if get_zone(shop_zone).region != get_zone().region:
				_sell_cart_before_travel()
			activity = shop_id
			activity_mode = "shop"
			zone_id = shop_zone
	elif next_choice != "" and unlocked_zones.has(next_choice):
		if get_zone(next_choice).region != get_zone().region:
			_sell_cart_before_travel()
		zone_id = next_choice
		activity = ""
		activity_mode = ""
	_sleep()
	_recover_reputation()
	absent_today.clear()
	weather = forecast
	forecast = _roll_weather()
	market_news = next_market_news
	next_market_news = []
	apply_overnight_to_cart()
	_check_rescue_loan()


## Al viajar a otra región (Colombia ↔ Noruega), el pescado de la carretilla no sirve allá:
## se le vende al mayorista a mitad de precio antes de viajar.
func _sell_cart_before_travel() -> void:
	var total := 0.0
	for data: Dictionary in cart_state.get("fish", []):
		var s := get_species(str(data.get("species", "")))
		if s:
			total += float(data.get("weight", 0.0)) * s.wholesale_price_per_kg * balance.travel_sellback
	cart_state["fish"] = []
	if total > 0.0:
		earn(snappedf(total, 0.01), "travel_sellback")
		overnight_notes.append(tr("HUD_TRAVEL_SOLD_FISH") % format_money(total))


func _empty_stats() -> Dictionary:
	return {
		"revenue": 0.0, "tips": 0.0, "fish_cost": 0.0, "ice_cost": 0.0, "permit": 0.0, "fines": 0.0,
		"served": 0, "lost": 0, "too_expensive": 0, "too_expensive_rep": 0.0, "bad_fish": 0, "kg_sold": 0.0,
		"stolen": 0, "discarded": 0, "haggles": 0, "napas": 0, "materials": 0.0, "reno_rewards": 0.0,
		"reno_start": renovation_progress(activity) if activity_mode == "renovate" else 0.0, "reputation_start": reputation,
		"wages": 0.0, "staff_hiring": 0.0, "assistant_served": 0, "cleaner_cleaned": 0,
		"deliveries": 0, "deliveries_lost": 0, "delivery_revenue": 0.0,
		"shop_inspection": -1, "inspections_passed": 0, "messes_cleaned": 0,
		"fish_sold": 0, "mission_rewards": 0.0, "influencer_review": 0, "wedding": 0, "rival": 0,
		"plant_sales": 0.0, "remittance": 0.0, "plant_hiring": 0.0, "plant_upgrades": 0.0, "property_sold": 0.0,
		"boxes_sold": 0, "plant_byproducts": 0.0, "notebook_rewards": 0.0, "plant_inspection": "", "contracts_done": 0,
	}


func get_summary() -> Dictionary:
	var s := stats.duplicate()
	s["day"] = day
	s["income"] = s["revenue"] + s["tips"]
	s["income"] += s["reno_rewards"] + s["delivery_revenue"] + s["mission_rewards"]
	s["expenses"] = s["fish_cost"] + s["ice_cost"] + s["permit"] + s["fines"] + s["materials"] \
		+ s["wages"] + s["staff_hiring"]
	if is_plant():
		# La finca: lo que pagaron los camiones y las remesas; los operarios contratados hoy son gasto del día
		# (como contratar en la pescadería). Las mejoras son inversión, como las de la ferretería.
		s["income"] += s["plant_sales"] + s["remittance"] + s["plant_byproducts"] + s["notebook_rewards"]
		s["expenses"] += s["plant_hiring"]
		s["plant"] = plant_day_summary()
	s["profit"] = s["income"] - s["expenses"]
	s["money"] = money
	s["reputation"] = reputation
	s["zone"] = zone_id
	s["activity"] = activity
	s["activity_mode"] = activity_mode
	s["location_name"] = get_location_name()
	if activity_mode == "renovate":
		s["renovation"] = renovation_progress(activity)
	s["weather"] = weather
	s["weekday"] = get_weekday()
	return s


## Lo de la finca para el resumen de la noche: por línea abierta, las cajas, lo que pagaron y qué la frenó.
func plant_day_summary() -> Dictionary:
	var result := {"lines": [], "trips": plant.today_trips, "remittance": stats.get("remittance", 0.0),
		"byproducts": plant.today_byproducts, "grades": plant.today_grades.duplicate(), "contract": plant.contract.duplicate(),
		"inspection": stats.get("plant_inspection", ""), "seal_days": plant.seal_days,
		# Fase 15: lo exportado, las cajas con el premio de la flota y la temporada de hoy.
		"exported": plant.today_export.values().reduce(func(a: int, b: Variant) -> int: return a + int(b), 0),
		"exported_sales": snappedf(plant.today_exported_sales, 0.01),
		"fleet_boxes": plant.today_quota.values().reduce(func(a: int, b: Variant) -> int: return a + int(b), 0),
		"season": str(plant.season.get("id", ""))}
	for li in plant.lines.size():
		var line := plant.lines[li]
		if not line.open:
			continue
		var bottleneck := plant.bottleneck(li)
		var entry := {"index": li, "boxes": line.today_boxes, "sold": line.today_sold, "sales": line.today_sales,
			"bottleneck": bottleneck.get("kind", "none")}
		if bottleneck.get("kind", "") == "station":
			entry["station"] = bottleneck["station"]
			entry["station_has_operator"] = bottleneck.get("operator", true)
		result["lines"].append(entry)
	return result


## El pescado que quedó en la carretilla pasa la noche.
func apply_overnight_to_cart() -> void:
	var loss := balance.overnight_loss_iced if float(cart_state.get("ice", 0.0)) >= 30.0 else balance.overnight_loss
	for data: Dictionary in cart_state.get("fish", []):
		var s := get_species(data.get("species", ""))
		var mult := s.decay_multiplier if s else 1.0
		data["freshness"] = maxf(float(data.get("freshness", 0.0)) - loss * mult, 0.0)
	cart_state["ice"] = 0.0
	# Las neveras y vitrinas de las pescaderías conservan como la carretilla con hielo.
	for id in properties:
		var stock: Dictionary = (properties[id] as Dictionary).get("stock", {})
		for data: Dictionary in stock.get("fish", []):
			var s := get_species(data.get("species", ""))
			var mult := s.decay_multiplier if s else 1.0
			data["freshness"] = maxf(float(data.get("freshness", 0.0)) - balance.overnight_loss_iced * mult, 0.0)


## Si el jugador quedó sin dinero ni pescado para vender, un vecino le presta para no quedar atascado. Fase 18 (P-07):
## cuenta solo el pescado que todavía se puede vender (el dañado no sirve) y, si mañana trabaja en su pescadería, el de
## sus neveras y vitrinas; y lo que necesita incluye los gastos fijos de mañana (antes solo miraba si la carretilla
## estaba vacía, así que en la pescadería nunca llegaba).
func _check_rescue_loan() -> void:
	if is_plant() or activity_mode in ["home", "renovate"]:
		# En la finca nunca se queda atascado: la banda se trabaja a mano y el pescado llega sin pagarlo antes.
		return
	# Fase 22 (P-79): también con poco pescado (menos de tres) si la plata no alcanza para tres de los más baratos
	# (antes solo sin ningún pescado: con dos pescados y $5 se seguía hundiendo).
	if sellable_fish_count() >= 3:
		return
	# Lo que cuesta abrir mañana sin contar los sueldos (el permiso de la zona o los servicios de la pescadería): el
	# préstamo lo cubre, para que los $20 queden para el pescado (revisión del jurado: en Noruega el permiso es de $20 y
	# se comía el préstamo entero).
	var base_costs := get_local(activity).utilities_per_day if activity_mode == "shop" and get_local(activity) else get_zone().daily_cost
	if money < cheapest_fish_cost() * (1.0 if sellable_fish_count() == 0 else 3.0) + base_costs:
		var amount := balance.rescue_loan + base_costs
		lend_from_neighbor(amount)
		_loan_for_fish = true
		overnight_notes.append(tr("HUD_RESCUE_LOAN") % format_money(amount))


## Fase 18: el vecino presta plata; se le devuelve sola en la noche, con la mitad de la ganancia del día.
func lend_from_neighbor(amount: float) -> void:
	earn(amount, "loan")
	loan_debt += amount


## Le devuelve al vecino la mitad de la ganancia del día (nunca más de lo que se le debe ni de lo que hay). Con un día
## en pérdida no se le devuelve nada.
func _repay_neighbor(profit: float) -> void:
	if loan_debt <= 0.0 or profit <= 0.0 or (moderator and moderator_infinite_money):
		return
	var repay := minf(minf(loan_debt, snappedf(profit * balance.loan_repay_share, 0.01)), maxf(money, 0.0))
	if repay <= 0.0:
		return
	money -= repay
	loan_debt = maxf(snappedf(loan_debt - repay, 0.01), 0.0)
	stats["loan_repaid"] = float(stats.get("loan_repaid", 0.0)) + repay
	money_changed.emit(money)


## Fase 22 (P-79): la plata de un día de pescado: el último pedido al mayorista o, como mínimo, tres pescados de los
## más baratos.
func fish_day_reserve() -> float:
	return maxf(last_order_cost(not is_shop_open()), cheapest_fish_cost() * 3.0)


## Lo que cuesta el pescado más barato del mayorista (el más pesado, con el precio del día más alto).
func cheapest_fish_cost() -> float:
	var cheapest := INF
	for s in species:
		cheapest = minf(cheapest, s.wholesale_price_per_kg * (1.0 + balance.wholesale_daily_variation) * s.max_weight_kg)
	return cheapest if is_finite(cheapest) else 0.0


## Pescados que todavía se pueden vender donde se trabaja: los de la carretilla en la calle o los de las neveras y
## vitrinas en la pescadería (el que está dañado no cuenta).
func sellable_fish_count() -> int:
	var fish: Array = []
	if activity_mode == "shop" and activity != "":
		fish = (get_property(activity).get("stock", {}) as Dictionary).get("fish", [])
	else:
		fish = cart_state.get("fish", [])
	var count := 0
	for data: Dictionary in fish:
		if float(data.get("freshness", 0.0)) >= balance.regular_min:
			count += 1
	return count


## Los gastos fijos de trabajar mañana en un lugar (como lo elige el resumen): el permiso de la zona, o los servicios
## de la pescadería y los sueldos; en la finca, los sueldos de los operarios; en la casa o la obra, nada.
func fixed_costs_for_choice(choice: String) -> float:
	if is_plant():
		return plant.daily_wages()
	if choice.begins_with(SHOP_CHOICE_PREFIX):
		var shop := get_local(choice.trim_prefix(SHOP_CHOICE_PREFIX))
		return (shop.utilities_per_day if shop else 0.0) + total_wages()
	if choice.begins_with(LOCAL_CHOICE_PREFIX):
		return 0.0
	var z := get_zone(choice) if choice != "" and unlocked_zones.has(choice) else get_zone()
	return z.daily_cost if z else 0.0


# --- Reloj y calendario --------------------------------------------------

## Fase 14 (revisión ronda 1): la velocidad del juego en la finca (×1 a ×3) apura solo el reloj y la planta, no todo
## el motor (antes, con Engine.time_scale, también giraba la cámara y corría el jugador más rápido). La pone la finca.
var time_speed := 1.0


func _process(delta: float) -> void:
	if day_running:
		advance_minutes(delta * time_speed * 60.0 / balance.real_seconds_per_game_hour)


## Fase 25 (P-50): cierra el día ya, como si hubieran dado las 14:00 (o la hora de cierre): sale el resumen y la
## partida se guarda con el día terminado. Así se puede salir a mitad del día sin perder lo hecho.
func close_day_now() -> void:
	if day_running:
		advance_minutes(maxf(balance.day_end_hour * 60.0 - time_minutes, 0.0) + 1.0)


func advance_minutes(minutes: float) -> void:
	var before := int(time_minutes)
	time_minutes += minutes
	energy = maxf(energy - balance.energy_drain_per_hour * minutes / 60.0, 0.0)
	if int(time_minutes) != before:
		clock_minute.emit(int(time_minutes))
	if time_minutes >= balance.day_end_hour * 60.0:
		time_minutes = balance.day_end_hour * 60.0
		end_day()


## Horas de juego que pasan por cada segundo real (0 si el día no está corriendo).
func game_hours_per_second() -> float:
	return time_speed / balance.real_seconds_per_game_hour if day_running else 0.0


func get_hour() -> float:
	return time_minutes / 60.0


## Fracción de la jornada transcurrida (0 a las 6:00, 1 a las 14:00).
func get_day_progress() -> float:
	var start := balance.day_start_hour * 60.0
	return clampf((time_minutes - start) / ((balance.day_end_hour - balance.day_start_hour) * 60.0), 0.0, 1.0)


func format_time() -> String:
	var m := int(time_minutes)
	return "%02d:%02d" % [m / 60, m % 60]


## 0 = lunes ... 6 = domingo. El día 1 es lunes.
func get_weekday(for_day := -1) -> int:
	return ((for_day if for_day > 0 else day) - 1) % 7


func is_weekend(for_day := -1) -> bool:
	return get_weekday(for_day) >= 5


func get_weekday_name(for_day := -1) -> String:
	return tr(WEEKDAY_KEYS[get_weekday(for_day)])


func get_weather_name(w: int = -1) -> String:
	# En la noche polar de la finca no sale el sol: un día soleado es un cielo despejado (Fase 15).
	if w < 0:
		return weather_name_on(weather, day)
	return tr(WEATHER_KEYS[clampi(w, 0, 2)])


## El nombre del clima w el día for_day: en la noche polar de la finca, un día sin nubes es "Despejado" (Fase 15; la
## revisión ronda 1 vio "Soleado" en el plan de mañana).
func weather_name_on(w: int, for_day: int) -> String:
	if w == Weather.SUNNY and is_plant():
		var s := active_season(for_day)
		if s != null and s.id == "plant_noche_polar":
			return tr("WEATHER_POLAR_CLEAR")
	return tr(WEATHER_KEYS[clampi(w, 0, 2)])


## ¿Está corriendo un día en manos del jefe de planta (con el resumen abierto)?
func is_delegating() -> bool:
	return _delegated_sales >= 0.0


## Fase 15: ¿hoy es la noche polar en la finca?
func polar_night_now() -> bool:
	if not is_plant():
		return false
	var s := active_season()
	return s != null and s.id == "plant_noche_polar"


func _roll_weather() -> Weather:
	return Economy.weighted_index(balance.weather_weights) as Weather


## Multiplicador de daño del pescado por el clima de hoy.
func decay_multiplier() -> float:
	return balance.weather_decay[weather] * get_zone().climate_decay


func ice_melt_multiplier() -> float:
	return balance.weather_ice_melt[weather]


# --- Dinero --------------------------------------------------------------

func can_afford(amount: float) -> bool:
	if moderator and moderator_infinite_money:
		return true
	return money + 0.0001 >= amount


## Gasta dinero y lo anota en la categoría de gastos indicada. Devuelve false si no alcanza.
func spend(amount: float, category: String) -> bool:
	if not can_afford(amount):
		return false
	_charge(amount, category)
	return true


## Cobra aunque no alcance (permisos y multas): el dinero puede quedar negativo.
func _charge(amount: float, category: String) -> void:
	if not is_finite(amount):
		push_warning("Cobro imposible ignorado (%s): %s" % [category, amount])
		return
	money -= amount
	_moderator_top_up()
	stats[category] = stats.get(category, 0.0) + amount
	money_changed.emit(money)


## Fase 18 (P-07): los gastos fijos del día (permiso, servicios y sueldos) y las multas nunca dejan la plata bajo cero:
## se cobra lo que haya y lo que falta se perdona (queda en stats["unpaid"] para avisarle al jugador). Antes la plata
## podía quedar negativa: sin plata no se compraba pescado, no se vendía y los sueldos seguían, sin salida.
## Devuelve lo que no se pudo cobrar.
func _charge_up_to(amount: float, category: String) -> float:
	if not is_finite(amount) or amount <= 0.0:
		return 0.0
	var paid := amount if moderator and moderator_infinite_money else clampf(amount, 0.0, maxf(money, 0.0))
	if paid > 0.0:
		_charge(paid, category)
	var unpaid := amount - paid
	if unpaid > 0.005:
		stats["unpaid"] = float(stats.get("unpaid", 0.0)) + unpaid
	return unpaid


## Cobra una multa (como mucho hasta $0) y devuelve lo que se cobró de verdad.
func charge_fine(amount: float) -> float:
	var unpaid := _charge_up_to(amount, "fines")
	Audio.play("fine", -4.0, 0.0)
	return amount - unpaid


## La cifra de una multa para los avisos: completa si se pagó; si no, lo que se pagó y que el resto se perdonó.
func fine_text(amount: float, paid: float) -> String:
	if paid >= amount - 0.005:
		return format_money(amount)
	if paid <= 0.005:
		return tr("FINE_WAIVED") % format_money(amount)
	return tr("FINE_PARTIAL") % [format_money(amount), format_money(paid)]


## Fase 18 (revisión del jurado): los empleados que hoy no se pudieron pagar no vienen (y no cobran). Antes se perdonaba
## su sueldo y trabajaban igual: los sueldos se volvían opcionales. No se guarda en la partida: se decide cada mañana.
var absent_today: Array[String] = []
## Fase 18: lo que se le debe al vecino que prestó plata; se le devuelve solo, con la mitad de cada venta.
var loan_debt := 0.0


## Fase 18 (revisión del jurado, ronda 2): la mañana después de un préstamo de noche, la plata del préstamo es para
## pescado (antes se iba en sueldos). No se guarda en la partida: solo vale entre la noche y la mañana siguiente.
var _loan_for_fish := false


## Fase 19 (P-01, D-332): cuántos clientes dijeron hoy "¡qué caro!" de cada especie. No se guarda: es del día.
var expensive_today: Dictionary = {}


## Un cliente no compró porque le pareció caro. Solo los primeros `rep_too_expensive_max_per_species` de cada especie
## en el día bajan la reputación (el barrio ya sabe que ese pescado está caro; antes, un precio mal puesto quitaba
## hasta 0,9 en un día); con el último de esos, un aviso con el precio que tiene y el de siempre.
func on_too_expensive(species_id: String) -> void:
	stats["too_expensive"] = int(stats.get("too_expensive", 0)) + 1
	var n := int(expensive_today.get(species_id, 0)) + 1
	expensive_today[species_id] = n
	var limit := balance.rep_too_expensive_max_per_species
	if limit <= 0 or n <= limit:
		change_reputation(balance.rep_too_expensive)
		stats["too_expensive_rep"] = float(stats.get("too_expensive_rep", 0.0)) - balance.rep_too_expensive
	# Solo si de verdad está por encima del precio de la zona (un cliente que paga poco no es un precio caro).
	if n == limit and get_species(species_id) and get_sell_price(species_id) > get_reference_price(species_id) + 0.001:
		report(tr("NOTICE_PRICE_TOO_HIGH") % [tr(get_species(species_id).name_key), n,
			format_money(get_sell_price(species_id)), format_money(get_reference_price(species_id))])


## Paga los sueldos uno por uno: primero el ayudante, después el domiciliario y al final el aseador (antes, en el orden
## en que se contrataron). Si las neveras y vitrinas están casi vacías, primero deja lo de tres pescados baratos (y,
## después de un préstamo, el préstamo entero) para que la pescadería pueda vender; el que no se puede pagar no viene.
func _pay_staff() -> void:
	absent_today.clear()
	var reserve := 0.0 if sellable_fish_count() >= 5 else cheapest_fish_cost() * 3.0
	if _loan_for_fish:
		reserve = maxf(reserve, balance.rescue_loan)
	_loan_for_fish = false
	var names: Array[String] = []
	var by_role := employees.duplicate()
	by_role.sort_custom(func(a: String, b: String) -> bool:
		var ea := get_employee(a)
		var eb := get_employee(b)
		return ea != null and eb != null and int(ea.role) < int(eb.role))
	for id in by_role:
		var e := get_employee(id)
		if e == null:
			continue
		if (moderator and moderator_infinite_money) or money - e.wage_per_day >= reserve - 0.0001:
			_charge(e.wage_per_day, "wages")
		else:
			absent_today.append(id)
			names.append(tr(e.name_key))
	if not names.is_empty():
		overnight_notes.append(tr("HUD_STAFF_ABSENT_ONE" if names.size() == 1 else "HUD_STAFF_ABSENT") % ", ".join(names))


## Fase 18 (revisión del jurado, ronda 2): los pescados de esa pescadería que seguirán vendibles mañana, después de lo
## que pierden en la noche en la nevera (lo que cuenta en la mañana al pagar los sueldos).
func shop_sellable_after_night(shop_id: String) -> int:
	var count := 0
	for data: Dictionary in (get_property(shop_id).get("stock", {}) as Dictionary).get("fish", []):
		var s := get_species(str(data.get("species", "")))
		var mult := s.decay_multiplier if s else 1.0
		if float(data.get("freshness", 0.0)) - balance.overnight_loss_iced * mult >= balance.regular_min:
			count += 1
	return count


## ¿Viene hoy alguien con ese rol? (contratado y pagado hoy).
func has_working_role(role: int) -> bool:
	for id in employees:
		var e := get_employee(id)
		if e and e.role == role and not absent_today.has(id):
			return true
	return false


func earn(amount: float, category: String) -> void:
	# Un número imposible (por un error) no entra al dinero: se perdería la plata y no se podría guardar.
	if not is_finite(amount):
		push_warning("Ingreso imposible ignorado (%s): %s" % [category, amount])
		return
	money += amount
	stats[category] = stats.get(category, 0.0) + amount
	money_changed.emit(money)


## Anota una compra del mayorista en el pedido de hoy (Paso 7: "Repetir el último pedido").
func note_order(key: String, count: int) -> void:
	if count > 0:
		today_order[key] = int(today_order.get(key, 0)) + count


## Deja al menos `count` de eso en el pedido de hoy aunque no se haya comprado (los limones que sobraron: el
## pedido de mañana los sigue trayendo).
func keep_in_order(key: String, count: int) -> void:
	if count > int(today_order.get(key, 0)):
		today_order[key] = count


## Lo que cuesta hoy, aquí, el último pedido del mayorista (los pescados de esta zona, el hielo y los
## limones), o 0 si no hay. Para el aviso del modo construir y "Repetir el último pedido" (Paso 7).
func last_order_cost(with_ice := true) -> float:
	var cost := 0.0
	for s in get_zone_species():
		cost += get_wholesale_price(s.id) * s.average_weight() * int(last_order.get(s.id, 0))
	if with_ice:
		cost += balance.ice_bag_price * int(last_order.get("ice", 0))
	cost += balance.lemon_pack_price * int(last_order.get("lemons", 0))
	return cost


## Deshace un gasto (Fase 12, Paso 7: deshacer en el modo construir): devuelve la plata y la quita de los
## gastos de hoy, como si no se hubiera gastado.
func refund(amount: float, category: String) -> void:
	if not is_finite(amount) or amount <= 0.0:
		return
	money += amount
	stats[category] = maxf(float(stats.get(category, 0.0)) - amount, 0.0)
	money_changed.emit(money)


## Deshace un ingreso (deshacer una venta en el modo construir): se devuelve lo recibido y se quita de los
## ingresos de hoy. Si no alcanza la plata, no hace nada y devuelve false.
func take_back(amount: float, category: String) -> bool:
	if not is_finite(amount) or amount < 0.0 or not can_afford(amount):
		return false
	money -= amount
	_moderator_top_up()
	stats[category] = maxf(float(stats.get(category, 0.0)) - amount, 0.0)
	money_changed.emit(money)
	return true


## Modo moderador con dinero infinito: la plata nunca baja de MODERATOR_MONEY (lo gastado sí se anota en el día).
func _moderator_top_up() -> void:
	if moderator and moderator_infinite_money and money < MODERATOR_MONEY:
		money = MODERATOR_MONEY


## El clima de hoy (y el pronóstico) por su número: 0 soleado, 1 nublado, 2 lluvia (lo usa el modo moderador).
func set_weather_index(index: int) -> void:
	weather = clampi(index, 0, WEATHER_KEYS.size() - 1) as Weather
	forecast = weather

## La plata como se escribe en el idioma del juego (Fase 21, P-20: salía "$29993180.00"): en español con punto
## de miles y coma de centavos ($1.240, $345,50), en inglés al revés ($1,240, $345.50), y sin centavos desde los miles.
static func format_money(amount: float) -> String:
	var negative := amount < -0.005
	var value := absf(amount)
	var spanish := TranslationServer.get_locale().begins_with("es")
	var text := ""
	var cents := int(round(value * 100.0))
	if cents >= 100000:
		text = group_thousands(int(round(value)), "." if spanish else ",")
	else:
		text = "%d%s%02d" % [cents / 100, "," if spanish else ".", cents % 100]
	return ("−$" if negative else "$") + text


## 29993180 → "29.993.180" (o con coma).
static func group_thousands(n: int, separator: String) -> String:
	var digits := str(absi(n))
	var out := ""
	while digits.length() > 3:
		out = separator + digits.substr(digits.length() - 3) + out
		digits = digits.substr(0, digits.length() - 3)
	return ("-" if n < 0 else "") + digits + out


# --- Zonas -------------------------------------------------------------

func get_zone(id := "") -> ZoneData:
	var wanted := zone_id if id == "" else id
	for z in zones:
		if z.id == wanted:
			return z
	return zones[0] if not zones.is_empty() else null


func is_zone_unlocked(id: String) -> bool:
	return unlocked_zones.has(id)


## Devuelve "" si se puede desbloquear, o la clave del motivo por el que no.
func zone_unlock_problem(id: String) -> String:
	var z := get_zone(id)
	if is_zone_unlocked(id):
		return "ZONE_ALREADY_UNLOCKED"
	if is_demo() and not DEMO_ZONES.has(id):
		return "DEMO_LOCKED"
	if reputation + 0.0001 < z.unlock_reputation:
		return "ZONE_NEEDS_REPUTATION"
	if not can_afford(z.unlock_cost):
		return "NOT_ENOUGH_MONEY"
	return ""


func unlock_zone(id: String) -> bool:
	if zone_unlock_problem(id) != "":
		return false
	_charge(get_zone(id).unlock_cost, "permits_bought")
	unlocked_zones.append(id)
	zone_unlocked.emit(id)
	check_goals()
	return true


# --- Especies, tipos de cliente y precios ---------------------------------

## Especies que se consiguen y se venden en una zona (por su región). Sin zona: la de hoy.
func get_zone_species(zone: ZoneData = null) -> Array[FishSpecies]:
	var z := zone if zone else get_zone()
	var result: Array[FishSpecies] = []
	for s in species:
		if z == null or s.region == z.region:
			result.append(s)
	return result


func get_species(id: String) -> FishSpecies:
	for s in species:
		if s.id == id:
			return s
	return null


func get_customer_type(id: String) -> CustomerType:
	for t in customer_types:
		if t.id == id:
			return t
	return null


## Lo que la gente de la zona actual considera un precio justo por kilo.
func get_reference_price(id: String) -> float:
	return get_species(id).reference_price_per_kg * get_zone().price_level


func get_wholesale_price(id: String) -> float:
	return wholesale_prices.get(id, get_species(id).wholesale_price_per_kg)


func get_sell_price(id: String) -> float:
	return sell_prices.get(id, get_species(id).reference_price_per_kg)


func set_sell_price(id: String, price: float) -> void:
	sell_prices[id] = clampf(snappedf(price, 0.1), 0.5, get_species(id).reference_price_per_kg * 3.0)


func _apply_wholesale_prices() -> void:
	var v := balance.wholesale_daily_variation
	var season := active_season()
	for s in species:
		var price := s.wholesale_price_per_kg * randf_range(1.0 - v, 1.0 + v)
		if season and season.region == get_zone().region:
			price *= season.wholesale_multiplier * float(season.species_wholesale.get(s.id, 1.0))
		match get_news_for(s.id):
			"deal":
				price *= 1.0 - balance.deal_discount
			"shortage":
				price *= 1.0 + balance.shortage_increase
		wholesale_prices[s.id] = snappedf(price, 0.01)


## "deal", "shortage" o "" para una especie hoy.
func get_news_for(species_id: String, news: Array = market_news) -> String:
	for n: Dictionary in news:
		if n.get("species") == species_id:
			return n["type"]
	return ""


# --- Ubicación de hoy y locales ------------------------------------------

## ¿Hoy se está en una propiedad (local o casa) en vez de vender en la calle?
func is_at_property() -> bool:
	return activity != ""


## ¿Hoy se trabaja sin vender (renovando, amoblando o en la casa)?
func is_renovating() -> bool:
	return activity != "" and activity_mode != "shop"


func is_shop_open() -> bool:
	return activity != "" and activity_mode == "shop"


func get_location_name() -> String:
	if is_plant():
		return tr("PLANT_NAME")
	if is_at_property():
		var l := get_local(activity)
		if l and l.renovated_name_key != "" and get_property(l.id).completed:
			return tr(l.renovated_name_key)
		return tr(l.name_key) if l else activity
	return tr(get_zone().name_key)


## Escena donde transcurre el día de hoy (zona de venta o local en renovación).
func get_location_scene_path() -> String:
	if is_plant():
		return PLANT_SCENE
	if is_at_property() and get_local(activity):
		return get_local(activity).scene_path
	return get_zone().scene_path


func get_local(id: String) -> LocalData:
	for l in locals:
		if l.id == id:
			return l
	return null


## Estado guardado de un local (se crea vacío si no existe).
func get_property(id: String) -> Dictionary:
	if not properties.has(id):
		properties[id] = {"owned": false, "sold": false, "completed": false, "done": {}, "paint": {}, "rewarded": [],
			"furniture": [], "floor": ""}
	return properties[id]


func owns_local(id: String) -> bool:
	return id != "" and properties.has(id) and bool(properties[id].get("owned", false))


## Para las misiones: el local es suyo o lo fue (lo vendió).
func _owned_or_sold(id: String) -> bool:
	return owns_local(id) or (properties.has(id) and bool(properties[id].get("sold", false)))


## Devuelve "" si se puede comprar, o la clave del motivo por el que no.
func local_purchase_problem(id: String) -> String:
	var l := get_local(id)
	if l == null:
		return "LOCAL_NOT_FOUND"
	if is_plant():
		return "LOCAL_FROM_FINCA"  # Revisión ronda 2: desde la finca la compra no servía para nada.
	var p := get_property(id)
	if p.owned:
		return "LOCAL_ALREADY_OWNED"
	if p.sold:
		return "LOCAL_SOLD"
	if is_demo() and not DEMO_LOCALS.has(id):
		return "DEMO_LOCKED"
	if l.requires_zone_permit != "" and not is_zone_unlocked(l.requires_zone_permit):
		return "LOCAL_NEEDS_ZONE"
	if l.requires_completed_local != "" and not bool(get_property(l.requires_completed_local).get("completed", false)):
		return "LOCAL_NEEDS_FIRST_LOCAL"
	if reputation + 0.0001 < l.required_reputation:
		return "LOCAL_NEEDS_REPUTATION"
	if not can_afford(l.price):
		return "NOT_ENOUGH_MONEY"
	return ""


func buy_local(id: String) -> bool:
	if local_purchase_problem(id) != "":
		return false
	_charge(get_local(id).price, "property_bought")
	var p := get_property(id)
	p["owned"] = true
	if get_local(id).condition == "ready":
		p["completed"] = true
	check_goals()
	return true


## Lo que se recibe al vender. Un local abandonado que el jugador renovó vale su valor de
## renovado; uno que se compró listo (o la casa) se vende al 90 % de su precio, para que
## comprar y vender de inmediato no dé ganancia.
func sale_value(id: String) -> float:
	var l := get_local(id)
	return l.renovated_value if l.condition != "ready" else snappedf(l.price * balance.ready_resale_fraction, 0.01)


## Vende un local renovado. Devuelve lo que se recibió (0 si no se pudo).
func sell_local(id: String) -> float:
	var p := get_property(id)
	if not p.owned or not p.completed:
		return 0.0
	var value := sale_value(id)
	earn(value, "property_sold")
	p["owned"] = false
	p["sold"] = true
	if activity == id:
		activity = ""
		activity_mode = ""
	return value


func is_task_object_done(local_id: String, task: String, object_id: String) -> bool:
	var done: Dictionary = get_property(local_id).get("done", {})
	return done.has(task) and (done[task] as Array).has(object_id)


func task_done_count(local_id: String, task: String) -> int:
	var done: Dictionary = get_property(local_id).get("done", {})
	return (done.get(task, []) as Array).size()


## Marca un objeto como terminado. Si completa la tarea, paga la recompensa.
## Devuelve la recompensa pagada (0 si la tarea aún no se completa).
func mark_task_object_done(local_id: String, task: String, object_id: String) -> float:
	var p := get_property(local_id)
	var done: Dictionary = p.get("done", {})
	if not done.has(task):
		done[task] = []
	if not (done[task] as Array).has(object_id):
		(done[task] as Array).append(object_id)
	p["done"] = done
	var l := get_local(local_id)
	var reward := 0.0
	if task_done_count(local_id, task) >= int(l.task_counts.get(task, 0)) and not (p.rewarded as Array).has(task):
		(p.rewarded as Array).append(task)
		reward = float(l.task_rewards.get(task, 0.0))
		if reward > 0.0:
			earn(reward, "reno_rewards")
	if renovation_progress(local_id) >= 1.0:
		p["completed"] = true
	return reward


## Avance total de la renovación, de 0 a 1.
func renovation_progress(local_id: String) -> float:
	var l := get_local(local_id)
	if l == null:
		return 0.0
	if l.total_objects() == 0:
		return 1.0
	var done := 0
	for t in LocalData.TASKS:
		done += mini(task_done_count(local_id, t), int(l.task_counts.get(t, 0)))
	return float(done) / l.total_objects()


## Clientes por hora que se estiman para un local (según su zona).
func estimated_customers_per_hour(local_id: String) -> float:
	var z := get_zone(get_local(local_id).zone_id)
	return z.passersby_per_hour * z.base_interest


func get_furniture(id: String) -> FurnitureData:
	for f in furniture:
		if f.id == id:
			return f
	return null


## Muebles colocados en un local: [{id, x, z, rot}].
func get_placed_furniture(local_id: String) -> Array:
	var p := get_property(local_id)
	if not p.has("furniture"):
		p["furniture"] = []
	return p["furniture"]


## ¿Qué tiene el local para abrir la pescadería? Devuelve cada función, el atractivo y si está listo.
func shop_readiness(local_id: String) -> Dictionary:
	var result := {"cold": 0, "display": 0, "prep": 0, "register": 0, "sink": 0, "decor": 0}
	var l := get_local(local_id)
	for fn in l.built_in if l else {}:
		result[fn] = int(result.get(fn, 0)) + int(l.built_in[fn])
	for entry: Dictionary in get_placed_furniture(local_id):
		var f := get_furniture(str(entry.get("id", "")))
		if f == null:
			continue
		for fn in f.functions:
			result[fn] = int(result.get(fn, 0)) + int(f.functions[fn])
		result["decor"] += f.decor_points
	var floor_id := str(get_property(local_id).get("floor", ""))
	if get_furniture(floor_id):
		result["decor"] += get_furniture(floor_id).decor_points
	result["ready"] = result.cold >= 1 and result.display >= 1 and result.prep >= 1 and result.register >= 1 \
		and result.sink >= 1
	return result



## Fase 24 (aspecto 4b): el mueble más barato que cumple una función para abrir la pescadería, con la reputación
## de hoy (la lista del modo construir lo dice: con poca plata se abre con lo más sencillo).
func cheapest_furniture_for(fn: String) -> FurnitureData:
	var best: FurnitureData = null
	for f in furniture:
		if int(f.functions.get(fn, 0)) > 0 and f.required_reputation <= reputation + 0.0001 \
				and (best == null or f.price < best.price):
			best = f
	return best


## Lo que cuesta como mínimo lo que le falta al local para abrir (0 si ya está listo).
func shop_missing_cost(local_id: String) -> float:
	var r := shop_readiness(local_id)
	var total := 0.0
	for fn: String in FurnitureData.FUNCTION_KEYS:
		if int(r[fn]) < 1:
			var f := cheapest_furniture_for(fn)
			if f:
				total += f.price
	return total

# --- Energía, ánimo y casa ----------------------------------------------

## La noche: la energía se recupera (del todo si hay cama propia) y el ánimo depende de la casa.
func _sleep() -> void:
	if is_plant():
		# En la finca se duerme en la cabaña (tiene cama).
		energy = 100.0
		mood = clampf(balance.mood_base + CABIN_COMFORT * balance.mood_per_comfort, 0.0, 100.0)
		return
	var home := best_home()
	energy = 100.0 if home != "" and home_has_bed(home) else balance.energy_rented_room
	mood = clampf(balance.mood_base + (home_comfort(home) * balance.mood_per_comfort if home != "" else 0.0), 0.0, 100.0)


## Fase 19 (P-01): de noche, una reputación baja se recupera un poco (los vecinos olvidan); en la finca no cuenta.
func _recover_reputation() -> void:
	if is_plant() or reputation >= balance.rep_recovery_target:
		return
	change_reputation((balance.rep_recovery_target - reputation) * balance.rep_recovery_share)


## La casa propia con más comodidad ("" si no tiene).
func best_home() -> String:
	var best := ""
	for l in locals:
		if l.kind == "home" and owns_local(l.id):
			if best == "" or home_comfort(l.id) > home_comfort(best):
				best = l.id
	return best


func home_comfort(home_id: String) -> int:
	var total := 0
	for entry: Dictionary in get_placed_furniture(home_id):
		var f := get_furniture(str(entry.get("id", "")))
		if f:
			total += f.comfort + f.decor_points
	var floor_data := get_furniture(str(get_property(home_id).get("floor", "")))
	if floor_data:
		total += floor_data.decor_points
	return total


func home_has_bed(home_id: String) -> bool:
	for entry: Dictionary in get_placed_furniture(home_id):
		var f := get_furniture(str(entry.get("id", "")))
		if f and f.rest > 0:
			return true
	return false


func is_tired() -> bool:
	return energy < balance.energy_tired


## Multiplicador de velocidad de trabajo (más lento si está cansado).
func work_speed_multiplier() -> float:
	return balance.tired_speed if is_tired() else 1.0


## Multiplicador de propinas según el ánimo.
func mood_tip_multiplier() -> float:
	return lerpf(balance.mood_tip_min, balance.mood_tip_max, clampf(mood / 100.0, 0.0, 1.0))


## Explica algo la primera vez que pasa (HINT_<ID>): un aviso importante, una sola vez por partida.
## Devuelve true si se mostró.
func hint_once(id: String) -> bool:
	if hints_seen.has(id) or (quick_test and not moderator):
		return false
	hints_seen.append(id)
	# En la pescadería no hay carretilla, pizarra ni caneca: algunas explicaciones tienen su versión.
	var key := "HINT_" + id.to_upper()
	if is_shop_open() and tr(key + "_SHOP") != key + "_SHOP":
		key += "_SHOP"
	_hint_texts[tr(key)] = id
	notify_important.emit(tr(key))
	return true


func _remember_notice(text: String) -> void:
	recent_notices.push_front([day, time_minutes, text])
	if recent_notices.size() > RECENT_NOTICES:
		recent_notices.resize(RECENT_NOTICES)


## Una explicación que se quitó de la fila sin salir en pantalla puede volver a salir (revisión 2).
func forget_hint_text(text: String) -> void:
	if _hint_texts.has(text):
		hints_seen.erase(_hint_texts[text])
		_hint_texts.erase(text)


## La explicación ya salió en pantalla.
func hint_shown(text: String) -> void:
	_hint_texts.erase(text)


func mark_tutorial(step: String) -> void:
	if tutorial.has(step):
		tutorial[step] = true


# --- Empleados ------------------------------------------------------------

func get_employee(id: String) -> EmployeeData:
	for e in employee_types:
		if e.id == id:
			return e
	return null


func is_hired(id: String) -> bool:
	return employees.has(id)


## ¿Hay alguien contratado con ese rol? (EmployeeData.Role)
func has_employee_role(role: int) -> bool:
	for id in employees:
		var e := get_employee(id)
		if e and e.role == role:
			return true
	return false


## ¿Tiene una pescadería propia lista (renovada o comprada lista)?
func owns_shop() -> bool:
	for l in locals:
		if l.kind == "shop" and owns_local(l.id) and get_property(l.id).completed:
			return true
	return false


## Devuelve "" si se puede contratar, o la clave del motivo por el que no.
func hire_problem(id: String) -> String:
	var e := get_employee(id)
	if e == null:
		return "EMPLOYEE_UNKNOWN"
	if is_hired(id):
		return "EMPLOYEE_ALREADY_HIRED"
	if not owns_shop():
		return "EMPLOYEE_NEEDS_SHOP"
	if reputation + 0.0001 < e.required_reputation:
		return "EMPLOYEE_NEEDS_REPUTATION"
	if not can_afford(e.hire_cost):
		return "NOT_ENOUGH_MONEY"
	return ""


func hire_employee(id: String) -> bool:
	if hire_problem(id) != "":
		return false
	_charge(get_employee(id).hire_cost, "staff_hiring")
	employees.append(id)
	check_goals()
	return true


## Despedir no devuelve el pago de contratación.
func fire_employee(id: String) -> void:
	employees.erase(id)


## Sueldos de un día de pescadería abierta.
func total_wages() -> float:
	var total := 0.0
	for id in employees:
		var e := get_employee(id)
		if e:
			total += e.wage_per_day
	return total


# --- Versión demo ------------------------------------------------------------

func is_demo() -> bool:
	return demo_override or OS.has_feature("demo") or bool(ProjectSettings.get_setting("fish_business/demo", false))


## En la demo, ¿ya se jugaron todos los días?
func is_demo_over() -> bool:
	return is_demo() and day >= balance.demo_days


# --- Temporadas y fiestas -----------------------------------------------------

## La temporada activa en la región de la zona de ese día (o null). Sin día: hoy.
## Región donde se está hoy: la de la zona, o la del local o la casa si el día es en una propiedad.
func current_region() -> String:
	if is_at_property():
		return region_of_choice(LOCAL_CHOICE_PREFIX + activity)
	return get_zone().region


## Región de una elección del resumen ("barrio", "local:..." o "shop:..."); "" = la de hoy.
func region_of_choice(choice: String) -> String:
	var local_id := choice.trim_prefix(LOCAL_CHOICE_PREFIX).trim_prefix(SHOP_CHOICE_PREFIX)
	if local_id != choice:
		var l := get_local(local_id)
		if l and get_zone(l.zone_id).id == l.zone_id:
			return get_zone(l.zone_id).region
	elif choice != "" and get_zone(choice).id == choice:
		return get_zone(choice).region
	return get_zone().region


## La temporada de ese día (hoy si no se dice) en la región (la de hoy si no se dice).
func active_season(for_day := -1, in_region := "") -> SeasonData:
	# En la finca no hay temporadas de la calle (revisión ronda 1 de la Fase 13: el skrei salía en la barra y en el
	# resumen); desde la Fase 15 tiene las suyas (la región "plant": la gamba, el cangrejo, el sol de medianoche...).
	var d := day if for_day < 0 else for_day
	var region := in_region if in_region != "" else ("plant" if is_plant() else current_region())
	for s in seasons:
		if s.region == region and s.is_active_on(d):
			return s
	return null


## Cuánto más están dispuestos a pagar los clientes por la temporada de hoy.
func season_price_tolerance() -> float:
	var s := active_season()
	return s.price_tolerance_multiplier if s else 1.0


## Fase 12, Paso 6: cuánto más llega un tipo de cliente por la temporada de hoy.
func season_customer_weight(type_id: String) -> float:
	var s := active_season()
	return float(s.customer_weights.get(type_id, 1.0)) if s else 1.0


## Fase 12, Paso 6: cuánto más probable es un evento por la temporada de hoy.
func season_event_chance(event_type: String) -> float:
	var s := active_season()
	return float(s.event_chances.get(event_type, 1.0)) if s else 1.0


## Fase 12, Paso 6: cuántos pescados más pide cada cliente por la temporada de hoy.
func season_quantity_bonus() -> int:
	var s := active_season()
	return s.quantity_bonus if s else 0


## Multiplicador de demanda de una especie por la temporada de hoy.
func season_species_demand(species_id: String) -> float:
	var s := active_season()
	return float(s.species_demand.get(species_id, 1.0)) if s else 1.0


# --- Misiones y logros -------------------------------------------------------

func _merge_day_into_lifetime() -> void:
	for key in LIFETIME_DAY_KEYS:
		lifetime[key] = lifetime.get(key, 0) + stats.get(key, 0)
	lifetime["days"] = int(lifetime.get("days", 0)) + 1
	if is_shop_open():
		lifetime["shop_days"] = int(lifetime.get("shop_days", 0)) + 1
	if get_zone().region == "norway":
		lifetime["kg_norway"] = float(lifetime.get("kg_norway", 0.0)) + float(stats.get("kg_sold", 0.0))
	var season := active_season()
	if season:
		var key := "season_fish_" + season.id
		lifetime[key] = int(lifetime.get(key, 0)) + int(stats.get("fish_sold", 0))


## Valor acumulado de una estadística, contando lo que va del día de hoy.
func lifetime_value(key: String) -> float:
	var value := float(lifetime.get(key, 0.0))
	if day_running:
		if LIFETIME_DAY_KEYS.has(key):
			value += float(stats.get(key, 0.0))
		elif key == "shop_days" and is_shop_open():
			value += 1.0
		elif key == "kg_norway" and get_zone().region == "norway":
			value += float(stats.get("kg_sold", 0.0))
		elif key.begins_with("season_fish_") and active_season() and key == "season_fish_" + active_season().id:
			value += float(stats.get("fish_sold", 0))
	return value


## [valor actual, meta] de una misión o logro.
func goal_progress(g: GoalData) -> Array[float]:
	var current := 0.0
	match g.kind:
		GoalData.Kind.STAT:
			current = lifetime_value(g.stat)
		GoalData.Kind.REPUTATION:
			current = reputation
		GoalData.Kind.ZONE:
			current = 1.0 if is_zone_unlocked(g.target_id) else 0.0
		# Un local vendido también cuenta: ya fue suyo (una partida vieja que vendió el local de la plaza no se
		# queda con la misión trabada para siempre, porque ese local no se vuelve a vender).
		GoalData.Kind.LOCAL_OWNED:
			for l in locals:
				if (g.target_id == "" and l.kind == "shop" or l.id == g.target_id) and _owned_or_sold(l.id):
					current = 1.0
		GoalData.Kind.LOCAL_COMPLETED:
			for l in locals:
				if (g.target_id == "" and l.kind == "shop" or l.id == g.target_id) and _owned_or_sold(l.id) and get_property(l.id).completed:
					current = 1.0
		GoalData.Kind.HIRED:
			current = employees.size()
		GoalData.Kind.MONEY:
			current = money
		GoalData.Kind.TOOLS:
			current = float(lifetime.get("tools_count", 0))
		GoalData.Kind.ACT:
			current = act
	return [current, g.target]


func is_goal_met(g: GoalData) -> bool:
	var p := goal_progress(g)
	return p[0] + 0.0001 >= p[1]


## Texto corto del avance, por ejemplo "12/20" o "3.0/3.5".
func goal_progress_text(g: GoalData) -> String:
	var p := goal_progress(g)
	if g.kind == GoalData.Kind.ACT:
		# "Una nueva vida": lo que cuesta la finca (un "1/2" no dice nada).
		return format_money(plant_balance.finca_price) if p[0] < p[1] else "✓"
	if g.kind == GoalData.Kind.REPUTATION:
		return "%.1f/%.1f" % [minf(p[0], p[1]), p[1]]
	if g.kind == GoalData.Kind.MONEY or (g.kind == GoalData.Kind.STAT and g.stat == "best_day_profit"):
		return "%s/%s" % [format_money(minf(p[0], p[1])), format_money(p[1])]
	return "%d/%d" % [int(minf(p[0], p[1])), int(p[1])]


## La próxima misión sin cumplir de este acto (en orden), o null.
func next_mission() -> GoalData:
	for m in missions:
		if m.act == act and not missions_done.has(m.id):
			return m
	return null


## El premio de una misión. En el acto 2 es medio día de ganancia de la empresa: la mitad del promedio de lo que
## pagaron los camiones en los últimos días en la finca, o el premio de la misión si es más (es su mínimo, D-277).
func mission_reward(m: GoalData) -> float:
	if m.act < 2:
		return m.reward
	var share := recent_plant_sales(plant_balance.mission_reward_days) * plant_balance.mission_reward_share
	return snappedf(maxf(maxf(m.reward, plant_balance.mission_reward_min), share), 1.0)


## Lo que pagaron los camiones en promedio en los últimos `days` días de la finca (0 si no hay). Fase 15: solo los
## días de la empresa de ahora; después de venderla, los días de la empresa vieja no cuentan (el robot lo mostró: la
## primera misión de la segunda partida pagaba millones).
func recent_plant_sales(days: int) -> float:
	var sold_day := int(company.get("sold_day", -1))
	var total := 0.0
	var n := 0
	for i in range(history.size() - 1, -1, -1):
		var e: Dictionary = history[i]
		if int(e.get("day", 0)) <= sold_day:
			break
		if str(e.get("place", "")) == PLANT_ID:
			total += float(e.get("sales", 0.0))
			n += 1
			if n >= days:
				break
	return total / n if n > 0 else 0.0


## Revisa misiones y logros: paga los premios y avisa. Se llama en los momentos clave.
func check_goals() -> void:
	if not game_active:
		return
	var missions_now: Array[GoalData] = []
	for m in missions:
		# Las misiones de un acto solo cuentan en ese acto (las de contar de Colombia no se cumplen en la finca); la
		# que pide llegar al acto siguiente ("Una nueva vida") se cumple justo al pasar.
		if (m.act == act or m.kind == GoalData.Kind.ACT) and not missions_done.has(m.id) and is_goal_met(m):
			var reward := mission_reward(m)
			missions_done.append(m.id)
			if reward > 0.0:
				earn(reward, "mission_rewards")
			missions_now.append(m)
			goal_completed.emit(m, false)
	_report_goals(missions_now, false)
	if quick_test:
		return
	var achievements_now: Array[GoalData] = []
	for a in achievements:
		if not achievements_unlocked.has(a.id) and is_goal_met(a):
			achievements_unlocked.append(a.id)
			_save_achievements()
			achievements_now.append(a)
			goal_completed.emit(a, true)
	_report_goals(achievements_now, true)


## Avisa las misiones (o los logros) cumplidas de una vez. Si son muchas (una partida vieja que cumple de golpe
## las misiones nuevas), avisa las primeras y junta las demás en un aviso: la fila de avisos guarda 6 y se
## perdían (revisión 2 del Paso 5).
func _report_goals(goals: Array[GoalData], are_achievements: bool) -> void:
	var shown := goals.size() if goals.size() <= GOAL_NOTICES_AT_ONCE + 1 else GOAL_NOTICES_AT_ONCE
	for i in shown:
		if are_achievements:
			report(tr("ACHIEVEMENT_UNLOCKED") % tr(goals[i].title_key))
		else:
			report(tr("MISSION_DONE") % [tr(goals[i].title_key), format_money(mission_reward(goals[i]))])
	var rest := goals.size() - shown
	if rest <= 0:
		return
	if are_achievements:
		report(tr("ACHIEVEMENTS_UNLOCKED_MORE") % rest)
		return
	var rewards := 0.0
	for i in range(shown, goals.size()):
		rewards += mission_reward(goals[i])
	report(tr("MISSIONS_DONE_MORE") % [rest, format_money(rewards)])


## Lee los logros: los del archivo y los del temporal (si el juego se cerró justo al guardarlos), juntos
## (los logros solo se suman). Si el archivo está dañado y no hay temporal que sirva, se aparta (no se
## sobrescribe) por si se puede rescatar.
func _load_achievements() -> void:
	achievements_unlocked.clear()
	var read_any := false
	for p: String in [achievements_path, achievements_path + ".tmp"]:
		if not FileAccess.file_exists(p):
			continue
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(p)) != OK or not json.data is Dictionary:
			continue
		read_any = true
		var ids: Variant = (json.data as Dictionary).get("unlocked", [])
		for id in (ids if ids is Array else []):
			if not achievements_unlocked.has(str(id)):
				achievements_unlocked.append(str(id))
	if read_any:
		return
	if FileAccess.file_exists(achievements_path):
		push_warning("Los logros guardados están dañados: se apartan en %s" % SaveGame.DAMAGED_DIR)
		SaveGame.set_aside_damaged(achievements_path)


func _save_achievements() -> void:
	SaveGame.write_safely(achievements_path, JSON.stringify({"version": 1, "unlocked": achievements_unlocked}, "\t"))


func spend_materials(amount: float) -> bool:
	return spend(amount, "materials")


# --- Herramientas y mejoras ---------------------------------------------

func get_tool_level(category: int) -> int:
	return int(tool_levels.get(category, 1))


func get_tool(category: int, level := -1) -> ToolData:
	var wanted := get_tool_level(category) if level < 0 else level
	for t in tools:
		if t.category == category and t.level == wanted:
			return t
	return null


func get_next_tool(category: int) -> ToolData:
	return get_tool(category, get_tool_level(category) + 1)


## La herramienta que realmente se usa hoy: un puesto fijo en la plaza no sirve en el barrio.
func get_active_tool(category: int) -> ToolData:
	var level := get_tool_level(category)
	var t := get_tool(category, level)
	while t and t.requires_zone != "" and t.requires_zone != zone_id and level > 1:
		level -= 1
		t = get_tool(category, level)
	return t


## Devuelve "" si se puede comprar el siguiente nivel, o la clave del motivo por el que no.
func tool_purchase_problem(category: int) -> String:
	var next := get_next_tool(category)
	if next == null:
		return "TOOL_MAX_LEVEL"
	if reputation + 0.0001 < next.required_reputation:
		return "TOOL_NEEDS_REPUTATION"
	if next.requires_zone != "" and not is_zone_unlocked(next.requires_zone):
		return "TOOL_NEEDS_ZONE"
	if not can_afford(next.price):
		return "NOT_ENOUGH_MONEY"
	return ""


func buy_tool(category: int) -> bool:
	if tool_purchase_problem(category) != "":
		return false
	var next := get_next_tool(category)
	_charge(next.price, "tools_bought")
	tool_levels[category] = next.level
	lifetime["tools_count"] = int(lifetime.get("tools_count", 0)) + 1
	tool_bought.emit(next)
	check_goals()
	return true


## Multiplicador total de un efecto ("scale_speed", "ice_melt"...) con las herramientas de hoy.
func tool_effect(field: String) -> float:
	var total := 1.0
	for c in ToolData.Category.values():
		var t := get_active_tool(c)
		if t:
			total *= float(t.get(field))
	return total


func has_tool_flag(field: String) -> bool:
	for c in ToolData.Category.values():
		var t := get_active_tool(c)
		if t and bool(t.get(field)):
			return true
	return false


func cart_capacity() -> int:
	var vehicle := get_active_tool(ToolData.Category.VEHICLE)
	return vehicle.capacity if vehicle and vehicle.capacity > 0 else 12


## Texto de la próxima meta: la mejora más barata que se puede alcanzar o la plaza.
func get_next_goal_text() -> String:
	var best: ToolData = null
	for c in ToolData.Category.values():
		var next := get_next_tool(c)
		if next == null or reputation + 0.0001 < next.required_reputation:
			continue
		if next.requires_zone != "" and not is_zone_unlocked(next.requires_zone):
			continue
		if best == null or next.price < best.price:
			best = next
	for z in zones:
		if not is_zone_unlocked(z.id) and (best == null or z.unlock_cost < best.price):
			if reputation + 0.0001 >= z.unlock_reputation:
				return tr("GOAL_NEXT_ZONE") % [tr(z.name_key), format_money(z.unlock_cost)]
			return tr("GOAL_NEXT_ZONE_REP") % [z.unlock_reputation, tr(z.name_key)]
	if best:
		return tr("GOAL_NEXT_TOOL") % [tr(best.name_key), format_money(best.price)]
	return tr("GOAL_NEXT_NONE")


# --- Acto 2: la empresa en Noruega (Fase 13) --------------------------------

func is_plant() -> bool:
	return act >= 2


func _set_plant(p: Plant) -> void:
	if plant and plant.sold.is_connected(_on_plant_sold):
		plant.sold.disconnect(_on_plant_sold)
		plant.byproducts_sold.disconnect(_on_byproducts_sold)
		plant.contract_done.disconnect(_on_contract_done)
		plant.notebook_entry.disconnect(_on_notebook_entry)
	plant = p
	if plant:
		plant.sold.connect(_on_plant_sold)
		plant.byproducts_sold.connect(_on_byproducts_sold)
		plant.contract_done.connect(_on_contract_done)
		plant.notebook_entry.connect(_on_notebook_entry)


## Mientras el jefe de planta lleva un día (Fase 14): lo que se vende se junta aquí y se paga una parte al final.
var _delegated_sales := -1.0


func _on_byproducts_sold(amount: float) -> void:
	if _delegated_sales >= 0.0:
		_delegated_sales += amount
		return
	earn(amount, "plant_byproducts")


func _on_contract_done(c: Dictionary) -> void:
	stats["contracts_done"] = int(stats.get("contracts_done", 0)) + 1
	lifetime["contracts_done"] = int(lifetime.get("contracts_done", 0)) + 1
	if str(c.get("kind", "")) == "star":
		lifetime["star_contracts"] = int(lifetime.get("star_contracts", 0)) + 1
	report(tr("PLANT_CONTRACT_DONE_STAR" if str(c.get("kind", "")) == "star" else "PLANT_CONTRACT_DONE"))
	check_goals()


## Una casilla nueva de la libreta: un premio chico (una parte de un día de ventas, con un mínimo) y su aviso.
func _on_notebook_entry(key: String) -> void:
	lifetime["notebook"] = plant.notebook.size()
	if key.ends_with(":2"):
		lifetime["trophies"] = int(lifetime.get("trophies", 0)) + 1
	var delegated := _delegated_sales >= 0.0
	var reward := snappedf(maxf(plant_balance.notebook_min, recent_plant_sales(3) * plant_balance.notebook_share), 1.0)
	# Revisión ronda 1: en un día delegado la casilla también paga (el 60 %, como lo vendido) y sale en el resumen.
	if delegated:
		reward = snappedf(reward * plant_balance.delegate_share, 1.0)
	earn(reward, "notebook_rewards")
	if not delegated:
		report(tr("PLANT_NOTEBOOK_NEW") % [notebook_entry_name(key), format_money(reward)])
	check_goals()


## El nombre de una casilla de la libreta: "Caballa · de primera" o "Máquina: Enlatadora".
func notebook_entry_name(key: String) -> String:
	if key.begins_with("machine:"):
		for d in lines_data:
			if d.id == key.trim_prefix("machine:"):
				return tr("NOTEBOOK_MACHINE") % tr(d.machine_key)
		return key
	var parts := key.split(":")
	var species_name := parts[0]
	for d in lines_data:
		if d.species and d.species.id == parts[0]:
			species_name = tr(d.species.name_key)
	var grade := int(parts[1]) if parts.size() > 1 else 0
	return "%s · %s" % [species_name, tr(["GRADE_NORMAL", "GRADE_PRIME", "GRADE_TROPHY"][clampi(grade, 0, 2)])]


func _on_plant_sold(amount: float, boxes: int) -> void:
	if _delegated_sales >= 0.0:
		_delegated_sales += amount
		stats["boxes_sold"] = int(stats.get("boxes_sold", 0)) + boxes
		return
	stats["boxes_sold"] = int(stats.get("boxes_sold", 0)) + boxes
	earn(amount, "plant_sales")
	check_goals()


func _go_to_plant() -> void:
	activity = PLANT_ID
	activity_mode = PLANT_MODE
	zone_id = "noruega"
	if not unlocked_zones.has(zone_id):
		unlocked_zones.append(zone_id)


## ¿Tiene una pescadería abierta (un local arreglado, con lo necesario para abrir)?
func has_open_shop() -> bool:
	for l in locals:
		if l.kind == "shop" and owns_local(l.id) and get_property(l.id).completed and shop_readiness(l.id).ready:
			return true
	return false


## ¿Se ofrece la finca? Con la pescadería abierta y el permiso de Noruega (D-261), aunque no alcance la plata.
func finca_offered() -> bool:
	return not is_plant() and not is_demo() and is_zone_unlocked("noruega") and has_open_shop()


## "" si se puede comprar la finca; si no, la clave del motivo.
func finca_problem() -> String:
	if is_plant():
		return "FINCA_ALREADY"
	if is_demo():
		return "FINCA_NOT_IN_DEMO"
	if not is_zone_unlocked("noruega"):
		return "FINCA_NEEDS_NORWAY"
	if not has_open_shop():
		return "FINCA_NEEDS_SHOP"
	if not can_afford(plant_balance.finca_price):
		return "NOT_ENOUGH_MONEY"
	return ""


## Lo que manda cada noche una pescadería que queda con un encargado: la mitad del promedio de lo que ganó en sus
## últimos días abiertos (D-262). 0 si nunca abrió o perdía plata.
func shop_remittance(local_id: String) -> float:
	var total := 0.0
	var n := 0
	for i in range(history.size() - 1, -1, -1):
		var e: Dictionary = history[i]
		if str(e.get("place", "")) == local_id and str(e.get("mode", "")) == "shop":
			total += float(e.get("profit", 0.0))
			n += 1
			if n >= plant_balance.remittance_days:
				break
	if n == 0:
		return 0.0
	return snappedf(maxf(total / n, 0.0) * plant_balance.remittance_share, 0.01)


## Compra la finca y se muda a Noruega (el viaje es de ida, D-263): desde el día siguiente se juega en la finca.
## Las pescaderías quedan con un encargado y mandan su remesa cada noche.
func buy_finca() -> bool:
	if finca_problem() != "":
		return false
	_charge(plant_balance.finca_price, "property_bought")
	var shops := {}
	for l in locals:
		if l.kind == "shop" and owns_local(l.id) and get_property(l.id).completed:
			shops[l.id] = shop_remittance(l.id)
	# Un local de pescadería comprado y sin terminar se vende al mudarse (al 90 %, como uno listo): desde la finca
	# no se puede terminar ni vender, y quedaba sin uso para siempre (revisión ronda 1).
	var unfinished := unfinished_shops_value()
	if unfinished > 0.0:
		for l in locals:
			if l.kind == "shop" and owns_local(l.id) and not get_property(l.id).completed:
				var p := get_property(l.id)
				p["owned"] = false
				p["sold"] = true
		earn(unfinished, "property_sold")
	company = {"shops": shops, "moved_day": day}
	act = 2
	_set_plant(Plant.create(plant_balance, lines_data))
	_go_to_plant()
	SessionLog.write("Compra la finca en Noruega: empieza el acto 2 (remesas %s)" % [shops])
	plant_changed.emit()
	check_goals()
	return true


## La finca sin pasar por la mudanza (la escena abierta desde el editor, las pruebas y el modo moderador): el acto
## 2 con una planta nueva y sin pescaderías en Colombia.
func enter_plant_directly() -> void:
	act = 2
	if plant == null:
		_set_plant(Plant.create(plant_balance, lines_data))
	if not company.has("shops"):
		company = {"shops": {}, "moved_day": day}
	_go_to_plant()


## Lo que se recibe al mudarse por los locales de pescadería comprados y sin terminar (el 90 % de su precio).
func unfinished_shops_value() -> float:
	var total := 0.0
	for l in locals:
		if l.kind == "shop" and owns_local(l.id) and not get_property(l.id).completed:
			total += snappedf(l.price * balance.ready_resale_fraction, 0.01)
	return total


## Remesa de todas las pescaderías que siguen siendo suyas.
func total_remittance() -> float:
	var total := 0.0
	var shops: Dictionary = company.get("shops", {})
	for id in shops:
		total += float(shops[id])
	return total


## Vende una pescadería que quedó en Colombia (desde la oficina de la finca): paga lo de siempre y su remesa
## termina. Devuelve lo que se recibió.
func sell_remote_shop(local_id: String) -> float:
	var shops: Dictionary = company.get("shops", {})
	if not is_plant() or not shops.has(local_id):
		return 0.0
	var value := sell_local(local_id)
	if value > 0.0:
		shops.erase(local_id)
		plant_changed.emit()
	return value


func buy_plant_upgrade(li: int, kind: String) -> bool:
	if not is_plant() or li < 0 or li >= plant.lines.size() or not plant.lines[li].open or plant.is_maxed(li, kind):
		return false
	if not spend(plant.upgrade_cost(li, kind), "plant_upgrades"):
		return false
	plant.apply_upgrade(li, kind)
	_plant_bought()
	return true


func buy_trucks() -> bool:
	if not is_plant() or plant.trucks_maxed():
		return false
	if not spend(plant.trucks_cost(), "plant_upgrades"):
		return false
	plant.truck_level += 1
	_plant_bought()
	return true


func hire_operator(li: int, si: int) -> bool:
	if not is_plant() or plant.hire_problem(li, si) != "":
		return false
	if not spend(plant.hire_cost(li), "plant_hiring"):
		return false
	plant.hire(li, si)
	lifetime["plant_operators"] = maxi(int(lifetime.get("plant_operators", 0)), plant.operators_total())
	# Los operarios de la línea más completa (para "Equipo completo" y "Dueño de la banda").
	lifetime["plant_line_crew"] = maxi(int(lifetime.get("plant_line_crew", 0)), plant.operators_in(li))
	_plant_bought()
	return true


## Fase 14: compra la etapa siguiente de la empresa (la nave, la planta con muelle o el complejo).
func buy_plant_stage() -> bool:
	if not is_plant():
		return false
	var next := plant.next_stage()
	if next != plant.stage + 1:
		return false
	if not spend(plant.stage_price(next), "plant_upgrades"):
		return false
	plant.buy_stage()
	lifetime["plant_stage"] = plant.stage
	_plant_bought()
	return true


## Fase 14: el surtidor (o una mejora del montacargas), el jefe de planta, la marca o una investigación del
## laboratorio ("forklift", "manager", "brand", "cold", "packing" o "automation").
func buy_company(what: String) -> bool:
	if not is_plant() or plant.company_problem(what) != "":
		return false
	var category := "plant_hiring" if what in ["manager"] or (what == "forklift" and not plant.forklift) else "plant_upgrades"
	if not spend(plant.company_cost(what), category):
		return false
	plant.apply_company(what)
	if what == "manager":
		lifetime["plant_manager"] = 1
	elif what == "forklift":
		lifetime["plant_forklift"] = 1
	elif what == "boat":
		lifetime["plant_boats"] = maxi(int(lifetime.get("plant_boats", 0)), plant.boats)
	elif what == "cage":
		lifetime["plant_cages"] = maxi(int(lifetime.get("plant_cages", 0)), plant.cages)
	elif what.begins_with("route:"):
		lifetime["plant_routes"] = maxi(int(lifetime.get("plant_routes", 0)), plant.routes.size())
	_plant_bought()
	return true


## Fase 14: el jefe de planta lleva el día de mañana ("Que el equipo abra mañana"): la planta trabaja sola el día
## entero, sin eventos, y paga una parte (el 60 %) de lo que vendió. Se llama desde el resumen de la noche: pasa un
## día completo y devuelve {"sales", "paid", "boxes"} (o {} si no se puede).
func delegate_day() -> Dictionary:
	if not is_plant() or not plant.manager or day_running:
		return {}
	# Desde antes de empezar el día: así el día delegado no suena como uno jugado (revisión ronda 2 de la Fase 15).
	_delegated_sales = 0.0
	advance_day(PLANT_CHOICE)
	start_day()
	# Un día delegado no tiene eventos: ni pedido ni inspección.
	plant.contract = {}
	plant.inspection_today = false
	var boxes_before := int(stats.get("boxes_sold", 0))
	var t := 0.0
	var length := (balance.day_end_hour - balance.day_start_hour) * balance.real_seconds_per_game_hour
	while t < length:
		plant.tick(0.5)
		t += 0.5
	plant.end_day()
	var sales := _delegated_sales
	_delegated_sales = -1.0
	var paid := snappedf(sales * plant_balance.delegate_share, 0.01)
	earn(paid, "plant_sales")
	var remittance := total_remittance()
	if remittance > 0.0:
		earn(remittance, "remittance")
	time_minutes = balance.day_end_hour * 60.0
	day_running = false
	stats["delegated"] = true
	_track_company_day()
	_merge_day_into_lifetime()
	var summary := get_summary()
	record_history(summary)
	_update_records(summary)
	check_goals()
	return {"sales": sales, "paid": paid, "boxes": int(stats.get("boxes_sold", 0)) - boxes_before}


## Fase 15: la temporada de la planta de ese día ({} si no hay): {"id", "lines": {id de la línea: ×}, "trucks": ×}.
func plant_season_effects(for_day := -1) -> Dictionary:
	var s := active_season(for_day, "plant")
	if s == null:
		return {}
	return {"id": s.id, "lines": s.line_price.duplicate(), "trucks": s.truck_speed}


## Fase 15: la ganancia del día de la empresa (lo que pagaron los camiones y el tanque menos los sueldos) suma para
## los socios; y con la exportadora, un día de `final_day_profit` es el final: "La mayor empresa de pescado de
## Noruega" (la escena de cierre sale una sola vez, en el resumen de esa noche; después se sigue jugando).
func _track_company_day() -> void:
	var day_profit := float(stats.get("plant_sales", 0.0)) + float(stats.get("plant_byproducts", 0.0)) - float(stats.get("wages", 0.0))
	stats["company_profit"] = snappedf(day_profit, 0.01)
	lifetime["best_company_day"] = maxf(float(lifetime.get("best_company_day", 0.0)), snappedf(day_profit, 0.01))
	# Lo que muestra la meta final: el mejor día de esta empresa con la exportadora (revisión ronda 1: contaba días sin
	# ella y de la empresa vendida, y podía pasar de la meta sin que llegara el final).
	if plant.stage >= plant_balance.stage_prices.size():
		company["best_final_day"] = maxf(float(company.get("best_final_day", 0.0)), snappedf(day_profit, 0.01))
	if day_profit > 0.0:
		lifetime["company_earned"] = snappedf(float(lifetime.get("company_earned", 0.0)) + day_profit, 0.01)
	# Fase 19 (P-12): el final pide también las tres rutas de exportación (antes llegaba 37 s después de comprar la
	# exportadora y sus rutas se estrenaban cuando el juego ya había terminado).
	if not bool(company.get("final", false)) and plant.stage >= plant_balance.stage_prices.size() \
			and plant.routes.size() >= Plant.ROUTES.size() and day_profit >= plant_balance.final_day_profit:
		company["final"] = true
		company["final_pending"] = true
		lifetime["final_reached"] = 1


## Fase 15: los socios que tendría al vender la empresa hoy (D-274): la raíz de la ganancia total de la empresa ÷ el
## divisor (nunca menos de los que ya tiene), más los de regalo la primera vez.
func partners_if_sold() -> int:
	if not is_plant():
		return 0
	var total := maxf(float(lifetime.get("company_earned", 0.0)), 0.0)
	var by_profit := int(floor(sqrt(total / maxf(plant_balance.partner_divisor, 1.0))))
	var gift := plant_balance.partner_first_gift if int(lifetime.get("company_sold", 0)) == 0 else 0
	return maxi(plant.partners, by_profit) + gift


## "" si se puede vender la empresa (desde el complejo, de noche); si no, la clave del motivo.
func sell_company_problem() -> String:
	if not is_plant():
		return "PLANT_LINE_CLOSED"
	if plant.stage < 4:
		return "PLANT_NEEDS_STAGE_4"
	if day_running:
		return "SELL_COMPANY_AT_NIGHT"
	return ""


## Fase 15: vende la empresa. Se vuelve a empezar en la finca (el galpón con la línea 1, sin mejoras ni operarios) con
## los socios nuevos; se conservan los logros, los récords, el libro de cuentas, la libreta, las misiones y las
## pescaderías de Colombia; la plata vuelve a `restart_money`. Devuelve los socios (o -1 si no se pudo).
func sell_company() -> int:
	if sell_company_problem() != "":
		return -1
	var new_partners := partners_if_sold()
	var notebook: Dictionary = plant.notebook.duplicate()
	var fresh := Plant.create(plant_balance, lines_data)
	fresh.partners = new_partners
	for key: String in notebook:
		fresh.notebook[key] = true
	_set_plant(fresh)
	money = plant_balance.restart_money
	money_changed.emit(money)
	lifetime["company_sold"] = int(lifetime.get("company_sold", 0)) + 1
	lifetime["partners"] = new_partners
	company["sold_times"] = int(company.get("sold_times", 0)) + 1
	company["sold_day"] = day
	company["best_final_day"] = 0.0
	plant_changed.emit()
	check_goals()
	return new_partners


## Abre la puerta de la línea siguiente (las puertas van en orden).
func open_plant_line(li: int) -> bool:
	if not is_plant() or li != plant.next_door():
		return false
	if not spend(plant.lines[li].data.door_cost(), "plant_upgrades"):
		return false
	plant.open_line(li)
	lifetime["plant_lines"] = plant.open_lines()
	_plant_bought()
	return true


func _plant_bought() -> void:
	lifetime["plant_upgrades_count"] = int(lifetime.get("plant_upgrades_count", 0)) + 1
	plant_changed.emit()
	check_goals()


func company_save_dict() -> Dictionary:
	if not is_plant():
		return {}
	return {"shops": (company.get("shops", {}) as Dictionary).duplicate(), "moved_day": company.get("moved_day", day),
		"plant": plant.to_dict(), "final": bool(company.get("final", false)), "final_pending": bool(company.get("final_pending", false)),
		"sold_times": int(company.get("sold_times", 0)), "sold_day": int(company.get("sold_day", -1)),
		"best_final_day": float(company.get("best_final_day", 0.0)), "speed": clampi(int(company.get("speed", 1)), 1, 3)}


func _read_company(data: Dictionary) -> void:
	act = 2
	var shops := {}
	var saved_shops: Variant = data.get("shops", {})
	if saved_shops is Dictionary:
		for id: Variant in saved_shops:
			var l := get_local(str(id))
			if l and l.kind == "shop" and owns_local(l.id):
				shops[l.id] = clampf(_num((saved_shops as Dictionary)[id], 0.0), 0.0, 1.0e6)
	company = {"shops": shops, "moved_day": clampi(int(_num(data.get("moved_day"), day)), 1, day),
		"speed": clampi(int(_num(data.get("speed"), 1.0)), 1, 3),
		# Fase 15: el final (si ya se llegó y si falta mostrar su escena) y cuántas veces se vendió la empresa.
		"final": data.get("final") == true, "final_pending": data.get("final_pending") == true,
		"sold_times": clampi(int(_num(data.get("sold_times"), 0.0)), 0, 100000),
		"sold_day": clampi(int(_num(data.get("sold_day"), -1.0)), -1, day),
		"best_final_day": clampf(_num(data.get("best_final_day"), 0.0), -1.0e12, 1.0e12)}
	var saved_plant: Variant = data.get("plant", {})
	_set_plant(Plant.from_dict(saved_plant if saved_plant is Dictionary else {}, plant_balance, lines_data))
	_go_to_plant()


# --- Guardar y cargar ---------------------------------------------------

## Todo lo necesario para continuar la partida al día siguiente (se guarda en JSON).
func to_save_dict() -> Dictionary:
	var levels := {}
	for c in tool_levels:
		levels[str(c)] = tool_levels[c]
	return {
		"version": SAVE_VERSION, "act": act, "company": company_save_dict(), "money": money, "day": day, "reputation": reputation,
		"loan_debt": loan_debt,
		"zone_id": zone_id, "unlocked_zones": unlocked_zones.duplicate(),
		"weather": int(weather), "forecast": int(forecast),
		"market_news": market_news.duplicate(true), "sell_prices": sell_prices.duplicate(),
		"prices_reviewed": prices_reviewed, "cart_state": cart_state.duplicate(true), "tool_levels": levels,
		"activity": activity, "activity_mode": activity_mode, "properties": properties.duplicate(true),
		"energy": energy, "mood": mood, "tutorial": tutorial.duplicate(),
		"employees": employees.duplicate(), "lifetime": lifetime.duplicate(), "missions_done": missions_done.duplicate(),
		"history": history.duplicate(true),
		"hints": hints_seen.duplicate(),
		# Fase 12, Paso 7: partida guardada al terminar el día (y las noticias de mañana, que ya salieron).
		"day_finished": day_finished, "next_market_news": next_market_news.duplicate(true),
		"last_order": last_order.duplicate(), "assistant_order": assistant_order,
		# El lugar que abre al seguir una partida guardada al terminar el día (para la lista de partidas).
		"next_place": next_place_entry() if day_finished else {},
		# Hora exacta de guardado: "Continuar" abre la ranura que se guardó por última vez.
		"saved_at": Time.get_unix_time_from_system(),
	}


## Un número de la partida: si no es un número (vacío, texto) o es NaN o infinito, el de respaldo.
static func _num(value: Variant, fallback: float) -> float:
	return float(value) if (value is int or value is float) and is_finite(float(value)) else fallback


## Carga una partida guardada. Devuelve false si los datos no sirven.
func from_save_dict(data: Dictionary) -> bool:
	if not data.has("day") or not data.has("money"):
		return false
	new_game()
	# Números raros (NaN o infinito, por ejemplo de un archivo dañado) vuelven a su valor de partida nueva.
	money = _num(data.get("money"), balance.starting_money)
	# Fase 18: lo que se le debe al vecino (las partidas de antes no lo traen: nada).
	loan_debt = maxf(_num(data.get("loan_debt"), 0.0), 0.0)
	absent_today.clear()
	day = maxi(int(_num(data.get("day"), 1.0)), 1)
	reputation = clampf(_num(data.get("reputation"), balance.starting_reputation), 0.0, 5.0)
	unlocked_zones.assign(data.get("unlocked_zones", ["barrio"]))
	if not unlocked_zones.has("barrio"):
		unlocked_zones.append("barrio")
	var saved_zone := str(data.get("zone_id", "barrio"))
	zone_id = saved_zone if unlocked_zones.has(saved_zone) and get_zone(saved_zone).id == saved_zone else "barrio"
	weather = clampi(int(_num(data.get("weather"), 0.0)), 0, 2) as Weather
	forecast = clampi(int(_num(data.get("forecast"), 0.0)), 0, 2) as Weather
	market_news = data.get("market_news", [])
	var saved_next_news: Variant = data.get("next_market_news", [])
	next_market_news = (saved_next_news as Array).duplicate(true) if saved_next_news is Array else []
	day_finished = bool(data.get("day_finished", false))
	var saved_order: Variant = data.get("last_order", {})
	if saved_order is Dictionary:
		for key: Variant in saved_order:
			var count := int(_num((saved_order as Dictionary)[key], 0.0))
			if count > 0 and (get_species(str(key)) or str(key) in ["ice", "lemons"]):
				last_order[str(key)] = mini(count, 99)
	var saved_assistant := str(data.get("assistant_order", "line_deliveries"))
	assistant_order = saved_assistant if ASSISTANT_ORDERS.has(saved_assistant) else "line_deliveries"
	for id in data.get("sell_prices", {}):
		if get_species(id):
			set_sell_price(id, _num(data["sell_prices"][id], get_species(id).reference_price_per_kg))
	prices_reviewed = bool(data.get("prices_reviewed", false))
	var cart: Dictionary = data.get("cart_state", {})
	cart_state = {"ice": _num(cart.get("ice"), 0.0), "fish": cart.get("fish", []), "lemons": int(_num(cart.get("lemons"), 0.0))}
	properties = data.get("properties", {})
	var saved_activity := str(data.get("activity", ""))
	activity = saved_activity if owns_local(saved_activity) else ""
	activity_mode = str(data.get("activity_mode", "renovate" if activity != "" else "")) if activity != "" else ""
	energy = clampf(_num(data.get("energy"), 100.0), 0.0, 100.0)
	mood = clampf(_num(data.get("mood"), balance.mood_base), 0.0, 100.0)
	lifetime = (data.get("lifetime", {}) as Dictionary).duplicate()
	# Libro de cuentas (las partidas viejas no lo tienen: empieza vacío).
	history.clear()
	var saved_history: Variant = data.get("history", [])
	if saved_history is Array:
		for e: Variant in (saved_history as Array).slice(-HISTORY_MAX):
			if e is Dictionary and (e as Dictionary).has("day") and (e as Dictionary).has("profit"):
				history.append((e as Dictionary).duplicate())
	if not lifetime.has("tools_count"):
		# Partida de antes de las misiones: las mejoras ya compradas también cuentan.
		var bought := 0
		for key in data.get("tool_levels", {}):
			bought += maxi(int(_num(data["tool_levels"][key], 1.0)) - 1, 0)
		lifetime["tools_count"] = bought
	for id in data.get("missions_done", []):
		if not missions_done.has(str(id)):
			missions_done.append(str(id))
	# Explicaciones ya vistas. Las partidas de antes de la Fase 12 no las tienen: si ya van por el día 3
	# o más, se dan por vistas (no se le explica lo básico a quien ya lo sabe).
	if data.get("hints") is Array:
		for id in data["hints"]:
			if not hints_seen.has(str(id)):
				hints_seen.append(str(id))
	elif day >= 3:
		hints_seen.assign(HINT_IDS)
	for id in data.get("employees", []):
		if get_employee(str(id)) and not employees.has(str(id)):
			employees.append(str(id))
	var saved_tutorial: Dictionary = data.get("tutorial", {})
	for step in tutorial:
		tutorial[step] = bool(saved_tutorial.get(step, true))
	for key in data.get("tool_levels", {}):
		var c := int(key)
		var level := int(_num(data["tool_levels"][key], 1.0))
		if get_tool(c, level):
			tool_levels[c] = level
	# Versión 2 (Fase 13): el acto y la empresa. Las partidas de antes no lo tienen: son del acto 1.
	if int(_num(data.get("act"), 1.0)) >= 2:
		var saved_company: Variant = data.get("company", {})
		_read_company(saved_company if saved_company is Dictionary else {})
	return true


## Fase 12, Paso 7: una partida guardada al terminar el día (antes del resumen) sigue en el día siguiente,
## en el lugar que proponía el resumen, como si se hubiera pasado de día sin elegir otro. Devuelve true si
## pasó de día.
func resume_finished_day() -> bool:
	if not day_finished:
		return false
	day_finished = false
	advance_day(default_next_choice())
	return true


## El lugar de mañana si no se elige otro, como lo anota el libro de cuentas ({place, mode}): lo que muestra la
## lista de partidas de una partida guardada al terminar el día (revisión del Paso 7).
func next_place_entry() -> Dictionary:
	var choice := default_next_choice()
	if choice == PLANT_CHOICE:
		return {"place": PLANT_ID, "mode": PLANT_MODE}
	if choice.begins_with(LOCAL_CHOICE_PREFIX):
		var local_id := choice.trim_prefix(LOCAL_CHOICE_PREFIX)
		var l := get_local(local_id)
		return {"place": local_id, "mode": "home" if l and l.kind == "home" else "renovate"}
	if choice.begins_with(SHOP_CHOICE_PREFIX):
		return {"place": choice.trim_prefix(SHOP_CHOICE_PREFIX), "mode": "shop"}
	return {"place": choice, "mode": ""}


## Dónde se trabaja mañana si no se elige otro lugar (lo que propone el resumen de la noche): la obra si el
## local no está terminado, la pescadería si puede abrir y, si no, la calle de la zona (también después de un
## día en la casa).
func default_next_choice() -> String:
	if is_plant():
		return PLANT_CHOICE
	if activity_mode == "renovate" and not get_property(activity).completed:
		return LOCAL_CHOICE_PREFIX + activity
	if is_shop_open() and shop_readiness(activity).ready:
		return SHOP_CHOICE_PREFIX + activity
	return zone_id


# --- Eventos ----------------------------------------------------------

func _roll_market_news() -> Array:
	var news := []
	var pool := get_zone_species().duplicate()
	pool.shuffle()
	if randf() < balance.deal_chance and not pool.is_empty():
		news.append({"type": "deal", "species": pool.pop_back().id})
	if randf() < balance.shortage_chance and not pool.is_empty():
		news.append({"type": "shortage", "species": pool.pop_back().id})
	# Fase 22 (aspecto 9, D-393): "se corrió la voz": cada día llegan más clientes de un tipo, nunca el mismo dos días
	# seguidos (antes, en la pescadería, un día podía ser igual al anterior: los mismos tipos de cliente y ningún
	# evento). Va con las noticias del mayorista: se guarda con ellas y se lee en la mañana y en el resumen.
	var crowd := _roll_crowd_type()
	if crowd != "":
		news.append({"type": "crowd", "ctype": crowd})
	return news


## Los tipos de cliente que pueden ser "el del día": los que ya llegan (D-333), sin la vecina de siempre ni los de un
## evento (la organizadora del matrimonio y la influenciadora), y distinto del de hoy.
func _roll_crowd_type() -> String:
	var today := crowd_type()
	var pool: Array[String] = []
	for t in customer_types:
		if t.id in ["habitual", "boda", "influencer"] or t.first_day > day + 1 or t.id == today:
			continue
		pool.append(t.id)
	return pool[randi() % pool.size()] if not pool.is_empty() else ""


## El tipo de cliente que hoy llega más ("" si ninguno).
func crowd_type() -> String:
	for n: Dictionary in market_news:
		if n.get("type", "") == "crowd":
			return str(n.get("ctype", ""))
	return ""


func _roll_street_events() -> Array:
	var result := []
	# Fase 18 (P-28): el primer día no llega ningún evento (ni el ladrón ni el inspector): es el día de la guía y el
	# aviso del evento tapaba el paso que el jugador estaba siguiendo ("Primer día · paso 2 de 5: ¡Un ladrón…!").
	if day <= 1 or not bool(tutorial.get("sold", true)):
		return result
	var start := balance.day_start_hour * 60
	var end := balance.day_end_hour * 60
	if randf() < balance.inspection_chance * season_event_chance("inspection"):
		result.append({"type": "inspection", "minute": randi_range(start + 60, end - 60), "fired": false})
	if reputation + 0.0001 >= balance.influencer_min_reputation and randf() < balance.influencer_chance * season_event_chance("influencer"):
		result.append({"type": "influencer", "minute": randi_range(start + 60, end - 150), "fired": false})
	if randf() < balance.thief_chance * season_event_chance("thief"):
		result.append({"type": "thief", "minute": randi_range(start + 45, end - 45), "fired": false})
	if _wedding_today():
		result.append({"type": "wedding", "minute": randi_range(start + 30, start + 180), "fired": false})
	if day >= balance.rival_min_day and randf() < balance.rival_chance * season_event_chance("rival"):
		result.append({"type": "rival", "minute": randi_range(start + 60, start + 240), "fired": false})
	var season := active_season()
	if randf() < get_zone().tourist_bus_chance * (season.tourist_bus_multiplier if season else 1.0):
		result.append({"type": "tourist_bus", "minute": randi_range(start + 90, end - 120), "fired": false})
	return result


## Matrimonio: temprano, para que alcance el tiempo de comprar y preparar; más los viernes y sábados (y según
## la temporada).
func _wedding_today() -> bool:
	var chance := balance.wedding_chance * (2.0 if get_weekday() in [4, 5] else 1.0) * season_event_chance("wedding")
	return day >= balance.wedding_min_day and reputation + 0.0001 >= balance.wedding_min_reputation and randf() < chance


## Fase 12, Paso 6: los eventos de la pescadería son los que llegan como clientes (la organizadora de un
## matrimonio y la influenciadora); la inspección del local va aparte.
func _roll_shop_events() -> Array:
	var result := []
	var start := balance.day_start_hour * 60
	var end := balance.day_end_hour * 60
	if reputation + 0.0001 >= balance.influencer_min_reputation and randf() < balance.influencer_chance * season_event_chance("influencer"):
		result.append({"type": "influencer", "minute": randi_range(start + 60, end - 150), "fired": false})
	if _wedding_today():
		result.append({"type": "wedding", "minute": randi_range(start + 30, start + 180), "fired": false})
	return result


## Textos de las noticias (para el resumen y el mayorista).
func get_news_texts(news: Array = market_news) -> PackedStringArray:
	var texts: PackedStringArray = []
	for n: Dictionary in news:
		if n.get("type", "") == "crowd":
			var ct := get_customer_type(str(n.get("ctype", "")))
			if ct:
				texts.append(tr("NEWS_CROWD") % tr(ct.name_key))
			continue
		var s := get_species(n.get("species", ""))
		if s == null:
			continue
		if n["type"] == "deal":
			texts.append(tr("NEWS_DEAL") % [tr(s.name_key), int(balance.deal_discount * 100)])
		elif n["type"] == "shortage":
			texts.append(tr("NEWS_SHORTAGE") % [tr(s.name_key), int(balance.shortage_increase * 100)])
	return texts


# --- Reputación y afluencia ------------------------------------------

func change_reputation(amount: float) -> void:
	if not is_finite(amount):
		push_warning("Cambio de reputación imposible ignorado: %s" % amount)
		return
	reputation = clampf(reputation + amount, 0.0, 5.0)
	reputation_changed.emit(reputation)


## 1 estrella = 0.5×, 5 estrellas = 2.0× (diseño: GDD sección 7.2).
func reputation_flow_multiplier() -> float:
	return lerpf(0.5, 2.0, clampf((reputation - 1.0) / 4.0, 0.0, 1.0))


func hour_flow_multiplier() -> float:
	var index := int(get_hour()) - balance.day_start_hour
	if index < 0 or index >= balance.hour_flow.size():
		return 0.0
	return balance.hour_flow[index]


## Multiplicador por día de la semana, fin de semana de la zona y clima.
func calendar_flow_multiplier() -> float:
	var mult: float = balance.weekday_flow[get_weekday()] * balance.weather_flow[weather]
	if is_weekend():
		mult *= get_zone().weekend_multiplier
	var season := active_season()
	if season:
		mult *= season.demand_multiplier
	return mult * day_flow_bonus


## Personas por segundo real que pasan por la calle ahora mismo.
func passersby_per_second() -> float:
	return get_zone().passersby_per_hour * hour_flow_multiplier() * reputation_flow_multiplier() \
		* calendar_flow_multiplier() / balance.real_seconds_per_game_hour


func report(text: String) -> void:
	notify.emit(text)
