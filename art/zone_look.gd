class_name ZoneLook
extends Resource
## Ambiente de una zona (docs/ESTILO.md 4, "Luz amable"): cielo, sol según la hora, luz
## ambiente, neblina de distancia, tono de la imagen y nubes. DayCycle lo aplica cada día y
## cada cuadro (el sol). Mañana dorada, mediodía neutro y tarde cálida; sombras frías.
## Sin ZoneLook, la zona usa la luz de antes (para pasar las zonas una por una).

@export_group("Cielo")
## Arriba, en el horizonte y bajo el horizonte, por clima (soleado, nublado, lluvia).
@export var sky_top: Array[Color] = [Color(0.29, 0.55, 0.86), Color(0.52, 0.6, 0.68), Color(0.4, 0.45, 0.52)]
@export var sky_horizon: Array[Color] = [Color(0.78, 0.86, 0.93), Color(0.75, 0.78, 0.82), Color(0.6, 0.63, 0.67)]
@export var ground_bottom := Color(0.32, 0.3, 0.28)
## Tamaño del sol en el cielo (grados) y cuánto brilla su halo.
@export var sun_angle := 1.6
@export var sun_curve := 0.08

@export_group("Sol")
## Color del sol: amanecer (6:00), media mañana (8:30), mediodía (11:00) y tarde (14:00).
@export var sun_colors: Array[Color] = [Color(1.0, 0.72, 0.45), Color(1.0, 0.86, 0.66), Color(1.0, 0.96, 0.9),
	Color(1.0, 0.84, 0.62)]
@export var sun_hours: Array[float] = [6.0, 8.5, 11.0, 14.0]
## Energía del sol por clima (soleado, nublado, lluvia).
@export var sun_energy: Array[float] = [1.25, 0.75, 0.45]

@export_group("Ambiente")
## Luz ambiente fría (las sombras se ven azuladas, el sol cálido).
@export var ambient_color := Color(0.62, 0.7, 0.86)
@export var ambient_energy := 0.55
@export var ambient_sky_contribution := 0.55
## Con lluvia el sol casi no da sombra: más luz ambiente (se multiplica por esto).
@export var ambient_rain_boost := 1.0

@export_group("Hora del día")
## Mañana dorada y tarde cálida: el horizonte, la parte de arriba del cielo y la luz ambiente se
## mezclan con estos colores al empezar la jornada (hasta dawn_end) y al final (desde dusk_start).
## Solo con sol; nublado, a la mitad; con lluvia, nada.
@export var dawn_horizon := Color(0.98, 0.84, 0.66)
@export var dawn_top := Color(0.45, 0.6, 0.82)
@export var dawn_ambient := Color(0.9, 0.8, 0.7)
@export var dawn_end := 8.5
@export var dusk_horizon := Color(0.97, 0.86, 0.72)
@export var dusk_ambient := Color(0.88, 0.8, 0.72)
@export var dusk_start := 12.5
@export var dusk_end := 14.0
@export var tonemap_mode := Environment.TONE_MAPPER_AGX
@export var exposure := 1.0
@export var white := 4.0
@export var saturation := 1.12
@export var contrast := 1.04
## Con lluvia (G7): el día se ve más oscuro y con más contraste (antes era una neblina lechosa casi tan clara
## como un día de sol) y con menos color.
@export var rain_exposure := 0.88
@export var rain_contrast := 1.1
@export var rain_saturation := 0.85

@export_group("Neblina")
## Neblina de distancia (siempre suave; más espesa con lluvia).
@export var fog_color := Color(0.74, 0.82, 0.9)
@export var fog_density := 0.006
@export var fog_rain_density := 0.018
@export var fog_sun_scatter := 0.15

@export_group("Nubes")
## Nubes bajas en el cielo (modelo de Kenney convertido): cuántas, a qué distancia y altura.
@export var clouds := 14
## Semilla de las nubes: cada zona tiene su cielo (con la misma, las mismas nubes salían en el
## mismo sitio en todas las zonas).
@export var cloud_seed := 0
@export var cloud_distance := Vector2(140.0, 230.0)
@export var cloud_height := Vector2(45.0, 85.0)
@export var cloud_scale := Vector2(14.0, 30.0)

@export_group("Noche (fuera de la jornada)")
@export var night_sky_top := Color(0.04, 0.07, 0.16)
@export var night_sky_horizon := Color(0.16, 0.2, 0.32)
@export var night_ambient := Color(0.3, 0.36, 0.55)
@export var moon_color := Color(0.62, 0.7, 0.95)
@export var moon_energy := 0.18


## Color del sol a una hora (entre los puntos de sun_hours).
func sun_color_at(hour: float) -> Color:
	if hour <= sun_hours[0]:
		return sun_colors[0]
	for i in range(1, sun_hours.size()):
		if hour <= sun_hours[i]:
			var t := (hour - sun_hours[i - 1]) / (sun_hours[i] - sun_hours[i - 1])
			return sun_colors[i - 1].lerp(sun_colors[i], t)
	return sun_colors[sun_colors.size() - 1]


## true fuera de la jornada (antes de las 5:30 o después de las 18:30): luz de noche.
static func is_night(hour: float) -> bool:
	return hour < 5.5 or hour > 18.5


## Cuánto pesan la mañana dorada (x) y la tarde cálida (y) a una hora (0 a 1).
func warmth_at(hour: float) -> Vector2:
	var dawn := clampf((dawn_end - hour) / maxf(dawn_end - 6.0, 0.01), 0.0, 1.0)
	var dusk := clampf((hour - dusk_start) / maxf(dusk_end - dusk_start, 0.01), 0.0, 1.0)
	return Vector2(dawn, dusk)

