extends Node
## Sonido del juego (autoload "Audio"): efectos, ambiente de cada lugar y música.
## Los sonidos son originales, generados con tools/audio/generar_sonidos.py.
## Buses (Fase 12, Paso 4): Master → Music (música), SFX (efectos), Ambience (ambiente y lluvia) y UI
## (botones). El volumen sale de Settings: "Efectos y ambiente" mueve SFX, Ambience y UI.
## Los efectos que se repiten tienen 2 a 4 variaciones (chop.ogg, chop_2.ogg...): se elige una al azar,
## sin repetir la misma dos veces seguidas, y además el tono varía un poco.

const SFX_DIR := "res://audio/sfx/"
## Efectos cuyas tomas tienen la misma nota (solo cambia el timbre): con un tono pedido también se turnan.
const TUNED: Array[String] = ["step"]
## Subtítulos de los sonidos importantes (Opciones, Fase 12 Paso 8): los que avisan de algo que puede
## pasar fuera de la vista (el teléfono, el silbido del ladrón, un cliente que se va molesto, una
## multa) y la fanfarria de los logros. Los de cada venta o cada paso no llevan: serían demasiados.
const CAPTIONS := {
	"phone": "CAPTION_PHONE",
	"whistle": "CAPTION_WHISTLE",
	"angry": "CAPTION_ANGRY",
	"fine": "CAPTION_FINE",
	"fanfare": "CAPTION_FANFARE",
	"ship_horn": "CAPTION_SHIP",
}

## Un sonido con subtítulo sonó y los subtítulos están encendidos (el HUD lo muestra abajo).
signal captioned(text: String)
## Sonó un efecto: la ruta del archivo (la variación elegida). Fase 21: el registro de los jugadores sintéticos
## cuenta cuántas veces suena el mismo archivo por minuto (meta: 6 o menos).
## `pitch` es el tono pedido (sin el azar): el que sube a propósito con cada paso no es el mismo sonido.
signal sound_played(path: String, pitch: float)
const MUSIC := {
	"cumbia": "res://audio/music/cumbia.ogg", "cumbia_b": "res://audio/music/cumbia_b.ogg",
	"plaza": "res://audio/music/plaza.ogg", "colonial": "res://audio/music/colonial.ogg",
	"ciudad": "res://audio/music/ciudad.ogg",
	"feria": "res://audio/music/feria.ogg", "semana_santa": "res://audio/music/semana_santa.ogg",
	"feria_b": "res://audio/music/feria_b.ogg", "semana_santa_b": "res://audio/music/semana_santa_b.ogg",
	"nordic": "res://audio/music/nordic.ogg", "nordic_b": "res://audio/music/nordic_b.ogg",
	"resumen": "res://audio/music/resumen.ogg",
}
## Música de cada zona: dos piezas que se turnan por día (el local, la pescadería y la casa usan la de
## su zona). En la Feria y en Semana Santa se turnan las dos de la temporada (Fase 21, P-33).
const ZONE_MUSIC := {"barrio": ["cumbia", "cumbia_b"], "plaza": ["plaza", "cumbia"], "giron": ["colonial", "cumbia_b"],
	"floridablanca": ["ciudad", "cumbia"], "noruega": ["nordic", "nordic_b"]}
const AMBIENCE := {
	"street": "res://audio/ambience/street.ogg", "market": "res://audio/ambience/market.ogg",
	"harbor": "res://audio/ambience/harbor.ogg", "shop": "res://audio/ambience/shop.ogg",
	"city": "res://audio/ambience/city.ogg", "colonial": "res://audio/ambience/colonial.ogg",
}
const RAIN := "res://audio/ambience/rain.ogg"
## Ambiente de la calle de cada zona.
const ZONE_AMBIENCE := {"barrio": "street", "plaza": "market", "giron": "colonial", "floridablanca": "city", "noruega": "harbor"}
const POOL_SIZE := 12
const BUSES: Array[String] = ["Music", "SFX", "Ambience", "UI"]
## Cuánto baja la música en los momentos importantes (celebraciones) y por cuánto tiempo.
const DUCK_DB := -10.0
const DUCK_SECONDS := 2.5
## Volumen del ambiente respecto a los efectos.
const AMBIENCE_DB := -10.0
## Cuánto sube cada grabación real que quedó más baja que su sintetizado (lo escribe el generador de sonidos).
const RECORDING_GAIN := preload("res://audio/volumen_grabaciones.gd")
const MUSIC_DB := -6.0
## Cuánto sube o baja cada pieza para que todas suenen a −20 LUFS (Fase 21, P-32: iban de −23,1 a −18,1). Lo mide
## tools/audio/medir_audio.py: "LUFS que se oyen" = los del archivo más esta ganancia.
const MUSIC_GAIN_DB := {
	"ciudad": 0.9, "colonial": -0.3, "cumbia": 0.0, "cumbia_b": 0.2, "feria": 0.1, "nordic": -1.9, "nordic_b": -1.7,
	"plaza": -0.8, "resumen": 3.1, "semana_santa": 0.6, "feria_b": 0.0, "semana_santa_b": 3.6,
}

