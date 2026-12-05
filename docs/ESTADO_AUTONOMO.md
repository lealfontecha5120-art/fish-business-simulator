# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase y paso**: **Fase 20**, Pasos 4 a 9, rama `fase-20`; plan en `docs/fases/FASE_20.md` (fechas del Next Fest
  verificadas). **Fase 19 cerrada** (rama `fase-19`, con su regresión de D-340 anotada y unida a `fase-20`).
- **Fases 17 y 18 cerradas** y unidas a las siguientes.
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Ramas**: `fase-16` a `fase-19` (cerradas), `fase-20` (en curso).
- **Último commit**: ver `git log -1` en la rama de la fase más alta.

## Hecho
- Fases 16 a 19: ver sus `docs/fases/FASE_N.md`.

## Falta
1. Fase 20 (ver "Lo hecho" en `FASE_20.md`). Hecho: Pasos 0 a 3 (D-341; el arte del segundo acto, D-342, unido; la
   demo; la página), `tools/medir_mi_pc.bat`, borradores, respuestas del Next Fest, SteamPipe (D-343), la guía paso a
   paso, y `STEAM.md`/`EXPORTAR.md` al día. **Falta**:
   - Pasos 4 a 6 (P-17, P-18): un agente trabaja el tráiler, los clips, las capturas por idioma, las cápsulas y el kit
     de prensa en la rama `fase-20-tienda` (carpeta `wt20_tienda`). Revisar sus hojas de contacto y archivos, unirlo a
     `fase-20` y correr todas las pruebas. Si la carpeta se perdió, seguir desde lo que tenga la rama remota.
   - Paso 7: exportar el juego y la demo con el código final y comprimirlos en `marketing/paquete_steam/builds/`
     (probado: unos 43,5 MB cada uno, caben en git); prueba de humo de los dos.
   - Paso 8: el jurado (reseñador, jugador nuevo con la cápsula sola, traductor) hasta 3 rondas. Paso 9: cierre.
2. Fases 21 a 23 (ver `docs/ROADMAP.md` y `docs/beta/PROBLEMAS.md`, columna "Fase"). P-79 (nuevo) va a la Fase 22.

## Siguiente paso
- Revisar y unir `fase-20-tienda` (Pasos 4 a 6); después el Paso 7 (exportar a `marketing/paquete_steam/builds/`).

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
