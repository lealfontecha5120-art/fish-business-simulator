extends Node
## Conexión con Steam (autoload "SteamService").
## - Sin Steam (editor, pruebas, otras tiendas): no hace nada y el juego funciona igual.
## - Con el complemento GodotSteam instalado y el App ID puesto en la configuración del
##   proyecto (fish_business/steam_app_id), desbloquea los logros en Steam.
## Pasos completos en docs/STEAM.md.

const APP_ID_SETTING := "fish_business/steam_app_id"
## App ID del juego completo: la demo abre su página de la tienda al final (lista de deseados).
const FULL_GAME_APP_ID_SETTING := "fish_business/steam_full_game_app_id"

## true si Steam está abierto y conectado.
var available := false
## Logros enviados en esta sesión (nombres de Steam), para las pruebas.
var sent: Array[String] = []
var _steam: Object


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.goal_completed.connect(_on_goal_completed)
	_try_init()
	if available:
		# Logros que se ganaron sin Steam (o antes de instalarlo) se sincronizan al abrir.
		for a in GameState.achievements:
			if GameState.achievements_unlocked.has(a.id):
				unlock(a)


func _try_init() -> void:
	var app_id := setting_int(APP_ID_SETTING)
	if app_id <= 0 or not Engine.has_singleton("Steam"):
		return
	_steam = Engine.get_singleton("Steam")
	OS.set_environment("SteamAppId", str(app_id))
	OS.set_environment("SteamGameId", str(app_id))
	var result: Variant
	if _steam.has_method("steamInitEx"):
		result = _steam.callv("steamInitEx", init_ex_args(_arg_names(_steam, "steamInitEx"), app_id))
	else:
		result = _steam.call("steamInit")
	if result is Dictionary:
		available = int((result as Dictionary).get("status", 1)) == 0
	else:
		available = bool(result)
	if not available:
		push_warning("Steam no se pudo iniciar: %s" % str(result))


## Argumentos de steamInitEx según la versión de GodotSteam: las versiones viejas piden
## (retrieve_stats, app_id) y las nuevas (app_id, embed_callbacks). Los callbacks se corren
## aquí mismo en _process, así que no se piden "embebidos".
static func init_ex_args(arg_names: Array, app_id: int) -> Array:
	if not arg_names.is_empty() and str(arg_names[0]) == "retrieve_stats":
		return [false, app_id]
	return [app_id, false]


static func _arg_names(obj: Object, method: String) -> Array:
	for m: Dictionary in obj.get_method_list():
		if str(m.get("name", "")) == method:
			var names := []
			for a: Dictionary in m.get("args", []):
				names.append(str(a.get("name", "")))
			return names
	return []


func _process(_delta: float) -> void:
	if available:
		_steam.call("run_callbacks")


func _on_goal_completed(goal: GoalData, is_achievement: bool) -> void:
	if is_achievement:
		unlock(goal)


## ¿Se puede abrir la página del juego completo en la tienda? Solo con Steam abierto, su overlay
## activo y el App ID del juego completo puesto (en el editor, las pruebas y sin Steam: no).
func can_open_store() -> bool:
	return available and full_game_app_id() > 0 and _steam.has_method("activateGameOverlayToStore") \
		and (not _steam.has_method("isOverlayEnabled") or bool(_steam.call("isOverlayEnabled")))


func full_game_app_id() -> int:
	return setting_int(FULL_GAME_APP_ID_SETTING)


## Un número de la configuración del proyecto, con las variantes por característica: la demo exportada
## (característica "demo") usa `steam_app_id.demo`, su propio App ID en Steam.
static func setting_int(setting: String) -> int:
	return int(ProjectSettings.get_setting_with_override(setting)) if ProjectSettings.has_setting(setting) else 0


## Abre la página del juego completo en el overlay de Steam (donde se agrega a la lista de deseados).
## Nunca abre el navegador ni otro programa. Devuelve false si no se pudo.
func open_store_page() -> bool:
	if not can_open_store():
		return false
	# GodotSteam pide (app_id) o (app_id, flag) según la versión; el flag 0 solo muestra la página.
	var args := [full_game_app_id()]
	if _arg_names(_steam, "activateGameOverlayToStore").size() >= 2:
		args.append(0)
	_steam.callv("activateGameOverlayToStore", args)
	return true


## Desbloquea un logro en Steam (si hay Steam).
func unlock(goal: GoalData) -> void:
	if goal.steam_api_name == "" or sent.has(goal.steam_api_name):
		return
	sent.append(goal.steam_api_name)
	if available:
		_steam.call("setAchievement", goal.steam_api_name)
		_steam.call("storeStats")
