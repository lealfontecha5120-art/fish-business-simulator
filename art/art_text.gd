class_name ArtText
## Tamaños del texto en 3D (docs/ESTILO.md, sección 4.3), medidos por el alto de las mayúsculas:
## - SIGN (letrero): 30 cm, Baloo 2. Nombres de negocios y lugares.
## - HINT (indicación): 14 cm, Nunito. Qué se puede hacer, para leer de lejos ("E: comprar").
## - BUBBLE (globo): 7 cm, Nunito. Lo que dicen o hacen las personas, el estado de las cosas y
##   el nombre de los objetos ("Caneca de basura").
##   (ESTILO.md decía 11 cm; a 11 cm los globos de la fila se salían de la pantalla, D-099.)
## - NEAR (de cerca): 4 cm, Nunito. Solo lo escrito en objetos pequeños que se leen a un brazo
##   de distancia (la pizarra de precios y el avance en la tabla de picar): a 11 cm no caben.
## Las letras se dibujan rasterizadas, con mipmaps, a buen tamaño, y con contorno azul noche
## (las MSDF de estas fuentes variables dejaban manchas negras en la B, el 8 y otras, D-117).
## En las escenas, cada Label3D dice su tamaño con el metadato "art_text" (sign, hint, bubble o
## near); "art_text_width" es el ancho máximo en metros (se parte la línea) y "art_text_sub"
## pone las líneas 2 y siguientes de un letrero en un tamaño menor. apply_tree() los aplica al
## cargar la escena; los textos que se crean desde el código llaman a apply().

enum Size { SIGN, HINT, BUBBLE, NEAR }

const SIZE_NAMES: Array[String] = ["sign", "hint", "bubble", "near"]
const META_SIZE := &"art_text"
const META_WIDTH := &"art_text_width"
const META_SUB := &"art_text_sub"
const CAP_HEIGHT: Array[float] = [0.30, 0.14, 0.07, 0.04]
## Alto de las mayúsculas de cada fuente, en fracción de su tamaño (sale del archivo de la fuente).
const BALOO_CAP := 0.602
const NUNITO_CAP := 0.705
const BALOO_PATH := "res://assets/fonts/Baloo2[wght].ttf"
const NUNITO_PATH := "res://assets/fonts/Nunito[wght].ttf"
## Peso de la letra de cada tamaño (las dos fuentes son variables).
const WEIGHT: Array[int] = [800, 800, 700, 700]
## Tamaño de dibujo de la letra de cada tamaño (más grande donde la letra se ve más grande en
## pantalla, para que no se vea borrosa); el alto real en metros lo da pixel_size.
const FONT_SIZES: Array[int] = [128, 96, 96, 64]
## Contorno, en píxeles de una letra de 64 (se escala con el tamaño de dibujo). Las letras
## rasterizadas necesitan un contorno más grueso que las MSDF para verse igual (D-123).
const OUTLINE: Array[int] = [24, 22, 14, 20]
const OUTLINE_COLOR := Color(0.071, 0.129, 0.184)  # azul noche de la paleta
## Ancho al que se parte la línea si nadie dice otro (metros; 0 = no se parte).
const DEFAULT_WIDTH: Array[float] = [0.0, 2.6, 1.5, 0.0]
## Interlineado: Baloo 2 trae mucho espacio entre líneas; se junta para letreros de 2 líneas.
const LINE_SPACING: Array[float] = [-0.45, -0.2, -0.32, -0.15]

static var _fonts := {}


