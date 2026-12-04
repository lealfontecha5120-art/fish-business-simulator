# Revisión del inglés: traductor y editor nativo (inglés de EE. UU.)

Material revisado: las 1.474 filas de `translations/textos.csv` (todas), `docs/TIENDA_STEAM.md`, `docs/NOTAS_VERSION.md`,
unas 20 capturas de `1280x800_en_120/` y `1280x800_en_100/`, y el código donde hacía falta ver cómo se llenan los huecos
(`%d`, `{hold}`, `{right_click_lc}`) para saber si un plural puede fallar de verdad.

## 1. Nota: **3,5 de 5**

El inglés es correcto y amable casi siempre, y el primer acto se juega sin tropiezos; pero hay unos pocos errores muy
visibles ("Buy the farm", "board" para dos cosas en la guía del primer día, "There are 1 scale stains", "Last 1 days",
la ñapa convertida en "extra"), varios términos con dos o tres nombres, y el segundo acto se lee más a traducción
literal (frases largas encadenadas con dos puntos).

## 2. Problemas encontrados

Gravedad: **Alta** = un nativo lo nota enseguida y el juego se ve descuidado, o cambia el sentido; **Media** = raro o
inconsistente; **Baja** = estilo. Frecuencia: **siempre** (pantallas que ve todo el mundo), **a veces**, **rara**.
Las Bajas parecidas van agrupadas en una fila.

