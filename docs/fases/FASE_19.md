# Fase 19: la sensación al trabajar, el ritmo y la economía (aspectos 3 y 4)

> Tercera fase del modo autónomo. Rama `fase-19`, que sale de `fase-18`. Toma de `docs/beta/PROBLEMAS.md` los problemas
> del ritmo y la economía y mira la respuesta de cada acción del trabajo. Las reglas de siempre: pruebas en verde con
> pruebas nuevas para lo nuevo, todas las vistas bajo 450 llamadas de dibujo, las partidas de las Fases 10 a 16 cargan,
> textos en español e inglés, contenido congelado (lo nuevo va a `docs/IDEAS_DESPUES.md`). Todo lo que se mide con
> "jugadores" es **simulado** (robots con perfiles y un jurado de agentes).

## Resumen para el dueño

**Estado: cerrada.** Todo lo que dice "jugadora" o "jurado" es **simulado**: robots que juegan en las escenas de verdad y
agentes que no hicieron el trabajo. Ninguna persona jugó.

- **Que trabajar se sienta bien (aspecto 3): cumplido.** Escamar, cortar, empacar, cobrar y cada máquina responden en el
  mismo instante con sonido, chispas y un saltito; una prueba automática recorre las 25 acciones. El jurado de
  "sensación de juego" dio 3, después 3,5 y en la tercera ronda **4 de 5** (la meta).
- **Que no haya horas muertas (aspecto 4): no se cumplió**, aunque mejoró mucho:
  - **Primer acto**: la novata ya no se hunde (reputación de 0 a 4,5), saca la plaza el día 26 (antes nunca) y tiene casi
    el doble de cosas nuevas. Pero con sus errores (1 de cada 5 cortes y precios mal) no ahorra nada: después de los
    premios se queda 9 horas sin nada nuevo. Esto se vuelve a mirar en la Fase 22 (una opción "Ritmo tranquilo") y en la
    prueba con personas.
  - **Segundo acto**: la exportadora llega casi 4 horas antes, el rato más largo sin nada nuevo bajó de 3 h 26 min a
    2 h 13 min y nunca falta plata. Al final quedan tres ratos de unas 2 horas juntando plata; el jurado de economía pidió
    rutas más baratas y metas con los barcos y las jaulas (D-340, ya hecho).
- **Sin bloqueos por plata** en el segundo acto; en el primero, la novata siempre tiene para el pescado, pero su plata se
  queda quieta desde el día 72.
- Pruebas automáticas en verde (más de 4.000), la primera hora de los seis perfiles sigue bajo 2 minutos para la primera
  venta, 60 noches de guardar y cargar sin errores y la finca bajo 450 llamadas de dibujo.

**Qué tiene que hacer usted ahora**: nada.

## Las metas (de la sección 5 del encargo)

| # | Aspecto | Meta | Cómo se mide |
|---|---|---|---|
| 3 | Sensación al trabajar | Escamar, cortar, empacar, cobrar y cada máquina responden en el mismo cuadro con sonido, partícula y animación; el jurado da 4 de 5 o más | Una prueba automática que hace cada acción en la escena de verdad y mira, en ese mismo cuadro, si sonó algo, si salió una partícula y si empezó una animación; capturas en secuencia de cada acción para el jurado (un diseñador de "sensación de juego") |
| 4 | Ritmo y economía | Con la Novata casual, ningún tramo de más de 30 minutos sin algo nuevo en los dos actos, y ningún bloqueo por dinero | La novata en el primer acto (`tests/bot_campaign.tscn`, 120 días) y en el segundo (`tests/bot_tycoon.tscn`), con su registro; "algo nuevo" es lo que cuenta el registro (misiones, logros, herramientas, zonas, etapas, líneas, la libreta) más la primera vez de cada evento, temporada y tipo de cliente, sin contar las repeticiones (lo que propuso `docs/beta/perfiles/LEEME.md`) |

## Los problemas que toma (de `docs/beta/PROBLEMAS.md`)

| ID | Pts | Problema | Paso |
|---|---|---|---|
| P-01 | 9 | El pozo de la reputación: quien atiende lento pierde más de 1 de cada 6 clientes y la reputación baja sin parar | 1 |
| P-02 | 9 | Horas sin nada nuevo en el primer acto | 2 |
| P-12 | 6 | El final del segundo acto: casi 5 horas con una sola cosa nueva entre la línea 8 y la exportadora | 3 |
| P-13 | 6 | El escamador no hace nada en la banda de la finca | 5 |
| P-14 | 6 | El primer acto se ajustó con un robot de 4 s por pescado; a 7 s dura casi 14 horas | 2 |
| P-29 | 4 | En la plaza va peor y nadie avisa | 4 |
| P-64 | 2 | El sol avanza a saltos | 6 |
| P-65 | 2 | A mitad del segundo acto, tramos de 58 a 80 minutos sin nada nuevo | 3 |

