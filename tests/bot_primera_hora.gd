extends "res://tests/bot_day.gd"
## Robot de la primera hora (Fase 12, Paso 2): un jugador NUEVO en su día 1 con la carretilla.
## A diferencia del robot de un día, tarda en todo como alguien que recién empieza: lee el aviso del
## comienzo, busca al mayorista y camina hasta allá, lee el menú, compra, vuelve, revisa los precios en
## la pizarra y después atiende más despacio (y tarda en darse cuenta de que llegó un cliente).
## Anota en qué segundo (tiempo real de juego desde las 6:00) llega el primer cliente a la fila y la
## primera venta, qué objetivos y avisos vio, y lo que dijeron los clientes que se fueron.
## Con "errores" se equivoca a propósito: pone un precio al doble, no compra hielo y no bota el pescado
## dañado, y deja que el primer cliente se canse de esperar; así se ve si el juego le explica qué pasó.
## Uso (rápido, sin ventana):
##   godot --headless --fixed-fps 60 --path . res://tests/bot_primera_hora.tscn -- [semilla] [errores]

const ORIENT_SECONDS := 12.0     ## leer el aviso del día y la guía, mirar alrededor
const SEARCH_SECONDS := 6.0      ## encontrar al mayorista (está detrás, cruzando la calle)
const MENU_READ_SECONDS := 8.0   ## leer un menú la primera vez
const NOTICE_SECONDS := 3.0      ## darse cuenta de que llegó un cliente
const NOVICE_HANDLING := 7.0     ## mover y preparar cada pescado (el robot de balance usa 4)

var mistakes := false
var _phase := "orient"
var _wait := ORIENT_SECONDS
var _t := 0.0
var first_queue := -1.0
var first_sale := -1.0
var _noticed_at := -1.0
var _ignored: Customer = null
var _objectives: Array = []      ## [segundo, texto] cada vez que cambia el objetivo
var _notices: Array = []         ## [segundo, texto] de los avisos del juego (GameState.notify)
var _said: Array = []            ## [segundo, clave] de lo que dicen los clientes al irse
var _last_objective := ""
var _said_by := {}


func _ready() -> void:
	var opts := PerfilJugador.parse_args(OS.get_cmdline_user_args())
	var args: Array[String] = opts["positional"]
	seed(int(args[0]) if args.size() > 0 else 1)
	mistakes = args.size() > 1 and args[1] == "errores"
	Settings.use_tool_defaults()
	GameState.game_active = false
	GameState.new_game()
	GameState.zone_id = "barrio"
	handling_seconds = NOVICE_HANDLING
	GameState.notify.connect(func(text: String) -> void: _notices.append([_t, text]))
	GameState.notify_important.connect(func(text: String) -> void: _notices.append([_t, "¡IMPORTANTE! " + text]))
	site = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	cart = site.cart
	board = site.board
	spawner = site.spawner
	player = site.player
	GameState.day_ended.connect(_on_day_ended)
	# Fase 17: con un perfil, sus tiempos (y su registro); "lectura" estira o acorta las esperas de leer.
	_setup_profile(opts, "1 (primera hora)")
	if not perfil.is_empty():
		_wait = ORIENT_SECONDS * _read()


func _process(delta: float) -> void:
	if not GameState.day_running or get_tree().paused:
		return
	_t += delta
	_watch()
	match _phase:
		"orient", "to_wholesaler", "buying", "back", "prices":
			_wait -= delta
			if _wait <= 0.0:
				_next_phase()
		"serve":
			_serve(delta)


