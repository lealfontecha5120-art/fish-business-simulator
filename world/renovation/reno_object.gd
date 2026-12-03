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
## Polvo que sale mientras se limpia una mancha (Paso 6).
var _puffs: AmbientFx.WorkPuffs


func _ready() -> void:
	add_to_group("reno_object")
	collision_layer = 16
	collision_mask = 0
	_build()
	# Moscas sobre una de cada cuatro bolsas de basura mientras no se recoja (Paso 6; se
	# esconden con el objeto).
	if task == "trash" and not done and absi(get_object_id().hash()) % 4 == 0:
		add_child(AmbientFx.flies(Vector3(0, 0.35, 0)))


func _build() -> void:
	_mesh = MeshInstance3D.new()
	_material.albedo_color = color
	if color.a < 1.0:
		_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var shaped := _shaped_mesh()
	if shaped:
		# Las formas traen sus colores en los vértices (grietas más claras u oscuras); el material
		# solo pone la transparencia (la mancha se va borrando al limpiarla).
		_mesh.mesh = shaped
		_material.albedo_color = Color(1, 1, 1, color.a)
		_material.vertex_color_use_as_albedo = true
		_material.vertex_color_is_srgb = true
		_mesh.material_override = _material
	else:
		var box := BoxMesh.new()
		box.size = size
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


## Forma de la suciedad del local abandonado (Paso 3): manchas irregulares, grietas en zigzag,
## bolsas de basura y cajas rotas, dentro del mismo espacio que ocupaba la caja de antes (el choque
## no cambia). Lo demás sigue siendo una caja.
func _shaped_mesh() -> Mesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(name))
	var mb := MeshBuilder.new()
	match task:
		"dirt":
			_stain(mb, rng)
		"crack":
			_crack(mb, rng)
		"trash":
			_trash(mb, rng)
		"tile":
			_broken_tile(mb, rng)
		"window":
			_broken_glass(mb, rng)
		"pipe", "electric":
			_fixture(mb, done)
		_:
			return null
	return mb.commit()


## Tubo y tablero eléctrico (G6; antes eran cajas): dañados (oxidado, con fuga; la puerta abierta y los cables
## sueltos) o arreglados (`repaired`). Caben en la misma caja de siempre (el choque no cambia).
func _fixture(mb: MeshBuilder, repaired: bool) -> void:
	if task == "pipe":
		_pipe(mb, repaired)
	else:
		_electric(mb, repaired)


## Tubo vertical contra la pared (la pared queda hacia -Z): uniones, un codo arriba que entra en la pared,
## dos abrazaderas y, dañado, óxido y una mancha de humedad abajo.
func _pipe(mb: MeshBuilder, repaired: bool) -> void:
	var h := size.y
	var r := minf(size.x, size.z) * 0.3
	var metal := Color(0.82, 0.83, 0.85) if repaired else Color(0.5, 0.48, 0.47)
	var joint := metal.darkened(0.15)
	mb.add_cylinder(r, h * 0.9, Vector3(0, -h * 0.03, 0), metal)
	for y: float in [-h * 0.3, h * 0.2]:
		mb.add_cylinder(r * 1.3, 0.04, Vector3(0, y, 0), joint)
	# Codo arriba que se mete en la pared.
	mb.add_sphere(r * 1.15, Vector3(0, h * 0.42, 0), joint, Vector3.ONE, 8, 4)
	mb.add_cylinder(r, size.z * 0.5, Vector3(0, h * 0.42, -size.z * 0.25), metal, Vector3(PI * 0.5, 0, 0))
	for y: float in [-h * 0.12, h * 0.32]:
		mb.add_box(Vector3(r * 2.6, 0.02, size.z * 0.5), Vector3(0, y, -size.z * 0.22), Palette.color("hierro"))
	if not repaired:
		# Óxido en las uniones y humedad oscura debajo de la fuga.
		mb.add_cylinder(r * 1.32, 0.012, Vector3(0, -h * 0.3 + 0.016, 0), Palette.color("tierra"))
		mb.add_sphere(1.0, Vector3(0, -h * 0.38, -size.z * 0.45), Color(0.3, 0.28, 0.26), Vector3(r * 2.2, h * 0.14, 0.004), 10, 4)


