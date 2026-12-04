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
  del Factory Kit). La tapa que sube y baja descansa sobre el techo de cada una (antes, a una altura fija) y el vapor
  sale en nubes redondas desde arriba.
- **Las cajas del producto**: la caja de cartón de Kenney con una franja del color del producto.
- Todo va unido en las mallas que ya existían: **las llamadas de dibujo bajaron** (la planta de 397 a 379, el patio de
  394 a 377, desde afuera de 400 a 383, la vista desde arriba de 373 a 357).
- Capturas en `docs/fases/fase16/`: la nave antes, la banda de cerca y las ocho máquinas. Herramienta nueva:
  `tests/capturar_maquinas.tscn`.

### Paso 2: vida en la finca (D-310)
- **El montacargas del surtidor** (`world/tycoon/forklift.gd`): cuando el surtidor está contratado, va y viene entre los
  cuartos fríos del galpón y el camión, por el portón del patio de carga: carga una tarima con cajas, la deja junto al
  camión y vuelve. Anda con el día y con la velocidad del juego (×2, ×3), y espera si el jugador se le cruza adelante.
  Es adorno: no tiene choque ni cambia el juego.
- **Gaviotas en el muelle** (las del puerto del primer acto, `world/art/birds.gd`): caminan por las tablas y salen
  volando cuando uno se acerca.
- Capturas: `docs/fases/fase16/04_el_montacargas.jpg` y `05_gaviotas_en_el_muelle.jpg`.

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

| Vista | Fase 15 | Fase 16 |
|---|---|---|
| Galpón | 235 | 233 |
| Nave | 169 | 170 |
| Planta con muelle | 397 | 378 |
| Complejo | 256 | 246 |
| Patio de carga | 394 | 381 |
| Desde afuera | 400 | 386 |
| El muelle | 83 | 84 |
| La exportadora | 83 | 83 |
| Vista desde arriba | 373 | 356 |

Todas dentro del límite de 450. La Prueba de rendimiento (sexto recorrido) ahora tiene el montacargas.

**Pruebas**: `tests/fase16_tests.gd` (batería `fase16`): las piezas de Kenney y su licencia, el arte de cada máquina
(sus piezas, la tapa sobre el techo mientras trabaja, el vapor, la banda a la altura de trabajo, las cajas), las
gaviotas, el montacargas (solo con el surtidor, carga y deja la tarima, espera al jugador) y "Cómo jugar" con el
segundo acto. Todas las baterías juntas: 3.734 OK y 0 fallos.

## Pendiente
- Medir los FPS en el PC mínimo y en la Steam Deck con la Prueba de rendimiento (necesita el equipo del dueño).
- Publicar en Steam (no se hace desde aquí).
