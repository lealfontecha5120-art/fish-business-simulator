# Estado del modo autónomo (Fases 17 a 28)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- El dueño pidió seguir con las Fases 24 a 28 (`docs/PROMPT_FASES_24_A_28.md`). Varias ramas a la vez (D-400, D-410);
  la más alta es `fase-27`. **Las Fases 17 a 23, 25 y 26 están cerradas** (la 23 con su jurado final: el reseñador
  pasa a "Recomendado").
- **Fase 24** (`fase-24`): el ritmo. Hechos D-414 (el error de corte del robot cuesta tiempo, no el pescado), D-416
  (la lista para abrir la pescadería dice desde cuánto se consigue cada cosa; el robot amuebla con lo más barato) y
  D-417 (vender un local pide una segunda pulsada). Mediciones en la carpeta temporal: `f24/novata2/` (la novata,
  primer acto, código 576cdb7, antes de D-416) y `f24/runs/` (el jugador de simuladores en los dos actos y la novata en
  el segundo, también con 576cdb7). En la novata, los tramos de más de 30 minutos están entre los días 19 y 39 (ahorrar
  para el local y para los muebles); D-416 ataca el segundo. Falta: metas chicas para los días 19 a 25 y lo que salga
  antes de Noruega y de la exportadora; volver a medir con el código nuevo; `docs/balance/` al día; cerrar.
- **Fase 27** (`fase-27`, sale de `fase-26`): un agente hace las caras con gesto y el fondo de Girón (decisiones
  D-420 a D-429, problemas desde P-85); el material de la tienda NO se rehace ahí, sino una sola vez al final (P-83).
- **Fase 28** (segunda candidata): sin empezar. Unir 23 a 27; rehacer el material de la tienda (P-83); los zip
  (D-415); la lista final del dueño con la prueba con personas obligatoria antes del 10 de mayo de 2027.
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).

## Hecho
- Fases 16 a 23, 25 y 26: ver sus `docs/fases/FASE_N.md`. Fase 24: "Lo hecho" en su documento.

## Falta
1. Fase 24: metas chicas, medir otra vez (novata y simuladores, los dos actos), cerrar.
2. Fase 27: revisar lo que entregue el agente, unirla.
3. Fase 28: todo (ver arriba).

## Siguiente paso
- Cuando termine la novata (`f24/novata2/progreso.txt` dice "terminan"), ver los tramos antes de Noruega, poner las
  metas chicas en `fase-24` y lanzar otra vez la novata y el jugador de simuladores con el código nuevo.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
