class_name DayCycle
extends Node
## Mueve el sol según la hora y cambia el cielo según el clima (soleado, nublado,
## lluvia con gotas que siguen al jugador).
## Con un ambiente de zona (ZoneLook, art/looks/) la luz cambia con la hora: mañana dorada,
## mediodía neutro y tarde cálida; neblina de distancia, nubes y, fuera de la jornada, noche.

const SKY_TOP: Array[Color] = [Color(0.32, 0.58, 0.92), Color(0.55, 0.62, 0.7), Color(0.4, 0.45, 0.52)]
const SKY_HORIZON: Array[Color] = [Color(0.78, 0.87, 0.95), Color(0.76, 0.79, 0.83), Color(0.6, 0.63, 0.67)]
const SUN_ENERGY: Array[float] = [1.2, 0.7, 0.45]
const WARM_LIGHT := Color(1.0, 0.78, 0.55)
const NOON_LIGHT := Color(1.0, 0.97, 0.92)
const MAX_ELEVATION_DEGREES := 78.0
## Luz propia de las nubes de día (no se ven grises del lado de la sombra).
const CLOUD_GLOW := Color(0.42, 0.46, 0.52)
## Gotas de lluvia y salpicaduras en calidad Media (G3: las demás calidades las multiplican).
const RAIN_DROPS := 1400
const RAIN_SPLASHES := 110
const RAIN_SPLASHES_NEAR := 20

@export var sun: DirectionalLight3D
@export var world_environment: WorldEnvironment
## Nodo que sigue la lluvia (el jugador).
@export var follow: Node3D
## Ambiente de la zona (sin él, la luz de antes).
@export var look: ZoneLook

## Hora y clima fijos (el fondo del menú principal, que no tiene jornada): -1 = los del juego.
var fixed_hour := -1.0
var fixed_weather := -1

var rain: CPUParticles3D
## Salpicaduras de la lluvia en el piso alrededor del jugador (Paso 6).
var rain_splash: CPUParticles3D
## Salpicaduras cerca del jugador, sobre el piso donde está parado (el andén o las tablas del muelle
## quedan más altos que la calzada).
var rain_splash_near: CPUParticles3D
var clouds: MeshInstance3D
var _sky: ProceduralSkyMaterial
var _night := false
## G6: cada cuántos cuadros se mira el borde del andén bajo las salpicaduras cercanas, y si quedó parejo.
var _curb_check := 0
var _near_flat := true
## Minuto del día en que se puso el sol por última vez (G3): el sol se mueve de a un minuto de juego (un
## cuarto de grado, invisible), no en cada cuadro. Así el cielo, que se recalcula cada vez que el sol se
## mueve, no se recalcula en cada cuadro. -1 = ponerlo ya.
var _sun_minute := -1
## Fase 19 (P-64): hasta esta hora (sol bajo, sombras largas) el sol se mueve de a un cuarto de minuto de juego.
const LOW_SUN_UNTIL_HOUR := 7.25
const LOW_SUN_STEPS := 4
var _cloud_material: StandardMaterial3D


func _ready() -> void:
	# Copia propia del ambiente para no modificar el recurso compartido de la escena.
	world_environment.environment = world_environment.environment.duplicate(true)
	_sky = world_environment.environment.sky.sky_material as ProceduralSkyMaterial
	_build_rain()
	if look:
		# Settings lee esta marca: con ambiente de zona hay oclusión ambiental desde Media.
		world_environment.environment.set_meta(&"zone_look", true)
		_build_clouds()
	apply_weather()


func _build_rain() -> void:
	rain = CPUParticles3D.new()
	rain.emitting = false
	rain.local_coords = false
	rain.lifetime = 0.8
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(14, 0.5, 14)
	rain.direction = Vector3.DOWN
	rain.spread = 3.0
	rain.initial_velocity_min = 15.0
	rain.initial_velocity_max = 19.0
	var drop := BoxMesh.new()
	drop.size = Vector3(0.012, 0.4, 0.012)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.8, 0.85, 0.95, 0.45)
	drop.material = mat
	rain.mesh = drop
	add_child(rain)
	rain_splash = AmbientFx.rain_splash()
	add_child(rain_splash)
	rain_splash_near = AmbientFx.rain_splash()
	rain_splash_near.name = "RainSplashNear"
	rain_splash_near.emission_box_extents = Vector3(1.6, 0.0, 1.6)
	add_child(rain_splash_near)


