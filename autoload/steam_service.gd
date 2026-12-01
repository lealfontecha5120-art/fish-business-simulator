extends Node
## Conexión con Steam (autoload "SteamService").
## - Sin Steam (editor, pruebas, otras tiendas): no hace nada y el juego funciona igual.
## - Con el complemento GodotSteam instalado y el App ID puesto en la configuración del
##   proyecto (fish_business/steam_app_id), desbloquea los logros en Steam.
## Pasos completos en docs/STEAM.md.

const APP_ID_SETTING := "fish_business/steam_app_id"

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
	var app_id := int(ProjectSettings.get_setting(APP_ID_SETTING, 0))
	if app_id <= 0 or not Engine.has_singleton("Steam"):
		return
	_steam = Engine.get_singleton("Steam")
	OS.set_environment("SteamAppId", str(app_id))
	OS.set_environment("SteamGameId", str(app_id))
	var result: Variant = _steam.call("steamInitEx", false, app_id) if _steam.has_method("steamInitEx") else _steam.call("steamInit")
	if result is Dictionary:
		available = int((result as Dictionary).get("status", 1)) == 0
	else:
		available = bool(result)
	if not available:
		push_warning("Steam no se pudo iniciar: %s" % str(result))


func _process(_delta: float) -> void:
	if available:
		_steam.call("run_callbacks")


func _on_goal_completed(goal: GoalData, is_achievement: bool) -> void:
	if is_achievement:
		unlock(goal)


## Desbloquea un logro en Steam (si hay Steam).
func unlock(goal: GoalData) -> void:
	if goal.steam_api_name == "" or sent.has(goal.steam_api_name):
		return
	sent.append(goal.steam_api_name)
	if available:
		_steam.call("setAchievement", goal.steam_api_name)
		_steam.call("storeStats")
