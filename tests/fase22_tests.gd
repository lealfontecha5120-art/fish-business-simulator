extends Node
## Pruebas de la Fase 22 (aspecto 10: el inglés; P-23, P-24, P-25, P-26, P-36 y P-46).

var runner: Node

## Godot llena los huecos en orden: %s, %d, %.1f, %+d… ("%%" es un "%" escrito, no un hueco).
const PLACEHOLDER := "%[-+0]*[0-9]*(\\.[0-9]+)?[scdoxXfv]"

## Textos con "%d" y un sustantivo en plural que nunca reciben 1 (si no, dirían "1 days"). Cada uno con el porqué;
## los que pueden recibir 1 se escriben sin depender del número ("Scale stains on the floor: %d").
const PLURAL_OK := {
	"NOTICE_PRICE_TOO_HIGH": "sale cuando el conteo llega a rep_too_expensive_max_per_species (3)",
	"EFFECT_CAPACITY": "capacidad de una herramienta (varios pescados)",
	"BUILD_DECOR": "\"attractiveness\" no es un plural",
	"DELIVERY_PROMPT": "\"pendientes\" va entre paréntesis como adjetivo, y en inglés \"pending\"",
	"MISSIONS_DONE_MORE": "el resto se muestra solo si son 2 o más (GOAL_NOTICES_AT_ONCE + 1)",
	"ACHIEVEMENTS_UNLOCKED_MORE": "igual que MISSIONS_DONE_MORE",
	"SEASON_SOON": "avisa de 2 a 5 días antes",
	"SLOT_DEMO_FULL_GAME": "los días de la demo (7)",
	"DEMO_DAYS_LEFT": "con 1 día sale DEMO_TOMORROW_LAST",
	"PLANT_PROMPT_COLD": "capacidad del cuarto frío",
	"BOARD_CAPACITY": "capacidad del cuarto frío",
	"OFFICE_TRUCKS": "capacidad del camión (12 o más)",
	"OFFICE_FORKLIFT_HIRE": "cajas del montacargas (constante)",
	"OFFICE_FORKLIFT_LEVEL": "capacidad del camión",
	"OFFICE_FORKLIFT_MAXED": "capacidad del camión",
	"OFFICE_RESEARCH_COLD": "cold_research_capacity (4)",
	"OFFICE_CONTRACT": "\"de %d cajas\": el total del pedido (30 o 10)",
	"OFFICE_CONTRACT_STAR": "el total del pedido (10)",
	"SUMMARY_PLANT_CONTRACT_OK": "el total del pedido (30 o 10)",
	"SUMMARY_PLANT_CONTRACT_OPEN": "\"de %d cajas\": el total del pedido",
	"SUMMARY_PLANT_INSPECTION_PASS": "seal_days (7)",
	"MORNING_PLANT_CONTRACT": "el total del pedido (30)",
	"MORNING_PLANT_STAR": "el total del pedido (10)",
	"OFFICE_ROUTE": "capacidad de la ruta (200 o más)",
	"OFFICE_ROUTE_FRESH": "capacidad de la ruta",
	"OFFICE_SHIP": "lo que suma un barco de carga (constante)",
	"SUMMARY_SELL_COMPANY": "al vender hay al menos partner_first_gift (2) socios",
	"SUMMARY_SOLD": "después de vender hay al menos 2 socios",
	"SELL_PARTNERS": "al vender hay al menos 2 socios (el segundo número puede ser 0: \"0 partners\" está bien)",
	"SELL_BUY": "al vender hay al menos 2 socios",
	"SELL_SURE": "al vender hay al menos 2 socios",
}

## Palabras del glosario que no se usan en inglés (docs/GLOSARIO_INGLES.md): lo que se buscaba y por qué.
const GLOSSARY_BANNED := {
	"premises": "el local es \"shop\"",
	"(?<!end-of-)\\bday summary": "el resumen es \"end-of-day summary\"",
	"night summary": "el resumen es \"end-of-day summary\"",
	"\\bcages?\\b": "las jaulas son \"pens\"",
	"(?i)damaged": "una partida dañada es \"corrupted\"",
	"saved game": "la partida guardada es \"save\"",
	"(?i)gamepad": "el mando es \"controller\"",
	"account book": "el libro de cuentas es \"ledger\"",
	"conveyor line|old line": "la banda es \"conveyor belt\"",
	"Change keys": "el menú es \"Key bindings\"",
	"(?i)lemon": "los limones son \"limes\"",
	"\\bday %d": "\"Day 3\" con mayúscula",
	"(\\d|%d|%\\+d) %": "en inglés el \"%\" va pegado al número",
	"\\.\\.\\.": "los puntos suspensivos son \"…\"",
	"[“”]": "comillas rectas",
	"(?i)grey|cancell|colour|favour|neighbour|travell|queue": "inglés de EE. UU.",
}


func check(condition: bool, description: String) -> void:
	runner.check(condition, description)