## Tablero eléctrico contra la pared (la pared queda hacia -X): caja, puerta y tacos; dañado, la puerta
## entreabierta, cables sueltos colgando y un aviso de peligro. Arreglado, cerrado y limpio.
func _electric(mb: MeshBuilder, repaired: bool) -> void:
	var t := size.x
	var body := Color(0.86, 0.85, 0.8) if repaired else Color(0.55, 0.52, 0.42)
	mb.add_box(Vector3(t * 0.5, size.y * 0.9, size.z * 0.9), Vector3(-t * 0.2, 0, 0), body)
	if repaired:
		mb.add_box(Vector3(0.012, size.y * 0.84, size.z * 0.84), Vector3(t * 0.06, 0, 0), body.lightened(0.05))
		mb.add_box(Vector3(0.015, 0.06, 0.02), Vector3(t * 0.08, 0, size.z * 0.36), Palette.color("hierro"))
		return
	# Tacos (interruptores) a la vista.
	for row in 2:
		for k in 5:
			var c := Color(0.15, 0.15, 0.17) if (k + row) % 3 else Palette.color("cal_blanca")
			mb.add_box(Vector3(0.02, 0.06, 0.035), Vector3(t * 0.06, size.y * (0.18 - row * 0.2), -size.z * 0.3 + k * size.z * 0.13), c)
	# La puerta entreabierta (girada desde la bisagra del borde).
	var hinge := Vector3(t * 0.05, 0, size.z * 0.45)
	var door_w := size.z * 0.85
	var ang := -0.28
	var center := hinge + Vector3(sin(-ang) * door_w * 0.5, 0, -cos(ang) * door_w * 0.5)
	mb.add_box(Vector3(0.012, size.y * 0.84, door_w), center, body.darkened(0.08), Vector3(0, ang, 0))
	# Aviso de peligro en la puerta (triángulo amarillo).
	mb.add_prism(Vector3(0.1, 0.09, 0.01), center + Vector3(0.012, size.y * 0.22, 0), Palette.color("ocre"), Vector3(0, ang + PI * 0.5, 0))
	# Cables sueltos colgando por debajo.
	var cable_colors: Array[Color] = [Palette.color("teja"), Color(0.12, 0.12, 0.14), Palette.color("azul_anil")]
	for k in 3:
		var z := -size.z * 0.2 + k * size.z * 0.18
		mb.add_cylinder(0.006, size.y * 0.32, Vector3(t * 0.02, -size.y * 0.58, z), cable_colors[k], Vector3(0.0, 0, 0.18 * (k - 1)))


## Ejes de la mancha o la grieta: el más delgado es el de la pared (o el piso).
func _plane_axes() -> Array[Vector3]:
	if size.y <= size.x and size.y <= size.z:
		return [Vector3.RIGHT, Vector3.BACK, Vector3.UP]
	if size.x <= size.z:
		return [Vector3.BACK, Vector3.UP, Vector3.RIGHT]
	return [Vector3.RIGHT, Vector3.UP, Vector3.BACK]


func _span(axis: Vector3) -> float:
	return absf(axis.dot(size))


## Mancha: un solo polígono irregular (con discos encimados salían anillos, como monedas).
func _stain(mb: MeshBuilder, rng: RandomNumberGenerator) -> void:
	var ax := _plane_axes()
	var basis := Basis(ax[0], ax[2], ax[1])
	mb.add_mesh(stain_mesh(rng, _span(ax[0]) * 0.5, _span(ax[1]) * 0.5, color), Transform3D(basis, Vector3.ZERO))


