class_name MenuBackdrop
extends Node3D
## Fondo del menú principal (Paso 7, docs/ESTILO.md, sección 5): la calle del barrio de verdad (sus casas,
## el kit de fachadas, los postes, los árboles y los cerros), con la luz de la media mañana, unas
## personas caminando por el andén, palomas y la cámara avanzando despacio por la calle.
## No es una partida: toma solo el piso, las casas y los adornos de la escena del barrio (sin
## jugador, clientes ni reglas) y no toca nada de GameState.

const ZONE_SCENE := "res://world/zones/barrio.tscn"
const LOOK := "res://art/looks/barrio.tres"
## Hora de la luz del fondo: media mañana dorada.
const HOUR := 8.25
## Recorrido de la cámara (va y vuelve) y su velocidad (metros por segundo).
const CAMERA_FROM := Vector3(9.0, 2.7, 1.0)
const CAMERA_TO := Vector3(3.0, 2.7, 1.0)
const CAMERA_SPEED := 0.35

var camera: Camera3D
var walkers: Array[Node3D] = []
var _t := 0.0
var _dir := 1.0


func _ready() -> void:
	var packed := load(ZONE_SCENE) as PackedScene
	if packed == null:
		return
	# La escena se arma sin entrar al árbol (su guion de calle no corre) y se le sacan las piezas.
	var source := packed.instantiate()
	var layout: Dictionary = source.get("street_layout") if source.get("street_layout") != null else {}
	var exclude: Array[Rect2] = []
	if source.get("facade_exclude") != null:
		exclude.assign(source.get("facade_exclude"))
	for part in ["Ground", "Buildings", "Decor"]:
		var node := source.get_node_or_null(part)
		if node:
			_clear_owner(node)
			source.remove_child(node)
			add_child(node)
	var truck := source.get_node_or_null("Wholesaler") as Node3D
	if truck and truck.get_node_or_null("Cargo"):
		_clear_owner(truck)
		source.remove_child(truck)
		truck.set_script(null)
		var hint := truck.get_node_or_null("Hint")
		if hint:
			hint.free()
		add_child(truck)
		TruckVisual.apply(truck)
	source.free()
	var kit := FacadeKit.new()
	kit.exclude = exclude
	kit.decorate(self)
	StreetProps.new().build(self, layout)
	BackdropKit.new().build(self, "barrio")
	StaticMerger.merge_greybox(self)
	ArtText.apply_tree(self)
	_light()
	_cart()
	_people()
	Birds.build(self, "barrio")
	camera = Camera3D.new()
	camera.fov = 62.0
	add_child(camera)
	camera.current = true
	_place_camera()


## Cielo, sol y ambiente del barrio a media mañana (el mismo DayCycle de las calles, con la hora
## y el clima fijos).
func _light() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env_node.environment = env
	add_child(env_node)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	add_child(sun)
	# La calidad elegida en Opciones (sombras, bordes y oclusión) también vale para el fondo.
	sun.add_to_group("sun")
	env_node.add_to_group("world_environment")
	var cycle := DayCycle.new()
	cycle.sun = sun
	cycle.world_environment = env_node
	cycle.look = load(LOOK) as ZoneLook
	cycle.fixed_hour = HOUR
	cycle.fixed_weather = 0
	add_child(cycle)
	Settings.apply_world_quality()


## La carretilla del pescadero parqueada junto al andén (solo el dibujo).
func _cart() -> void:
	var mb := MeshBuilder.new()
	CartVisual._cart(mb)
	var mi := mb.commit_to(self, "Cart")
	mi.position = Vector3(-2.5, 0.15, 4.6)
	mi.rotation.y = PI


## Personas caminando por los andenes, de un lado al otro, sin fin.
func _people() -> void:
	var styles := ["habitual", "turista", "regateador", "boda", "domiciliario", "habitual", "exigente"]
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in styles.size():
		var body := Node3D.new()
		body.name = "Walker%d" % i
		var north := i % 2 == 0
		body.position = Vector3(rng.randf_range(-30.0, 25.0), 0.15, -5.4 if north else 5.8)
		body.set_meta(&"speed", rng.randf_range(0.9, 1.3) * (1.0 if north else -1.0))
		add_child(body)
		NpcVisuals.build_person(body, NpcVisuals.Look.random(styles[i]))
		walkers.append(body)


func _process(delta: float) -> void:
	for body in walkers:
		body.position.x += float(body.get_meta(&"speed")) * delta
		if body.position.x > 34.0:
			body.position.x = -34.0
		elif body.position.x < -34.0:
			body.position.x = 34.0
	_t += delta * CAMERA_SPEED / CAMERA_FROM.distance_to(CAMERA_TO) * _dir
	if _t >= 1.0 or _t <= 0.0:
		_t = clampf(_t, 0.0, 1.0)
		_dir = -_dir
	_place_camera()


func _place_camera() -> void:
	if camera == null:
		return
	var s := smoothstep(0.0, 1.0, _t)
	camera.position = CAMERA_FROM.lerp(CAMERA_TO, s)
	# Desde la mitad de la calle, a lo largo de ella: la carretilla y las tiendas del andén del sur
	# quedan en el tercio derecho (el menú va a la izquierda).
	camera.look_at(camera.position + Vector3(-7.6, -1.6, 6.5), Vector3.UP)


## Las piezas que se sacan de la escena del barrio dejan de pertenecerle (si no, Godot avisa en
## el registro que el dueño no coincide).
static func _clear_owner(node: Node) -> void:
	node.owner = null
	for child in node.get_children():
		_clear_owner(child)