| # | Gravedad | Frecuencia | Clave | Inglés de hoy | Propuesta | Por qué |
|---|---|---|---|---|---|---|
| 1 | Alta | a veces | `FINCA_BUY`, `FINCA_CONFIRM_AGAIN`, `MISSION_FINCA_DESC`, `ACH_FINCA_DESC`, y las otras 25 claves que dicen "farm" por *finca* (`PLANT_NAME`, `FINCA_TITLE`, `FINCA_TEXT`, `PLANT_WELCOME`, `HOWTO_FINCA_TITLE`, `SUMMARY_PLANT_TOMORROW`…) | "Buy the farm and move · %s" · "Buy the farm in Norway." · "The farm" · "A farm on the edge of the port…" | "Buy the property and move · %s" · "Buy the property in Norway." · "The property" · "A property on the edge of the harbor, with an old shed and a conveyor belt that still works. …" (y "property" en todas las demás) | "To buy the farm" es un modismo que significa **morir**: "Buy the farm and move" da risa. Además "farm" hace pensar en una granja o en cría de peces, y el juego ya usa "fish farm" para la acuicultura (`STAGE_FLOTA`): la misma palabra nombra dos cosas. El logro sale en la lista de logros de Steam. |
| 2 | Alta | siempre | `GOAL_PRICES`, `GOAL_PUT_ON_BOARD`, `GOAL_WORK`, `GOAL_TAKE_READY`, `GOAL_WAIT`, `HINT_TOO_EXPENSIVE`, `HINT_GAVE_UP`, `HOWTO_FIRST_DAY`, `HOWTO_STREET`, `HOWTO_CUSTOMERS`, `EVENT_RIVAL`, `WEDDING_TOO_EXPENSIVE`, `GOAL_SHOP_ORDER`, `GOAL_SHOP_CALL` | "Check your prices on the board next to the cart" y, dos pasos después, "Take that fish from the cart and put it on the board" | Pizarra = "price board": "Check your prices on the price board next to the cart", "lower the price a little on the price board". Tabla = "cutting board": "…and put it on the cutting board", "{hold} on the cutting board to prepare the fish", "Take the fish from the cutting board ({interact})" | "Board" nombra a la vez la pizarra de precios y la tabla de cortar, que están juntas en la carretilla y salen en los mismos 5 pasos de la guía del primer día. El jugador no sabe a cuál ir. El español sí las distingue (pizarra / tabla). |
| 3 | Alta | a veces | `GOAL_SHOP_CLEAN` | "There are %d scale stains on the floor: clean them ({hold_lc}) before the inspector comes" | "Scale stains on the floor: %d. Clean them ({hold_lc}) before the inspector comes" | Plural mal armado: con una sola mancha (lo más común, salen de a una al escamar) dice "There are 1 scale stains". |
| 4 | Alta | a veces | `LEDGER_WEEK`, `LEDGER_TOTAL` | "Last %d days: profit %s (%s per day on average)" · "Profit over the %d recorded days: %s" | "Recent days: %d · profit %s (%s per day on average)" · "Days recorded: %d · total profit: %s" | El código usa `week.size()` y `history.size()`: el día 2 el libro de cuentas dice "Last 1 days" y "the 1 recorded days". (Revisé los otros plurales: "And %d more missions" y "in %d days" nunca reciben 1.) |
| 5 | Alta | a veces | `MISSION_NAPAS`, `MISSION_NAPAS_DESC`, `ACH_NAPA`, `ACH_NAPA_DESC` | "With a little extra" · "Use {offer_extra} to give 10 extras when haggling." · "The little extra" · "Give your first extra." | "A little ñapa" · "Use {offer_extra} to give 10 ñapas when haggling." · "Ñapa!" · "Give your first ñapa." | Rompe la regla del proyecto (la ñapa no se traduce) y el HUD, la ayuda y el resumen dicen "ñapa": el jugador no sabe que "extra" es lo mismo. "Give your first extra" suena a "extra de película". El logro sale en Steam. |
| 6 | Alta | rara | `STAGE_TEXT_5` | "Each boat pays more for boxes from the six fishing lines (…) and each pen raises the value of trout and salmon, which no longer drop at the auction." | "Each boat raises the price of boxes from the six fishing lines (up to each line's daily quota; anything over that sells at the usual price), and each pen raises the value of trout and salmon, which no longer drop in price at the auction." | Cambia el sentido: dice que los barcos **compran** las cajas; en realidad cada barco sube lo que se paga por ellas. Es el texto de una compra cara. |
| 7 | Media | siempre | `BOARD_NO_ORDER` (dentro de `BOARD_ORDER`) | Sobre la tabla, desde el primer minuto: "Order: no customers" | `BOARD_NO_ORDER` = "none yet" → "Order: none yet" | "Pedido: no hay clientes" no casa en inglés: un pedido no es un cliente. Se ve en la primera captura del juego. |
| 8 | Media | siempre | `CTYPE_HABITUAL` | "Regular neighbor" (letrero sobre la primera clienta) | "Neighborhood regular" | "Regular neighbor" suena a "vecina normal, común"; se quiere decir "clienta de siempre del barrio". |
| 9 | Media | siempre | `HELP_INTERACT`, `HELP_PAD` | "Right click: throw / no" · "RB: throw / no" | "throw / decline" | "No" suelto no se entiende en la ayuda que está siempre en pantalla; la tecla lanza o rechaza el regateo. ("Cómo jugar" ya lo dice bien: "throw or say no".) |
| 10 | Media | siempre | `SUMMARY_AUTOSAVE` | "Today is already saved (the game saves itself at the end of every day)" | "Progress saved (the game autosaves at the end of each day)" | Calco del español: "today is saved" no se dice. Además ocupa dos renglones del resumen de cada día. |
| 11 | Media | siempre | `MENU_MAIN_MENU_LOSE_DAY`, `MENU_QUIT_LOSE_DAY` | "Main menu (today's progress is lost)" · "Quit game (today's progress is lost)" | "Main menu (today's progress will be lost)" · "Quit game (today's progress will be lost)" | En presente parece que ya se perdió; un aviso va en futuro. Sale cada vez que se pausa. |
| 12 | Media | siempre | (código) `format_money` en `autoload/game_state.gd` | "$1900.00", "$243180.00", "Buy · $20000.00" | "$1,900.00", "$243,180.00", "Buy · $20,000.00" | En inglés de EE. UU. los miles llevan coma; sin ella las cifras del segundo acto no se leen de un vistazo. Los textos fijos ya la usan ("Have $10,000."). |
| 13 | Media | siempre (demo) | `DEMO_END_FULL`, `DEMO_END` | "• Hire a helper, a delivery rider and a cleaner" · "…and earn 16 achievements" · "…what the full game has." | "• Hire a counter assistant, a delivery rider and a cleaner" · "…and earn 26 achievements" · "…what's in the full game." | En todo el juego es "assistant" ("helper" es el ayudante del mayorista). El juego tiene 26 logros (la tienda dice 26); "16" está mal también en español. Es la pantalla que vende el juego completo. |
| 14 | Media | a veces | `MISSION_FIRST_LOCAL`, `MISSION_FIRST_LOCAL_DESC`, `MISSION_RENOVATED_DESC`, `MISSION_SECOND_SHOP_DESC`, `ACH_RENOVATED_DESC`, `LOCAL_FROM_FINCA` | "Your own premises" · "…and buy premises." · "Finish renovating your premises." · "You can't buy places in Colombia from the farm in Norway" | "A shop of your own" · "Open the map with {tablet} and buy a shop." · "Finish renovating your shop." · "Fully renovate the abandoned shop in La Esperanza." · "You can't buy shops in Colombia from Norway" | El local tiene tres nombres: "shop" (en mapa, menús y letreros), "premises" (en misiones) y "places". "Premises" además suena a contrato de arriendo. |
| 15 | Media | a veces | `ZONE_UNLOCKED_MSG`, `GOAL_NEXT_ZONE`, `GOAL_NEXT_ZONE_REP`, `TOOL_NEEDS_ZONE`, `EFFECT_ONLY_IN_ZONE` | "You can now sell at %s!" (sale "…sell at Market hall!", "…at Girón (old town)!") · "Next goal: permit for %s (%s)" · "…to sell at %s" · "Needs the permit for %s" · "only at %s" | "New zone unlocked: %s!" · "Next goal: %s permit (%s)" · "Next goal: reach %.1f reputation to unlock %s" · "Requires the %s permit" · "%s only" | Los nombres de zona son títulos ("Market hall") y dentro de una frase piden "the" o "in". Con estas formas no hace falta artículo. |
| 16 | Media | a veces | `SEASON_TODAY` | "Today is %s! %s" → "Today is Bucaramanga Fair!", "Today is Holy Week!", "Today is Cod season (skrei)!" | "Today: %s! %s" | Falta el artículo ("the Bucaramanga Fair") y "today is + una semana" no se dice. Con "Today:" sirve para todas las temporadas. |
| 17 | Media | a veces | "day summary": `LOCAL_BOUGHT`, `LOCAL_HOW_TO`, `BUILD_READY`, `SELL_COMPANY_AT_NIGHT`, `HOWTO_FINCA` · "end-of-day summary": `HOWTO_SHOP`, `HOWTO_ZONES`, `HOWTO_GOALS`, `MISSION_FINCA_DESC` · "night summary": `HOWTO_FINAL` · "summary": `HOWTO_COMPANY` | Cuatro nombres para el resumen del día | Siempre "end-of-day summary" | Es la pantalla donde se toman las decisiones; con nombres distintos parecen pantallas distintas. |
| 18 | Media | a veces | `SLOT_INFO`, `SLOT_EMPTY`, `SLOT_BROKEN`, `SLOT_CONFIRM_REPLACE`, `SLOT_CONFIRM_DELETE`, `SLOTS_TITLE_LOAD`, `SLOTS_TITLE_NEW`, `MENU_SAVE_BROKEN`, `SAVE_RESTORED_BACKUP`, `SAVE_REPAIRED`, `QUICK_TEST_NO_SAVE`, `MOD_INTRO`, `MOD_NO_SAVE` | "Game %d — empty" · "Choose a saved game" · "Where should the new game go?" · "The saved game is damaged" · "Game %d — damaged (can't be opened)" · "your real game" (y `FINCA_ONE_WAY` dice "save slot") | "Save %d — empty" · "Save %d — Day %d · %s · %s" · "Choose a save" · "Choose a slot for the new game" · "The save file is corrupted" · "Save %d — corrupted (can't be loaded)" · "your real save" | La partida guardada se llama "game", "saved game" y "save slot". Y una partida rota, en inglés de juegos, es "corrupted": "damaged" es falso amigo de "dañada". |
| 19 | Media | a veces | `SUMMARY_ASSISTANT` | "Fish delivered by your assistant: %d" | "Fish sold by your assistant: %d" | "Delivered" se confunde con los domicilios ("deliveries"), que son otra cosa. |
| 20 | Media | a veces | `STAFF_ORDERS_ASSISTANT`, `STAFF_ORDER_SET`, `STAFF_ORDER_LINE`, `STAFF_ORDER_LINE_DELIVERIES`, `EMPLOYEE_ASSISTANT_DESC` | "Orders for the assistant:" · "Assistant's orders: %s." · "Only the line" · "The line and deliveries" · "…change the assistant's orders" | "Assistant's job:" · "Assistant's job: %s." · "Line only" · "Line and deliveries" · "…change the assistant's job" | En el juego "order" es el pedido del cliente; "Orders for the assistant: Only the line" se lee como pedidos. |
| 21 | Media | a veces | `HOWTO_GROWTH` | "At the hardware store buy better knives, scalers, scale, cooler, uniform and vehicle (tricycle, fixed stall). With reputation and money unlock the market hall." | "At the hardware store, buy better knives, scalers, scales, coolers, uniforms and vehicles (a tricycle, then a fixed stall). With enough reputation and money, you can unlock the market hall." | Faltan artículos, plurales y comas: se lee como telegrama. |
| 22 | Media | a veces | `HOME_ESPERANZA_DESC` | "…Sleeping in your own bed restores all your energy and decorating it lifts your mood." | "…Sleeping in your own bed restores all your energy, and decorating the house lifts your mood." | "It" se refiere a la cama: dice que decorar la cama sube el ánimo. |
| 23 | Media | a veces | `PLANT_WELCOME`, `FINCA_TEXT`, `DOOR_TEXT`, `STAGE_TEXT_2`, `HOWTO_FINCA`, `ACH_PLANT_CREW` | "The old line still works" · "a conveyor line" · "its belt" · "on the belt" · "Owner of the line" | "conveyor belt" la primera vez y "belt" después: "Welcome to your property in Norway. The old conveyor belt still works: the first tray of mackerel is here." · logro: "Line boss" | La banda tiene tres nombres. "Line" ya es la línea de producción (Line 1, Line 2…): "the old line" por la banda las confunde. ("Owner of the line" suena raro: el jugador es dueño de todas.) |
| 24 | Media | a veces | `HOWTO_COMPANY` frente a `STAGE_TEXT_5`, `OFFICE_CAGES`, `PLANT_PROMPT_FLEET` (y la tienda y las notas de versión) | "boats, cages, routes" · "salmon cages" | "pens" / "salmon pens" en todo | El mismo objeto con dos nombres; en inglés de acuicultura se dice "salmon pens" ("cages" suena a jaula de animales). |
| 25 | Media | rara | `CONTROLS_HELP` | "Press "Change" and then the new key or mouse button. The gamepad does not change." | "Press "Change", then the new key or mouse button. Controller buttons can't be remapped." | "The gamepad does not change" no dice nada; se quiere decir que los botones del mando no se pueden cambiar. |
| 26 | Media | rara | `OFFICE_TRUCKS` | "Trucks: %s per trip of %d boxes" (sale "Trucks: 1.0× per trip of 18 boxes") | "Trucks: %s speed · %d boxes per trip" | Así no tiene sentido ("1.0× por viaje"); `%s` es la velocidad. |
| 27 | Media | rara | `STAGE_TEXT_2`, `STAGE_TEXT_3`, `STAGE_TEXT_4`, `HOWTO_FINAL` | "It brings the port auction (…), the forklift driver and prime fish and trophy specimens (on the belt, …)." · "Orders from supermarkets and restaurants arrive (and from the starred restaurant), plus the inspection that gives the quality seal and the company brand." · "It brings the plant manager (faster workers and days he runs) and the lab." · "With the export house, the first day you reach the goal profit (shown at the office) brings the ending…" | "Unlocks the port auction (prices change daily), the forklift driver, and prime and trophy fish (on the belt, prime trays have a blue mark and trophy fish a gold one)." · "Unlocks orders from supermarkets and restaurants (including the starred restaurant), quality-seal inspections and your company brand." · "Unlocks the plant manager (faster workers, and he can run the plant for a day) and the lab." · "Once you own the export house, the first day you hit the target profit (shown in the office) triggers the ending…" | Frases encadenadas que se leen como traducción literal; "days he runs" no se entiende. Son las ventanas de compra de cada etapa. |
| 28 | Media | rara | `STAGE_PLANTA`, `MISSION_PLANT_PLANTA`, `MISSION_PLANT_PLANTA_DESC`, `PLANT_NEEDS_STAGE_3`, `HOWTO_COMPANY` | "The plant with a dock" · "Comes with the plant with a dock" | "The dockside plant" · "Comes with the dockside plant" | "With… with" suena torpe; "dockside plant" es el nombre natural. |
| 29 | Media | rara | `GOAL_NEXT_NONE` | "You have every upgrade available!" | "You've bought every upgrade!" | Se puede leer como "tiene todas las mejoras disponibles para comprar", lo contrario de lo que se quiere decir. |
| 30 | Media | rara | `OPT_GFX_CROWD_HINT` | "…Customers never change." | "…Customers are always shown." | "Customers never change" suena a "los clientes son siempre los mismos". |
| 31 | Media | rara | `SELL_HOW` | "Partners come from everything the company has earned: to double them you must earn four times as much. The first time, %d join as a gift." | "Your partners depend on everything the company has earned: to double them, you need to earn four times as much. The first time, you get %d for free." | "Partners come from…" no se entiende; "join as a gift" es literal. |
| 32 | Baja | siempre | `SUMMARY_TITLE`, `MENU_CONTINUE_DAY`, `LEDGER_BEST`, `SLOT_CONFIRM_REPLACE`, `SLOT_CONFIRM_DELETE`, `SUMMARY_DELEGATED` | "End of day %d (%s) · %s" · "Continue (day %d)" · "Best day: day %d (%s)" | "End of Day %d (%s) · %s" · "Continue (Day %d)" · "Best day: Day %d (%s)" | El HUD dice "Day 1": con número va con mayúscula. |
| 33 | Baja | siempre | `SHOP_MESS_CLEAN`, `PLANT_PROMPT_MACHINE`, `PLANT_MACHINE_HIT`, `OFFICE_BRAND`, `OFFICE_BRAND_MAXED`, `OFFICE_RESEARCH_PACKING`, `OFFICE_SEAL`, `SUMMARY_DELEGATED`, `MORNING_PLANT_CONTRACT`; en código: `ui/options_menu.gd` y `ui/plant_office_menu.gd` | "(%d %%)", "+10 %%", y en pantalla "100 %", "80 %", "Mackerel -1 %" | "%d%%" sin espacio: "100%", "+10%", "Mackerel −1%" | En inglés el % va pegado; el resto del texto ya lo hace así. |
| 34 | Baja | a veces | `FURN_FLOOR_EPOXY`, `DELIVERY_EXPIRED`, `SUMMARY_DELIVERIES`, `HOWTO_SHOP`, `SEASON_QUINCENA_DESC` | "Grey" · "cancelled" · "queue at the register" · "keener to buy" | "Gray" · "canceled" · "line up at the register" · "more eager to buy" | Ortografía y palabras británicas; el objetivo es inglés de EE. UU. |
| 35 | Baja | a veces | Varias (`LOCAL_BOUGHT`, `CONTROLS_HELP`, `OPT_QUALITY_HINT`, `CUSTOMER_GAVE_UP`, `EVENT_THIEF`…) | 'Renovate' (comillas simples), "Change" (dobles), “More…” (curvas); "..." y "…" | Una sola forma de comillas (dobles) y siempre "…" | Consistencia. Si cambian un botón citado ('Plan tomorrow', 'Renovate', 'Open', 'Staff'), cambien también el texto que lo cita. |
| 36 | Baja | a veces | `ZONE_NEEDS_REPUTATION`, `TOOL_NEEDS_REPUTATION`, `BUILD_NEEDS_REPUTATION`, `EMPLOYEE_NEEDS_REPUTATION`, `LOCAL_NEEDS_REPUTATION`, `LOCAL_REQUIRES`, `SUMMARY_MISSION_NEEDS_REPUTATION` | "Needs reputation %.1f" · "Requirement: reputation %.1f" · "needs a %.1f reputation" | "Requires %.1f reputation" (y "Requires %.1f reputation to buy") | Orden natural en inglés y una sola fórmula. |
| 37 | Baja | siempre | `SUMMARY_REPUTATION` | "Reputation: %.1f → %.1f of 5" | "Reputation: %.1f → %.1f out of 5" | "Of 5" suena cortado; se dice "out of 5". |
| 38 | Baja | siempre | `MENU_SUBTITLE` | "From the street cart to an empire" | "From Street Cart to Seafood Empire" | El "the" lo hace sonar traducido. La tienda dice "From a fish cart to a seafood empire": que sea la misma frase en los dos lugares. |
| 39 | Baja | siempre | `HUD_WELCOME` (frente a `HOWTO_FIRST_DAY`) | "Follow the hints at the top right" · "The goal at the top right always tells you what to do" | "Follow the steps at the top right" | El panel dice "First day · step 1 of 5" y luego "Next goal"; "hints" es un tercer nombre para lo mismo. |
| 40 | Baja | siempre | (código) reloj en `autoload/game_state.gd` (`"%02d:%02d"`), `HOWTO_FIRST_DAY`, `HOWTO_STREET` | "06:01" · "At 14:00 the day ends" · "from 6:00 to 14:00" | "6:01 AM" · "At 2 PM the day ends" · "from 6 AM to 2 PM" | En EE. UU. se usa el reloj de 12 horas; "14:00" obliga a hacer cuentas. Es decisión del equipo; si se deja de 24 h, que sea igual en el HUD y en el texto. |
| 41 | Baja | a veces | `HOWTO_CONTROLS`, `CONTROLS_HELP`, `BUILD_HELP_PAD` frente a `OPT_PAD_SENSITIVITY` | "With a gamepad" · "Gamepad:" · "Controller sensitivity" | "controller" en todo | Es la palabra común en EE. UU. y la que usa Steam ("Full Controller Support"). |
| 42 | Baja | a veces | `SUMMARY_PLAN` (y `MAP_BOUGHT`, que lo cita), `SUMMARY_OPEN_MAP`, `SHOP_CURRENT`, `OPT_CONTROLS`, `CONTROLS_TITLE`, `CONTROLS_RESET`, `OPT_UPSCALER`, `TOOL_MAX_LEVEL`, `STAFF_FIRE`, `MAP_STATE` | "Plan tomorrow" · "See city map ({tablet})" · "You have" · "Change keys" · "Default keys" · "When lowering the scale, use" · "You already have the best level" · "Dismiss" · "State: %s, %s" | "Plan for tomorrow" · "Open city map ({tablet})" · "Current" · "Key bindings" · "Restore defaults" · "Upscaler (below 100%)" · "Already at max level" · "Fire" · "Status: %s, %s" | Son las formas que usan los juegos en inglés. "State" es falso amigo de "estado". |
| 43 | Baja | a veces | `HINT_TOO_EXPENSIVE`, `HINT_SPOILED`, `HINT_GAVE_UP`, `GOAL_SHOP_CALL` y otros avisos | "That customer found it too expensive. Every customer pays differently: if it keeps happening, lower the price a little on the board." · "No fish: call the wholesaler with the red phone (next to the board)" | "That customer thought it was too expensive. Each customer has a different limit, so if this keeps happening, lower the price a little on the price board." · "Out of fish: call the wholesaler on the red phone (next to the task board)" | Los dos puntos encadenados son estilo del español y en inglés suenan a traducción. "Call with the phone" no se dice: "on the phone". |
| 44 | Baja | a veces | `TOKEN_RIGHT_CLICK_LC`, `HOWTO_SHOP`, `HINT_TOO_EXPENSIVE_SHOP`, `BUILD_HELP`, `KEY_MOUSE_RIGHT` | "To change prices, {right_click_lc} the phone" · "…by using {right_click_lc} on the phone." · "Right click: cancel" | "To change prices, use {right_click_lc} on the phone" · "…lower the price a little (use {right_click_lc} on the phone)." · "Right-click: cancel" | Como verbo se escribe "right-click". Y si el jugador cambia la tecla, "{right_click_lc} the phone" queda "Q the phone"; con "use … on" sirve para las dos. |
| 45 | Baja | a veces | `CTYPE_SANCOCHO` | "Fish stew cook" | "Sancocho cook" | Pierde el sabor colombiano que el juego cuida; la tienda sí nombra el sancocho. |
| 46 | Baja | a veces | `MISSION_SHOP_DAYS_40`, `ACH_TYCOON`, `MISSION_REGULARS_1800`, `MISSION_PLANT_NOTEBOOK`, `MISSION_PLANT_ROUTES` | "A shop with a history" · "Sea tycoon" · "A big clientele" · "An almost full notebook" · "To the whole world" | "A neighborhood institution" · "Seafood tycoon" · "A loyal following" · "A nearly full notebook" · "Around the world" | Títulos más naturales. "A shop with a history" sugiere un pasado turbio. |
| 47 | Baja | rara | `PLANT_PROMPT_TRUCK_AWAY`, `OBJ_PLANT_HIRE_SAVE`, `OBJ_PLANT_SAVE_DOOR`, `OBJ_PLANT_SAVE_STAGE`, `OFFICE_BOATS`, `OFFICE_SELL_CONFIRM`, `SUMMARY_DELEGATE`, `DOOR_TEXT`, `SELL_TEXT`, `SUMMARY_PLANT_INSPECTION_FAIL` | "The truck is back in %d s" · "Save %s for a worker at %s…" · "Own boats" · "Its nightly money stops." · "Let the plant manager run tomorrow" · "Each box makes %s, twice the previous line. It comes with its belt and its five stations" · "account book" · "The inspection didn't give the seal this time" | "Truck returns in %d s" · "Save up %s to hire a worker at %s…" · "Your boats" · "Its nightly income will stop." · "Let the plant manager take over tomorrow" · "Each box earns %s, twice as much as the previous line. It comes with its own conveyor belt and five stations" · "ledger" · "No quality seal this time (no harm done)" | Detalles del segundo acto que suenan literales ("own boats", "nightly money"). "Account book" choca con el menú "Ledger". |
| 48 | Baja | rara | `OBJ_PLANT_MACHINE`, `PLANT_LEARNED`, `OFFICE_CONTRACT_STAR` | "The %s works on its own" → "The Canning machine works…" · "You know how to do %s now" → "…how to do Receiving and weighing now" · "boxes of Salmon fillet" | "%s works on its own: …" · "New skill: %s. You can now hire a worker at the board" | Los nombres son títulos (con mayúscula) metidos en medio de una frase. |
| 49 | Baja | rara | `HOWTO_STAFF`, `MISSION_FIRST_HIRE_DESC` | "Scaling and gutting dirties the floor" · "On your fish shop's board press 'Staff'" · "Hire someone from your fish shop's board." | "Scaling and gutting dirty the floor" · "On the task board in your fish shop, press "Staff"" · "Hire someone from the task board in your fish shop." | Concordancia; y en pantalla ese tablero se llama "TASK LIST" (el botón "Staff" está en el tablero de la renovación). |
| 50 | Baja | rara | `ZONE_SIGN_GIRON` | "Saint John Cathedral" | Dejar "Catedral de San Juan" (o, si se traduce, "St. John's Cathedral") | D-140 dice que los nombres pintados de lugares no se traducen; y la forma inglesa natural es "St. John's". |
| 51 | Baja | siempre | `FISH_MOJARRA`, `FISH_BAGRE`, `FISH_PARGO` frente a `FISH_BOCACHICO`, `FISH_CACHAMA`, `FISH_CORVINA` | "Red tilapia", "Catfish", "Red snapper" traducidos; "Bocachico", "Cachama", "Corvina" no | Dejarlo así, pero escribir la regla real | Está bien (se traduce cuando hay nombre común en EE. UU.), pero contradice la regla "las especies colombianas van en español": anótenla para que nadie la "corrija" después. |
| 52 | Baja | a veces | `SUMMARY_AUTOSAVE_RETRY`, `DEMO_SAVE_RETRY`, `SAVE_FAILED`, `HUD_RESCUE_LOAN`, `BOARD_INCOMPATIBLE`, `OPT_WINDOW_MODE_HINT`, `DECK_PRESET_NOTICE`, `CONTROLS_FIXED_RESET`, `CREDITS_ART` | "Today could not be saved" · "…it will try again tonight" · "to start again" · "doesn't fit the order" · "Borderless … switches to other programs faster" · "Steam Deck level" · "Keys reset to default because the one you used is now fixed" · "made inside the project" | "Couldn't save today's progress" · "…the game will try again tonight" · "to start over" · "doesn't match the order" · "Borderless … lets you switch to other programs faster" · "Steam Deck preset" · "These keys were reset to default because their key is now reserved: %s. You can change them in Options > Key bindings." · "made in-house" | Frases que se entienden pero suenan traducidas. |
| 53 | Baja | rara | `OFFICE_LINE_ROW` | "%s · boxes today: %d · %s per box · workers: %d" (en la oficina queda "workers:" en un renglón y "4" en el siguiente) | "%s · boxes today: %d · %s/box · workers: %d" | Largo: en las capturas a 1280×800 con texto al 120 % **nada se corta**; esta es la única fila que parte mal. |

