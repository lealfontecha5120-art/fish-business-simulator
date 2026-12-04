# Jurado (simulado) · Fase 18, ronda 2: jugador nuevo y experto en accesibilidad

> **Revisión simulada, hecha por un agente.** La escribió una IA (Claude) en los mismos dos papeles de la ronda 1: un
> jugador nuevo de 30 años que juega algo de simuladores (no experto) y un experto en accesibilidad (lectura lenta,
> daltonismo, mando, motricidad, Steam Deck a 1280×800 con el texto al 120 %). No es una persona, no jugó en vivo y no
> ejecutó Godot. Tampoco hizo los arreglos que revisa.
>
> Miré: mi informe de la ronda 1 (`jurado18/jugador_accesibilidad.md`); el diff de esta ronda
> (`jurado18/cambios_ronda2.diff`); el código y los textos de `jurado18b_wt/` (las rutas de código de abajo son relativas
> a esa carpeta), con D-323 y `docs/fases/FASE_18.md`; las capturas nuevas de `cap18b/` comparadas con las de `cap18/`;
> y los registros de los seis robots después (`f18_ronda3b/`) y antes (`f18_ronda2/`) de esta ronda. Los robots tampoco
> son personas: los atascos "atendiendo" vienen de que el robot bota pescado para simular cortes mal hechos.
>
> La captura 4 está armada a propósito (la herramienta cambia la plata y los números del día): de ella juzgo los textos
> y el espacio, no las cuentas. **Ojo:** ningún robot pidió el préstamo del vecino ni trabajó en una pescadería en sus
> 7 días, y no hay capturas de esos avisos. Lo nuevo de la plata lo juzgo por el código, los textos y las pruebas, no
> porque lo haya visto en pantalla.

## 1. Notas

| Pregunta | Nota | Por qué |
|---|---|---|
| ¿Entiendo qué hacer en la primera hora? | **4,5 / 5** (ronda 1: 4) | Los consejos ya no se contradicen, la misión "Buena fama en el barrio" por fin dice cómo subir la reputación, la sugerencia del mayorista no se borra y la marca dorada ya no señala pescado que el cliente va a rechazar; le falta medio punto porque, si soy lento, me sigo hundiendo (eso es de la Fase 19) y, si un día necesito al vecino, la plata deja de cuadrar con las ventas sin que la pantalla diga por qué. |
| Accesibilidad de lo nuevo | **4 / 5** (ronda 1: 4) | Todo lo nuevo que pude ver cabe a 1280×800 con el texto al 120 %, no depende del color ni de la rapidez y no le pide nada nuevo al mando; pero las dos reglas nuevas de la plata (el vecino y el empleado que no viene) solo se explican en avisos que no se pueden releer (sobre todo el de la mañana, que además tapa los globos), y la deuda no se ve en ninguna parte durante el día. |

## 2. Mis 15 problemas de la ronda 1

**Resumen: 5 arreglados, 4 en parte, 6 siguen (los 6 ya tienen fase: 19, 21 o 22) y ninguno quedó peor.**

