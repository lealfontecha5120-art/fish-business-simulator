# Fase 23: la candidata a lanzamiento

> Séptima y última fase del modo autónomo. Rama `fase-23`, que sale de `fase-22` (D-400: empieza mientras las Fases 21
> y 22 esperan a sus últimos robots; trae lo que les falte cuando cierren). Toma lo que queda abierto en
> `docs/beta/PROBLEMAS.md` para la Fase 23 (P-41, P-47, P-66, P-72) y lo que dejó la Fase 20 para la versión
> candidata. Las reglas de siempre: pruebas en verde con pruebas nuevas para lo nuevo, todas las vistas bajo 450
> llamadas de dibujo, las partidas de las Fases 10 a 16 cargan, textos en español e inglés, solo licencias CC0, CC-BY
> u OFL, contenido congelado. Todo lo que se mide con "jugadores" o "jurado" es **simulado** (robots y agentes que no
> hicieron el trabajo).

## Resumen para el dueño

**Estado: en curso.**

**Qué tiene que hacer usted ahora**: nada.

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