Total: **6 Altas, 25 Medias y 22 filas Bajas** (las Bajas agrupan unos 100 textos).

**Para quien aplique los cambios**
- Godot llena los huecos **en orden** (`%s`, `%d`): las propuestas mantienen el mismo orden de huecos que el original. No lo cambien al reescribir.
- `TOKEN_HOLD` ("Hold click") se queda como está: el código dibuja la última palabra ("click") como ícono del ratón, así que "Click and hold" rompería el ícono.
- Si cambian el nombre de un botón ('Plan tomorrow', 'Renovate', 'Open', 'Furnish', 'Staff'), busquen los textos que lo citan entre comillas.

**Lo que está bien y conviene no tocar**: "Would you take %s?", "No deal, then", "Thanks, neighbor!", "Fair trader" (buen juego de palabras para el logro de la Feria),
"keep an eye on your cart", "limes" para *limones* (en Colombia el limón es lima), "Bookshelf" para *biblioteca*, "Walk-in cooler",
"Chest freezer", "Payday" para *quincena*, y que el dinero sea siempre "$".

## 3. Glosario: términos para unificar

| Español | Inglés recomendado | Evitar | Nota |
|---|---|---|---|
| la finca | **the property** ("your property in Norway") | farm | "Buy the farm" = morir; "fish farm" ya es la acuicultura. Si quieren algo con más gancho en textos de venta: "an old fish plant on a fjord". |
| la banda | **conveyor belt** (la primera vez), **belt** después | line, conveyor line | "Line" queda solo para *línea*. |
| la línea | **line** ("Line 1: Canned mackerel") | — | Ya está bien. |
| el surtidor (con su montacargas) | **forklift driver** | supplier, stocker | Ya está bien y es igual en todo el juego y en las notas de versión. No cambiarlo. |
| la planta | **the plant** | — | La operación de procesamiento ("The plant runs itself"). |
| la planta con muelle | **the dockside plant** | the plant with a dock | |
| la nave · el galpón | **processing hall** · **shed** | — | Ya está bien. |
| la flota y la acuicultura | **the fleet and fish farm** | — | Único lugar donde va "farm". |
| las jaulas | **(salmon) pens** | cages | También en la tienda y las notas. |
| el operario · el jefe de planta | **worker** · **plant manager** | — | Ya está bien. |
| el local | **shop** ("abandoned shop") | premises, places | |
| la pescadería | **fish shop** | — | Ya está bien. |
| la carretilla | **cart** (en marketing, **street cart**) | — | "Hand cart" en la ferretería está bien. |
| la tabla (de cortar) | **cutting board** | board (solo) | |
| la pizarra de precios | **price board** | board (solo) | |
| el tablero de tareas / de la pescadería | **task board** | your fish shop's board | En pantalla dice "TASK LIST". |
| el tablero de la línea | **line board** | — | Ya está bien. |
| la ñapa | **ñapa** (la primera vez: "a ñapa, a little something extra") | extra, little extra | Regla del proyecto. |
| los limones | **limes** | lemons | La tienda dice "free lemons". |
| el resumen del día | **end-of-day summary** | day summary, night summary | |
| la partida (guardada) | **save** / **save slot** | game, saved game, real game | |
| partida dañada | **corrupted** | damaged | Falso amigo. |
| el ayudante (de mostrador) | **assistant** (**counter assistant**) | helper | "Helper" queda solo para el ayudante del mayorista. |
| la orden del ayudante | **job** | orders | "Order" es el pedido del cliente. |
| el mando | **controller** | gamepad | |
| el libro de cuentas | **ledger** | account book | |
| la plaza de mercado | **market hall** (dentro de frases: "the market hall") | Market hall sin "the" en una frase | |
| el cliente habitual | **regular** ("Neighborhood regular") | regular neighbor | |
| la meta de arriba a la derecha | **goal** / **step** | hints | |
| el estado (en el mapa) | **status** | state | Falso amigo. |
| Día 3 · reputación 3,5 de 5 | **Day 3** · **3.5 out of 5** | day 3 · of 5 | |

