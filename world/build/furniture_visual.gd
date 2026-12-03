class_name FurnitureVisual
extends RefCounted
## Arma el modelo de un mueble con cajas y cilindros, según su forma.
## El modelo queda centrado en X/Z con la base en y = 0, sin rotar (rotación 0). Con rotación 0 el
## frente del mueble (puertas, horno, libros, pantalla, tablas) mira a +Z: hacia la cámara del modo
## construir y hacia el cuarto cuando el mueble va contra la pared del fondo.
## Los muebles de muchas piezas se unen en una malla por material (una llamada de dibujo por
## material en vez de una por pieza: la biblioteca tenía más de cien).

## Desde cuántas piezas se une el mueble.
const MERGE_FROM := 17


static func build(data: FurnitureData) -> Node3D:
	var root := Node3D.new()
	var fp := data.footprint(0)
	var w := fp.x
	var d := fp.y
	var h := data.height
	var main := _mat(data.color, data.finish)
	var accent: Material = ArtMaterials.ice() if data.icy_top else _mat(data.accent_color)
	if data.model_scene:
		# Modelo de un pack (CC0): se escala para ocupar su espacio en la rejilla.
		var model := data.model_scene.instantiate()
		root.add_child(model)
		if model is Node3D and data.model_size != Vector3.ZERO:
			(model as Node3D).scale = Vector3(w, h, d) / data.model_size
		return root
	match data.shape:
		FurnitureData.Shape.COUNTER:
			_counter(root, data, w, d, h, main, accent)
		FurnitureData.Shape.GLASS_CASE:
			_box(root, Vector3(w, h * 0.55, d), Vector3(0, h * 0.275, 0), main)
			_box(root, Vector3(w * 0.96, h * 0.42, d * 0.9), Vector3(0, h * 0.76, 0), _glass(data.accent_color))
			# Bandeja de hielo donde se acuesta el pescado, con hielo picado encima (G5).
			_box(root, Vector3(w * 0.8, 0.05, d * 0.6), Vector3(0, h * 0.57, 0), ArtMaterials.ice())
			IceChunks.place(root, Vector3(0, h * 0.57 + 0.025, 0), Vector2(w * 0.8, d * 0.6), hash(data.id) % 1000)
			# Luz de vitrina (G5): un tubo encendido bajo el techo del vidrio y una luz corta que alumbra el
			# pescado (sin sombra: no cuesta casi nada).
			var tube := StandardMaterial3D.new()
			tube.albedo_color = Color(1.0, 0.98, 0.92)
			tube.emission_enabled = true
			tube.emission = Color(1.0, 0.97, 0.9)
			tube.emission_energy_multiplier = 1.6
			_cylinder(root, 0.018, w * 0.85, Vector3(0, h * 0.93, -d * 0.3), tube, Vector3(0, 0, PI * 0.5))
			var lamp := OmniLight3D.new()
			lamp.name = "CaseLight"
			lamp.light_color = Color(1.0, 0.97, 0.9)
			lamp.light_energy = 0.7
			lamp.omni_range = 0.95
			lamp.shadow_enabled = false
			lamp.position = Vector3(0, h * 0.9, 0)
			root.add_child(lamp)
			# Perfiles de aluminio del vidrio, franja de color al frente y zócalo oscuro.
			var alu := _mat(Color(0.6745, 0.698, 0.7255), ArtMaterials.Kind.VARNISH)
			for sx: float in [-1.0, 1.0]:
				_box(root, Vector3(0.04, h * 0.42, 0.04), Vector3(sx * w * 0.48, h * 0.76, -d * 0.45), alu)
				_box(root, Vector3(0.04, h * 0.42, 0.04), Vector3(sx * w * 0.48, h * 0.76, d * 0.45), alu)
			_box(root, Vector3(w * 0.98, 0.035, 0.04), Vector3(0, h * 0.97, -d * 0.45), alu)
			_box(root, Vector3(w * 0.98, 0.035, 0.04), Vector3(0, h * 0.97, d * 0.45), alu)
			_box(root, Vector3(w + 0.01, h * 0.08, d + 0.01), Vector3(0, h * 0.48, 0), _mat(data.accent_color.darkened(0.35)))
			_box(root, Vector3(w - 0.04, 0.08, d - 0.04), Vector3(0, 0.04, 0), _mat(Color(0.2, 0.2196, 0.2471)))
		FurnitureData.Shape.FRIDGE:
			_fridge(root, data, w, d, h, main, accent)
		FurnitureData.Shape.CHEST:
			_box(root, Vector3(w, h, d), Vector3(0, h * 0.5, 0), main)
			_box(root, Vector3(w * 0.96, 0.05, d * 0.96), Vector3(0, h + 0.025, 0), accent)
			if data.id == "stove":
				# Estufa: cuatro fogones con parrilla, horno con vidrio y perillas.
				for i in 4:
					var px := (-0.5 + (i % 2)) * w * 0.45
					var pz := (-0.5 + (i / 2)) * d * 0.45
					_cylinder(root, 0.09, 0.02, Vector3(px, h + 0.06, pz), _mat(Color(0.2, 0.2196, 0.2471)))
					_cylinder(root, 0.05, 0.025, Vector3(px, h + 0.07, pz), _mat(Color(0.071, 0.129, 0.184)))
				_box(root, Vector3(w * 0.75, h * 0.45, 0.02), Vector3(0, h * 0.4, -d * 0.5 - 0.01), _mat(Color(0.071, 0.129, 0.184)))
				_box(root, Vector3(w * 0.6, 0.04, 0.05), Vector3(0, h * 0.68, -d * 0.5 - 0.03), _mat(Color(0.549, 0.5804, 0.6118), ArtMaterials.Kind.STEEL))
				for i in 4:
					_cylinder(root, 0.025, 0.04, Vector3((i - 1.5) * w * 0.2, h * 0.86, -d * 0.5 - 0.02), _mat(Color(0.2, 0.2196, 0.2471)),
						Vector3(PI * 0.5, 0, 0))
			else:
				# Congelador de tapa: manija, borde y rejilla.
				_box(root, Vector3(w * 0.5, 0.04, 0.05), Vector3(0, h - 0.02, -d * 0.5 - 0.03), _mat(Color(0.549, 0.5804, 0.6118), ArtMaterials.Kind.STEEL))
				_box(root, Vector3(w + 0.02, 0.05, d + 0.02), Vector3(0, 0.025, 0), _mat(Color(0.2, 0.2196, 0.2471)))
				for i in 4:
					_box(root, Vector3(w * 0.25, 0.015, 0.01), Vector3(w * 0.3, 0.15 + i * 0.04, -d * 0.5 - 0.005), _mat(Color(0.2, 0.2196, 0.2471)))
		FurnitureData.Shape.PLANT:
			_cylinder(root, 0.18, 0.35, Vector3(0, 0.175, 0), main)
			# Las matas altas tienen tronco hasta el follaje (si no, flotaría sobre la matera).
			var crown := 0.32 if h < 1.5 else 0.42
			var crown_y := h - crown
			if crown_y - crown > 0.35:
				_cylinder(root, 0.05, crown_y - crown * 0.5 - 0.3, Vector3(0, 0.3 + (crown_y - crown * 0.5 - 0.3) * 0.5, 0),
					_mat(Color(0.4824, 0.3529, 0.2353)))
			else:
				crown_y = h * 0.72
			_sphere(root, crown, Vector3(0, crown_y, 0), accent)
		FurnitureData.Shape.SIGN:
			# Los parales van detrás del tablero (no lo atraviesan ni parpadean con él).
			_box(root, Vector3(0.06, h, 0.06), Vector3(-w * 0.4, h * 0.5, -0.065), _mat(Color(0.549, 0.5804, 0.6118), ArtMaterials.Kind.STEEL))
			_box(root, Vector3(0.06, h, 0.06), Vector3(w * 0.4, h * 0.5, -0.065), _mat(Color(0.549, 0.5804, 0.6118), ArtMaterials.Kind.STEEL))
			_box(root, Vector3(w, h * 0.35, 0.06), Vector3(0, h * 0.78, 0), main)
			_box(root, Vector3(w * 0.8, h * 0.08, 0.07), Vector3(0, h * 0.67, 0), accent)
			# El nombre en el tablero (G5): antes era un tablero sin letras. Cal blanca sobre el azul del
			# tablero (contraste de 4,5 a 1 o más, D-137) y la franja amarilla debajo.
			if data.id == "sign_shop":
				var label := Label3D.new()
				label.name = "SignText"
				label.text = "FURN_SIGN_SHOP_TEXT"
				ArtText.apply(label, ArtText.Size.SIGN, w * 0.9)
				# En una sola línea y más bajo que un letrero de calle (revisión de G3 a G8: con la letra de letrero
				# se partía en "PESCAD" / "ERÍA" y la franja tapaba la segunda línea). Cabe en el tablero en los dos idiomas.
				label.autowrap_mode = TextServer.AUTOWRAP_OFF
				label.pixel_size *= 0.55
				label.set_meta(&"art_text_done", true)
				label.modulate = Palette.color("cal_blanca")
				label.outline_size = 0
				label.shaded = true
				label.position = Vector3(0, h * 0.82, 0.032)
				root.add_child(label)
		FurnitureData.Shape.WALL:
			_box(root, Vector3(w, h, 0.15), Vector3(0, h * 0.5, 0), main)
		FurnitureData.Shape.DOOR:
			# Hueco de 2,1 x 0,9 m (tabla de escala) con muro encima hasta el alto del mueble,
			# para que empate con las paredes. Marco de madera barnizada alrededor del hueco.
			# Sin hoja: abierta se saldría de su espacio en la rejilla y la atravesaría la gente.
			var jamb := door_jamb(w)
			var opening := minf(ArtScale.DOOR_HEIGHT, h)
			_box(root, Vector3(jamb, opening, 0.15), Vector3(-w * 0.5 + jamb * 0.5, opening * 0.5, 0), main)
			_box(root, Vector3(jamb, opening, 0.15), Vector3(w * 0.5 - jamb * 0.5, opening * 0.5, 0), main)
			if h > opening:
				_box(root, Vector3(w, h - opening, 0.15), Vector3(0, (h + opening) * 0.5, 0), main)
			var trim := _mat(data.accent_color, ArtMaterials.Kind.VARNISH)
			for side in [-1.0, 1.0]:
				_box(root, Vector3(0.04, opening, 0.17), Vector3(side * (w * 0.5 - jamb + 0.02), opening * 0.5, 0), trim)
			_box(root, Vector3(w - jamb * 2.0 + 0.08, 0.06, 0.17), Vector3(0, opening - 0.03, 0), trim)
		FurnitureData.Shape.TANK:
			_box(root, Vector3(w, 0.6, d), Vector3(0, 0.3, 0), main)
			_box(root, Vector3(w * 0.95, h - 0.6, d * 0.9), Vector3(0, 0.6 + (h - 0.6) * 0.5, 0), _glass(data.accent_color))
			for i in 3:
				_box(root, Vector3(0.12, 0.06, 0.03), Vector3((i - 1) * w * 0.25, 0.9 + i * 0.12, 0), _mat(Color(0.949, 0.549, 0.1569)))
		FurnitureData.Shape.LAMP:
			_cylinder(root, 0.03, h, Vector3(0, h * 0.5, 0), main)
			var shade := _emissive(data.accent_color, 1.0)
			_cylinder(root, 0.2, 0.25, Vector3(0, h - 0.1, 0), shade)
		FurnitureData.Shape.BENCH:
			_box(root, Vector3(w, 0.08, d), Vector3(0, h - 0.04, 0), main)
			for x in [-w * 0.4, w * 0.4]:
				_box(root, Vector3(0.08, h - 0.08, d * 0.8), Vector3(x, (h - 0.08) * 0.5, 0), accent)
		FurnitureData.Shape.REGISTER:
			_box(root, Vector3(w, 0.9, d), Vector3(0, 0.45, 0), main)
			_box(root, Vector3(w + 0.04, 0.04, d + 0.04), Vector3(0, 0.92, 0), _mat(data.color.darkened(0.25), ArtMaterials.Kind.VARNISH))
			_box(root, Vector3(0.4, 0.15, 0.3), Vector3(0, 0.975, 0), accent)
			_box(root, Vector3(0.3, 0.2, 0.03), Vector3(0, 1.15, 0.1), _mat(Color(0.5176, 0.7529, 0.3843)))
			# Teclado (botones) y cajón del dinero.
			for i in 3:
				for j in 4:
					_box(root, Vector3(0.05, 0.015, 0.04), Vector3(-0.09 + j * 0.06, 1.058, -0.08 + i * 0.05), _mat(Color(0.9569, 0.9373, 0.902)))
			_box(root, Vector3(0.36, 0.02, 0.01), Vector3(0, 0.95, -0.155), _mat(Color(0.2, 0.2196, 0.2471)))
			# Tablas al frente del mostrador (+Z, el lado de los clientes; el teclado y el cajón
			# quedan del lado del cajero).
			for i in int(w / 0.25):
				_box(root, Vector3(0.03, 0.8, 0.02), Vector3(-w * 0.5 + 0.25 * (i + 1), 0.45, d * 0.5 + 0.02), _mat(data.color.darkened(0.2)))
		FurnitureData.Shape.SINK:
			_box(root, Vector3(w, h, d), Vector3(0, h * 0.5, 0), main)
			_box(root, Vector3(w * 0.6, 0.04, d * 0.6), Vector3(0, h + 0.005, 0), accent)
			var steel := _mat(Color(0.6745, 0.698, 0.7255), ArtMaterials.Kind.STEEL)
			_cylinder(root, 0.025, 0.3, Vector3(0, h + 0.15, d * 0.35), steel)
			_box(root, Vector3(0.04, 0.04, 0.2), Vector3(0, h + 0.3, d * 0.27), steel)
			for i in 2:
				_cylinder(root, 0.03, 0.03, Vector3((i - 0.5) * 0.16, h + 0.02, d * 0.38), _mat(Color(0.8784, 0.3529, 0.3098) if i == 0 else Color(0.1176, 0.6157, 0.7098)))
			_box(root, Vector3(w * 0.9, h * 0.6, 0.01), Vector3(0, h * 0.4, -d * 0.5 - 0.005), _mat(data.color.darkened(0.12)))
		FurnitureData.Shape.BED:
			_box(root, Vector3(w, 0.35, d), Vector3(0, 0.175, 0), main)
			_box(root, Vector3(w * 0.96, 0.15, d * 0.95), Vector3(0, 0.425, 0), _mat(Color(0.9569, 0.9373, 0.902)))
			_box(root, Vector3(w, 0.9, 0.08), Vector3(0, 0.45, -d * 0.5 + 0.04), main)
			_box(root, Vector3(w * 0.8, 0.1, d * 0.2), Vector3(0, 0.55, -d * 0.35), accent)
			_box(root, Vector3(w * 0.96, 0.05, d * 0.55), Vector3(0, 0.52, d * 0.18), accent)
			# Almohadas y pliegue de la cobija.
			var pillows := 2 if w > 1.2 else 1
			for i in pillows:
				var px := 0.0 if pillows == 1 else (i - 0.5) * w * 0.45
				_sphere(root, 0.5, Vector3(px, 0.56, -d * 0.36), _mat(Color(0.9569, 0.9373, 0.902)), Vector3(w * 0.38 / pillows * 2.0 * 0.5, 0.12, 0.3))
			_box(root, Vector3(w * 0.97, 0.07, 0.12), Vector3(0, 0.55, -d * 0.08), _mat(data.accent_color.lightened(0.15)))
		FurnitureData.Shape.SOFA:
			_box(root, Vector3(w, 0.42, d), Vector3(0, 0.21, 0), main)
			_box(root, Vector3(w, 0.5, 0.18), Vector3(0, 0.67, -d * 0.5 + 0.09), main)
			for x in [-w * 0.5 + 0.09, w * 0.5 - 0.09]:
				_box(root, Vector3(0.18, 0.25, d), Vector3(x, 0.55, 0), main)
			# Cojines del asiento (uno o tres) y patas.
			var seats := 1 if w < 1.4 else 3
			for i in seats:
				var sw := (w - 0.36) / seats
				_box(root, Vector3(sw - 0.03, 0.12, d * 0.68), Vector3(-w * 0.5 + 0.18 + sw * (i + 0.5), 0.48, 0.05), accent)
				_box(root, Vector3(sw - 0.04, 0.36, 0.1), Vector3(-w * 0.5 + 0.18 + sw * (i + 0.5), 0.72, -d * 0.5 + 0.22), accent)
			for sx: float in [-1.0, 1.0]:
				for sz: float in [-1.0, 1.0]:
					_box(root, Vector3(0.05, 0.06, 0.05), Vector3(sx * (w * 0.5 - 0.06), 0.03, sz * (d * 0.5 - 0.06)), _mat(Color(0.4196, 0.2667, 0.1608)))
		FurnitureData.Shape.TV:
			_box(root, Vector3(w, 0.5, d), Vector3(0, 0.25, 0), main)
			_box(root, Vector3(w * 0.8, h - 0.6, 0.06), Vector3(0, 0.55 + (h - 0.6) * 0.5, 0), _mat(Color(0.08, 0.08, 0.1)))
			var screen := _emissive(data.accent_color, 0.6)
			_box(root, Vector3(w * 0.74, (h - 0.6) * 0.85, 0.02), Vector3(0, 0.55 + (h - 0.6) * 0.5, -0.04), screen)
		FurnitureData.Shape.FLAG:
			# Bandera de Colombia en un asta: amarillo (la mitad), azul y rojo.
			# Todo dentro de su espacio en la rejilla: el asta en un borde y la tela hasta el otro.
			var pole_x := -w * 0.5 + 0.06
			_box(root, Vector3(0.24, 0.06, minf(0.3, d)), Vector3(pole_x + 0.06, 0.03, 0), main)
			_cylinder(root, 0.025, h, Vector3(pole_x, h * 0.5, 0), main)
			var fw := w - 0.14
			var fh := fw * 0.62
			var top := h - 0.05
			var stripes := [[0.5, Color(0.99, 0.82, 0.09)], [0.25, Color(0.0, 0.22, 0.58)], [0.25, Color(0.81, 0.07, 0.15)]]
			var y := top
			for stripe in stripes:
				var sh: float = fh * float(stripe[0])
				_box(root, Vector3(fw, sh, 0.02), Vector3(pole_x + 0.03 + fw * 0.5, y - sh * 0.5, 0), _mat(stripe[1]))
				y -= sh
		FurnitureData.Shape.HAMMOCK:
			# Hamaca de rayas entre dos postes, colgando en el centro.
			for x in [-w * 0.5 + 0.06, w * 0.5 - 0.06]:
				_box(root, Vector3(0.1, h, 0.1), Vector3(x, h * 0.5, 0), _mat(Color(0.4824, 0.3529, 0.2353)))
			var colors := [data.color, data.accent_color, Color(0.1804, 0.3059, 0.5608), Color(0.9569, 0.9373, 0.902)]
			var segments := 12
			var span := w - 0.4
			var hang := h * 0.78
			for i in segments:
				var t := (float(i) + 0.5) / float(segments)
				var seg_y := hang - 0.55 * 4.0 * t * (1.0 - t)
				# Cada franja sigue la curva de la tela y se toca con la siguiente.
				var slope := atan2(-0.55 * 4.0 * (1.0 - 2.0 * t), span)
				var seg := _box(root, Vector3(span / segments / cos(slope) + 0.03, 0.04, d * 0.7), Vector3(-span * 0.5 + span * t, seg_y, 0),
					_mat(colors[i % colors.size()]))
				seg.rotation.z = slope
			# Cuerdas desde los postes hasta la tela
			for x in [-1.0, 1.0]:
				_box(root, Vector3(0.22, 0.03, 0.03), Vector3(x * (w * 0.5 - 0.17), hang + 0.02, 0), _mat(Color(0.9451, 0.8667, 0.698)))
		_:
			if data.id == "bookshelf":
				_bookshelf(root, w, d, h, main)
			else:
				_box(root, Vector3(w, h, d), Vector3(0, h * 0.5, 0), main)
	# Los muebles que se arman con el frente hacia -Z se giran: el frente queda hacia +Z.
	if _built_facing_back(data):
		var flip := Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
		for child in root.get_children():
			(child as Node3D).transform = flip * (child as Node3D).transform
	_merge(root)
	return root


