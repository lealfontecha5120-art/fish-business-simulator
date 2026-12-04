class_name Moderator
extends RefCounted
## Modo moderador (pedido del dueño del juego después del Paso 11 de la Fase 12): para recorrer todas las facetas
## del juego con dinero infinito, cualquier día y lugar, el clima que se quiera y todo abierto. Va sobre la prueba
## rápida (GameState.quick_test): nada se guarda (las partidas del jugador quedan intactas) y no cuenta para los
## logros. Solo aparece en las versiones de depuración (el editor de Godot o una exportación de depuración) o si el
## juego se abre con --moderador (por ejemplo, en las opciones de lanzamiento de Steam o en un acceso directo).

const CMDLINE_FLAG := "--moderador"
## Lugares que se pueden elegir: [id, modo]. Modo "" = una zona; "renovate" = el local en obra (o, si ya está
## listo, para amoblar); "shop" = la pescadería abierta; "home" = la casa; "plant" = la finca en Noruega (el
## segundo acto, Fase 13).
const PLACES := [
	["barrio", ""], ["plaza", ""], ["giron", ""], ["floridablanca", ""], ["noruega", ""],
	["local_esperanza", "renovate"], ["local_esperanza", "shop"], ["local_plaza", "renovate"], ["casa_esperanza", "home"],
	["finca", "plant"],
]
## Hasta qué día se puede saltar: tres vueltas del calendario de temporadas (cada una de 42 días).
const MAX_DAY := 126
## La finca sin "Todo abierto" (para el kit de pruebas del segundo acto, docs/PRUEBAS_JUGADORES.md, sección 8): el
## jugador llega como al final del primer acto, con la plata que suele quedar después de comprar la finca (unos $300 a
## $600, docs/fases/FASE_13.md) y la pescadería del barrio a cargo de un encargado, que manda su remesa cada noche (la
## mitad de unos $160 por día, lo que ganaba con empleados: docs/balance/BALANCE.md). Revisión ronda 1 de la Fase 16.
const ARRIVAL_MONEY := 450.0
const ARRIVAL_REMITTANCE := 80.0
const ARRIVAL_SHOP := "local_esperanza"
## Eventos que se pueden hacer pasar en la calle y en la pescadería abierta (EventDirector).
const STREET_EVENTS: Array[String] = ["inspection", "thief", "tourist_bus", "influencer", "wedding", "rival"]
const SHOP_EVENTS: Array[String] = ["influencer", "wedding"]
const EVENT_KEYS := {
	"inspection": "MOD_EV_INSPECTION", "thief": "MOD_EV_THIEF", "tourist_bus": "MOD_EV_TOURIST_BUS",
	"influencer": "MOD_EV_INFLUENCER", "wedding": "MOD_EV_WEDDING", "rival": "MOD_EV_RIVAL",
}
## Los mismos muebles de la pescadería y de la casa que en las capturas y la medición (tests/medir_carga.gd).
const SHOP_FURNITURE := [
	{"id": "fridge", "x": 4.0, "z": -2.0, "rot": 0}, {"id": "display_large", "x": 1.0, "z": -0.5, "rot": 0},
	{"id": "display_small", "x": -2.0, "z": -0.5, "rot": 0}, {"id": "steel_table", "x": 1.0, "z": -3.0, "rot": 0},
	{"id": "register", "x": -1.5, "z": 1.5, "rot": 0}, {"id": "plant", "x": 4.25, "z": 3.25, "rot": 0},
	{"id": "aquarium", "x": 3.5, "z": 2.0, "rot": 0}, {"id": "sign_shop", "x": -3.0, "z": -3.25, "rot": 0},
	{"id": "lamp", "x": 4.25, "z": 0.75, "rot": 0},
]
const HOME_FURNITURE := [
	{"id": "bed_double", "x": 3.0, "z": -2.3, "rot": 0}, {"id": "sofa", "x": -2.0, "z": 0.5, "rot": 2},
	{"id": "tv", "x": -2.25, "z": -1.75, "rot": 0}, {"id": "dining_table", "x": 1.0, "z": 1.25, "rot": 0},
	{"id": "stove", "x": -3.5, "z": -2.8, "rot": 0}, {"id": "home_fridge", "x": -2.5, "z": -2.8, "rot": 0},
	{"id": "plant", "x": 3.75, "z": 2.75, "rot": 0}, {"id": "bookshelf", "x": 0.75, "z": -3.0, "rot": 0},
	{"id": "lamp", "x": 4.0, "z": 0.25, "rot": 0},
]


