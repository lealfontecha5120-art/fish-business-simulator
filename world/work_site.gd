class_name WorkSite
extends DaySite
## Escena de una zona de venta (barrio, plaza...): carretilla, clientes, eventos, clima,
## mayorista, precios, local en venta y pistas. El ciclo del día está en DaySite.

## Zona de esta escena (id de data/zones/*.tres).
@export var zone_id := "barrio"

@onready var cart: FishCart = $Cart
@onready var board: CuttingBoard = $Cart/CuttingBoard
@onready var spawner: CustomerSpawner = $CustomerSpawner
@onready var events: EventDirector = $EventDirector
@onready var day_cycle: DayCycle = $DayCycle
@onready var stress_test: StressTest = get_node_or_null("StressTest")

## Decoración de temporada: de dónde a dónde cruzan los banderines (z de las fachadas norte
## y sur), a qué altura se amarran y dónde van los secaderos de pescado (z).
@export var decor_span := Vector2(-7.0, 7.0)
@export var decor_height := 3.8
@export var decor_racks_z := 11.0
var season_decor: SeasonDecor

## Fase 11 (arte): las zonas ya terminadas usan el kit de fachadas y los objetos de la calle.
@export var art_kit := false
## Kit de arte propio de la zona (Paso 3): "plaza" (techo de zinc y puestos de lona), "giron",
## "floridablanca" o "noruega". Vacío = ninguno.
@export var zone_kit := ""
## Piezas del kit de la zona (para las pruebas).
var zone_kit_counts := {}
## Piezas de la profundidad (cerros, siluetas, marcas del piso).
var backdrop_counts := {}
var decor_counts := {}
## Postes, motos y árboles de la calle (ver StreetProps.build).
@export var street_layout := {}
## Zonas (x, z, ancho, fondo) tapadas por otras fachadas: el kit no pone nada ahí.
@export var facade_exclude: Array[Rect2] = []
## Piezas que agregaron el kit y la calle (las usan las pruebas).
var facade_counts := {}
var prop_counts := {}
## Palomas o gaviotas de la zona (Paso 6), o null.
var birds: Birds


func _ready() -> void:
	# La decoración va antes que super._ready(): ahí empieza el día y se pone la de la temporada.
	season_decor = SeasonDecor.new()
	season_decor.span = decor_span
	season_decor.height = decor_height
	season_decor.racks_z = decor_racks_z
	add_child(season_decor)
	super._ready()
	_replace_background_vendors()
	# Modelos nuevos (Fase 11): la carretilla en todas las zonas; el kit del barrio donde ya está.
	CartVisual.apply(cart)
	if art_kit:
		_build_art_kit()
	_build_zone_kit()
	# Desgaste de los pisos y frentes de la ferretería y del local en venta (G6): antes de unir los bloques (los lee).
	GroundWear.build(self, hash(zone_id))
	ShopFronts.decorate(self)
	StaticMerger.merge_greybox(self)
	_mark_photo_hidden_labels()
	# Ambiente (Paso 6): palomas (gaviotas en Noruega) que se espantan con la gente.
	birds = Birds.build(self, zone_id, player)
	if birds:
		birds.spawner = spawner
	# Gráficos avanzados (G8): la distancia de dibujo y la gente decorativa también para lo que se acaba de armar.
	Settings.apply_scene_parts(self)


func _build_art_kit() -> void:
	var kit := FacadeKit.new()
	kit.exclude = facade_exclude
	kit.decorate(self)
	facade_counts = kit.counts
	var props := StreetProps.new()
	var layout := street_layout.duplicate(true)
	layout["plants"] = layout.get("plants", []) + _door_plants()
	props.build(self, layout)
	prop_counts = props.counts
	var truck := get_node_or_null("Wholesaler")
	if truck and truck.get_node_or_null("Cargo"):
		TruckVisual.apply(truck)


