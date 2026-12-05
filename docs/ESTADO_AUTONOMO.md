# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Tres ramas abiertas a la vez** (D-350, D-370, D-400). La más alta es `fase-23`.
- **Fase 21** (rama `fase-21`): documentos cerrados (resumen, hoja de ruta). Falta anotar el robot Solo mando del
  primer acto con D-361 (corre en `f21/mando3/` de la carpeta temporal; si se perdió, volver a correrlo desde el commit
  78748e2 o posterior: `bot_campaign.tscn -- 120 0 7 <informe> 4 seguir perfil=mando registro=<md>`) en la tabla
  "Solo mando" de `FASE_21.md`, copiar su registro a `docs/beta/perfiles/fase21/mando/acto1_con_D361.md` y unir
  `fase-21` a `fase-22`.
- **Fase 22** (rama `fase-22`): aspectos 8 y 10 cumplidos. Aspecto 9: falta la medición de 40 días del jugador de
  simuladores con el cliente del día (D-393), en `f22/variedad2/` (`bot_campaign.tscn -- 40 0 7 <informe> 4 seguir
  perfil=simuladores registro=<md>` desde 44a3129 o posterior); después, el resumen, la hoja de ruta y cerrar.
- **Fase 23** (rama `fase-23`, sale de `fase-22`): hechos P-66, P-72 (versión 1.0.0), P-47, las notas de la versión,
  las fechas del Next Fest según Steamworks (D-402) y `docs/TAREAS_DEL_DUENO.md`. Todas las pruebas: 4.424 OK, 0
  fallos. El material de la tienda se vuelve a grabar en `fase-23-tienda` (agente aparte; informe en
  `docs/beta/medidas/fase23/material_tienda.md` cuando termine).
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Último commit**: ver `git log -1` en la rama de la fase más alta.

## Hecho
- Fases 16 a 20: ver sus `docs/fases/FASE_N.md`. Fases 21, 22 y 23: "Lo hecho" en sus documentos.

## Falta
1. Cerrar las Fases 21 y 22 (arriba) y traerlas a `fase-23`.
2. Fase 23: unir `fase-23-tienda`; las llamadas de dibujo del primer acto (`tests/benchmark.tscn -- <zona> 30 medio
   llena`; la finca ya: 405 como máximo); la primera hora de los seis perfiles con la candidata; los zip
   (`tools/exportar/empaquetar.sh`, D-344: entran ahora) y su prueba de humo; el jurado final (jugador nuevo y
   reseñador de Steam); el resumen de `FASE_23.md`, la hoja de ruta y cerrar.

## Después de la Fase 23
- El dueño pidió seguir con más fases: el encargo está en `docs/PROMPT_FASES_24_A_28.md` (ritmo de los finales, el
  texto en la Deck y guardar a mitad del día, personas y hardware, arte, y una segunda candidata).

## Siguiente paso
- Esperar los dos robots y el agente de la tienda; mientras, medir las llamadas de dibujo del primer acto.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