func _next_phase() -> void:
	var wholesaler: Node3D = site.get_node("Wholesaler")
	var walk := wholesaler.global_position.distance_to(site.player_spawn) / player.walk_speed
	match _phase:
		"orient":
			_phase = "to_wholesaler"
			_wait = SEARCH_SECONDS * maxf(_read(), 0.5) + walk
		"to_wholesaler":
			_phase = "buying"
			_wait = MENU_READ_SECONDS * _read()
		"buying":
			# Compra como alguien nuevo: unos pescados de lo que más se vende y una bolsa de hielo.
			var weights := GameState.get_zone_species().map(func(s: FishSpecies) -> float: return s.demand_weight)
			for i in 6:
				cart.buy_fish(GameState.get_zone_species()[Economy.weighted_index(weights)])
			if not mistakes:
				cart.buy_ice()
			_phase = "back"
			_wait = walk
		"back":
			_phase = "prices"
			_wait = 2.0 + MENU_READ_SECONDS * _read()
		"prices":
			GameState.prices_reviewed = true
			GameState.mark_tutorial("prices")
			if mistakes:
				# Sube al doble el precio de lo que más tiene en la carretilla.
				var fish: Array = cart.get_fish()
				if not fish.is_empty():
					var id: String = fish[0].species.id
					GameState.set_sell_price(id, GameState.get_reference_price(id) * 2.0)
			_phase = "serve"


## Atiende como el robot de un día, pero tarda en darse cuenta de cada cliente nuevo. Con errores deja
## que el primer cliente se canse de esperar y no bota el pescado dañado.
func _serve(delta: float) -> void:
	var front := _target_customer()
	if front == null:
		_noticed_at = -1.0
	elif _noticed_at < 0.0:
		_noticed_at = _t
	if front and _t - _noticed_at < NOTICE_SECONDS * maxf(_read(), 0.5):
		return
	if mistakes and front and _ignored == null:
		_ignored = front
	if mistakes and is_instance_valid(_ignored) and front == _ignored:
		return
	super._process(delta)


func _restock() -> void:
	if mistakes:
		return  # no repone ni bota lo dañado: deja que el juego le explique
	super._restock()


func _watch() -> void:
	if first_queue < 0.0 and not spawner.queue.is_empty():
		first_queue = _t
	if first_sale < 0.0 and int(GameState.stats.get("fish_sold", 0)) > 0:
		first_sale = _t
	var objective: String = site.get_objective_text()
	if objective != _last_objective:
		_last_objective = objective
		_objectives.append([_t, objective])
	for c: Customer in spawner.customers:
		var key: String = c._say_key
		if key != "" and _said_by.get(c.get_instance_id(), "") != key:
			_said_by[c.get_instance_id()] = key
			_said.append([_t, key])


func _on_day_ended(summary: Dictionary) -> void:
	print("PRIMERA HORA %s: primer cliente en la fila a los %s s, primera venta a los %s s; atendidos %d, perdidos %d, caro %d, pescado malo %d" % [
		"con errores" if mistakes else "normal", _fmt(first_queue), _fmt(first_sale), summary.served, summary.lost,
		summary.too_expensive, summary.get("bad_fish", 0)])
	for o in _objectives.slice(0, 16):
		print("  OBJETIVO %5.0f s  %s" % [o[0], o[1]])
	for n in _notices.filter(func(n: Array) -> bool: return not mistakes or str(n[1]).begins_with("¡IMPORTANTE!")).slice(0, 16):
		print("  AVISO    %5.0f s  %s" % [n[0], n[1].replace("\n", " / ")])
	var keys := {}
	for s in _said:
		keys[s[1]] = int(keys.get(s[1], 0)) + 1
	for k in keys:
		print("  CLIENTE  %s × %d (%s)" % [k, keys[k], tr(k)])
	if registro:
		registro.add_menu_time(45.0 * maxf(_read(), 0.25))
		registro.write(PackedStringArray(["- Primera hora (el día 1 con la carretilla): primer cliente en la fila a los %s s de juego; atendidos %d, perdidos %d, \"muy caro\" %d, pescado malo %d." % [
			_fmt(first_queue), summary.served, summary.lost, summary.too_expensive, summary.get("bad_fish", 0)]]))
	get_tree().quit()


## Cuánto se demora leyendo (1 sin perfil; el del perfil si hay).
func _read() -> float:
	return float(perfil.get("lectura", 1.0)) if not perfil.is_empty() else 1.0


func _fmt(seconds: float) -> String:
	return "—" if seconds < 0.0 else "%.0f" % seconds
