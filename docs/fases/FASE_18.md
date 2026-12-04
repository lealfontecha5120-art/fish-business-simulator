# Fase 18: la primera hora y la estabilidad (aspectos 1 y 2)

> Segunda fase del modo autónomo. Rama `fase-18`, que sale de `fase-17`. Toma de `docs/beta/PROBLEMAS.md` los
> problemas de la primera hora y de la estabilidad, de más puntos a menos. Las reglas de siempre: pruebas en verde con
> pruebas nuevas para lo nuevo, todas las vistas bajo 450 llamadas de dibujo, las partidas de las Fases 10 a 16 cargan,
> textos en español e inglés, contenido congelado (lo nuevo va a `docs/IDEAS_DESPUES.md`). Todo lo que se mide con
> "jugadores" es **simulado** (robots con perfiles y un jurado de agentes).

## Resumen para el dueño

**Estado: cerrada ✅.** Esta fase arregló lo que hacía que un jugador nuevo se trabara en su primera hora y lo que podía
dejar una partida sin salida:
- **La plata nunca queda negativa sin salida.** Los gastos del día y las multas cobran como mucho hasta $0 (lo que falta
  se perdona y se avisa). Si se queda sin plata y sin pescado, un vecino le presta (de noche o a media jornada) y se le
  devuelve solo, con la mitad de lo que gane cada día; la deuda se ve arriba a la derecha y en el resumen. En la
  pescadería, el empleado al que no se le puede pagar ese día no viene.
- **El primer día es tranquilo**: sin lluvia y sin ladrón ni inspector hasta la primera venta.
- **El juego explica la reputación**: el resumen dice qué la bajó y qué hacer, y "Cómo jugar" tiene una sección nueva.
- **Los avisos se alcanzan a leer** (duran según su largo, y hay una opción para alargarlos al doble).
- **Se ve cuál pescado pide el cliente** (borde dorado), y el mayorista sugiere qué comprar el primer día.
- En inglés, la guía ya no llama "board" a dos cosas distintas.

**Cómo se midió (todo SIMULADO, sin personas):** seis robots con perfiles de jugador jugaron la primera hora en las
escenas de verdad, una prueba de estrés jugó 60 días guardando y abriendo la partida cada noche, y dos revisores
(agentes que no hicieron el trabajo) revisaron en tres rondas.
- Los seis venden su primer pescado antes de 2,3 minutos (meta: 5). Cuatro no se atascan nunca; los otros dos se
  atascan 2 veces cada uno, por cosas del robot que en el juego no pasan (ver la tabla).
- 60 días guardando y abriendo cada noche: la partida queda igual las 60 veces, sin errores ni memoria que crezca sin
  parar. La prueba encontró un error pequeño del guardado (una partida guardada antes de la primera mejora no quedaba
  idéntica al abrirla) y quedó arreglado.
- El jurado subió sus notas: entender la primera hora 4 → 4,5 de 5; inglés 3,5 → 4; economía 3 → 3,5.

**Qué queda para otras fases**: el pozo de la reputación para quien atiende lento (Fase 19), releer los avisos y otros
detalles de pantalla (Fase 21), y detalles de accesibilidad e inglés (Fase 22). Todo está en `docs/beta/PROBLEMAS.md`.

**Qué tiene que hacer usted ahora**: nada.

## Las metas (de la sección 5 del encargo)

| # | Aspecto | Meta | Cómo se mide |
|---|---|---|---|
| 1 | Primera hora | Los 6 perfiles venden su primer pescado sin ayuda antes de 5 minutos; ninguno queda atascado más de 2 minutos en la primera hora | Los seis perfiles en `tests/bot_campaign.tscn` durante la primera hora de juego (unos 6 días), con su registro |
| 2 | Estabilidad y rendimiento | Cero errores y cero partidas dañadas en 60 días de prueba de estrés guardando y cargando cada noche; todas las vistas bajo 450 llamadas de dibujo; memoria estable | `tests/bot_campaign.tscn` en modo `estres` (60 días; guarda, abre y compara cada noche) y `tests/bot_tycoon.tscn` (60 días en la finca; también guarda, abre y compara); la Prueba de rendimiento y `tests/medir_finca.tscn` |

## Los problemas que toma (de `docs/beta/PROBLEMAS.md`)

