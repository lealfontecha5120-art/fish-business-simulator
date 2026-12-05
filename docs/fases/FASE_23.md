# Fase 23: la candidata a lanzamiento

> Séptima y última fase del modo autónomo. Rama `fase-23`, que sale de `fase-22` (D-400: empieza mientras las Fases 21
> y 22 esperan a sus últimos robots; trae lo que les falte cuando cierren). Toma lo que queda abierto en
> `docs/beta/PROBLEMAS.md` para la Fase 23 (P-41, P-47, P-66, P-72) y lo que dejó la Fase 20 para la versión
> candidata. Las reglas de siempre: pruebas en verde con pruebas nuevas para lo nuevo, todas las vistas bajo 450
> llamadas de dibujo, las partidas de las Fases 10 a 16 cargan, textos en español e inglés, solo licencias CC0, CC-BY
> u OFL, contenido congelado. Todo lo que se mide con "jugadores" o "jurado" es **simulado** (robots y agentes que no
> hicieron el trabajo).

## Resumen para el dueño

**Estado: cerrada.** La versión 1.0.0 está lista como primera candidata: los créditos, los documentos y el material
de la tienda (capturas, tráiler, clips y GIF, ahora uno por idioma) al día; todas las pruebas en verde; el juego y la demo
se exportan y juegan un día entero (Fase 26). El jurado simulado: **el reseñador de Steam pasa a "Recomendado"**
(en la Fase 17 era "No recomendado"): listo para la tienda 4/5 y el arte 3/5 (los personajes "maniquíes", que arregla la
Fase 27). **El jugador nuevo**: entiende la primera hora 4/5, la llegada a la finca 4/5 y ganas de seguir 3/5 (el
jugador lento avanza despacio: lo mide y arregla la Fase 24). Lo único grave que encontraron, vender el local de un
clic, ya pide una segunda pulsada (Fase 24, D-417).

**Qué tiene que hacer usted ahora**: nada; la lista final llega con la Fase 28 (`docs/TAREAS_DEL_DUENO.md`).

## Pasos

| Paso | Qué | Cómo se sabe que está hecho |
|---|---|---|
| 0 | Plan, rama y decisiones (D-400, D-401) | Este documento |
| 1 | **Lo que queda de `PROBLEMAS.md`**: créditos (P-66), la versión y las capturas sin el botón del moderador (P-72), los documentos viejos (P-47) | Pruebas en `fase23`; los documentos al día |
| 2 | **El material de la tienda con el texto final** (lo que dejó la Fase 20): capturas, tráiler, clips y GIF por idioma con "the plant", sin la ayuda de F1; las características de la página contra lo que muestran las imágenes | `docs/beta/medidas/fase23/material_tienda.md`; cada imagen revisada |
| 3 | **Regresión completa**: todas las pruebas, las partidas de las Fases 10 a 16, las llamadas de dibujo de todas las vistas, los seis perfiles en la primera hora y los dos actos con un perfil | Los números en "Mediciones" |
| 4 | **Exportaciones**: el juego y la demo comprimidos (`tools/exportar/empaquetar.sh`, D-344), con su prueba de humo, y SteamPipe listo | `marketing/paquete_steam/builds/` |
| 5 | **Notas de la versión** (español e inglés) y el **paquete de Steam al día** (la guía, las fechas del Next Fest verificadas en la web de Steamworks, el kit de prensa) | `docs/NOTAS_VERSION.md`, `marketing/paquete_steam/` |
| 6 | **El jurado final** sobre la candidata (jugador nuevo y reseñador de Steam) | `docs/beta/jurado/fase23/` |
| 7 | **La lista del dueño** (`docs/TAREAS_DEL_DUENO.md`: una página, menos de 3 horas) y el cierre | El estado y la hoja de ruta al día |

## Lo hecho

### Paso 1
- **P-66 (créditos)**: el aviso de copyright de cada una de las tres fuentes a la vista y el texto de la licencia OFL
  una sola vez, detrás del botón "Ver el texto de la licencia" (antes, las tres licencias enteras llenaban la
  ventana). Los créditos nombran también Noto Sans Symbols 2, la fuente de los símbolos (Fase 21).
