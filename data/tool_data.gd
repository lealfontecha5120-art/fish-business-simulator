class_name ToolData
extends Resource
## Una herramienta o mejora de un nivel (cuchillo de cocina, triciclo...). Un archivo .tres
## por nivel en data/tools/, editable desde el Inspector de Godot. El nivel 1 de cada
## categoría es lo que el jugador tiene al empezar.

enum Category { KNIFE, SCALER, SCALE, COOLER, UNIFORM, VEHICLE, CLEANING, REPAIR }

const CATEGORY_KEYS: Array[String] = ["TOOLCAT_KNIFE", "TOOLCAT_SCALER", "TOOLCAT_SCALE",
	"TOOLCAT_COOLER", "TOOLCAT_UNIFORM", "TOOLCAT_VEHICLE", "TOOLCAT_CLEANING", "TOOLCAT_REPAIR"]
## Efectos multiplicadores (1 = sin efecto) y la clave de texto que los describe.
const MULTIPLIER_EFFECTS := {
	"scale_speed": "EFFECT_SCALE_SPEED", "cut_speed": "EFFECT_CUT_SPEED", "pack_speed": "EFFECT_PACK_SPEED",
	"ice_melt": "EFFECT_ICE_MELT", "iced_decay": "EFFECT_ICED_DECAY", "decay": "EFFECT_DECAY",
	"price_tolerance": "EFFECT_PRICE_TOLERANCE", "patience": "EFFECT_PATIENCE", "tip": "EFFECT_TIP",
	"interest": "EFFECT_INTEREST", "clean_speed": "EFFECT_CLEAN_SPEED", "repair_speed": "EFFECT_REPAIR_SPEED",
}

@export var id := ""
@export var name_key := ""
@export var category: Category = Category.KNIFE
@export var level := 1
@export var price := 0.0
@export var required_reputation := 0.0
## Si no está vacío, el efecto solo aplica trabajando en esa zona (y se necesita su permiso).
@export var requires_zone := ""

@export_group("Efectos")
## Velocidad de escamar (2 = el doble de rápido).
@export var scale_speed := 1.0
## Velocidad de eviscerar, cortar postas y filetear.
@export var cut_speed := 1.0
@export var pack_speed := 1.0
## Velocidad a la que se derrite el hielo (0.5 = dura el doble).
@export var ice_melt := 1.0
## Daño del pescado guardado con hielo.
@export var iced_decay := 1.0
## Daño del pescado en general (sombra del toldo).
@export var decay := 1.0
## Cuánto más aceptan pagar los clientes.
@export var price_tolerance := 1.0
@export var patience := 1.0
@export var tip := 1.0
## Más gente interesada en comprar.
@export var interest := 1.0
## Velocidad de limpiar manchas (renovación).
@export var clean_speed := 1.0
## Velocidad de reparar y pintar (renovación) y facilidad de los minijuegos.
@export var repair_speed := 1.0
## Capacidad de pescado (solo vehículos; 0 = no cambia).
@export var capacity := 0
## El inspector sanitario da el doble de reputación al aprobar.
@export var inspection_bonus := false


## Textos de los efectos de este nivel, por ejemplo "Escamar 1.5× más rápido".
func describe(translator: Object) -> PackedStringArray:
	var lines: PackedStringArray = []
	for field: String in MULTIPLIER_EFFECTS:
		var value: float = get(field)
		if is_equal_approx(value, 1.0):
			continue
		var key: String = MULTIPLIER_EFFECTS[field]
		if field in ["ice_melt", "iced_decay", "decay"]:
			lines.append(translator.tr(key) % int(round((1.0 - value) * 100.0)))
		elif field in ["price_tolerance", "patience", "tip", "interest"]:
			lines.append(translator.tr(key) % int(round((value - 1.0) * 100.0)))
		else:
			lines.append(translator.tr(key) % value)
	if capacity > 0:
		lines.append(translator.tr("EFFECT_CAPACITY") % capacity)
	if inspection_bonus:
		lines.append(translator.tr("EFFECT_INSPECTION"))
	if requires_zone != "":
		lines.append(translator.tr("EFFECT_ONLY_IN_ZONE") % translator.tr(GameState.get_zone(requires_zone).name_key))
	return lines
