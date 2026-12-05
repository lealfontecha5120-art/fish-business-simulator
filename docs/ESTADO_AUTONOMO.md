# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase y paso**: dos fases abiertas a la vez (D-350).
  - **Fase 20** (rama `fase-20`): `fase-20-tienda` ya unida (tráiler, capturas, cápsulas, clips, kit de prensa);
    todas las pruebas en verde (4.088 OK); el juego y la demo exportados con su prueba de humo (D-344: los zip entran
    con la candidata; `tools/exportar/empaquetar.sh`). Jurado ronda 1: traductor 4/5 (arreglado), reseñador 3/5, la
    cápsula sola acierta de qué trata (3/5 para hacer clic). **Ronda 2 en curso**: el agente de la tienda rehace en
    `fase-20-tienda` las capturas de Noruega, el comienzo del tráiler, el orden de las capturas y los GIF; la cápsula
    principal se rehace en `fase-20` (`tools/marketing/capture_capsula.gd`: sin el "+$21,30" detrás del logo y el
    vendedor atendiendo).
  - **Fase 21** (rama `fase-21`, sale de `fase-20`): sonido e interfaz. Aspecto 6 cumplido (con un arreglo más: el
    acierto de la máquina con su propio sonido de 7 tomas, porque el robot Solo mando oía cada toma del "listo" 12
    veces por minuto al final del segundo acto; se vuelve a medir en `f21/mando2/`). Aspecto 7 no cumplido en tres
    vueltas (ver `FASE_21.md`). Solo mando: el segundo acto terminado (final el día 129, sin atascos ni errores); el
    primero sigue corriendo en `f21/mando/`.
- **Fases 17 a 19 cerradas** y unidas a las siguientes.
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Ramas**: `fase-16` a `fase-19` (cerradas), `fase-20`, `fase-20-tienda` y `fase-21` (en curso).
- **Último commit**: ver `git log -1` en la rama de la fase más alta.

## Hecho
- Fases 16 a 19: ver sus `docs/fases/FASE_N.md`. Fase 20 y 21: ver "Lo hecho" en sus documentos.

## Falta
1. **Fase 20**: ronda 2 del jurado (unir `fase-20-tienda` otra vez, la cápsula nueva, `capsulas.py`; poner los GIF en
   `docs/TIENDA_STEAM.md`; volver a pasar al reseñador y la prueba de la cápsula), `PROBLEMAS.md` (P-17, P-18 y lo
   demás de la fase), resumen y mediciones de después en `FASE_20.md`, hoja de ruta, cerrar. Después, unir `fase-20` a
   `fase-21`.
2. **Fase 21**: anotar los resultados de Solo mando (los dos actos) y la medición nueva del sonido en la finca;
   resumen para el dueño y mediciones de después; todas las pruebas; llamadas de dibujo (`medir_finca`); partidas de
   las Fases 10 a 16; hoja de ruta; cerrar.
3. Fases 22 y 23.

## Siguiente paso
- Esperar el agente de la tienda (ronda 2) y la cápsula nueva; mientras, cerrar los documentos de la Fase 21.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
