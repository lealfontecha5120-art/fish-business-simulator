# Jurado de economía y ritmo, Fase 19 (SIMULADO)

> **Simulado.** Revisor: un agente con el papel de diseñador de economía y ritmo de juegos de gestión, que no hizo el
> trabajo de esta fase. **Todos los "jugadores" son robots**: la "Novata casual" (12 s por acción, 20 % de cortes y
> precios mal, reserva ×2; `tests/perfiles.gd`) jugando en las escenas de verdad (`tests/bot_campaign.tscn` y
> `tests/bot_tycoon.tscn`), y el simulador de la finca (`tools/plant_sim.gd`, `docs/balance/TYCOON.md`). Ninguna persona
> jugó. Lo que digo de "una persona" es una suposición de diseño, no una medida.
>
> Leí: `docs/fases/FASE_19.md` (Mediciones), `docs/beta/perfiles/fase19/novata_acto1.md` y `novata_acto2.md`, los de la
> Fase 17 (`docs/beta/perfiles/novata_acto*.md` y `novata_acto2_robot.md`), `docs/balance/TYCOON.md` y `BALANCE.md`,
> `data/game_balance.gd`, `data/plant_balance.gd` (+ `.tres`), `data/zones/*.tres`, `data/locals/*.tres`,
> `data/missions/`, `systems/plant.gd`, `autoload/game_state.gd` (cobros, premios, final), `tests/bot_campaign.gd`,
> `tests/bot_day.gd`, `tests/bot_tycoon.gd`, `tools/plant_sim.gd`, D-325 a D-339, `docs/IDEAS_DESPUES.md` y el jurado de
> economía de la Fase 17 (`docs/beta/jurado/economia.md`).

## 1. Notas

| | Fase 17 (jurado anterior) | **Fase 19** | Por qué |
|---|---|---|---|
| Primer acto: economía y ritmo | 2 / 5 | **2,5 / 5** | Se acabó el pozo de la reputación (de 0 a 4,5), la plaza llega el día 26 y las primeras 9 horas tienen tramos de 31 a 68 min en vez de horas. Pero desde el día 72 la novata **no gana nada neto** (la plata queda plana 45 días) y pasa 9 h 27 min sin nada nuevo. El diagnóstico escrito ("gana $5 a $10 por día") no coincide con su propio registro. |
| Segundo acto: economía y ritmo | 3 / 5 | **3,5 / 5** | Hasta la hora 9 (línea 8 y flota) los tramos son de 30 a 56 min, la exportadora llega casi 4 h antes y nunca falta plata. El final sigue flojo: de 9:18 a 15:02 (5 h 44 min) hay 5 novedades y tres tramos de 130, 77 y 133 min. |
| **En conjunto** | — | **3 / 5** | Mejora real y medida. La meta del aspecto 4 no se cumple en ninguno de los dos actos, y en el primero hay un bloqueo por plata "blando" (ver la sección 4). |

## 2. Antes de las cuentas: dos lecturas equivocadas de los registros

**2.1. La columna "La plata" del segundo acto no es lo que gana la novata.** Es lo que le queda **después de comprar**.
El robot del tycoon compra cada 8 s mientras tenga más de $150 (`tests/bot_tycoon.gd:183-187`) y, con la exportadora
ya comprada, no tiene meta de ahorro (`goal = -1`): compra siempre lo más barato que haya (`tests/bot_tycoon.gd:288-292`).
Por eso la plata del registro va y viene entre $0,9 M y $9 M. Lo que de verdad gana:

- El registro mismo da solo un piso: del día 119 ($878.285) al 123 ($5.706.228) subió $4,8 M en 4 días mientras compraba
  sin parar, así que ganó **al menos $1,2 M por día** (`fase19/novata_acto2.md:67-69`).
- La tabla del robot de la Fase 17 (los mismos números de la finca, salvo los precios de la flota y la exportadora) da
  la ganancia del día: **$2,1 M** en el día 47 de la finca (= día 103, cuando la novata de la Fase 19 compra la flota),
  **$5,1 M** en el día 61 (= día 117, la exportadora) y **$6 a $8 M** en los días 62 a 80 (= días 118 a 136, las rutas)
  (`novata_acto2_robot.md:59-92`). En la Fase 19 la flota llegó 14 días antes, así que la ganancia no puede ser menor.
