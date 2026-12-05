class_name PlantStation
extends StaticBody3D
## Una estación de la banda de la finca (Fase 13). Las de trabajo se hacen mirándolas y manteniendo pulsado
## (como limpiar en la pescadería); la máquina trabaja sola y se la ayuda con su minijuego: pulsar cuando la aguja
## está en la zona verde termina la bandeja al momento y le suma +10 % a la caja (fallar no quita nada).

var site: Node
var line := 0
var index := 0
var machine := false
## Segundos sin poder volver a intentar el minijuego después de fallar (para que apretar sin parar no sirva).
const MISS_COOLDOWN := 0.8
var _cooldown := 0.0


func _plant() -> Plant:
	return GameState.plant


func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


## Fase 19 (jurado de sensación): "venía trabajando" se cuenta por paso de física, que es cuando llega el trabajo (por
## cuadro dibujado, a más de 60 FPS cada paso parecía un clic nuevo y soltaba chispas y sonido en cada uno).
func _physics_process(_delta: float) -> void:
	_was_working = _worked
	_worked = false


func station_name() -> String:
	return tr(station_key())


## La clave de la estación ("ST_GUTTING"…), para saber qué herramienta del jugador la acelera.
func station_key() -> String:
	var data: LineData = _plant().lines[line].data
	return str(data.station_keys[index])


func get_interaction_text() -> String:
	var p := _plant()
	if p == null or not p.lines[line].open:
		return ""
	var st: Plant.Station = p.lines[line].stations[index]
	var percent := int(st.progress * 100.0)
	# Fase 25 (aspecto 7b): el estado del letrero 3D también aquí, en la interfaz (el letrero se tapa o se ve chico).
	var shown := station_name()
	# Solo si de verdad se le acumula el trabajo: esperando una bandeja no "deja de dar abasto" (captura de la Fase 25).
	var slow := p.slow_station(line) == index and (st.busy() or not st.queue.is_empty())
	# Jurado de la Fase 25 (ronda 2): debajo, qué hacer (no solo que no da abasto).
	var hint := ("\n" + tr("PLANT_PROMPT_SLOW_MACHINE_HINT" if machine else "PLANT_PROMPT_SLOW_HINT")) if slow else ""
	var text := ""
	if machine:
		if p.machine_ready(line):
			text = tr("PLANT_PROMPT_MACHINE") % [tr(p.lines[line].data.minigame_key), percent]
		else:
			text = tr("PLANT_PROMPT_MACHINE_IDLE") % shown
	elif st.finished:
		text = tr("PLANT_PROMPT_BLOCKED") % shown
	elif not st.busy() and st.queue.is_empty():
		text = tr("PLANT_PROMPT_WAITING") % shown
	elif st.operator:
		text = tr("PLANT_PROMPT_OPERATOR") % [shown, percent]
	else:
		text = tr("PLANT_PROMPT_WORK") % [shown, percent]
	return text + hint


func interact(_player: Node) -> void:
	if not machine or not GameState.day_running or _cooldown > 0.0:
		return
	if not _plant().machine_ready(line):
		return
	var hit: bool = site.machine_gauge_in_zone() if site else false
	if hit and _plant().machine_hit(line):
		site.on_machine_hit(self)
	else:
		_cooldown = MISS_COOLDOWN
		if site:
			site.on_machine_miss(self)


func needs_work() -> bool:
	return not machine and GameState.day_running and _plant() != null and _plant().can_work(line, index)


## Fase 19 (aspecto 3): cada cuánto responde un golpe de trabajo a mano (sonido, chispitas y la bandeja que salta),
## como en la tabla del primer acto: más seguido con mejores herramientas.
var _fx_timer := 0.0
var _worked := false
var _was_working := false


func work(delta: float) -> void:
	if not needs_work():
		return
	var mult: float = site.manual_multiplier(station_key()) if site else 1.0
	# Al empezar a trabajar (no venía trabajando) responde de una vez.
	if not _was_working and not _worked:
		_fx_timer = 0.0
	_worked = true
	_fx_timer -= delta
	if _fx_timer <= 0.0:
		# Al ritmo de la mano de esa estación (Fase 19, jurado de sensación).
		_fx_timer = maxf(_fx_timer + 1.0 / (FpHands.strokes_per_second(FpHands.tool_for_station(station_key())) * clampf(mult, 0.6, 3.0)), 0.0)
		if site and site.has_method("on_manual_work_tick"):
			site.on_manual_work_tick(self)
	if _plant().work(line, index, delta, mult) and site:
		site.on_manual_tray_done(self)