| # | Problema (ronda 1) | Estado | Evidencia |
|---|---|---|---|
| 1 | Si soy lento, la reputación sigue cayendo | **Sigue** (Fase 19, P-01) | `f18_ronda3b/novata.log`: de 2,44 a 0,71 en 7 días y 31 clientes perdidos (antes, también 31); `f18_ronda3b/novata.md`: 64 minutos sin nada nuevo (0:16 a 1:20; antes 49) y sin primera mejora. La impaciente baja hasta 1,11 (antes 0,97). Ahora, al menos, cada noche le dicen cómo subirla (ver el 3). |
| 2 | La marca dorada señala pescado que el cliente no acepta | **En parte** | `world/work_site.gd:331-337` ya mira la calidad que acepta el primero de la fila (prueba `_test_wanted_fish`). Queda: el pedido sigue sin decir "fresco" (`fish/fish_order.gd:41-44`), así que cuando no se marca ninguno nadie dice por qué; si pongo en la tabla uno de la especie pero de menos calidad, la marca se apaga (`busy`, línea 333) y solo al entregarlo me entero de que no sirve; y "Lo quiere más fresco (solo acepta pescado fresco)" (`translations/textos.csv:230`) también lo dice el restaurantero, que acepta "bueno". No hay captura de un cliente exigente. |
| 3 | "Para subir la reputación…" no sale con la misión de reputación | **Arreglado** | `ui/day_summary.gd:410-412` (la misión de reputación pide su meta) y `data/missions/02_reputation_3.tres` (meta 3,0); hay prueba. Los 6 robots tienen esa misión al menos una noche; la novata y la impaciente, desde la noche 2 hasta el final. No hay captura con esa misión: la 4 sigue mostrando la del local. |
| 4 | Consejos contrarios (más variedad / menos pescado) | **Arreglado** | `HINT_NOTHING` (`textos.csv:158`): "No es grave: cuando pueda, lleve una especie más…"; `SUMMARY_REP_WHY_LOST` (`textos.csv:1524`) ya no dice "compre menos pescado", sino "adelante trabajo limpiando pescado; un mejor cuchillo también ayuda" (y limpiar antes no daña un pedido "entero": `fish/fish_item.gd:268-284`). Los 6 robots siguen viendo "no tiene" entre los minutos 1 y 6, pero ya no suena a regaño. |
| 5 | Los avisos no se pueden releer | **En parte** (lo demás es de la Fase 21, P-73) | "Cómo jugar" ahora dice qué sube y qué baja la reputación (`HOWTO_GROWTH`, `textos.csv:596`). No hay "Últimos avisos", y en los 6 robots siguen saliendo dos explicaciones juntas a los 3 minutos (`f18_ronda3b/*.md`). Además, esta ronda sumó información que solo está en avisos (nuevos 1, 2 y 7). |
| 6 | Los avisos tapan los globos | **Sigue** (Fase 21, P-74) | `cap18b/es_120/1_pescado_marcado.png`, arriba a la izquierda: "Día 1 · Lunes · Soleado · Barrio La Esperanza" sigue tapando "Mojarra roja · entero". Las mañanas con préstamo o con un empleado que faltó, ese mismo aviso trae uno o dos renglones más (`world/day_site.gd:139-169`; con los dos, unos 18 s a 100 % y 36 s a 200 %). |
| 7 | La marca dorada se ve por el color, no por la luz | **Sigue** (Fase 22, P-75) | La marca es la misma en las capturas 1 y 2 de `cap18b/`. Ninguna ayuda dice todavía qué significa (nuevo 7). |
| 8 | La sugerencia del mayorista se borra al primer clic | **Arreglado** | Ahora tiene su propio renglón (`ui/wholesale_menu.gd:81-85, 300-305`) y la compra escribe en otro. Capturas 3 de `cap18b/`: dorada, cabe (2 renglones al 120 %, 1 en inglés). Detalle: si cierro y vuelvo a abrir con pescado en la carretilla, ya no sale. |
| 9 | El porqué del resumen confunde | **En parte** | Ya no sale "(−0.60)" ni "1 clientes": dice "(hoy, 6)" (`textos.csv:1524-1527`), y se calla si la causa no explica la mitad de lo que bajó (`ui/day_summary.gd:436-439`). Queda: sigue en blanco y sin ícono (captura 4); del inspector, la influenciadora o el matrimonio no dice nada (aunque "Cómo jugar" promete que "el resumen de la noche dice qué la bajó"); como compara con lo que bajó en total, todavía puede culpar a los clientes cansados un día en que pesó más la inspección (inspección −0,25, dos cansados −0,20, ocho ventas contentas +0,20: bajó 0,25 y culpa a los dos); y un regateo rechazado sigue contando como "caro" sin restar reputación (`world/customer_spawner.gd:500`). |
| 10 | El deslizador nuevo casi no se ve | **Sigue** (Fase 21, P-76) | Solo cambió el nombre a "Duración de los avisos" (`textos.csv:1529`); el riel y la nota de Accesibilidad (`OPT_ACCESS_NOTE`) son los mismos. No hay captura nueva de esa página. |
| 11 | El comprador del minuto sin nadie puede irse sin comprar | **En parte** | Ahora pide algo que hay, entero, acepta el precio aunque esté hasta un 15 % por encima del de referencia y no llega si solo hay pescado dañado (`world/customer_spawner.gd:50-61, 166-167`); los atascos del jugador de simuladores pasan de 1 a 0. Queda: el tipo de cliente sigue saliendo al azar, y en el barrio 1 de cada 6 es exigente, turista o restaurantero (`data/zones/barrio.tres`), que piden pescado fresco o bueno: con pescado regular se va diciendo "No hay lo que busco" (`_easy_order`, líneas 454-460). El primer comprador del día 1 sí es siempre la vecina habitual (línea 76). |
| 12 | El aviso de poca plata se pierde y aprieta el resumen | **Sigue** (Fase 21, P-77, según `FASE_18.md`) | Captura 4 en español al 120 %: el aviso ahora ocupa 4 renglones (antes 3), sigue en blanco y sin ícono, y la lista "¿Dónde trabajar mañana?" deja ver una sola zona. No hay captura en una pescadería de verdad. |
| 13 | La explicación del día 2 habla de una casa que no tengo | **Arreglado** | `HINT_STATS` (`textos.csv:1531`): "…y el ánimo, cuando tenga casa propia y la arregle, sube y trae propinas". Capturas 5: 3 renglones en los dos idiomas, sin tapar la tarjeta de arriba a la derecha. Detalle que queda: nada hace brillar esa tarjeta mientras se lee. |
| 14 | La pizarra dice "caro" solo con el color | **Sigue** (Fase 22, P-27) | `ui/price_menu.gd` no está en el diff. |
| 15 | La multa perdonada no se cuenta | **Arreglado** | `charge_fine` devuelve lo que se cobró (`autoload/game_state.gd:742-746`) y los dos inspectores dicen esa cifra y "(no le alcanzó: el resto se lo perdonaron)" (`npc/inspector.gd:59-62`, `world/shop/shop_inspection.gd:131-134`). Detalle del orden del texto en la pescadería: nuevo 8. |

