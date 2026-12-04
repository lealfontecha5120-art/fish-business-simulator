# Fase 16: la versión 1.0 (plan)

> Sigue a la [Fase 15](FASE_15.md). Con los dos actos completos (de la carretilla en Bucaramanga a la mayor empresa
> de pescado de Noruega), esta fase cierra lo que faltaba para la versión 1.0. Rama `fase-16`, que sale de `fase-15`.
> Mismas reglas que las fases anteriores: pruebas en verde, robot, cada decisión anotada y textos en español e
> inglés; nada se publica ni se sube a Steam, solo licencias CC0, CC-BY u OFL, las partidas de antes siguen cargando y
> no se envían datos de los jugadores a internet.

## Qué trae
- **El arte final de la planta** con el Conveyor Kit y el Factory Kit de Kenney (CC0): la banda, las ocho máquinas,
  las cajas del producto (lo que la Fase 15 dejó "en gris mejorado").
- **Vida en la finca**: el surtidor que maneja su montacargas por el patio y gaviotas en el muelle.
- **La partida completa del segundo acto** jugada por el robot en las escenas de verdad (sin los atajos del
  simulador), para medir el ritmo real hasta el final.
- **La ayuda del segundo acto**: "Cómo jugar" con la finca.
- **La tienda con el segundo acto**: los textos de Steam (español e inglés), las capturas y el kit de pruebas con
  jugadores, ahora con la finca.
- **La versión 1.0**: el número de versión, las notas de la versión, los créditos y una exportación de prueba.
- Medición, capturas, revisión independiente y cierre.

## Pasos
| Paso | Qué | Tamaño |
|---|---|---|
| 1 | Arte de la planta con los kits de Kenney | Mediano |
| 2 | Vida en la finca: el montacargas y las gaviotas | Pequeño |
| 3 | La partida completa del segundo acto con el robot | Mediano (en segundo plano) |
| 4 | La ayuda del segundo acto | Pequeño |
| 5 | La tienda y el kit de pruebas con el segundo acto | Mediano |
| 6 | La versión 1.0: número, notas, créditos y exportación de prueba | Pequeño |
| 7 | Medición, capturas, revisión independiente y cierre | Mediano |

## Lo hecho

### Paso 1: el arte de la planta (D-309)
- Del **Conveyor Kit** y el **Factory Kit** de Kenney (CC0), bajados de copias públicas en GitHub (kenney.nl no
  responde desde el servidor), con su origen y su licencia en `assets/descargas/kenney/conveyor/` y `factory/` y en
  `docs/CREDITOS.md`. `tools/arte/convertir_kenney.gd` los pasa a la paleta del juego (`assets/kenney/`).
- **La banda**: tramos de 2 m de la banda de Kenney (con barandas y rayas) sobre patas, con el tablero a la altura de
  trabajo de siempre (0,9 m); las rayas que corren encima siguen.
- **Las ocho máquinas**, cada una con lo suyo sobre un zócalo y con una franja del color de su línea: la enlatadora
  (cubierta a rayas con su palanca), la marinadora (la tolva de la salmuera), el secadero y saladero (la tolva chica de
  la sal), el ahumadero (la chimenea), la fileteadora (el escáner y el brazo que corta), la sierra de rodajas (el
  escáner bajo con la hoja que gira), el cocedor y peladora (la olla) y el cocedor de cangrejo (la máquina con ventana
  del Factory Kit). La tapa de cada máquina se apoya en lo más alto de ella y se abre al entrar cada bandeja (revisión
  ronda 1); el vapor sale en nubes redondas desde arriba.
- **Las cajas del producto**: la caja de cartón de Kenney con una franja del color del producto.
- Todo va unido en las mallas que ya existían: **las llamadas de dibujo bajaron** (la planta de 397 a 379, el patio de
  394 a 377, desde afuera de 400 a 383, la vista desde arriba de 373 a 357).
- Capturas en `docs/fases/fase16/`: la nave antes, la banda de cerca y las ocho máquinas. Herramienta nueva:
  `tests/capturar_maquinas.tscn`.

### Paso 2: vida en la finca (D-310, rehecho en la revisión ronda 1: D-311)
- **El montacargas del surtidor** (`world/tycoon/forklift.gd`): cuando el surtidor está contratado, saca tarimas con
  cajas de los cuartos fríos de las líneas 1 y 2 y las sube al camión. Entra con las horquillas por una **cortina de
  tiras** en el lado del cuarto frío que da al portón (la tarima aparece detrás de la cortina, donde no se ve), sale en
  reversa, gira en el pasillo entre los dos cuartos fríos, sube las horquillas y mete la tarima al camión por sus
  **puertas de atrás**, que el camión abre en el muelle y cierra al irse. Trabaja solo mientras hay cajas para subir;
  sin el camión, lo espera en el portón con la tarima. Gira siempre en su sitio y en lugares despejados, anda con el
  día y con la velocidad del juego (×2, ×3), espera si el jugador se le cruza y se ve desde la vista de arriba. Es
  adorno: no cambia el juego. Quieto, su cuerpo choca (el jugador no lo atraviesa), pero nunca se prende con el jugador
  encima; andando no choca y espera al jugador que se le cruza adelante o lo toca por el costado o por detrás.
