extends Node
## Sonido del juego (autoload "Audio"): efectos, ambiente de cada lugar y música.
## Los sonidos son originales, generados con tools/audio/generar_sonidos.py.
## Buses: Master → Music (música) y SFX (efectos y ambiente). El volumen sale de Settings.

const SFX_DIR := "res://audio/sfx/"
const MUSIC := {"cumbia": "res://audio/music/cumbia.ogg", "nordic": "res://audio/music/nordic.ogg"}
const AMBIENCE := {
	"street": "res://audio/ambience/street.ogg", "market": "res://audio/ambience/market.ogg",
	"harbor": "res://audio/ambience/harbor.ogg", "shop": "res://audio/ambience/shop.ogg",
}
const POOL_SIZE := 12
const BUSES: Array[String] = ["Music", "SFX"]
## Volumen del ambiente respecto a los efectos.
const AMBIENCE_DB := -10.0
const MUSIC_DB := -6.0

## Últimos sonidos reproducidos (para las pruebas).
var played: Array[String] = []
var current_music := ""
var current_ambience := ""
var _pool: Array[AudioStreamPlayer] = []
var _cache := {}
var _last_time := {}
var _music: AudioStreamPlayer
var _ambience: AudioStreamPlayer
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
	_ambience = AudioStreamPlayer.new()
	_ambience.bus = "SFX"
	_ambience.volume_db = AMBIENCE_DB
	add_child(_ambience)
	Settings.settings_changed.connect(apply_volumes)
	apply_volumes()
	GameState.day_started.connect(func(_d: int) -> void: play("day_start", -4.0, 0.0))
	GameState.day_ended.connect(func(_s: Dictionary) -> void: play("day_end", -4.0, 0.0))
	GameState.goal_completed.connect(func(_g: GoalData, _a: bool) -> void: play("fanfare", -3.0, 0.0, 0.5))
	GameState.zone_unlocked.connect(func(_z: String) -> void: play("fanfare", -3.0, 0.0, 0.5))
	GameState.tool_bought.connect(func(_t: ToolData) -> void: play("coins"))
	get_tree().node_added.connect(_on_node_added)


func _exit_tree() -> void:
	# Suelta los sonidos al cerrar el juego (evita avisos de recursos sin liberar).
	for p in _pool + [_music, _ambience]:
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


func apply_volumes() -> void:
	_set_bus_volume("Master", float(Settings.get_value("volume_master")))
	_set_bus_volume("Music", float(Settings.get_value("volume_music")))
	_set_bus_volume("SFX", float(Settings.get_value("volume_sfx")))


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
func play(sound: String, volume_db := 0.0, pitch_jitter := 0.06, min_interval := 0.05, pitch := 1.0) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last_time.get(sound, -10.0)) < min_interval:
		return
	_last_time[sound] = now
	var stream := _load(SFX_DIR + sound + ".ogg")
	if stream == null:
		return
	played.append(sound)
	if played.size() > 50:
		played.remove_at(0)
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
	player.volume_db = volume_db
	player.pitch_scale = pitch * (1.0 + randf_range(-pitch_jitter, pitch_jitter))
	player.play()


## Cambia la música (con un fundido corto). "" la apaga.
func play_music(track: String) -> void:
	if track == current_music:
		return
	current_music = track
	_switch(_music, MUSIC.get(track, ""), MUSIC_DB)


func play_ambience(ambience: String) -> void:
	if ambience == current_ambience:
		return
	current_ambience = ambience
	_switch(_ambience, AMBIENCE.get(ambience, ""), AMBIENCE_DB)


func _switch(player: AudioStreamPlayer, path: String, target_db: float) -> void:
	var stream := _load(path) if path != "" else null
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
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
	var region := GameState.get_zone().region
	play_music("nordic" if region == "norway" else "cumbia")
	if GameState.is_shop_open():
		play_ambience("shop")
	elif GameState.is_at_property():
		play_ambience("")
	elif region == "norway":
		play_ambience("harbor")
	elif GameState.zone_id == "plaza":
		play_ambience("market")
	else:
		play_ambience("street")


## Todo botón suena al pulsarlo.
func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		(node as BaseButton).pressed.connect(func() -> void: play("click", -8.0, 0.03))