## Aplica un tamaño a un texto 3D. `width` (metros) parte las líneas para que quepa.
static func apply(label: Label3D, size: Size, width := -1.0) -> void:
	var font_size := FONT_SIZES[size]
	label.font = font(size)
	label.font_size = font_size
	label.pixel_size = CAP_HEIGHT[size] / (_cap_ratio(size) * font_size)
	label.outline_size = roundi(OUTLINE[size] * font_size / 64.0)
	label.outline_modulate = OUTLINE_COLOR
	label.line_spacing = LINE_SPACING[size] * font_size
	var w := DEFAULT_WIDTH[size] if width < 0.0 else width
	if w > 0.0:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.width = w / label.pixel_size
	label.set_meta(META_SIZE, SIZE_NAMES[size])
	# Fase 21 (P-04): los textos que se leen de cerca crecen con "Tamaño del texto" y tienen un mínimo en
	# pantalla (autoload/world_text.gd). El tamaño de siempre queda guardado.
	if size != Size.SIGN:
		label.set_meta(WorldText.META_BASE, label.pixel_size)
		label.add_to_group(WorldText.GROUP)


## Aplica el tamaño a todos los textos 3D de `root` que lo dicen en su metadato.
static func apply_tree(root: Node) -> void:
	for node in root.find_children("*", "Label3D", true, false):
		var label := node as Label3D
		if not label.has_meta(META_SIZE) or label.has_meta(&"art_text_done"):
			continue
		var size := SIZE_NAMES.find(str(label.get_meta(META_SIZE)))
		if size < 0:
			continue
		var width := float(label.get_meta(META_WIDTH, -1.0))
		apply(label, size as Size, width)
		label.set_meta(&"art_text_done", true)
		if label.has_meta(META_SUB):
			_split_sign(label, SIZE_NAMES.find(str(label.get_meta(META_SUB))) as Size, width)


## Alto de las mayúsculas de un texto 3D en metros (lo usan las pruebas).
static func cap_height_of(label: Label3D) -> float:
	var size := SIZE_NAMES.find(str(label.get_meta(META_SIZE, "")))
	var ratio := _cap_ratio(size as Size) if size >= 0 else NUNITO_CAP
	return label.font_size * label.pixel_size * ratio


static func _cap_ratio(size: Size) -> float:
	return BALOO_CAP if size == Size.SIGN else NUNITO_CAP


## Letrero de varias líneas (por ejemplo "MAYORISTA" y abajo "Pescados del Magdalena"): la
## primera línea queda en su tamaño y las demás van debajo en el tamaño `sub`. El texto sigue
## saliendo de la misma clave de traducción, y se actualiza si cambia el idioma.
static func _split_sign(label: Label3D, sub: Size, width: float) -> void:
	var key := label.text
	var second := Label3D.new()
	second.name = "SubLine"
	second.modulate = label.modulate
	second.billboard = label.billboard
	label.add_child(second)
	apply(second, sub, width)
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	second.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	# Debajo de la primera línea, con un pequeño espacio entre las dos.
	var main := SIZE_NAMES.find(str(label.get_meta(META_SIZE)))
	second.position = Vector3(0, -(CAP_HEIGHT[main] * 0.5 + 0.1 + CAP_HEIGHT[sub] * 0.75), 0)
	var update := func() -> void:
		if not is_instance_valid(label):
			return
		var lines := label.tr(key).split("\n", true, 1)
		label.text = lines[0]
		second.text = lines[1] if lines.size() > 1 else ""
	update.call()
	Settings.settings_changed.connect(update)
	label.tree_exiting.connect(func() -> void:
		if Settings.settings_changed.is_connected(update):
			Settings.settings_changed.disconnect(update))


## Fuente de cada tamaño (se arma una sola vez con los datos de la fuente importada): letras
## rasterizadas con mipmaps (de lejos no titilan) y el peso del tamaño.
static func font(size: Size) -> Font:
	if not _fonts.has(size):
		var src := load(BALOO_PATH if size == Size.SIGN else NUNITO_PATH) as FontFile
		var base := FontFile.new()
		base.data = src.data
		base.generate_mipmaps = true
		# Las letras de reserva de la fuente importada (flechas, ✓, ✗...: Fase 21, P-22) también en el texto 3D.
		base.fallbacks = src.fallbacks
		var v := FontVariation.new()
		v.base_font = base
		# Las claves son etiquetas OpenType en número ("wght" = peso); con texto no se aplican.
		v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): WEIGHT[size]}
		_fonts[size] = v
	return _fonts[size]