- **P-72 (la versión y el moderador)**: D-401: la candidata se llama ya **1.0.0** (archivo de Windows 1.0.0.2); las
  capturas (todo lo que usa `Settings.use_tool_defaults`) muestran el menú sin el botón del modo moderador. En la
  exportación final el botón no existe: `Moderator.is_available()` solo es verdadero en la versión de depuración o
  con `--moderador` (`tools/exportar/empaquetar.sh` exporta con `--export-release`).
- **P-47 (documentos viejos)**: el README dice el estado de la 1.0.0 (antes, la Fase 10) y dónde están los zip; la
  guía de pruebas con personas pone "v1.0.0" de ejemplo (antes "v0.12.0"); `docs/arte/medir_fps.md` dice seis lugares
  con la finca (cinco en la demo); notas en el plan de la Fase 13 (el contrato del supermercado no se hizo, D-289; la
  finca se ofrece desde el resumen), en D-201 (el último día de la demo sí se guarda) y en `docs/STEAM.md` (11 px de
  mayúsculas, no 16).
- **P-80 (bajos de la llegada a la finca, jurado de la Fase 22)**: el tablero dice "cajas para pagarlo: 2" (antes
  "cuesta en cajas: 2", que parecía un precio en cajas; sin plural detrás del número, P-24). Resaltar la estación va a
  `docs/IDEAS_DESPUES.md`.
- Pruebas: batería nueva `fase23`.

### Paso 2: el material de la tienda con el texto final
Lo hizo un agente aparte en la rama `fase-23-tienda` (unida a esta); el informe completo, con cada imagen revisada, está en
`docs/beta/medidas/fase23/material_tienda.md`.
- **Se volvió a sacar todo** con las herramientas de siempre: las 10 capturas en español y en inglés, el tráiler en los
  dos idiomas (ahora de 49 s), los 10 clips para redes y los 5 GIF de la página, **ahora uno por idioma**
  (`gifs/es/*_es.gif` y `gifs/en/*_en.gif`: Steam guarda todas las imágenes de la descripción en la misma carpeta y con
  el mismo nombre una pisaría a la otra). En inglés la finca dice "The plant" en todas las tomas; ninguna muestra la
  ayuda de F1 ni el botón del moderador.
- **Arreglos en las herramientas de captura** (no en el juego): la ayuda de F1 que volvía después de la primera venta,
  letreros cortados o montados unos sobre otros (la planta, el local, la plaza, el muelle del tráiler), el ánimo al
  40 % en el HUD del local, el panel vacío del modo construir y un pedido de matrimonio que tapaba la captura de la venta.
- **Las características de la página** quedaron solo con lo que muestran las imágenes; lo demás (Girón, la lluvia, el
  inspector, la subasta, el laboratorio, el final) va junto en "Y más por descubrir". Igual en el kit de prensa.
- Lo que queda es del juego y es bajo (va a la Fase 27): el renglón vacío del panel de abajo del modo construir, la mira
  en medio de la vista desde arriba y el letrero de un cliente que tapa un poco el del puesto en la captura 05.
- Pruebas: `fase20` 1.671 OK y `fase23` 1.684 OK, 0 fallos, después de unir la rama.

### Paso 4: las exportaciones
- **D-415**: los zip entran al repositorio con la segunda candidata (Fase 28), no ahora: las Fases 24 a 27 cambian el
  código y quedarían viejos. La exportación de esta candidata sí se probó: en la Fase 26, `tools/exportar/prueba_humo.sh`
  exporta el juego y la demo, los abre, juega un día entero, guarda y vuelve a abrir la partida, también con la
  configuración de la Steam Deck. El `.exe` de Windows no se pudo abrir aquí (Wine se cae al arrancar en esta máquina);
  eso queda para la prueba en un computador de verdad (`docs/TAREAS_DEL_DUENO.md`).

### Paso 5: notas de la versión y paquete de Steam
- `docs/NOTAS_VERSION.md` (español e inglés, en "usted"), la guía paso a paso, las fechas del Next Fest verificadas
  (D-402) y `docs/TAREAS_DEL_DUENO.md` al día.

## Mediciones (todas simuladas)

### Regresión (Paso 3)
- **Todas las pruebas** en una carpeta limpia (`fase-23`, después del Paso 1): **4.424 OK, 0 fallos** (incluye las 21
  partidas guardadas de las Fases 10 a 16, que cargan con su día y su plata: `tests/fase17_tests.gd`).
