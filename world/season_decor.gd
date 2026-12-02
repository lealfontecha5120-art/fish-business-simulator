class_name SeasonDecor
extends Node3D
## Decoración de la calle según la temporada de hoy (data/seasons/*.tres, campo `decor`):
## - "bunting": banderines de colores que cruzan la calle de fachada a fachada (Feria de
##   Bucaramanga, Semana Santa con morado y blanco).
## - "fish_racks": secaderos de bacalao al lado del muelle (temporada del skrei en Noruega).
## Todo se une en una sola malla (una llamada de dibujo) con MeshBuilder.

## Cada cuánto cruza una cuerda de banderines (metros, a lo largo de la calle).
const BUNTING_SPACING := 8.0
## Distancia entre banderines en la cuerda.
const FLAG_SPACING := 0.55
## Cuánto cuelga la cuerda en el centro.
const SAG := 0.7
## Largo de la calle que se decora (desde el centro, hacia cada lado).
const HALF_LENGTH := 34.0
## Secaderos: cada cuánto hay uno a lo largo del muelle y su largo.
const RACK_SPACING := 9.0
const RACK_LENGTH := 4.0

## Desde dónde hasta dónde cruzan los banderines (z de las fachadas norte y sur).
var span := Vector2(-7.0, 7.0)
## Altura donde se amarran los banderines en las fachadas.
var height := 3.8
## Dónde van los secaderos de pescado (z, entre la calle y el agua).
var racks_z := 11.0
## Temporada que está puesta ("" si ninguna).
var current := ""
## Banderines o pescados colgados (para las pruebas).
var pieces := 0

var _flag_mesh: PrismMesh
var _cord_mesh: BoxMesh


func _init() -> void:
	name = "SeasonDecor"
	_flag_mesh = PrismMesh.new()
	_flag_mesh.size = Vector3(0.34, 0.42, 0.02)
	_cord_mesh = BoxMesh.new()
	_cord_mesh.size = Vector3(0.025, 0.025, 1.0)


## Pone la decoración de la temporada activa hoy (o la quita si no hay temporada).
func refresh() -> void:
	var season := GameState.active_season()
	var wanted := season.id if season and season.decor != "" else ""
	if wanted == current:
		return
	for child in get_children():
		child.queue_free()
	current = wanted
	pieces = 0
	if season == null or wanted == "":
		return
	var mb := MeshBuilder.new()
	match season.decor:
		"bunting":
			_build_bunting(mb, season.decor_colors)
		"fish_racks":
			_build_racks(mb)
	if pieces > 0:
		# Los banderines y sus cuerdas se mecen con el viento (Paso 6); los secaderos no.
		var mi := mb.commit_to(self, "Decor", ArtMaterials.canvas() if season.decor == "bunting" else null)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func _build_bunting(mb: MeshBuilder, colors: Array[Color]) -> void:
	if colors.is_empty():
		colors = [Color(0.9608, 0.7725, 0.2588), Color(0.3098, 0.6039, 0.2902), Color(0.7098, 0.3294, 0.2275), Color(0.1804, 0.3059, 0.5608)]
	var color_index := 0
	var x := -HALF_LENGTH
	while x <= HALF_LENGTH + 0.01:
		var a := Vector3(x, height, span.x)
		var b := Vector3(x, height, span.y)
		var length := a.distance_to(b)
		var count := int(length / FLAG_SPACING)
		var previous := a
		for i in range(1, count + 1):
			var t := float(i) / float(count + 1)
			var p := _cord_point(a, b, t)
			_add_cord(mb, previous, p)
			# Banderín colgando de la cuerda, con la punta hacia abajo.
			var flag_xform := Transform3D(Basis(Vector3.FORWARD, PI) * Basis(Vector3.UP, PI * 0.5), p + Vector3(0, -0.22, 0))
			mb.add(_flag_mesh, flag_xform, colors[color_index % colors.size()])
			color_index += 1
			pieces += 1
			previous = p
		_add_cord(mb, previous, b)
		x += BUNTING_SPACING


## Punto de la cuerda: recta entre las fachadas, colgando más en el centro.
func _cord_point(a: Vector3, b: Vector3, t: float) -> Vector3:
	return a.lerp(b, t) - Vector3(0, SAG * 4.0 * t * (1.0 - t), 0)


func _add_cord(mb: MeshBuilder, from: Vector3, to: Vector3) -> void:
	var d := to - from
	if d.length() < 0.001:
		return
	var basis := Basis.looking_at(d.normalized(), Vector3.UP if absf(d.normalized().y) < 0.99 else Vector3.RIGHT)
	basis = basis * Basis.from_scale(Vector3(1, 1, d.length()))
	mb.add(_cord_mesh, Transform3D(basis, (from + to) * 0.5), Color(0.2, 0.2196, 0.2471))


## Secaderos de bacalao (hjell): patas en A en cada punta, un palo largo arriba y los
## pescados colgando en pares, uno a cada lado del palo.
func _build_racks(mb: MeshBuilder) -> void:
	var wood := Color(0.4824, 0.3529, 0.2353)
	var fish_color := Color(0.6275, 0.549, 0.4549)
	var pole := BoxMesh.new()
	pole.size = Vector3(0.1, 2.7, 0.1)
	var bar := BoxMesh.new()
	bar.size = Vector3(RACK_LENGTH + 0.3, 0.09, 0.09)
	var fish := CapsuleMesh.new()
	fish.radius = 0.07
	fish.height = 0.75
	fish.radial_segments = 6
	fish.rings = 2
	var top := 2.5
	var x := -HALF_LENGTH + 2.0
	while x <= HALF_LENGTH - 2.0:
		# Se deja libre el frente de la carretilla.
		if absf(x) > 4.0:
			for end in [-0.5, 0.5]:
				var ex: float = x + end * RACK_LENGTH
				for lean: float in [-0.24, 0.24]:
					# Cada pata se inclina hacia la otra y se juntan arriba (forma de A).
					var center := Vector3(ex, top * 0.5, racks_z - sin(lean) * top * 0.5)
					mb.add(pole, Transform3D(Basis(Vector3.RIGHT, lean), center), wood)
			mb.add(bar, Transform3D(Basis(), Vector3(x, top, racks_z)), wood)
			var fx := x - RACK_LENGTH * 0.5 + 0.25
			while fx < x + RACK_LENGTH * 0.5 - 0.2:
				for side in [-0.09, 0.09]:
					mb.add(fish, Transform3D(Basis(Vector3.RIGHT, side), Vector3(fx, top - 0.42, racks_z + side)),
						fish_color.darkened(randf_range(0.0, 0.2)))
					pieces += 1
				fx += 0.28
		x += RACK_SPACING
