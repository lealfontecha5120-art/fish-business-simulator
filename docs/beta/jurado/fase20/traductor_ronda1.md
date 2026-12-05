> Revisión de jurado SIMULADA (la hizo un agente de IA en el papel de traductor nativo de inglés de EE. UU.; no es una persona).

# Jurado 20, ronda 1: inglés de la tienda (traductor)

Archivos revisados: `docs/TIENDA_STEAM.md`, `marketing/paquete_steam/borradores/anuncio_steam.md`, `redes.md`,
`correo_creadores_en.md`, `marketing/paquete_steam/next_fest/RESPUESTAS.md` y, en `translations/textos.csv`, la
columna EN de `DEMO_END_*`, `ACH_*` (los 26 logros) y `MISSION_*` (lectura rápida).

Resumen: el inglés de la tienda es bueno, claro y suena natural casi siempre. La descripción corta mide 238
caracteres (límite 300: bien). Hay dos problemas serios: el modismo "buy the farm" (en inglés significa "morirse")
en un logro y en el botón de compra de Noruega, y una línea de Características que no es gramatical. El resto es
coherencia de términos (ñapa, finca/planta, "premises" frente a "shop") y pulido.

Severidad: **alta** = error, engaño o mala gramática en un lugar visible de la tienda; **media** = poco natural o
términos que no coinciden; **baja** = pulido.

## Alta

**T1 (alta) — "Buy the farm": modismo de muerte + choque con la tienda.**
Claves: `ACH_FINCA_DESC`, `FINCA_BUY`, `MISSION_FINCA_DESC`, y la familia `PLANT_NAME`, `FINCA_*`, `SUMMARY_FINCA_*`,
`PLANT_WELCOME`.
- Actual: `ACH_FINCA_DESC` "Buy the farm in Norway." / `FINCA_BUY` "Buy the farm and move · %s" /
  `MISSION_FINCA_DESC` "Buy the farm in Norway: it's offered in the end-of-day summary".
- Problema: en inglés de EE. UU. "to buy the farm" quiere decir "morir". Un logro visible en la página de logros de
  Steam que dice "Buy the farm in Norway." se lee como chiste negro. Además, la tienda llama a este lugar "an old
  fish plant on a fjord", y en el mismo juego existe "fish farm" (`MISSION_PLANT_FLEET_DESC` "Buy the fleet and fish
  farm"): "the farm" confunde con la acuicultura. Y lo que se compra es un galpón con una banda, no una granja.
- Propuesta: usar "the old plant" (o "the waterfront plant") en toda la familia:
  - `ACH_FINCA_DESC`: "Buy the old fish plant in Norway."
  - `FINCA_BUY`: "Buy the plant and move · %s"
  - `MISSION_FINCA_DESC`: "Buy the old plant in Norway: it's offered in the end-of-day summary."
  - `PLANT_NAME`: "The old plant"; `FINCA_TITLE`: "An old plant in Norway"; `PLANT_WELCOME`: "Welcome to your plant
    in Norway. …"; `SUMMARY_PLANT_TOMORROW`: "Tomorrow: the plant, as usual."; etc.

**T2 (alta) — Línea de Características sin gramática.**
`docs/TIENDA_STEAM.md` línea 110.
- Actual: "Ten kinds of customers who each shop their own way, haggling and the Colombian ñapa."
- Problema: la lista mezcla una oración de relativo ("who each shop…") con dos sustantivos sueltos; se lee como si
  los clientes "shop … haggling and the ñapa".
- Propuesta: "Ten kinds of customers, each with their own way of shopping, plus haggling and the Colombian ñapa."

## Media

