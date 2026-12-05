# Estado del modo autónomo (Fases 17 a 28)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- El dueño pidió seguir con las Fases 24 a 28 (`docs/PROMPT_FASES_24_A_28.md`). Varias ramas a la vez (D-400, D-410);
  la más alta es **`fase-28`** (sale de `fase-27` y ya une `fase-23` y `fase-24`). **Las Fases 17 a 23 y 25 a 27 están
  cerradas** (la 27 con 3,5/5 de 4: P-85 a P-88 abiertos).
- **Fase 24** (`fase-24`): el ritmo. Hechos D-414, D-416 a D-419, D-430 (el final del segundo acto más cerca: el jugador
  de simuladores termina los dos actos en 18:51 h) y D-431 (once metas chicas al final del primer acto y cinco de cajas).
  Falta solo la **ronda final**: los dos perfiles en los dos actos con el código 581d2e3, corriendo en
  `f24/ronda4/` de la carpeta temporal (`progreso.txt` dice "termina" de cada uno). Si quedan tramos de más de 30
  minutos, anotarlos y cerrar (es la ronda 3 de 3).
- **Fase 28** (`fase-28`): unidas 23, 24 y 27. Corriendo: la batería completa (`f28/todas1.log`), partidas guardadas con
  el código de cada fase de la 17 a la 27 (`f28/partidas/`, para la prueba de carga) y un agente que rehace el material
  de la tienda en la rama `fase-28-tienda` (P-83; informe en `docs/beta/medidas/fase28/material_tienda.md`).
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).

## Hecho
- Fases 16 a 23 y 25 a 27: ver sus `docs/fases/FASE_N.md`. Fase 24: "Lo hecho" y las rondas en su documento.

## Falta
1. Fase 24: la ronda final, su registro en `docs/beta/perfiles/fase24/`, `FASE_24.md` cerrada, ROADMAP 24 ✅; unir otra
   vez `fase-24` a `fase-28`.
2. Fase 28: copiar las partidas de las Fases 17 a 27 a `tests/datos/partidas_faseN/` y extender la prueba de carga
   (`tests/fase17_tests.gd`, ahora 10 a 16) a una prueba de la Fase 28 de 10 a 27; llamadas de dibujo bajo 450; los seis
   perfiles en los dos actos; unir `fase-28-tienda`; los zip (D-415, `tools/exportar/empaquetar.sh`); notas de la
   versión (caras, Girón, confirmación de vender, precios nuevos del segundo acto, metas chicas); paquete de Steam; la
   lista final del dueño (6 tareas, menos de 3 h, la prueba con 5 personas **obligatoria antes del 10 de mayo de 2027**);
   `FASE_28.md`; ROADMAP 28 ✅.

## Siguiente paso
- Esperar la batería completa de `fase-28` (arreglar lo que falle), las partidas de `f28/partidas/` y la ronda final
  de la Fase 24; mientras, escribir la prueba de carga de 10 a 27 y `docs/fases/FASE_28.md`.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
