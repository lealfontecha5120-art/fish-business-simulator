extends Node
## Estado de la partida: dinero, día, reloj, zona, clima, eventos, reputación,
## precios, estadísticas y lo que queda en la carretilla entre días.
## Es un autoload: se usa desde cualquier script como `GameState`.

signal money_changed(money: float)
signal clock_minute(minutes: int)
signal day_started(day: int)
signal day_ended(summary: Dictionary)
signal reputation_changed(reputation: float)
signal zone_unlocked(zone_id: String)
## Mensaje corto para mostrar en pantalla (lo muestra el HUD).
signal notify(text: String)

enum Weather { SUNNY, CLOUDY, RAIN }

const WEATHER_KEYS: Array[String] = ["WEATHER_SUNNY", "WEATHER_CLOUDY", "WEATHER_RAIN"]
const WEEKDAY_KEYS: Array[String] = ["DAY_MON", "DAY_TUE", "DAY_WED", "DAY_THU", "DAY_FRI", "DAY_SAT", "DAY_SUN"]
const BALANCE_PATH := "res://data/balance.tres"
const SPECIES_DIR := "res://data/species/"
const ZONES_DIR := "res://data/zones/"
const CUSTOMERS_DIR := "res://data/customers/"

var balance: GameBalance
var species: Array[FishSpecies] = []
var zones: Array[ZoneData] = []
var customer_types: Array[CustomerType] = []

## true desde que se empieza una partida (menú principal → Jugar).
var game_active := false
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
var cart_state := {"ice": 0.0, "fish": []}


func _ready() -> void:
	_load_data()


func _load_data() -> void:
	balance = load(BALANCE_PATH)
	species.assign(_load_dir(SPECIES_DIR))
	species.sort_custom(func(a: FishSpecies, b: FishSpecies) -> bool: return a.demand_weight > b.demand_weight)
	zones.assign(_load_dir(ZONES_DIR))
	zones.sort_custom(func(a: ZoneData, b: ZoneData) -> bool: return a.order < b.order)
	customer_types.assign(_load_dir(CUSTOMERS_DIR))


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
	money = balance.starting_money
	day = 1
	reputation = balance.starting_reputation
	prices_reviewed = false
	zone_id = "barrio"
	unlocked_zones = ["barrio"]
	cart_state = {"ice": 0.0, "fish": []}
	sell_prices.clear()
	for s in species:
		sell_prices[s.id] = s.reference_price_per_kg
	weather = _roll_weather()
	forecast = _roll_weather()
	market_news = []
	next_market_news = []
	stats = _empty_stats()
	day_running = false
	game_active = true


## Empieza la jornada en la zona actual (lo llama la escena de la zona al cargar).
func start_day() -> void:
	time_minutes = balance.day_start_hour * 60.0
	stats = _empty_stats()
	_apply_wholesale_prices()
	street_events = _roll_street_events()
	_charge(get_zone().daily_cost, "permit")
	day_running = true
	day_started.emit(day)
	money_changed.emit(money)
	reputation_changed.emit(reputation)


func end_day() -> void:
	if not day_running:
		return
	day_running = false
	next_market_news = _roll_market_news()
	day_ended.emit(get_summary())


## Pasa al día siguiente: noche, clima, noticias y zona elegida.
## Después la escena de la zona debe llamar a start_day().
func advance_day(next_zone_id := "") -> void:
	day += 1
	if next_zone_id != "" and unlocked_zones.has(next_zone_id):
		zone_id = next_zone_id
	weather = forecast
	forecast = _roll_weather()
	market_news = next_market_news
	next_market_news = []
	apply_overnight_to_cart()
	_check_rescue_loan()


func _empty_stats() -> Dictionary:
	return {
		"revenue": 0.0, "tips": 0.0, "fish_cost": 0.0, "ice_cost": 0.0, "permit": 0.0, "fines": 0.0,
		"served": 0, "lost": 0, "too_expensive": 0, "bad_fish": 0, "kg_sold": 0.0,
		"stolen": 0, "discarded": 0, "haggles": 0, "reputation_start": reputation,
	}


func get_summary() -> Dictionary:
	var s := stats.duplicate()
	s["day"] = day
	s["income"] = s["revenue"] + s["tips"]
	s["expenses"] = s["fish_cost"] + s["ice_cost"] + s["permit"] + s["fines"]
	s["profit"] = s["income"] - s["expenses"]
	s["money"] = money
	s["reputation"] = reputation
	s["zone"] = zone_id
	s["weather"] = weather
	s["weekday"] = get_weekday()
	return s