func run() -> void:
	await _run()


func _run() -> void:
	print("== Pruebas de la Fase 22 ==")
	var rows := _rows()
	check(rows.size() > 1000, "se leen los textos (%d filas)" % rows.size())
	_test_placeholders(rows)
	_test_plurals(rows)
	_test_farm(rows)
	_test_napa(rows)
	_test_glossary(rows)
	_test_fleet_text(rows)
	_test_percent()
	_test_plural_counts()


## Las filas de textos.csv: clave → [español, inglés].
func _rows() -> Dictionary:
	var out := {}
	var file := FileAccess.open("res://translations/textos.csv", FileAccess.READ)
	file.get_csv_line()
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() >= 3 and row[0] != "":
			out[row[0]] = [row[1], row[2]]
	return out


func _placeholders(text: String) -> Array:
	var rx := RegEx.create_from_string(PLACEHOLDER)
	return rx.search_all(text.replace("%%", "")).map(func(m: RegExMatch) -> String: return m.get_string())


## Cada fila tiene en inglés los mismos huecos, en el mismo orden, que en español (Godot los llena en orden), y un
## "%%" solo va en un texto con huecos (sin formato se ve tal cual: el acierto de la máquina decía "+10 %%").
func _test_placeholders(rows: Dictionary) -> void:
	print("-- Fase 22: los huecos del español y del inglés")
	var bad: Array[String] = []
	var literal: Array[String] = []
	for key: String in rows:
		if _placeholders(rows[key][0]) != _placeholders(rows[key][1]):
			bad.append(key)
		for text: String in rows[key]:
			if text.contains("%%") and _placeholders(text).is_empty() and not literal.has(key):
				literal.append(key)
	check(bad.is_empty(), "cada fila tiene los mismos huecos en el mismo orden en español y en inglés %s" % [bad])
	check(literal.is_empty(), "ningún texto sin huecos escribe \"%%%%\" (se vería tal cual) %s" % [literal])


## P-24: ningún "%d days", "%d stains", "%d días"… que pueda recibir 1, en los dos idiomas.
func _test_plurals(rows: Dictionary) -> void:
	print("-- Fase 22: plurales que no dependen del número")
	var en := RegEx.create_from_string("%d (more )?[a-z]+s\\b")
	var es := RegEx.create_from_string("%d (más |de )?[a-záéíóúñ]+s\\b")
	var bad: Array[String] = []
	for key: String in rows:
		if PLURAL_OK.has(key):
			continue
		if en.search(rows[key][1]) or es.search(rows[key][0]):
			bad.append(key)
	check(bad.is_empty(), "ningún texto pone un plural detrás de un número que puede ser 1 %s" % [bad])
	for key: String in PLURAL_OK:
		check(rows.has(key), "la excepción de plural %s existe en los textos" % key)
	var args := {"GOAL_SHOP_CLEAN": [1], "LEDGER_WEEK": [1, "$1", "$1"], "LEDGER_TOTAL": [1, "$1"], "ENDING_TEXT": [1, "1", "$1"]}
	for key: String in args:
		TranslationServer.set_locale("en")
		var text: String = tr(key) % args[key]
		TranslationServer.set_locale("es")
		check(not text.contains("1 days") and not text.contains("1 scale stains") and not text.contains("1 recorded"),
			"%s con 1: %s" % [key, text.left(70)])
	check(not rows["ENDING_TEXT"][0].contains("%d días"), "el final ya no dice \"1 días de trabajo\"")


## Los números que las excepciones de plural dan por seguros siguen siendo mayores que 1.
func _test_plural_counts() -> void:
	print("-- Fase 22: las excepciones de plural siguen valiendo")
	var bal := GameState.plant_balance
	check(GameState.balance.rep_too_expensive_max_per_species > 1, "el aviso de precio caro sale con 2 o más clientes")
	check(bal.contract_boxes > 1 and bal.star_boxes > 1, "los pedidos piden más de una caja")
	check(bal.seal_days > 1 and bal.cold_research_capacity > 1 and bal.truck_capacity > 1,
		"el sello, el laboratorio y el camión cuentan más de 1")
	check(bal.partner_first_gift >= 2, "al vender la empresa hay al menos 2 socios")
	check(GameState.balance.demo_days > 1, "la demo tiene más de un día")


## P-23: "farm" solo en "fish farm" o "salmon farm" (la acuicultura); la finca de Noruega es "the plant".
func _test_farm(rows: Dictionary) -> void:
	print("-- Fase 22: la finca es \"the plant\"")
	var rx := RegEx.create_from_string("(?i)(?<!fish )(?<!salmon )\\bfarm")
	var bad: Array[String] = []
	for key: String in rows:
		if rx.search(rows[key][1]):
			bad.append(key)
	check(bad.is_empty(), "ningún texto en inglés dice \"farm\" fuera de \"fish farm\" %s" % [bad])
	check(rows["FINCA_BUY"][1].contains("plant") and rows["ACH_FINCA_DESC"][1].contains("plant"),
		"la compra y el logro de Noruega dicen \"plant\"")


