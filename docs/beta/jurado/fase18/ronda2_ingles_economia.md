# Inglés y economía de la Fase 18, ronda 2 (jurado simulado)

> **Revisión simulada, hecha por un agente (IA)** en dos papeles: traductor nativo de inglés de EE. UU. y diseñador de
> economía de juegos de gestión. No es una persona y no jugué: no ejecuté Godot. Leí mi informe de la ronda 1
> (`jurado18/ingles_economia.md`), `jurado18/cambios_ronda2.diff`, el código de `jurado18b_wt/` (sobre todo
> `autoload/game_state.gd`, `world/work_site.gd`, `world/customer_spawner.gd`, `ui/day_summary.gd`,
> `world/renovation/renovation_site.gd`, `npc/inspector.gd`, `world/shop/shop_inspection.gd` y `ui/wholesale_menu.gd`),
> los números de `data/`, `translations/textos.csv`, la decisión D-323, las 5 capturas en inglés y en español
> (`cap18b/`), los seis robots de `f18_ronda3b/` (y los de antes, `f18_ronda2/`) y la prueba de estrés de `f18_ronda3/`
> (ya había terminado: 60 días). Las cuentas de plata son mías, hechas con esos números, y son simplificadas.

## 1. Notas

- **Inglés de lo nuevo: 4 / 5.** Casi todo suena natural y quedaron bien las frases que pedí ("(6 today)", "Message
  duration", "Tip: start with…", "Tip: La Esperanza is quieter…"); fallan "These staff didn't come in…" cuando falta uno
  solo y el aviso de la multa del local, que pega "the rest was waived" al consejo de limpiar.
- **Economía de los arreglos: 3,5 / 5.** Se cerraron los tres huecos de la ronda 1 (sueldos opcionales, préstamo
  regalado, sueldos perdonados en la finca) y la plata ya no queda negativa sin salida; pero el préstamo nuevo cobra la
  mitad de cada venta (más de lo que deja el pescado, cerca del 40 %), no tiene tope y en la pescadería todavía paga
  sueldos: al jugador flojo, en Noruega o en el local con empleados lo puede dejar con una deuda que crece.

## 2. Mis 16 problemas de la ronda 1

Resumen: **12 arreglados, 3 en parte, 1 sigue (es de la Fase 22) y ninguno peor.**

| # | Problema de la ronda 1 | Estado | Evidencia |
|---|---|---|---|
| 1 | Con $0 en la mañana los sueldos se perdonaban y los empleados trabajaban igual | Arreglado | `_pay_staff()` (`game_state.gd:757`) cobra uno por uno y anota en `absent_today` al que no alcanza; `refresh_staff()` usa `has_working_role()` (`renovation_site.gd:465`, `:484`, `:500`) y se vuelve a llamar al empezar el día (`:561`). Prueba `_test_absent_staff`. Queda un detalle de orden de pago (ver N3). |
| 2 | "1 customers" y "1 deliveries" | Arreglado | Las cuatro razones dicen "(%d today)" / "(hoy, %d)" (`textos.csv:1524` a `:1527`). Captura 4: "…customers who got tired of waiting (6 today)." |
| 3 | El préstamo se lo comían los gastos fijos | En parte | El préstamo suma el permiso o los servicios de mañana (`_check_rescue_loan`, `game_state.gd:540`): en Noruega ya quedan los $20 para pescado (prueba en `_test_rescue_loan`). Pero en la pescadería con empleados `_pay_staff()` solo guarda la plata de 3 pescados ($6,04): de los $20, hasta $13,96 se van en sueldos (ver N3). `cheapest_fish_cost()` sigue mirando también los pescados de Noruega; no importa ($2,01 alcanza para una mojarra pequeña). No se corrió "simuladores" quebrado hasta el día 60. |
| 4 | El préstamo era un regalo sin límite | Arreglado | Ya es préstamo: `lend_from_neighbor()` (`game_state.gd:557`) anota `loan_debt`; `earn()` (`:790` a `:796`) cobra la mitad de cada venta y de cada domicilio; se guarda (`:2155`) y se carga limpio (`:2188`). El regalo se acabó, pero la regla nueva trae problemas propios (N1 y N2). |
| 5 | El aviso de poca plata: frase que no cuadraba, salida cara y huecos | En parte | Texto nuevo y coherente con la regla nueva ("Staff you can't pay won't come in; you can also work on the street tomorrow"), sin "let someone go", y `_fish_reserve()` (`day_summary.gd:390`) no avisa si hay 5 o más pescados vendibles en las neveras. Falta: sigue "utilities" mientras el resumen dice "Permit or rent: −$4.00", y no hay aviso en la calle cuando el permiso no deja para pescado (Noruega), que ahora pesa más (ver N2). |
| 6 | "The neighborhood is quieter" no decía cuál barrio y salía en el local y en Noruega | Arreglado | "Tip: La Esperanza is quieter, so it's easier to keep up there." y `quieter_tip_applies()` (`day_summary.gd:448`) solo en la calle de otra zona de Colombia; pruebas para plaza, Noruega y pescadería. En el plan sale aunque hoy la causa no haya sido la espera: aceptable, es un consejo para subir la reputación. |
| 7 | Las multas se perdonaban en silencio y el aviso decía la multa entera | Arreglado | `charge_fine()` devuelve lo cobrado (`game_state.gd:742`); el inspector de la calle y el del local dicen lo cobrado y agregan `FINE_REST_WAIVED` (`inspector.gd:62`, `shop_inspection.gd:134`). En el local la frase queda en mal sitio (ver N4). |
| 8 | El consejo del mayorista salía el día 1 aunque la carretilla estuviera llena | Arreglado | `open()` mira `cart.get_fish()` y el consejo va en su propio renglón `_tip` (`wholesale_menu.gd:300` a `:305`); prueba con pescado en la carretilla. Captura 3. |
| 9 | El comprador de los 60 s llegaba con solo pescado dañado | Arreglado | `_avoid_dead_air()` (`customer_spawner.gd:50`) solo cuenta pescado no dañado y el comprador sale como `first_buyer` (pide algo que hay y acepta el precio de siempre); prueba "con solo pescado dañado, tampoco". Queda un caso parecido (N7). |
| 10 | En la finca los sueldos también se perdonaban | Arreglado | Otra vez `_charge(wages, "wages")` (`game_state.gd:300`), como antes de la fase. En las seis corridas del acto 2 de la Fase 17 (misma regla) ningún día terminó con plata negativa: lo más bajo fue $310 (`perfiles_largo/*_acto2_robot.md`). |
| 11 | La razón decía "mostly" aunque la causa mayor fuera otra | Arreglado | `reputation_reason()` calla si la causa mayor no explica la mitad de lo que bajó (`day_summary.gd:438`); prueba "un cliente cansado no explica una caída de 0,4". "buy less fish" cambió por "get ahead by cleaning fish when nobody's waiting". La inspección sigue sin ser causa (ver N8). |
| 12 | El día 1 podía llover y llegaban eventos con la guía a medias | Arreglado | `new_game()` cambia la lluvia por nublado (`game_state.gd:262`) y `_roll_street_events()` espera la primera venta (`:2322`); pruebas `_test_first_day_weather` y `_test_no_events_day1`. En los robots, el día 1 de la novata y del impaciente pasó de −$20 y −$23 a −$4 (reputación 2,4 en vez de 1,7); puede ser en parte suerte. |
| 13 | `OPT_TOAST_TIME` = "Time to read messages" | Arreglado | "Message duration" (`textos.csv:1529`). El "100 %" con espacio es de todos los deslizadores (`options_menu.gd:106` a `:210`) y va con las líneas viejas de la Fase 22. |
| 14 | "find it too expensive" ("it" sin referente) | En parte | `HINT_STATS` arreglado (captura 5: "…think your prices are too high…"). `SUMMARY_EXPENSIVE` sigue "Found it too expensive: %d" (`textos.csv:202`, captura 4), en la misma pantalla que la razón nueva "…customers who thought your prices were too high". Arreglo de una línea: "Thought prices were too high: %d". |
| 15 | `WHOLESALE_FIRST_DAY_TIP` confuso | Arreglado | "Tip: start with about 5 red tilapia and 5 bocachico (the two cheapest fish), plus a bag of ice." (captura 3). Es cierto todo el día 1: por pescado, la mojarra ($1,28 a $1,73) y el bocachico ($1,44 a $1,94) siempre cuestan menos que la cachama (desde $2,02), y el día 1 no hay ofertas ni escasez. |
| 16 | Líneas viejas tocadas en la fase con pendientes ("farm", "Scaling and gutting dirties", "board"…) | Sigue | `HOWTO_FINCA`, `HOWTO_STAFF`, `PLANT_LEARNED`, `GOAL_SHOP_CALL`, `BOARD_OCCUPIED` y `PROMPT_RENO_BOARD` no cambiaron. Están asignadas a la Fase 22: no cuentan para esta fase. |

## 3. Problemas nuevos

Gravedad: **Alta** = rompe la partida o se nota enseguida; **Media** = raro, abusable o confuso; **Baja** = detalle.
Las propuestas en inglés mantienen el orden de los huecos (`%s`, `%d`). Revisé los huecos de todos los textos nuevos o
reescritos: cuadran en los dos idiomas y con el código que los llena.
Total: **0 Altas, 3 Medias y 7 Bajas.**

| # | Gravedad | Frecuencia | Problema | Dónde | Qué lo arreglaría |
|---|---|---|---|---|---|
| N1 | Media | a veces (solo quien ya pidió un préstamo, que suele ser el jugador flojo) | **La devolución se come más que la ganancia de cada venta.** Mientras hay deuda, la mitad de cada venta va al vecino, pero a precio de referencia el pescado deja cerca del 40 % de la venta en la calle (del 31 al 49 % según el precio del día) y el 46 % en el local. Ejemplo: una mojarra de 0,5 kg cuesta $1,50 y se vende en $2,50; $1,25 van al vecino y quedan $1,25 (más hasta $0,25 de propina) por un pescado que costó $1,50, y el permiso y el hielo salen del capital. Mientras se debe no se crece: quien vende 7 de cada 10 pescados se queda en el fondo (tabla de la sección 4). Ningún robot pidió préstamo: no está medido. | `earn()` en `autoload/game_state.gd:790` a `:796` (el 0,5 está fijo en el código); `HUD_RESCUE_LOAN` y `HUD_RESCUE_LOAN_DAY` | Devolver la mitad de la **ganancia del día** (de noche y solo si la hubo) o un cuarto de cada venta, con el número en `GameBalance` (por ejemplo `loan_repay_share := 0.25`). Textos: "A neighbor lent you %s to start over: you'll pay it back with a quarter of each sale." (o "…with half of each day's profit."), y lo mismo en `HUD_RESCUE_LOAN_DAY`. |
| N2 | Media | rara | **En Noruega el préstamo alimenta una deuda que crece, y nada dice que vuelva a Colombia.** El préstamo de noche es de $40 ($20 del permiso más $20) y no tiene tope: cada noche sin pescado y con menos de $22 llega otro, y el mismo día puede sumarse el de la jornada ($20). Con $20 de caballa (unos 14 pescados) la ganancia es de unos $14 más propinas, menos que el permiso de $20 del día siguiente. Por mis cuentas, vendiendo todo: 10 préstamos en 20 días y $108 de deuda; vendiendo 8 de cada 10: $241. El aviso de poca plata solo sale para la pescadería. | `_check_rescue_loan()` (`game_state.gd:540` a `:554`), `_check_day_loan()` (`work_site.gd:312`), `_refresh_plan()` (`day_summary.gd:500` a `:504`) | Que el aviso de la noche salga también en la calle cuando la plata no alcanza para el permiso y 3 pescados: "Heads up: you have %s, and tomorrow's permit here costs %s. Work in La Esperanza (permit %s) until you've saved up." Y un tope: no prestar otra vez mientras se deban más de $40, salvo si mañana trabaja en La Esperanza (allá el préstamo sí relanza). |
| N3 | Media | a veces (pescadería con empleados y sin plata) | **En la pescadería, los $20 del préstamo pagan sueldos.** `_pay_staff()` solo guarda la plata de 3 pescados baratos ($6,04). Si llega con $0, de los $20 se le paga a uno de los baratos (el aseador, $8, o el domiciliario, $10: el que se contrató primero) y no al ayudante ($20 − $14 = $6: le faltan 4 centavos). O sea, se paga en el orden en que se contrataron, no por lo útil: con pocos pescados, el aseador sirve menos que el ayudante. Por mis cuentas (3 empleados, vende 9 de cada 10): 7 préstamos en 20 días y la deuda llega a $52; si los sueldos no tocan el préstamo, basta uno, pagado el día 5. Es lo que queda del problema 3. | `_pay_staff()` (`game_state.gd:757` a `:772`) | La mañana después de un préstamo, guardar los $20 enteros para pescado (ese día, `reserve = maxf(reserve, balance.rescue_loan)`) y pagar primero al ayudante, después al domiciliario y por último al aseador. |
| N4 | Baja | rara | **La multa del local pega el perdón al consejo.** Sale "Inspection failed (40/100): $12.00 fine. Clean the floor and throw away spoiled fish (you couldn't pay it all, so the rest was waived)", y en español igual. Con $0 dice "−$0.00 (you couldn't pay it all…)". Además, el texto en español de `FINE_REST_WAIVED` empieza con un espacio sin comillas en el CSV: si Godot lo conserva funciona (no lo pude comprobar), pero se pierde fácil si alguien abre el archivo en una hoja de cálculo. | `shop_inspection.gd:133` y `:134`, `inspector.gd:61` y `:62`, `textos.csv:1536` | Un hueco justo después del monto: `SHOP_INSPECTION_FAIL` "Inspection failed (%d/100): %s fine%s. Clean the floor and throw away spoiled fish" · `INSPECTION_FAIL` "Inspector's fine: %d spoiled fish. −%s%s" · `FINE_REST_WAIVED` " (that was all you had; the rest was waived)" / " (era todo lo que tenía; el resto se lo perdonaron)", con "" cuando se pagó completa y el texto entre comillas en el CSV. |
| N5 | Baja | a veces | **`HUD_STAFF_ABSENT` no sirve para un solo empleado.** "These staff didn't come in today because there wasn't enough money for their wages: Cleaner." ("These staff" con uno solo, y los cargos con mayúscula a media frase: "Counter assistant, Delivery rider with motorbike"). En español, "Hoy no vinieron, porque…: Aseador" (plural con uno solo y una coma de más). | `textos.csv:1534`, `game_state.gd:771` | Forma de lista, que sirve para uno o para varios, como "Customers who got tired of waiting: %d": "Staff who stayed home today (not enough money for their wages): %s." · "Empleados que hoy no vinieron (no había con qué pagarles el sueldo): %s." |
| N6 | Baja | a veces (con deuda) | **Con deuda, las cifras no cuadran a la vista.** El aviso y la cifra flotante de cada venta dicen el total ("Sale: +$2.50"), pero la plata sube la mitad; "Today's profit" cuenta la venta entera y "Paid back to your neighbor" queda diez renglones más abajo; el préstamo de día no sale en el resumen; si hoy no se devolvió nada, nada dice cuánto se debe; y al terminar de pagar dice "($0.00 left)". | `customer_spawner.gd:381` a `:406` (`_sell_fish`), `day_summary.gd:248` y `:249` | Poner la línea justo debajo de "Total money" y mostrarla siempre que haya deuda: "Owed to your neighbor: %s (paid back today: %s)"; si hubo préstamo de día, "Loan from your neighbor today: +%s"; al terminar, "Paid back to your neighbor: %s (all paid back)". En la venta, con deuda: "+$2.50 ($1.25 to your neighbor)". |
| N7 | Baja | a veces | **El comprador "fácil" de los 60 s puede ser exigente.** Su tipo sale al azar (`spawn_passerby(true)`) y `_easy_order()` respeta la calidad que pide: el exigente solo acepta pescado fresco y el turista, el restaurantero y el chef piden bueno (1 de cada 6 clientes en el barrio, 2 de cada 3 en Floridablanca). Sin hielo, desde media mañana ya no hay fresco: dice "You don't have what I want" y, la primera vez, sale `HINT_NOTHING`, que culpa a la variedad ("bring one more kind of fish"), y eso es falso. | `customer_spawner.gd:59` a `:61` y `:454` a `:460` | Que venga como el del día 1: `spawn_passerby(true, "habitual")`. De paso, en `HINT_NOTHING`, "carry one more kind of fish in your cart" suena más natural que "bring one more kind of fish in your cart". |
| N8 | Baja | a veces | **"expired" contra "cancelled", y una promesa que el resumen no siempre cumple.** `SUMMARY_REP_WHY_DELIVERIES` dice "expired deliveries" y `HOWTO_GROWTH` "a delivery expires", pero el mismo resumen dice "· cancelled: %d" y el aviso "A delivery was cancelled for being late". `HOWTO_GROWTH` mezcla sujetos ("when someone gets tired of waiting, thinks…, is offered spoiled fish or a delivery expires") y promete "the end-of-day summary tells you what lowered it", pero si fue la inspección (−0,25) o una mala reseña (−0,30) el resumen no dice nada. | `textos.csv:1527` y `:596` | "Your reputation dropped mostly because of deliveries cancelled for being late (%d today)…" (con la ortografía que fije la Fase 22) · `HOWTO_GROWTH`: "…drops when someone gets tired of waiting, thinks your prices are too high or is offered spoiled fish, and when a delivery is cancelled for being late; the end-of-day summary usually tells you what lowered it." O agregar la inspección como quinta causa. |
| N9 | Baja | rara | **La deuda queda congelada en el segundo acto.** En la finca no hay ventas de mostrador (`plant_sales` y `remittance` no devuelven nada), así que lo que se deba al comprar la finca no se paga nunca y no se vuelve a mencionar. | `earn()` (`game_state.gd:790`), compra de la finca (`:1846`) | Al comprar la finca, pagar la deuda con esa plata (son pocos dólares frente a $2.000) y decirlo: "You paid back the %s you owed your neighbor." |
| N10 | Baja | rara | **El aviso de la noche y el pago de la mañana cuentan distinto el pescado.** `_fish_reserve()` mira la frescura de esta noche; `_pay_staff()` la de mañana, después de perder 15 puntos en la nevera (18 en el bocachico). Con 5 pescados cerca del límite no hay aviso, pero en la mañana se guarda la plata de 3 pescados y alguien no viene sin que se le haya avisado. | `day_summary.gd:390` a `:395`, `game_state.gd:759` | En `_fish_reserve()`, contar solo los que seguirán vendibles después de la noche (`freshness − overnight_loss_iced × decay_multiplier ≥ regular_min`). |

## 4. Notas sobre las tablas

**El préstamo, en números.** Cuentas mías, simplificadas: pescado medio de $1,50 que se vende en $2,50 (en Noruega,
caballa de $1,40 que se vende en $2,40); la mitad de lo que no se vende aguanta la noche; propina del 10 % de lo vendido;
carretilla de 12 (20 en Noruega); no cuento lo que vende el ayudante ni el límite de clientes. Todos empiezan con $0.

| Caso | Hoy (devuelve la mitad de cada venta) | Con el arreglo propuesto |
|---|---|---|
| Barrio, vende 8 de cada 10 y compra hielo | día 10: $15 · día 20: $78 | (un cuarto de cada venta) día 10: $67 · día 20: $136 |
| Barrio, vende 7 de cada 10 y compra hielo | 3 préstamos · día 20: $6 | (un cuarto) 1 préstamo · día 20: $79 |
| Noruega, vende todo | 10 préstamos · día 20: $10 y debe $108 | (aviso y tope) vuelve a La Esperanza |
| Pescadería con 3 empleados, vende 9 de cada 10 | 7 préstamos · día 20: $3 y debe $52 | (el préstamo no paga sueldos) 1 préstamo, pagado el día 5 |

Quien vende bien (9 o 10 de cada 10, en la calle del barrio) paga los $22 en unos dos días y sigue: para él la regla
nueva está bien. El problema es el que más necesita el préstamo.

**Respuestas cortas a lo que me pidieron mirar.**

- **¿Se pueden sumar los dos préstamos?** Sí. El de noche (en `advance_day`) y el de la jornada (una vez por día y hasta
  las 13:00) son independientes, y ninguno mira lo que ya se debe. En el barrio son como mucho $42 de deuda nueva por día;
  en Noruega, $60. Para que lleguen los dos el mismo día hay que perder el pescado del préstamo (se daña, lo roban, lo
  rechazan) o gastar la plata en otra cosa.
- **¿Se puede abusar?** Poco. Es plata prestada sin intereses que se devuelve con las ventas: quien gaste todo en
  herramientas para pedir los $20 del día solo adelanta un día la compra. El único regalo es lo que se deba al pasar a la
  finca (N9), y son pocos dólares. El comprador de los 60 s tampoco se puede explotar: solo tiene asegurado aceptar hasta 1,15
  veces el precio de referencia; más caro, decide como cualquier cliente.
- **¿La devolución con la mitad de cada venta puede dejarlo otra vez sin salida?** No del todo: cuando se queda sin
  nada, el vecino vuelve a prestar. Pero como la mitad de la venta es más que la ganancia del pescado, mientras se debe no
  se crece: al que vende mal lo deja quieto en el fondo (N1), y en Noruega o en el local con empleados la deuda crece
  (N2 y N3).
- **Propinas, domicilios, guardar y cargar.** Las propinas no se tocan (bien). Los domicilios devuelven la mitad, también
  del envío de $2,50 (bien). `loan_debt` se guarda, se limpia si viene dañado o negativo, y las partidas viejas cargan sin
  deuda (prueba en `_test_rescue_loan`). `absent_today` y el préstamo de día no se guardan, pero no hace falta: el juego
  guarda de noche y en la mañana todo se decide otra vez.
- **¿Se traba la pescadería sin plata, sin pescado y sin empleados?** No. Sin pescado vendible y con menos de $6,01, el
  vecino presta $24; sin empleados, el local sigue vendiendo con el jugador; y el aviso de la noche sugiere la calle. Lo
  que pasa es que se arrastra (N3).
- **¿La plata puede quedar negativa en la finca sin salida?** Puede quedar negativa en la mañana, como antes de esta
  fase; el pescado llega sin pagarlo y los camiones reponen la plata. En las corridas del acto 2 de la Fase 17 (con la
  misma regla) ningún día terminó en negativo. En la finca no se puede despedir a nadie, pero eso es viejo.
- **La multa hasta $0.** Está bien hecha (`charge_fine()` devuelve lo cobrado y el aviso lo dice); solo falla el lugar de
  la frase en el local (N4). No da para abuso: quedarse sin plata para no pagar una multa no compensa.

**Qué no pude comprobar.**

- No ejecuté el juego. Los seis robots (7 días) nunca pidieron préstamo, nunca tuvieron empleados y nunca pagaron una
  multa sin plata. La prueba de estrés de 60 días (`f18_ronda3/`) corrió con el código de **antes** del préstamo de día
  (su copia no tiene `_check_day_loan`) y su robot nunca bajó de $30. O sea: el préstamo, la deuda, el empleado que
  falta y la multa parcial solo están probados con las pruebas de `tests/fase18_tests.gd`.
- La prueba de estrés marcó "Día 2: cambió "lifetime" al guardar y abrir". Es la conversión vieja de `tools_count` (una
  partida sin ninguna mejora no trae esa clave y al abrirla se agrega en 0); en la corrida anterior la primera mejora se
  compró el día 1 y por eso no salió. No viene de estos arreglos.
- No pude ver cómo importa Godot el espacio inicial de `FINE_REST_WAIVED` en español (la traducción compilada está
  comprimida).
- La finca no se volvió a medir con este código; me apoyo en las corridas de la Fase 17, que usaban la misma regla.
- La captura 4 está armada a propósito: no conté como error que sus números no cuadren.

**Lo que está bien y conviene no tocar.** La regla "al que no se le puede pagar no viene" es simple, se entiende y se
avisa dos veces (la noche antes y en la mañana). El préstamo ya es préstamo, con las propinas para el jugador y la deuda
guardada. El préstamo de día tiene límites claros (una vez por día y con una hora por delante). La razón de la reputación
con la regla de la mitad y el "(6 today)". El borde dorado que respeta la calidad que pide el cliente. El día 1 sin
lluvia y sin eventos hasta la primera venta. Y en inglés: "Heads up", "Staff you can't pay won't come in", "to start
over", "Message duration" y el consejo del mayorista en su propio renglón. Un aviso para la Fase 19: el comprador de los
60 s ahora siempre compra al precio de siempre, así que con la reputación en el suelo pone un piso de hasta unas 8 ventas
por día; conviene tenerlo en cuenta al medir el pozo de la reputación.

## 5. ¿Hace falta una ronda 3?

Sí, una ronda 3 corta y sin jurado completo: N1, N2 y N3 son de la mecánica nueva de esta fase (el préstamo con deuda),
nadie más los tiene en su lista y son pocos cambios, junto con los textos de N4 y N5. Lo demás (N6 a N10 y lo que quedó
de los problemas 5 y 14) puede ir a las fases 19 y 22; antes de cerrar, medir con un robot que se quede sin plata.