- El simulador da lo mismo: $4,0 M el día 60 de la finca, $6,2 a $6,7 M el día 70 (`TYCOON.md:234-236`).

Entonces la idea de que la novata gana "$0,5 a $1,5 M por día" al final del segundo acto subestima su ganancia unas
5 veces. Las rutas ($4 M, $6 M y $9 M = `route_base` × 1,5ⁿ, `systems/plant.gd:948-949`) cuestan **de 0,6 a 1,5
días de ganancia**, no de 3 a 18. Lo que separa las rutas en el registro (de 6 a 12 días) no es su precio. Es el orden
de compra del robot, que mete la plata en cada barco de carga, barco, jaula, nivel de marca y mejora de línea que cueste
menos que la ruta siguiente (sección 3, B1).

**2.2. En el primer acto, la novata no "ahorra despacio": no ahorra nada.** `FASE_19.md` ("Por qué no alcanza") e
`IDEAS_DESPUES.md` ("Ritmo tranquilo") dicen que gana "unos $5 a $10 por día". Su curva de plata dice otra cosa
(`fase19/novata_acto1.md:46-86`):

| Tramo | Cambio de la plata | Premios de misiones en el tramo | Lo que dejó vender (neto) |
|---|---|---|---|
| Días 1 a 25 (barrio) | $35 iniciales → $140,56 | $165 (menos el cuchillo, $30) | cerca de −$30: **−$1 por día** |
| Días 27 a 72 (plaza) | $121,44 → $385,91 (+$264) | $425 (250 kg, Semana Santa $150, 500 pescados, "Cara conocida" $50, 400 kg, 750 pescados, 600 clientes, 600 kg) | −$161: **−$3,6 por día** |
| Días 72 a 117 (plaza, sin premios) | $385,91 → $387,47 | $0 | **$0 por día** |

Toda la plata que juntó vino de los premios. De dónde sale el cero, con los números del juego: atiende unos 9 clientes por día
con cerca de $1 de margen por pescado (unos $9). El perfil bota cada pescado mal cortado (1 de cada 5) y compra otro
(`tests/bot_day.gd:184-187`), y cada mañana pone 1 de cada 5 precios a ×0,6 o ×1,6 todo el día
(`tests/bot_day.gd:132-136`). Además paga el permiso de la plaza, **$5 por día** (en el barrio, $2; `data/zones/plaza.tres`),
y el hielo (unos $1,5). El resultado queda entre −$4 y $0. El robot es pesimista: una persona guarda las postas mal
cortadas para el próximo que pida postas y aprende los precios. Pero la meta se mide con este perfil.

Esto importa porque **ningún precio del primer acto le ayuda a alguien que gana $0 por día**: bajar el local o la casa
no la acerca. Solo la mueven los premios (que le llegan de una vez) o lo que le quita plata cada día (el permiso).

## 3. Problemas y arreglos

Todos son cambios de números o de textos, chicos y que se pueden deshacer. Ninguno toca cómo se guarda la partida:
los precios se calculan al comprar (`systems/plant.gd:936-951`), las misiones se guardan por su nombre y no por su
orden (D-334), y si una misión ya está cumplida en una partida guardada, se marca en la próxima revisión.
Como las tres vueltas de la novata ya se usaron, **nada de esto se puede dar por medido**. Las cuentas son mías y para
el segundo acto hay que confirmarlas con el simulador (`tools/plant_report.tscn`, que no es una vuelta de la novata).

### Primer acto

