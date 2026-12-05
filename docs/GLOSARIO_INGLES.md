# Glosario del inglés

Un nombre por cosa en la columna `en` de `translations/textos.csv` (inglés de EE. UU.). Sale del glosario del
traductor de la Fase 17 (`docs/beta/jurado/traductor_ingles.md`), con los cambios de las Fases 20 y 22
(D-371 a D-376). La batería `tests/fase22_tests.gd` revisa las palabras de la columna "Evitar" y las reglas de abajo.

## Términos

| Español | Inglés | Evitar | Nota |
|---|---|---|---|
| la finca (Noruega) | **the plant** ("the old plant in Norway", "an old fish plant") | farm, property | "Buy the farm" quiere decir morir. "Farm" solo en **fish farm** (la acuicultura, `STAGE_FLOTA`) |
| la planta con muelle | **the dockside plant** | the plant with a dock | |
| la nave · el galpón · el complejo | **processing hall** · **shed** · **industrial complex** | | |
| la flota y la acuicultura | **the fleet and fish farm** | | |
| las jaulas | **(salmon) pens** | cages | |
| la exportadora | **the export company** | export house | |
| la mayor empresa de Noruega | **Norway's biggest seafood company** | biggest fish company | Igual que la tienda |
| la banda | **conveyor belt** (la primera vez), **belt** después | line, conveyor line | "Line" es solo la línea (Line 1, Line 2…) |
| la línea · el tablero de la línea | **line** · **line board** | | |
| el surtidor · el jefe de planta · el operario | **forklift driver** · **plant manager** · **worker** | | |
| el local | **shop** ("abandoned shop") | premises, places, space | |
| la pescadería | **fish shop** | | |
| el tablero de tareas del local | **task board** (letrero: TASK BOARD) | task list, your fish shop's board | |
| la carretilla | **cart** (street cart en la tienda) | | |
| la tabla · la pizarra de precios | **cutting board** · **price board** | board solo | |
| la ñapa | **ñapa** (para explicarla: "a ñapa, a little something extra") | extra, extras, little extra | La acción de la tecla se llama "Ñapa" |
| los limones | **limes** | lemons | En Colombia el limón es lima |
| el resumen del día | **end-of-day summary** ("the summary" si ya se nombró en la misma frase) | day summary, night summary | |
| la partida guardada · la ranura | **save** · **save slot** ("Save 2 — Day 14") | game, saved game | "Game" queda para la partida que se juega ("New game") |
| partida dañada | **corrupted** | damaged | |
| el ayudante (de mostrador) | **assistant** (**counter assistant**) | helper | "Helper" es solo el ayudante del mayorista |
| la orden del ayudante | **job** ("Assistant's job: Line only") | orders | "Order" es el pedido del cliente |
| el pedido (de la planta) | **order** | contract | |
| el mando | **controller** | gamepad | |
| cambiar teclas · teclas de fábrica | **Key bindings** · **Restore defaults** | Change keys, Default keys | |
| despedir | **Fire** | Dismiss | |
| el estado (en el mapa) | **Status** | State | |
| el libro de cuentas | **ledger** | account book | |
| la plaza de mercado | **market hall** ("the market hall" en una frase) | | Los nombres de zona son títulos: "New zone unlocked: %s!" |
| el cliente habitual | **Neighborhood regular** | Regular neighbor | |
| la señora del sancocho | **Sancocho cook** | Fish stew cook | |
| la meta de arriba a la derecha | **goal** / **step** | hints | |
| Plan de mañana | **Plan for tomorrow** | Plan tomorrow | |
| requisito de reputación | **Requires 3.5 reputation** | Needs reputation 3.5 | |
| reputación 3,5 de 5 | **3.5 out of 5** | of 5 | |

## Reglas

- **Plurales**: un número que puede ser 1 no va delante de un sustantivo en plural. Se escribe "Scale stains on the
  floor: %d", "Recent days: %d", "Days of work: %d" (y en español "Manchas de escamas en el piso: %d"). Los textos que
  nunca reciben 1 (capacidades, pedidos de 30 cajas, socios al vender) están en `PLURAL_OK` de `tests/fase22_tests.gd`
  con su porqué.
- **Huecos**: `%s`, `%d`, `%.1f` van en el mismo orden en los dos idiomas (Godot los llena en orden).
- **Porcentajes**: en inglés pegados ("100%", "+10%"); en español con espacio ("100 %"). Los que arma el código usan
  `FMT_PERCENT` y `FMT_PERCENT_SIGNED`. Un texto sin huecos lleva "%" sencillo (con "%%" se vería doble).
- **Mayúsculas**: "Day 3" con número; los logros en Title Case ("Seafood Tycoon"); las misiones en minúscula de
  oración ("A loyal following").
- **Comillas**: dobles y rectas para citar botones ("Open", "Renovate", "Plan for tomorrow"); puntos suspensivos "…".
  Si cambia el nombre de un botón, cambien también los textos que lo citan.
- **Ortografía de EE. UU.**: gray, canceled, line up (no queue), more eager.
- **Reloj**: 24 horas ("At 14:00 the day ends"), igual que el HUD (D-375).
- **Clic derecho**: "right click" es el nombre de la tecla (sustantivo); como verbo se escribe "use {right_click_lc} on
  …", que sirve también si el jugador cambia la tecla.
- **Especies**: se traducen cuando tienen nombre común en EE. UU. (red tilapia, catfish, red snapper); las que no, van en
  español (bocachico, cachama, corvina).
- **Lugares pintados**: los letreros de lugares no se traducen (D-140): "Catedral de San Juan", "CAÑAVERAL MALL".
- **Jurado traductor de la Fase 22 (ronda 1)**: "captions" (no "subtitles": no hay voces que traducir) en todo lo de los
  subtítulos; "local price" para el precio de referencia (en cualquier zona); "sancocho cook" para la señora del
  sancocho; los nombres de zona van como etiqueta al principio ("%s: your reputation has dropped…"), nunca después de una
  preposición ("…in Market hall" se lee mal); "status", nunca "state", para los estados.