## Últimos sonidos reproducidos (para las pruebas).
var played: Array[String] = []
var current_music := ""
var current_ambience := ""
var _pool: Array[AudioStreamPlayer] = []
var _cache := {}
var _last_time := {}
var _music: AudioStreamPlayer
## Segundo reproductor de música: al turnar las piezas, la que entra sube mientras la otra baja (revisión 3:
## sin fundido, la música se cortaba en seco y quedaba 60 ms en silencio en cada cambio de pieza).
var _music_b: AudioStreamPlayer
var _crossfade: Tween
var _ambience: AudioStreamPlayer
## Lluvia encima del ambiente cuando llueve en la calle.
var _rain: AudioStreamPlayer
var raining := false
## Variaciones de cada efecto (rutas que existen) y la última que sonó de cada uno.
var _variants := {}
var _last_variant := {}
var _bags := {}
## Fase 21: los escalones de tono que faltan por sonar en esta vuelta, por efecto.
var _step_bags := {}
## Última ruta que sonó (para las pruebas).
var last_path := ""
## Efecto del bus de música que la baja en los momentos importantes.
var _duck: AudioEffectAmplify
var _duck_tween: Tween
var _rain_tween: Tween
## Música de hoy: las piezas se turnan al terminar cada vuelta (revisión 2: con una sola pieza por día,
## la misma sonaba unas 15 veces seguidas). Con una sola pieza (el resumen), se repite con el mismo fundido cruzado
## consigo misma (Fase 21, P-32: al dar la vuelta en seco, Semana Santa saltaba de casi silencio a fuerte).
var music_list: Array[String] = []
var _music_index := 0
## Segundos que dura el fundido cruzado al pasar de una pieza a la otra.
const MUSIC_CROSSFADE := 2.0
## Volumen del ambiente que suena (más bajo adentro: en el local en obra y la casa se oye la calle apagada).
var _ambience_db := AMBIENCE_DB
## Cuánto más bajo se oye la calle desde adentro.
const INDOOR_AMBIENCE_DB := -9.0
## Sin pantalla (pruebas automáticas y robot) solo se anota qué sonaría, sin reproducir.
var silent := DisplayServer.get_name() == "headless"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_buses()
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	_music.volume_db = MUSIC_DB
	add_child(_music)
	_music_b = AudioStreamPlayer.new()
	_music_b.bus = "Music"
	_music_b.volume_db = -40.0
	add_child(_music_b)
	for player in [_music, _music_b]:
		player.finished.connect(_on_music_finished.bind(player))
	_ambience = AudioStreamPlayer.new()
	_ambience.bus = "Ambience"
	_ambience.volume_db = AMBIENCE_DB
	add_child(_ambience)
	_rain = AudioStreamPlayer.new()
	_rain.bus = "Ambience"
	_rain.volume_db = -40.0
	add_child(_rain)
	Settings.settings_changed.connect(apply_volumes)
	apply_volumes()
	# Un día en manos del jefe de planta pasa con el resumen abierto: no suena como uno jugado (Fase 15).
	GameState.day_started.connect(func(_d: int) -> void:
		if not GameState.is_delegating():
			play("day_start", -4.0, 0.0))
	GameState.day_ended.connect(func(_s: Dictionary) -> void:
		play("day_end", -4.0, 0.0)
		# El resumen del día tiene su música tranquila (cierre del día).
		play_music("resumen"))
	GameState.goal_completed.connect(func(_g: GoalData, _a: bool) -> void: celebrate())
	GameState.zone_unlocked.connect(func(_z: String) -> void: celebrate())
	GameState.tool_bought.connect(func(_t: ToolData) -> void: play("coins"))
	get_tree().node_added.connect(_on_node_added)


func _exit_tree() -> void:
	# Suelta los sonidos al cerrar el juego (evita avisos de recursos sin liberar).
	for p in _pool + [_music, _music_b, _ambience, _rain]:
		if p:
			p.stop()
			p.stream = null
	_cache.clear()