## 4. La página de Steam en inglés: ¿vende bien el juego?

**Veredicto: vende a medias.** El inglés es claro, honesto y casi siempre natural, y el título del "Acerca de"
("From a fish cart to a seafood empire.") es bueno. Pero se lee más como una lista de funciones que como una
invitación: lo que hace único al juego (la vida de calle colombiana, hecha con cariño, y el giro inesperado de un
segundo acto entero en Noruega) queda enterrado al final, y justo ese párrafo del segundo acto es el inglés más débil
de la página ("buy a farm", "processing lines with their belt, stations and machine", "the plant with a dock", y una
frase sin verbo: "With the polar night and its aurora, the midnight sun and skrei season.").

Cambios concretos (de más a menos importante):

1. **"farm" (Acerca de, Características y notas de versión)**: "buy a farm on the shore of a fjord" → "buy an old fish
   plant on a fjord"; "A second tycoon act at a farm in Norway" → "A second tycoon act in Norway". Mismo problema que
   en el juego (fila 1).
2. **Formato**: el documento usa Markdown (`**negrita**`, `*cursiva*`, guiones). La página de Steam usa BBCode: si se
   pega tal cual, los asteriscos salen a la vista. Pasen a `[b]…[/b]`, `[i]…[/i]` y `[list][*]…[/list]`.