- **Gaviotas en el muelle** (las del puerto del primer acto, `world/art/birds.gd`): caminan por las tablas y salen
  volando cuando uno se acerca.
- Capturas: `docs/fases/fase16/04_el_montacargas.jpg` (subiendo la tarima al camión), `06_la_cortina_del_cuarto_frio.jpg`
  y `05_gaviotas_en_el_muelle.jpg`.

### Paso 3: la partida completa del segundo acto con el robot
- `tests/bot_tycoon.tscn` jugó el segundo acto entero **en las escenas de verdad**, sin los atajos del simulador:
  desde la partida del final del primer acto, compra la finca y juega 100 días seguidos (a velocidad ×8), guardando y
  cargando cada noche. **Ningún error** en los 100 días (resultados completos en `docs/balance/TYCOON_ROBOT.md`).
- El ritmo, comparado con el simulador (`docs/balance/TYCOON.md`, llegada típica y jugador normal):

| Momento | Robot en las escenas (día de la finca) | Simulador |
|---|---|---|
| Primera caja | a los 6 s | — |
| La línea 2 | a los 22 min (día 3) | día 3 |
| La nave | día 9 | día 11 |
| La planta con muelle | día 25 | día 28 |
| El complejo | día 42 | día 47 |
| Ocho líneas | día 47 | día 54 |
| La flota y la acuicultura | día 61 | día 59 |
| La exportadora y el final | día 79 (790 minutos de juego) | días 69 y 78 |

