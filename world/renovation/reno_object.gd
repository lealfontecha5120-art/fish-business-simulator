class_name RenoObject
extends StaticBody3D
## Un objeto de la renovación: mancha, basura, baldosa rota, grieta, vidrio roto,
## fuga de tubería o tablero eléctrico. Arma su propio modelo provisional (una caja
## de color) y, al terminarlo, se guarda en GameState y cuenta en la lista de tareas.

enum Mode { HOLD, INSTANT, MINIGAME }

## Tarea a la que pertenece (ver LocalData.TASKS).
@export var task := "dirt"
@export var mode: Mode = Mode.HOLD
## Pared a la que pertenece (las manchas y grietas se arreglan antes de pintarla).
@export var panel_id := ""
@export var size := Vector3(0.6, 0.02, 0.6)
@export var color := Color(0.3, 0.22, 0.12, 0.8)
## Color al terminar. Con alfa 0, el objeto desaparece (mancha limpia, basura recogida).
@export var done_color := Color(0, 0, 0, 0)
## Color de las partículas (gotas, chispas). Con alfa 0, no hay partículas.
@export var particles_color := Color(0, 0, 0, 0)

var done := false
var progress := 0.0
var site: RenovationSite

## Copia propia del material mate (cambia de color al trabajarlo).
var _material := ArtMaterials.base(ArtMaterials.Kind.MATTE).duplicate() as StandardMaterial3D
var _mesh: MeshInstance3D
var _particles: CPUParticles3D


func _ready() -> void:
	add_to_group("reno_object")
	collision_layer = 16
	collision_mask = 0
	_build()


func _build() -> void:
	_mesh = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	_material.albedo_color = color
	if color.a < 1.0:
		_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	box.material = _material
	_mesh.mesh = box
	add_child(_mesh)
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	# Un poco más gruesa que el modelo para que sea fácil apuntarle.
	box_shape.size = Vector3(maxf(size.x, 0.08), maxf(size.y, 0.08), maxf(size.z, 0.08))
	shape.shape = box_shape
	add_child(shape)
	if particles_color.a > 0.0:
		_particles = CPUParticles3D.new()
		_particles.amount = 16
		_particles.lifetime = 0.8
		_particles.direction = Vector3.DOWN
		_particles.spread = 30.0
		_particles.initial_velocity_min = 0.3
		_particles.initial_velocity_max = 1.2
		var drop := BoxMesh.new()
		drop.size = Vector3(0.03, 0.03, 0.03)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = particles_color
		mat.emission_enabled = true
		mat.emission = particles_color
		drop.material = mat
		_particles.mesh = drop
		add_child(_particles)


func get_object_id() -> String:
	return name


func material_cost() -> float:
	return float(site.local.material_costs.get(task, 0.0)) if site and site.local else 0.0


func work_seconds() -> float:
	var base := float(site.local.task_seconds.get(task, 3.0)) if site and site.local else 3.0
	var effect := "clean_speed" if task == "dirt" else "repair_speed"
	return base / (GameState.tool_effect(effect) * GameState.work_speed_multiplier())


## Marca el objeto como terminado (al cargar la partida, sin cobrar ni avisar).
func apply_done() -> void:
	done = true
	progress = 1.0
	if done_color.a <= 0.0:
		visible = false
		collision_layer = 0
	else:
		_material.albedo_color = done_color
		_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if done_color.a < 1.0 \
			else BaseMaterial3D.TRANSPARENCY_DISABLED
	if _particles:
		_particles.emitting = false


## Termina el objeto: cobra los materiales y avisa al sitio. Devuelve false si no alcanza.
func finish() -> bool:
	if done:
		return false
	var cost := material_cost()
	if cost > 0.0 and not GameState.spend_materials(cost):
		return false
	apply_done()
	Audio.play("done", -6.0)
	if site:
		site.on_object_done(self)
	return true


# --- Interfaz con el jugador -------------------------------------------

func needs_work() -> bool:
	return not done and mode == Mode.HOLD and GameState.can_afford(material_cost())


## Se llama cada cuadro mientras el jugador mantiene clic.
func work(delta: float) -> void:
	if not needs_work():
		return
	progress = minf(progress + delta / work_seconds(), 1.0)
	_show_progress()
	Audio.play("scrub" if task in ["dirt", "paint"] else "hammer", -10.0, 0.08, 0.3)
	if progress >= 1.0:
		finish()


func _show_progress() -> void:
	# La mancha se va borrando mientras se limpia.
	if task == "dirt":
		_material.albedo_color.a = color.a * (1.0 - progress)


func interact(_player: Node) -> void:
	if done:
		return
	match mode:
		Mode.INSTANT:
			finish()
		Mode.MINIGAME:
			if site and GameState.can_afford(material_cost()):
				site.open_minigame(self)


func get_interaction_text() -> String:
	if done:
		return ""
	var cost := material_cost()
	if not GameState.can_afford(cost):
		return tr("RENO_NEEDS_MONEY") % GameState.format_money(cost)
	var text := tr("RENO_ACTION_%s" % task.to_upper())
	if mode == Mode.HOLD:
		text = text % int(progress * 100)
	if cost > 0.0:
		text += "    " + tr("RENO_COST") % GameState.format_money(cost)
	return text
