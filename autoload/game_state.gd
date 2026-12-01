extends Node
## Estado de la partida: dinero, día, reloj, reputación, precios y estadísticas del día.
## Es un autoload: se usa desde cualquier script como `GameState`.

signal money_changed(money: float)
signal clock_minute(minutes: int)
signal day_started(day: int)
signal day_ended(summary: Dictionary)
signal reputation_changed(reputation: float)
## Mensaje corto para mostrar en pantalla (lo muestra el HUD).
signal notify(text: String)

const BALANCE_PATH := "res://data/balance.tres"
const SPECIES_DIR := "res://data/species/"

var balance: GameBalance
var species: Array[FishSpecies] = []

var money := 0.0
var day := 1
## Minutos desde la medianoche (360 = 06:00).
var time_minutes := 0.0
var reputation := 2.5
var day_running := false
## Precio del mayorista hoy, por id de especie (US$/kg).
var wholesale_prices := {}
## Precio de venta que puso el jugador, por id de especie (US$/kg).
var sell_prices := {}
## Estadísticas del día actual.
var stats := {}
## Se vuelve true cuando el jugador abre la pizarra de precios (para el tutorial).
var prices_reviewed := false


func _ready() -> void:
	_load_data()


func _load_data() -> void:
	balance = load(BALANCE_PATH)
	species.clear()
	var dir := DirAccess.open(SPECIES_DIR)
	if dir == null:
		push_error("No se encontró la carpeta de especies")
		return
	var files := dir.get_files()
	files.sort()
	for f in files:
		# En el juego exportado los .tres pueden aparecer como .tres.remap
		var file_name := f.trim_suffix(".remap")
		if file_name.get_extension() == "tres":
			var s := load(SPECIES_DIR + file_name) as FishSpecies
			if s:
				species.append(s)
	species.sort_custom(func(a: FishSpecies, b: FishSpecies) -> bool:
		return a.demand_weight > b.demand_weight)


# --- Partida y días -----------------------------------------------------

func new_game() -> void:
	money = balance.starting_money
	day = 1
	reputation = balance.starting_reputation
	prices_reviewed = false
	sell_prices.clear()
	for s in species:
		sell_prices[s.id] = s.reference_price_per_kg
	start_day()


func start_day() -> void:
	time_minutes = balance.day_start_hour * 60.0
	stats = {
		"revenue": 0.0, "tips": 0.0, "fish_cost": 0.0, "ice_cost": 0.0, "permit": 0.0,
		"served": 0, "lost": 0, "too_expensive": 0, "bad_fish": 0, "kg_sold": 0.0,
		"reputation_start": reputation,
	}
	_roll_wholesale_prices()
	spend(balance.daily_permit_cost, "permit")
	day_running = true
	day_started.emit(day)
	money_changed.emit(money)
	reputation_changed.emit(reputation)


func _roll_wholesale_prices() -> void:
	var v := balance.wholesale_daily_variation
	for s in species:
		wholesale_prices[s.id] = snappedf(s.wholesale_price_per_kg * randf_range(1.0 - v, 1.0 + v), 0.01)


func next_day() -> void:
	day += 1
	start_day()


func end_day() -> void:
	if not day_running:
		return
	day_running = false
	day_ended.emit(get_summary())


func get_summary() -> Dictionary:
	var s := stats.duplicate()
	s["day"] = day
	s["income"] = s["revenue"] + s["tips"]
	s["expenses"] = s["fish_cost"] + s["ice_cost"] + s["permit"]
	s["profit"] = s["income"] - s["expenses"]
	s["money"] = money
	s["reputation"] = reputation
	return s


# --- Reloj ---------------------------------------------------------------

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


func format_time() -> String:
	var m := int(time_minutes)
	return "%02d:%02d" % [m / 60, m % 60]


# --- Dinero --------------------------------------------------------------

func can_afford(amount: float) -> bool:
	return money + 0.0001 >= amount


## Gasta dinero y lo anota en la categoría de gastos indicada. Devuelve false si no alcanza.
func spend(amount: float, category: String) -> bool:
	if not can_afford(amount):
		return false
	money -= amount
	stats[category] = stats.get(category, 0.0) + amount
	money_changed.emit(money)
	return true


func earn(amount: float, category: String) -> void:
	money += amount
	stats[category] = stats.get(category, 0.0) + amount
	money_changed.emit(money)


static func format_money(amount: float) -> String:
	if amount < -0.005:
		return "−$%.2f" % -amount
	return "$%.2f" % amount


# --- Especies y precios ------------------------------------------------

func get_species(id: String) -> FishSpecies:
	for s in species:
		if s.id == id:
			return s
	return null


func get_wholesale_price(id: String) -> float:
	return wholesale_prices.get(id, get_species(id).wholesale_price_per_kg)


func get_sell_price(id: String) -> float:
	return sell_prices.get(id, get_species(id).reference_price_per_kg)


func set_sell_price(id: String, price: float) -> void:
	var ref := get_species(id).reference_price_per_kg
	sell_prices[id] = clampf(snappedf(price, 0.1), 0.5, ref * 3.0)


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


## Personas por segundo real que pasan por la acera ahora mismo.
func passersby_per_second() -> float:
	return balance.passersby_per_hour * hour_flow_multiplier() * reputation_flow_multiplier() \
		/ balance.real_seconds_per_game_hour


func report(text: String) -> void:
	notify.emit(text)