## Pasos

| Paso | Qué | Cómo se sabe que está hecho |
|---|---|---|
| 0 | **Medir antes**: la auditoría de la respuesta de cada acción (aspecto 3) y la novata en los dos actos con el código de la Fase 18 (aspecto 4) | Los números en "Mediciones" |
| 1 | **El pozo de la reputación (P-01)**: cada cliente que se cansa quita menos; de noche, una reputación baja se recupera un poco; la misión del cuchillo antes que la de la reputación | Pruebas del balance y la novata sin caer a 0 |
| 2 | **El ritmo del primer acto (P-02, P-14)**: el local y la casa más baratos (y su premio), y metas chicas donde la novata pasa más de 30 minutos sin nada nuevo | La novata sin tramos de más de 30 minutos en el primer acto |
| 3 | **El ritmo del segundo acto (P-12, P-65)**: la flota y la exportadora más baratas, el final pide las 3 rutas y metas a mitad de cada etapa si hacen falta | La novata sin tramos de más de 30 minutos en el segundo acto |
| 4 | **La plaza (P-29)**: al comprar el permiso, un aviso; si la reputación baja 3 días seguidos allá, la sugerencia de volver al barrio | Pruebas |
| 5 | **El escamador en la banda (P-13)** | Prueba |
| 6 | **El sol continuo (P-64)** | Prueba |
| 7 | **La respuesta de cada acción (aspecto 3)**: lo que falte de sonido, partícula o animación | La auditoría en verde para todas las acciones |
| 8 | **Medir después** con la novata en los dos actos, los seis perfiles en la primera hora (para no romper la Fase 18) y la prueba de estrés; el jurado (sensación de juego, economía y ritmo, jugador nuevo); hasta 3 rondas | Las metas cumplidas o, si no, por qué |
| 9 | **Cierre**: este documento, `docs/beta/PROBLEMAS.md`, `docs/DECISIONES.md`, la hoja de ruta y `docs/ESTADO_AUTONOMO.md` | Subido a `fase-19` |

## Mediciones (todas simuladas: robots en las escenas de verdad)

### Aspecto 4: el ritmo de la novata (antes, Fase 17 y código de la Fase 18)

| Acto | Jugado | Tramos de más de 20 min | El más largo | Bloqueos por dinero |
|---|---|---|---|---|
| Primer acto (Fase 17, 120 días; no terminó el acto) | 22:59 h (día 120) | 6 (recontados) | 400 min (registro) · 183 min (robot) | Sí: reputación cerca de 0 y días sin plata para pescado (40 atascos vendiendo) |
| Segundo acto (Fase 17, 90 días en la finca) | 17:16 h (final el día 137) | 11 | 206 min (de la flota a la exportadora) | No |

Con el registro nuevo (que cuenta también la primera vez de cada evento, temporada y tipo de cliente), 120 días del
primer acto, la novata simulada (12 s por pescado, 20 % de cortes y precios mal):

| Vuelta | Tramos de más de 20 min | De más de 30 min (suman) | El más largo | Novedades | Atendidos / perdidos por día | Al día 120 |
|---|---|---|---|---|---|---|
| Antes (código de la Fase 18) | 9 | 6 (1.219 min) | 664 min | 26 | 6,6 / 3,4 | Reputación 0,00, $13; solo la primera mejora (día 41) |
| Primera vuelta (Pasos 1 a 6) | 10 | 9 (1.281 min) | 733 min | 26 | 7,1 / 4,9 | Reputación 0,66, $5; solo la primera mejora (día 39) |

**Por qué no alcanzó la primera vuelta**: la novata atiende a 1 cliente cada 50 a 60 s (12 s por cada movimiento, más ir
al mayorista y repetir 1 de cada 5 cortes). Con la paciencia de siempre (70 s) se le iba casi 1 de cada 3 clientes y la
reputación se quedaba en 1,5; la plaza pide 3,5 y el local 3. Nunca pasó de la primera mejora: de ahí los tramos de
horas sin nada nuevo. Bajar lo que quita cada cliente perdido (D-325) no bastaba, porque con más reputación llega más
gente y se vuelven a ir.

