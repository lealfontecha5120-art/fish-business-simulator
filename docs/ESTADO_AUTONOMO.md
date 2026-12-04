# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase y paso**: **Fase 20**, Paso 0 (medir antes), rama `fase-20`; plan en `docs/fases/FASE_20.md` (fechas del Next
  Fest verificadas). **Fase 19 cerrada** (rama `fase-19`). Decisiones de la fase: D-325 a D-340. Aspecto 3 cumplido (el
  jurado de sensación, simulado, dio 4 de 5). Aspecto 4 mejorado sin llegar a la meta en las tres vueltas (explicado en
  `FASE_19.md`). El jurado de economía dio 3 de 5 y lo que pidió está en D-340.
- **Fases 17 y 18 cerradas** y unidas a las siguientes.
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Ramas**: `fase-16` a `fase-19` (cerradas), `fase-20` (en curso).
- **Último commit**: ver `git log -1` en la rama de la fase más alta.

## Hecho
- Fases 16 a 19: ver sus `docs/fases/FASE_N.md`.

## Falta
1. La regresión de D-340 (la novata en los dos actos y el jugador de simuladores 60 días en el primero) corre en la
   carpeta temporal de la sesión (`f19_d340/`). Cuando termine, anotar sus números en `FASE_19.md` ("Regresión después
   de D-340") en `fase-19` y unirla a `fase-20`. Si la carpeta se perdió, volver a correrla con los comandos de abajo
   (`bot_campaign` 120 días con `perfil=novata`, `bot_tycoon` 90 días con `perfil=novata` y `bot_campaign` 60 días
   con `perfil=simuladores`, cada una con su `registro=`).
2. Fase 20, Paso 0: medir antes (la prueba de la cápsula con un agente que no conoce el juego, la demo exportada con
   su prueba de humo, el estado del tráiler y de la página) y seguir con los Pasos 1 a 9 de `FASE_20.md`.

## Siguiente paso
- El punto 2 de "Falta" (el 1 corre solo).

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