## Polígono irregular plano (en X/Z, cara hacia arriba y hacia abajo) que cabe en rx x rz. Lo usa
## también la mancha del piso de la pescadería.
static func stain_mesh(rng: RandomNumberGenerator, rx: float, rz: float, tint: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 14
	var rim: Array[Vector3] = []
	for i in n:
		var ang := TAU * i / n
		var r := rng.randf_range(0.6, 1.0)
		rim.append(Vector3(cos(ang) * rx * r, 0, sin(ang) * rz * r))
	for face: float in [1.0, -1.0]:
		for i in n:
			var a := rim[i]
			var b := rim[(i + 1) % n]
			for v in ([Vector3.ZERO, b, a] if face > 0.0 else [Vector3.ZERO, a, b]):
				st.set_color(tint)
				st.set_normal(Vector3.UP * face)
				st.add_vertex(v + Vector3(0, 0.001 * face, 0))
	return st.commit()


## Baldosa rota: cuatro pedazos partidos desde un punto, uno hundido y otro levantado, con las
## grietas oscuras entre ellos.
func _broken_tile(mb: MeshBuilder, rng: RandomNumberGenerator) -> void:
	var hx := size.x * 0.5
	var hz := size.z * 0.5
	var center := Vector3(rng.randf_range(-hx, hx) * 0.3, 0, rng.randf_range(-hz, hz) * 0.3)
	var corners: Array[Vector3] = [Vector3(-hx, 0, -hz), Vector3(hx, 0, -hz), Vector3(hx, 0, hz), Vector3(-hx, 0, hz)]
	var tilts: Array[float] = [0.0, -0.04, 0.0, 0.05]
	var heights: Array[float] = [0.0, -0.004, 0.0, 0.006]
	for i in 4:
		var a := corners[i]
		var b := corners[(i + 1) % 4]
		var shard := SurfaceTool.new()
		shard.begin(Mesh.PRIMITIVE_TRIANGLES)
		var tint := color.lightened(0.06 * (i % 2))
		# Pedazo: triángulo entre el centro y un lado, un poco separado de los demás.
		var shrink := 0.92
		var c := (center + a + b) / 3.0
		# Orden del reloj visto desde arriba (al revés Godot descartaba la cara y no se veía).
		for v in [center, a, b]:
			var p: Vector3 = c + (v - c) * shrink
			shard.set_color(tint)
			shard.set_normal(Vector3.UP)
			shard.add_vertex(p + Vector3(0, size.y * 0.5 + 0.002, 0))
		var piece := shard.commit()
		var tilt := Basis(((b - a).normalized()), tilts[i])
		mb.add_mesh(piece, Transform3D(tilt, Vector3(0, heights[i], 0)))
	# Fondo oscuro que se ve por las grietas.
	mb.add_box(Vector3(size.x * 0.98, 0.004, size.z * 0.98), Vector3(0, -0.001, 0), color.darkened(0.55))


## Vidrio roto: el vidrio oscuro con grietas claras en estrella desde el golpe y un pedazo que falta.
func _broken_glass(mb: MeshBuilder, rng: RandomNumberGenerator) -> void:
	var ax := _plane_axes()
	var w := _span(ax[0])
	var h := _span(ax[1])
	var thick := _span(ax[2])
	var normal := ax[2]
	mb.add_box(size - normal.abs() * thick * 0.5, Vector3.ZERO, color)
	var hit := ax[0] * rng.randf_range(-w, w) * 0.2 + ax[1] * rng.randf_range(-h, h) * 0.2
	var crack := color.lightened(0.55)
	var out := ax[2] * (thick * 0.25 + 0.003)
	for i in 9:
		var ang := TAU * (i + rng.randf_range(-0.3, 0.3)) / 9.0
		var dir := ax[0] * cos(ang) + ax[1] * sin(ang)
		var length := rng.randf_range(0.25, 0.5) * minf(w, h)
		var seg := BoxMesh.new()
		seg.size = Vector3(0.01, 0.01, length)
		var look := Basis.looking_at(dir, ax[2])
		for side: float in [1.0, -1.0]:
			mb.add(seg, Transform3D(look, hit + dir * length * 0.5 + out * side), crack)
	# Pedazo que falta junto al golpe (se ve el hueco oscuro).
	var hole := PrismMesh.new()
	hole.size = Vector3(minf(w, h) * 0.22, minf(w, h) * 0.18, thick * 0.6)
	mb.add(hole, Transform3D(Basis.looking_at(normal, ax[1]), hit), Palette.color("azul_noche"))


## Grieta: tramos finos en zigzag a lo largo del lado más largo.
func _crack(mb: MeshBuilder, rng: RandomNumberGenerator) -> void:
	var ax := _plane_axes()
	var long_axis := ax[0] if _span(ax[0]) >= _span(ax[1]) else ax[1]
	var side_axis := ax[1] if long_axis == ax[0] else ax[0]
	var length := _span(long_axis)
	var n := 5
	var prev := long_axis * (-length * 0.5)
	for i in n:
		var t := float(i + 1) / n
		var next := long_axis * (-length * 0.5 + length * t) + side_axis * rng.randf_range(-0.05, 0.05)
		var mid := (prev + next) * 0.5
		var dir := next - prev
		var seg := BoxMesh.new()
		seg.size = Vector3(0.012, 0.012, dir.length() + 0.01)
		var basis := Basis.looking_at(dir.normalized(), ax[2] if absf(dir.normalized().dot(ax[2])) < 0.9 else ax[0])
		mb.add(seg, Transform3D(basis, mid), color)
		prev = next


## Basura: bolsa negra amarrada (si es oscura) o caja de cartón rota con las tapas abiertas.
func _trash(mb: MeshBuilder, rng: RandomNumberGenerator) -> void:
	var dark := color.get_luminance() < 0.3
	if dark:
		mb.add_sphere(1.0, Vector3(0, -size.y * 0.1, 0), color, Vector3(size.x * 0.5, size.y * 0.42, size.z * 0.5), 10, 5)
		mb.add_sphere(1.0, Vector3(0, size.y * 0.3, 0), color, Vector3(size.x * 0.18, size.y * 0.2, size.z * 0.18), 8, 4)
		mb.add_cylinder(size.x * 0.06, size.y * 0.16, Vector3(0, size.y * 0.42, 0), color)
		return
	var body := Vector3(size.x * 0.9, size.y * 0.75, size.z * 0.9)
	var tilt := rng.randf_range(-0.12, 0.12)
	mb.add_box(body, Vector3(0, -size.y * 0.125, 0), color, Vector3(0, 0, tilt))
	for side: float in [-1.0, 1.0]:
		mb.add_box(Vector3(size.x * 0.45, 0.01, size.z * 0.85), Vector3(side * size.x * 0.4, size.y * 0.3, 0), color.darkened(0.1),
			Vector3(0, 0, side * rng.randf_range(0.5, 0.9)))


func get_object_id() -> String:
	return name


func material_cost() -> float:
	return float(site.local.material_costs.get(task, 0.0)) if site and site.local else 0.0


func work_seconds() -> float:
	var base := float(site.local.task_seconds.get(task, 3.0)) if site and site.local else 3.0
	var effect := "clean_speed" if task == "dirt" else "repair_speed"
	return base / (GameState.tool_effect(effect) * GameState.work_speed_multiplier())


## Vidrio con luz de día (Paso 4 de la Fase 11): brilla un poco con el color del cielo. Solo el
## vidrio limpio o nuevo: el roto del local abandonado sigue oscuro con sus grietas (D-142).
const GLASS_GLOW := Color(0.78, 0.88, 1.0)
const GLASS_GLOW_ENERGY := 0.6


static func glow_glass(m: StandardMaterial3D) -> void:
	m.emission_enabled = true
	m.emission = GLASS_GLOW
	m.emission_energy_multiplier = GLASS_GLOW_ENERGY


## Marca el objeto como terminado (al cargar la partida, sin cobrar ni avisar).
func apply_done() -> void:
	done = true
	progress = 1.0
	if done_color.a <= 0.0:
		visible = false
		collision_layer = 0
	else:
		# El tubo y el tablero quedan como piezas nuevas (G6).
		if task in ["pipe", "electric"] and _mesh:
			var fixed := MeshBuilder.new()
			_fixture(fixed, true)
			_mesh.mesh = fixed.commit()
			_material.albedo_color = Color.WHITE
			if _particles:
				_particles.emitting = false
			return
		# Arreglado: vuelve a ser una pieza lisa del color nuevo (baldosa o vidrio nuevo, resane).
		if _material.vertex_color_use_as_albedo and _mesh:
			var box := BoxMesh.new()
			box.size = size
			_mesh.mesh = box
			_material.vertex_color_use_as_albedo = false
		_material.albedo_color = done_color
		_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if done_color.a < 1.0 \
			else BaseMaterial3D.TRANSPARENCY_DISABLED
		# La baldosa nueva queda como el resto del piso (el piso de abajo ya es de ese color): como
		# pieza aparte se veía como un cuadro de otro tono (revisión del Paso 3 de la Fase 11).
		if task == "tile":
			visible = false
			collision_layer = 0
		# El vidrio nuevo deja entrar la luz del día.
		if task == "window":
			glow_glass(_material)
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
	# Terminado: unas chispitas, como al limpiar en la pescadería (Fase 12, Paso 3).
	if is_inside_tree() and get_parent():
		var burst := AmbientFx.sparkle(Color(0.85, 0.95, 1.0) if task == "dirt" else Palette.color("dorado_moneda"), 10)
		get_parent().add_child(burst)
		burst.global_position = global_position + Vector3(0, 0.1, 0)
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
	if task == "dirt":
		if _puffs == null:
			_puffs = AmbientFx.work_puffs(Color(0.92, 0.95, 1.0))  # espuma de la esponja
			add_child(_puffs)
		_puffs.poke()
	# El golpe suena más seguido con mejor herramienta (como las manos).
	var speed := GameState.tool_effect("clean_speed" if task == "dirt" else "repair_speed") * GameState.work_speed_multiplier()
	Audio.play("scrub" if task in ["dirt", "paint"] else "hammer", -7.0, 0.08, clampf(0.3 / speed, 0.1, 0.45))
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