**Segunda vuelta (D-331)**: quien llega a una fila con gente adelante espera un 50 % más por persona. Prueba de 25 días
(misma semilla de perfil, días distintos por azar):

| Paciencia extra por persona en la fila | Atendidos / perdidos por día | Reputación al día 25 | Primera mejora | Plaza |
|---|---|---|---|---|
| 0 (como antes) | 7,6 / 5,1 | 0,93 | — | — |
| **0,5 (la elegida)** | **10,4 / 0,9** | **3,80** | **día 9** | **día 24** |
| 1,0 | 10,8 / 0,5 | 4,3 | día 4 | día 9 (demasiado fácil para quien se equivoca en 1 de cada 5) |

### Aspecto 4, primer acto: las tres vueltas (la novata simulada, 120 días)

| Vuelta | Tramos de más de 20 min | De más de 30 min (suman) | El más largo | Novedades | Atendidos / perdidos por día | Primera mejora | Plaza | Al día 120 |
|---|---|---|---|---|---|---|---|---|
| Antes (Fase 18) | 9 | 6 (1.219 min) | 664 min | 26 | 6,6 / 3,4 | día 41 | — | Reputación 0,00, $13 |
| 1 (D-325 a D-329) | 10 | 9 (1.281 min) | 733 min | 26 | 7,1 / 4,9 | día 39 | — | Reputación 0,66, $5 |
| 2 (D-331; cortada en el día 88) | 11 | 10 (863 min) | 302 min | 38 | 9,7 / 1,6 | día 17 | día 46 | (día 88) reputación 4,5, $254 |
| **3 (D-331 a D-334)** | **10** | **10 (1.166 min; sin el último, 9 y 599)** | **567 min** | **42** | **8,7 / 2,6** | **día 23** | **día 26** | **Reputación 4,5, $388** |

**La meta no se cumplió en tres vueltas** (todas las que permite el encargo), y esta es la mejor versión. Qué se ganó: la
novata ya no cae en el pozo de la reputación (de 0 a 4,5–5), saca la plaza el día 26 en vez de nunca, casi duplica lo
nuevo (26 → 42) y hasta la hora 9 los tramos largos son de 31 a 68 minutos en vez de horas. **Por qué no alcanza** (corregido con el jurado de economía, `docs/beta/jurado/fase19/economia.md`): la novata no
ahorra despacio, **no ahorra**. Toda la plata que juntó vino de los premios de las misiones; lo que deja vender es de
−$1 por día en el barrio, −$3,6 en la plaza (días 27 a 72) y $0 desde el día 72 (la plata queda plana 45 días). Atiende
unos 9 clientes por día con cerca de $1 de margen por pescado, bota 1 de cada 5 pescados (cortes mal) y pone 1 de cada 5
precios a ×0,6 o ×1,6 todo el día, y en la plaza pagaba $5 de permiso diario (en el barrio, $2). Desde la hora 13 solo
le quedaba juntar para el local ($300, más su reserva de $200) y pasó 9 horas sin nada nuevo. Bajar más los precios no
la ayuda (no ahorra) y acortaría el primer acto a todos; lo que queda es una opción para quien juega despacio
("Ritmo tranquilo", `docs/IDEAS_DESPUES.md`, que se vuelve a mirar en la Fase 22 con los aspectos de accesibilidad) y la
prueba con personas de `docs/PRUEBAS_JUGADORES.md` (una persona guarda las postas mal cortadas para el siguiente cliente
y aprende los precios: la novata simulada no). Lo que se cambió después del jurado está en D-340 (abajo).

### Aspecto 4, segundo acto: antes y después (la novata simulada, 90 días en la finca)

Misma novata (12 s por cada movimiento a mano, reserva ×2), desde la partida del día 56 con la finca recién comprada.
"Antes" es el código de la Fase 17; la primera vuelta tenía D-326 (flota y exportadora más baratas), y la tercera,
además, las metas de cajas (D-334) y el registro que cuenta las rutas. La segunda vuelta solo corrió el primer acto.

