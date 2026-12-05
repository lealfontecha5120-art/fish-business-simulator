# Fase 22: el paso al segundo acto, la variedad, los idiomas y la accesibilidad (aspectos 8, 9 y 10)

> Sexta fase del modo autónomo. Rama `fase-22`, que sale de `fase-21` (D-370: empieza mientras las Fases 20 y 21
> esperan a sus últimos robots y al agente de la tienda; trae lo que les falte cuando cierren). Toma de
> `docs/beta/PROBLEMAS.md` lo marcado para la Fase 22 (P-06, P-23 a P-27, P-35, P-36, P-45, P-46, P-57 a P-63, P-69 a
> P-71, P-75, P-78 y P-79). Las reglas de siempre: pruebas en verde con pruebas nuevas para lo nuevo, todas las vistas
> bajo 450 llamadas de dibujo, las partidas de las Fases 10 a 16 cargan, textos en español e inglés, solo licencias
> CC0, CC-BY u OFL, contenido congelado. Todo lo que se mide con "jugadores" o "jurado" es **simulado** (robots y
> agentes que no hicieron el trabajo).

## Resumen para el dueño

**Estado: cerrada.** Los tres aspectos de la fase **cumplen su meta** con los sustitutos (todo lo medido es simulado:
robots y agentes que no hicieron el trabajo).

Qué cambió para el jugador:
- **Llegar a Noruega se entiende**: la oferta de la finca sale en su propia tarjeta dorada en el resumen, y la primera
  caja sale en segundos (el jugador nuevo simulado le da 4 de 5 a la llegada).
- **Cada día es distinto**: cada noche el mayorista avisa qué cliente va a llegar más al otro día ("Se corrió la voz:
  hoy llegan más clientes como este…"). En 40 días del jugador de simuladores, ningún día fue igual al anterior (antes,
  10) y todas las semanas trajeron algo nuevo.
- **El inglés está revisado**: unos 160 textos corregidos con un glosario (un nombre para cada cosa: "the plant",
  "pens"…); el traductor nativo simulado ya no encuentra errores graves.
- **Más opciones de accesibilidad, probadas**: subtítulos (se ofrecen al empezar), la pizarra de precios dice con
  palabras si un precio es justo o caro (no solo con color), mirar con el teclado, correr con un toque, el tamaño de la
  mira, menos movimiento, brillo, ayuda en las reparaciones y la marca dorada más visible.
- **Menos sustos con la plata**: el resumen dice qué bajó la reputación, el préstamo del vecino llega también cuando
  quedan pocos pescados, y el modo construir pregunta antes de gastar la plata del pescado del día.

**Qué tiene que hacer usted ahora**: nada.

## La meta (sección 5 del encargo)

| # | Aspecto | Meta | Cómo se mide aquí |
|---|---|---|---|
| 8 | Paso al segundo acto | La Novata casual entiende la finca y saca su primera caja antes de 5 minutos | El robot con el perfil de la novata en la finca (`tests/bot_tycoon.tscn`, primera caja y atascos) y el jurado "jugador nuevo" con las capturas de la llegada a la finca |
| 9 | Variedad | En 40 días del Jugador de simuladores, ningún día repite los eventos y clientes del anterior y cada semana trae algo distinto | El registro de los perfiles con lo que pasó cada día (eventos, temporada, clima, tipos de cliente especiales); un día "repite" si todo eso es igual al anterior; una semana "trae algo" si tiene una primera vez |
| 10 | Idiomas y accesibilidad | El traductor nativo no encuentra errores graves en inglés; daltonismo, tamaño de texto y subtítulos completos y probados | El jurado (traductor de inglés y experto en accesibilidad) con capturas y la tabla de textos; pruebas automáticas de cada opción |

## Los problemas que toma