## Nubes bajas alrededor de la zona: cúmulos de esferas blancas (estilo bajo en polígonos),
## en una sola malla que no proyecta sombra y no se empaña con la neblina.
func _build_clouds() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 404 + look.cloud_seed * 7919
	var mb := MeshBuilder.new()
	var white := Palette.color("cal_blanca")
	for i in look.clouds:
		var ang := TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / float(look.clouds)
		var dist := rng.randf_range(look.cloud_distance.x, look.cloud_distance.y)
		var size := rng.randf_range(look.cloud_scale.x, look.cloud_scale.y)
		var center := Vector3(cos(ang) * dist, rng.randf_range(look.cloud_height.x, look.cloud_height.y), sin(ang) * dist)
		var along := Vector3(-sin(ang), 0, cos(ang))
		var puffs := rng.randi_range(4, 7)
		for k in puffs:
			var t := (float(k) / float(puffs - 1) - 0.5) * 2.0
			var r := size * rng.randf_range(0.35, 0.55) * (1.0 - absf(t) * 0.45)
			var pos := center + along * t * size * 0.9 + Vector3(0, r * 0.35 + rng.randf_range(0.0, size * 0.12), rng.randf_range(-0.2, 0.2) * size)
			mb.add_sphere(r, pos, white, Vector3(1.0, 0.85, 1.0), 10, 5)
		# Base de la nube (más redonda: aplanada se veía como un platillo).
		mb.add_sphere(size * 0.7, center, white.darkened(0.05), Vector3(1.25, 0.45, 0.75), 12, 5)
	var holder := Node3D.new()
	holder.name = "Sky"
	add_child(holder)
	clouds = mb.commit_to(holder, "Clouds")
	clouds.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cloud_material = ArtMaterials.vertex(ArtMaterials.Kind.MATTE).duplicate() as StandardMaterial3D
	_cloud_material.disable_fog = true
	_cloud_material.roughness = 1.0
	_cloud_material.metallic_specular = 0.0
	# Un poco de luz propia: las nubes no se ven grises del lado de la sombra.
	_cloud_material.emission_enabled = true
	_cloud_material.emission = Color(0.42, 0.46, 0.52)
	clouds.material_override = _cloud_material


## Aplica el clima de hoy (se llama al empezar cada día).
func apply_weather() -> void:
	var w := _weather()
	var env := world_environment.environment
	if look:
		_apply_look(w)
	else:
		if _sky:
			_sky.sky_top_color = SKY_TOP[w]
			_sky.sky_horizon_color = SKY_HORIZON[w]
			_sky.ground_horizon_color = SKY_HORIZON[w]
		env.fog_enabled = w == GameState.Weather.RAIN
		env.fog_light_color = Color(0.6, 0.63, 0.68)
		env.fog_density = 0.012
	# Cuántas gotas y salpicaduras: las de Media, según la calidad (G3; en Baja, menos de la mitad).
	Settings.follow_quality(rain, RAIN_DROPS)
	Settings.follow_quality(rain_splash, RAIN_SPLASHES)
	Settings.follow_quality(rain_splash_near, RAIN_SPLASHES_NEAR)
	rain.emitting = w == GameState.Weather.RAIN
	rain_splash.emitting = rain.emitting
	rain_splash_near.emitting = false
	# Con lluvia hay más viento: los árboles, toldos y banderines se mueven más (Paso 6).
	ArtMaterials.set_wind(1.8 if w == GameState.Weather.RAIN else 1.0)
	# Y el piso se moja (G6): brilla más y salen charcos.
	ArtMaterials.set_wet(w == GameState.Weather.RAIN)
	_update_puddles.call_deferred(w == GameState.Weather.RAIN)
	_night = false
	_sun_minute = -1
	_update_sun()
	tint_backdrop()


