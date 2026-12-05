# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase 20 cerrada** (aspecto 5 cumplido; unida a `fase-21` y `fase-22`). Lo que queda para la Fase 23 está al final
  de `docs/fases/FASE_20.md` (capturas y GIF con el texto final, los zip).
- **Fase 21** (rama `fase-21`): falta anotar el robot Solo mando del primer acto con D-361 (cinco escalones de tono;
  corre en `f21/mando3/` de la carpeta temporal; si se perdió, volver a correrlo desde el commit 78748e2 o posterior),
  el resumen y las mediciones de después, todas las pruebas y cerrar.
- **Fase 22** (rama `fase-22`, la más alta): aspecto 8 cumplido (jugador nuevo 4/5, primera caja antes de 5 min);
  aspecto 10 cumplido (traductor: 0 altos; accesibilidad 4/5 con daltonismo, tamaño de texto y subtítulos completos y
  probados). Aspecto 9: el cliente del día (D-393) se mide con 40 días del jugador de simuladores en
  `f22/variedad2/` (antes: 10 de 39 días iguales al anterior, 0 semanas sin nada nuevo). Falta: esa medición, todas
  las pruebas, las llamadas de dibujo, las partidas viejas, el resumen y cerrar.
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Último commit**: ver `git log -1` en la rama de la fase más alta.

## Hecho
- Fases 16 a 20: ver sus `docs/fases/FASE_N.md`. Fases 21 y 22: "Lo hecho" en sus documentos.

## Falta
1. Cerrar la Fase 21 y unirla a `fase-22`; cerrar la Fase 22.
2. Fase 23 (candidata): regresión completa, capturas y GIF con el texto final, exportaciones en el repositorio,
   notas de la versión, el paquete de Steam al día y `docs/TAREAS_DEL_DUENO.md`.

## Siguiente paso
- Esperar los dos robots (`f21/mando3/progreso.txt` y `f22/variedad2/progreso.txt` dicen "terminan"), anotar sus
  resultados en `FASE_21.md` y `FASE_22.md` y cerrar las dos fases.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
