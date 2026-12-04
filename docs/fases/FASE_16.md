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

## Pendiente
- Medir los FPS en el PC mínimo y en la Steam Deck con la Prueba de rendimiento (necesita el equipo del dueño).
- Publicar en Steam (no se hace desde aquí).