func _build_zone_kit() -> void:
	if zone_kit == "" and not art_kit:
		return
	# Profundidad (Paso 5): cerros, siluetas de ciudad o montañas, y marcas del piso.
	var backdrop := BackdropKit.new()
	backdrop.build(self, zone_id)
	backdrop_counts = backdrop.counts
	if zone_kit == "":
		return
	# Puesto del mayorista propio (mostrador, cajas con pescado, báscula, toldo y tablero).
	var stall := get_node_or_null("Wholesaler") as Node3D
	if stall:
		StallVisual.apply(stall)
	# La ferretería, con el mismo puesto (tabla de cuchillos y nevera de icopor en vez del pescado).
	var tool_shop := get_node_or_null("ToolShop") as Node3D
	if tool_shop and tool_shop.get_node_or_null("Counter"):
		StallVisual.apply(tool_shop)
	var decor := DecorKit.new()
	for booth: Node3D in [stall, tool_shop]:
		if booth and booth.get_node_or_null("Awning"):
			var awning := booth.get_node("Awning") as GreyboxBlock
			decor.avoid.append(AABB(awning.global_position - Vector3(awning.size.x * 0.5 + 0.4, 0.4, awning.size.z * 0.5 + 0.4),
				awning.size + Vector3(0.8, 1.2, 0.8)))
	# Palmas entre los árboles: en las avenidas de Floridablanca y en el parque de Girón.
	decor.palm_every = {"floridablanca": 2, "giron": 3}.get(zone_id, 0)
	decor.decorate(self)
	decor_counts = decor.counts
	match zone_kit:
		"plaza":
			var kit := PlazaKit.new()
			kit.decorate(self)
			zone_kit_counts = kit.counts
		"giron":
			var kit := GironKit.new()
			kit.decorate(self)
			zone_kit_counts = kit.counts
		"noruega":
			var kit := NoruegaKit.new()
			kit.decorate(self)
			zone_kit_counts = kit.counts
		"floridablanca":
			var kit := FloridablancaKit.new()
			kit.decorate(self)
			zone_kit_counts = kit.counts


## Matas al lado de las puertas de la acera norte (en la sur camina la gente).
func _door_plants() -> Array:
	var out := []
	var buildings := get_node_or_null("Buildings")
	if buildings == null:
		return out
	var i := 0
	for child in buildings.get_children():
		var door := child as GreyboxBlock
		if door == null or not String(door.name).begins_with("DoorN"):
			continue
		var spot := Vector2(door.position.x + 0.85, door.position.z + 0.3)
		var hidden := false
		for r in facade_exclude:
			hidden = hidden or r.grow(0.4).has_point(spot)
		if not hidden and i % 2 == 0:
			out.append([spot.x, spot.y, i / 2])
		i += 1
	return out


## Los letreros de estado e indicaciones (no los letreros pintados de la calle) se ocultan
## en el modo foto, como los globos de las personas.
func _mark_photo_hidden_labels() -> void:
	for node in find_children("*", "Label3D", true, false):
		var parent := node.get_parent()
		if node.name in [&"StatusLabel", &"Hint", &"Status"] or parent is CuttingBoard or parent is TrashCan:
			node.add_to_group(NpcVisuals.BUBBLE_GROUP)
		if node.name == &"Hint":
			_bind_key_text(node as Label3D)


## Letrero con una marca {acción} (por ejemplo "{interact}: comprar"): muestra la tecla actual
## y se actualiza si el jugador cambia teclas o idioma.
func _bind_key_text(label: Label3D) -> void:
	var key := label.text
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var update := func() -> void:
		if is_instance_valid(label):
			label.text = Settings.key_text(tr(key))
	update.call()
	Settings.settings_changed.connect(update)
	label.tree_exiting.connect(func() -> void:
		if Settings.settings_changed.is_connected(update):
			Settings.settings_changed.disconnect(update))


## Los vendedores de fondo de la escena (cápsulas "...Vendor") se cambian por personas.
func _replace_background_vendors() -> void:
	for node in find_children("*Vendor", "MeshInstance3D", true, false):
		var old := node as MeshInstance3D
		var person := Node3D.new()
		person.name = old.name + "Person"
		old.get_parent().add_child(person)
		person.position = old.position - Vector3(0, 0.85, 0)
		person.rotation.y = PI if person.position.z < 3.0 else 0.0  # mirando al pasillo
		NpcVisuals.build_vendor(person)
		old.queue_free()