## Muebles que se arman con el frente (puertas, horno, libros, pantalla, tablas) hacia -Z.
static func _built_facing_back(data: FurnitureData) -> bool:
	match data.shape:
		FurnitureData.Shape.CHEST, FurnitureData.Shape.SINK, FurnitureData.Shape.FRIDGE, FurnitureData.Shape.TV:
			return true
		FurnitureData.Shape.COUNTER:
			return data.id != "dining_table"
	return data.id == "bookshelf"


## Une las piezas en una malla por material (si son muchas). Guarda cuántas piezas tiene el
## mueble en el metadato "parts" (lo usan las pruebas).
static func _merge(root: Node3D) -> void:
	var pieces: Array[MeshInstance3D] = []
	for child in root.get_children():
		if child is MeshInstance3D:
			pieces.append(child)
	root.set_meta(&"parts", pieces.size())
	if pieces.size() < MERGE_FROM:
		return
	var tools := {}
	var order: Array[Material] = []
	for mi in pieces:
		var mat := mi.mesh.surface_get_material(0)
		if not tools.has(mat):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			tools[mat] = st
			order.append(mat)
		(tools[mat] as SurfaceTool).append_from(mi.mesh, 0, mi.transform)
		root.remove_child(mi)
		mi.free()
	for i in order.size():
		var st: SurfaceTool = tools[order[i]]
		st.set_material(order[i])
		var merged := MeshInstance3D.new()
		merged.name = "Part%d" % i
		merged.mesh = st.commit()
		root.add_child(merged)