| Grupo | Problemas |
|---|---|
| El inglés | P-23 ("farm"), P-24 (plurales), P-25 (la ñapa), P-26 (los 25 medios del traductor), P-36 (la flota), P-46 (los detalles) |
| Accesibilidad | P-06 (el minijuego de las reparaciones), P-27 (la pizarra solo con color), P-35 (mirar con el teclado), P-45 (la mira), P-57 (correr alternando), P-58 (el mueble que no cabe), P-59 ("menos movimiento"), P-60 (subtítulos), P-61 (brillo), P-63 (palabras colombianas), P-69 (el mando), P-70 (prueba del reloj), P-75 (la marca dorada) |
| El paso al segundo acto | P-62 (la oferta de la finca), P-71 (las compras de la primera hora en la finca) |
| Ritmo y plata | P-78 (el resumen y la reputación), P-79 (la espiral de la poca plata) |

## Pasos

| Paso | Qué | Cómo se sabe que está hecho |
|---|---|---|
| 0 | **Medir antes**: la novata en la finca (primera caja, atascos); 40 días del jugador de simuladores con lo de cada día; el traductor y el experto en accesibilidad sobre lo que hay | Los números en "Mediciones" |
| 1 | **El inglés** (P-23 a P-26, P-36, P-46): el glosario aplicado en toda la tabla, plurales que no dependen del número | El traductor (simulado) sin errores graves |
| 2 | **Accesibilidad** (P-06, P-27, P-35, P-45, P-57 a P-61, P-63, P-69, P-70, P-75) | Pruebas de cada opción; el experto (simulado) |
| 3 | **El paso al segundo acto** (P-62, P-71 y lo que muestre la medición) | La novata saca su primera caja antes de 5 minutos |
| 4 | **La variedad** (lo que muestre la medición; P-78, P-79) | Ningún día igual al anterior en 40 días; cada semana con algo nuevo |
| 5 | **Medir después y jurado** (hasta 3 rondas) | Las metas o, si no, la mejor versión y por qué |
| 6 | **Cierre**: este documento, `PROBLEMAS.md`, `DECISIONES.md`, la hoja de ruta y `ESTADO_AUTONOMO.md` | Subido a `fase-22` |

## Mediciones (todas simuladas)

| # | Medida | Antes | Después | Meta |
|---|---|---|---|---|
| 8 | Primera caja de la novata al llegar a la finca (robot, `docs/beta/perfiles/fase19/novata_acto2*.md`) | 6 a 7 s de juego | igual (no se tocó la banda) | Antes de 5 minutos ✅ |
| 8 | Jugador nuevo (jurado) con las capturas de la llegada a la finca | — | **4 / 5**: la oferta, la compra y el primer objetivo se entienden; la primera caja sale rápido | Entiende la finca ✅ |
| 9 | Días iguales al anterior en 40 días del jugador de simuladores (mismo lugar, eventos y tipos de cliente) | 10 de 39 | **0 de 39** (5 si no se cuenta el cliente del día) | 0 ✅ |
| 9 | Semanas sin nada nuevo | 0 | **0** | 0 ✅ |
| 10 | Traductor nativo de inglés (jurado) | 4,5 / 5 con 2 altos y 16 medios (ronda 1) | **4,5 / 5 con 0 altos** y 1 medio, arreglado (ronda 2) | Sin errores graves ✅ |
| 10 | Experto en accesibilidad (jurado) | 3,5 / 5; tamaño del texto "no" (ronda 1) | **4 / 5**; daltonismo, tamaño del texto y subtítulos: completos y probados (ronda 2) | Completos y probados ✅ |

Los registros: `docs/beta/perfiles/fase22/simuladores_40dias_antes.md` y `..._despues.md`; el jurado, en
`docs/beta/jurado/fase22/`.

**Sobre la variedad**: el "cliente del día" (D-393) es un cambio de verdad en el juego (sale en las noticias y ese tipo
de cliente llega 2,5 veces más), por eso cuenta para decir si un día se parece al anterior. Sin contarlo, 5 de 39 días
tienen el mismo lugar, los mismos eventos y los mismos tipos de cliente que el anterior (antes, 10): la mitad.

**Lo que el jugador nuevo vio y no era del juego**: sus dos problemas medios (la misión "Contrate su primer operario"
con 4 operarios trabajando, y la oficina diciendo que ya no hay pescaderías después de prometer la remesa) salían de la
herramienta de capturas, que usa la prueba rápida y pone operarios sin pasar por la misión. En una partida de verdad la
misión cuenta al contratar y la remesa llega cada noche al resumen (pruebas de `tests/fase13_tests.gd`). El tercero (el
"+10 %" de la máquina) se arregló: ahora dice que es del valor de la caja.

