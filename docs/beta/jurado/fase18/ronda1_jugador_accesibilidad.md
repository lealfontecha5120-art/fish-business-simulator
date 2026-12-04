# Jurado (simulado) · Fase 18: jugador nuevo y experto en accesibilidad

> **Simulado.** Lo escribió una IA (Claude) en dos papeles: un jugador nuevo de 30 años que juega algo de simuladores
> (no experto) y un experto en accesibilidad (lectura lenta, daltonismo, mando, Steam Deck a 1280×800). No es una
> persona, no jugó en vivo y no ejecutó Godot. Miré las capturas de `cap18/` (español al 120 %, inglés al 100 % y la
> página de Accesibilidad), los registros de los seis robots en su primera hora (después: `jurado18/<perfil>.md` y
> `<perfil>_robot.md`; antes: `jurado18/antes/<perfil>_acto1.md` hasta la hora 1:00 y, para comparar día por día,
> `perfiles_largo/<perfil>_acto1_robot.md`, que es la misma corrida), el diff `jurado18/cambios_fase18.diff` y el
> código de `jurado18_wt/`. Los robots tampoco son personas.
>
> Las rutas son relativas a la carpeta `scratchpad/`. Las capturas 4 y 5 son estados armados para la foto ("Dinero
> total: $63.20" al lado de "tiene $4.00", reputación 1,0): de ellas juzgo los textos y cómo caben, no los números.
> Mis recortes y simulaciones de daltonismo están en `tmp_acc18/` (no toqué los originales).

## 1. Notas

| Pregunta | Nota | Por qué |
|---|---|---|
| ¿Entiendo qué hacer en la primera hora? | **4 / 5** | Mejor que antes: el pescado que pide el cliente brilla, el mayorista me dice qué comprar, la guía dice "siga vendiendo hasta las 14:00" y el resumen me dice por qué bajó la reputación; pero hay consejos que suenan contrarios (más variedad / menos pescado) y, si soy lento, entiendo por qué me hundo sin tener cómo salir. |
| Accesibilidad de lo nuevo | **4 / 5** | Todo lo nuevo cabe a 1280×800 con el texto al 120 %, se usa con el mando, no depende solo del color, no se mueve y los avisos por fin se alcanzan a leer (y se pueden alargar al doble); falta poder releer los avisos, que el riel del deslizador nuevo se vea y que la marca dorada no señale pescado que el cliente exigente va a rechazar. |

### Respuestas cortas a lo que me preguntaron

- **¿Se ve el borde dorado y se entiende sin explicación?** Sí. Desde detrás de la carretilla, la mojarra marcada se
  vuelve dorada-naranja con un filo claro (unos 75×12 px a 1280×800) y se distingue del pargo rojo de al lado, que se
  le parece. Con "Tome ese pescado de la carretilla" en la tarjeta del objetivo, se entiende solo. Más que un borde es
  un brillo, y contra el hielo tiene poco contraste de luz (≈ 1,3 a 1): se nota por el color, no por la luz. Solo hay
  capturas de la mojarra roja; falta ver marcado un pescado gris (bocachico, bagre).
- **¿Molesta?** No: no parpadea, se apaga cuando ya tengo el pescado bueno en la mano o en la tabla, y no marca el
  dañado. Lo que sí estorba es que marca pescado que el exigente no acepta (problema 2).
- **¿Los textos nuevos se entienden y caben?** Caben en todas las capturas (español 120 %, inglés 100 %). Se entienden,
  salvo "compre menos pescado" sin decir por qué, "los 1 clientes" y un "(−0.60)" que no cuadra con "2.0 → 1.0". No hay
  capturas a 140 % ni del inglés al 120 %.
- **¿El aviso de poca plata y la explicación de la reputación ayudan o asustan?** Ayudan y no asustan: dicen la causa,
  el número y qué hacer, con un "Ojo:" tranquilo. Pero van en el mismo blanco que los otros 25 renglones del resumen,
  el "cómo subirla" no sale con la misión que justo pide reputación ("Buena fama en el barrio") y explicar no saca del
  pozo a quien es lento (problemas 1 y 3).
- **¿La opción de tiempo de lectura está bien puesta?** Sí: en Accesibilidad, debajo de los subtítulos, de 100 a 200 %
  de a 25 % con la cruceta, y las respuestas a teclas no se alargan. Pero el riel casi no se ve (empieza en el mínimo),
  "100 %" a la izquierda puede parecer "el máximo", la nota no la explica y los avisos siguen sin poder releerse.
- **¿Choca con el mando, la Deck o el daltonismo?** Nada grave. Con el mando ya no hay que barrer pescado por pescado
  con el stick. En la simulación de protanopia, deuteranopia y tritanopia el pescado marcado sigue siendo el más claro
  (el modo para daltonismo no lo cambia, y no hace falta). En la Deck, a 120 %, el resumen queda apretado (la lista de
  zonas puede quedar en una sola a la vista) y los avisos, que ahora duran más, tapan un rato los globos de la fila
  (problemas 6 y 12).

## 2. Problemas

| # | Gravedad | Frecuencia | Problema | Dónde | Qué lo arreglaría |
|---|---|---|---|---|---|
| 1 | **Alta** | siempre si atiendo lento (10–12 s por pescado) | **Si soy lento, la reputación sigue cayendo; ahora solo me explican por qué.** Después de la Fase 18, la novata (robot, 12 s por pescado) pierde 9 de 16 clientes el día 1, baja de 2,5 a 0,69 en 7 días, no llega a la primera mejora y pasa 49 minutos sin nada nuevo (0:31–1:20); la impaciente baja a 0,97. Los clientes perdidos en 6 días casi no cambian (novata: 28; antes, 29). Cada noche el resumen le dirá "atienda en orden; si no da abasto, compre menos pescado o un mejor cuchillo", pero no hay cómo bajar la presión del tiempo. A quien es lento por motricidad o por cómo procesa, esto lo saca del juego. | `jurado18/novata.md`, `novata_robot.md`, `impaciente_robot.md` (antes: `perfiles_largo/*_acto1_robot.md`); resumen (captura 4) | Opción "Ritmo tranquilo" en Accesibilidad (paciencia ×1,5 a ×2, fila más corta) sin castigo en logros; más paciencia los primeros 3 días; que un cliente perdido reste menos (−0,05) o que una reputación baja se recupere un poco cada noche; repetir el consejo de día (una vez por día) cuando se van 3 seguidos. |
| 2 | Media | a veces (hasta 1 de cada 7 clientes del barrio; más desde el día 2, con pescado de ayer) | **La marca dorada señala pescado que el cliente no va a aceptar.** Marca todo pescado de la especie y el corte pedidos (menos el dañado), pero no mira la frescura que pide quien está primero: el exigente solo acepta fresco y el restaurantero, bueno o mejor. Tomo el marcado, lo preparo y recién al entregarlo me dice "Lo quiere más fresco". Pierdo tiempo (más clientes cansados) y dejo de confiar en la marca. Y si pongo en la tabla uno de esa especie que no es fresco, la marca se apaga y tampoco me muestra el bueno. | `world/work_site.gd` (`_mark_wanted_fish`) contra `npc/customer.gd` (`_quality_ok`, `get_receive_text`); `data/customers/exigente.tres` (`min_quality = 0`), `restaurantero.tres` (1) | Marcar solo los que pasan la calidad del cliente de adelante, y dar por "ocupado" solo un pescado que sí le sirve; poner "fresco" en el pedido del exigente ("Mojarra roja · entero · fresco"). |
| 3 | Media | siempre en la primera hora para quien va lento (3 de 6 robots) | **"Para subir la reputación…" no sale con la misión que pide reputación.** La misión 2 es "Buena fama en el barrio: llegue a 3 estrellas". Como es de tipo reputación, `mission_reputation_needed` da 0 y el resumen no dice cómo subirla: solo sale con la plaza (pide 3,5) o el local (3,0). La novata y la impaciente (desde el día 3) y la Deck (días 2 a 7) pasan la primera hora en esa misión; las noches en que la reputación sube un poco sin llegar, no reciben ningún consejo. La captura 4 muestra el caso del local, que el novato no ve en la primera hora. | `ui/day_summary.gd` (`mission_reputation_needed`, `_refresh_plan`); `data/missions/02_reputation_3.tres` | Contar también las misiones de tipo reputación (su `target`); repetir la captura del resumen con "Buena fama en el barrio" activa. |
| 4 | Media | siempre en los primeros minutos | **Consejos sobre cuánto comprar que suenan contrarios.** El mayorista dice "unas 5 mojarras rojas y unos 5 bocachicos"; entre el minuto 1 y el 8 sale "Ese cliente buscaba un pescado que no tiene. Con más variedad en la carretilla, compran más clientes" (en los 6 robots); y en la noche, "si no da abasto, compre menos pescado". ¿Más variedad o menos pescado? Nadie dice por qué comprar menos ayuda (se juntan menos clientes a la vez). Siento que seguí al mayorista y el juego me regañó. | Mayorista (captura 3), `HINT_NOTHING`, `SUMMARY_REP_WHY_LOST` (captura 4); "Avisos importantes" de los 6 registros | El primer día, que "no tiene" diga "mañana pruebe con una especie más"; en la noche, el porqué ("compre menos pescado: así se le juntan menos clientes") o mejor "compre el cuchillo: corta más rápido"; o sugerir tres especies baratas (mojarra, bocachico y cachama). |
| 5 | Media | siempre | **Los avisos ya se alcanzan a leer, pero no se pueden releer.** Cada explicación sale una sola vez por partida, no hay "Últimos avisos" en la pausa y qué baja la reputación no está en "Cómo jugar". En los primeros 2 a 4 minutos salen 3 o 4 explicaciones seguidas (unos 36 s de lectura; 73 s al 200 %), justo mientras atiendo la primera fila: si estoy mirando la tabla, las pierdo. | `ui/hud.gd`, `GameState.hint_once`; "Avisos importantes" de los 6 registros (0:00–0:04) | "Últimos avisos" en la pausa (los 10 últimos); copiar las explicaciones a "Cómo jugar"; sacar las explicaciones cuando la fila esté vacía, o una por minuto. |
| 6 | Baja | a veces | **Los avisos, ahora más largos, tapan los globos de la fila.** El aviso de arriba sale donde flotan los pedidos: en la captura 1 (español, 120 %), "Día 1 · Lunes · Soleado · Barrio La Esperanza" tapa "Mojarra roja · entero". La explicación del día 2 ocupa 3 renglones 15 s (30 s al 200 %). El pedido del primero sigue en la tarjeta del objetivo y la marca lo señala, pero el del segundo y el tercero solo está en el globo, que además sigue midiendo 7 a 9 px. Y una explicación no se acorta: un aviso común como "¡Un ladrón…!" espera detrás (el objetivo sí cambia enseguida). | `cap18/es_120/1_pescado_marcado.png` (recorte `tmp_acc18/es1_toast_bubble_x2.png`); `ui/hud.gd` (`_place_cards`, `show_toast`) | Bajar los avisos largos o ponerlos junto a la tarjeta del objetivo, lejos de la calle; poder cerrar un aviso con un botón; que los avisos de eventos pasen adelante de las explicaciones. |
| 7 | Baja | siempre | **La marca dorada se ve por el color, no por la luz, y solo en la calle.** Contra el hielo, el filo dorado tiene ≈ 1,3 a 1 de contraste de luz (para algo que hay que ver se pide 3 a 1); se nota porque es dorado sobre gris. Desde detrás de la carretilla, el pescado marcado mide unos 75×12 px. Solo se capturó la mojarra (rojo más dorado da naranja: el caso fácil); no hay captura de un pescado gris marcado, de noche ni en tercera persona. Ninguna ayuda dice qué significa. Y en la pescadería no hay marca: quien se acostumbró la va a buscar. | Capturas 1 y 2 (simulación en `tmp_acc18/cvd_es2.png`); `art/materials/pez_caricatura.gdshader`; `world/work_site.gd` | Sumarle forma: una flechita o un ✓ dibujado que flote sobre el pescado (quieto con "Menos movimiento"), o un borde oscuro por fuera del dorado; "Tome el pescado que brilla" en la tarjeta del primer día; capturar un bocachico marcado, de noche y en tercera persona; marcar también en vitrinas y neveras. |
| 8 | Baja | siempre (primer día) | **La sugerencia del mayorista se borra al primer clic.** Al comprar, el mensaje pasa a "Compró…" y desaparece "y unos 5 bocachicos y una bolsa de hielo": hay que recordarlo. Le cuesta a quien lee lento o tiene poca memoria de trabajo. | `ui/wholesale_menu.gd` (`_message`); captura 3 | Dejarla en su propio renglón todo el día 1 (con ✓ dibujado al cumplir cada parte) o marcar con borde "Comprar 5" de la mojarra y del bocachico y "Comprar hielo". |
| 9 | Baja | a veces | **El porqué del resumen tiene números y palabras que confunden.** "(−0.60)" es lo que restaron esos clientes, no lo que bajó en total ("2.0 → 1.0"): parece un error, y lleva dos decimales donde el resto lleva uno. Con uno solo sale "por los 1 clientes" o "a 1 clientes les pareció caro" (en inglés, "1 customers"). Solo mira 4 causas: si bajó por el inspector (−0,25), la influenciadora (−0,3) o el matrimonio (−0,15), culpa a otra cosa o no dice nada; y un regateo rechazado cuenta como "caro" aunque no resta. Va en blanco, como los conteos: se pierde. | `ui/day_summary.gd` (`reputation_reason`); textos `SUMMARY_REP_WHY_*`; captura 4 | Decir cuánto cuesta cada uno ("cada cliente que se cansa le quita 0,1 estrella; cada venta le da de 0,01 a 0,025"), con un decimal; singular y plural; sumar inspector, influenciadora y matrimonio; ponerlo en color y con un ícono. |
| 10 | Baja | siempre (en Accesibilidad) | **El deslizador nuevo casi no se ve.** Empieza en el mínimo (100 %) y la parte vacía del riel tiene contraste 1,03 a 1 con el panel: se ve solo un punto blanco. "100 %" a la izquierda puede leerse como "el máximo". La nota de abajo no lo explica y no se puede probar ahí mismo. | `cap18/menus_es_120/accesibilidad.png`; `ui/options_menu.gd` | Riel visible (3 a 1 o más, en todos los deslizadores); "Normal / ×1,5 / ×2" en vez de %; una frase en la nota ("súbalo si los avisos se van antes de leerlos"); ofrecerlo junto al tamaño del texto al empezar la primera partida. |
| 11 | Baja | a veces | **El comprador de los 60 s puede irse sin comprar.** Es un comprador normal: pide cualquier especie (si no la tengo, la mitad de las veces se va) y mira el precio (si le parece caro, se va y resta 0,02). Con la carretilla casi vacía o precios altos, la fila sigue vacía más de 2 minutos: simuladores, día 6 (11:57), e impaciente, día 3 (13:29); antes de la Fase 18 no había ninguno así en la primera hora. | `world/customer_spawner.gd` (`_avoid_dead_air` → `spawn_passerby(true)`); `jurado18/simuladores.md`, `impaciente.md` | Que pida algo que haya (como el primer comprador del día 1, `_easy_order`) y acepte el precio de referencia. |
| 12 | Baja | rara en la primera hora (pescadería con empleados) | **El aviso de poca plata se pierde y aprieta el resumen.** Va en blanco en medio de "Planear mañana", igual que el clima, sin ícono ni color. Con él y con "Para subir la reputación…", a 120 % la lista "¿Dónde trabajar mañana?" deja ver una sola zona (antes, dos). La captura lo muestra en un resumen de la calle armado a mano; falta verlo en la pescadería. | Captura 4 (antes: `revision_visual/1280x800_es_120/capture_screenshots/barrio_resumen.png`); `ui/day_summary.gd` (`_refresh_plan`) | Ponerlo arriba de "Planear mañana", en naranja y con un ícono de alerta dibujado; más alto para la lista de zonas; capturarlo en la pescadería con empleados. |
| 13 | Baja | siempre (día 2) | **La explicación del día 2 habla de una casa que no tengo.** "El ánimo (sube con una casa cómoda…)": el día 2 no hay casa ni nada que hacer con "Ánimo 40 %", y no dice qué pasa si baja la energía. "Arriba a la derecha" no señala nada en pantalla: quien lee lento tiene que buscar. | `HINT_STATS`; captura 5 | "…y el ánimo (cuando tenga casa propia y la arregle, sube y le dan más propinas)"; hacer brillar un momento la tarjeta de arriba a la derecha mientras sale el aviso. |
| 14 | Baja | siempre (con daltonismo) | **La pizarra sigue diciendo "caro" solo con el color**, y ahora el resumen manda ahí ("Baje un poco los precios en la pizarra"). Con daltonismo rojo-verde, el verde y el amarillo se confunden; el "Precio del barrio" ayuda, pero no se dice dónde empieza "algo caro" (+15 %). | `ui/price_menu.gd` (`_update_row`); `SUMMARY_REP_WHY_EXPENSIVE` | Una palabra o un ícono en cada fila ("justo", "algo caro", "muy caro"). |
| 15 | Baja | rara | **La multa perdonada no se cuenta.** Si durante el día no alcanza para una multa, se cobra lo que hay, pero el aviso dice la multa completa y nadie dice que se perdonó el resto: el aviso de la mañana solo mira el permiso y los sueldos, y las cuentas del día se borran a la mañana siguiente. | `autoload/game_state.gd` (`charge_fine`, `start_day`); `npc/inspector.gd` | Decir lo cobrado y lo perdonado en el aviso del inspector y en el resumen de esa noche. |

## 3. Lo que quedó bien

- **El primer día está tranquilo.** Antes, los 6 robots tenían un inspector el día 1 (a los 10 minutos, en plena guía);
  ahora ninguno: el primer evento llega el día 2 o después. Ya no se mezcla "paso 2 de 5" con un ladrón.
- **El pescado marcado resuelve la duda de la primera hora.** Se ve desde detrás de la carretilla, separa dos pescados
  rojos parecidos (mojarra y pargo), no parpadea ni se mueve (va bien con "Menos movimiento"), brilla igual de noche y
  en la sombra, se apaga cuando ya tengo el pescado correcto y no marca el dañado. En la simulación de daltonismo sigue
  siendo el pescado más claro, y con el mando ahorra barrer pescado por pescado con el stick. También ayuda a quien no
  alcanza a leer los globos chiquitos.
- **Los avisos se alcanzan a leer.** 1,5 s más 14 letras por segundo es razonable: el del vendedor rival (132 letras)
  pasa de 2,5 s a 10,9 s; "se cansó de esperar" (128), de 6 s a 10,6 s. Las respuestas a teclas no se alargan, pausar
  los congela, y la opción "Tiempo de lectura de los avisos" está donde uno la busca, cabe a 120 % y se mueve con la
  cruceta.
- **"Primer día · paso 5 de 5: siga vendiendo hasta las 14:00"** ya no parece que la guía terminó con la primera venta,
  y cabe en la tarjeta (español 120 %, inglés 100 %).
- **La explicación del día 2** es corta, sale en un momento tranquilo (camino al mayorista) y cabe en 3 renglones a
  120 % (2 en inglés al 100 %).
- **La sugerencia del mayorista** es concreta ("unas 5 mojarras rojas y unos 5 bocachicos… y una bolsa de hielo"),
  sale en dorado, cabe, y el foco del mando ya empieza en "Comprar 1" de la mojarra.
- **El resumen explica la reputación** justo debajo de "Reputación: 2.0 → 1.0", con la causa, cuántos y qué hacer, y
  solo sugiere el barrio cuando uno trabaja en otra zona. El tono es de ayuda, no de regaño.
- **La plata ya no queda negativa sin salida**: los gastos fijos y las multas cobran lo que hay, el préstamo del vecino
  cuenta solo el pescado que se puede vender, lo perdonado se avisa en la mañana y el aviso de poca plata en la
  pescadería dice qué hacer ("venda lo que tenga o despida a alguien") sin asustar.
- **La idea del comprador de los 60 s es buena** y no agrega presión: solo actúa con la fila vacía.
- **En inglés no queda ningún "board" suelto**: price board, cutting board, task board y line board.
- **Sin errores del motor** en las 6 corridas.

## Anexo: lo que medí y lo que no pude ver

- **Cuánto duran ahora** (100 % / 200 %): explicación del día 2, 188 letras, 14,9 s / 29,9 s; "se cansó de esperar",
  10,6 s / 21,3 s; primera venta, 7,3 s / 14,6 s; "¡Un ladrón…!" (41 letras), 4,4 s / 8,9 s (si no hay otro esperando).
- **Contraste** (cuánto se diferencian en luz; para algo que hay que ver se pide 3 a 1): filo dorado contra el hielo
  ≈ 1,3 a 1; pescado marcado contra el pargo sin marcar ≈ 2,7 a 1; riel vacío del deslizador contra el panel 1,03 a 1;
  perilla 9,5 a 1.
- **Daltonismo**: simulé protanopia, deuteranopia y tritanopia (matrices de Machado 2009) sobre la captura 2: el
  pescado marcado queda amarillo claro (protan y deutan) o rosado claro (tritan), siempre el más claro de la carretilla;
  con deuteranopia se parece más al pargo de al lado (los dos tiran a amarillo) y lo separa el filo claro.
- **Robots, antes y después (primeros 6 días)**: clientes perdidos, novata 29 → 28, impaciente 23 → 28, mando 17 → 15,
  Deck 17 → 18; reputación el día 7, novata 0,30 → 0,69, impaciente 2,22 → 0,97, Deck 2,66 → 3,05. Hay mucho azar
  entre corridas: no veo que la Fase 18 cambie cuántos clientes se pierden (tampoco era su meta).
- **No pude ver**: el texto al 140 % ni el inglés al 120 %; un pescado gris marcado, de noche o en tercera persona; el
  resumen con "Buena fama en el barrio" activa; el aviso de poca plata en una pescadería de verdad; el aviso de plata
  perdonada en la mañana; nada en una Steam Deck real ni con Proton.