- El robot llega un poco antes que el simulador a las primeras etapas y un poco después a la exportadora; el final,
  casi el mismo día. El final llega a unas **13 horas de segundo acto a velocidad normal** (79 días de 10 minutos, sin
  contar las noches ni los menús), como dice la tienda ("unas 23 horas: unas 10 del primer acto y unas 13 del
  segundo"; las 10 del primer acto salen del robot de la partida completa de la Fase 12, `docs/balance/RITMO.md`).
  Con la finca a ×2 o ×3, el segundo acto se juega en menos tiempo (a ×3, unas 4 o 5 horas).

### Paso 4: la ayuda del segundo acto
- "Cómo jugar" (desde la pausa) tiene tres secciones nuevas, en español e inglés y con las teclas que tenga el
  jugador: **la finca en Noruega** (cómo se llega, la banda, la máquina, el cuarto frío, el camión, los operarios, las
  mejoras y las puertas), **la empresa** (las etapas en sus portones, todo lo de la oficina, la vista desde arriba e
  "Ir a la línea") y **el final y los socios** (la meta, seguir jugando y vender la empresa).

### Paso 5: la tienda y el kit de pruebas con el segundo acto
- `docs/TIENDA_STEAM.md`, al día con la versión 1.0: la descripción corta y "Acerca de este juego" (español e inglés)
  terminan en la mayor empresa de pescado de Noruega, con un párrafo del segundo acto; las características suman el
  tycoon de la finca y los 26 logros; el Acceso Anticipado habla de unas 23 horas de juego, y se agrega la opción de
  salir directamente como versión 1.0.
- Tres capturas nuevas sin interfaz, a 1920×1080 (`marketing/capturas/steam_finca_planta.png`, `steam_finca_muelle.png`
  y `steam_finca_aurora.png`), con el modo `finca` de `tools/marketing/capture_marketing.tscn`.
- `docs/PRUEBAS_JUGADORES.md`: una sección para probar el segundo acto con jugadores (cómo empezar en la finca con el
  modo moderador, qué observar y tres preguntas más).

### Paso 6: la versión 1.0
- La versión pasa a **1.0.0** (`project.godot`, y 1.0.0.0 en las dos exportaciones de Windows); el menú principal la
  muestra abajo a la derecha.
- **Notas de la versión** en español e inglés: `docs/NOTAS_VERSION.md` (para los anuncios de Steam).
- **Exportación de prueba**: `tools/exportar/prueba_humo.sh` ahora abre también la finca; el juego completo y la demo
  exportados abren todos sus lugares sin errores (el paquete pesa 6,4 MB; con el motor, el `.exe` ronda los 115 MB).
- Los créditos del juego ya nombran los modelos gratuitos (CC0) de Kenney; los kits nuevos están en
  `docs/CREDITOS.md`.

### Paso 7: medición y pruebas
**Rendimiento** (la finca llena con el surtidor y su montacargas, la flota y la exportadora; `tests/medir_finca.tscn`):

| Vista | Fase 15 | Fase 16 | Fase 16, después de la revisión |
|---|---|---|---|
| Galpón | 235 | 233 | 237 |
| Nave | 169 | 170 | 168 |
| Planta con muelle | 397 | 378 | 388 |
| Complejo | 256 | 246 | 250 |
| Patio de carga | 394 | 381 | 386 |
| Del patio al galpón (nueva: el camión y el montacargas) | — | — | 403 |
| Desde afuera | 400 | 386 | 391 |
| El muelle | 83 | 84 | 84 |
| La exportadora | 83 | 83 | 83 |
| Vista desde arriba | 373 | 356 | 359 |

Todas dentro del límite de 450 (la más alta, 403). Las diferencias de unas 5 a 10 llamadas entre corridas salen de lo
que se mueve en ese momento (bandejas, operarios, vapor). El montacargas cuesta unas 10 (su carro con las horquillas
es una malla aparte, porque sube y baja), y el camión con las puertas abiertas no suma: se ve uno o el otro. La Prueba
de rendimiento (sexto recorrido) tiene el montacargas.

**Pruebas**: `tests/fase16_tests.gd` (batería `fase16`): las piezas de Kenney y su licencia, el arte de cada máquina
(sus piezas, la tapa apoyada en la máquina medida con rayos y que solo se abre hacia arriba, el vapor, la banda a la
altura de trabajo, las cajas), las gaviotas, el montacargas (solo con el surtidor y con cajas para subir; dos vueltas
cuadro a cuadro sin atravesar nada; la tarima aparece y desaparece donde no se ve; espera el camión y al jugador; se
ve desde arriba), "Cómo jugar" con el segundo acto (y sin él en la demo) y el kit de pruebas del segundo acto con el
modo moderador.

## Revisión independiente, ronda 1 (no pasó; D-311)
Un revisor que no hizo el trabajo encontró tres hallazgos medios y siete bajos. Todos se corrigieron:

| Hallazgo | Arreglo | Cómo se prueba |
|---|---|---|
| El montacargas se metía en el cuarto frío y en el camión en sus cuatro paradas, y la tarima desaparecía en el aire | Ruta nueva: entra por una cortina de tiras al cuarto frío y deja la tarima adentro del camión, por sus puertas de atrás abiertas; gira solo en lugares despejados | La prueba simula dos vueltas cuadro a cuadro y compara las cajas de sus piezas con las del cuarto frío, las paredes, la oficina y el camión; con el sitio de giro 0,65 m más cerca del camión, o entrando 0,5 m más al cuarto frío, falla |
| Las tapas del ahumadero y de la enlatadora flotaban | Cada tapa se apoya en lo más alto de su máquina: la chimenea quedó centrada, la palanca salió de debajo de la tapa y la tapa de la marinadora tapa la boca de la tolva. La tapa ya no baja: se abre al entrar cada bandeja | Rayos hacia abajo en toda la huella de la tapa: a 2 cm o menos. Con la tapa 1 m más alta o la palanca donde estaba, falla |
| El kit del segundo acto dejaba al jugador con todo comprado y plata infinita | El moderador, en la finca sin "Todo abierto", llega con $450 y la pescadería mandando $80 de remesa; el kit dice que se desmarquen las dos casillas | Prueba del moderador: la primera línea, $450, sin plata infinita y con la remesa |
| La cabeza del surtidor atravesaba el techo | Los pies sobre el cuerpo (0,73 m) y el techo a 2,75 m | La cabeza llega a 2,58 m; el techo empieza a 2,725 |
| La hoja de la sierra quedaba dentro del pilar del escáner | La hoja va delante del pilar (z 0,69) | Captura de cerca |
| Las pruebas de la tapa no podían fallar | Las nuevas miden con rayos y se comprobaron rompiendo el código (cuatro cambios, cuatro fallas) | — |
| Cinco piezas convertidas que no se usaban | Se quitaron del conversor, de `assets/kenney/`, de las descargas, de los créditos y de la prueba | La prueba lista las 13 que se usan |
| El montacargas no se veía desde la vista de arriba | Se ve hasta 80 m (la cámara está a unos 57 m) | Prueba del alcance |
| La medición no encuadraba el montacargas | Vista nueva "del patio al galpón" en `tests/medir_finca.gd` | Tabla de rendimiento |
| Textos: "Cómo jugar" hablaba de la finca en la demo; el final no decía que la empresa se vende desde el complejo; una frase confusa en las notas de la versión; las capturas de la tienda dejaban el letrero de la flota en blanco | "Cómo jugar" oculta el segundo acto en la demo; el final lo dice; la frase se rehízo; la herramienta de capturas solo esconde los letreros de las estaciones | Pruebas de "Cómo jugar" y capturas nuevas |

También se reforzó el origen del Conveyor Kit: sus 9 modelos y su textura son idénticos (md5) a los de otra copia
pública que trae el `License.txt` de Kenney (CC0), que ahora va en `assets/descargas/kenney/conveyor/`.

## Revisión independiente, ronda 2 (no pasó; D-314)
El revisor comprobó con sus propios programas que el montacargas no toca nada (148.274 cuadros, a ×1 y ×3, con el
jugador y el camión en momentos al azar), que el kit del segundo acto funciona desde el menú principal y que las tapas
en reposo se apoyan en la máquina (0,000 m de aire). No pasó por un hallazgo medio y seis bajos, todos corregidos:

| Hallazgo | Arreglo | Cómo se prueba |
|---|---|---|
| [Media] Al abrirse, las tapas subían 18 cm sin nada que las sostuviera: en una foto de cada tres había una en el aire | La tapa da un golpecito de 2,5 cm al entrar cada bandeja, como una prensa | Medida cuadro a cuadro con la planta andando: nunca a más de 3 cm de su apoyo |
| [Baja] Las pruebas no veían cinco cosas | Pruebas nuevas: la tapa medida en el tiempo, la cortina del cuarto frío, la boca oscura del camión abierto, la hoja delante del pilar y el frenado | Tres fallaban si se quitaba lo que cuidan; las otras dos se reforzaron en la ronda 3 |
| [Baja] El jugador atravesaba el montacargas, que espera el camión casi siempre en medio del portón; y la tarima, al girar, alcanzaba al jugador | Quieto, su cuerpo choca; andando no (frena antes). Frena con el jugador a 2,4 m (la tarima barre 1,96) | Prueba del choque quieto y andando, y del alcance |
| [Baja] FASE_16 explicaba mal la diferencia entre el robot y el simulador | Corregido arriba (Paso 3) | — |
| [Baja] Las 13 y 23 horas valen a velocidad normal | La tienda y este documento lo dicen | — |
| [Baja] En la captura de la tienda de la planta flotaban dos relojes sin su letrero | La herramienta esconde también los íconos de las estaciones; captura nueva | Captura |
| [Baja] Las puertas del camión cambiaban de golpe con el camión todavía andando | Se abren ya quieto en el muelle y se cierran al alejarse un metro | — |

## Revisión independiente, ronda 3 (la última; no pasó; D-322)
El revisor midió cuadro a cuadro que ninguna tapa pasa de 2,4 cm sobre su apoyo, que el montacargas no toca nada
(148.274 cuadros) y no encierra al jugador contra el portón, el cuarto frío ni el camión (186 puntos al azar), que las
horas de la tienda y la captura quedaron bien, y corrió todas las baterías (3.753 OK) y las dos pruebas de humo. No pasó
por un hallazgo medio; se arregló igual, aunque ya no toca otra ronda (regla de las 3 vueltas):

| Hallazgo | Arreglo | Cómo se prueba |
|---|---|---|
| [Media] El choque del montacargas se prendía con el jugador encima: al pararse lo sacaba de golpe (hasta 0,88 m) y, en una franja de 5 mm frente a una esquina, lo dejaba trabado | El choque solo se prende si el jugador no lo toca (su radio más 3 cm); andando, también espera al jugador que lo toca por el costado o por detrás | Prueba: con el jugador tocándolo, quieto no choca; sin nadie, sí; andando, espera al del costado. Falla si se quita el arreglo |
| [Baja] Las pruebas del choque solo miraban una bandera; dos de las cinco de la ronda 2 no fallaban al quitar lo que cuidan | Pruebas nuevas: un punto en medio del cuerpo choca de verdad en la capa del mundo y la caja es del tamaño del cuerpo; la tapa está apoyada mientras la máquina trabaja; la boca oscura detrás de la cortina; lo que barre la tarima, medido en el modelo; las puertas cerradas mientras el camión llega y abiertas ya quieto | Comprobado rompiendo a propósito el arreglo del choque y la tapa: fallan 3 pruebas |
| [Baja] FASE_16 y `forklift.gd` decían que el montacargas no tiene choque | Corregidos | — |

**Lo que queda (regla de las 3 vueltas)**: el jugador puede meterse en las horquillas y la tarima (no tienen choque; es
solo de vista, no lo traba ni lo empuja), y las puertas del camión se cierran de golpe al alejarse un metro. Los dos son
detalles (bajos) y quedan anotados en `docs/beta/PROBLEMAS.md`.

## Pendiente
- Medir los FPS en el PC mínimo y en la Steam Deck con la Prueba de rendimiento (necesita el equipo del dueño).
- Publicar en Steam (no se hace desde aquí).