- **Llamadas de dibujo** (meta: todas bajo 450), ventana de 1280×720, calidad Media:

| Vista | Llamadas | | Vista (la finca llena, 8 líneas y 32 operarios) | Llamadas |
|---|---|---|---|---|
| Barrio, lleno (30 personas) | 251 | | Galpón | 242 |
| Plaza de mercado, llena | 263 | | Nave | 172 |
| Girón, lleno | 237 | | Planta | 387 |
| Floridablanca, llena | 229 | | Complejo | 250 |
| Noruega (primer acto), llena | 214 | | Patio | 389 |
| | | | Del patio al galpón | **405** (la más alta) |
| | | | Desde afuera | 391 |
| | | | Muelle | 84 |
| | | | Exportadora | 97 |
| | | | Vista desde arriba | 359 |

  (`tests/benchmark.tscn -- <zona> 30 medio llena` y `tests/medir_finca.tscn`; en la Fase 22, la más alta era 406.
  La pescadería por dentro no tiene escena en `benchmark`; desde la Fase 18 no se le agregó nada que se dibuje aparte:
  la marca dorada de las vitrinas, D-388, es un valor del material.)
- **La primera hora de los seis perfiles** con la candidata (`tests/bot_campaign.tscn`, 6 días, unos 60 a 68 minutos
  de juego; registros en `docs/beta/perfiles/fase23/`). Cada casilla: minuto de la primera venta · atascos de más de
  2 minutos.

| Perfil | Fase 18 (final) | Candidata | Los atascos |
|---|---|---|---|
| Novata casual | 0,8 · 2 | **0,8 · 1** | Día 4, sin nadie en la fila a las 12:58 (con los precios que el perfil pone mal a propósito) |
| Jugador de simuladores | 0,6 · 0 | **0,7 · 0** | — |
| Impaciente | 2,2 · 2 | **0,8 · 2** | Días 2 y 4, atendiendo: los cortes mal hechos del robot, que bota el pescado (en el juego la tabla hace solo los pasos del pedido) |
| Solo mando | 0,7 · 0 | **0,7 · 0** | — |
| Steam Deck | 0,7 · 0 | **0,7 · 0** | — |
| Completista | 0,6 · 0 | **0,7 · 0** | — |

  Sin errores del motor en ninguno. La primera venta, en los seis antes de 5 minutos; los atascos, los mismos de la
  Fase 18 o menos, y por las mismas causas del robot.
- **Los dos actos con un perfil**: los miden las corridas de la Fase 24 (la novata y el jugador de simuladores, los
  dos actos enteros) con este mismo código del juego; lo único que cambia allí es el robot (D-414). Los números están en
  `docs/fases/FASE_24.md`.

## El jurado final (Paso 6, simulado)
Dos agentes que no hicieron el trabajo, con las capturas, el tráiler, los GIF, la página, los registros de los robots y
los textos (`docs/beta/jurado/fase23/`). Nadie jugó.

| Papel | Notas | Lo más grave | Qué se hizo |
|---|---|---|---|
| Reseñador exigente de Steam | **Recomendado** (antes: No recomendado). Listo para la tienda **4/5**; arte **3/5**; US$14,99 justo con descuento de lanzamiento | Nadie había medido que un jugador lento termine el primer acto con esta versión; la toma "Then cross the ocean" del tráiler en inglés; "PESCADERÍ / A" partido en la captura 05; la planta por dentro plana en la 04 | La medición es la Fase 24; el material va a P-83 (se rehace una vez con las caras nuevas, Fase 27); "market hall" en las notas (P-84) |
| Jugador nuevo | Primera hora **4/5**; ganas de seguir **3/5**; la llegada a la finca **4/5** | El jugador lento no gana plata; vender la pescadería de un clic; "Fin del juego" en la zona de Noruega | Fase 24 (ritmo y D-416); D-417 (P-82) |

## Cierre
- Pasos 1, 2, 3, 5 y 6 hechos; el 4 (los zip) va a la Fase 28 (D-415) y el 7 (la lista final del dueño) también, con
  la segunda candidata.
- Problemas nuevos: P-82 (arreglado en la Fase 24), P-83 (Fase 27), P-84.
