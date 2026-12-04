extends Node
## Herramienta (Fase 12, Paso 10): capturas del final de la demo: el resumen de un día con los días que
## quedan, el resumen del último día y la página del fin de la demo en español y en inglés. Los números
## son los de una partida de 7 días del robot (docs/balance/ritmo_despues.md).
## Uso (necesita pantalla o Xvfb): godot --path . --fixed-fps 30 --resolution 1600x900 res://tests/capture_demo.tscn -- <carpeta>

var _out := ""
var _site: WorkSite


func _ready() -> void:
	Settings.use_tool_defaults()  # español, interfaz al 100 %, sin tocar los archivos del jugador
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	GameState.new_game()
	GameState.demo_override = true
	GameState.unlocked_zones.assign(["barrio", "plaza"])
	# Ya pasó el primer día: sin los pasos del tutorial.
	for step in GameState.tutorial:
		GameState.tutorial[step] = true
	GameState.hints_seen.assign(GameState.HINT_IDS)
	GameState.hints_seen.append_array(CustomerSpawner.NEW_TYPE_HINTS.map(func(t: String) -> String: return "ctype_" + t))
	GameState.reputation = 4.6
	GameState.money = 214.30
	GameState.lifetime["served"] = 122
	GameState.lifetime["kg_sold"] = 43.4
	for m in GameState.missions.slice(0, 4):
		GameState.missions_done.append(m.id)
	GameState.day = 5
	_site = load(GameState.get_zone("barrio").scene_path).instantiate()
	_site.change_scene_on_zone_change = false
	_site.autosave = false
	add_child(_site)
	for i in 60:
		await get_tree().process_frame
	# 1. Un día de la demo: el resumen dice cuántos quedan.
	await _end_day()
	_save("1_resumen_dias_que_quedan")
	_site.menus["summary"].close()
	# 2. El último día: el aviso de la mañana y su resumen.
	GameState.day = GameState.balance.demo_days - 1
	_site.start_next_day("barrio")
	for i in 40:
		await get_tree().process_frame
	_save("2_aviso_ultimo_dia")
	GameState.money = 251.66
	GameState.lifetime["served"] = 149
	GameState.lifetime["kg_sold"] = 52.1
	GameState.missions_done.append(GameState.missions[4].id)
	await _end_day()
	_save("3_resumen_ultimo_dia")
	# 3. La página del fin de la demo, en español y en inglés.
	var summary: DaySummary = _site.menus["summary"]
	summary._on_next_day()
	for i in 40:
		await get_tree().process_frame
	_save("4_fin_de_la_demo")
	Settings.set_value("language", "en")
	summary.demo_end.refresh()
	for i in 20:
		await get_tree().process_frame
	_save("5_fin_de_la_demo_en")
	get_tree().quit()


## Termina el día con las ventas de un día normal en el barrio (27 clientes).
func _end_day() -> void:
	GameState.time_minutes = (GameState.balance.day_end_hour - 0.5) * 60.0
	for i in 20:
		await get_tree().process_frame
	GameState.stats.merge({"revenue": 108.4, "tips": 8.6, "fish_cost": 58.9, "ice_cost": 3.0, "served": 27,
		"fish_sold": 27, "kg_sold": 9.6, "lost": 1, "haggles": 3, "napas": 2}, true)
	GameState.end_day()
	for i in 30:
		await get_tree().process_frame


func _save(shot: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
