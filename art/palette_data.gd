class_name PaletteData
extends Resource
## Paleta de arte "barrio alegre low-poly" (docs/ESTILO.md, sección 4.1): 36 colores en 5 grupos.
## Cada color tiene un id (para el código), un nombre (para las personas) y un grupo.
## Se edita desde el Inspector en art/palette.tres; el código la lee con Palette.color("ocre").

@export var ids: PackedStringArray = []
@export var names: PackedStringArray = []
## fachadas, carpinteria, suelos (techos, suelos y naturaleza), noruega o interfaz.
@export var groups: PackedStringArray = []
@export var colors: PackedColorArray = []


func get_color(id: String) -> Color:
	var i := ids.find(id)
	if i < 0:
		push_error("La paleta no tiene el color '%s'" % id)
		return Color.MAGENTA
	return colors[i]


func has_color(id: String) -> bool:
	return ids.has(id)


## Ids de los colores de un grupo.
func ids_in_group(group: String) -> PackedStringArray:
	var out := PackedStringArray()
	for i in ids.size():
		if groups[i] == group:
			out.append(ids[i])
	return out
