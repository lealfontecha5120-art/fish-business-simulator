class_name ShopMess
extends StaticBody3D
## Mancha de escamas y sangre en el piso de la pescadería. Se limpia manteniendo clic.

const COLLISION_LAYER := 16

var progress := 0.0
var cleaned := false
var _material: StandardMaterial3D
var _puffs: AmbientFx.WorkPuffs


static func create() -> ShopMess:
	var mess := ShopMess.new()
	mess.name = "Mess"
	mess.collision_layer = COLLISION_LAYER
	mess.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.55, 0.12, 0.45)
	shape.shape = box
	shape.position.y = 0.06
	mess.add_child(shape)
	# Mancha de escamas y sangre: un polígono irregular (la caja plana se veía como una baldosa).
	var mesh_instance := MeshInstance3D.new()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	mess._material = StandardMaterial3D.new()
	mess._material.albedo_color = Color(0.55, 0.32, 0.3, 0.85)
	mess._material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mess._material.roughness = 0.3
	mesh_instance.mesh = RenoObject.stain_mesh(rng, 0.25, 0.2, Color.WHITE)
	mesh_instance.material_override = mess._material
	mesh_instance.position.y = 0.012
	mess.add_child(mesh_instance)
	mess.rotation.y = randf() * TAU
	return mess


func work_seconds() -> float:
	return GameState.balance.shop_mess_clean_seconds / (GameState.tool_effect("clean_speed") * GameState.work_speed_multiplier())


func needs_work() -> bool:
	return not cleaned


func work(delta: float) -> void:
	if cleaned:
		return
	# El fregado suena más seguido con mejor esponja (como las manos).
	Audio.play("scrub", -7.0, 0.08, clampf(0.3 / (GameState.tool_effect("clean_speed") * GameState.work_speed_multiplier()), 0.1, 0.45))
	add_progress(delta / work_seconds(), true)


## Avanza la limpieza (de 0 a 1). La usan el jugador (`by_player`) y el aseador.
func add_progress(amount: float, by_player := false) -> void:
	if cleaned:
		return
	progress = minf(progress + amount, 1.0)
	_material.albedo_color.a = 0.85 * (1.0 - progress)
	# Espuma mientras se friega (Paso 6; solo dibujo).
	if _puffs == null:
		_puffs = AmbientFx.work_puffs(Color(0.9, 0.95, 1.0))
		add_child(_puffs)
	_puffs.poke()
	if progress >= 1.0:
		cleaned = true
		GameState.stats["messes_cleaned"] = int(GameState.stats.get("messes_cleaned", 0)) + 1
		# Limpio: un sonido y unas chispitas (Fase 12, Paso 3). Lo que limpia el aseador no suena "listo"
		# (se oía en todo el local y se confundía con un pescado preparado).
		if by_player:
			Audio.play("done", -8.0)
		if get_parent():
			var burst := AmbientFx.sparkle(Color(0.85, 0.95, 1.0), 10)
			get_parent().add_child(burst)
			burst.global_position = global_position + Vector3(0, 0.1, 0)
		queue_free()


func get_interaction_text() -> String:
	return tr("SHOP_MESS_CLEAN") % int(progress * 100)