func _apply_look(w: int) -> void:
	var env := world_environment.environment
	if _sky:
		_sky.sky_top_color = look.sky_top[w]
		_sky.sky_horizon_color = look.sky_horizon[w]
		_sky.ground_horizon_color = look.sky_horizon[w]
		_sky.ground_bottom_color = look.ground_bottom
		_sky.sun_angle_max = look.sun_angle * 10.0
		_sky.sun_curve = look.sun_curve
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = look.ambient_color
	env.ambient_light_energy = look.ambient_energy * (look.ambient_rain_boost if w == GameState.Weather.RAIN else 1.0)
	env.ambient_light_sky_contribution = look.ambient_sky_contribution
	_warmth = Vector2(-1, -1)
	env.tonemap_mode = look.tonemap_mode
	var rain := w == GameState.Weather.RAIN
	env.tonemap_exposure = look.exposure * (look.rain_exposure if rain else 1.0)
	env.tonemap_white = look.white
	env.adjustment_enabled = true
	env.adjustment_saturation = look.saturation * (look.rain_saturation if rain else 1.0)
	env.adjustment_contrast = look.contrast * (look.rain_contrast if rain else 1.0)
	# Neblina de distancia siempre (suave); más espesa con lluvia. El cielo no se empaña. Se puede apagar en
	# Gráficos avanzados (G8).
	env.fog_enabled = Settings.fog_on()
	env.fog_light_color = look.fog_color.lerp(look.sky_horizon[w], 0.5)
	env.fog_density = look.fog_rain_density if w == GameState.Weather.RAIN else look.fog_density
	env.fog_sun_scatter = look.fog_sun_scatter
	env.fog_sky_affect = 0.0
	# Brillo solo en lo que de verdad brilla (lámparas, pantallas).
	env.glow_hdr_threshold = 1.2
	env.glow_intensity = 0.5
	env.glow_bloom = 0.0
	tint_backdrop()
	if _cloud_material:
		# Un poco del color del horizonte: las nubes se ven lejos y no recortadas.
		_cloud_material.albedo_color = ([Color(1.0, 1.0, 1.0), Color(0.86, 0.88, 0.9), Color(0.56, 0.59, 0.64)][w] as Color).lerp(look.sky_horizon[w], 0.15)
		# Con lluvia las nubes son grises y no brillan (se veían más claras que el cielo).
		_cloud_material.emission = CLOUD_GLOW if w != GameState.Weather.RAIN else CLOUD_GLOW * 0.35


func _process(_delta: float) -> void:
	_update_sun()
	if rain.emitting and follow:
		rain.global_position = follow.global_position + Vector3(0, 9, 0)
		# Al nivel de la calzada (no a la altura de los pies: en el andén quedaban flotando).
		rain_splash.global_position = Vector3(follow.global_position.x, 0.045, follow.global_position.z)
		# Y unas pocas delante del jugador (donde mira: el andén con la carretilla, las tablas del
		# muelle), sobre ese piso si queda más alto que la calzada.
		var ahead := follow.global_position - follow.global_basis.z * 2.0
		var floor_y := _floor_at(ahead, follow)
		var near := floor_y > 0.05 and floor_y < 0.3  # pisos bajos (no la carretilla ni la gente)
		# G6: si la caja de las salpicaduras pasa por el borde del andén (el piso cambia de altura en alguna
		# esquina), unas quedaban en el aire sobre la calzada: entonces no salen. Se mira cada 4 cuadros.
		_curb_check -= 1
		if near and _curb_check <= 0:
			_curb_check = 4
			_near_flat = true
			var half := rain_splash_near.emission_box_extents
			for corner: Vector3 in [Vector3(half.x, 0, half.z), Vector3(-half.x, 0, half.z), Vector3(half.x, 0, -half.z),
					Vector3(-half.x, 0, -half.z)]:
				if absf(_floor_at(ahead + corner, follow) - floor_y) > 0.04:
					_near_flat = false
					break
		rain_splash_near.emitting = near and _near_flat
		if rain_splash_near.emitting:
			rain_splash_near.global_position = Vector3(ahead.x, floor_y + 0.02, ahead.z)


## Altura del piso en un punto (rayo hacia abajo), o -1 si no hay piso. `ignore` no cuenta (el jugador).
func _floor_at(point: Vector3, ignore: Node3D) -> float:
	var from := point + Vector3(0, 0.6, 0)
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3(0, -2.0, 0))
	if ignore is CollisionObject3D:
		query.exclude = [(ignore as CollisionObject3D).get_rid()]
	var hit := ignore.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else -1.0


