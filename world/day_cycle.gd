class_name DayCycle
extends Node
## Mueve el sol según la hora y cambia el cielo según el clima (soleado, nublado,
## lluvia con gotas que siguen al jugador).

const SKY_TOP: Array[Color] = [Color(0.32, 0.58, 0.92), Color(0.55, 0.62, 0.7), Color(0.4, 0.45, 0.52)]
const SKY_HORIZON: Array[Color] = [Color(0.78, 0.87, 0.95), Color(0.76, 0.79, 0.83), Color(0.6, 0.63, 0.67)]
const SUN_ENERGY: Array[float] = [1.2, 0.7, 0.45]
const WARM_LIGHT := Color(1.0, 0.78, 0.55)
const NOON_LIGHT := Color(1.0, 0.97, 0.92)
const MAX_ELEVATION_DEGREES := 78.0

@export var sun: DirectionalLight3D
@export var world_environment: WorldEnvironment
## Nodo que sigue la lluvia (el jugador).
@export var follow: Node3D

var rain: CPUParticles3D
var _sky: ProceduralSkyMaterial


func _ready() -> void:
	# Copia propia del ambiente para no modificar el recurso compartido de la escena.
	world_environment.environment = world_environment.environment.duplicate(true)
	_sky = world_environment.environment.sky.sky_material as ProceduralSkyMaterial
	_build_rain()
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


## Aplica el clima de hoy (se llama al empezar cada día).
func apply_weather() -> void:
	var w := int(GameState.weather)
	if _sky:
		_sky.sky_top_color = SKY_TOP[w]
		_sky.sky_horizon_color = SKY_HORIZON[w]
		_sky.ground_horizon_color = SKY_HORIZON[w]
	var env := world_environment.environment
	env.fog_enabled = w == GameState.Weather.RAIN
	env.fog_light_color = Color(0.6, 0.63, 0.68)
	env.fog_density = 0.012
	rain.amount = 600 if int(Settings.get_value("quality")) == Settings.Quality.LOW else 1400
	rain.emitting = w == GameState.Weather.RAIN
	_update_sun()


func _process(_delta: float) -> void:
	_update_sun()
	if rain.emitting and follow:
		rain.global_position = follow.global_position + Vector3(0, 9, 0)


func _update_sun() -> void:
	if sun == null:
		return
	var hour := GameState.get_hour()
	var to_sun := sun_vector_for_hour(hour)
	sun.global_basis = Basis.looking_at(-to_sun, Vector3.UP)
	var height := clampf(to_sun.y / sin(deg_to_rad(MAX_ELEVATION_DEGREES)), 0.0, 1.0)
	sun.light_color = WARM_LIGHT.lerp(NOON_LIGHT, height)
	sun.light_energy = SUN_ENERGY[int(GameState.weather)] * lerpf(0.75, 1.0, height)


## Dirección hacia el sol: sale por el este (+X) a las 6:00, alto al mediodía
## y baja hacia el oeste (−X). Un poco hacia el sur (+Z) para que las fachadas tengan luz.
static func sun_vector_for_hour(hour: float) -> Vector3:
	var t := clampf((hour - 6.0) / 12.0, 0.0, 1.0)
	var elevation := deg_to_rad(maxf(8.0, MAX_ELEVATION_DEGREES * sin(PI * t)))
	var horizontal := Vector3(cos(PI * t), 0.0, 0.35).normalized()
	return (horizontal * cos(elevation) + Vector3.UP * sin(elevation)).normalized()