## 3. Problemas nuevos

No hay ninguno alto. Los tres medios salen de las reglas nuevas de la plata; los robots no llegaron a ninguna en su
primera hora, así que los encontré leyendo el código y los textos.

| # | Gravedad | Frecuencia | Problema | Dónde | Qué lo arreglaría |
|---|---|---|---|---|---|
| 1 | Media | a veces (mientras le debo al vecino; rara en la primera hora) | **Con deuda, la venta dice "+$2.50", la plata sube $1.25 y nada en pantalla dice cuánto debo.** El número que flota sobre el cliente y el aviso "Venta: +$2.50" muestran la venta entera; la mitad se va sola al vecino. La deuda no está en la tarjeta de arriba, ni en "Cuentas", ni en "Cómo jugar": solo en el aviso de la mañana (que no se puede releer) y en un renglón del resumen. Como en el juego hay ladrón, es fácil pensar que me robaron o que es un error. | `world/customer_spawner.gd:396-406` contra `autoload/game_state.gd:792-796`; `ui/hud.gd:725`; `ui/ledger_page.gd` | Mientras haya deuda, un renglón bajo la plata: "Le debe al vecino: $14.00"; en la venta, "+$2.50 (la mitad, $1.25, para el vecino)"; la deuda también en "Cuentas". |
| 2 | Media | a veces (pescadería con poca plata) | **El aviso de la noche y el de la mañana se contradicen.** Con $20 en la noche, el resumen dice "tiene $20.00 y mañana su pescadería cuesta $18.00 en sueldos y servicios. Si no le alcanza…": parece que sí alcanza. En la mañana, después de los $4 de servicios, tengo $16, y el aviso dice que el ayudante de mostrador (sueldo $14) no vino "porque no había con qué pagarles el sueldo". La causa es una regla que no se dice: con menos de 5 pescados para vender, el juego guarda unos $6.70 para tres pescados. Ninguno de los dos textos la menciona (el de antes sí decía "no quedará para comprar pescado"). | `autoload/game_state.gd:757-771` (`_pay_staff`); `ui/day_summary.gd:390-396, 500-504`; `SUMMARY_LOW_MONEY` y `HUD_STAFF_ABSENT` (`textos.csv:1523, 1534`) | Que el resumen dé la cifra que cuenta: "…cuesta $18.00 y hay que dejar unos $6.70 para pescado: con menos de $24.70, el ayudante no vendrá"; y en la mañana: "Hoy no vino el ayudante de mostrador: pagarle el sueldo no dejaba plata para el pescado". |
| 3 | Media | a veces (mientras le debo al vecino) | **Mientras debo, comprar y vender el pescado barato me deja con menos plata, y el resumen no lo cuadra.** Con los precios de siempre de la pizarra, la mitad de lo que pagan por un kilo de mojarra ($2.50) es menos de lo que cuesta en el mayorista ($2.55 a $3.45); con el bocachico y la cachama pasa igual. La deuda baja, pero la plata para comprar al otro día se achica con cada vuelta. En el resumen, "Ganancia del día" cuenta la venta entera: puede decir "+$6.50" mientras "Dinero total" baja; "Le devolvió al vecino…" va unos 10 renglones más abajo, entre los conteos; y el préstamo recibido ese día ("+$20") no aparece. Los préstamos se suman (de noche y de día), sin tope y sin poder rechazarlos. Y el que más los va a necesitar es justo el jugador lento. | `autoload/game_state.gd:540-559, 783-797`; `world/work_site.gd:312-322`; `ui/day_summary.gd:248-249`; `data/species/*.tres` | Cuánto se devuelve lo decide el jurado de economía (o la Fase 19): por ejemplo, la mitad de la *ganancia* de cada venta, un tercio de la venta o como mucho una cifra por día. Para entenderlo: "Préstamo del vecino: +$20.00" y "Devuelto al vecino: −$12.50" en el bloque de la plata, justo antes de "Dinero total". |
| 4 | Baja | a veces | **"Hoy no vinieron… pagarles…: Domiciliario con moto."** Plural para una sola persona (como el "1 clientes" de la ronda 1); en inglés, "These staff… : Counter assistant." | `HUD_STAFF_ABSENT` (`textos.csv:1534`); `autoload/game_state.gd:771` | Dos textos (uno y varios): "Hoy no vino el domiciliario con moto: no había con qué pagarle el sueldo." |
| 5 | Baja | rara en la primera hora (es de la pescadería) | **Durante el día no se ve quién faltó.** En "Empleados" el ayudante sigue como contratado, con sus órdenes, y nada dice "hoy no vino"; el resumen tampoco lo dice. Si me perdí el aviso de la mañana, solo veo el mostrador vacío. Y no puedo elegir a quién pagar: se paga en el orden en que los contraté. | `ui/staff_menu.gd:47-51` (usa `has_employee_role`, no `has_working_role`); `ui/day_summary.gd` | En "Empleados": "Hoy no vino (no se le pudo pagar)"; en el resumen: "Hoy faltó: el ayudante de mostrador". |
| 6 | Baja | a veces (el día que termino de pagar) | **"Le devolvió al vecino: $3.00 (le faltan $0.00)".** El día que se acaba la deuda no lo dice con claridad, y "le faltan" se puede leer al revés (¿a quién le falta qué?). | `SUMMARY_LOAN_REPAID` (`textos.csv:1535`); `ui/day_summary.gd:248-249` | "¡Ya le pagó todo al vecino!" cuando llega a $0; si no, "(todavía le debe $X)". |
| 7 | Baja | siempre | **"Cómo jugar" no tiene las reglas nuevas de la plata ni qué es el pescado que brilla.** No está el préstamo del vecino (ni que se devuelve con la mitad de cada venta), ni que el empleado sin sueldo no viene, ni la marca dorada. Hasta la Fase 21 los avisos no se pueden releer, así que es el único lugar para consultarlas. Y "Crecer" quedó en un bloque de 487 letras que mezcla reputación, herramientas, zonas y guardado. | `ui/how_to_play.gd`; `HOWTO_STREET`, `HOWTO_CUSTOMERS`, `HOWTO_GROWTH` y `HOWTO_STAFF` (`textos.csv:592-596, 786`) | Una frase en cada sección: "Si se queda sin plata ni pescado, un vecino le presta; se le devuelve solo, con la mitad de cada venta"; "si no hay con qué pagarle el sueldo, ese día no viene"; "el pescado que brilla dorado en la carretilla es el que pide el primero de la fila". Y "La reputación" como sección aparte. |
| 8 | Baja | rara | **En la pescadería, "(no le alcanzó: el resto se lo perdonaron)" queda pegado a "bote el pescado dañado" y no dice de cuánto era la multa**: "Inspección reprobada (40/100): multa de $3.00. Limpie el piso y bote el pescado dañado (no le alcanzó: el resto se lo perdonaron)". Sin plata, sale "−$0.00 (…el resto…)". | `world/shop/shop_inspection.gd:131-134`; `npc/inspector.gd:59-62`; `SHOP_INSPECTION_FAIL` y `FINE_REST_WAIVED` (`textos.csv:689, 1536`) | Que vaya dentro del texto, justo después de la cifra: "multa de $50.00 (pagó $3.00; el resto se lo perdonaron)". |
| 9 | Baja | a veces | **"Los dos pescados más baratos" no siempre cuadra con la columna "Precio hoy".** Por unidad ("Costo aprox.") siempre es cierto, pero por kilo la cachama puede salir más barata que el bocachico (captura en inglés: $2.39/kg contra $2.41/kg), y "Precio hoy" es la primera columna de precios que uno lee. | `WHOLESALE_FIRST_DAY_TIP` (`textos.csv:1532`); `cap18b/en_100/3_mayorista_dia1.png` | "(los dos que cuestan menos cada uno)", o marcar esas dos filas en la tabla. |