| Vuelta | Jugado | Tramos de más de 20 min | De más de 30 min (suman), sin contar lo que sigue al final | El más largo | Novedades | La flota | La exportadora | Rutas | El final |
|---|---|---|---|---|---|---|---|---|---|
| Antes (Fase 17) | 17:16 h (día 147) | 11 | 9 (832 min) | 206 min (de la flota a la exportadora) | 64 | 11:49 h | 15:15 h | — (no las pedía) | 16:46 h (día 137) |
| 1 (cortada en el día 122) | 12:28 h | 8 | 7 (504 min hasta el corte) | 106 min (y sigue) | 64 | 10:43 h (día 113) | — | — | no llegó al día 122 |
| **3** | **17:16 h (día 147)** | **13** | **9 (585 min)** | **133 min (de la ruta 2 a la 3)** | **81** | **8:48 h (día 103)** | **11:28 h (día 117)** | **días 118, 124 y 136** | **15:02 h (día 136)** |

**Qué se ganó**: hasta la hora 9 (línea 8, flota) los tramos son de 30 a 56 minutos en vez de 62 a 77; la exportadora
llega casi 4 horas antes; el tramo más largo baja de 206 a 133 minutos; las novedades suben de 64 a 81; ningún atasco,
ningún error. **La meta no se cumple**: al final quedan tres tramos de unas 2 horas (la exportadora, $9 M; la segunda
ruta, $6 M; la tercera, $9 M) en los que la novata solo junta plata. Ningún bloqueo por dinero: en la curva de la plata (un punto cada uno o dos días) lo
menos es $366, el día 60. Lo que sigue lo decide el jurado de economía (abajo).

### Para no romper la Fase 18 (aspectos 1 y 2), con el código de esta fase

| Medición | Fase 18 | Fase 19 |
|---|---|---|
| Primera venta de los seis perfiles (primera hora, 7 días) | de 0,6 a 2,2 min | de 0,5 a 1,3 min |
| Atascos de más de 2 min en la primera hora | novata 2, impaciente 2, los demás 0 | novata 2, impaciente 4, los demás 0 (con D-336; antes de D-336 el de simuladores tuvo 2 el día del matrimonio) |
| Prueba de estrés (60 días guardando, cerrando y abriendo) | igual las 60 veces, 0 errores | igual las 60 veces, 0 errores; memoria de 158 a 187 MB según el lugar |
| Llamadas de dibujo, finca llena (`tests/medir_finca`) | máximo 402 (del patio al galpón) | máximo 404 (las chispas nuevas viven menos de un segundo) |
| Llamadas de dibujo, calles | de 213 a 258 | las mismas piezas (solo partículas que duran un instante) |

Los atascos de la novata y del impaciente son del robot: los del impaciente pasan con la fila llena de clientes que él
mismo decidió no atender (deja ir a 1 de cada 4) y que ahora esperan más (D-331); los de la novata, mientras va y
vuelve del mayorista por un solo pescado.

## Lo hecho

### Pasos 1 a 6: el pozo de la reputación, el ritmo, la plaza, el escamador y el sol
- **El pozo de la reputación (P-01, D-325)**: un cliente que se cansa de esperar quita 0,05 (antes 0,10); de noche, una
  reputación bajo 2,5 recupera el 10 % de lo que le falta (desde 0 sube 0,25); la misión de la primera mejora ($30) va
  antes que la de llegar a 3 estrellas. "Cómo jugar" lo dice.
- **El ritmo (P-02, P-12, P-14, D-326)**: el primer local cuesta $300 (antes $400), la casa $1.000 (antes $1.200; su
  premio, $100), la flota $4 M (antes $6 M) y la exportadora $9 M (antes $15 M); el final pide además las tres rutas de
  exportación (la oficina y "Cómo jugar" lo dicen).
- **La plaza avisa (P-29, D-327)**: la primera vez en una calle con más gente que el barrio, una explicación; si la
  reputación baja tres días seguidos fuera del barrio, el resumen sugiere volver.
- **El escamador en la banda (P-13, D-328)**: en recibir, lavar y clasificar sirve la mejor de las dos herramientas.
- **El sol al amanecer (P-64, D-329)**: hasta las 7:15 se mueve de a un cuarto de minuto de juego.
- **La medición**: el registro de los perfiles cuenta ahora también la primera vez de cada evento, temporada y tipo de
  cliente (la definición de "algo nuevo" que propuso `docs/beta/perfiles/LEEME.md`). La línea base se volvió a correr
  con el registro nuevo para comparar igual.
- Pruebas: batería nueva `fase19`; todas las baterías juntas en una carpeta limpia, 3.925 OK y 0 fallos (antes de los
  Pasos 4 a 6, que tienen sus pruebas en verde en `fase19`).