| # | Gravedad | Problema | Evidencia | Arreglo más chico | Efecto esperado en la novata | Efecto en quien juega rápido (4 a 7 s) |
|---|---|---|---|---|---|---|
| A1 | Alta | **La trampa de la plaza**: para quien atiende a pocos (la novata atiende ~9 por día en los dos lugares), la plaza deja *menos* que el barrio. El permiso cuesta $5 en vez de $2, los precios son un 3 % más bajos (`price_level` 0,97) y hay más regateadores (peso 2,5 contra 2,0). El juego no lo dice: el aviso de D-327 solo sale si baja la reputación, y la de ella está en 4,5. | `data/zones/plaza.tres` (`daily_cost = 5.0`, `price_level = 0.97`) contra `barrio.tres` (`2.0`, `1.0`); plata plana del día 72 al 117 (`fase19/novata_acto1.md:71-86`); 12 de los 13 atascos son en la plaza (líneas 17-29). | **`plaza.daily_cost` de 5 a 3.** Además (regla y texto chicos, con el libro de cuentas que ya usa D-327): la sugerencia de volver al barrio también cuando un día en la plaza termina **con pérdida 3 días seguidos**, no solo cuando baja la reputación. | +$2 por día: unos +$90 entre los días 72 y 117. Por sí solo **no** le alcanza para el local (llegaría a ~$475 y el robot pide $500 = $300 + $80 de reserva + $120 de materiales, `tests/bot_campaign.gd:426`). Quita la pérdida diaria de quien se equivoca. | $2 × 20 a 27 días en la plaza = $40 a $55, menos de 1 día de un jugador de 7 s (~$38 por día en la plaza): **5 a 10 min menos** en un acto de 9 a 13 h. |
| A2 | Alta | **Los últimos 49 días sin nada que alcanzar** (13:33 → 22:59, 567 min). La escalera de ventas termina en 600 kg (día 71) y lo que sigue cuesta ~$700 netos: el local ($300), los materiales (~$155) y la pescadería mínima ($530), menos los premios de las tareas ($100), "Su propio local" ($60) y "Local renovado" ($120). Con $0 por día nunca llega. | `fase19/novata_acto1.md:40-41, 128-130`; `data/locals/local_esperanza.tres` (`price`, `material_costs`, `task_rewards`); `BALANCE.md:154` (pescadería mínima $530). | **Los premios de la escalera ×1,5** (misiones 70 a 77: 15/20/25/30/35/40/45/50 → **25/30/40/45/55/60/70/75**; total $260 → $400). Es el único número que mueve a quien gana $0: los premios son *toda* su plata. | Con A1: el día 72 tendría ~$385 + $140 + $90 ≈ **$615**. El robot compra el local cuando pasa de $500, más o menos entre los días 60 y 72, y la renovación trae de 4 a 8 novedades (el local, sus tareas, dos misiones). Eso parte el tramo de 227 min (9:13 → 12:59) o el comienzo del de 567. **Después hay otra pared**: los muebles ($530). Con $0 por día la pescadería no abre. La meta sigue sin cumplirse. | +$140 son de 2 a 4 días de calle (a $38–80 por día): **de 20 a 40 min menos** en un acto de 9 a 13 h. No es "trivialmente corto". No subiría a ×2 (+$260 serían de 0,5 a 1 h menos para todos). |
| A3 | Alta | **El diagnóstico escrito está mal** y empuja hacia el arreglo equivocado ("bajar más los precios acortaría el acto a todos"). Es verdad, pero a ella bajar precios no le sirve: gana $0. | Sección 2.2; `FASE_19.md` ("Por qué no alcanza"); `IDEAS_DESPUES.md` (fila "Ritmo tranquilo": "gana unos $5 a $10 por día"). | **Solo texto**: en los dos archivos, "en la plaza gana cerca de $0 neto por día (bota 1 de cada 5 pescados y paga $5 de permiso); todo lo que juntó salió de los premios". En "Ritmo tranquilo", anotar que la idea tiene que subir la ganancia por pescado o bajar los gastos fijos, no solo dar más paciencia. | Ninguno en el robot; la Fase 22 parte de la causa verdadera. | Ninguno. |
| A4 | Media | **El acto completo de quien juega rápido no se volvió a medir** después de D-325, D-326 (local −$100, casa −$200), D-331 y D-334. "A 4 s por pescado ya dura unas 10 horas" no tiene fuente de esta fase. `RITMO.md` es de la Fase 12, y los seis perfiles solo jugaron la primera hora. D-331 (paciencia según la fila) ayuda mucho a los de 6 a 8 s, que en la Fase 17 perdían del 13 al 20 % en la plaza. | `FASE_19.md` ("Para no romper la Fase 18": solo 7 días); `docs/balance/RITMO.md` (Fase 12). | No cambia el juego: correr `tests/bot_campaign.tscn` sin perfil (4 s) y con el completista (7 s) hasta Noruega. No gasta una vuelta de la novata. | — | Hay que confirmar que el primer acto a 4 s no bajó de unas 8 h antes de aplicar A1 y A2. |
| A5 | Baja | La escalera está mal repartida para la novata: 500 pescados (día 45), 400 kg (49) y después 750 pescados (68), 600 clientes (70) y 600 kg (71). Tres metas caen en 3 días y antes quedan 19 sin ninguna. | `fase19/novata_acto1.md:125-130`. | `76_fish_750.target` de 750 a 650 (~día 59 a ~11 pescados por día). | El tramo de 227 min se parte en ~115 y ~130 min. Ayuda poco: 8 metas no alcanzan para 120 días. | Ninguno (las cumple igual, antes). |