func _ensure_buses() -> void:
	for bus_name in BUSES:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var index := AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, bus_name)
			AudioServer.set_bus_send(index, "Master")
	var music := AudioServer.get_bus_index("Music")
	for i in AudioServer.get_bus_effect_count(music):
		if AudioServer.get_bus_effect(music, i) is AudioEffectAmplify:
			_duck = AudioServer.get_bus_effect(music, i)
	if _duck == null:
		_duck = AudioEffectAmplify.new()
		AudioServer.add_bus_effect(music, _duck)


func apply_volumes() -> void:
	_set_bus_volume("Master", float(Settings.get_value("volume_master")))
	_set_bus_volume("Music", float(Settings.get_value("volume_music")))
	for bus_name in ["SFX", "Ambience", "UI"]:
		_set_bus_volume(bus_name, float(Settings.get_value("volume_sfx")))


## Baja la música un momento (celebraciones: primera venta, misiones, logros, zonas nuevas) para que
## se oiga lo importante, y la vuelve a subir.
func duck(seconds := DUCK_SECONDS, depth_db := DUCK_DB) -> void:
	if _duck == null or not is_inside_tree():
		return
	if _duck_tween:
		_duck_tween.kill()
	_duck_tween = create_tween()
	_duck_tween.tween_property(_duck, "volume_db", depth_db, 0.15)
	_duck_tween.tween_interval(seconds)
	_duck_tween.tween_property(_duck, "volume_db", 0.0, 0.8)


## Fanfarria con la música bajita.
func celebrate() -> void:
	duck()
	play("fanfare", -3.0, 0.0, 0.5)


func _set_bus_volume(bus_name: String, linear: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index == -1:
		return
	AudioServer.set_bus_mute(index, linear <= 0.001)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(linear, 0.001)))


func _load(path: String) -> AudioStream:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]


## Reproduce un efecto (nombre del archivo en audio/sfx sin extensión). Varía un poco el tono
## para que no suene repetido y no lo repite si se pidió hace menos de `min_interval` segundos.
## `pitch` sube o baja el tono base (por ejemplo, cada acierto del minijuego un poco más agudo).
## `caption` (Fase 22, P-60): el subtítulo de esta vez, si el sonido avisa de algo distinto según quién lo pide (el
## teléfono suena para un domicilio, un restaurante, un matrimonio o la influenciadora).
func play(sound: String, volume_db := 0.0, pitch_jitter := 0.06, min_interval := 0.05, pitch := 1.0, bus := "SFX", caption := "") -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last_time.get(sound, -10.0)) < min_interval:
		return
	_last_time[sound] = now
	# Si se pide un tono (el que sube con cada paso o cada acierto), siempre la misma toma: con otra
	# variación el tono que sube se perdería. Las tomas de TUNED tienen todas la misma nota (Fase 21): se turnan igual.
	var path: String = _pick_variant(sound) if is_equal_approx(pitch, 1.0) or TUNED.has(sound) else variants_of(sound)[0]
	var stream := _load(path)
	if stream == null:
		return
	# Fase 21 (aspecto 6): el tono no varía al azar sino en tres escalones (abajo, igual, arriba, del tamaño de
	# `pitch_jitter`) que se turnan como las tomas, más un poquito al azar: con herramientas rápidas, escamar sonaba
	# 45 veces por minuto y cada una de sus 5 tomas, igual, 9 veces. Los que piden su tono no cambian.
	if pitch_jitter >= 0.03 and is_equal_approx(pitch, 1.0) and not TUNED.has(sound):
		pitch *= 1.0 + _pick_step(sound) * pitch_jitter
		pitch_jitter = 0.01
	last_path = path
	sound_played.emit(path, pitch)
	played.append(sound)
	if played.size() > 50:
		played.remove_at(0)
	var caption_key: String = caption if caption != "" else str(CAPTIONS.get(sound, ""))
	if caption_key != "" and bool(Settings.get_value("subtitles")):
		captioned.emit(tr(caption_key))
	if silent:
		return
	var player: AudioStreamPlayer = null
	for p in _pool:
		if not p.playing:
			player = p
			break
	if player == null:
		player = _pool[0]
		_pool.push_back(_pool.pop_front())
	player.stream = stream
	player.bus = bus
	# Las grabaciones reales que quedaron más bajas por el tope de pico suben lo que les falta (sin pasar de 0 dB).
	player.volume_db = minf(volume_db + float(RECORDING_GAIN.GAIN_DB.get(sound, 0.0)), maxf(volume_db, 0.0))
	player.pitch_scale = pitch * (1.0 + randf_range(-pitch_jitter, pitch_jitter))
	player.play()


