# Fase 21: el sonido, la interfaz, el mando y la Steam Deck (aspectos 6 y 7)

> Quinta fase del modo autónomo. Rama `fase-21`, que sale de `fase-20` (D-350: empezó mientras la Fase 20 esperaba al
> agente del tráiler; trae lo que falte de `fase-20` cuando esta cierre). Toma de `docs/beta/PROBLEMAS.md` lo del sonido
> y la interfaz (P-04, P-20 a P-22, P-32 a P-34, P-40 a P-44, P-50, P-52 a P-56, P-67, P-68, P-73, P-74, P-76, P-77).
> Las reglas de siempre: pruebas en verde con pruebas nuevas para lo nuevo, todas las vistas bajo 450 llamadas de
> dibujo, las partidas de las Fases 10 a 16 cargan, textos en español e inglés, solo licencias CC0, CC-BY u OFL
> (anotadas en `docs/CREDITOS.md` antes de usarlas), contenido congelado. Todo lo que se mide con "jugadores" o
> "jurado" es **simulado** (robots y agentes que no hicieron el trabajo).

## Resumen para el dueño

**Estado: cerrada.** El aspecto 6 (sonido y música) **cumple su meta**; el aspecto 7 (interfaz, mando y Steam Deck)
**la cumple en parte**: el robot que juega solo con el mando termina los dos actos, pero algunos textos que flotan en
el mundo 3D todavía se tapan o se ven chicos de lejos a 1280×800 con el texto al 120 % (todo lo medido es simulado:
robots y agentes que no hicieron el trabajo).

Qué cambió para el jugador:
- **La música suena pareja** (todas las piezas a −20 LUFS; antes había 5 LU de diferencia), ninguna pista hace un
  clic al dar la vuelta, y la Feria y Semana Santa tienen una segunda pieza (antes sonaba una sola todo el día).
- **Ningún efecto suena igual más de 6 veces por minuto**, ni en la primera hora ni con las herramientas rápidas ni
  con ocho líneas en la finca (antes, hasta 12): cada efecto cambia de toma y de tono por turnos, y la máquina tiene
  su propio sonido de interruptor.
- **La plata se lee**: $29.993.180 en español y $29,993,180 en inglés (antes "$29993180.00").
- **Las flechas, la ✓ y la ✗ se ven en cualquier computadora** (antes podían salir como cuadritos en Windows o en la
  Steam Deck).
- **El texto que flota en el mundo** (globos de los clientes, pizarra, tabla) crece con "Tamaño del texto" y ya no se
  encima: gana lo que dice el cliente.
- **Los avisos se pueden releer**: los 10 últimos salen en la pausa, en "Misiones y logros".
- Botones apagados y deslizadores con buen contraste; la pantalla del final con los números de toda la partida.

Qué queda (anotado abajo y en `docs/beta/PROBLEMAS.md`): textos del mundo tapados por una pared o vistos de lado
(P-41), el fondo de Girón (P-44) y guardar a mitad del día (P-50, ya avisa que se pierde el día).

**Qué tiene que hacer usted ahora**: nada.

## La meta (sección 5 del encargo)

| # | Aspecto | Meta | Cómo se mide aquí |
|---|---|---|---|
| 6 | Audio y música | Pistas con sonoridad pareja (±1 LU), cero recortes, bucles sin cortes, ningún efecto idéntico más de 6 veces por minuto; si la música generada no pasa, se cambia por CC0 o CC-BY | `tools/audio/medir_audio.py` sobre los archivos; las repeticiones, con los jugadores sintéticos (`tests/registro_perfil.gd` cuenta cada archivo por minuto de juego) |
| 7 | Interfaz, mando y Deck | El perfil Solo mando termina los dos actos; nada cortado ni superpuesto a 1280×800 con texto al 120 % | Robots con el perfil "mando"; las pruebas de "todo cabe" y las capturas a 1280×800 al 120 %; `tests/medir_texto.tscn` para el texto del mundo |

## Mediciones (todas simuladas)

### Antes

**Sonido** (`tools/audio/medir_audio.py`, sobre los archivos):