### Segundo acto

| # | Gravedad | Problema | Evidencia | Arreglo más chico | Efecto esperado en la novata | Efecto en quien juega rápido (simulador, `TYCOON.md`) |
|---|---|---|---|---|---|---|
| B1 | Alta | **El final (9:18 → 15:02) tiene 5 novedades en 5 h 44 min**: tramos de 130 (40.000 cajas → exportadora), 77 (ruta 1 → ruta 2) y **133 min** (ruta 2 → ruta 3). Las rutas cuestan de 0,6 a 1,5 días de ganancia (2.1). El robot las separa por 6 y 12 días porque con la exportadora compra siempre lo más barato: los barcos de carga ($2 M × 1,7ⁿ), los barcos ($1,5 M × 1,8ⁿ), las jaulas, la marca y las mejoras de línea que cuesten menos que la ruta siguiente van antes. Con `route_growth` 1,5, la tercera ruta ($9 M) queda detrás del tercer barco de carga ($5,78 M), del tercer barco ($4,86 M) y del cuarto ($8,75 M). | `fase19/novata_acto2.md:28-30, 157-162`; `tests/bot_tycoon.gd:281-292`; `data/plant_balance.gd:130-149`. | **`route_growth` de 1,5 a 1,0** (las tres rutas a $4 M; en total $12 M en vez de $19 M). Mejor que 1,25 ($4/$5/$6,25 M): con 1,25 la tercera ruta sigue detrás del tercer barco de carga y del tercer barco, y en la cola del robot casi no se adelanta. | La segunda y la tercera ruta pasan delante de los barcos de carga 3 a 5 y de los barcos 3 y 4. Calculo la ruta 2 de 2 a 4 días después de la 1, y la 3 de 1 a 3 días después de la 2. El final quedaría hacia los días 124 a 128 (hoy el 136), cuando además el día dé $7,5 M (la Fase 17 los pasa en los días 127 a 129, la Fase 19 antes). **Los tramos de 77 y 133 bajan a unos 30 a 45 min y el acto se acorta de 1,5 a 2 h.** No llega a 30 min. | Las rutas pasan de los días 66, 72 y 79 a más o menos 66, 69 y 72. El final lo pone la meta de $7,5 M por día (el simulador gana $6,2–6,7 M el día 70 y $8,4 M el 80): hacia el día 74 o 75 en vez del 79 (**40 a 55 min menos**; D-297 pedía del 75 al 80). El segundo acto sigue en ~13 h para todos, porque la finca no depende de la mano. |
| B2 | Alta | **Lo que se compra al final no cuenta como novedad, aunque se ve.** Cuatro barcos, cuatro jaulas y el barco de carga aparecen en el fiordo (`world/tycoon/plant_site.gd:368-380`), pero ni el registro ni una misión los cuentan. El jurado de la Fase 17 ya los propuso ("Primer barco", "Jaulas en el fiordo") y no se hicieron. | `docs/beta/jurado/economia.md`, arreglo 4; las estadísticas `plant_boats` y `plant_cages` ya existen (`autoload/game_state.gd:2057-2059`). | **Tres misiones de datos**, como las de D-334: "Cuatro jaulas" (`plant_cages` 4, $4,6 M en total), "Tres barcos" (`plant_boats` 3, $9,1 M en total) y "La flota completa" (`plant_boats` 4, $17,8 M). Con `order` 1250 a 1252, `act = 2` y el premio de siempre (medio día de ventas). Seis textos nuevos (español e inglés), sin íconos ni Steam. | Las dos primeras deberían caer en el tramo de 130 min (las compra entre los días 105 y 115) y la tercera después de la exportadora. Cada premio es de ~$2–3 M (`autoload/game_state.gd:1582-1586`), así que entre las tres adelantan la exportadora y las rutas cerca de 1 día. El tramo de 130 quedaría en unos 40 a 65 min. **Los días exactos no los sé**: confirmar con el simulador, que lleva la cuenta de cada compra. | Las cumple igual y en los mismos días (la finca no depende de la mano). Los premios le quitan menos de 1 día. |
| B3 | Media | **Metas de cajas mal puestas a mitad del acto.** Hay tres tramos de más de 30 min que se arreglan moviendo una cifra, y "28.000 cajas" se cumple 4 min después de "Ocho líneas", así que se pierde. | `fase19/novata_acto2.md:20, 23, 25, 118-119, 134, 145-149`. Cajas por minuto, sacadas del mismo registro: 37 (días 68 a 71), 58 (días 79 a 86) y 133 (días 94 a 99). | **4.500 → 4.000** (`81_plant_boxes_4500`), **13.000 → 11.500** (`84_…`) y **28.000 → 24.000** (`86_…`). Los nombres de archivo y los textos que dicen la cifra cambian juntos. | 2:11–2:52 (41 min) → 27 + 27; 4:49–5:40 (52) → 25 + 32; 7:01–7:57 (56) → 30 + 26. **Quedan tres tramos de más de 30 min menos.** | Ninguno: las mismas metas con los mismos premios, solo antes. |
| B4 | Media | **La medición del final mide al robot, no la economía.** (a) Desde la Fase 19 el simulador ahorra para la ruta siguiente (`tools/plant_sim.gd:229-238`), pero el robot de la novata no lo hace. (b) La tabla de ganancia por día de esta fase no está publicada: `docs/beta/perfiles/novata_acto2_robot.md` es todavía el de la Fase 17 (commit 4beb146: el final el día 137 y "Al mundo entero" después). (c) La columna "La plata" se lee como lo que gana (2.1). | Ver arriba. | Solo pruebas y documentos: llamar a la columna "Plata después de las compras", publicar la tabla de ganancia por día de la Fase 19 y que `bot_tycoon` ahorre para la ruta como el simulador. | Sin tocar el juego, los tramos de las rutas se acortan (en el simulador las rutas salen cada 3 a 7 días y no cada 6 a 12). | — |
| B5 | Baja | Las rutas casi no se pagan solas: llevan como mucho 200 cajas por día de una línea, con +40 a +60 %. Hoy la línea 8 hace unas 220 cajas por día (1.790 entre ocho líneas, el tope desde la línea 8). Para la ruta del bacalao ($24 de base, `03_bacalao.tres`) eso es poco frente a $4 a $9 M. Son peajes del final más que inversiones. | `systems/plant.gd:33-36, 668-672`; `novata_acto2_robot.md:59-92` (cajas por día). | No tocar ahora. Con B1 (todas a $4 M) pesa menos. Si las personas lo notan, después de la 1.0. | — | — |

