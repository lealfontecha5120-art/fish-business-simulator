class_name AutoQuality
extends RefCounted
## Calidad gráfica automática la primera vez que se abre el juego (Fase 12, G1).
## 1. La tarjeta de video da por dónde empezar: integrada (o por software) → Baja; dedicada potente → Alta;
##    otra dedicada → Media.
## 2. Una prueba corta sobre el fondo del menú principal (la calle del barrio): 5 s con esa calidad; si no
##    sostiene la meta, 5 s con la de abajo (10 s como mucho). Nunca queda una calidad que no la sostenga:
##    si ni Baja la sostiene, queda Baja y, si va muy justa, también la escala 3D al 75 % con FSR 1.
## La meta lleva margen: el fondo del menú es más liviano que la plaza llena (unas 250 llamadas de dibujo
## contra 310), así que se pide un 25 % más que los 60 FPS de promedio y los 45 del 1 % más lento.
## En la Steam Deck no hay prueba: se pone su propio nivel (ver Settings.apply_steam_deck_preset).

## Meta del PC mínimo (calidad Media a 1080p): promedio y el 1 % más lento.
const TARGET_AVG_FPS := 60.0
const TARGET_LOW_FPS := 45.0
## Margen para el fondo del menú, que pesa menos que lo más cargado del juego.
const MARGIN := 1.25
## Por debajo de esto en Baja (FPS de promedio), también se baja la escala 3D.
const LOW_FLOOR_FPS := 40.0
## Segundos de cada medición y los del principio que no cuentan (la escena termina de acomodarse).
const PHASE_SECONDS := 5.0
const SETTLE_SECONDS := 0.5

## Nombres de tarjetas dedicadas con las que se empieza en Alta (en minúsculas).
const STRONG_GPUS: Array[String] = ["rtx", "rx 6", "rx 7", "rx 9", "arc a7", "radeon pro w6", "radeon pro w7"]
## Nombres que delatan una tarjeta integrada o un dibujo por software (si el tipo no lo dice). Las Vega
## integradas se reconocen aparte (ver _is_integrated_vega): las RX Vega 56 y 64 son dedicadas.
const INTEGRATED_GPUS: Array[String] = ["intel(r) uhd", "intel(r) hd", "intel uhd", "intel hd", "iris",
	"radeon(tm) graphics", "radeon graphics", "llvmpipe", "lavapipe", "swiftshader", "microsoft basic", "apple m"]
## Si la pantalla no deja pasar de su frecuencia (sincronización vertical que no se puede apagar), sostenerla
## cuenta: el promedio a un 95 % de la frecuencia y el 1 % más lento sobre el 75 % (45 a 60 Hz).
const DISPLAY_AVG_SHARE := 0.95
const DISPLAY_LOW_SHARE := 0.75

## Lo que se eligió la última vez (para el aviso): si también se bajó la escala 3D.
static var last_lower_scale := false


## Calidad con la que empieza la prueba, según la tarjeta de video.
static func suggested(device_type: int, adapter_name: String) -> int:
	var name := adapter_name.to_lower()
	if device_type in [RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU, RenderingDevice.DEVICE_TYPE_CPU,
			RenderingDevice.DEVICE_TYPE_VIRTUAL_GPU]:
		return Settings.Quality.LOW
	for n in INTEGRATED_GPUS:
		if name.contains(n):
			return Settings.Quality.LOW
	if _is_integrated_vega(name):
		return Settings.Quality.LOW
	for n in STRONG_GPUS:
		if name.contains(n):
			return Settings.Quality.HIGH
	return Settings.Quality.MEDIUM


## Las Vega integradas de los Ryzen ("Radeon Vega 8 Graphics", "Radeon RX Vega 10 Graphics": números de 1 a
## 11); las dedicadas son RX Vega 56 y 64, Vega Frontier y Radeon VII.
static func _is_integrated_vega(name: String) -> bool:
	if not name.contains("vega"):
		return false
	var re := RegEx.create_from_string("vega\\s*(\\d+)")
	var m := re.search(name)
	if m:
		return int(m.get_string(1)) <= 11
	return not (name.contains("frontier") or name.contains(" fe"))


## ¿Lo medido sostiene la meta (con el margen del fondo del menú)? Si la pantalla no dejó pasar de su
## frecuencia (`refresh_hz`, 0 si no se sabe) y esa frecuencia ya es la meta o más, sostenerla también cuenta.
static func sustains(avg_fps: float, low_fps: float, refresh_hz := 0.0) -> bool:
	if avg_fps >= TARGET_AVG_FPS * MARGIN and low_fps >= TARGET_LOW_FPS * MARGIN:
		return true
	return refresh_hz >= TARGET_AVG_FPS - 1.0 and refresh_hz < TARGET_AVG_FPS * MARGIN \
		and avg_fps >= refresh_hz * DISPLAY_AVG_SHARE and low_fps >= refresh_hz * DISPLAY_LOW_SHARE