### Paso 7: la respuesta de cada acción (aspecto 3, D-330)
**Antes** (un inventario del código hecho por un agente que no tocó el código, archivo por archivo):
- En la tabla del primer acto, cada paso terminado ya respondía con sonido, chispitas y un saltito del pescado; pero
  mientras se escamaba o cortaba el pescado no se movía (solo las manos, y solo en primera persona), y si se soltaba y
  se volvía a apretar, el primer golpe podía tardar hasta 0,35 s en sonar.
- En la finca, trabajar una estación a mano no sonaba ni soltaba nada; terminar la bandeja y empacar la caja solo
  sonaban ("place"); la enlatadora, la marinadora, la fileteadora y la sierra no tenían partícula al terminar; ninguna
  máquina se movía en ese momento; el camión pagaba sin partícula; la caneca no respondía más que con el golpe.

**Después**: una prueba nueva hace cada acción en la escena de verdad y mira en ese mismo cuadro el sonido, la partícula
y la animación. Las 25 acciones responden con las tres:

| Acción | Sonido | Partícula | Animación |
|---|---|---|---|
| Escamar, eviscerar, cortar en postas, filetear y empacar en la tabla (al trabajar y al terminar cada paso) | ✓ | ✓ | ✓ |
| Cobrar (la venta del pedido) | ✓ | ✓ | ✓ |
| Botar el pescado dañado | ✓ | ✓ | ✓ |
| Trabajar una estación a mano en la finca | ✓ | ✓ | ✓ |
| Terminar una bandeja a mano | ✓ | ✓ | ✓ |
| Empacar la caja | ✓ | ✓ | ✓ |
| Acertar el minijuego de la máquina | ✓ | ✓ | ✓ |
| Cada una de las 8 máquinas al terminar una bandeja | ✓ | ✓ | ✓ |
| Cobrar: el camión paga las cajas | ✓ | ✓ | ✓ |

**El jurado (simulado), tres rondas con agentes distintos**: 3 de 5, 3,5 y **4 de 5** (primer acto 4, segundo 4):
**la meta del aspecto 3 se cumple**. Entre rondas se arregló lo que pidieron (D-335 y D-337): el golpe que sonaba en cada
paso de física a más de 60 FPS, el sonido al ritmo de la mano (y sin correrse), la herramienta de cada estación de la
finca, un "terminado" distinto de cada golpe, la plata del HUD en el mismo cuadro del cobro, "menos movimiento" en los
saltos nuevos y la cifra del camión. Después de la ronda 3, también su N1: de eviscerar a filetear (el mismo cuchillo)
el golpe no vuelve a empezar. Quedan detalles de gravedad baja (en `docs/beta/jurado/fase19/sensacion_ronda3.md`); el
más útil para otra fase: la herramienta de capturas trabaja una vez por cuadro a 30 FPS y exagera las chispas de la
finca. Dos de las comprobaciones nuevas de la ronda 3 repiten la regla del sonido en la prueba en vez de llamar a la
tabla: miden la regla, no la tabla entera.

### Paso 8: medir después y arreglar (vueltas 2 y 3)
- **Segunda vuelta (D-331)**: la paciencia según la fila (arriba, en "Mediciones"). Con ella, la novata (120 días, cortada
  en el día 88 para pasar a la tercera vuelta) llegó a reputación 4 a 5 y sacó la plaza el día 46, pero siguió con 10
  tramos de más de 30 minutos (el más largo, 302): gana unos $8 por día (cerca de $1 por pescado en el barrio) y todo
  lo nuevo del primer acto llegaba junto o se compraba con plata.
- **Tercera vuelta**:
  - D-332: un precio caro baja la reputación solo con los 3 primeros clientes de cada pescado en el día, y con el
    tercero sale un aviso con el precio de siempre (había días con 43 "¡qué caro!" y −0,86 de reputación).
  - D-333: los tipos de cliente llegan de a uno en los primeros días (antes, los seis en el primer minuto).
  - D-334: 17 metas chicas al final de la lista de cada acto (una escalera de ventas en el primer acto y cajas a mitad
    de cada etapa en el segundo); el registro cuenta además cada ruta de exportación.
  - El simulador de la finca no compraba las rutas aunque le alcanzara (un error de esta fase); ahora las compra los
    días 66, 72 y 79 y llega al final el 79 (la meta de D-297: del 75 al 80).
- **El jurado de sensación, ronda 1: 3 de 5** (primer acto 3,5; segundo 3). Lo más grave: a más de 60 FPS cada paso de
  física parecía un clic nuevo (el golpe sonaba 20 veces por segundo). Arreglado con lo demás que pidió (D-335); las
  pruebas de 60 FPS fallan sin el arreglo y pasan con él.