## Rutas de las variaciones de un efecto (sonido.ogg, sonido_2.ogg... hasta _8): las que existen.
func variants_of(sound: String) -> Array:
	if not _variants.has(sound):
		var paths := [SFX_DIR + sound + ".ogg"]
		for i in range(2, 9):
			var p := SFX_DIR + "%s_%d.ogg" % [sound, i]
			if ResourceLoader.exists(p):
				paths.append(p)
		_variants[sound] = paths
	return _variants[sound]


## Una variación al azar de las que no han sonado en esta vuelta: suenan todas antes de que se repita una
## (Fase 21: al azar sin más, una de tres sonaba hasta 10 veces por minuto y otra 5), y la primera de la vuelta
## nueva nunca es la última que sonó.
func _pick_variant(sound: String) -> String:
	var paths := variants_of(sound)
	if paths.size() == 1:
		return paths[0]
	var bag: Array = _bags.get(sound, [])
	if bag.is_empty():
		bag = paths.duplicate()
		bag.shuffle()
		if bag[0] == _last_variant.get(sound, ""):
			bag.push_back(bag.pop_front())
	var path: String = bag.pop_front()
	_bags[sound] = bag
	_last_variant[sound] = path
	return path


## El escalón de tono de esta vez (de -1 a 1 en cinco pasos), turnado como las tomas: todos antes de repetir uno.
## Fase 21 (D-361): cinco y no tres: con 6 s por pescado y las mejores herramientas, escamar todavía repetía cada
## sonido 8 veces por minuto.
func _pick_step(sound: String) -> float:
	var bag: Array = _step_bags.get(sound, [])
	if bag.is_empty():
		bag = [-1.0, -0.5, 0.0, 0.5, 1.0]
		bag.shuffle()
	var step: float = bag.pop_front()
	_step_bags[sound] = bag
	return step


## Cambia la música (con un fundido corto). "" la apaga.
func play_music(track: String) -> void:
	play_music_list([track] if track != "" else [])


## Pone una lista de piezas que se turnan (una sola: se repite). Si ya suena la primera, sigue sonando.
func play_music_list(tracks: Array) -> void:
	music_list.assign(tracks)
	_music_index = 0
	var first: String = music_list[0] if not music_list.is_empty() else ""
	var stream := _load(MUSIC.get(first, "")) if first != "" else null
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	if first == current_music:
		return
	current_music = first
	_stop_crossfade()
	_switch(_music, MUSIC.get(first, ""), music_db(first), false)


## Volumen de una pieza: el de la música más su ganancia para que todas suenen igual de fuerte.
func music_db(track: String) -> float:
	return MUSIC_DB + float(MUSIC_GAIN_DB.get(track, 0.0))


## La siguiente pieza (o la misma, si hay una sola) empieza un poco antes de que termine la que suena: una sube
## mientras la otra baja (fundido cruzado). Sin fundido, el final de la pieza se cortaba en seco.
func _process(_delta: float) -> void:
	if music_list.is_empty() or silent or (_crossfade and _crossfade.is_running()) or not _music.playing \
			or _music.stream == null:
		return
	if _music.stream.get_length() - _music.get_playback_position() <= MUSIC_CROSSFADE:
		next_piece()


## Pasa a la siguiente pieza de la lista con un fundido cruzado.
func next_piece() -> void:
	if music_list.is_empty():
		return
	_music_index = (_music_index + 1) % music_list.size()
	current_music = music_list[_music_index]
	var stream := _load(MUSIC.get(current_music, ""))
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	if silent or stream == null or not is_inside_tree():
		return
	_stop_crossfade()
	var outgoing := _music
	_music = _music_b
	_music_b = outgoing
	_music.stream = stream
	_music.volume_db = -30.0
	_music.play()
	_crossfade = create_tween().set_parallel()
	_crossfade.tween_property(_music, "volume_db", music_db(current_music), MUSIC_CROSSFADE)
	_crossfade.tween_property(outgoing, "volume_db", -40.0, MUSIC_CROSSFADE)
	_crossfade.chain().tween_callback(outgoing.stop)


## Corta un fundido cruzado a medias (al cambiar la música del día): la pieza que salía se apaga.
func _stop_crossfade() -> void:
	if _crossfade and _crossfade.is_valid():
		_crossfade.kill()
	_crossfade = null
	if not silent and _music_b.playing:
		var tween := create_tween()
		tween.tween_property(_music_b, "volume_db", -40.0, 0.3)
		tween.tween_callback(_music_b.stop)


