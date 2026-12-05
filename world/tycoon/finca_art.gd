class_name FincaArt
extends RefCounted
## Fase 20 (P-03, D-342): la pasada de arte del segundo acto. Todo hecho en el código con MeshBuilder (sin archivos
## nuevos): los cerros del fiordo con crestas y nieve, la aurora en cortinas, la exportadora llena (estanterías, cajas
## de exportación, contenedores, la oficina, un montacargas, gente y lámparas), el muelle con tablas, bitas, defensas,
## redes y una grúa de verdad, los barcos con casco de proa afilada y cabina con ventanas, y el barco de carga con su
## puente y contenedores. Cada grupo de piezas fijas va en una sola malla (una llamada de dibujo).

## Los cerros: una grilla con ruido (crestas) detrás del fiordo y a los dos lados, de caras planas.
const RANGE_X := Vector2(-170.0, 170.0)
const RANGE_Z := Vector2(-196.0, -40.0)
const GRID_STEP := 7.5
## La orilla del fiordo: el agua llega hasta aquí (z) en el medio; a los lados los cerros se acercan.
const SHORE_MID := -97.0
const SHORE_SIDE := -50.0
## Lo de adentro de la exportadora se apaga lejos (y sigue la distancia de dibujo de la calidad); la gente, antes.
const PROPS_RANGE := 55.0
const PEOPLE_RANGE := 35.0


static func _c(id: String) -> Color:
	return Palette.color(id)


## Un número entre 0 y 1 que siempre sale igual para (i, j) (las piezas no cambian de una carga a otra).
static func _hash(i: float, j: float) -> float:
	return fposmod(sin(i * 127.1 + j * 311.7) * 43758.5453, 1.0)


# --- Los cerros -----------------------------------------------------------------------------------------------

static func _noise() -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = 20
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = 0.017
	n.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	n.fractal_octaves = 3
	return n


## Alto del cerro en (x, z): nada en el agua, sube desde la orilla y las crestas salen del ruido.
static func mountain_height(noise: FastNoiseLite, x: float, z: float) -> float:
	var side := clampf((absf(x) - 72.0) / 40.0, 0.0, 1.0)
	var shore := lerpf(SHORE_MID, SHORE_SIDE, side * side * (3.0 - 2.0 * side))
	var depth := shore - z
	if depth <= 0.0:
		return -3.0
	var rise := smoothstep(0.0, 28.0, depth)
	var ridge := noise.get_noise_2d(x, z) * 0.5 + 0.5
	var big := noise.get_noise_2d(x * 0.3 + 400.0, z * 0.3 - 200.0) * 0.5 + 0.5
	return rise * (5.0 + 22.0 * ridge + 24.0 * big) - 3.0 * (1.0 - rise)


## Los cerros alrededor del fiordo (antes, siete conos lisos): caras planas de roca, nieve en lo alto y en las
## repisas, y bosque oscuro al pie.
static func mountains(mb: MeshBuilder) -> int:
	var noise := _noise()
	var nx := int((RANGE_X.y - RANGE_X.x) / GRID_STEP)
	var nz := int((RANGE_Z.y - RANGE_Z.x) / GRID_STEP)
	var rows: Array[PackedVector3Array] = []
	for j in nz + 1:
		var row := PackedVector3Array()
		for i in nx + 1:
			# Los puntos de adentro se corren un poco: así las caras no quedan en cuadrícula.
			var inner := i > 0 and i < nx and j > 0 and j < nz
			var x := RANGE_X.x + i * GRID_STEP + ((_hash(i, j) - 0.5) * GRID_STEP * 0.6 if inner else 0.0)
			var z := RANGE_Z.x + j * GRID_STEP + ((_hash(i + 31, j + 17) - 0.5) * GRID_STEP * 0.6 if inner else 0.0)
			row.append(Vector3(x, mountain_height(noise, x, z), z))
		rows.append(row)
	var rock := _c("roca")
	var snow := _c("blanco_nordico")
	var forest := _c("verde_colonial").darkened(0.45)
	var faces := 0
	for j in nz:
		for i in nx:
			var a := rows[j][i]
			var b := rows[j][i + 1]
			var c := rows[j + 1][i]
			var d := rows[j + 1][i + 1]
			# La diagonal cambia de lado de una celda a otra.
			var tris := [[a, b, d], [a, d, c]] if (i + j) % 2 == 0 else [[a, b, c], [b, d, c]]
			for t: Array in tris:
				var p0: Vector3 = t[0]
				var p1: Vector3 = t[1]
				var p2: Vector3 = t[2]
				if p0.y < -0.5 and p1.y < -0.5 and p2.y < -0.5:
					continue
				var mid := (p0 + p1 + p2) / 3.0
				var n := (p2 - p0).cross(p1 - p0).normalized()
				if n.y < 0.0:
					n = -n
				var k := _hash(mid.x * 0.37, mid.z * 0.53)
				var snow_line := 24.0 + 7.0 * sin(mid.x * 0.045) + 5.0 * k
				var color := rock.darkened(0.04 + 0.16 * k).lerp(Color(0.55, 0.6, 0.7), 0.08)
				if (mid.y > snow_line and n.y > 0.3) or (mid.y > snow_line - 9.0 and n.y > 0.78):
					color = snow.darkened(0.03 * k)
				elif mid.y < 6.0 + 4.0 * k and n.y > 0.55:
					color = forest.lightened(0.12 * k)
				mb.add_triangle(p0, p1, p2, color, Vector3.UP)
				faces += 1
	# Nieve a los dos lados de la finca (antes se veía el vacío entre el terreno y los cerros).
	for side in [-1.0, 1.0]:
		mb.add_box(Vector3(100, 0.1, 140), Vector3(side * 120.0, -0.1, -10.0), snow.darkened(0.04))
	return faces


# --- La aurora ------------------------------------------------------------------------------------------------

## Las cortinas de la aurora (antes, un plano con una mancha verde): 2 o 3 cintas que se pliegan, cada una con su
## brillo. El sombreador hace las rayas, el borde de abajo brillante y el color que sube al violeta.
## Las cintas: [alto de la base, corrimiento en z, alto, brillo, semilla, largo].
const AURORA_RIBBONS := [[0.0, 0.0, 30.0, 1.0, 0.13, 250.0], [9.0, -26.0, 24.0, 0.7, 0.47, 210.0],
	[-5.0, 20.0, 18.0, 0.55, 0.81, 170.0]]


