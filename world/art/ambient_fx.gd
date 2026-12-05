class_name AmbientFx
extends RefCounted
## Partículas de ambiente (Paso 6, docs/ESTILO.md), todas pequeñas y baratas (CPUParticles3D, una
## llamada de dibujo cada una, sin sombra, apagadas a lo lejos):
## - flores amarillas que caen de los guayacanes del barrio;
## - humo de las chimeneas de Noruega;
## - salpicaduras de la lluvia en el piso alrededor del jugador;
## - polvo que flota en el local abandonado mientras está sucio;
## - moscas sobre la basura del local abandonado;
## - polvo o espuma mientras se limpia (sale solo mientras se trabaja);
## - vapor frío y gotas que caen del hielo de la carretilla (solo si hay hielo).
## Es solo dibujo: no cambia nada del juego.

const FAR := 50.0


static func _material(unshaded := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.9
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


## Las partículas de ambiente que siguen saliendo todo el rato (flores, humo, polvo, moscas, el hielo)
## solo se mueven mientras se ven (Fase 12, G2): fuera de la pantalla, o más lejos de lo que se dibujan,
## se quedan quietas y no gastan CPU ni se suben a la tarjeta de video. `reach` es la caja (alrededor de
## quien las echa) por donde andan.
static func pause_offscreen(p: CPUParticles3D, reach: AABB) -> void:
	var pause := OnScreenPause.new()
	pause.name = "OnScreen"
	pause.aabb = reach
	p.add_child(pause)


## Detiene a su padre (unas partículas) mientras no se ve: apenas sale de la pantalla (o vuelve) se entera
## por la señal y, cada cuarto de segundo, mira si quedó más lejos de lo que se dibuja.
class OnScreenPause extends VisibleOnScreenNotifier3D:
	const CHECK_SECONDS := 0.25
	## Sin pantalla, todas andan (las pruebas que revisan el pausado lo apagan un momento).
	static var headless_always_on := true
	var _check := 0.0

	func _ready() -> void:
		# Sigue andando aunque su padre esté detenido (si no, no podría volver a encenderlo).
		process_mode = Node.PROCESS_MODE_ALWAYS
		screen_entered.connect(_update)
		screen_exited.connect(_update)
		_update()

	func _process(delta: float) -> void:
		_check -= delta
		if _check <= 0.0:
			_check = CHECK_SECONDS
			_update()

	func _update() -> void:
		var p := get_parent() as GeometryInstance3D
		if p == null:
			return
		# Sin pantalla nada está "en pantalla": se dejan andar todas (la medición de CPU mide lo peor, como
		# en G0; G2, ronda 1).
		if headless_always_on and DisplayServer.get_name() == "headless":
			if p.process_mode != Node.PROCESS_MODE_INHERIT:
				p.process_mode = Node.PROCESS_MODE_INHERIT
			return
		var on := is_on_screen()
		if on and p.visibility_range_end > 0.0:
			var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
			on = cam != null and cam.global_position.distance_to(p.global_position) \
				< p.visibility_range_end + p.visibility_range_end_margin
		var mode := Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
		if p.process_mode != mode:
			p.process_mode = mode


static func _base(name: String, amount: int, lifetime: float, follow_quality := true) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = name
	# La cantidad de las de ambiente sigue la calidad (G3): `amount` es la de Media. Las que avisan de algo
	# (confeti, destellos) salen siempre iguales.
	if follow_quality:
		Settings.follow_quality(p, amount)
	else:
		# Las que avisan de algo (confeti, destellos) salen siempre, pero con "Menos movimiento" son menos y más
		# lentas (Fase 22, P-59).
		p.amount = Settings.scaled_amount(amount, Settings.CALM_PARTICLES) if UIStyle.reduce_motion() else amount
		if UIStyle.reduce_motion():
			p.speed_scale = 0.6
	p.lifetime = lifetime
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_range_end = FAR
	return p


## Curva de 0 a 1 y de vuelta a 0 (aparece y se desvanece).
static func _fade_curve() -> Gradient:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.15, Color(1, 1, 1, 1))
	g.add_point(0.8, Color(1, 1, 1, 1))
	return g