## ¿Se ofrece el modo moderador? Nunca en la demo (ni con --moderador: abriría lo que la demo no tiene). En el editor
## y en las exportaciones de depuración, siempre; en el juego exportado para los jugadores, solo con --moderador.
static func is_available() -> bool:
	if GameState.is_demo():
		return false
	if OS.get_cmdline_user_args().has(CMDLINE_FLAG) or OS.get_cmdline_args().has(CMDLINE_FLAG):
		return true
	return OS.is_debug_build()


## Nombre de un lugar de la lista (para el panel).
static func place_name(index: int) -> String:
	var entry: Array = PLACES[clampi(index, 0, PLACES.size() - 1)]
	var id: String = entry[0]
	match str(entry[1]):
		"":
			var z := GameState.get_zone(id)
			return String(TranslationServer.translate(z.name_key)) if z else id
		"renovate":
			var l := GameState.get_local(id)
			var key := "MOD_PLACE_RENOVATE" if l and l.condition != "ready" else "MOD_PLACE_FURNISH"
			return String(TranslationServer.translate(key)) % String(TranslationServer.translate(l.name_key if l else id))
		"shop":
			var l := GameState.get_local(id)
			var key: String = (l.renovated_name_key if l.renovated_name_key != "" else l.name_key) if l else id
			return String(TranslationServer.translate("MOD_PLACE_SHOP")) % String(TranslationServer.translate(key))
		"plant":
			return String(TranslationServer.translate("MOD_PLACE_FINCA"))
		_:
			var l := GameState.get_local(id)
			return String(TranslationServer.translate(l.name_key)) if l else id


## Región de un lugar de la lista (para la temporada del día que se elige).
static func place_region(index: int) -> String:
	var entry: Array = PLACES[clampi(index, 0, PLACES.size() - 1)]
	var zone_id: String = entry[0]
	if str(entry[1]) == "plant":
		return "plant"
	if str(entry[1]) != "":
		var l := GameState.get_local(zone_id)
		zone_id = l.zone_id if l else "barrio"
	var z := GameState.get_zone(zone_id)
	return z.region if z else "colombia"


## El lugar de la lista donde se está hoy (o la primera zona si no está en la lista).
static func current_place() -> int:
	for i in PLACES.size():
		var entry: Array = PLACES[i]
		if str(entry[1]) == "" and GameState.activity == "" and GameState.zone_id == entry[0]:
			return i
		if str(entry[1]) != "" and GameState.activity == entry[0] and GameState.activity_mode == entry[1]:
			return i
	return 0


## Arma (la primera vez) o cambia la partida del moderador: lugar, día, clima y reputación; con dinero infinito y
## todo abierto si se pide. Después hay que cambiar a la escena de GameState.get_location_scene_path().
static func apply(place: int, day: int, weather: int, reputation: float, infinite_money: bool, unlock_all: bool) -> void:
	if not GameState.moderator:
		GameState.game_active = false
		GameState.new_game()
		GameState.quick_test = true
		GameState.moderator = true
		SessionLog.write("Empieza el modo moderador (nada se guarda ni cuenta para los logros)")
	GameState.moderator_infinite_money = infinite_money
	if infinite_money:
		GameState.money = maxf(GameState.money, GameState.MODERATOR_MONEY)
	GameState.reputation = clampf(reputation, 0.0, 5.0)
	if unlock_all:
		_unlock_all()
	GameState.day = clampi(day, 1, MAX_DAY)
	var entry: Array = PLACES[clampi(place, 0, PLACES.size() - 1)]
	if str(entry[1]) == "plant" and not unlock_all and not GameState.is_plant():
		_finca_arrival(infinite_money)
	if str(entry[1]) == "plant" and unlock_all:
		GameState.enter_plant_directly()
		# Todas las etapas compradas (Fase 14): la nave, la planta con muelle y el complejo.
		GameState.plant.stage = GameState.plant_balance.stage_prices.size()
		for li in GameState.plant.lines.size():
			GameState.plant.open_line(li)
			for st in GameState.plant.lines[li].stations:
				st.learned = not st.machine
	# El primer día se ve con su guía de cinco pasos; los demás, como en una partida que ya la pasó.
	var first := GameState.day == 1
	for step in GameState.tutorial.keys():
		GameState.tutorial[step] = not first
	GameState.prices_reviewed = not first
	GameState.set_weather_index(weather)
	_go_to(PLACES[clampi(place, 0, PLACES.size() - 1)])
	GameState.day_finished = false
	GameState.money_changed.emit(GameState.money)
	GameState.reputation_changed.emit(GameState.reputation)