| ID | Pts | Problema | Paso |
|---|---|---|---|
| P-05 | 9 | En inglés, "board" nombra la pizarra de precios y la tabla de cortar en la guía del primer día | 3 |
| P-07 | 6 | La plata queda negativa y sin salida | 1 |
| P-08 | 6 | El juego no dice por qué baja la reputación ni qué hacer | 4 |
| P-09 | 6 | Atascos de más de 2 minutos en la primera hora | 0 y 8 (medir), con los demás arreglos |
| P-10 | 6 | Los avisos no alcanzan a leerse | 5 |
| P-11 | 6 | No se sabe cuál pescado de la carretilla pide el cliente | 6 |
| P-28 | 4 | El ladrón o el inspector llegan el primer día, en plena guía | 2 |
| P-37 | 3 | "Paso 5 de 5" no dice cuál es | 7 |
| P-38 | 3 | Reputación, energía y ánimo sin explicación al empezar | 7 |
| P-39 | 3 | El primer día el mayorista no sugiere qué comprar | 7 |
| P-49 | 2 | La copia `.bak` casi siempre es de la misma noche | 1 |

## Pasos

| Paso | Qué | Cómo se sabe que está hecho |
|---|---|---|
| 0 | **Medir antes**: los seis perfiles en su primera hora (primera venta, atascos y dónde); la prueba de estrés de 60 días (errores, partidas, memoria por día); las llamadas de dibujo de todas las vistas | Los números en "Mediciones de antes" |
| 1 | **La plata nunca queda negativa sin salida** (P-07) y **la copia de respaldo es de la noche anterior** (P-49) | Pruebas: con $0 y sin pescado siempre hay cómo seguir; los cobros del día no dejan la plata bajo cero; la `.bak` es del día anterior |
| 2 | **Sin ladrón ni inspector el primer día** (P-28) | Prueba: el día 1 no trae eventos de la calle |
| 3 | **Inglés de la guía**: "price board" y "cutting board" (P-05) | Prueba: ningún texto en inglés dice "board" solo |
| 4 | **Por qué cambia la reputación** (P-08): el resumen dice cuánto bajó por los clientes cansados y por "muy caro", con un consejo; cuando la reputación frena una compra, dice cómo subirla | Pruebas del resumen |
| 5 | **Avisos que se alcanzan a leer** (P-10): la duración sale del largo del texto | Prueba: ningún aviso pide más de unas 14 letras por segundo |
| 6 | **Cuál pescado pide el cliente** (P-11): en la carretilla se marca el pescado que sirve para el pedido de quien está primero | Prueba con un pedido y la carretilla |
| 7 | **Detalles de la primera hora** (P-37, P-38, P-39) | Textos en los dos idiomas y pruebas |
| 8 | **Medir después** con los mismos perfiles, la prueba de estrés y el dibujo; el jurado (jugador nuevo, accesibilidad, traductor de inglés y economía) revisa los arreglos; hasta 3 rondas | Las metas cumplidas o, si no, por qué |
| 9 | **Cierre**: este documento, `docs/beta/PROBLEMAS.md` (estado de cada problema), `docs/DECISIONES.md`, la hoja de ruta y `docs/ESTADO_AUTONOMO.md` | Subido a `fase-18` |

## Mediciones (todas simuladas: robots en las escenas de verdad)

### Aspecto 1: la primera hora (los seis perfiles, primera hora de juego)
"Atascos" = más de 2 minutos sin vender, comprar, avanzar ni ganar plata mientras se trabaja en la calle.

Cada casilla: minuto de la primera venta · atascos de más de 2 minutos.

| Perfil | Antes (Fase 17) | 2.ª vuelta | Después del jurado (ronda 1) | **Final (después de la ronda 3)** |
|---|---|---|---|---|
| Novata casual | 1,3 · 1 | 0,8 · 3 | 0,8 · 1 | **0,8 · 2** (sin nadie en la fila, con precios puestos mal a propósito) |
| Jugador de simuladores | 0,6 · 0 | 0,5 · 1 | 0,6 · 0 | **0,6 · 0** |
| Impaciente | 0,5 · 3 | 2,2 · 3 | 2,2 · 3 | **2,2 · 2** (los dos, atendiendo: cortes mal hechos del robot) |
| Solo mando | 0,6 · 0 | 0,7 · 0 | 0,7 · 0 | **0,7 · 0** |
| Steam Deck | 0,6 · 0 | 0,7 · 0 | 0,7 · 0 | **0,7 · 0** |
| Completista | 0,6 · 0 | 0,6 · 0 | 0,6 · 0 | **0,6 · 0** |

