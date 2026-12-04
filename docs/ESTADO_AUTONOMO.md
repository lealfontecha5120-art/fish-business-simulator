# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase y paso**: **Fase 19**, Paso 8 (medir después) casi terminado, rama `fase-19`. Decisiones de la fase: D-325 a
  D-339. **Aspecto 3 cumplido**: el jurado de sensación (simulado) dio 4 de 5 en la ronda 3. **Aspecto 4**: el primer
  acto no cumple la meta en las tres vueltas permitidas (explicado en `FASE_19.md`: la novata simulada ya no se traba
  por reputación, pero gana poco y espera horas para el local); el segundo acto de la tercera vuelta corre
  (`f19_v3/novata_acto2.md` en la carpeta temporal de la sesión). Jurado "jugador nuevo": 3,5 de 5 (D-339 arregla lo
  que pidió de esta fase).
- **Fase 17 cerrada** y unida a `fase-18` y `fase-19`. **Fase 18 cerrada**.
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Ramas**: `fase-16`, `fase-17` y `fase-18` (cerradas), `fase-19` (en curso).
- **Último commit**: ver `git log -1` en `fase-19`.

## Hecho
- Fases 16, 17 y 18: ver sus `docs/fases/FASE_N.md`. Fase 19: ver `FASE_19.md` (tablas de mediciones y lo hecho).

## Falta (Fase 19)
1. Leer el segundo acto de la tercera vuelta (tramos de más de 30 minutos, cuándo llegan la flota, la exportadora, las
   rutas y el final) y anotarlo en `FASE_19.md`. Si la carpeta temporal se perdió, volver a correrlo:
   `godot --headless --path . res://tests/bot_tycoon.tscn -- 90 <robot.md> 8 perfil=novata registro=<md>` (unas 2 h).
2. El jurado de economía y ritmo (con los registros de la novata en los dos actos y `docs/balance/TYCOON.md`).
3. Cerrar: el resumen para el dueño en `FASE_19.md`, los estados de P-01, P-02, P-12, P-14 y P-65 en
   `docs/beta/PROBLEMAS.md` (P-13, P-29 y P-64 ya están), la hoja de ruta (19 ✅), este archivo; crear `fase-20` desde
   `fase-19` y escribir su plan (aspecto 5 y la demo del Next Fest: verificar en la web de Steamworks las fechas).

## Siguiente paso
- El punto 1 de "Falta".

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
