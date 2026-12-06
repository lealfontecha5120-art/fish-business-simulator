# Estado del modo autónomo (Fases 17 a 28)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Las Fases 17 a 28 están cerradas** (`docs/PROMPT_FASES_24_A_28.md` terminado). La rama más alta es **`fase-28`**:
  une `fase-23`, `fase-24`, `fase-27` (que trae la 25 y la 26) y `fase-28-tienda`. Nada se unió a `main` (eso lo
  decide el dueño).
- La segunda candidata: versión 1.0.0 (archivo 1.0.0.3), el juego y la demo exportados y comprimidos en
  `marketing/paquete_steam/builds/` (del código de `7f0c268`, con su prueba de humo), el material de la tienda con el
  código final y `docs/TAREAS_DEL_DUENO.md` reescrita (6 tareas, 2 h 50 min sin la prueba con personas).
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).

## Hecho
- Fases 16 a 28: ver sus `docs/fases/FASE_N.md`.

## Falta (de Claude)
- Nada del plan. Quedan abiertos, para después del lanzamiento: P-89 (los tramos largos de la novata en el primer
  acto), P-85 a P-88 (caras y Girón) y dos detalles de P-83 (material de la tienda), en `docs/beta/PROBLEMAS.md`.

## Siguiente paso
- **Esperar al dueño.** Su lista es `docs/TAREAS_DEL_DUENO.md`. Cuando deje los resultados de la prueba con personas
  en `docs/beta/personas/` (tarea 2, obligatoria antes del 10 de mayo de 2027) o los pase a Claude: leerlos con
  `docs/PRUEBAS_JUGADORES.md`, abrir una rama `fase-29` desde `fase-28`, arreglar lo que salga (de lo más grave a lo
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