## Flores del guayacán: pétalos amarillos que caen despacio y dando vueltas bajo la copa.
static func petals(at: Vector3, radius: float) -> CPUParticles3D:
	var p := _base("Petals", 10, 7.0)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.05, 0.04)
	quad.material = _material()
	(quad.material as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	p.mesh = quad
	p.position = at
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(radius, 0.3, radius)
	p.direction = Vector3(1, -0.3, 0.2)
	p.spread = 60.0
	p.gravity = Vector3(0, -0.35, 0)
	p.initial_velocity_min = 0.05
	p.initial_velocity_max = 0.25
	p.damping_min = 0.2
	p.damping_max = 0.4
	p.angular_velocity_min = -180.0
	p.angular_velocity_max = 180.0
	p.particle_flag_rotate_y = true
	p.color = Palette.color("ocre").lightened(0.15)
	# Se desvanecen antes de llegar al piso (no lo atraviesan).
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.1, Color(1, 1, 1, 1))
	fade.add_point(0.6, Color(1, 1, 1, 1))
	p.color_ramp = fade
	p.preprocess = 7.0
	pause_offscreen(p, AABB(Vector3(-radius - 1.5, -5.0, -radius - 1.5), Vector3(radius * 2.0 + 3.0, 6.0, radius * 2.0 + 3.0)))
	return p


## Humo de chimenea: bolitas grises que suben, crecen y se deshacen.
static func smoke(at: Vector3) -> CPUParticles3D:
	var p := _base("Smoke", 8, 4.0)
	var sphere := SphereMesh.new()
	sphere.radius = 0.18
	sphere.height = 0.36
	sphere.radial_segments = 8
	sphere.rings = 4
	sphere.material = _material()
	p.mesh = sphere
	p.position = at
	p.direction = Vector3(0.3, 1, 0)
	p.spread = 12.0
	p.gravity = Vector3(0.12, 0.05, 0)
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 0.6
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.5))
	grow.add_point(Vector2(1, 2.2))
	p.scale_amount_curve = grow
	p.color = Palette.color("acera").lightened(0.2)
	p.color_ramp = _fade_curve()
	p.preprocess = 4.0
	pause_offscreen(p, AABB(Vector3(-1.5, -0.5, -1.5), Vector3(4.5, 4.5, 3.0)))
	return p


## Salpicaduras de la lluvia en el piso: anillos planos que crecen y se borran.
static func rain_splash() -> CPUParticles3D:
	var p := _base("RainSplash", 70, 0.35)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.035
	ring.outer_radius = 0.05
	ring.rings = 8
	ring.ring_segments = 3
	ring.material = _material(true)
	p.mesh = ring
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(7.0, 0.0, 7.0)
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.0
	p.initial_velocity_max = 0.0
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.3))
	grow.add_point(Vector2(1, 1.6))
	p.scale_amount_curve = grow
	p.color = Color(0.85, 0.9, 0.95, 0.55)
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = fade
	p.emitting = false
	return p


## Polvo que flota en la luz de un interior sucio.
static func dust(center: Vector3, extents: Vector3) -> CPUParticles3D:
	var p := _base("Dust", 40, 8.0)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.012, 0.012)
	quad.material = _material(true)
	(quad.material as StandardMaterial3D).billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	p.mesh = quad
	p.position = center
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = extents
	p.gravity = Vector3(0, -0.01, 0)
	p.direction = Vector3(0, 1, 0)
	p.spread = 180.0
	p.initial_velocity_min = 0.02
	p.initial_velocity_max = 0.06
	p.color = Color(1.0, 0.95, 0.82, 0.5)
	p.color_ramp = _fade_curve()
	p.preprocess = 8.0
	pause_offscreen(p, AABB(-extents - Vector3.ONE * 0.5, extents * 2.0 + Vector3.ONE))
	return p


