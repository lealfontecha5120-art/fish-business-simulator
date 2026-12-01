class_name RenovationSite
extends DaySite
## Escena de un local en renovación (estilo House Flipper). Registra los objetos de
## la renovación, guarda el avance en GameState, paga las recompensas por tarea,
## toma las fotos de antes y después, y maneja los colores de pintura y el minijuego.

const GROUP := "renovation_site"
const PAINT_COLORS: Array[Color] = [
	Color(0.96, 0.94, 0.88), Color(0.6, 0.8, 0.95), Color(0.65, 0.88, 0.75),
	Color(0.98, 0.86, 0.45), Color(0.88, 0.55, 0.42), Color(0.95, 0.7, 0.75),
]
const PAINT_COLOR_KEYS: Array[String] = ["COLOR_BONE", "COLOR_SKY", "COLOR_MINT", "COLOR_YELLOW",
	"COLOR_TERRACOTTA", "COLOR_PINK"]
const PHOTO_DIR := "user://fotos/"

@export var local_id := "local_esperanza"

var local: LocalData
var paint_color_index := 0
var build_mode: BuildMode
var objects: Array[RenoObject] = []
var _completion_announced := false


func _ready() -> void:
	add_to_group(GROUP)
	super._ready()


func _claim_location() -> void:
	local = GameState.get_local(local_id)
	if not GameState.owns_local(local_id):
		# Escena abierta directamente (F6 o pruebas): el local se da por comprado.
		GameState.get_property(local_id)["owned"] = true
	GameState.activity = local_id


func is_current_location() -> bool:
	return GameState.activity == local_id


func _create_menus() -> Dictionary:
	return {"reno_board": RenovationBoardMenu.new(), "minigame": TimingMinigame.new()}


func _prepare_day() -> void:
	if build_mode == null:
		build_mode = BuildMode.new()
		build_mode.name = "BuildMode"
		add_child(build_mode)
		build_mode.setup(self)
	if objects.is_empty():
		for node in get_tree().get_nodes_in_group("reno_object"):
			if is_ancestor_of(node):
				var o := node as RenoObject
				o.site = self
				objects.append(o)
	var paint: Dictionary = GameState.get_property(local_id).get("paint", {})
	for o in objects:
		if GameState.is_task_object_done(local_id, o.task, o.get_object_id()):
			o.apply_done()
		if o is RenoPaintPanel and paint.has(o.get_object_id()):
			(o as RenoPaintPanel).set_paint(int(paint[o.get_object_id()]))
	_completion_announced = GameState.get_property(local_id).completed
	# Los muebles y el piso van al final, para que el piso nuevo también pinte las baldosas.
	build_mode.load_saved()


func _on_day_started() -> void:
	if not GameState.get_property(local_id).has("photo_before"):
		capture_photo.call_deferred("before")


func _collect_day_end(summary: Dictionary) -> void:
	summary["renovation"] = GameState.renovation_progress(local_id)


# --- Objetos -----------------------------------------------------------

func on_object_done(o: RenoObject) -> void:
	var reward := GameState.mark_task_object_done(local_id, o.task, o.get_object_id())
	if reward > 0.0:
		GameState.report(tr("RENO_TASK_DONE") % [tr(LocalData.TASK_KEYS[o.task]), GameState.format_money(reward)])
	_check_completion()


func on_panel_painted(panel: RenoPaintPanel, first_time: bool) -> void:
	var p := GameState.get_property(local_id)
	var paint: Dictionary = p.get("paint", {})
	paint[panel.get_object_id()] = panel.color_index
	p["paint"] = paint
	if first_time:
		panel.apply_done()
		on_object_done(panel)


func _check_completion() -> void:
	if _completion_announced or GameState.renovation_progress(local_id) < 1.0:
		return
	_completion_announced = true
	GameState.report(tr("RENO_COMPLETE"))
	capture_photo.call_deferred("after")


## Una pared se puede pintar cuando sus manchas y grietas ya están arregladas.
func is_panel_clean(panel_id: String) -> bool:
	for o in objects:
		if o.panel_id == panel_id and not o is RenoPaintPanel and not o.done:
			return false
	return true


func cycle_paint_color(step: int) -> void:
	paint_color_index = wrapi(paint_color_index + step, 0, PAINT_COLORS.size())
	hud.show_toast(tr("RENO_COLOR_SELECTED") % tr(PAINT_COLOR_KEYS[paint_color_index]), 1.5)


func open_minigame(o: RenoObject) -> void:
	(menus["minigame"] as TimingMinigame).start_for(o)


## Cuántos objetos de cada tarea hay en la escena (para revisar contra LocalData).
func count_objects_by_task() -> Dictionary:
	var counts := {}
	for o in objects:
		counts[o.task] = int(counts.get(o.task, 0)) + 1
	return counts


func remaining_of(task: String) -> int:
	var n := 0
	for o in objects:
		if o.task == task and not o.done:
			n += 1
	return n


# --- Fotos de antes y después -------------------------------------

func photo_path(kind: String) -> String:
	return PHOTO_DIR + "%s_%s.png" % [local_id, kind]


## Toma una foto del local desde el punto $PhotoSpot y la guarda en user://fotos/.
func capture_photo(kind: String) -> void:
	if DisplayServer.get_name() == "headless" or not has_node("PhotoSpot"):
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PHOTO_DIR))
	var viewport := SubViewport.new()
	viewport.size = Vector2i(640, 360)
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	var camera := Camera3D.new()
	viewport.add_child(camera)
	add_child(viewport)
	camera.global_transform = ($PhotoSpot as Node3D).global_transform
	camera.fov = 70.0
	camera.cull_mask &= ~Player.BODY_VISUAL_LAYER  # sin el jugador en la foto
	camera.current = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	if image and not image.is_empty():
		image.save_png(photo_path(kind))
		GameState.get_property(local_id)["photo_" + kind] = photo_path(kind)
	viewport.queue_free()


static func load_photo(path: String) -> Texture2D:
	if path == "" or not FileAccess.file_exists(path):
		return null
	var image := Image.load_from_file(path)
	return ImageTexture.create_from_image(image) if image else null


# --- Pistas -------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("build_mode") and build_mode and not build_mode.active:
		if build_mode.can_build():
			build_mode.enter()
		else:
			hud.show_toast(tr("BUILD_NOT_YET"), 2.5)
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)


func get_objective_text() -> String:
	var p := GameState.get_property(local_id)
	if p.completed and p.owned:
		var r := GameState.shop_readiness(local_id)
		if r.ready:
			return tr("GOAL_SHOP_READY")
		var missing: PackedStringArray = []
		for fn in ["cold", "display", "prep", "register", "sink"]:
			if int(r[fn]) < 1:
				missing.append(tr(FurnitureData.FUNCTION_KEYS[fn]))
		return tr("GOAL_BUILD") % ", ".join(missing)
	if p.completed:
		return tr("GOAL_RENO_COMPLETE")
	for task in LocalData.TASKS:
		var left := remaining_of(task)
		if left > 0:
			var total := int(local.task_counts.get(task, 0))
			var text := tr("GOAL_RENO_NEXT") % [tr(LocalData.TASK_KEYS[task]), total - left, total]
			if task == "paint":
				text += "\n" + tr("GOAL_RENO_PAINT_HINT")
			return text
	return ""