"Antes" sale de las corridas largas de la Fase 17 (las mismas semillas; con el azar, cada corrida cambia un poco). La
primera vuelta de arreglos subió los ratos sin nadie en la fila y la segunda los quitó con pescado en la carretilla.
Después de los arreglos del jurado (ronda 1) se midió dos veces: en la primera, la impaciente tuvo 10 atascos, casi
todos con pescado dañado y $1,60 a media mañana, sin nada que hacer hasta las 14:00 (un atasco de verdad: de ahí salió
el préstamo del vecino durante el día).

**La meta de la primera venta (antes de 5 minutos) se cumple en los seis. "Ningún atasco de más de 2 minutos" se cumple
en cuatro**; en los otros dos, los 4 atascos que quedan no son del juego: 2 son del robot que simula "cortes mal hechos"
botando el pescado (en el juego no pasa: la tabla hace solo los pasos del pedido) y 2 son de la novata con los precios
que el perfil pone mal a propósito (20 % de errores), justo después del aviso "A ese cliente le pareció caro… baje un
poco el precio en la pizarra", que el robot no sigue durante el día. La novata casi no tiene novedades después del día 2:
es el pozo de la reputación y el ritmo (P-01 y P-02), que toma la Fase 19.

### Aspecto 2: estabilidad y rendimiento
| Medida | Antes (Fase 17) | Después (Fase 18) | Meta |
|---|---|---|---|
| Prueba de estrés del primer acto: 60 días, cada noche guarda, abre la partida en un juego nuevo y compara | Igual las 60 veces · 0 errores del motor · 0 nodos huérfanos | Igual las 60 veces · 0 errores · 0 huérfanos (con el código final; una corrida intermedia encontró una diferencia, el contador de mejoras de una partida guardada antes de la primera mejora, que quedó arreglada con su prueba) | Cero errores y cero partidas dañadas ✅ |
| Memoria por lugar (del primer día al último en ese lugar) | Plaza 174,7 → 187,2 MB (días 3 a 57); pescadería 145,8 → 153,0; Floridablanca 159,1 → 172,1 | Plaza 180,1 → 184,3; pescadería 148,3 → 154,7; Floridablanca 153,5 → 165,6; Girón 182,6 → 177,4 | Estable ✅ (sube un poco con el progreso, más muebles y gente; sin nodos perdidos y sin crecer sin parar) |
| Segundo acto: el robot guarda, abre y compara la finca cada noche | (las corridas de los seis perfiles del segundo acto, Fase 17) | (las mismas) | Ver `docs/beta/perfiles/` |
| Llamadas de dibujo, calles (Prueba de rendimiento, 30 personas, calidad media) | Barrio 251 · plaza 258 · Girón 232 · Floridablanca 224 · Noruega 213 | Igual (la Fase 18 no agrega piezas: el borde dorado es la misma malla) | Bajo 450 ✅ |
| Llamadas de dibujo, finca llena (`tests/medir_finca`) | Galpón 234 · nave 167 · planta 386 · complejo 249 · patio 385 · del patio al galpón 402 · desde afuera 390 · muelle 84 · exportadora 83 · desde arriba 358 | Igual | Bajo 450 ✅ (la más alta, 402) |

Los FPS de este servidor (sin tarjeta de video) no dicen nada del juego real; se miden en el PC del dueño con
`tools/medir_mi_pc.bat` (Fase 20).

## Lo hecho

