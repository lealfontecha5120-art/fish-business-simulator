class_name ArtMaterials
## Materiales base compartidos (docs/ESTILO.md, sección 4.4): mate, barniz, vidrio y acero,
## más hielo y agua con material propio. Viven en art/materials/*.tres (se ajustan desde el
## Inspector) y aquí se reparten:
## - vertex(tipo): para las mallas unidas (MeshBuilder, StaticMerger), con el color en los vértices;
## - colored(color, tipo): para piezas sueltas, una copia por color (se guarda y se reutiliza).

enum Kind { MATTE, VARNISH, GLASS, STEEL }

const PATHS: Array[String] = [
	"res://art/materials/mate.tres", "res://art/materials/barniz.tres",
	"res://art/materials/vidrio.tres", "res://art/materials/acero.tres",
]
const ICE_PATH := "res://art/materials/hielo.tres"
const WATER_PATH := "res://art/materials/agua.tres"
## Paso 6: follaje y telas que se mecen con el viento, y agua con olas (sombreadores propios).
const FOLIAGE_PATH := "res://art/materials/viento_follaje.tres"
const CANVAS_PATH := "res://art/materials/viento_lona.tres"
const WAVES_PATH := "res://art/materials/agua_olas.tres"
## Fuerza del viento de cada material con tiempo seco (metros); con lluvia se multiplica.
const WIND_STRENGTH := {FOLIAGE_PATH: 0.05, CANVAS_PATH: 0.02}

static var _vertex := {}
static var _colored := {}


## El material base tal como está en su archivo (no modificarlo: es compartido).
static func base(kind: Kind) -> StandardMaterial3D:
	return load(PATHS[kind]) as StandardMaterial3D


## Material compartido que toma el color de los vértices. Los colores se escriben como en
## el editor (sRGB): sin esto, en Forward+ lo unido se vería más claro que lo suelto (D-080).
static func vertex(kind := Kind.MATTE) -> StandardMaterial3D:
	if not _vertex.has(kind):
		var m := base(kind).duplicate() as StandardMaterial3D
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		if kind != Kind.GLASS:
			m.albedo_color = Color.WHITE
		_vertex[kind] = m
	return _vertex[kind]


## Material de un color: todas las piezas del mismo color y tipo comparten uno solo.
## En el vidrio, la transparencia sale del alfa del color (si es 1, se usa la del archivo).
static func colored(color: Color, kind := Kind.MATTE) -> StandardMaterial3D:
	var key := "%d:%s" % [kind, color.to_html()]
	if not _colored.has(key):
		var m := base(kind).duplicate() as StandardMaterial3D
		var c := color
		if kind == Kind.GLASS and color.a >= 0.999:
			c.a = m.albedo_color.a
		if kind != Kind.GLASS and color.a < 0.999:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = c
		_colored[key] = m
	return _colored[key]


static func ice() -> StandardMaterial3D:
	return load(ICE_PATH) as StandardMaterial3D


static var _ice_chunks: StandardMaterial3D


## Hielo picado (G5): trozos que brillan, con el color en los vértices (blanco azulado). Es opaco: así los
## trozos no se ordenan mal entre ellos (como pasaría si fueran transparentes) y no cuestan más de dibujar.
static func ice_chunks() -> StandardMaterial3D:
	if _ice_chunks == null:
		var m := vertex(Kind.MATTE).duplicate() as StandardMaterial3D
		m.roughness = 0.1
		m.metallic_specular = 0.85
		m.rim_enabled = true
		m.rim = 0.35
		m.rim_tint = 0.3
		_ice_chunks = m
	return _ice_chunks


static func water() -> StandardMaterial3D:
	return load(WATER_PATH) as StandardMaterial3D


## Material de follaje con viento (copas de los árboles): color en los vértices, como vertex().
static func foliage() -> ShaderMaterial:
	return load(FOLIAGE_PATH) as ShaderMaterial


## Material de tela con viento (toldos, sombrillas, banderines): se mueve menos y más rápido.
static func canvas() -> ShaderMaterial:
	return load(CANVAS_PATH) as ShaderMaterial


static func waves() -> ShaderMaterial:
	return load(WAVES_PATH) as ShaderMaterial


## Con lluvia (G6) lo de afuera se ve mojado: lo mate y lo barnizado brillan más. `wet` = false vuelve al
## brillo de siempre (al salir de la zona o cuando deja de llover). Cambia los materiales compartidos.
static var _wet := false


static func set_wet(wet: bool) -> void:
	if wet == _wet:
		return
	_wet = wet
	for kind: Kind in [Kind.MATTE, Kind.VARNISH]:
		var dry := base(kind)
		var m := vertex(kind)
		m.roughness = dry.roughness * (0.62 if wet else 1.0)
		m.metallic_specular = minf(dry.metallic_specular + (0.15 if wet else 0.0), 1.0)


static func is_wet() -> bool:
	return _wet


## Cambia la fuerza del viento de todo (1 = día seco; la lluvia trae más viento).
static func set_wind(factor: float) -> void:
	for path: String in WIND_STRENGTH:
		(load(path) as ShaderMaterial).set_shader_parameter("strength", float(WIND_STRENGTH[path]) * factor)