## FPS de promedio y del 1 % más lento a partir de los tiempos de cada cuadro (ms).
static func fps_stats(frame_ms: Array) -> Dictionary:
	if frame_ms.is_empty():
		return {"avg": 0.0, "low": 0.0, "worst_ms": 0.0}
	var sorted := frame_ms.duplicate()
	sorted.sort()
	var total := 0.0
	for v: float in sorted:
		total += v
	# El 1 % más lento: el promedio de los cuadros más lentos (al menos uno), pasado a FPS.
	var count := maxi(1, int(ceil(sorted.size() * 0.01)))
	var slow := 0.0
	for i in count:
		slow += float(sorted[sorted.size() - 1 - i])
	slow /= count
	return {"avg": 1000.0 * sorted.size() / maxf(total, 0.001), "low": 1000.0 / maxf(slow, 0.001),
		"worst_ms": float(sorted.back())}


## Decide con lo medido en cada calidad probada ({calidad: {"avg", "low"}}), de arriba hacia abajo.
## Devuelve {"quality": calidad, "lower_scale": si además conviene bajar la escala 3D}.
static func decide(tested: Dictionary, refresh_hz := 0.0) -> Dictionary:
	var levels := tested.keys()
	levels.sort()
	levels.reverse()
	for q: int in levels:
		var r: Dictionary = tested[q]
		if sustains(r.avg, r.low, refresh_hz):
			return {"quality": q, "lower_scale": false}
	# Ninguna probada la sostiene: la de abajo de la última probada (como mucho, Baja).
	var lowest: int = levels.back() if not levels.is_empty() else Settings.Quality.LOW
	var pick := maxi(Settings.Quality.LOW, lowest - 1)
	var lower_scale := false
	if pick == Settings.Quality.LOW and tested.has(Settings.Quality.LOW):
		lower_scale = float(tested[Settings.Quality.LOW].avg) < LOW_FLOOR_FPS
	elif pick == Settings.Quality.LOW and lowest == Settings.Quality.LOW:
		lower_scale = true
	return {"quality": pick, "lower_scale": lower_scale}


## Hace la prueba sobre lo que se está dibujando (el fondo del menú principal) y deja la calidad
## elegida en las opciones. `progress` recibe (0..1) para mostrar el avance. Devuelve la calidad elegida.
static func run(tree: SceneTree, progress: Callable = Callable()) -> int:
	# Sin tope de FPS ni sincronización vertical mientras se mide (G1, ronda 1: con la sincronización
	# vertical de fábrica y una pantalla de 60 Hz nunca pasaba de 60 y quedaba Baja en casi cualquier PC).
	Settings.begin_measuring()
	var refresh := DisplayServer.screen_get_refresh_rate() if DisplayServer.get_name() != "headless" else 0.0
	var q := suggested(RenderingServer.get_video_adapter_type(), RenderingServer.get_video_adapter_name())
	var tested := {}
	for phase in 2:
		Settings.values["quality"] = q
		Settings.apply_world_quality()
		var frames: Array = []
		var start := Time.get_ticks_usec()
		var last := start
		while true:
			await tree.process_frame
			var now := Time.get_ticks_usec()
			var elapsed := (now - start) / 1000000.0
			if elapsed > SETTLE_SECONDS:
				frames.append((now - last) / 1000.0)
			last = now
			if progress.is_valid():
				progress.call(clampf((phase * PHASE_SECONDS + elapsed) / (2.0 * PHASE_SECONDS), 0.0, 1.0))
			if elapsed >= PHASE_SECONDS:
				break
		var stats := fps_stats(frames)
		tested[q] = stats
		if sustains(stats.avg, stats.low, refresh) or q == Settings.Quality.LOW:
			break
		q -= 1
	var choice := decide(tested, refresh)
	Settings.end_measuring()
	last_lower_scale = choice.lower_scale
	Settings.set_value("quality", choice.quality)
	if choice.lower_scale:
		Settings.set_value("render_scale", 0.75)
		Settings.set_value("upscaler", Settings.Upscaler.FSR1)
	Settings.set_value("auto_quality_done", true)
	if progress.is_valid():
		progress.call(1.0)
	return choice.quality