### Pasos 1 a 7: los arreglos de la primera hora y la plata
- **La plata nunca queda negativa sin salida (P-07, D-316)**: el permiso, los servicios, los sueldos, los operarios y
  las multas cobran como mucho hasta dejar $0; lo que falta se perdona y se avisa en la mañana ("No le alcanzó la plata
  para los gastos de hoy…"). El préstamo del vecino cuenta solo el pescado que se puede vender, mira la pescadería
  cuando se trabaja ahí y suma los gastos de mañana. Si mañana trabaja en su pescadería con empleados y no le alcanza,
  el resumen de la noche lo avisa. Las compras siguen pidiendo tener la plata.
- **La copia de respaldo** queda como estaba (D-317: la de la misma noche pierde menos).
- **Sin eventos el día 1 (P-28, D-318).**
- **Inglés (P-05)**: "price board", "cutting board", "task board" y "line board" en los 25 textos que decían "board"
  solo (la guía del primer día, los avisos, "Cómo jugar" y la finca). Una prueba revisa que no quede ninguno.
- **Por qué bajó la reputación (P-08, D-321)**: el resumen dice lo que más la bajó y qué hacer; si la próxima misión
  pide más reputación, cómo subirla.
- **Avisos legibles (P-10, D-319)**: 1,5 s más unas 14 letras por segundo; la opción "Tiempo de lectura de los avisos"
  (Accesibilidad, 100 a 200 %).
- **El pescado que pide el cliente (P-11, D-320)**: borde dorado en los pescados de la carretilla que sirven para el
  pedido de quien está primero.
- **Detalles (P-37 a P-39)**: "Primer día · paso 5 de 5: siga vendiendo hasta las 14:00"; el día 2, qué son la
  reputación, la energía y el ánimo; el primer día, el mayorista sugiere qué comprar.
- Pruebas: batería nueva `fase18` (52 revisiones); todas las baterías juntas, **3.835 OK y 0 fallos** (antes 3.783).
  Una prueba vieja de la Fase 9 pedía la influenciadora el día 1: ahora lo hace el día 2.

### Paso 8: el jurado (ronda 1, SIMULADO) y la segunda ronda de arreglos
Dos revisores que no hicieron el trabajo (agentes, no personas) miraron las capturas de lo nuevo
(`tests/capturar_fase18`), los registros de los seis perfiles después de los arreglos, los textos y el código:

| Revisor | Notas | Lo más grave |
|---|---|---|
| Jugador nuevo y accesibilidad | Entiende qué hacer en la primera hora: **4/5** · accesibilidad de lo nuevo: **4/5** | Si se atiende lento, la reputación sigue cayendo (ahora solo se explica por qué): es P-01, de la Fase 19 |
| Inglés y economía | Inglés de lo nuevo: **3,5/5** · economía de los arreglos: **3/5** | Con $0 los sueldos se perdonaban y los empleados trabajaban igual; "1 customers" en el resumen |

Entre los dos, 31 problemas (3 altos, 8 medios, 20 bajos). **La segunda ronda de arreglos (D-323)** cierra 23 (los otros 8 van a sus fases):
- **El empleado al que no se le puede pagar no viene ese día** (se avisa en la mañana); antes el sueldo se perdonaba y
  trabajaba igual. Si hay menos de 5 pescados para vender, primero se guarda lo de tres pescados baratos.
- **El préstamo del vecino** suma el permiso o los servicios de mañana (en Noruega el permiso de $20 se lo comía) y
  **se devuelve solo con la mitad de cada venta**; la deuda se guarda en la partida (las de antes cargan sin deuda) y el
  resumen dice cuánto se devolvió y cuánto falta. Ya no es un regalo de todas las noches.
- Los sueldos de la finca se cobran completos, como antes (la finca nunca se atasca).
- La multa dice lo que se cobró de verdad y si el resto se perdonó.
- El primer día no llueve, y no llegan eventos de la calle hasta la primera venta.
- La razón de la reputación sale solo si esa causa explica al menos la mitad de lo que bajó, dice cuántos fueron sin
  "1 clientes" ni "(−0.60)", y el consejo de ir a La Esperanza solo sale en la calle de otra zona de Colombia; con la
  misión de llegar a 3 estrellas también dice cómo subirla.
- El borde dorado solo marca el pescado de la calidad que acepta quien pide; el comprador que llega tras un minuto
  sin nadie pide algo que hay y acepta el precio, y no llega si solo hay pescado dañado.
- La sugerencia del mayorista va en su propio renglón (ya no la borra la primera compra) y sale solo con la carretilla
  vacía.
- **El préstamo del vecino también durante el día** (lo mostró la medición de después de estos arreglos: la impaciente
  se quedaba con pescado dañado y $1,60 a media mañana, sin nada que hacer hasta las 14:00): si no queda pescado que
  vender y la plata no alcanza ni para el más barato, el vecino presta en ese momento (una vez por día, con al menos
  una hora por delante) y se le devuelve igual, con la mitad de cada venta.
- Textos: las cuatro razones, el aviso de poca plata, el del préstamo, la explicación del día 2 (ya no habla de una
  casa que no tiene), la sugerencia del mayorista en inglés, "Message duration", el aviso de "no tiene ese pescado"
  (ya no suena a regaño) y "Cómo jugar", que ahora dice qué sube y qué baja la reputación.

Lo que no se arregla aquí va a `docs/beta/PROBLEMAS.md` con su fase: el pozo de la reputación para quien atiende lento
(P-01, Fase 19), releer los avisos (P-73, Fase 21), los avisos que tapan los globos (P-74, Fase 21), la marca dorada
por color y no por luz (P-75, Fase 22), el riel del deslizador nuevo (P-76, Fase 21), el aviso de poca plata que se
pierde (P-77, Fase 21), la pizarra que dice "caro" solo con el color (P-27, Fase 22) y los detalles de inglés de
líneas viejas (P-26, Fase 22).

### Paso 8: el jurado, ronda 2 (SIMULADO), y la ronda 3 de arreglos (la última)
Los mismos dos papeles revisaron la ronda 2 con el código, las capturas nuevas (`tests/capturar_fase18`) y los registros
de los seis perfiles:

| Revisor | Notas (ronda 1 → ronda 2) | Sus problemas de la ronda 1 | Nuevos |
|---|---|---|---|
| Jugador nuevo y accesibilidad | Entiende la primera hora: 4 → **4,5/5** · accesibilidad de lo nuevo: 4 → **4/5** | 5 arreglados, 4 en parte, 6 siguen (ya tienen fase), ninguno peor | 9 (0 altos, 3 medios) |
| Inglés y economía | Inglés: 3,5 → **4/5** · economía: 3 → **3,5/5** | 12 arreglados, 3 en parte, 1 sigue (Fase 22), ninguno peor | 10 (0 altos, 3 medios) |

Los dos pidieron una ronda 3 corta, sobre todo por el préstamo con deuda, que es mecánica nueva de esta fase. **La ronda
3 (D-324)**:
- **La deuda se paga en la noche, con la mitad de la ganancia del día** (un día en pérdida no paga nada). Antes era la
  mitad de cada venta, y con el pescado barato eso era más de lo que dejaba la venta.
- **La deuda se ve**: arriba a la derecha mientras se debe y, en el resumen, justo antes del dinero total (el préstamo de
  hoy, lo devuelto o "¡Ya le pagó todo!", o lo que se debe), para que las cuentas cuadren.
- **En la pescadería**: se paga primero al ayudante, después al domiciliario y al final al aseador; la mañana después de
  un préstamo, los $20 quedan para pescado; el aviso de la noche dice la cifra que de verdad cuenta en la mañana y cuenta
  solo los pescados que seguirán vendibles; quien faltó sale en "Empleados" y en el resumen, en singular o en plural.
- En la calle de otra zona (por ejemplo Noruega), si la plata no alcanza para el permiso y algo de pescado, el resumen
  sugiere trabajar en La Esperanza.
- El comprador que llega tras un minuto sin nadie es un vecino habitual (antes podía ser un exigente que no encontraba
  pescado fresco).
- La multa dice la cifra completa y, dentro del mismo texto, lo que se pagó y que el resto se perdonó.
- "Cómo jugar" tiene una sección nueva, **"La reputación y la plata"**, y "Atender clientes" dice qué es el pescado que
  brilla dorado. Textos en los dos idiomas: la sugerencia del mayorista ("son los que menos cuestan por pescado"),
  "Stayed home today (…): %s" en lista, los domicilios "cancelados por llegar tarde", "carry one more kind of fish".

Lo que no se arregla aquí queda con su fase en `docs/beta/PROBLEMAS.md` (P-73 a P-78).

## Lo que queda (con su fase, en `docs/beta/PROBLEMAS.md`)
- **P-01** (Fase 19): quien atiende lento sigue perdiendo reputación; la Fase 18 solo explica por qué.
- **P-09**: los atascos que quedan en las mediciones son del robot, no del juego (cortes mal hechos que botan el pescado
  y precios mal puestos que el robot no corrige en el día).
- **P-73, P-74, P-76 y P-77** (Fase 21): releer los avisos, los avisos que tapan los globos, el riel del deslizador
  nuevo y el aviso de poca plata sin color.
- **P-75 y P-78** (Fase 22): la marca dorada por luz y no solo por color, y las causas de la reputación que el resumen
  todavía no dice (la inspección y las reseñas).

## Cierre
- Pruebas: batería `fase18` (1.635 revisiones) y todas las baterías juntas en una carpeta limpia, **3.917 OK y 0
  fallos**. Las 21 partidas guardadas de las Fases 10 a 16 cargan con su día y su plata (la prueba de la Fase 17 sigue en
  verde); el campo nuevo `loan_debt` es opcional y las partidas de antes cargan sin deuda.
- Llamadas de dibujo: sin piezas nuevas en el mundo (el renglón de la deuda es de la interfaz); todas las vistas bajo
  450 (la más alta, 402 en la finca).
- Decisiones: D-315 a D-321, D-323 y D-324 (D-322 es de la Fase 16).