**T3 (media) — Título del anuncio puede leerse como "ya salió".**
`anuncio_steam.md` línea 40. Actual: "Fish Business Simulator is now on Steam!" El español dice "ya tiene página";
"is now on Steam" suele entenderse como "ya se puede comprar".
Propuesta: "Fish Business Simulator now has a Steam page: wishlist it today!" (o "The Steam page for Fish Business
Simulator is live!").

**T4 (media) — Tiempo verbal del Next Fest.**
`anuncio_steam.md` línea 56. Actual: "Before that, at Steam Next Fest in June 2027, you can play a free demo with the
first 7 days." El evento es futuro.
Propuesta: "Before that, during Steam Next Fest in June 2027, you'll be able to play a free demo covering the first 7
days."

**T5 (media) — "Su partida de la demo sigue en el juego completo": la tienda no dice "en esta computadora".**
`TIENDA_STEAM.md` línea 165 y `RESPUESTAS.md` línea 38: "your demo save carries over to the full game." Pero
`DEMO_END_WISHLIST` dice "…in the full game on this computer." La promesa de la tienda es más amplia que la del
juego (pasa igual en el español). Si no hay Steam Cloud para la demo, conviene decirlo.
Propuesta: "…and your demo progress carries over to the full game on the same PC."

**T6 (media) — "Ñapa": la tienda la usa, los logros y misiones la cambian por "extra".**
- `ACH_NAPA` "The little extra" / `ACH_NAPA_DESC` "Give your first extra."
- `MISSION_NAPAS` "With a little extra" / `MISSION_NAPAS_DESC` "Use {offer_extra} to give 10 extras when haggling."
- Problema: la tienda vende la "ñapa" como palabra colombiana (y el encargo pide conservarla); "give your first
  extra" y "10 extras" suenan raro en inglés ("an extra" es un actor de fondo).
- Propuesta: `ACH_NAPA` "La Ñapa" (o "A Little Extra"); `ACH_NAPA_DESC` "Throw in your first ñapa.";
  `MISSION_NAPAS` "A Little Extra"; `MISSION_NAPAS_DESC` "Use {offer_extra} to throw in a ñapa 10 times when
  haggling."

**T7 (media) — Descripción corta: "ñapa" sin explicar.**
`TIENDA_STEAM.md` línea 45. Es el primer texto que lee un comprador de EE. UU. y no sabe qué es una ñapa.
Propuesta (257 caracteres): "Sell fish from a street cart in Bucaramanga, Colombia: scale and cut every order,
haggle, throw in a ñapa (a little extra), and fix up your own fish shop. Then cross the ocean and turn an old fish
plant in Norway into the country's biggest seafood company."

**T8 (media) — Logro y misión final: "the biggest company in Norway".**
`ACH_FINAL` y `MISSION_PLANT_FINAL`: "The biggest company in Norway". En inglés dice "la empresa más grande de
Noruega" (de todas, más que Equinor). La tienda, el anuncio y `DEMO_END_FULL` dicen "seafood/fish company".
Propuesta: "Norway's Biggest Seafood Company".

**T9 (media) — Dos `h2` con mayúsculas distintas.**
`TIENDA_STEAM.md` líneas 90 y 103: "From Street Cart to Seafood Empire" (Title Case) frente a "Then, a whole new act in
Norway" (sentence case).
Propuesta: "Then, a Whole New Act in Norway".

**T10 (media) — "Staff you can direct": promesa que no está en el español.**
`TIENDA_STEAM.md` línea 115. El español dice solo "Empleados". Si no se les dan órdenes directas, sobra.
Propuesta: "Staff, home deliveries, restaurant orders, weddings and health inspections."

**T11 (media) — "one-click work" no se entiende.**
`TIENDA_STEAM.md` línea 120 (español: "trabajar con un clic").
Propuesta: "…camera sensitivity and a one-click option for prep tasks." (o "one-click actions instead of
hold-and-drag", según lo que haga la opción).

**T12 (media) — "Premises" frente a "shop".**
`MISSION_FIRST_LOCAL` "Your own premises", `MISSION_FIRST_LOCAL_DESC` "…and buy premises.",
`MISSION_RENOVATED_DESC` "Finish renovating your premises.", `MISSION_SECOND_SHOP_DESC` "Buy the premises at the
market hall…", `ACH_RENOVATED_DESC` "Fully renovate the abandoned premises in La Esperanza."
"Premises" es formal/legal y británico; la tienda dice "abandoned shop". "buy premises" sin artículo suena raro.
Propuesta: "Your own shop" / "Open the map with {tablet} and buy a shop space." / "Finish renovating your shop." /
"Buy the space at the market hall to open a second fish shop." / "Fully renovate the abandoned shop in La
Esperanza."

**T13 (media) — Logro "Owner of the line".**
`ACH_PLANT_CREW` "Owner of the line". El juego de palabras del español ("Dueño de la banda") no pasa al inglés y suena
torpe; la misión con la misma condición se llama "Full crew".
Propuesta: "Fully Staffed" (y la descripción "Have a worker at every station on a line.").

**T14 (media) — Descripción de la meta final, confusa.**
`MISSION_PLANT_FINAL_DESC`: "With the export house, reach the final goal: a day with the profit shown at the office".
Propuesta: "Once you own the export company, reach the final goal: earn the daily profit shown at the office in a
single day."

## Baja

**T15** — `TIENDA_STEAM.md` l. 93: "a little extra like a few free limes" → "a little extra, like a few free limes."

**T16** — l. 104: "start over" dos veces en el mismo párrafo. → "…buy an old fish plant on a fjord and start fresh as
an industrialist…" (dejar "start over" para el final).

**T17** — l. 104: "sell to your partners" → "sell the company to your partners" (como el español).

**T18** — l. 108: "from street cart to business owner" (no es paralelo) → "from a street cart to your own business."

**T19** — l. 116: "Weather, weekdays, payday, market news and festivals that change the game." → "Weather, days of
the week, payday, market news and festivals that change how each day plays."

**T20** — l. 118: "three save slots and autosave every night" → "three save slots and nightly autosave."

**T21** — l. 123: "including in Colombia" → "even in Colombia."

**T22** — l. 165 (y `RESPUESTAS.md` l. 38): "full game" dos veces. → "At the end, you'll get a look at everything in
the full game, and your progress carries over." ("see everything the full game has to offer" promete un poco de
más: es un adelanto.)

**T23** — Requisitos, fila "DirectX / API": en Steamworks el campo DirectX espera algo como "Version 12". Poner
"Version 12" en DirectX y "Vulkan / OpenGL 3.3 supported" en "Additional Notes", o dejarlo vacío.

**T24** — `anuncio_steam.md` l. 50: "Fish Business Simulator now has its Steam page." → "Fish Business Simulator
now has a Steam page!" / "Our Steam page is live!"

**T25** — "on your board" (`anuncio_steam.md` l. 52, `correo_creadores_en.md` l. 15) → "on your cutting board".

**T26** — `anuncio_steam.md` l. 52: aposición con comas dentro de una lista ("some expect a ñapa, a little something
extra, and some just…"). → "some expect a ñapa (a little something extra), and some just need fish for their
sancocho."

**T27** — `anuncio_steam.md` l. 54: "sell at the market hall, Girón and Floridablanca" → "sell at the market hall and
in Girón and Floridablanca."

**T28** — `redes.md` #3: "Can you do me a better price?" es más británico. → "Can you give me a better price?" (o
"Can you cut me a deal?").

**T29** — `redes.md` #7: "What if your fish shop runs itself? Cross the ocean." → "Fish shop running itself? Time to
cross the ocean."

**T30** — "market hall" (tienda, anuncio, redes, misiones): es correcto y coherente en todos los archivos, pero en EE.
UU. suena europeo. Si se cambia, que sea en todas partes a la vez ("public market" / "city market"). Si no, se puede
quedar.

**T31** — Nombres de logros en minúscula ("First sale!", "A hundred fish", "Sea tycoon"). En Steam lo normal es Title
Case ("First Sale!", "A Hundred Fish", "Sea Tycoon", "A Home of Your Own", "The Whole Metro Area"). Es coherente
entre ellos, así que es solo pulido.

**T32** — Puntos finales: `ACH_PROFIT_STREAK_DESC`, `ACH_RECORD_DAY_DESC`, `ACH_FERIA_DESC` y las misiones de la
planta (`MISSION_PLANT_*_DESC`, `MISSION_FINCA_DESC`) no terminan en punto; las demás sí. Unificar (con punto).

**T33** — `ACH_HUNDRED_FISH_DESC` "Sell 100 fish in one game." → "Sell 100 fish in a single save."

**T34** — `ACH_HOME_DESC` "Buy your house." → "Buy a house of your own."

**T35** — `ACH_RENOVATED` "Hands-on" (adjetivo suelto) → "Elbow Grease" o "Good as New" (aunque esta última ya es
una misión).

**T36** — `ACH_PLANT_CREW_DESC` / `MISSION_PLANT_CREW*_DESC` "at every station of a line" → "at every station on a
line"; `ACH_EIGHT_LINES_DESC` / `MISSION_PLANT_LINES8_DESC` "Open all eight lines of the plant." → "Open all eight
lines at the plant."

**T37** — `MISSION_KG_250` "A quarter of a tonne": para EE. UU. → "A Quarter Ton" (o "250 Kilos").

**T38** — `MISSION_PLANT_NOTEBOOK` "An almost full notebook" → "A Nearly Full Notebook".

**T39** — `MISSION_PLANT_EXPORT_DESC` / `MISSION_PLANT_FINAL_DESC` "export house" → "export company" (la tienda
habla de "exports"; "export house" suena antiguo).

**T40** — `MISSION_PLANT_PURCHASES_DESC` "workers, upgrades or doors": "doors" no se entiende sin contexto. Si son
ampliaciones/zonas, → "workers, upgrades or expansions".

**T41** — `DEMO_END_FULL`: "turn an old plant into the country's biggest fish company, with eight lines…" → "turn an
old fish plant into the country's biggest seafood company, with eight processing lines, boats and exports" (igual
que la tienda). También "live through Bucaramanga's seasons and festivals" → "experience Bucaramanga's busy seasons
and festivals".