## P-25: la ñapa se llama ñapa; "extra" solo en la explicación "a little something extra".
func _test_napa(rows: Dictionary) -> void:
	print("-- Fase 22: la ñapa se llama ñapa")
	var tokens := RegEx.create_from_string("\\{[a-z_]+\\}")
	var bad: Array[String] = []
	for key: String in rows:
		var text: String = tokens.sub(rows[key][1], "", true).replace("a little something extra", "")
		var napa_key := key.contains("NAPA") or key == "ACTION_OFFER_EXTRA" or key == "HINT_CTYPE_REGATEADOR"
		if (napa_key and text.to_lower().contains("extra")) or text.contains("extras"):
			bad.append(key)
	check(bad.is_empty(), "ningún texto de la ñapa dice \"extra\" %s" % [bad])
	for key: String in ["MISSION_NAPAS", "MISSION_NAPAS_DESC", "ACH_NAPA", "ACH_NAPA_DESC", "ACTION_OFFER_EXTRA"]:
		check(rows[key][1].to_lower().contains("ñapa"), "%s dice \"ñapa\": %s" % [key, rows[key][1]])


## P-26 y P-46: el glosario (un nombre por cosa) y los detalles de estilo.
func _test_glossary(rows: Dictionary) -> void:
	print("-- Fase 22: un nombre por cosa en inglés")
	for pattern: String in GLOSSARY_BANNED:
		var rx := RegEx.create_from_string(pattern)
		var bad: Array[String] = []
		for key: String in rows:
			if rx.search(rows[key][1]):
				bad.append(key)
		check(bad.is_empty(), "%s: nadie dice /%s/ %s" % [GLOSSARY_BANNED[pattern], pattern, bad])
	check(rows["STAGE_PLANTA"][1] == "The dockside plant" and rows["OPT_CONTROLS"][1] == "Key bindings"
		and rows["SLOT_EMPTY"][1].begins_with("Save "), "la planta con muelle, el menú de teclas y las partidas")


## P-36: los barcos suben el precio de las cajas (no las compran), como hace `_sell()` en systems/plant.gd.
func _test_fleet_text(rows: Dictionary) -> void:
	print("-- Fase 22: el texto de la flota dice lo que pasa")
	var es: String = rows["STAGE_TEXT_5"][0]
	var en: String = rows["STAGE_TEXT_5"][1]
	check(not es.contains("paga más") and es.contains("sube el precio"), "en español: cada barco sube el precio")
	check(not en.contains("pays more") and en.contains("raises the price"), "en inglés: each boat raises the price")
	check(GameState.plant_balance.boat_bonus > 0.0 and GameState.plant_balance.boat_quota > 0,
		"la flota sube el precio hasta una cuota por línea")


## P-46: el "%" va pegado en inglés y con espacio en español, también en los números que arma el código.
func _test_percent() -> void:
	print("-- Fase 22: el \"%\" según el idioma")
	TranslationServer.set_locale("en")
	var en := [tr("FMT_PERCENT") % 100, tr("FMT_PERCENT_SIGNED") % 25, tr("PLANT_MACHINE_HIT")]
	TranslationServer.set_locale("es")
	var es := [tr("FMT_PERCENT") % 100, tr("FMT_PERCENT_SIGNED") % -5, tr("PLANT_MACHINE_HIT")]
	check(en[0] == "100%" and en[1] == "+25%" and en[2].contains("+10%") and not en[2].contains("%%"),
		"en inglés: %s, %s, %s" % en)
	check(es[0] == "100 %" and es[1] == "-5 %" and es[2].contains("+10 %") and not es[2].contains("%%"),
		"en español: %s, %s, %s" % es)
	for path: String in ["res://ui/plant_board_menu.gd", "res://ui/plant_office_menu.gd"]:
		var code := FileAccess.get_file_as_string(path)
		check(not code.contains("d %%\""), "%s arma los porcentajes con FMT_PERCENT" % path.get_file())
	# Los deslizadores de Opciones: un "%d %%" fijo (también el de uno nuevo) se muestra según el idioma.
	TranslationServer.set_locale("en")
	for access_page: String in ["", "access"]:
		var menu := OptionsMenu.new()
		menu.page = access_page
		add_child(menu)
		var shown: Array[String] = []
		for label: Label in menu.find_children("*", "Label", true, false):
			if label.text.ends_with("%"):
				shown.append(label.text)
		check(not shown.is_empty() and shown.all(func(t: String) -> bool: return not t.contains(" %")),
			"en inglés los deslizadores de Opciones%s dicen \"100%%\" %s" % [" (Accesibilidad)" if access_page else "", shown])
		remove_child(menu)
		menu.free()
	TranslationServer.set_locale("es")