## Si una pieza termina sin que haya empezado la siguiente (por ejemplo, una pieza más corta que el fundido),
## sigue la otra de la lista.
func _on_music_finished(player: AudioStreamPlayer) -> void:
	if player == _music and not music_list.is_empty():
		next_piece()


func play_ambience(ambience: String, volume_db := AMBIENCE_DB) -> void:
	if ambience == current_ambience and is_equal_approx(volume_db, _ambience_db):
		return
	current_ambience = ambience
	_ambience_db = volume_db
	_switch(_ambience, AMBIENCE.get(ambience, ""), volume_db)


func _switch(player: AudioStreamPlayer, path: String, target_db: float, loop := true) -> void:
	var stream := _load(path) if path != "" else null
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = loop
	if not is_inside_tree() or silent:
		return
	var tween := create_tween()
	if player.playing:
		tween.tween_property(player, "volume_db", -40.0, 0.6)
	tween.tween_callback(func() -> void:
		player.stop()
		player.stream = stream
		player.volume_db = -40.0
		if stream:
			player.play())
	if stream:
		tween.tween_property(player, "volume_db", target_db, 0.8)


## Música y ambiente del lugar de hoy (lo llama cada escena al empezar el día).
func set_location_mood() -> void:
	play_music_list(music_list_for_today())
	var outside := not GameState.is_shop_open() and not GameState.is_at_property()
	if GameState.is_shop_open():
		play_ambience("shop")
	elif GameState.is_at_property():
		# En el local en obra y en la casa se oye la calle de afuera, apagada (revisión 2).
		play_ambience(ZONE_AMBIENCE.get(music_zone(), "street"), AMBIENCE_DB + INDOOR_AMBIENCE_DB)
	else:
		play_ambience(ZONE_AMBIENCE.get(GameState.zone_id, "street"))
	set_rain(outside and GameState.weather == GameState.Weather.RAIN)


## La música del día (Fase 12, Paso 4): la de la temporada si hay (Feria o Semana Santa en Colombia;
## en Noruega, la de la temporada del bacalao) y si no, una de dos que se turnan por día, para que no canse.
func music_for_today() -> String:
	return music_list_for_today()[0]


## Las piezas de hoy en el orden en que se turnan: la de la temporada sola (Feria o Semana Santa), o las
## dos de la zona, empezando por una distinta cada día. Se elige por la región y la zona de donde se está
## hoy (en la casa después de un día en Noruega, las de Colombia).
func music_list_for_today() -> Array[String]:
	var season := GameState.active_season()
	if GameState.current_region() == "norway":
		var nordic: String = "nordic_b" if season or GameState.day % 2 == 0 else "nordic"
		return [nordic, "nordic" if nordic == "nordic_b" else "nordic_b"]
	if season and season.id == "feria_bucaramanga":
		return ["feria", "feria_b"]
	if season and season.id == "semana_santa":
		return ["semana_santa", "semana_santa_b"]
	var pair: Array = ZONE_MUSIC.get(music_zone(), ZONE_MUSIC["barrio"])
	return [pair[GameState.day % 2], pair[(GameState.day + 1) % 2]]


## La zona de donde se está hoy: la de la calle, o la del local, la pescadería o la casa.
func music_zone() -> String:
	if GameState.is_at_property():
		var l := GameState.get_local(GameState.activity)
		if l:
			return l.zone_id
	return GameState.zone_id


## Lluvia encima del ambiente (sube y baja suave).
func set_rain(on: bool) -> void:
	if on == raining:
		return
	raining = on
	if silent or not is_inside_tree():
		return
	if on and _rain.stream == null:
		var stream := _load(RAIN)
		if stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = true
		_rain.stream = stream
	if on and not _rain.playing:
		_rain.play()
	if _rain_tween:
		_rain_tween.kill()
	_rain_tween = create_tween()
	_rain_tween.tween_property(_rain, "volume_db", AMBIENCE_DB if on else -40.0, 1.5)
	if not on:
		# Al apagarse del todo se detiene (antes seguía sonando a -40 dB en el menú y adentro).
		_rain_tween.tween_callback(_rain.stop)


## Todo botón suena al pulsarlo (por el bus de la interfaz).
func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		(node as BaseButton).pressed.connect(func() -> void: play("click", -8.0, 0.03, 0.05, 1.0, "UI"))