func _claim_location() -> void:
	GameState.activity = ""
	GameState.activity_mode = ""
	if GameState.zone_id != zone_id:
		# Escena abierta directamente (F6 o pruebas): se trabaja en esta zona.
		if not GameState.unlocked_zones.has(zone_id):
			GameState.unlocked_zones.append(zone_id)
		GameState.zone_id = zone_id


func is_current_location() -> bool:
	return not GameState.is_at_property() and GameState.zone_id == zone_id


func _create_menus() -> Dictionary:
	var wholesale := WholesaleMenu.new()
	wholesale.cart = cart
	return {"wholesale": wholesale, "prices": PriceMenu.new(), "property": PropertyMenu.new()}


func _prepare_day() -> void:
	spawner.clear_all()
	events.clear_all()
	var leftover := board.take_fish()
	if leftover:
		leftover.queue_free()
	cart.import_state(GameState.cart_state)
	cart.refresh_vehicle()


## El día en que el vecino ya prestó plata durante la jornada (Fase 18).
var _day_loan_day := -1

func _on_day_started() -> void:
	day_cycle.apply_weather()
	season_decor.refresh()


func _collect_day_end(summary: Dictionary) -> void:
	# Lo que quedó en la mano o en la tabla vuelve a la carretilla si cabe.
	var held := player.interactor.held_item
	if held:
		player.interactor.drop()
		if held is FishItem and not cart.store_fish(held):
			held.queue_free()
	var on_board := board.take_fish()
	if on_board and not cart.store_fish(on_board):
		on_board.queue_free()
	GameState.cart_state = cart.export_state()
	summary["leftover"] = cart.get_fish().size()
	# Fase 19 (jurado, jugador nuevo): cuánto vale lo que quedó, para que un día "en rojo" se entienda.
	summary["leftover_value"] = Economy.stock_value(cart.get_fish())


# --- Pistas -------------------------------------------------------------

## Pista de qué hacer ahora (tutorial suave).
func get_objective_text() -> String:
	return _objective()[0]


## Lo que hay que usar para cumplir el objetivo (la flecha dorada lo señala si el jugador se pierde).
func get_objective_target() -> Node3D:
	return _objective()[1]


## [texto del objetivo, objeto al que apunta (o null)].
func _objective() -> Array:
	for npc in events.npcs:
		if npc is Thief and (npc as Thief).stolen:
			return [tr("GOAL_CATCH_THIEF"), npc]
	var haggler := spawner.get_haggling_customer()
	if haggler:
		return [tr("GOAL_HAGGLE"), haggler]
	var held := player.interactor.held_item
	var order := spawner.get_front_order()
	var trash := get_node_or_null("TrashCan") as Node3D
	var wholesaler := get_node_or_null("Wholesaler") as Node3D
	if board.fish:
		if board.needs_work():
			return [tr("GOAL_WORK"), board]
		if order and board.fish.is_ready_for(order):
			return [tr("GOAL_TAKE_READY"), board]
	if held is FishItem:
		var fish := held as FishItem
		if fish.get_quality() == Economy.Quality.BAD:
			return [tr("GOAL_TRASH"), trash]
		if order and fish.is_ready_for(order):
			return [tr("GOAL_DELIVER"), spawner.get_front_customer()]
	if cart.get_fish().is_empty() and board.fish == null and not held is FishItem:
		# Solo el barrio tiene el camión del mayorista cruzando la calle; en las otras zonas es un puesto.
		return [tr("GOAL_BUY" if GameState.zone_id == "barrio" else "GOAL_BUY_STALL"), wholesaler]
	if not GameState.prices_reviewed:
		return [tr("GOAL_PRICES"), cart.get_node_or_null("PriceBoard")]
	for fish in cart.get_fish():
		if fish.get_quality() == Economy.Quality.BAD:
			return [tr("GOAL_TRASH"), trash]
	# Con un cliente esperando, primero su pedido; el hielo, entre cliente y cliente (revisión 3: el objetivo
	# del hielo tapaba lo que pedía el cliente y la flecha mandaba al mayorista mientras esperaba).
	if order:
		return [tr("GOAL_PUT_ON_BOARD") % order.get_text(self), cart]
	if cart.ice_level <= 0.0 and not cart.get_fish().is_empty():
		return [tr("GOAL_ICE"), wholesaler]
	return [tr("GOAL_WAIT"), null]


