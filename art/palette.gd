class_name Palette
## Acceso a la paleta de arte desde cualquier script: Palette.color("terracota").
## Los colores viven en art/palette.tres (archivo de datos); ver docs/ESTILO.md, sección 4.1.

const PATH := "res://art/palette.tres"

static var _data: PaletteData


static func data() -> PaletteData:
	if _data == null:
		_data = load(PATH) as PaletteData
	return _data


static func color(id: String) -> Color:
	return data().get_color(id)


## El color de la paleta más parecido para el ojo (distancia en el espacio OKLab), entre los
## que pueden usar los objetos del mundo: fachadas, carpintería, suelos, Noruega y tres acentos
## (turquesa, naranja pez y dorado moneda). Lo usa la conversión de modelos de Kenney.
## Conserva el alfa del color.
static func nearest(c: Color) -> Color:
	var d := data()
	var best := c
	var best_dist := INF
	var lab := _oklab(c)
	for i in d.ids.size():
		if not (d.groups[i] in ["fachadas", "carpinteria", "suelos", "noruega"] \
				or d.ids[i] in ["turquesa", "naranja_pez", "dorado_moneda"]):
			continue
		var p := _oklab(d.colors[i])
		var dist := lab.distance_squared_to(p)
		if dist < best_dist:
			best_dist = dist
			best = d.colors[i]
	best.a = c.a
	return best


static func _oklab(c: Color) -> Vector3:
	var lin := c.srgb_to_linear()
	var l := 0.4122214708 * lin.r + 0.5363325363 * lin.g + 0.0514459929 * lin.b
	var m := 0.2119034982 * lin.r + 0.6806995451 * lin.g + 0.1073969566 * lin.b
	var s := 0.0883024619 * lin.r + 0.2817188376 * lin.g + 0.6299787005 * lin.b
	l = signf(l) * pow(absf(l), 1.0 / 3.0)
	m = signf(m) * pow(absf(m), 1.0 / 3.0)
	s = signf(s) * pow(absf(s), 1.0 / 3.0)
	return Vector3(0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
		1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
		0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s)