## 4. Lo que quedó bien

- **Los consejos ya no se pelean.** El mayorista sugiere dos especies, el "no tiene" dice "no es grave; cuando pueda,
  una especie más", y la noche ya no dice "compre menos pescado".
- **La misión de reputación trae su consejo**, y el porqué del resumen se lee mejor ("(hoy, 6)", sin números raros) y
  ya no culpa a algo que no explica ni la mitad de lo que bajó.
- **La marca dorada ya no miente**: no señala pescado que el cliente de adelante va a rechazar.
- **La sugerencia del mayorista se queda** en su renglón mientras compro (capturas 3, español 120 % e inglés 100 %).
- **El primer día es tranquilo**: sin lluvia y sin eventos hasta la primera venta (ningún robot tuvo ni lo uno ni lo
  otro el día 1; con estas semillas tampoco llovía antes).
- **El comprador del minuto vacío casi siempre compra.** Los atascos de los robots bajan de 9 a 4: dos son del robot
  ("atendiendo") y los otros dos fueron a última hora (12:52 y 13:19), probablemente con la carretilla vacía (el
  registro no lo dice).
- **Las reglas nuevas se entienden en una frase** ("sin sueldo no viene", "se le devuelve con la mitad de cada venta"),
  el aviso de poca plata ofrece una salida (trabajar mañana en la calle) y el préstamo del día tiene buenos límites
  (una vez por día, con al menos una hora por delante, y solo si no queda pescado que vender).