## Cada 0,3 s (con el objetivo): explica la primera vez que se daña un pescado (el hielo ya lo pide el
## objetivo, que dice por qué).
func _on_objective_tick() -> void:
	super._on_objective_tick()
	if cart.get_fish().any(func(f: FishItem) -> bool: return f.get_quality() == Economy.Quality.BAD):
		GameState.hint_once("spoiled")
	# Fase 18 (P-38): el segundo día, qué son la reputación, la energía y el ánimo de arriba a la derecha.
	if GameState.day == 2 and GameState.day_running:
		GameState.hint_once("stats")
	# Fase 19 (P-29): la primera vez que trabaja en una calle con más gente que el barrio, que se le pueden juntar los
	# clientes y que La Esperanza sirve para recuperarse (antes nadie lo decía y la reputación se hundía en la plaza).
	if GameState.day_running and GameState.zone_id != "barrio" and GameState.get_zone().region == "colombia":
		GameState.hint_once("busy_zone")
	_mark_wanted_fish()
	_check_day_loan()


## Fase 18 (tercera medición): si a media jornada no queda pescado que vender y la plata no alcanza ni para el más
## barato, el vecino presta en ese momento (antes no había nada que hacer hasta las 14:00: el préstamo llegaba de
## noche). Una vez por día y con al menos una hora por delante; se le devuelve con la mitad de cada venta.
func _check_day_loan() -> void:
	if not GameState.day_running or _day_loan_day == GameState.day \
			or GameState.get_hour() > GameState.balance.day_end_hour - 1.0 or GameState.money >= GameState.cheapest_fish_cost():
		return
	var held := player.interactor.held_item if player else null
	var sellable := func(f: FishItem) -> bool: return f != null and f.get_quality() != Economy.Quality.BAD
	if sellable.call(board.fish) or (held is FishItem and sellable.call(held)) or cart.get_fish().any(sellable):
		return
	_day_loan_day = GameState.day
	GameState.lend_from_neighbor(GameState.balance.rescue_loan)
	GameState.report(tr("HUD_RESCUE_LOAN_DAY") % GameState.format_money(GameState.balance.rescue_loan))


## Fase 18 (P-11): los pescados de la carretilla que sirven para el pedido de quien está primero en la fila llevan un
## borde dorado, mientras el jugador todavía no tiene uno en la mano ni en la tabla (antes había que apuntar uno por
## uno para saber cuál era: varios se parecen). El dañado no se marca.
func _mark_wanted_fish() -> void:
	var order := spawner.get_front_order() if GameState.day_running else null
	var front := spawner.get_front_customer() if order else null
	var min_quality: int = front.ctype.min_quality if front and front.ctype else Economy.Quality.REGULAR
	var held := player.interactor.held_item if player else null
	var busy := (board.fish != null and order != null and board.fish.is_compatible_with(order)) \
		or (held is FishItem and order != null and (held as FishItem).is_compatible_with(order))
	for fish in cart.get_fish():
		fish.set_highlight(order != null and not busy and fish.is_compatible_with(order)
			and fish.get_quality() != Economy.Quality.BAD and int(fish.get_quality()) <= min_quality)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("stress_test") and stress_test:
		toggle_stress_test()
	else:
		super._unhandled_input(event)


## Para las pruebas: ¿hay neblina (lluvia)?
func world_environment_fog() -> bool:
	var env := ($WorldEnvironment as WorldEnvironment).environment
	return env.fog_enabled


func toggle_stress_test() -> void:
	stress_test.toggle()
	if stress_test.active:
		hud.show_toast(tr("HUD_STRESS_ON") % stress_test.count, 3.0, false, true)
	else:
		hud.show_toast(tr("HUD_STRESS_OFF"), 2.0, false, true)