3. **"free lemons"** → "free limes": el juego dice "limes" en todas partes.
4. **Gancho en la descripción corta** (menos de 300 caracteres). Propuesta:
   > Start with a humble fish cart on the streets of Bucaramanga, Colombia. Scale, gut and fillet every order, haggle
   > with your neighbors, fix up an abandoned shop and hire staff, then move to Norway and build the country's biggest
   > seafood company.
5. **Párrafo del segundo acto**, reescrito:
   > **Then, a whole new act in Norway.** Once your fish shop runs itself, buy an old fish plant on a fjord and start
   > over as an industrialist: work the conveyor belt by hand, hire workers, and grow from one canning line to eight
   > processing lines, from canned mackerel to king crab. Expand into a dockside plant, your own fishing fleet and salmon
   > pens, and ship exports to Japan, Spain and the United States, under the midnight sun and the northern lights.
   > When you reach the top, sell to your partners and start over with a permanent bonus.
6. **Frases que suenan traducidas**: "Haggle like at the market." → "Haggle like a local."; "Live your life." → "Make
   yourself at home."; "Hire a helper to serve the line" → "Hire a counter assistant to work the line" (en el juego es
   "assistant"); "the ladies who come for their *sancocho* fish" → "neighbors who need fish for their sancocho,
   Colombia's beloved stew"; "Staff with orders, home deliveries…" → "Staff you can direct, home deliveries…";
   "First and third person" → "First- and third-person"; "salmon cages" → "salmon pens".
7. **Coherencia con el juego**: el subtítulo del menú dice "From the street cart to an empire" y la tienda "From a fish
   cart to a seafood empire": usen una sola frase ("From Street Cart to Seafood Empire").
8. **Requisitos**: la fila "Expected" no existe en el formulario de Steam; ese texto va en "Additional Notes".
9. **Texto de la demo**: "everything the full game has" → "everything the full game has to offer". Y la pantalla final
   de la demo dice "16 achievements" mientras la tienda dice 26 (fila 13).
10. **Notas de versión**: mismos cambios ("farm", "salmon cages", "the plant with a dock") y "the night summary offers you
    the farm" → "the end-of-day summary will offer you the property". "Your saves from before still work: they load as
    always, with everything you had." → "Existing saves still work and keep everything you had."

Las etiquetas, los géneros y la sección de Acceso anticipado están bien escritas.