- Pruebas: todas las baterías en una carpeta limpia, 4.038 OK y 0 fallos.

### El jurado de economía y ritmo (D-340)
**3 de 5** (primer acto 2,5, segundo 3,5; en la Fase 17, 2 y 3). Informe: `docs/beta/jurado/fase19/economia.md`. Lo que
encontró y se hizo:
- La novata del primer acto **no ahorra**: se corrigió el diagnóstico (arriba) y la idea "Ritmo tranquilo".
- La plaza le dejaba menos que el barrio: el permiso diario baja de $5 a $3.
- La escalera de ventas paga ×1,5 ($400 en total) y la meta de 750 pescados pasa a 650.
- En el segundo acto, las metas de cajas se corren a la mitad de los tramos (4.000, 11.500 y 24.000), tres metas nuevas
  con lo que ya se ve en el fiordo (cuatro jaulas, tres barcos y la flota completa) y las rutas suben ×1,25 ($4 M, $5 M
  y $6,25 M). El jurado pidió las tres al mismo precio, pero con eso el jugador rápido simulado terminaba el día 72 de la
  finca (la meta de D-297 es del 75 al 80); con ×1,25 termina el 74 (antes el 79).
- Lo que el jurado dijo que no se toque se dejó igual (la paciencia según la fila, el precio de la flota y la
  exportadora, el final con las tres rutas, el local y la casa).

Como las tres vueltas del aspecto 4 ya se usaron, el efecto de D-340 se comprueba con una corrida de regresión (la
novata en los dos actos y el jugador de simuladores 60 días en el primero). Sus números se anotan en "Regresión
después de D-340" cuando termine.

### Regresión después de D-340
Tres robots (simulados) con el código de D-340: la novata en los dos actos y el jugador de simuladores 60 días en el
primero. Registros: `docs/beta/perfiles/fase19/*_d340.md`. Ningún error ni aviso del motor en ninguno.

| Corrida | Lo nuevo | Tramos de más de 30 min (suman) | El más largo | Comparado con la tercera vuelta |
|---|---|---|---|---|
| Novata, primer acto (120 días) | 45 novedades; plaza el día 14, local el 56 y renovado el 58 | 10 (1.119 min; sin el último, 9 y 664) | 455 min (al final) | Plaza 12 días antes, el local por primera vez; hasta la hora 10:30 los tramos son de 21 a 113 min. Peor al final (abajo) |
| Novata, segundo acto (90 días en la finca) | 84 novedades; flota el día 103, exportadora el 116, rutas los días 116, 119 y 126 | 8 antes del final (406 min) | 116 min (de las jaulas a la exportadora) | El final llega el día 126 (antes, el 136) y a las 13:08 h (antes, 15:02); el tramo más largo baja de 133 a 116 min; 0 atascos |
| Simuladores, primer acto (60 días) | 90 novedades; plaza el día 3, local el 10, pescadería el 16, casa el 30 | — | — | Sin cambios de fondo; 5 atascos con 2 o 3 en la fila (atendiendo) |

**Lo que quedó peor**: la novata compró el local el día 56 (con D-340 juntó los $300 por fin) y luego gastó lo que tenía
en muebles, guardando solo la reserva del robot (unos $80). Desde el día 61 su plata quedó entre $0 y $90, se quedó varios
días sin pescado para vender, la reputación bajó de 4,8 a 1,4 y tuvo 37 atascos (antes, 13). La causa tiene dos partes:
una regla del robot (gasta en muebles sin mirar cuánto le queda para comprar pescado) y una espiral del juego (con poca
plata se compra poco pescado, se atiende a pocos y se gana menos; el préstamo de rescate solo llega si no queda ningún
pescado y la plata no alcanza ni para el más barato). No se revierte D-340, porque lo que cambió (local por primera
vez, plaza 12 días antes, segundo acto más corto) es lo que se buscaba; la espiral queda anotada como **P-79** para la
Fase 22 (paso al segundo acto y economía de quien juega despacio), con el arreglo del robot.

## Pendiente
- P-79: la espiral de la poca plata después de comprar muebles (Fase 22).
- Para otras fases: "Ritmo tranquilo" y la prueba con personas (Fase 22); el robot del segundo acto que ahorre para la
  ruta siguiente como el simulador (regresión de la Fase 23).