**Lo que no propongo, y por qué:**
- **Bajar `final_day_profit` ($7,5 M):** para el robot de la novata no frena nada (el final llegó 6 min después de la
  tercera ruta), y para el simulador es lo único que sostiene el final hacia el día 75. Si se baja junto con B1, el
  segundo acto se queda sin cierre.
- **Más metas de cajas después de 40.000:** a 156 cajas por minuto, que no haya tramos de más de 30 min hasta el final
  pide una meta cada ~4.500 cajas, o sea unas 10 metas más de puro conteo. Es relleno, y el mismo problema que la
  escalera del primer acto: cuenta, pero no se siente nuevo. B2 usa lo que se ve en el fiordo.
- **Bajar otra vez el local, la casa, la flota o la exportadora:** al de $0 por día no le ayuda (2.2), y la flota
  ($4 M) y la exportadora ($9 M) ya cuestan cerca de 1 y 2 días de ganancia cuando se llega a ellas.

### Qué cambia con todo lo propuesto (estimación; nada medido)

| Acto | Hoy (vuelta 3) | Con A1, A2 y A5 / B1, B2 y B3 |
|---|---|---|
| Primer acto, novata | 9 tramos de más de 30 min (599 min sin el último) y uno abierto de 567 | Local entre los días 60 y 72, con 4 a 8 novedades más. Queda la pared de los muebles ($530) y algunas horas sin nada al final: **la meta sigue sin cumplirse**. Para quien gana $0 hace falta "Ritmo tranquilo". |
| Segundo acto, novata | 9 tramos de más de 30 min (585 min); el más largo, 133 | Unos 4 o 5 tramos de 31 a 65 min. El final, hacia los días 124 a 128 (hoy el 136). **Más cerca, sin cumplir.** |
| Primer acto, de 4 a 7 s | Sin medir en esta fase (A4) | De 25 a 50 min menos; hay que medirlo antes |
| Segundo acto, rápido (simulador) | Final el día 79 | Final hacia el día 74 o 75 (~13 h de acto) |