## Lo hecho

### El inglés (Paso 1: P-23 a P-26, P-36, P-46; D-371 a D-377)
Lo hizo un agente en la rama `fase-22-ingles`, unida a `fase-22`: 175 filas en inglés y 10 en español, el glosario
en `docs/GLOSARIO_INGLES.md` (un nombre por cosa: "the plant", "shop", "pens", "end-of-day summary"…), plurales que se
leen igual con 1 o con 20 ("Scale stains on the floor: %d"), la ñapa como "ñapa" en todos lados, el texto de la flota
que decía lo contrario, y el signo de por ciento según el idioma ("100%" en inglés, "100 %" en español). Prueba nueva:
la batería `fase22` (las mismas marcas de posición en los dos idiomas, plurales, "farm", ñapa, glosario).

### Accesibilidad (Paso 2; batería `fase22_acceso`)
| Problema | Qué se hizo | Decisión |
|---|---|---|
| P-60 subtítulos | Se ofrecen la primera vez que se va a jugar; el teléfono dice para qué suena; tamaño (100 a 150 %), fondo casi opaco, duran lo que se tarda en leerlos y quedan en los últimos avisos | D-380 |
| P-27 la pizarra | Columna "Para el cliente": Justo, Algo caro o Muy caro, y los límites dichos arriba | D-381 |
| P-35, P-57, P-45 | Mirar con I, J, K y L (reasignables); "Correr: pulsar una vez"; "Tamaño de la mira" y un borde más oscuro | D-382 |
| P-59, P-61 | "Menos movimiento" calma la lluvia, el vapor, el confeti, las chispas y la plata que sube; la opción "Brillo" | D-383 |
| P-58 | "✓ Cabe" o "✗ No cabe" sobre el mueble en el modo construir | D-384 |
| P-63 | "Palabras de Colombia" en Cómo jugar | D-385 |
| P-06 | "Ayuda en las reparaciones": más lento, zona más ancha y fallar no resta | D-386 |
| P-69 | Controles dice que el mando se cambia en Steam y muestra las teclas del modo construir | D-387 |
| P-70 | Prueba del reloj de "No da abasto", con y sin daltonismo | — |
| P-75 | La marca dorada brilla más, late (quieta con "Menos movimiento") y también está en las vitrinas | D-388 |

### El paso al segundo acto y la plata (Pasos 3 y 4)
- **P-62, D-389**: la oferta de la finca en su propia tarjeta con borde dorado, arriba del plan del resumen.
- **P-78, D-390**: el resumen nombra la inspección reprobada o la mala reseña cuando explican lo que bajó la reputación.
- **P-79, D-391**: el préstamo del vecino llega también con poco pescado; el modo construir pide colocar otra vez si el
  mueble deja menos de lo de un día de pescado; el robot guarda esa plata al amoblar.
- **P-71**: revisado y se deja (las 75 compras son del robot).

## Cierre
- Pruebas: todas las baterías juntas en una carpeta limpia, **4.406 OK** y 5 fallos de la prueba de cambiar teclas de la
  Fase 9, que usaba la J (ahora mira a la izquierda, D-382); con la G, la batería `fase9` da 1.979 OK y 0 fallos. Las
  partidas de las Fases 10 a 16 cargan (`fase17`). En la Fase 23, con todo junto: 4.424 OK y 0 fallos.
- Llamadas de dibujo: todas las vistas bajo 450 (la más alta, 406, del patio al galpón de la finca).
- Decisiones: D-370 a D-377 (el inglés) y D-380 a D-395.

## Pendiente
- Nada de esta fase. Los bajos del jugador nuevo (la bienvenida llega después de la primera caja, la estación sin
  resaltar, "costo en cajas" junto al precio, la palabra "finca") y el letrero de la máquina detrás de la franja de
  arriba al 120 % (P-41) quedan en `docs/beta/PROBLEMAS.md`.