## Llegar a la finca como al final del primer acto (ver ARRIVAL_MONEY): la plata de llegada (salvo con dinero
## infinito) y la pescadería del barrio abierta, a cargo de un encargado y con su remesa (se puede vender desde la
## oficina, como en una partida de verdad).
static func _finca_arrival(infinite_money: bool) -> void:
	if not infinite_money:
		GameState.money = ARRIVAL_MONEY
	var p := GameState.get_property(ARRIVAL_SHOP)
	p["owned"] = true
	p["sold"] = false
	p["completed"] = true
	if GameState.get_placed_furniture(ARRIVAL_SHOP).is_empty():
		p["furniture"] = SHOP_FURNITURE.duplicate(true)
		p["floor"] = "floor_white"
	GameState.company = {"shops": {ARRIVAL_SHOP: ARRIVAL_REMITTANCE}, "moved_day": GameState.day}


## Todas las zonas abiertas, las mejores herramientas y los locales y la casa comprados (el del barrio, sin
## arreglar: así se ve la obra).
static func _unlock_all() -> void:
	for z in GameState.zones:
		if not GameState.unlocked_zones.has(z.id):
			GameState.unlocked_zones.append(z.id)
	for c in ToolData.Category.values():
		var best := 1
		for t in GameState.tools:
			if t.category == c:
				best = maxi(best, t.level)
		GameState.tool_levels[c] = best
	for l in GameState.locals:
		var p := GameState.get_property(l.id)
		p["owned"] = true
		p["sold"] = false
		if l.condition == "ready":
			p["completed"] = true


static func _go_to(entry: Array) -> void:
	var id: String = entry[0]
	var mode: String = entry[1]
	if mode == "plant":
		# La finca: el acto 2 con su planta (la de antes si ya estaba); con "todo abierto", las dos líneas abiertas
		# y las estaciones ya hechas a mano (se puede contratar).
		GameState.enter_plant_directly()
		return
	# Cualquier otro lugar es del primer acto.
	if GameState.is_plant():
		GameState.act = 1
		GameState._set_plant(null)
		GameState.company = {}
	if mode == "":
		GameState.zone_id = id
		GameState.activity = ""
		GameState.activity_mode = ""
		if not GameState.unlocked_zones.has(id):
			GameState.unlocked_zones.append(id)
		return
	var l := GameState.get_local(id)
	var p := GameState.get_property(id)
	p["owned"] = true
	p["sold"] = false
	match mode:
		"renovate":
			if l.condition == "ready":
				p["completed"] = true
			else:
				# Otra vez como al comprarlo: se ve (y se puede hacer) toda la obra.
				p["completed"] = false
				p["done"] = {}
				p["paint"] = {}
				p["rewarded"] = []
				p["furniture"] = []
				p["floor"] = ""
		"shop":
			# Arreglado y amoblado como en las capturas, para abrir la pescadería.
			p["completed"] = true
			if not GameState.shop_readiness(id).ready:
				p["furniture"] = SHOP_FURNITURE.duplicate(true)
				p["floor"] = "floor_white"
		"home":
			p["completed"] = true
			if GameState.get_placed_furniture(id).is_empty():
				p["furniture"] = HOME_FURNITURE.duplicate(true)
				p["floor"] = "floor_terracotta"
	GameState.zone_id = l.zone_id
	if not GameState.unlocked_zones.has(l.zone_id):
		GameState.unlocked_zones.append(l.zone_id)
	GameState.activity = id
	GameState.activity_mode = mode


## Eventos que se pueden hacer pasar donde se está hoy (ninguno en la obra ni en la casa).
static func events_here() -> Array[String]:
	if GameState.is_shop_open():
		return SHOP_EVENTS
	if GameState.is_at_property():
		return [] as Array[String]
	return STREET_EVENTS


## Hace pasar un evento ahora (el EventDirector de la escena lo dispara en el cuadro siguiente).
static func trigger_event(event_type: String) -> bool:
	if not GameState.day_running or not events_here().has(event_type):
		return false
	GameState.street_events.append({"type": event_type, "minute": GameState.time_minutes, "fired": false})
	return true


## Adelanta el reloj (si llega al final de la jornada, el día termina y sale el resumen).
static func advance_hours(hours: float) -> void:
	if GameState.day_running:
		GameState.advance_minutes(hours * 60.0)


static func end_day_now() -> void:
	if GameState.day_running:
		GameState.advance_minutes(maxf(GameState.balance.day_end_hour * 60.0 - GameState.time_minutes, 0.0) + 1.0)