| Medida | Antes | Meta |
|---|---|---|
| Música, de la más baja a la más fuerte | 5,0 LU (resumen −23,1, nórdica −18,1) | 2 LU o menos (±1) |
| Recortes en todos los archivos | 0 | 0 |
| Bucles con clic al dar la vuelta | la banda de la finca (el salto es más grande que cualquier golpe de la pista); Semana Santa y el resumen daban la vuelta en seco | 0 |
| Efecto idéntico más veces en un minuto, primera hora (jugador de simuladores / novata) | 8 (`step`) y 7 (`scale_2`) / 6 | 6 o menos |
| Lo mismo, 10 días en la finca (jugador de simuladores) | 12 (`step`), 10 (`gut_3`), 10 y 9 (`done`, `done_2`) | 6 o menos |

**Texto del mundo** (`tests/medir_texto.tscn`, ventana de 1280×800, texto al 100 %; alto de las mayúsculas en
píxeles, desde donde lo ve el jugador en la carretilla, mirando la fila y yendo al mayorista):

| Tamaño | Lo más chico | Meta |
|---|---|---|
| Lo escrito de cerca (pizarra, tabla) | 3,6 px | 9 px |
| Globos de los clientes | 4,7 px | 9 px |
| Indicaciones | 10,1 px | 9 px |
| Letreros | 21,8 px | 9 px |

### Después

**Sonido** (los informes en `docs/beta/medidas/fase21/` y `docs/beta/perfiles/fase21/`):

| Medida | Antes | Después | Meta |
|---|---|---|---|
| Música, de la más baja a la más fuerte (como la oye el jugador) | 5,0 LU | **0,1 LU** | 2 LU o menos ✅ |
| Recortes | 0 | **0** | 0 ✅ |
| Bucles con clic al dar la vuelta | 1 ambiente (la banda) y 3 piezas que daban la vuelta en seco | **0** (la banda, salto de 0,16 a 0,02; la música se cruza consigo misma) | 0 ✅ |
| Efecto idéntico más veces en un minuto, primera hora (simuladores / novata) | 8 / 6 | **4 / 3** | 6 o menos ✅ |
| Lo mismo, 10 días en la finca (simuladores) | 12 | **5** | 6 o menos ✅ |

**El aspecto 6 cumple su meta** con los sustitutos (medido sin oídos; la música generada pasa las medidas, así que no
se cambió por otra).

**Texto del mundo** (`docs/beta/medidas/fase21/texto_*`, 1280×800): lo más chico, con el texto al 120 % (la Deck),
pasa de 3,6 a 8,7 px (lo escrito de cerca) y de 4,7 a 7,8 px (los globos, con su tope de ×1,4 para no taparse); al
100 %, de 3,6 a 7,2 y de 4,7 a 6,6. **No llega a 9 px en todo**: lo que no llega se ve de lejos (de 6 a 8 m) o de lado.

**El jurado (simulado), tres rondas con agentes distintos** (`docs/beta/jurado/fase21/`):

| Ronda | Accesibilidad | Interfaz clara (jugador nuevo) | ¿Nada cortado ni encimado a 1280×800 al 120 %? |
|---|---|---|---|
| 1 | 3 / 5 | 3 / 5 | No (los textos del mundo, no los menús: los 16 menús caben en los dos idiomas) |
| 2 | 3 / 5 | 3 / 5 | No |
| 3 | 3 / 5 | 3 / 5 | No: 17 de 34 capturas (12 claras, 5 leves) |

Entre rondas (D-359 y los arreglos de la ronda 2): los textos del mundo no se encima (gana lo que dice el cliente; lo
tapado o cortado por el borde se esconde), se esconden detrás de los menús también con el juego en pausa, los nombres
de las estaciones de la finca más grandes, sin la "✓" en los botones de compra, el signo menos en los gastos de la
finca, y los bajos de accesibilidad (la Deck, los avisos, la pausa).

**La meta del aspecto 7 no se cumple en tres vueltas** (todas las que permite el encargo); esta es la mejor versión.
Qué queda y por qué:
- **Los textos del mundo vistos de lado o de atrás** (tercera persona): un globo tapado por un poste o por la cabeza
  del jugador no es un texto encimado a otro, y el acomodo no lo ve. Los globos de clientes vecinos se rozan.
- **La oferta del regateo** mide de 6 a 7 px de lejos. El arreglo de fondo (una fila de pedidos y la oferta en el HUD)
  es una función nueva: va a `docs/IDEAS_DESPUES.md` (contenido congelado).
- **La finca vista de lejos o desde arriba**: los estados de las máquinas no se leen; las líneas son ocho.
- **El perfil Solo mando**: termina los dos actos (abajo).

### Solo mando (simulado: `docs/beta/perfiles/fase21/mando/`)