## Mesas y mostradores: mostrador de madera con tablero al frente, mesa de comedor con sillas,
## mesa de acero con patas y entrepaño, mesa de hielo y mesón de cocina con puertas.
static func _counter(root: Node3D, data: FurnitureData, w: float, d: float, h: float, main: Material, accent: Material) -> void:
	var dark := _mat(Color(0.2, 0.2196, 0.2471))
	match data.id:
		"dining_table":
			var tw := w * 0.62
			var td := d * 0.6
			_box(root, Vector3(tw, 0.05, td), Vector3(0, h - 0.025, 0), main)
			for sx: float in [-1.0, 1.0]:
				for sz: float in [-1.0, 1.0]:
					_box(root, Vector3(0.05, h - 0.05, 0.05), Vector3(sx * (tw * 0.5 - 0.06), (h - 0.05) * 0.5, sz * (td * 0.5 - 0.06)), main)
			# Cuatro sillas alrededor (dentro del espacio de la mesa).
			for sx: float in [-1.0, 1.0]:
				for k in 2:
					var cx := sx * (w * 0.5 - 0.2)
					var cz := (k - 0.5) * td * 0.55
					_box(root, Vector3(0.36, 0.04, 0.36), Vector3(cx, 0.45, cz), accent)
					_box(root, Vector3(0.04, 0.45, 0.36), Vector3(cx + sx * 0.16, 0.7, cz), accent)
					for lx: float in [-1.0, 1.0]:
						for lz: float in [-1.0, 1.0]:
							_box(root, Vector3(0.03, 0.43, 0.03), Vector3(cx + lx * 0.15, 0.215, cz + lz * 0.15), accent)
		"steel_table", "ice_table", "pro_board":
			var steel := _mat(Color(0.6745, 0.698, 0.7255), ArtMaterials.Kind.STEEL)
			_box(root, Vector3(w, 0.06, d), Vector3(0, h - 0.03, 0), accent if data.icy_top else main)
			if data.id == "pro_board":
				_box(root, Vector3(w * 0.9, 0.06, d * 0.9), Vector3(0, h + 0.03, 0), _mat(Color(0.6588, 0.4549, 0.2471)))
			for sx: float in [-1.0, 1.0]:
				for sz: float in [-1.0, 1.0]:
					_box(root, Vector3(0.05, h - 0.06, 0.05), Vector3(sx * (w * 0.5 - 0.05), (h - 0.06) * 0.5, sz * (d * 0.5 - 0.05)), steel)
			_box(root, Vector3(w - 0.08, 0.03, d - 0.08), Vector3(0, 0.25, 0), steel)
			_box(root, Vector3(w, 0.08, 0.02), Vector3(0, h - 0.1, -d * 0.5 + 0.01), steel)
		"kitchen_counter":
			_box(root, Vector3(w, h * 0.92, d), Vector3(0, h * 0.46, 0), main)
			_box(root, Vector3(w + 0.04, h * 0.08, d + 0.04), Vector3(0, h * 0.96, 0), accent)
			var doors := int(w / 0.5)
			for i in doors:
				var x := -w * 0.5 + 0.5 * (i + 0.5)
				_box(root, Vector3(0.44, h * 0.7, 0.02), Vector3(x, h * 0.42, -d * 0.5 - 0.01), _mat(data.color.darkened(0.08)))
				_box(root, Vector3(0.12, 0.025, 0.03), Vector3(x, h * 0.72, -d * 0.5 - 0.025), dark)
		_:
			_box(root, Vector3(w, h * 0.92, d), Vector3(0, h * 0.46, 0), main)
			_box(root, Vector3(w + 0.04, h * 0.08, d + 0.04), Vector3(0, h * 0.96, 0), accent)
			# Tablas verticales al frente y zócalo.
			for i in int(w / 0.3):
				_box(root, Vector3(0.015, h * 0.8, 0.01), Vector3(-w * 0.5 + 0.3 * (i + 1), h * 0.46, -d * 0.5 - 0.005), _mat(data.color.darkened(0.18)))
			_box(root, Vector3(w + 0.01, 0.08, d + 0.01), Vector3(0, 0.04, 0), dark)