func _update_sun() -> void:
	if sun == null:
		return
	var hour := _hour()
	# Fase 19 (P-64): con el sol bajo (al amanecer las sombras son largas) se mueve 4 veces por minuto de juego; el
	# resto del día, una (D-232: cada movimiento obliga a recalcular la luz del cielo). Antes, hacia las 6:30, la sombra
	# de un puesto saltaba unos 55 cm de una vez.
	var steps_per_minute := LOW_SUN_STEPS if hour < LOW_SUN_UNTIL_HOUR else 1
	var step := floori(hour * 60.0 * steps_per_minute)
	if step == _sun_minute:
		return
	_sun_minute = step
	hour = step / (60.0 * steps_per_minute)
	if look and ZoneLook.is_night(hour):
		_set_night(true)
		# Luna: luz fría y baja desde el este.
		sun.global_basis = Basis.looking_at(-Vector3(0.4, 0.75, 0.35).normalized(), Vector3.UP)
		sun.light_color = look.moon_color
		sun.light_energy = look.moon_energy
		return
	_set_night(false)
	var to_sun := sun_vector_for_hour(hour)
	sun.global_basis = Basis.looking_at(-to_sun, Vector3.UP)
	var height := clampf(to_sun.y / sin(deg_to_rad(MAX_ELEVATION_DEGREES)), 0.0, 1.0)
	if look:
		sun.light_color = look.sun_color_at(hour)
		sun.light_energy = look.sun_energy[_weather()] * lerpf(0.8, 1.0, height)
		_update_warmth(hour)
	else:
		sun.light_color = WARM_LIGHT.lerp(NOON_LIGHT, height)
		sun.light_energy = SUN_ENERGY[_weather()] * lerpf(0.75, 1.0, height)


## Mañana dorada y tarde cálida (revisión del Paso 2): el cielo y la luz ambiente cambian con la
## hora, no solo con el clima. Solo se toca el ambiente cuando cambia (no cada cuadro).
var _warmth := Vector2(-1, -1)


func _update_warmth(hour: float) -> void:
	var w := _weather()
	var strength := [1.0, 0.5, 0.0][clampi(w, 0, 2)] as float
	var warmth := (look.warmth_at(hour) * strength).snapped(Vector2(0.02, 0.02))
	if warmth == _warmth:
		return
	_warmth = warmth
	var env := world_environment.environment
	if _sky:
		_sky.sky_horizon_color = look.sky_horizon[w].lerp(look.dawn_horizon, warmth.x).lerp(look.dusk_horizon, warmth.y)
		_sky.ground_horizon_color = _sky.sky_horizon_color
		_sky.sky_top_color = look.sky_top[w].lerp(look.dawn_top, warmth.x)
	env.ambient_light_color = look.ambient_color.lerp(look.dawn_ambient, warmth.x).lerp(look.dusk_ambient, warmth.y)
	env.fog_light_color = look.fog_color.lerp(_sky.sky_horizon_color if _sky else look.sky_horizon[w], 0.5)
	tint_backdrop()


## Cielo y ambiente de noche (solo fuera de la jornada: menú y tráileres).
func _set_night(night: bool) -> void:
	if night == _night or look == null:
		return
	_night = night
	if not night:
		_apply_look(_weather())
		return
	var env := world_environment.environment
	if _sky:
		_sky.sky_top_color = look.night_sky_top
		_sky.sky_horizon_color = look.night_sky_horizon
		_sky.ground_horizon_color = look.night_sky_horizon
	env.ambient_light_color = look.night_ambient
	env.ambient_light_energy = look.ambient_energy * 0.5
	env.ambient_light_sky_contribution = 0.2
	env.fog_light_color = look.night_sky_horizon
	tint_backdrop()
	if _cloud_material:
		# De noche las nubes no brillan: quedan oscuras contra el cielo.
		_cloud_material.albedo_color = Color(0.25, 0.28, 0.38)
		_cloud_material.emission = CLOUD_GLOW * 0.12


## Brillo del color propio de los cerros de noche (el material no recibe la luz de la luna).
const NIGHT_BACKDROP_LIGHT := 0.1
## Cuánto del color del cenit lleva la bruma de los cerros (el cielo detrás de las crestas).
const BACKDROP_SKY_MIX := 0.5


## Los cerros del fondo (BackdropKit) toman el color de la neblina de esta hora y clima: con lluvia
## casi se pierden, al amanecer quedan tibios y de noche oscuros.
## Charcos con lluvia (G6): manchas planas, oscuras y brillantes (reflejan el cielo) sobre el piso bajo
## (calzada, andén, plaza), cerca de donde está el jugador, solo donde el piso es parejo (no cuelgan del borde
## del andén). Siempre en los mismos lugares para la misma zona. Es solo dibujo.
const PUDDLES := 14
var _puddles: MeshInstance3D
## Cada pedido de charcos tiene su número: si llega otro mientras se espera, el viejo no hace nada.
var _puddle_request := 0