El robot con el perfil "mando" (8 s por pescado, 5 % de errores, sin teclado ni ratón) jugó los dos actos enteros en
las escenas de verdad:

| Acto | Resultado | Primera venta | Atascos de más de 2 min | Errores del motor | Tramos de más de 20 min sin algo nuevo |
|---|---|---|---|---|---|
| Primero (`bot_campaign`, "seguir") | **Termina**: todas las misiones del primer acto el día 66 (11:41 h de juego), Noruega el día 58 | 0,6 min | 0 | 0 | 9 |
| Segundo (`bot_tycoon`, desde la finca) | **Termina**: el final el día 129, ocho líneas | 0,9 min | 0 | 0 | 16 (el ritmo es el aspecto 4, Fase 19; los tres últimos, después del final) |

**Esa parte de la meta del aspecto 7 se cumple.** Las dos corridas encontraron además lo que la primera hora no
mostraba: con las herramientas rápidas del final del primer acto, cada toma de escamar sonaba 9 veces por minuto, y en
el segundo acto, con ocho líneas, cada toma del "listo" 12. Se arregló con D-360 (abajo, en el sonido) y se midió otra
vez con las dos corridas.

| Medida otra vez, con D-360 y D-361 | Resultado | Efecto idéntico más veces en un minuto |
|---|---|---|
| Primer acto (`acto1_con_D361.md`) | Termina otra vez: todas las misiones del primer acto el día 68 (12:03 h), Noruega el día 60; 2 atascos (día 21, la plaza sin nadie en la fila), 0 errores | **6** (las tomas de escamar; antes 9): **0 efectos pasan de 6** |
| Segundo acto (`acto2_con_D360.md`) | Termina otra vez, ocho líneas | **0 efectos pasan de 6** (antes, el "listo" 12) |

## Lo hecho

### El sonido (aspecto 6: P-32, P-33, D-351, D-352, D-356)
- `tools/audio/medir_audio.py`: mide cada pista, ambiente y efecto (LUFS, pico verdadero, recortes, la vuelta del
  bucle comparada con los golpes de la misma pista).
- Cada pieza de música tiene su ganancia para sonar a −20 LUFS (`Audio.MUSIC_GAIN_DB`): **de 5,0 a 0,1 LU**.
- Ninguna pieza da la vuelta en seco: la que suena sola se cruza consigo misma con el fundido de 2 s.
- La banda de la finca se regeneró con el ruido cerrado en bucle (`tools/audio/sintetizar_planta.py`): salto de 0,16 a
  0,02 (como un instante cualquiera de la pista).
- La segunda pieza de la Feria y de Semana Santa (generadas, obra propia).
- Las tomas de cada efecto se turnan (todas antes de repetir una); el "listo" tiene 4 tomas de Kenney (CC0, dos
  nuevas) y escamar y eviscerar 5.
- El registro de los jugadores sintéticos cuenta lo más que suena el mismo archivo (con el mismo tono pedido) en un
  minuto de juego.
- **D-360 y D-361**: el tono de cada efecto se turna en cinco escalones (de −6 % a +6 %), el acierto en la máquina
  suena a interruptor (7 tomas de Kenney, CC0) y eviscerar a mano en la finca se turna con el cuchillo. Lo encontraron
  las corridas largas de Solo mando (abajo).

### La interfaz (aspecto 7)
- **P-20, D-353**: `format_money` con separador de miles según el idioma y sin centavos desde los mil.
- **P-22, D-354**: letras de reserva (Baloo 2 para las flechas y Noto Sans Symbols 2 para ✓ ✗ ○ ● ☰ ★, OFL,
  recortadas y con las medidas de Nunito: `tools/arte/letras_reserva.py`), también en el texto 3D.
- **P-04, D-355**: el autoload `WorldText` agranda el texto del mundo lo que le falte para medir 9 px en pantalla, por
  el tamaño del texto, con un tope por tamaño.
- **P-73, D-357**: los 10 últimos avisos en "Misiones y logros".
- **P-43, P-76, D-358**: contraste de los botones apagados (7,2 a 1) y del riel de los deslizadores (3,4 a 1).
- Pruebas: batería nueva `fase21`.

## Pendiente
- Nada de esta fase. Lo que no se cumplió del aspecto 7 está explicado arriba ("La meta del aspecto 7 no se cumple en
  tres vueltas") y queda en `docs/beta/PROBLEMAS.md` (P-41, P-44, P-50) y en `docs/IDEAS_DESPUES.md`.