## Moscas zumbando sobre la basura: puntos oscuros que cambian de rumbo todo el tiempo.
static func flies(at: Vector3) -> CPUParticles3D:
	var p := _base("Flies", 5, 1.2)
	var box := BoxMesh.new()
	box.size = Vector3(0.012, 0.008, 0.016)
	box.material = _material(true)
	p.mesh = box
	p.position = at
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.25
	p.direction = Vector3(0, 0.3, 1)
	p.spread = 180.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 0.8
	p.color = Palette.color("asfalto").darkened(0.5)
	# Aparecen y se van poco a poco (antes vivían 0,6 s y parpadeaban).
	p.color_ramp = _fade_curve()
	p.preprocess = 1.0
	pause_offscreen(p, AABB(Vector3(-1.3, -1.3, -1.3), Vector3(2.6, 2.6, 2.6)))
	return p


## Partículas que salen mientras se trabaja y se apagan solas un momento después (polvo o espuma
## al limpiar). Hay que llamar poke() en cada cuadro de trabajo.
class WorkPuffs extends CPUParticles3D:
	var _left := 0.0

	func _ready() -> void:
		set_process(false)

	func poke() -> void:
		_left = 0.2
		emitting = true
		set_process(true)

	func _process(delta: float) -> void:
		_left -= delta
		if _left <= 0.0:
			emitting = false
			set_process(false)


## Partículas que solo salen mientras la carretilla tiene hielo (lo mira una vez por segundo).
class CartIceFx extends CPUParticles3D:
	var cart: Node
	var _check := 0.0

	func _process(delta: float) -> void:
		_check -= delta
		if _check <= 0.0:
			_check = 1.0
			emitting = cart != null and is_instance_valid(cart) and float(cart.get("ice_level")) > 0.0


## Polvo (o espuma) al limpiar: bolitas que saltan y se deshacen.
static func work_puffs(color: Color) -> WorkPuffs:
	var p := WorkPuffs.new()
	p.name = "WorkPuffs"
	p.amount = 12
	p.lifetime = 0.7
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sphere := SphereMesh.new()
	sphere.radius = 0.03
	sphere.height = 0.06
	sphere.radial_segments = 6
	sphere.rings = 3
	sphere.material = _material()
	p.mesh = sphere
	p.emitting = false
	p.position = Vector3(0, 0.05, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.15
	p.direction = Vector3.UP
	p.spread = 50.0
	p.gravity = Vector3(0, -1.5, 0)
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 0.9
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.6))
	grow.add_point(Vector2(1, 1.8))
	p.scale_amount_curve = grow
	p.color = color
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0.9))
	fade.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = fade
	return p


## Vapor frío sobre el hielo: velos blancos que suben despacio y se abren.
static func ice_vapor(cart: Node, center: Vector3, extents: Vector3) -> CartIceFx:
	var p := CartIceFx.new()
	p.name = "IceVapor"
	p.cart = cart
	p.amount = 4
	p.lifetime = 2.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_range_end = 25.0
	var sphere := SphereMesh.new()
	sphere.radius = 0.05
	sphere.height = 0.06
	sphere.radial_segments = 8
	sphere.rings = 4
	sphere.material = _material(true)
	p.mesh = sphere
	p.position = center
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = extents
	p.direction = Vector3.UP
	p.spread = 25.0
	p.gravity = Vector3(0, 0.02, 0)
	p.initial_velocity_min = 0.04
	p.initial_velocity_max = 0.1
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.5))
	grow.add_point(Vector2(1, 2.0))
	p.scale_amount_curve = grow
	# Velo apenas visible: si se nota mucho parecen bolas flotando sobre el pescado.
	p.color = Color(0.94, 0.97, 1.0, 0.1)
	p.color_ramp = _fade_curve()
	p.preprocess = 2.0
	pause_offscreen(p, AABB(-extents - Vector3(0.4, 0.2, 0.4), extents * 2.0 + Vector3(0.8, 1.2, 0.8)))
	return p