## El pescado que quedó en la carretilla pasa la noche.
func apply_overnight_to_cart() -> void:
	var loss := balance.overnight_loss_iced if float(cart_state.get("ice", 0.0)) >= 30.0 else balance.overnight_loss
	for data: Dictionary in cart_state.get("fish", []):
		var s := get_species(data.get("species", ""))
		var mult := s.decay_multiplier if s else 1.0
		data["freshness"] = maxf(float(data.get("freshness", 0.0)) - loss * mult, 0.0)
	cart_state["ice"] = 0.0


## Si el jugador quedó sin dinero ni pescado, un vecino le presta para no quedar atascado.
func _check_rescue_loan() -> void:
	var cheapest := INF
	for s in species:
		cheapest = minf(cheapest, s.wholesale_price_per_kg * (1.0 + balance.wholesale_daily_variation) * s.max_weight_kg)
	var needed := cheapest + get_zone().daily_cost
	if cart_state.get("fish", []).is_empty() and money < needed:
		earn(balance.rescue_loan, "loan")
		report(tr("HUD_RESCUE_LOAN") % format_money(balance.rescue_loan))


# --- Reloj y calendario --------------------------------------------------

func _process(delta: float) -> void:
	if day_running:
		advance_minutes(delta * 60.0 / balance.real_seconds_per_game_hour)


func advance_minutes(minutes: float) -> void:
	var before := int(time_minutes)
	time_minutes += minutes
	if int(time_minutes) != before:
		clock_minute.emit(int(time_minutes))
	if time_minutes >= balance.day_end_hour * 60.0:
		time_minutes = balance.day_end_hour * 60.0
		end_day()


## Horas de juego que pasan por cada segundo real (0 si el día no está corriendo).
func game_hours_per_second() -> float:
	return 1.0 / balance.real_seconds_per_game_hour if day_running else 0.0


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
	return tr(WEATHER_KEYS[weather if w < 0 else w])


func _roll_weather() -> Weather:
	return Economy.weighted_index(balance.weather_weights) as Weather


## Multiplicador de daño del pescado por el clima de hoy.
func decay_multiplier() -> float:
	return balance.weather_decay[weather]


func ice_melt_multiplier() -> float:
	return balance.weather_ice_melt[weather]


# --- Dinero --------------------------------------------------------------

func can_afford(amount: float) -> bool:
	return money + 0.0001 >= amount


## Gasta dinero y lo anota en la categoría de gastos indicada. Devuelve false si no alcanza.
func spend(amount: float, category: String) -> bool:
	if not can_afford(amount):
		return false
	_charge(amount, category)
	return true


## Cobra aunque no alcance (permisos y multas): el dinero puede quedar negativo.
func _charge(amount: float, category: String) -> void:
	money -= amount
	stats[category] = stats.get(category, 0.0) + amount
	money_changed.emit(money)


func charge_fine(amount: float) -> void:
	_charge(amount, "fines")


func earn(amount: float, category: String) -> void:
	money += amount
	stats[category] = stats.get(category, 0.0) + amount
	money_changed.emit(money)


static func format_money(amount: float) -> String:
	if amount < -0.005:
		return "−$%.2f" % -amount
	return "$%.2f" % amount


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
	return true


# --- Especies, tipos de cliente y precios ---------------------------------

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
	for s in species:
		var price := s.wholesale_price_per_kg * randf_range(1.0 - v, 1.0 + v)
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


# --- Eventos ----------------------------------------------------------

func _roll_market_news() -> Array:
	var news := []
	var pool := species.duplicate()
	pool.shuffle()
	if randf() < balance.deal_chance and not pool.is_empty():
		news.append({"type": "deal", "species": pool.pop_back().id})
	if randf() < balance.shortage_chance and not pool.is_empty():
		news.append({"type": "shortage", "species": pool.pop_back().id})
	return news


func _roll_street_events() -> Array:
	var result := []
	var start := balance.day_start_hour * 60
	var end := balance.day_end_hour * 60
	if randf() < balance.inspection_chance:
		result.append({"type": "inspection", "minute": randi_range(start + 60, end - 60), "fired": false})
	if randf() < balance.thief_chance:
		result.append({"type": "thief", "minute": randi_range(start + 45, end - 45), "fired": false})
	if randf() < get_zone().tourist_bus_chance:
		result.append({"type": "tourist_bus", "minute": randi_range(start + 90, end - 120), "fired": false})
	return result


## Textos de las noticias (para el resumen y el mayorista).
func get_news_texts(news: Array = market_news) -> PackedStringArray:
	var texts: PackedStringArray = []
	for n: Dictionary in news:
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
	return mult


## Personas por segundo real que pasan por la calle ahora mismo.
func passersby_per_second() -> float:
	return get_zone().passersby_per_hour * hour_flow_multiplier() * reputation_flow_multiplier() \
		* calendar_flow_multiplier() / balance.real_seconds_per_game_hour


func report(text: String) -> void:
	notify.emit(text)