## Neveras: cuarto frío con puerta y ventanita; nevera de la tienda con puerta de vidrio,
## repisas y productos; nevera de la casa con dos puertas y manijas.
static func _fridge(root: Node3D, data: FurnitureData, w: float, d: float, h: float, main: Material, accent: Material) -> void:
	var steel := _mat(Color(0.6745, 0.698, 0.7255), ArtMaterials.Kind.STEEL)
	var front := -d * 0.5
	if data.id in ["home_fridge", "cold_room"]:
		_box(root, Vector3(w, h, d), Vector3(0, h * 0.5, 0), main)
	else:
		# La nevera de exhibición es hueca por delante (fondo, costados, techo y zócalo): con una
		# caja maciza, las repisas y los productos quedaban adentro y no se veían por el vidrio.
		_box(root, Vector3(w, h, 0.04), Vector3(0, h * 0.5, d * 0.5 - 0.02), main)
		for sx: float in [-1.0, 1.0]:
			_box(root, Vector3(0.04, h, d), Vector3(sx * (w * 0.5 - 0.02), h * 0.5, 0), main)
		_box(root, Vector3(w, 0.08, d), Vector3(0, h - 0.04, 0), main)
		_box(root, Vector3(w, h * 0.1, d), Vector3(0, h * 0.05, 0), main)
	match data.id:
		"home_fridge":
			_box(root, Vector3(w * 0.92, h * 0.3, 0.03), Vector3(0, h * 0.83, front - 0.015), main)
			_box(root, Vector3(w * 0.92, h * 0.6, 0.03), Vector3(0, h * 0.34, front - 0.015), main)
			_box(root, Vector3(0.04, h * 0.15, 0.04), Vector3(w * 0.36, h * 0.8, front - 0.05), steel)
			_box(root, Vector3(0.04, h * 0.25, 0.04), Vector3(w * 0.36, h * 0.5, front - 0.05), steel)
		"cold_room":
			_box(root, Vector3(w * 0.5, h * 0.85, 0.03), Vector3(-w * 0.15, h * 0.43, front - 0.015), accent)
			_box(root, Vector3(0.3, 0.3, 0.02), Vector3(-w * 0.15, h * 0.68, front - 0.035), _glass(Color(0.5569, 0.7725, 0.902)))
			_box(root, Vector3(0.06, 0.4, 0.05), Vector3(w * 0.05, h * 0.45, front - 0.035), steel)
			# Motor del frío encima (dentro de su espacio).
			_box(root, Vector3(w * 0.4, 0.25, d * 0.4), Vector3(w * 0.2, h + 0.125, d * 0.1), _mat(Color(0.2, 0.2196, 0.2471)))
		_:
			# Nevera de exhibición: fondo claro por dentro, repisas con productos y puerta de vidrio.
			_box(root, Vector3(w * 0.86, h * 0.82, 0.02), Vector3(0, h * 0.5, d * 0.5 - 0.05), _mat(Color(0.9569, 0.9373, 0.902)))
			var colors: Array[Color] = [Color(0.8784, 0.3529, 0.3098), Color(0.9608, 0.7725, 0.2588), Color(0.1176, 0.6157, 0.7098),
				Color(0.3569, 0.749, 0.4157), Color(0.949, 0.549, 0.1569)]
			for row in 4:
				var y := h * 0.18 + row * h * 0.19
				_box(root, Vector3(w * 0.84, 0.02, d * 0.6), Vector3(0, y, front + d * 0.32), steel)
				for k in 4:
					_box(root, Vector3(0.09, 0.16, 0.09), Vector3(-w * 0.3 + k * w * 0.2, y + 0.09, front + d * 0.2), _mat(colors[(row + k) % colors.size()]))
			_box(root, Vector3(w * 0.9, h * 0.88, 0.02), Vector3(0, h * 0.5, front - 0.01), _glass(data.accent_color))
			_box(root, Vector3(0.05, h * 0.3, 0.05), Vector3(w * 0.35, h * 0.55, front - 0.04), steel)
			_box(root, Vector3(w, h * 0.08, 0.02), Vector3(0, h * 0.95, front - 0.02), accent)