**T42** — `DEMO_END_SAVE_FAILED`: "In the full game your save continues from the last time it was saved." → "In the
full game, your save will pick up from the last successful save."

## Coherencia de términos entre archivos

| Término | Estado |
|---|---|
| fish plant / old plant | Tienda, anuncio y correo dicen "old fish plant"; el juego dice "the farm" (T1). Unificar en "plant". |
| seafood company | Tienda, anuncio, correo: bien. `DEMO_END_FULL` "fish company" y `ACH_FINAL` "company" (T8, T41). |
| market hall | Coherente en todos los archivos (ver T30). |
| salmon pens | Coherente (tienda, redes, `MISSION_PLANT_CAGES_4`). Bien. |
| boxes | Coherente ("A thousand boxes", "Sell 1,000 boxes"). Bien. |
| ñapa | Tienda, anuncio, redes, correo: "ñapa"; logro y misión: "extra" (T6). |
| fish shop | Coherente. "premises" en misiones/logro (T12). |
| counter assistant / delivery rider / cleaner | Coherente entre tienda y `DEMO_END_FULL`. Bien. |
| 26 logros | La tienda dice 26 y hay 26 claves `ACH_*` con descripción. Bien. |
| Demo de 7 días | Coherente en tienda, anuncio, redes, correo y Next Fest. Bien. |

Diferencias de sentido entre inglés y español: T5 (en esta computadora), T8 (empresa "de pescado"), T10 ("you can
direct"), T17 ("venda la empresa"). En lo demás el inglés dice lo mismo que el español.

## Nota final

- Conteo: **2 alta, 12 media, 28 baja** (42 en total).
- Nota general del inglés de la tienda: **4 / 5**. Suena nativo casi siempre; con T1, T2 y los media de la página
  principal queda listo para publicar.
- **¿errores graves?: sí** (T1 "buy the farm" en un logro visible en Steam y T2 en Características; los dos se
  arreglan en minutos).
