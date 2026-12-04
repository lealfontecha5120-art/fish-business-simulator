extends Node
## Herramienta (Fase 18): capturas de lo nuevo de la primera hora, para el jurado.
## 1. el pescado que pide el cliente, marcado con un borde dorado en la carretilla;
## 2. el último paso de la guía del primer día ("siga vendiendo hasta las 14:00");
## 3. el mayorista el primer día, con la sugerencia de qué comprar;
## 4. el resumen de la noche con por qué bajó la reputación, cómo subirla y el aviso de poca plata para la pescadería;
## 5. el día 2, la explicación de la reputación, la energía y el ánimo;
## 6. la deuda con el vecino arriba a la derecha (ronda 3);
## 7. el resumen con el préstamo de hoy, lo devuelto al vecino y quién faltó (ronda 3).
## Uso (necesita pantalla o Xvfb): godot --path . --fixed-fps 30 res://tests/capturar_fase18.tscn -- <carpeta>
## (con captura_idioma=es|en y captura_interfaz=1.0|1.2 para otro idioma o tamaño de texto).

var _out := ""


func _ready() -> void:
	Settings.use_tool_defaults()
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(_out)
	GameState.game_active = false
	GameState.new_game()
	GameState.weather = GameState.Weather.SUNNY
	var site: WorkSite = load(GameState.get_zone("barrio").scene_path).instantiate()
	site.change_scene_on_zone_change = false
	site.autosave = false
	add_child(site)
	site.spawner.auto_spawn = false
	var player := site.player
	await _frames(30)
	# 1. El pescado marcado: en la carretilla hay cuatro especies y el cliente pide una mojarra entera.
	for id in ["bocachico", "mojarra", "cachama", "pargo", "bocachico", "cachama"]:
		site.cart.buy_fish(GameState.get_species(id))
	site.cart.buy_ice()
	GameState.prices_reviewed = true
	for step in ["bought", "prices"]:
		GameState.mark_tutorial(step)
	var c := site.spawner.spawn_passerby(true, "habitual")
	c.position = Vector3(2.4, site.spawner.walk_y, site.spawner.sidewalk_z)
	site.spawner.add_to_queue(c, FishOrder.new("mojarra", FishOrder.Prep.WHOLE))
	_look(player, Vector3(0, 0.2, 2.6), 180.0, -24.0)
	site._on_objective_tick()
	await _frames(20)
	_save("1_pescado_marcado")
	# 2. El último paso de la guía.
	for step in ["prepared", "sold"]:
		GameState.mark_tutorial(step)
	site.hud._update_tutorial()
	_look(player, Vector3(0, 0.2, 3.3), 180.0, -14.0)
	await _frames(15)
	_save("2_guia_ultimo_paso")
	# 3. El mayorista el primer día, con la carretilla vacía.
	for f in site.cart.get_fish():
		site.cart.remove_fish(f)
		f.queue_free()
	site.open_menu("wholesale")
	await _frames(15)
	_save("3_mayorista_dia1")
	site.menus["wholesale"].close()
	await _frames(5)
	# 4. El resumen: se cansaron 6 clientes, la reputación bajó de 2,0 a 1,0, la próxima misión es el local (pide 3,0)
	# y, si mañana trabaja en la pescadería con un empleado, no le alcanza.
	for m in GameState.missions:
		if m.kind == GoalData.Kind.LOCAL_OWNED:
			break
		if not GameState.missions_done.has(m.id):
			GameState.missions_done.append(m.id)
	GameState.stats["reputation_start"] = 2.0
	GameState.stats["lost"] = 6
	GameState.stats["served"] = 9
	GameState.reputation = 1.6
	GameState.employees.append("ayudante")
	GameState.end_day()
	await _frames(5)
	GameState.money = 4.0
	var summary: Node = site.menus["summary"]
	summary.selected_zone = GameState.SHOP_CHOICE_PREFIX + "local_esperanza"
	summary._refresh_plan()
	await _frames(15)
	_save("4_resumen_reputacion")
	summary.close()
	get_tree().paused = false
	await _frames(5)
	# 5. El día 2: la explicación de la reputación, la energía y el ánimo.
	GameState.day = 2
	GameState.day_running = true
	GameState.hints_seen.erase("stats")
	site.hud.clear_toasts()
	site._on_objective_tick()
	_look(player, Vector3(0, 0.2, 3.3), 180.0, -14.0)
	await _frames(15)
	_save("5_dia2_explicacion")
	# 6. La deuda con el vecino, arriba a la derecha (con el texto más grande es lo que más se alarga).
	site.hud.clear_toasts()
	GameState.loan_debt = 22.0
	site.hud._update_status()
	await _frames(10)
	_save("6_deuda_arriba")
	# 7. El resumen: hoy le prestaron $20 a media jornada, en la noche le devolvió la mitad de la ganancia y el
	# aseador no vino porque no se le pudo pagar.
	GameState.missions_done.assign(GameState.missions.map(func(m: GoalData) -> String: return m.id))
	GameState.employees.assign(["ayudante", "aseador"])
	GameState.absent_today.assign(["aseador"])
	GameState.stats["loan"] = 20.0
	GameState.stats["revenue"] = 64.0
	GameState.stats["fish_cost"] = 28.0
	GameState.stats["reputation_start"] = GameState.reputation
	# Que las cuentas cuadren: la plata de la mañana más la ganancia y el préstamo de hoy; se debían $40 de antes.
	GameState.loan_debt = 60.0
	GameState.money = 4.0 + 64.0 + 50.0 - 28.0 - 1.5 - 2.0 + 20.0
	GameState.end_day()
	await _frames(15)
	_save("7_resumen_prestamo")
	get_tree().quit()


func _look(player: Player, at: Vector3, yaw: float, pitch: float) -> void:
	player.global_position = at
	player.rotation = Vector3(0, deg_to_rad(yaw), 0)
	player.head.rotation = Vector3(deg_to_rad(pitch), 0, 0)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _save(shot: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot + ".png"))
	print("Captura: ", shot)
