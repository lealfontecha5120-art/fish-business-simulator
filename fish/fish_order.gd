class_name FishOrder
extends RefCounted
## Pedido de un cliente: qué especie quiere y cómo la quiere preparada.

enum Prep { WHOLE, CLEAN, STEAKS, FILLET }
enum Step { SCALE, GUT, STEAKS, FILLET, PACK }

const PREP_KEYS: Array[String] = ["PREP_WHOLE", "PREP_CLEAN", "PREP_STEAKS", "PREP_FILLET"]
const STEP_KEYS: Array[String] = ["STEP_SCALE", "STEP_GUT", "STEP_STEAKS", "STEP_FILLET", "STEP_PACK"]
## Pasos de corte: un pescado solo puede tener uno de ellos.
const CUT_STEPS: Array[int] = [Step.STEAKS, Step.FILLET]

var species_id := ""
var prep: Prep = Prep.CLEAN


func _init(p_species_id := "", p_prep: Prep = Prep.CLEAN) -> void:
	species_id = p_species_id
	prep = p_prep


## Pasos en orden que necesita este pedido.
static func steps_for(p: Prep) -> Array[int]:
	match p:
		Prep.WHOLE:
			return [Step.PACK]
		Prep.CLEAN:
			return [Step.SCALE, Step.GUT, Step.PACK]
		Prep.STEAKS:
			return [Step.SCALE, Step.GUT, Step.STEAKS, Step.PACK]
		Prep.FILLET:
			return [Step.SCALE, Step.GUT, Step.FILLET, Step.PACK]
	return []


func required_steps() -> Array[int]:
	return steps_for(prep)


## Texto para mostrar, por ejemplo "Bocachico · en postas".
func get_text(translator: Object) -> String:
	var s := GameState.get_species(species_id)
	var name := translator.tr(s.name_key) if s else species_id
	return "%s · %s" % [name, translator.tr(PREP_KEYS[prep])]
