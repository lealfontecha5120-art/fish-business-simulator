# Estado del modo autónomo (Fases 17 a 29)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Las Fases 17 a 29 están cerradas.** La rama más alta es **`fase-29`** (sale de `fase-28`): lo que quedó abierto
  después de la segunda candidata (P-85 a P-89, P-81, P-83 y P-88; D-439 a D-443). Nada se unió a `main` (eso lo
  decide el dueño).
- El juego y la demo, exportados otra vez con el código de la Fase 29 y su prueba de humo, en
  `marketing/paquete_steam/builds/`; las 20 capturas de la tienda, otra vez. `docs/TAREAS_DEL_DUENO.md` no cambió
  (6 tareas, 2 h 50 min sin la prueba con personas).
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).

## Hecho
- Fases 16 a 29: ver sus `docs/fases/FASE_N.md`.

## Falta (de Claude)
- Nada del plan. Abiertos, para mirar con la prueba con personas: P-89 (mejorado: a la novata le quedan tramos de 31
  a 45 minutos en el primer acto, que cambian de lugar en cada partida) y P-85 (mejorado; no se volvió a pasar por el
  jurado). En `docs/beta/PROBLEMAS.md`.

## Siguiente paso
- **Esperar al dueño.** Su lista es `docs/TAREAS_DEL_DUENO.md`. Cuando deje los resultados de la prueba con personas
  en `docs/beta/personas/` (tarea 2, obligatoria antes del 10 de mayo de 2027) o los pase a Claude: leerlos con
  `docs/PRUEBAS_JUGADORES.md`, abrir una rama `fase-30` desde `fase-29`, arreglar lo que salga (de lo más grave a lo
  menos), volver a correr todas las pruebas y `tools/exportar/empaquetar.sh`, y subir los zip nuevos.
- Si el dueño no pide nada, no hay nada más que hacer: el contenido está congelado.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
