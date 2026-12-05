class_name PerfilJugador
extends RefCounted
## Fase 17, Paso 3: los seis jugadores sintéticos (SIMULADOS: son robots que juegan en las escenas de verdad, no
## personas). Cada perfil cambia cómo juegan los robots de siempre (tests/bot_primera_hora, bot_campaign y
## bot_tycoon) y les pone un registro (tests/registro_perfil.gd). Se eligen con dos argumentos más, en cualquier
## lugar después de "--": "perfil=<id>" y "registro=<archivo.md>". Por ejemplo:
##   godot --headless --path . res://tests/bot_primera_hora.tscn -- 1 perfil=novata registro=/tmp/novata.md
##
## Los números de cada perfil:
## - segundos_pescado: lo que tarda en mover y preparar cada pescado (el robot de balance usa 4).
## - lectura: cuánto se demora leyendo avisos, guías y menús (1 = lo normal; 0 = no lee nada).
## - error_corte / error_precio: la parte de los pescados en los que se equivoca (desde la Fase 24, D-414: pierde el
##   tiempo de rehacerlo; antes botaba el pescado, cosa que en el juego no pasa) y de los precios que pone mal cada
##   mañana (muy caros o muy baratos).
## - deja_ir: la parte de los clientes a los que no atiende (se cansan y se van).
## - reserva: la plata que guarda antes de comprar una mejora (x la del robot normal; 0 = compra apenas puede).
## - mando: todo con el mando (los menús se recorren con eventos del mando; ver docs/fases/FASE_17.md).
## - deck: pantalla de 1280×800, texto al 120 % y calidad Baja.
## - completista: sigue hasta la libreta completa y todos los logros.

const PERFILES := {
	"novata": {"nombre": "Novata casual", "segundos_pescado": 12.0, "lectura": 2.0, "error_corte": 0.2,
		"error_precio": 0.2, "deja_ir": 0.0, "reserva": 2.0, "mando": false, "deck": false, "completista": false},
	"simuladores": {"nombre": "Jugador de simuladores", "segundos_pescado": 6.0, "lectura": 0.0, "error_corte": 0.03,
		"error_precio": 0.03, "deja_ir": 0.0, "reserva": 0.0, "mando": false, "deck": false, "completista": false},
	"impaciente": {"nombre": "Impaciente", "segundos_pescado": 5.0, "lectura": 0.0, "error_corte": 0.1,
		"error_precio": 0.1, "deja_ir": 0.25, "reserva": 0.5, "mando": false, "deck": false, "completista": false},
	"mando": {"nombre": "Solo mando", "segundos_pescado": 8.0, "lectura": 1.0, "error_corte": 0.05,
		"error_precio": 0.05, "deja_ir": 0.0, "reserva": 1.0, "mando": true, "deck": false, "completista": false},
	"deck": {"nombre": "Steam Deck", "segundos_pescado": 8.0, "lectura": 1.2, "error_corte": 0.05,
		"error_precio": 0.05, "deja_ir": 0.0, "reserva": 1.0, "mando": true, "deck": true, "completista": false},
	"completista": {"nombre": "Completista", "segundos_pescado": 7.0, "lectura": 1.0, "error_corte": 0.03,
		"error_precio": 0.0, "deja_ir": 0.0, "reserva": 1.0, "mando": false, "deck": false, "completista": true},
}


## Separa los argumentos "clave=valor" (perfil, registro) de los de siempre, que siguen en su orden.
static func parse_args(args: PackedStringArray) -> Dictionary:
	var positional: Array[String] = []
	var out := {"positional": positional, "perfil": "", "registro": ""}
	for a in args:
		if a.begins_with("perfil="):
			out["perfil"] = a.substr(7)
		elif a.begins_with("registro="):
			out["registro"] = a.substr(9)
		else:
			positional.append(a)
	return out


## Los números de un perfil ({} si no existe).
static func get_profile(id: String) -> Dictionary:
	if not PERFILES.has(id):
		return {}
	var p: Dictionary = (PERFILES[id] as Dictionary).duplicate()
	p["id"] = id
	return p


## La pantalla y la calidad de la Steam Deck (si el perfil la pide).
static func apply_display(profile: Dictionary) -> void:
	if not bool(profile.get("deck", false)):
		return
	Settings.set_value("ui_scale", 1.2)
	Settings.set_value("quality", Settings.Quality.LOW)
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_size(Vector2i(1280, 800))