## Biblioteca: marco, repisas y libros de colores.
static func _bookshelf(root: Node3D, w: float, d: float, h: float, main: Material) -> void:
	_box(root, Vector3(w, h, 0.04), Vector3(0, h * 0.5, d * 0.5 - 0.02), main)
	for sx: float in [-1.0, 1.0]:
		_box(root, Vector3(0.04, h, d), Vector3(sx * (w * 0.5 - 0.02), h * 0.5, 0), main)
	var shelves := 5
	var colors: Array[Color] = [Color(0.7098, 0.3294, 0.2275), Color(0.1804, 0.3059, 0.5608), Color(0.1843, 0.4196, 0.3098),
		Color(0.9608, 0.7725, 0.2588), Color(0.9569, 0.9373, 0.902), Color(0.4196, 0.2667, 0.1608)]
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in shelves:
		var y := 0.02 + i * (h - 0.04) / shelves
		_box(root, Vector3(w - 0.08, 0.03, d), Vector3(0, y, 0), main)
		if i == shelves:
			continue
		var x := -w * 0.5 + 0.08
		while x < w * 0.5 - 0.12:
			var bw := rng.randf_range(0.03, 0.07)
			var bh := rng.randf_range(0.2, 0.3)
			_box(root, Vector3(bw, bh, d * 0.75), Vector3(x + bw * 0.5, y + 0.015 + bh * 0.5, 0), _mat(colors[rng.randi() % colors.size()]))
			x += bw + 0.005
	_box(root, Vector3(w, 0.03, d), Vector3(0, h - 0.015, 0), main)


