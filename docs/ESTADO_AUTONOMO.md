# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase y paso**: Fase 17 (beta congelada y auditoría), Pasos 0 y 1 hechos. Siguiente: Paso 2.
- **Ojo**: otra sesión de Claude subió a `fase-17` el estilo caricatura de los pescados (commit `c09d6b3`, ahora el
  Paso 1, D-312). Se unió con este trabajo (merge, sin forzar nada). Antes de subir, siempre `git fetch` y, si la
  rama remota avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Rama**: `fase-17` (sale de `fase-16`).
- **Último commit**: el de este archivo (ver `git log -1` en `fase-17`).
- **La Fase 16** (versión 1.0) está en su **revisión independiente, ronda 2**: la ronda 1 no pasó y sus diez
  hallazgos se corrigieron en `fase-16` (commits `71bb40c` y `598589c`, decisión D-311). Si la ronda 2 encuentra algo,
  se corrige en `fase-16` y se une a `fase-17` con `git merge fase-16`. Cuando pase, la hoja de ruta marca la 16 con ✅.

## Hecho
- Fase 16: Pasos 1 a 7, la ronda 1 de la revisión con sus arreglos y la partida completa del segundo acto con el
  robot (100 días en la finca, sin errores; el final a unas 13 horas de segundo acto).
- Fase 17, Paso 0: leídos los documentos (ver `docs/fases/FASE_17.md`), el plan de la fase, este archivo y la hoja de
  ruta con las Fases 17 a 23.
- Fase 17, Paso 1 (otra sesión): el estilo caricatura de los pescados, con sus 26 pruebas en la batería `fase17`.

## Falta (Fase 17)
1. Paso 2: la versión `1.0.0-beta.1` (menú, registro de la sesión, informe de errores y exportaciones), las partidas
   de las Fases 15 y 16 como pruebas (`tests/datos/partidas_fase15` y `partidas_fase16`) y una prueba que carga las de
   las Fases 10 a 16. Partidas candidatas que dejaron los robots: la del robot de la Fase 15 que vendió la empresa
   (versión 4, día 138, 24 socios) y la del robot largo de la Fase 16 (versión 4, día 157, la exportadora y el final).
2. Paso 3: los seis perfiles de jugador sintético sobre `tests/bot_primera_hora`, `bot_campaign` y `bot_tycoon`.
3. Paso 4: los dos actos con los seis perfiles, en segundo plano.
4. Paso 5: la revisión visual completa (1920×1080 y 1280×800, español e inglés, texto al 100 y al 120 %).
5. Paso 6: las 140 decisiones "por aprobar" (D-171 a D-310).
6. Paso 7: el jurado (jugador nuevo, reseñador de Steam, accesibilidad, traductor de inglés, economía).
7. Paso 8: `docs/beta/PROBLEMAS.md`, `docs/IDEAS_DESPUES.md`, la línea base y el cierre.

## Siguiente paso
**Fase 17, Paso 2**: cambiar la versión a `1.0.0-beta.1` (`project.godot` → `config/version`; las exportaciones de
Windows en `export_presets.cfg` piden un número: `1.0.0.1`), anotar la decisión (D-313) y comprobar que el menú, el
registro de la sesión y el informe de errores (F8) la muestran; copiar las dos partidas de arriba a
`tests/datos/partidas_fase15/` y `tests/datos/partidas_fase16/`, y agregar a `tests/fase17_tests.gd` (la batería `fase17`, que ya existe con las pruebas
del estilo caricatura) la prueba de que cargan las partidas de las Fases 10 a 16.
Después: todas las baterías, las dos pruebas de humo, commit y push.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