func _update_puddles(raining: bool) -> void:
	if _puddles and is_instance_valid(_puddles):
		_puddles.queue_free()
	_puddles = null
	if not raining or follow == null or not is_inside_tree():
		return
	# Se buscan los pisos con rayos: se espera a que los choques de la escena ya estén puestos.
	_puddle_request += 1
	var request := _puddle_request
	for i in 2:
		await get_tree().physics_frame
	if request != _puddle_request or not is_inside_tree() or follow == null or not follow.is_inside_tree() \
			or _weather() != GameState.Weather.RAIN:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	var mb := MeshBuilder.new()
	var origin := follow.global_position
	var placed := 0
	for i in PUDDLES * 4:
		if placed >= PUDDLES:
			break
		var p := origin + Vector3(rng.randf_range(-16.0, 16.0), 0.0, rng.randf_range(-9.0, 9.0))
		var size := Vector2(rng.randf_range(0.5, 1.4), rng.randf_range(0.35, 0.9))
		var y := _floor_at(p, follow)
		if y < -0.05 or y > 0.3:
			continue
		var flat := true
		for corner: Vector3 in [Vector3(size.x, 0, 0), Vector3(-size.x, 0, 0), Vector3(0, 0, size.y), Vector3(0, 0, -size.y)]:
			if absf(_floor_at(p + corner * 0.5, follow) - y) > 0.01:
				flat = false
				break
		if not flat:
			continue
		mb.add_sphere(1.0, Vector3(p.x, y + 0.004, p.z), Color(0.16, 0.19, 0.23),
			Vector3(size.x * 0.5, 0.002, size.y * 0.5), 14, 3)
		placed += 1
	if mb.is_empty():
		return
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.04
	m.metallic_specular = 0.9
	# El ciclo del día no es un nodo 3D: la malla, hija suya, queda en las coordenadas del mundo.
	_puddles = MeshInstance3D.new()
	_puddles.name = "Puddles"
	_puddles.mesh = mb.commit(m)
	_puddles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_puddles)


func _exit_tree() -> void:
	# Al salir de la zona (a un interior, al menú) nada queda mojado.
	ArtMaterials.set_wet(false)


func tint_backdrop() -> void:
	var far := get_parent().get_node_or_null("Backdrop/Far") as GeometryInstance3D
	if far == null or not far.material_override is ShaderMaterial:
		return
	var mat := far.material_override as ShaderMaterial
	var rain := int(GameState.weather) == GameState.Weather.RAIN
	var haze := world_environment.environment.fog_light_color
	if _sky:
		# Hacia el color del cielo a la altura de las crestas (el horizonte con algo del cenit): así
		# los cerros se funden con el cielo que tienen detrás, de día, con lluvia y de noche (la
		# neblina es más clara que ese cielo y los dejaba como una franja blanquecina).
		haze = _sky.sky_horizon_color.lerp(_sky.sky_top_color, BACKDROP_SKY_MIX)
	mat.set_shader_parameter("haze_color", haze)
	# De noche apenas se ven: siluetas un poco más oscuras que el horizonte (no brillan).
	mat.set_shader_parameter("light", NIGHT_BACKDROP_LIGHT if _night else 1.0)
	mat.set_shader_parameter("night", 1.0 if _night else 0.0)
	mat.set_shader_parameter("haze_extra", 0.3 if rain else 0.0)


## Dirección hacia el sol: sale por el este (+X) a las 6:00, alto al mediodía
## y baja hacia el oeste (−X). Un poco hacia el sur (+Z) para que las fachadas tengan luz.
static func sun_vector_for_hour(hour: float) -> Vector3:
	var t := clampf((hour - 6.0) / 12.0, 0.0, 1.0)
	var elevation := deg_to_rad(maxf(8.0, MAX_ELEVATION_DEGREES * sin(PI * t)))
	var horizontal := Vector3(cos(PI * t), 0.0, 0.35).normalized()
	return (horizontal * cos(elevation) + Vector3.UP * sin(elevation)).normalized()


func _hour() -> float:
	return fixed_hour if fixed_hour >= 0.0 else GameState.get_hour()


func _weather() -> int:
	return fixed_weather if fixed_weather >= 0 else int(GameState.weather)