static func aurora_mesh(ribbons: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cols := 120
	var base := 0
	for r in clampi(ribbons, 1, AURORA_RIBBONS.size()):
		var d: Array = AURORA_RIBBONS[r]
		var seed: float = d[4]
		var length: float = d[5]
		for i in cols + 1:
			var u := float(i) / cols
			var x := (u - 0.5) * length + (seed - 0.5) * 30.0
			var z: float = d[1] + sin(x * 0.022 + seed * 9.0) * 14.0 + sin(x * 0.061 + seed * 3.0) * 5.0
			var y0: float = d[0] + sin(x * 0.013 + seed * 5.0) * 6.0
			for k in 2:
				st.set_color(Color(seed, d[3], 0.0, 1.0))
				st.set_uv(Vector2(u, float(k)))
				st.set_normal(Vector3.BACK)
				st.add_vertex(Vector3(x, y0 + k * float(d[2]), z))
		for i in cols:
			var t := base + i * 2
			for index in [t, t + 1, t + 2, t + 2, t + 1, t + 3]:
				st.add_index(index)
		base += (cols + 1) * 2
	return st.commit()


# --- Ayudas ---------------------------------------------------------------------------------------------------

static func _box(mb: MeshBuilder, xf: Transform3D, size: Vector3, pos: Vector3, color: Color, rot := Vector3.ZERO) -> void:
	var box := BoxMesh.new()
	box.size = size
	mb.add(box, xf * Transform3D(Basis.from_euler(rot), pos), color)


static func _cyl(mb: MeshBuilder, xf: Transform3D, radius: float, height: float, pos: Vector3, color: Color,
		rot := Vector3.ZERO, top := -1.0) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius if top < 0.0 else top
	cyl.bottom_radius = radius
	cyl.height = height
	cyl.radial_segments = 10
	cyl.rings = 1
	mb.add(cyl, xf * Transform3D(Basis.from_euler(rot), pos), color)


static func _ring(mb: MeshBuilder, xf: Transform3D, inner: float, outer: float, pos: Vector3, color: Color, rot := Vector3.ZERO) -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = inner
	torus.outer_radius = outer
	torus.rings = 16
	torus.ring_segments = 6
	mb.add(torus, xf * Transform3D(Basis.from_euler(rot), pos), color)


## Material de las lámparas (brillan solas, sin luz que las ilumine): una sola llamada de dibujo por grupo.
static func glow_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	return m


## Un contenedor de 20 pies (6,06 × 2,44 × 2,59 m) con sus costillas, el marco, las esquinas y las barras de las
## puertas (en la punta +z, o +x si va a lo largo de x).
static func container(mb: MeshBuilder, xf: Transform3D, base: Vector3, color: Color, rib_step := 0.34) -> void:
	var length := 6.06
	var w := 2.44
	var h := 2.59
	var frame := color.darkened(0.35)
	var rib := color.darkened(0.14)
	_box(mb, xf, Vector3(w - 0.08, h - 0.1, length - 0.1), base + Vector3(0, h * 0.5, 0), color)
	var ribs := int((length - 0.6) / rib_step)
	for i in ribs + 1:
		var z := -length * 0.5 + 0.3 + i * (length - 0.6) / ribs
		for side in [-1.0, 1.0]:
			_box(mb, xf, Vector3(0.05, h - 0.32, 0.13), base + Vector3(side * (w * 0.5 - 0.02), h * 0.5, z), rib)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_box(mb, xf, Vector3(0.16, h, 0.16), base + Vector3(sx * (w * 0.5 - 0.08), h * 0.5, sz * (length * 0.5 - 0.08)), frame)
		for y in [0.08, h - 0.08]:
			_box(mb, xf, Vector3(0.12, 0.16, length), base + Vector3(sx * (w * 0.5 - 0.06), y, 0), frame)
	for sz in [-1.0, 1.0]:
		for y in [0.08, h - 0.08]:
			_box(mb, xf, Vector3(w, 0.16, 0.12), base + Vector3(0, y, sz * (length * 0.5 - 0.06)), frame)
	# Las puertas: la raya del medio y las cuatro barras de cierre con sus manijas.
	_box(mb, xf, Vector3(0.04, h - 0.3, 0.04), base + Vector3(0, h * 0.5, length * 0.5 - 0.02), frame)
	for x in [-0.85, -0.35, 0.35, 0.85]:
		_box(mb, xf, Vector3(0.05, h - 0.35, 0.05), base + Vector3(x, h * 0.5, length * 0.5 + 0.02), _c("hierro"))
		_box(mb, xf, Vector3(0.05, 0.05, 0.16), base + Vector3(x, h * 0.42, length * 0.5 + 0.08), _c("hierro"))


## Una tarima con cajas blancas de exportación (las de pescado, de icopor) y la etiqueta del color del producto.
static func pallet(mb: MeshBuilder, xf: Transform3D, pos: Vector3, label: Color, layers := 4, rot := 0.0) -> void:
	var px := xf * Transform3D(Basis.from_euler(Vector3(0, rot, 0)), pos)
	var wood := _c("madera_clara")
	_box(mb, px, Vector3(1.0, 0.05, 1.2), Vector3(0, 0.125, 0), wood)
	for x in [-0.42, 0, 0.42]:
		_box(mb, px, Vector3(0.12, 0.1, 1.2), Vector3(x, 0.05, 0), wood.darkened(0.2))
	var white := _c("blanco_hueso")
	var seam := white.darkened(0.22)
	var h := 0.26
	for k in layers:
		var y := 0.15 + h * k
		for i in 2:
			for j in 2:
				var at := Vector3(-0.24 + 0.48 * i, y + h * 0.5, -0.29 + 0.58 * j)
				_box(mb, px, Vector3(0.46, h - 0.02, 0.56), at, white.darkened(0.04 * ((i + j + k) % 2)))
		_box(mb, px, Vector3(1.0, 0.02, 1.18), Vector3(0, y + 0.005, 0), seam)
		# La etiqueta del producto en las cajas de afuera.
		_box(mb, px, Vector3(0.2, 0.1, 0.02), Vector3(-0.24, y + h * 0.5, 0.59), label)
		_box(mb, px, Vector3(0.02, 0.1, 0.2), Vector3(0.49, y + h * 0.5, 0.29), label)


## Un montacargas quieto (como el del surtidor) con una tarima subida.
static func forklift_prop(mb: MeshBuilder, xf: Transform3D, lift: float, label: Color) -> void:
	var yellow := _c("dorado_moneda")
	var dark := _c("hierro")
	_box(mb, xf, Vector3(0.9, 0.55, 1.4), Vector3(0, 0.45, 0.1), yellow)
	_box(mb, xf, Vector3(0.86, 0.4, 0.35), Vector3(0, 0.55, 0.75), dark)
	for x in [-0.4, 0.4]:
		for z in [-0.35, 0.55]:
			_box(mb, xf, Vector3(0.05, 2.0, 0.05), Vector3(x, 1.725, z), dark)
	_box(mb, xf, Vector3(0.9, 0.05, 1.0), Vector3(0, 2.75, 0.1), yellow)
	_box(mb, xf, Vector3(0.5, 0.05, 0.3), Vector3(0, 0.95, 0.5), dark.lightened(0.2))
	for x in [-0.46, 0.46]:
		for z in [-0.45, 0.6]:
			_cyl(mb, xf, 0.2, 0.14, Vector3(x, 0.2, z), dark.darkened(0.5), Vector3(0, 0, PI * 0.5))
	for x in [-0.3, 0.3]:
		_box(mb, xf, Vector3(0.08, 2.3, 0.08), Vector3(x, 1.15, -0.72), dark)
	_box(mb, xf, Vector3(0.68, 0.06, 0.08), Vector3(0, 2.27, -0.72), dark)
	_box(mb, xf, Vector3(0.72, 0.42, 0.04), Vector3(0, 0.33 + lift, -0.78), dark)
	for x in [-0.3, 0.3]:
		_box(mb, xf, Vector3(0.1, 0.04, 1.11), Vector3(x, 0.12 + lift, -1.355), dark)
	pallet(mb, xf, Vector3(0, lift + 0.02, -1.4), label, 3, PI * 0.5)
	# Las luces del frente y la baliza naranja de arriba.
	_box(mb, xf, Vector3(0.12, 0.1, 0.12), Vector3(0, 2.83, 0.1), _c("naranja_pez"))


# --- La exportadora -------------------------------------------------------------------------------------------

## Lo de adentro de la exportadora (antes, paredes y columnas solas): estanterías con tarimas, tarimas listas para
## salir, tres contenedores, la oficina con su escritorio, un montacargas, la báscula, cerchas y lámparas, el letrero
## grande en la pared del fondo, dos luces y tres personas trabajando. Va en `Contents`, que PlantSite muestra cuando
## la exportadora está comprada. Deja libre el pasillo del medio hasta el letrero de la flota (x 25 a 29).
static func export_interior(b: Node3D, r: Rect2) -> Node3D:
	var root := Node3D.new()
	root.name = "Contents"
	b.add_child(root)
	var x0 := r.position.x + 0.15
	var x1 := r.end.x - 0.15
	var zb := r.position.y + 0.15
	var zf := r.end.y
	var cx := r.get_center().x
	var h := FincaBuilder.SHED_MAX.y
	var xf := Transform3D.IDENTITY
	var mb := MeshBuilder.new()
	var glow := MeshBuilder.new()
	var labels: Array[Color] = []
	for li in 8:
		labels.append(PlantLineView.line_accent(li))
	var gold := _c("dorado_moneda")
	# El piso: el pasillo marcado y la zona de carga rayada frente a los contenedores.
	for x in [cx - 2.2, cx + 2.2]:
		mb.add_flat_rect(Vector3(x, 0.03, (zb + 2.4 + zf) * 0.5), Vector2(0.12, zf - zb - 2.6), gold)
	for i in 7:
		mb.add_flat_quad(Vector3(x1 - 4.2, 0.03, zb + 9.6 + i * 0.8), Vector2(0.18, 1.6), PI * 0.25, gold)
	# Un zócalo gris en las paredes (lo de abajo se ensucia).
	var plinth := _c("hierro").lightened(0.25)
	mb.add_box(Vector3(0.04, 1.0, zf - zb), Vector3(x0 + 0.02, 0.5, (zb + zf) * 0.5), plinth)
	mb.add_box(Vector3(0.04, 1.0, zf - zb), Vector3(x1 - 0.02, 0.5, (zb + zf) * 0.5), plinth)
	mb.add_box(Vector3(x1 - x0, 1.0, 0.04), Vector3(cx, 0.5, zb + 0.02), plinth)
	# Las cerchas del techo, con sus diagonales.
	var steel := _c("hierro").lightened(0.1)
	for z in [zb + 3.5, zb + 7.5, zb + 11.5]:
		mb.add_box(Vector3(x1 - x0, 0.12, 0.12), Vector3(cx, h - 0.55, z), steel)
		mb.add_box(Vector3(x1 - x0, 0.1, 0.1), Vector3(cx, h - 0.08, z), steel)
		var n := 12
		for i in n:
			var xa := lerpf(x0, x1, float(i) / n)
			var xb := lerpf(x0, x1, float(i + 1) / n)
			var up := i % 2 == 0
			mb.add_beam(Vector3(xa, h - (0.55 if up else 0.08), z), Vector3(xb, h - (0.08 if up else 0.55), z), 0.06, steel)
	# Las estanterías contra la pared de la izquierda: cuatro tramos de tres pisos, con tarimas.
	var rack_x := x0 + 0.75
	var rack_z: Array[float] = [zb + 4.0, zb + 6.6, zb + 9.2, zb + 11.8, zb + 14.4]
	for z in rack_z:
		for x in [rack_x - 0.55, rack_x + 0.55]:
			mb.add_box(Vector3(0.09, 4.7, 0.09), Vector3(x, 2.35, z), _c("azul_anil"))
		for y in [1.5, 3.0]:
			mb.add_beam(Vector3(rack_x - 0.55, y - 1.2, z), Vector3(rack_x + 0.55, y, z), 0.04, _c("azul_anil"))
	for y in [0.0, 1.5, 3.0, 4.5]:
		if y > 0.0:
			for x in [rack_x - 0.55, rack_x + 0.55]:
				mb.add_box(Vector3(0.07, 0.13, rack_z[-1] - rack_z[0]), Vector3(x, y - 0.06, (rack_z[0] + rack_z[-1]) * 0.5), _c("naranja_pez"))
		if y < 4.5:
			for bay in 4:
				for k in 2:
					if (bay * 3 + k + int(y)) % 5 == 4:
						continue
					var at := Vector3(rack_x, y, rack_z[bay] + 0.66 + 1.28 * k)
					pallet(mb, xf, at, labels[(bay + k * 3 + int(y)) % 8], 3 if y > 0.0 else 4, PI * 0.5)
	# La oficina del fondo a la izquierda: vidrio con marco blanco, escritorio, computador, archivador y pizarra.
	var office_x := x0 + 5.6
	var office_z := zb + 3.2
	var frame := _c("blanco_nordico")
	var glass := _c("azul_cielo").lerp(_c("blanco_nordico"), 0.35)
	mb.add_box(Vector3(office_x - x0 - 1.3, 1.0, 0.1), Vector3(x0 + (office_x - x0 - 1.3) * 0.5, 0.5, office_z), frame)
	mb.add_box(Vector3(office_x - x0 - 1.3, 1.3, 0.04), Vector3(x0 + (office_x - x0 - 1.3) * 0.5, 1.65, office_z), glass)
	mb.add_box(Vector3(0.1, 1.0, office_z - zb), Vector3(office_x, 0.5, (zb + office_z) * 0.5), frame)
	mb.add_box(Vector3(0.04, 1.3, office_z - zb), Vector3(office_x, 1.65, (zb + office_z) * 0.5), glass)
	for p: Vector3 in [Vector3(x0 + 0.05, 0, office_z), Vector3(office_x - 1.3, 0, office_z), Vector3(office_x, 0, office_z), Vector3(office_x, 0, zb + 0.05)]:
		mb.add_box(Vector3(0.1, 2.4, 0.1), p + Vector3(0, 1.2, 0), frame)
	mb.add_box(Vector3(office_x - x0, 0.1, 0.1), Vector3((x0 + office_x) * 0.5, 2.35, office_z), frame)
	var desk := Vector3(x0 + 2.4, 0, zb + 1.5)
	mb.add_box(Vector3(1.7, 0.06, 0.8), desk + Vector3(0, 0.76, 0), _c("madera_clara"))
	for dx in [-0.8, 0.8]:
		mb.add_box(Vector3(0.06, 0.74, 0.76), desk + Vector3(dx, 0.37, 0), _c("hierro"))
	mb.add_box(Vector3(0.62, 0.4, 0.04), desk + Vector3(0.2, 1.06, -0.15), _c("azul_noche"))
	mb.add_box(Vector3(0.08, 0.2, 0.08), desk + Vector3(0.2, 0.86, -0.15), _c("hierro"))
	mb.add_box(Vector3(0.45, 0.02, 0.16), desk + Vector3(0.2, 0.8, 0.15), _c("hierro"))
	mb.add_box(Vector3(0.32, 0.04, 0.24), desk + Vector3(-0.5, 0.81, 0.05), _c("blanco_hueso"))
	mb.add_box(Vector3(0.5, 0.06, 0.5), desk + Vector3(0, 0.48, -0.75), _c("azul_anil"))
	mb.add_box(Vector3(0.5, 0.55, 0.06), desk + Vector3(0, 0.78, -0.98), _c("azul_anil"))
	mb.add_cylinder(0.04, 0.45, desk + Vector3(0, 0.22, -0.75), _c("hierro"))
	mb.add_box(Vector3(0.5, 1.3, 0.6), Vector3(x0 + 0.3, 0.65, zb + 0.4), _c("zinc"))
	for k in 3:
		mb.add_box(Vector3(0.02, 0.05, 0.2), Vector3(x0 + 0.56, 0.3 + k * 0.4, zb + 0.4), _c("hierro"))
	mb.add_box(Vector3(1.8, 1.0, 0.04), Vector3(x0 + 3.6, 1.7, zb + 0.03), _c("blanco_hueso"))
	for k in 4:
		mb.add_box(Vector3(0.3 + 0.3 * (k % 3), 0.04, 0.02), Vector3(x0 + 3.1 + 0.1 * k, 1.95 - k * 0.15, zb + 0.06), labels[k * 2])
	mb.add_cone(0.22, 0.16, 0.4, Vector3(office_x - 0.5, 0.2, office_z - 0.4), _c("terracota"))
	mb.add_sphere(0.35, Vector3(office_x - 0.5, 0.7, office_z - 0.4), _c("verde_colonial"), Vector3(1, 1.3, 1))
	# Los contenedores a la derecha (uno encima de otro al fondo, el de adelante con las puertas al frente).
	var cont_x := x1 - 1.3
	container(mb, Transform3D(Basis(), Vector3(cont_x, 0, zb + 3.2)), Vector3.ZERO, _c("azul_anil"))
	container(mb, Transform3D(Basis(), Vector3(cont_x, 2.6, zb + 3.5)), Vector3.ZERO, _c("terracota"))
	container(mb, Transform3D(Basis(), Vector3(cont_x, 0, zb + 10.4)), Vector3.ZERO, _c("verde_colonial"))
	# Tarimas listas para salir, a los dos lados del pasillo.
	var staged := [Vector3(cx - 4.6, 0, zb + 6.0), Vector3(cx - 3.4, 0, zb + 6.0), Vector3(cx - 4.6, 0, zb + 7.4),
		Vector3(cx - 4.6, 0, zb + 10.0), Vector3(cx - 3.4, 0, zb + 10.0), Vector3(cx + 3.6, 0, zb + 5.6),
		Vector3(cx + 3.6, 0, zb + 7.0), Vector3(cx + 4.8, 0, zb + 5.6)]
	for i in staged.size():
		pallet(mb, xf, staged[i], labels[(i * 3) % 8], 3 + i % 3)
	# Un montacargas con una tarima subida, frente al contenedor de adelante.
	var fork_xf := Transform3D(Basis.from_euler(Vector3(0, -PI * 0.5, 0)), Vector3(cx + 4.4, 0, zb + 11.2))
	forklift_prop(mb, fork_xf, 1.05, labels[4])
	# La báscula de las tarimas, con su visor.
	var scale_at := Vector3(cx - 4.0, 0, zb + 13.0)
	mb.add_box(Vector3(1.4, 0.08, 1.4), scale_at + Vector3(0, 0.04, 0), _c("zinc"))
	mb.add_box(Vector3(0.08, 1.2, 0.08), scale_at + Vector3(-0.85, 0.6, -0.6), _c("hierro"))
	mb.add_box(Vector3(0.4, 0.3, 0.08), scale_at + Vector3(-0.85, 1.3, -0.6), _c("azul_noche"))
	pallet(mb, xf, scale_at + Vector3(0, 0.08, 0), labels[1], 2)
	# Una zorra (carro de tarimas) en el pasillo de la izquierda.
	var jack := Vector3(cx - 3.0, 0, zb + 12.6)
	for dx in [-0.25, 0.25]:
		mb.add_box(Vector3(0.16, 0.06, 1.1), jack + Vector3(dx, 0.05, 0), _c("rojo_falu"))
	mb.add_box(Vector3(0.6, 0.3, 0.2), jack + Vector3(0, 0.2, 0.6), _c("rojo_falu"))
	mb.add_beam(jack + Vector3(0, 0.3, 0.65), jack + Vector3(0, 1.15, 1.0), 0.05, _c("hierro"))
	# Pilas de cajas de pescado de plástico junto a la entrada.
	for i in 3:
		for k in 4 - i % 2:
			var at := Vector3(x0 + 2.4 + i * 0.75, 0.16 + k * 0.31, zf - 1.3)
			mb.add_box(Vector3(0.7, 0.3, 0.5), at, _c("azul_cielo").darkened(0.15 * (k % 2)))
			mb.add_box(Vector3(0.72, 0.04, 0.52), at + Vector3(0, 0.13, 0), _c("azul_cielo").darkened(0.3))
	# El letrero grande de la pared del fondo (el nombre con letras de 60 cm sobre un tablero con marco dorado).
	var sign_pos := Vector3(cx, h - 1.6, zb + 0.05)
	mb.add_box(Vector3(9.2, 1.5, 0.06), sign_pos, _c("azul_noche"))
	for dy in [-0.78, 0.78]:
		mb.add_box(Vector3(9.4, 0.08, 0.08), sign_pos + Vector3(0, dy, 0.02), gold)
	for dx in [-4.66, 4.66]:
		mb.add_box(Vector3(0.08, 1.64, 0.08), sign_pos + Vector3(dx, 0, 0.02), gold)
	# Las lámparas colgadas (la pantalla oscura y el vidrio que brilla).
	for lx in [cx - 6.0, cx, cx + 6.0]:
		for lz in [zb + 5.5, zb + 11.0]:
			mb.add_box(Vector3(0.03, 0.55, 0.03), Vector3(lx, h - 0.3, lz), _c("hierro"))
			mb.add_cone(0.12, 0.45, 0.28, Vector3(lx, h - 0.7, lz), _c("hierro"))
			glow.add_cylinder(0.4, 0.03, Vector3(lx, h - 0.85, lz), Color(1.0, 0.95, 0.8))
	var props := mb.commit_to(root, "Props")
	props.visibility_range_end = PROPS_RANGE
	var lamps := glow.commit_to(root, "Lamps", glow_material())
	lamps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamps.visibility_range_end = PROPS_RANGE
	var sign_label := Label3D.new()
	sign_label.name = "BigSign"
	sign_label.text = FincaBuilder.STAGE_NAMES[6]
	sign_label.position = sign_pos + Vector3(0, 0, 0.06)
	ArtText.apply(sign_label, ArtText.Size.SIGN)
	# El letrero se agranda con la escala del nodo (el tamaño de la letra sigue siendo el de un letrero).
	sign_label.scale = Vector3.ONE * 1.9
	sign_label.modulate = _c("blanco_nordico")
	root.add_child(sign_label)
	for lx in [cx - 5.5, cx + 5.5]:
		var light := OmniLight3D.new()
		light.name = "ExportLight"
		light.position = Vector3(lx, h - 1.2, (zb + zf) * 0.5)
		light.light_color = Color(1, 0.95, 0.85)
		light.light_energy = 1.3
		light.omni_range = 12.0
		light.shadow_enabled = false
		root.add_child(light)
	# La gente: la de la oficina, la que cuenta tarimas con su tablilla y la del montacargas.
	var people := [[Vector3(desk.x - 0.55, 0, desk.z - 0.7), 0.0, "azul_anil"], [Vector3(cx - 2.2, 0, zb + 6.7), -PI * 0.5, "naranja_pez"],
		[fork_xf * Vector3(0, 0.73, 0.2), PI * 0.5, "dorado_moneda"]]
	for i in people.size():
		var p: Array = people[i]
		var holder := Node3D.new()
		holder.name = "Worker%d" % i
		holder.position = p[0]
		holder.rotation.y = p[1]
		root.add_child(holder)
		var look := NpcVisuals.Look.random("")
		look.shirt = _c(p[2])
		look.hat = CustomerType.Hat.CAP
		look.hat_color = _c("blanco_nordico")
		look.extras = ["boots"]
		NpcVisuals.build_person(holder, look, false)
		for gi in holder.find_children("*", "GeometryInstance3D", true, false):
			(gi as GeometryInstance3D).visibility_range_end = PEOPLE_RANGE
	for gi in root.find_children("*", "GeometryInstance3D", true, false):
		var g := gi as GeometryInstance3D
		if g.visibility_range_end <= 0.0:
			g.visibility_range_end = PROPS_RANGE
	# Los choques: las estanterías, la oficina, los contenedores, las tarimas y el montacargas.
	var body := StaticBody3D.new()
	body.name = "PropsBody"
	body.collision_layer = PlantLineView.LAYER_WORLD
	body.collision_mask = 0
	root.add_child(body)
	var boxes := [
		[Vector3(1.3, 4.7, rack_z[-1] - rack_z[0]), Vector3(rack_x, 2.35, (rack_z[0] + rack_z[-1]) * 0.5)],
		[Vector3(office_x - x0 - 1.3, 2.4, 0.15), Vector3(x0 + (office_x - x0 - 1.3) * 0.5, 1.2, office_z)],
		[Vector3(0.15, 2.4, office_z - zb), Vector3(office_x, 1.2, (zb + office_z) * 0.5)],
		[Vector3(2.5, 5.2, 6.4), Vector3(cont_x, 2.6, zb + 3.35)],
		[Vector3(2.5, 2.6, 6.1), Vector3(cont_x, 1.3, zb + 10.4)],
		[Vector3(2.3, 1.4, 2.6), Vector3(cx - 4.0, 0.7, zb + 6.7)],
		[Vector3(2.3, 1.4, 1.3), Vector3(cx - 4.0, 0.7, zb + 10.0)],
		[Vector3(2.4, 1.4, 2.6), Vector3(cx + 4.2, 0.7, zb + 6.3)],
		[Vector3(2.6, 2.8, 1.3), Vector3(cx + 3.6, 1.4, zb + 11.2)],
		[Vector3(2.4, 1.3, 0.6), Vector3(x0 + 3.15, 0.65, zf - 1.3)],
	]
	for box_def: Array in boxes:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = box_def[0]
		shape.shape = box
		shape.position = box_def[1]
		body.add_child(shape)
	return root


# --- El muelle ------------------------------------------------------------------------------------------------

## El muelle de la flota (antes, una losa café con dos cajas de grúa): tablas de dos tonos con sus juntas, el borde
## con la raya amarilla, pilotes y llantas de defensa, bitas, faroles, redes secándose, pilas de cajas y barriles, un
## salvavidas y una grúa de pluma con su reticulado, su cabina y el gancho. El letrero
## va en un pórtico sobre la entrada al espigón (antes flotaba en el aire).
static func quay(b: Node3D, r: Rect2) -> Vector3:
	var mb := MeshBuilder.new()
	var glow := MeshBuilder.new()
	var xf := Transform3D.IDENTITY
	var dark_wood := _c("madera_oscura")
	var light_wood := _c("madera_clara")
	var iron := _c("hierro")
	var gold := _c("dorado_moneda")
	var pier_x := r.get_center().x
	var pier := Rect2(pier_x - 2.0, r.position.y - 14.0, 4.0, 14.0)
	var top := 0.3
	# La base y las tablas (a lo largo del muelle; en el espigón, de lado a lado), cada una de su tono.
	mb.add_box(Vector3(r.size.x, top - 0.06, r.size.y), Vector3(r.get_center().x, (top - 0.06) * 0.5, r.get_center().y), dark_wood.darkened(0.35))
	mb.add_box(Vector3(pier.size.x, top - 0.06, pier.size.y), Vector3(pier_x, (top - 0.06) * 0.5, pier.get_center().y), dark_wood.darkened(0.35))
	var rows := int(r.size.y / 0.5)
	for k in rows:
		var z := r.position.y + 0.25 + k * 0.5
		var x := r.position.x
		var seg := 0
		while x < r.end.x - 0.05:
			var length := minf(3.0 + 2.0 * _hash(k, seg), r.end.x - x)
			if seg == 0:
				length *= 0.3 + 0.7 * _hash(seg, k)
			var tone := light_wood.lerp(dark_wood, 0.15 + 0.35 * _hash(k * 7, seg * 3))
			mb.add_box(Vector3(length - 0.04, 0.07, 0.46), Vector3(x + length * 0.5, top - 0.035, z), tone)
			x += length
			seg += 1
	for k in int(pier.size.y / 0.5):
		var z := pier.position.y + 0.25 + k * 0.5
		var tone := light_wood.lerp(dark_wood, 0.15 + 0.35 * _hash(k * 5, 9))
		mb.add_box(Vector3(pier.size.x - 0.04, 0.07, 0.46), Vector3(pier_x, top - 0.035, z), tone)
	# El borde hacia el agua (una viga oscura con la raya amarilla), con hueco donde sale el espigón.
	var edge_z := r.position.y + 0.15
	for span: Vector2 in [Vector2(r.position.x, pier.position.x), Vector2(pier.end.x, r.end.x)]:
		mb.add_box(Vector3(span.y - span.x, 0.16, 0.3), Vector3((span.x + span.y) * 0.5, top + 0.08, edge_z), iron.lightened(0.05))
		mb.add_box(Vector3(span.y - span.x, 0.02, 0.14), Vector3((span.x + span.y) * 0.5, top + 0.005, edge_z + 0.4), gold)
	for sx in [pier.position.x + 0.15, pier.end.x - 0.15]:
		mb.add_box(Vector3(0.3, 0.16, pier.size.y), Vector3(sx, top + 0.08, pier.get_center().y), iron.lightened(0.05))
	mb.add_box(Vector3(pier.size.x, 0.16, 0.3), Vector3(pier_x, top + 0.08, pier.position.y + 0.15), iron.lightened(0.05))
	# Pilotes bajo el borde y llantas de defensa colgando hacia el agua.
	var x := r.position.x + 1.0
	var i := 0
	while x < r.end.x:
		if x < pier.position.x - 0.5 or x > pier.end.x + 0.5:
			_cyl(mb, xf, 0.2, 2.0, Vector3(x, -0.85, r.position.y - 0.1), dark_wood.darkened(0.3))
			if i % 2 == 0:
				_ring(mb, xf, 0.16, 0.36, Vector3(x + 1.5, 0.0, r.position.y - 0.2), iron.darkened(0.5), Vector3(PI * 0.5, 0, 0))
		x += 3.0
		i += 1
	for k in 4:
		var z := pier.position.y + 2.0 + 3.6 * k
		for side in [-1.0, 1.0]:
			_cyl(mb, xf, 0.18, 2.4, Vector3(pier_x + side * 1.8, -0.9, z), dark_wood.darkened(0.3))
			_ring(mb, xf, 0.16, 0.36, Vector3(pier_x + side * 2.15, 0.0, z + 1.8), iron.darkened(0.5), Vector3(0, 0, PI * 0.5))
	# Las bitas (poste con sombrero) en el borde y en el espigón.
	var bitts: Array[Vector3] = []
	for k in 7:
		var bx := lerpf(r.position.x + 2.0, r.end.x - 2.0, k / 6.0)
		if absf(bx - pier_x) > 3.0:
			bitts.append(Vector3(bx, top, r.position.y + 0.65))
	for k in 3:
		for side in [-1.0, 1.0]:
			bitts.append(Vector3(pier_x + side * 1.45, top, pier.position.y + 2.5 + 4.5 * k))
	for p in bitts:
		mb.add_box(Vector3(0.5, 0.05, 0.5), p + Vector3(0, 0.025, 0), iron)
		_cyl(mb, xf, 0.15, 0.42, p + Vector3(0, 0.25, 0), iron)
		_cyl(mb, xf, 0.24, 0.08, p + Vector3(0, 0.48, 0), iron)
	# Redes secándose en un bastidor y montones de red con boyas.
	var net := _c("verde_colonial").lightened(0.15)
	var rack := Vector3(r.position.x + 8.5, top, r.end.y - 2.0)
	for dx in [-2.5, 2.5]:
		_cyl(mb, xf, 0.06, 2.4, rack + Vector3(dx, 1.2, 0), dark_wood)
	mb.add_box(Vector3(5.2, 0.08, 0.08), rack + Vector3(0, 2.35, 0), dark_wood)
	mb.add_box(Vector3(4.8, 1.9, 0.03), rack + Vector3(0, 1.35, 0), net.darkened(0.15))
	for k in 13:
		mb.add_box(Vector3(0.025, 1.9, 0.05), rack + Vector3(-2.4 + 0.4 * k, 1.35, 0), net.lightened(0.15))
	for k in 6:
		mb.add_box(Vector3(4.8, 0.025, 0.05), rack + Vector3(0, 0.5 + 0.34 * k, 0), net.lightened(0.15))
	for k in 7:
		mb.add_sphere(0.09, rack + Vector3(-2.4 + 0.8 * k, 2.3, 0.06), _c("naranja_pez"), Vector3.ONE, 6, 3)
	for heap: Vector3 in [Vector3(r.position.x + 15.5, top, r.end.y - 2.2), Vector3(r.end.x - 15.0, top, r.end.y - 2.5)]:
		mb.add_sphere(0.9, heap + Vector3(0, 0.25, 0), net, Vector3(1.5, 0.45, 1.1), 10, 4)
		mb.add_sphere(0.7, heap + Vector3(0.8, 0.35, 0.3), _c("azul_anil").lightened(0.2), Vector3(1.2, 0.5, 1.0), 10, 4)
		for k in 5:
			mb.add_sphere(0.12, heap + Vector3(-0.9 + 0.45 * k, 0.55 + 0.08 * (k % 2), 0.3 - 0.15 * k), _c("naranja_pez"), Vector3.ONE, 6, 3)
	# Pilas de cajas de pescado, cajones de madera y barriles.
	var stacks := [Vector3(r.position.x + 3.0, top, r.end.y - 1.6), Vector3(pier_x - 7.0, top, r.end.y - 4.5),
		Vector3(pier_x + 9.0, top, r.end.y - 1.8), Vector3(r.end.x - 4.0, top, r.end.y - 1.6)]
	for s in stacks.size():
		var at: Vector3 = stacks[s]
		for a in 2:
			for c in 2:
				for k in 3 + (a + c + s) % 3:
					var p := at + Vector3(a * 0.75, 0.15 + k * 0.31, c * 0.55)
					mb.add_box(Vector3(0.7, 0.3, 0.5), p, _c("azul_cielo").darkened(0.12 * ((k + a) % 2)))
					mb.add_box(Vector3(0.72, 0.04, 0.52), p + Vector3(0, 0.13, 0), _c("azul_cielo").darkened(0.3))
		mb.add_box(Vector3(0.9, 0.7, 0.9), at + Vector3(-1.1, 0.35, 0.3), light_wood.darkened(0.1))
		mb.add_box(Vector3(0.92, 0.05, 0.92), at + Vector3(-1.1, 0.5, 0.3), dark_wood)
		_cyl(mb, xf, 0.3, 0.9, at + Vector3(-1.0, 0.45, 1.3), _c("rojo_falu") if s % 2 == 0 else _c("azul_anil"))
		_cyl(mb, xf, 0.31, 0.05, at + Vector3(-1.0, 0.75, 1.3), iron)
	# Un salvavidas en su poste, a la entrada del espigón.
	var ring_post := Vector3(pier.end.x + 0.6, top, r.position.y + 0.9)
	mb.add_box(Vector3(0.1, 1.6, 0.1), ring_post + Vector3(0, 0.8, 0), dark_wood)
	_ring(mb, xf, 0.22, 0.36, ring_post + Vector3(0, 1.15, 0.12), _c("naranja_pez"), Vector3(PI * 0.5, 0, 0))
	# Faroles a lo largo del fondo del muelle.
	for lx in [r.position.x + 5.0, pier_x - 9.0, pier_x + 13.0, r.end.x - 8.0]:
		var lp := Vector3(lx, top, r.end.y - 0.4)
		_cyl(mb, xf, 0.07, 4.0, lp + Vector3(0, 2.0, 0), iron)
		mb.add_box(Vector3(0.06, 0.06, 0.9), lp + Vector3(0, 3.95, -0.4), iron)
		mb.add_box(Vector3(0.35, 0.18, 0.35), lp + Vector3(0, 3.85, -0.85), iron)
		glow.add_box(Vector3(0.28, 0.04, 0.28), lp + Vector3(0, 3.75, -0.85), Color(1.0, 0.92, 0.7))
	# El pórtico del letrero, sobre la entrada al espigón.
	var sign_at := Vector3(pier_x, 3.4, r.end.y - 0.2)
	for dx in [-5.2, 5.2]:
		mb.add_box(Vector3(0.25, 4.2, 0.25), Vector3(pier_x + dx, top + 2.1, sign_at.z), iron)
	mb.add_box(Vector3(10.0, 1.2, 0.12), sign_at, _c("azul_noche"))
	for dy in [-0.62, 0.62]:
		mb.add_box(Vector3(10.2, 0.08, 0.16), sign_at + Vector3(0, dy, 0), gold)
	_crane(mb, Vector3(r.end.x - 9.0, top, r.position.y + 2.6))
	var model := mb.commit_to(b, "Quay")
	model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lamps := glow.commit_to(b, "Lamps", glow_material())
	lamps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return sign_at + Vector3(0, 0, 0.08)


## La grúa de pluma del muelle: pedestal con franjas, cabina con ventana y contrapeso, el caballete, la pluma de
## reticulado inclinada hacia el agua con sus tensores, y el cable con el gancho.
static func _crane(mb: MeshBuilder, base: Vector3) -> void:
	var yellow := _c("dorado_moneda")
	var iron := _c("hierro")
	_cyl(mb, Transform3D.IDENTITY, 1.1, 0.3, base + Vector3(0, 0.15, 0), iron)
	_cyl(mb, Transform3D.IDENTITY, 0.8, 2.2, base + Vector3(0, 1.4, 0), yellow)
	for y in [0.7, 1.5]:
		_cyl(mb, Transform3D.IDENTITY, 0.82, 0.22, base + Vector3(0, y, 0), iron)
	_cyl(mb, Transform3D.IDENTITY, 1.25, 0.3, base + Vector3(0, 2.65, 0), iron)
	var cab := base + Vector3(0, 2.8, 0.5)
	mb.add_box(Vector3(2.2, 1.9, 3.2), cab + Vector3(0, 0.95, 0), yellow)
	mb.add_box(Vector3(2.3, 0.12, 3.3), cab + Vector3(0, 1.95, 0), iron)
	mb.add_box(Vector3(1.1, 0.8, 0.05), cab + Vector3(-0.4, 1.2, -1.62), _c("azul_noche"))
	mb.add_box(Vector3(0.05, 0.8, 1.2), cab + Vector3(-1.12, 1.2, -0.8), _c("azul_noche"))
	mb.add_box(Vector3(2.0, 1.3, 1.0), cab + Vector3(0, 0.75, 2.0), iron)
	for k in 5:
		mb.add_box(Vector3(2.02, 0.12, 0.04), cab + Vector3(0, 0.25 + 0.25 * k, 2.51), yellow if k % 2 == 0 else iron)
	var apex := cab + Vector3(0, 5.2, 0.6)
	for dx in [-0.85, 0.85]:
		mb.add_beam(cab + Vector3(dx, 1.9, 1.2), apex, 0.16, yellow)
		mb.add_beam(cab + Vector3(dx, 1.9, -0.6), apex, 0.12, yellow)
	var pivot := cab + Vector3(0, 0.6, -1.7)
	var tip := base + Vector3(0, 12.4, -10.8)
	var d := tip - pivot
	var up := Vector3(0, -d.z, d.y).normalized()
	var segs := 9
	var chord := func(t: float, side: float) -> Vector3:
		return pivot + d * t + Vector3(side * 0.5 * (1.0 - 0.55 * t), 0, 0)
	var top_chord := func(t: float) -> Vector3:
		return pivot + d * t + up * 0.75 * (1.0 - 0.7 * t)
	for side in [-1.0, 1.0]:
		mb.add_beam(chord.call(0.0, side), chord.call(1.0, side), 0.14, yellow)
	mb.add_beam(top_chord.call(0.0), top_chord.call(1.0), 0.14, yellow)
	for k in segs:
		var t0 := float(k) / segs
		var t1 := float(k + 1) / segs
		for side in [-1.0, 1.0]:
			mb.add_beam(chord.call(t0, side), top_chord.call(t1), 0.06, yellow)
		mb.add_beam(chord.call(t0, -1.0), chord.call(t1, 1.0), 0.05, yellow)
	mb.add_box(Vector3(0.6, 0.6, 0.6), tip, yellow)
	for side in [-1.0, 1.0]:
		mb.add_beam(apex, top_chord.call(0.7) + Vector3(side * 0.1, 0, 0), 0.04, iron)
	mb.add_beam(apex, cab + Vector3(0, 0.8, 2.5), 0.04, iron)
	# El cable y el gancho (sin carga: el barco de carga llega recién con las rutas).
	var hook := tip + Vector3(0, -3.6, 0)
	mb.add_beam(tip, hook, 0.035, iron)
	mb.add_box(Vector3(0.36, 0.5, 0.26), hook + Vector3(0, -0.25, 0), yellow)
	mb.add_beam(hook + Vector3(0, -0.5, 0), hook + Vector3(0, -0.75, 0.12), 0.06, iron)
	mb.add_beam(hook + Vector3(0, -0.75, 0.12), hook + Vector3(0, -0.62, 0.22), 0.06, iron)


# --- Los barcos -----------------------------------------------------------------------------------------------

## Un casco: secciones de popa (+z) a proa (-z), cada una [z, medio ancho, alto de la borda, fondo]. Arriba va la
## franja de la borda, después el color del casco y abajo de la línea de flotación el fondo. La proa termina en punta.
static func hull(mb: MeshBuilder, sections: Array, color: Color, bottom: Color, strake: Color, deck: Color,
		strake_h := 0.22, chine_y := 0.15) -> void:
	var rings: Array = []
	for s: Array in sections:
		var z: float = s[0]
		var w: float = s[1]
		var top: float = s[2]
		var bot: float = s[3]
		rings.append([Vector3(-w, top, z), Vector3(-w, top - strake_h, z), Vector3(-w * 0.95, chine_y, z),
			Vector3(-w * 0.62, lerpf(chine_y, bot, 0.6), z), Vector3(0, bot, z), Vector3(w * 0.62, lerpf(chine_y, bot, 0.6), z),
			Vector3(w * 0.95, chine_y, z), Vector3(w, top - strake_h, z), Vector3(w, top, z)])
	var bands := [strake, color, bottom, bottom, bottom, bottom, color, strake]
	for i in rings.size() - 1:
		var a: Array = rings[i]
		var b: Array = rings[i + 1]
		for k in 8:
			var m: Vector3 = (a[k] + a[k + 1] + b[k] + b[k + 1]) * 0.25
			var out := Vector3(m.x, (m.y - chine_y) * 0.6, 0.0)
			if out.length_squared() < 0.0001:
				out = Vector3(0, -1, 0)
			mb.add_triangle(a[k], a[k + 1], b[k], bands[k], out)
			mb.add_triangle(a[k + 1], b[k + 1], b[k], bands[k], out)
		mb.add_triangle(a[0], a[8], b[0], deck, Vector3.UP)
		mb.add_triangle(a[8], b[8], b[0], deck, Vector3.UP)
	# El espejo de popa.
	var stern: Array = rings[0]
	var center: Vector3 = (stern[0] + stern[4]) * 0.5
	for k in 9:
		mb.add_triangle(center, stern[k], stern[(k + 1) % 9], color, Vector3.BACK)


## Un barco de pesca (antes, cajas): casco de proa afilada, cabina blanca con ventanas, mástil con radar, la pluma, el
## tambor de la red, boyas y un salvavidas. La proa mira a -z.
static func fishing_boat(mb: MeshBuilder, color: Color) -> void:
	var white := _c("blanco_nordico")
	var iron := _c("hierro")
	var glass := _c("azul_noche").lightened(0.1)
	hull(mb, [[3.6, 1.15, 1.15, -0.45], [2.2, 1.3, 1.1, -0.6], [0.0, 1.32, 1.1, -0.65], [-1.8, 1.15, 1.2, -0.6],
		[-2.9, 0.72, 1.35, -0.42], [-3.75, 0.06, 1.55, 0.05]], color, _c("rojo_falu").darkened(0.35), white,
		_c("madera_clara"))
	var cab := Vector3(0, 1.1, 1.3)
	mb.add_box(Vector3(1.7, 1.25, 1.8), cab + Vector3(0, 0.625, 0), white)
	mb.add_box(Vector3(1.5, 0.45, 0.04), cab + Vector3(0, 0.9, -0.91), glass)
	for side in [-1.0, 1.0]:
		mb.add_box(Vector3(0.04, 0.4, 1.3), cab + Vector3(side * 0.86, 0.9, 0), glass)
	mb.add_box(Vector3(0.04, 0.9, 0.5), cab + Vector3(0.86, 0.5, 0.55), white.darkened(0.15))
	mb.add_box(Vector3(1.95, 0.12, 2.05), cab + Vector3(0, 1.3, 0), color.darkened(0.2))
	_ring(mb, Transform3D.IDENTITY, 0.15, 0.25, cab + Vector3(-0.87, 0.55, -0.3), _c("naranja_pez"), Vector3(0, 0, PI * 0.5))
	mb.add_cylinder(0.06, 3.0, cab + Vector3(0, 2.8, -0.2), iron)
	mb.add_box(Vector3(1.1, 0.06, 0.06), cab + Vector3(0, 3.5, -0.2), iron)
	mb.add_box(Vector3(0.8, 0.07, 0.14), cab + Vector3(0, 1.55, 0.3), iron)
	mb.add_sphere(0.07, cab + Vector3(0, 4.35, -0.2), _c("naranja_pez"))
	# La pluma hacia la proa y su cabo.
	mb.add_beam(Vector3(0, 1.2, 0.2), Vector3(0, 3.6, -2.4), 0.08, iron)
	mb.add_beam(Vector3(0, 3.6, -2.4), cab + Vector3(0, 2.6, -0.2), 0.025, iron)
	mb.add_beam(Vector3(0, 3.6, -2.4), Vector3(0, 1.6, -2.4), 0.025, iron)
	mb.add_box(Vector3(0.3, 0.3, 0.3), Vector3(0, 1.45, -2.4), _c("azul_cielo"))
	# La escotilla de la bodega y el tambor de la red en la popa.
	mb.add_box(Vector3(1.0, 0.14, 1.0), Vector3(0, 1.17, -1.0), _c("madera_oscura"))
	mb.add_cylinder(0.45, 1.5, Vector3(0, 1.6, 3.0), iron, Vector3(0, 0, PI * 0.5))
	mb.add_cylinder(0.42, 1.3, Vector3(0, 1.6, 3.0), _c("verde_colonial").lightened(0.15), Vector3(0, 0, PI * 0.5))
	for side in [-1.0, 1.0]:
		mb.add_box(Vector3(0.08, 0.6, 0.08), Vector3(side * 0.8, 1.4, 3.0), iron)
		for k in 3:
			mb.add_sphere(0.14, Vector3(side * 1.36, 0.85, -0.8 + 1.1 * k), _c("naranja_pez"))


## El barco de carga de la exportadora (antes, cajas): casco largo con proa, el castillo de popa con tres pisos de
## ventanas, alerones del puente, chimenea, mástil y radar, barandas, y ocho contenedores en dos bloques. Proa a -z.
static func cargo_ship_model(mb: MeshBuilder) -> void:
	var white := _c("blanco_nordico")
	var glass := _c("azul_noche").lightened(0.08)
	var iron := _c("hierro")
	hull(mb, [[11.8, 2.5, 2.6, -1.0], [9.5, 2.75, 2.6, -1.5], [-6.0, 2.75, 2.6, -1.5], [-9.0, 2.3, 2.8, -1.4],
		[-11.0, 1.3, 3.15, -0.9], [-12.4, 0.08, 3.45, 0.2]], _c("azul_noche"), _c("rojo_falu").darkened(0.15),
		white, _c("verde_colonial").darkened(0.35), 0.35, 0.45)
	# El castillo de popa: tres pisos con sus ventanas y el puente con alerones.
	var house := Vector3(0, 2.6, 9.0)
	for lvl in 3:
		var y := house.y + 1.3 * lvl
		var w := 4.6 if lvl < 2 else 4.4
		mb.add_box(Vector3(w, 1.3, 3.6), Vector3(0, y + 0.65, house.z), white.darkened(0.03 * lvl))
		mb.add_box(Vector3(w - 0.6, 0.42 if lvl < 2 else 0.55, 0.04), Vector3(0, y + 0.75, house.z - 1.81), glass)
		for side in [-1.0, 1.0]:
			mb.add_box(Vector3(0.04, 0.38, 2.6), Vector3(side * (w * 0.5 + 0.01), y + 0.75, house.z), glass)
		mb.add_box(Vector3(w + 0.1, 0.06, 3.7), Vector3(0, y + 1.3, house.z), white.darkened(0.12))
	mb.add_box(Vector3(6.0, 0.12, 1.2), Vector3(0, house.y + 3.9, house.z - 1.3), white.darkened(0.08))
	for side in [-1.0, 1.0]:
		mb.add_box(Vector3(0.7, 0.9, 1.1), Vector3(side * 2.65, house.y + 4.35, house.z - 1.3), white)
		mb.add_box(Vector3(0.04, 0.35, 0.8), Vector3(side * 3.0, house.y + 4.45, house.z - 1.3), glass)
	var roof := house.y + 3.9
	mb.add_box(Vector3(4.6, 0.12, 3.8), Vector3(0, roof + 0.06, house.z), white.darkened(0.1))
	mb.add_cylinder(0.07, 2.4, Vector3(0, roof + 1.2, house.z - 0.6), iron)
	mb.add_box(Vector3(1.4, 0.08, 0.2), Vector3(0, roof + 2.2, house.z - 0.6), iron)
	mb.add_box(Vector3(0.9, 0.06, 0.06), Vector3(0, roof + 1.6, house.z - 0.6), iron)
	# La chimenea con su franja.
	mb.add_box(Vector3(1.5, 2.0, 1.6), Vector3(0, roof + 1.0, house.z + 1.0), _c("rojo_falu"))
	mb.add_box(Vector3(1.52, 0.4, 1.62), Vector3(0, roof + 1.8, house.z + 1.0), _c("azul_noche").darkened(0.3))
	mb.add_box(Vector3(1.52, 0.3, 1.62), Vector3(0, roof + 1.0, house.z + 1.0), white)
	# Las tapas de las bodegas y los contenedores encima.
	var deck := 2.6
	mb.add_box(Vector3(5.0, 0.3, 13.4), Vector3(0, deck + 0.15, -0.9), _c("verde_colonial").darkened(0.2))
	var colors: Array[Color] = [_c("rojo_falu"), _c("dorado_moneda"), _c("verde_colonial"), _c("azul_anil").lightened(0.2),
		_c("terracota"), _c("turquesa").darkened(0.15), _c("naranja_pez"), _c("blanco_nordico").darkened(0.1)]
	var n := 0
	for bay in 2:
		for lvl in 2:
			for side in [-1.0, 1.0]:
				if lvl == 1 and bay == 1 and side > 0.0:
					continue
				var at := Vector3(side * 1.25, deck + 0.3 + 2.61 * lvl, -4.1 + 6.3 * bay)
				container(mb, Transform3D(Basis(), at), Vector3.ZERO, colors[n % colors.size()], 0.5)
				n += 1
	# El castillo de proa: el mástil y los molinetes del ancla.
	mb.add_cylinder(0.08, 3.0, Vector3(0, 3.0 + 1.5, -9.5), iron)
	mb.add_sphere(0.08, Vector3(0, 6.05, -9.5), _c("naranja_pez"))
	for side in [-1.0, 1.0]:
		mb.add_cylinder(0.25, 0.5, Vector3(side * 0.8, 3.25, -8.6), iron, Vector3(0, 0, PI * 0.5))
		mb.add_box(Vector3(0.1, 0.5, 0.7), Vector3(side * 1.6, 2.4, -10.4), iron.darkened(0.3))
	# Barandas a los lados de la cubierta.
	for side in [-1.0, 1.0]:
		mb.add_box(Vector3(0.05, 0.05, 16.5), Vector3(side * 2.65, deck + 1.0, 1.0), white)
		for k in 15:
			mb.add_box(Vector3(0.04, 1.0, 0.04), Vector3(side * 2.65, deck + 0.5, -7.2 + 1.18 * k), white)
	# Las llantas de defensa colgando del costado hacia el muelle.
	for k in 5:
		_ring(mb, Transform3D.IDENTITY, 0.18, 0.38, Vector3(-2.8, 1.3, -6.0 + 3.6 * k), iron.darkened(0.5), Vector3(0, 0, PI * 0.5))


## Una jaula de salmón: el aro flotante con su pasarela, la baranda con postes, la red y el poste del centro con la
## red contra los pájaros.
static func salmon_cage(mb: MeshBuilder) -> void:
	var iron := _c("hierro")
	for k in 16:
		var a := TAU * k / 16.0
		mb.add_box(Vector3(1.3, 0.25, 0.5), Vector3(cos(a) * 4.0, 0.15, sin(a) * 4.0), iron, Vector3(0, -a + PI * 0.5, 0))
	_ring(mb, Transform3D.IDENTITY, 3.82, 3.92, Vector3(0, 0.95, 0), iron.lightened(0.2))
	for k in 12:
		var a := TAU * k / 12.0
		mb.add_box(Vector3(0.06, 0.7, 0.06), Vector3(cos(a) * 3.87, 0.6, sin(a) * 3.87), iron.lightened(0.2))
	mb.add_cylinder(3.85, 0.05, Vector3(0, 0.02, 0), _c("mar").darkened(0.35))
	mb.add_cylinder(0.08, 3.2, Vector3(0, 1.6, 0), iron)
	for k in 8:
		var a := TAU * k / 8.0
		mb.add_beam(Vector3(0, 3.15, 0), Vector3(cos(a) * 3.87, 0.95, sin(a) * 3.87), 0.025, _c("verde_colonial"))
