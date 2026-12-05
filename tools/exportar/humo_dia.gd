extends SceneTree
## Prueba de humo de un día entero con el juego exportado (Fase 26, aspecto 11). Corre con el paquete exportado y este
## guion de afuera (no va dentro del juego):
##   godot --headless --main-pack juego.pck -s <ruta>/humo_dia.gd
## Como en la Steam Deck (con pantalla, para que valgan los valores de la primera vez):
##   SteamDeck=1 xvfb-run -a -s "-screen 0 1280x800x24" godot --main-pack juego.pck -s <ruta>/humo_dia.gd
## Empieza una partida nueva en el barrio, compra pescado y hielo, cierra el día (el resumen guarda la partida), la
## vuelve a abrir y revisa que siga en el día siguiente con la misma plata. Escribe "HUMO OK" o "HUMO FALLA: …".


var _fails: PackedStringArray = []


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	print(("  ok    " if ok else "  FALLA ") + what)
	if not ok:
		_fails.append(what)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	var gs: Node = root.get_node("GameState")
	var settings: Node = root.get_node("Settings")
	var save: GDScript = load("res://systems/save_game.gd")
	var deck := OS.get_environment("SteamDeck") == "1"
	if deck:
		# El nivel Steam Deck (G1): calidad Media al 75 % con FSR 1 y tope de 40 FPS; en la pantalla de 1280 de ancho,
		# el texto al 120 %. Solo con pantalla (sin pantalla se quedan los valores de fábrica): xvfb-run a 1280×800.
		_check(bool(settings.get("deck_preset_applied")) and int(settings.call("get_value", "quality")) == 1
			and is_equal_approx(float(settings.call("get_value", "render_scale")), 0.75),
			"en la Deck: el nivel Steam Deck (calidad Media al 75 %, tope de 40 FPS)")
		_check(DisplayServer.screen_get_size().x > 1280 or float(settings.call("get_value", "ui_scale")) >= 1.19,
			"en la pantalla de la Deck (%d de ancho), el texto al 120 %%" % DisplayServer.screen_get_size().x)
	save.call("select_slot", 3)
	gs.call("new_game")
	gs.set("zone_id", "barrio")
	gs.set("game_active", true)
	var site: Node = load("res://world/zones/barrio.tscn").instantiate()
	site.set("change_scene_on_zone_change", false)
	root.add_child(site)
	await _frames(10)
	var cart: Node = site.get("cart")
	var start_money: float = gs.get("money")
	for id in ["mojarra", "bocachico"]:
		cart.call("buy_fish", gs.call("get_species", id))
	cart.call("buy_ice")
	_check(float(gs.get("money")) < start_money, "compra pescado y hielo")
	gs.call("close_day_now")
	await _frames(10)
	_check(not bool(gs.get("day_running")), "el día termina")
	var money: float = gs.get("money")
	var day: int = gs.get("day")
	_check(FileAccess.file_exists(save.call("path_for_slot", 3)), "la partida quedó guardada")
	gs.call("new_game")
	var loaded: bool = save.call("load_into_game")
	_check(loaded and int(gs.get("day")) == day + 1 and is_equal_approx(float(gs.get("money")), money),
		"al abrirla sigue en el día siguiente con la misma plata (día %d, %.2f)" % [int(gs.get("day")), float(gs.get("money"))])
	save.call("delete_slot", 3)
	site.queue_free()
	await _frames(2)
	print("HUMO OK" if _fails.is_empty() else "HUMO FALLA: " + ", ".join(_fails))
	quit(0 if _fails.is_empty() else 1)