## Gotas de agua del hielo que se derrite, cayendo del borde de la bandeja.
static func ice_drips(cart: Node, at: Vector3, extents: Vector3) -> CartIceFx:
	var p := CartIceFx.new()
	p.name = "IceDrips"
	p.cart = cart
	p.amount = 3
	p.lifetime = 0.45
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_range_end = 15.0
	var drop := SphereMesh.new()
	drop.radius = 0.011
	drop.height = 0.03
	drop.radial_segments = 6
	drop.rings = 3
	var m := _material()
	m.roughness = 0.1
	m.metallic_specular = 0.8
	drop.material = m
	p.mesh = drop
	p.position = at
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = extents
	p.direction = Vector3.DOWN
	p.spread = 0.0
	p.initial_velocity_min = 0.0
	p.initial_velocity_max = 0.1
	p.color = Color(0.75, 0.88, 1.0, 0.8)
	pause_offscreen(p, AABB(-extents - Vector3(0.3, 0.8, 0.3), extents * 2.0 + Vector3(0.6, 1.0, 0.6)))
	return p



## Confeti de la primera venta (Fase 12, Paso 2): un estallido corto de papelitos con los colores de la
## paleta que cae y se borra solo. Es solo dibujo.
static func confetti() -> CPUParticles3D:
	var p := _base("Confetti", 90, 2.2, false)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.13, 0.09)
	quad.material = _material(true)
	(quad.material as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	p.mesh = quad
	p.one_shot = true
	p.explosiveness = 0.95
	p.direction = Vector3.UP
	p.spread = 75.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 3.6
	p.gravity = Vector3(0, -5.0, 0)
	p.damping_min = 0.6
	p.damping_max = 1.2
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.particle_flag_rotate_y = true
	var colors := Gradient.new()
	colors.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	colors.set_color(0, Palette.color("dorado_moneda"))
	colors.set_color(1, Palette.color("azul_cielo"))
	colors.add_point(0.25, Palette.color("coral"))
	colors.add_point(0.5, Palette.color("naranja_pez"))
	colors.add_point(0.75, Palette.color("menta"))
	p.color_initial_ramp = colors
	p.color_ramp = _fade_curve()
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


## Chispitas cortas al terminar algo (un paso en la tabla, una mancha limpia, hielo nuevo): pocas
## piezas del color de lo que se hizo que saltan y se borran solas (Fase 12, Paso 3). Solo dibujo.
static func sparkle(color: Color, amount := 14) -> CPUParticles3D:
	var p := _base("Sparkle", amount, 0.6, false)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.035, 0.035)
	quad.material = _material(true)
	(quad.material as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	p.mesh = quad
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 1.6
	p.gravity = Vector3(0, -3.0, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	p.color = color
	p.color_ramp = _fade_curve()
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


## Fase 19: chispitas en un lugar preciso. Se apagan, se ubican y recién ahí se encienden: si se agregan encendidas
## y después se mueven, la primera tanda sale desde el origen del padre (en la finca, a metros de la estación).
## `at` va en las coordenadas del mundo.
static func sparkle_at(parent: Node3D, at: Vector3, color: Color, amount := 14, size := 1.0) -> CPUParticles3D:
	var p := sparkle(color, amount)
	p.scale_amount_min *= size
	p.scale_amount_max *= size
	return start_at(parent, p, at)


## Pone unas partículas de una sola tanda (chispitas, confeti) en `at` (coordenadas del mundo) y recién ahí las
## enciende. Antes se agregaban encendidas y después se movían: la tanda salía desde el origen del padre y, por
## ejemplo, las monedas de cada venta no se veían junto al cliente.
static func start_at(parent: Node, p: CPUParticles3D, at: Vector3) -> CPUParticles3D:
	p.emitting = false
	p.position = (parent as Node3D).to_local(at) if parent is Node3D and parent.is_inside_tree() else at
	parent.add_child(p)
	p.restart()
	return p