## Forma de colisión del mueble (las puertas solo chocan en sus marcos).
static func add_collision(body: CollisionObject3D, data: FurnitureData) -> void:
	var fp := data.footprint(0)
	if data.shape == FurnitureData.Shape.DOOR:
		# Choca igual que se ve: los dos marcos y el muro de encima; el hueco queda libre.
		var jamb := door_jamb(fp.x)
		var opening := minf(ArtScale.DOOR_HEIGHT, data.height)
		for x in [-fp.x * 0.5 + jamb * 0.5, fp.x * 0.5 - jamb * 0.5]:
			_shape(body, Vector3(jamb, opening, 0.15), Vector3(x, opening * 0.5, 0))
		if data.height > opening:
			_shape(body, Vector3(fp.x, data.height - opening, 0.15), Vector3(0, (data.height + opening) * 0.5, 0))
	elif data.shape == FurnitureData.Shape.WALL:
		_shape(body, Vector3(fp.x, data.height, 0.15), Vector3(0, data.height * 0.5, 0))
	elif data.shape == FurnitureData.Shape.GLASS_CASE:
		# Solo la base choca: así se puede agarrar el pescado que está en la vitrina.
		_shape(body, Vector3(fp.x, data.height * 0.55, fp.y), Vector3(0, data.height * 0.275, 0))
	else:
		_shape(body, Vector3(fp.x, maxf(data.height, 0.3), fp.y), Vector3(0, maxf(data.height, 0.3) * 0.5, 0))