- **La multa dice lo que se cobró de verdad.**
- **Sin errores del motor** en las 6 corridas, y la primera venta sigue llegando entre 0,6 y 2,2 minutos.

## 5. ¿Hace falta una ronda 3?

**Sí, una ronda 3 corta, solo de textos y de mostrar la deuda**: los nuevos 1 y 2 son confusiones que trajeron las
reglas de la plata de esta ronda, y salen baratos junto con los nuevos 4 a 9. Cuánto se devuelve al vecino (nuevo 3) lo
decide el jurado de economía o la Fase 19, y lo que queda de los problemas 2, 9 y 11 es bajo y puede ir a las Fases 21 y 22.

## Anexo: lo que medí y lo que no pude ver

- **Robots, antes y después de esta ronda (7 días)**: atascos, 9 → 4 (novata 5 → 1, simuladores 1 → 0, impaciente
  3 → 3); primera venta, igual (0,5 a 2,2 minutos); reputación el día 7: novata 0,69 → 0,71, impaciente 0,97 → 1,37,
  Deck 3,05 → 3,63, mando 3,97 → 2,93; clientes perdidos en 7 días: novata 31 → 31, impaciente 32 → 34. Hay mucho azar
  entre corridas; la reputación del jugador lento no cambia (eso es de la Fase 19). Plata más baja al cerrar un día:
  Deck, $11.17 (día 1); nadie llegó al préstamo.
- **Cuánto duran los avisos nuevos** (1,5 s más 14 letras por segundo; a 100 % / 200 %): préstamo del día (121
  letras), 10,1 s / 20,3 s; préstamo de la noche (92), 8,1 s / 16,1 s; "no vinieron" con un nombre (83), 7,4 s / 14,9 s
  (los dos últimos van dentro del aviso de la mañana); "no tiene" (145), 11,9 s / 23,7 s; explicación del día 2 (218),
  17,1 s / 34,1 s.
- **Cuentas del nuevo 3**: precio de la pizarra contra precio del mayorista (±15 % cada día), por kilo: mojarra $5.00
  contra $2.55–3.45, bocachico $4.40 contra $2.21–2.99, cachama $4.60 contra $2.38–3.22. La mitad de la venta siempre
  queda por debajo del costo (sin contar la propina, que no se devuelve).
- **No pude ver**: el préstamo del día ni el de la noche en pantalla; el aviso de la mañana con préstamo o con un
  empleado que faltó (ni cuánto tapa a 120 %); el renglón "Le devolvió al vecino" en un resumen; la pescadería con un
  empleado ausente; un cliente exigente sin pescado marcado; el resumen con "Buena fama en el barrio" activa; el
  mayorista después de comprar (los dos renglones dorados juntos); la página de Accesibilidad y "Cómo jugar" al 120 %;
  el texto al 140 % y el inglés al 120 %; nada en una Steam Deck real ni con Proton.