## 4. ¿Se cumple "ningún bloqueo por dinero"?

- **Segundo acto: sí.** Lo mínimo de la curva son $366,92 el día 60 (`fase19/novata_acto2.md:38`). La finca no se puede
  trabar: el pescado llega sin pagarlo y los sueldos se cobran del primer camión (`autoload/game_state.gd:295-304`).
  No hubo atascos.
- **Primer acto: no, en el sentido de la meta.** No hay bloqueo **duro**: no le faltó plata para pescado, no aparece
  el préstamo del vecino en los avisos y no hay atascos "sin pescado para vender" (en la Fase 17 había varios). Pero
  `FASE_19.md` pide también no "quedarse trabada por plata", y eso pasa: **45 días (del 72 al 117) con ganancia neta de
  $0**, la siguiente meta (el local, con lo que pide el robot) fuera de alcance para siempre y 9 h 27 min sin nada nuevo.
  Es un bloqueo **blando**: no se cae, pero no se puede avanzar. Parte de la culpa es del perfil (bota cada pescado mal
  cortado, nunca aprende los precios, guarda $200), y la otra parte es del juego (el permiso de la plaza se come su
  margen y nadie se lo dice).
- **En conjunto: no se cumple.**

## 5. Lo que NO hay que cambiar

- **D-331, la paciencia según la fila (0,5 por persona).** Es el arreglo que más rindió: de reputación 0 a 4,5 y
  primera mejora el día 23 en vez del 41. Quien atiende rápido casi nunca tiene fila. No subirlo: con 1,0 la plaza
  llegaba el día 9.
- **D-325**: −0,05 por cliente perdido y la recuperación de noche hasta 2,5. Con D-331 sacaron a la novata del pozo
  sin regalarle nada a nadie.
- **D-332**, el tope de 3 "¡qué caro!" por especie y por día con su aviso, y **D-333**, los tipos de cliente de a uno.
  Las primeras 2 h 41 min del primer acto tienen algo nuevo cada 32 min como mucho (`fase19/novata_acto1.md:89-110`),
  y es la mejor parte del ritmo de todo el juego.
- **La flota a $4 M y la exportadora a $9 M (D-326).** Cada una cuesta cerca de 1 y 2 días de ganancia cuando se
  llega. La flota pasó de las 11:49 a las 8:48 y el tramo más largo, de 206 a 133 min. No bajarlas más.
- **El final pide las 3 rutas (D-326).** Le da sentido a la exportadora. Lo que hay que mover es el precio de las rutas
  (B1), no la regla.
- **El comienzo del segundo acto**: primera caja a los 7 s, línea 2 a los 23 min, sin bloqueos, y la regla de que la
  finca nunca se traba.
- **El premio de las misiones del segundo acto** (medio día de ventas, con un mínimo). Crece con la empresa y hace que
  B2 y B3 también adelanten el final sin tocar precios.
- **El local ($300) y la casa ($1.000).** No bajarlos más: a la novata no le sirve y acorta el acto a todos.
- **El modelo de compra única**: nada de lo propuesto agrega una tienda, un atajo de pago ni un "acelerar" (y no
  debería).

## 6. Resumen para el equipo

1. Corregir el diagnóstico (A3, solo texto): la novata gana **$0** en la plaza, no $5 a $10. En el segundo acto,
   "La plata" es lo que queda después de comprar, no lo que gana.
2. Si se aplica algo en esta fase: **B3** (tres cifras de cajas; seguro, no cambia la duración), **B1**
   (`route_growth` de 1,5 a 1,0) y **A1** (`plaza.daily_cost` de 5 a 3). Antes y después, regenerar `TYCOON.md` con el
   simulador para comprobar B1 (final hacia el día 74 o 75, no antes del 72).
3. **B2** (tres misiones de barcos y jaulas) y **A2** (escalera ×1,5) son contenido de datos como D-334. Aplicarlos
   solo si se mide el primer acto de los perfiles rápidos (A4).
4. La meta de 30 min en el primer acto, con la novata simulada, **no se alcanza con números** sin acortar el juego a
   todos. Estoy de acuerdo con dejarlo para "Ritmo tranquilo" (Fase 22) y la prueba con personas, ya con la causa
   bien escrita.