## Pone un material transparente (verde = se puede, rojo = no) a todo el modelo.
static func tint(node: Node, color: Color) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_apply_override(node, mat)


static func _apply_override(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = mat
	for child in node.get_children():
		_apply_override(child, mat)


## Ancho de cada marco de la puerta: lo que sobra del hueco de 0,9 m, repartido a cada lado.
static func door_jamb(width: float) -> float:
	return maxf((width - ArtScale.DOOR_WIDTH) * 0.5, 0.04)


## Material base compartido (ArtMaterials): no se modifica, porque lo usan otros muebles.
static func _mat(c: Color, kind := ArtMaterials.Kind.MATTE) -> StandardMaterial3D:
	return ArtMaterials.colored(c, kind)


static func _glass(c: Color) -> StandardMaterial3D:
	return ArtMaterials.colored(Color(c.r, c.g, c.b, 0.3), ArtMaterials.Kind.GLASS)


## Material que brilla (lámparas y pantallas): una copia, para no cambiar el compartido.
static func _emissive(c: Color, energy: float) -> StandardMaterial3D:
	var m := ArtMaterials.colored(c).duplicate() as StandardMaterial3D
	m.emission_enabled = true
	m.emission = c * energy
	return m


static func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mat
	return _add(parent, mesh, pos)


static func _cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material,
		rotation := Vector3.ZERO) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.material = mat
	_add(parent, mesh, pos).rotation = rotation


static func _sphere(parent: Node3D, radius: float, pos: Vector3, mat: Material, scale := Vector3.ONE) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.material = mat
	_add(parent, mesh, pos).scale = scale


static func _add(parent: Node3D, mesh: Mesh, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi


static func _shape(body: CollisionObject3D, size: Vector3, pos: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	cs.position = pos
	body.add_child(cs)
