# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Tres fases abiertas a la vez** (D-350, D-370). La rama más alta es `fase-22`.
  - **Fase 20** (rama `fase-20`): todo unido y probado (4.088 OK); el juego y la demo exportados con su prueba de humo
    (D-344: los zip entran con la candidata; `tools/exportar/empaquetar.sh`). Jurado ronda 1: traductor 4/5, reseñador
    3/5, la cápsula sola acierta. **Ronda 2**: la cápsula sin el "+$21,30" (hecho en `fase-20`); el agente de la
    tienda rehace en `fase-20-tienda` las capturas de Noruega, el comienzo del tráiler, el orden de las capturas, los
    GIF y el kit de prensa. Falta: unir `fase-20-tienda` otra vez, poner los GIF en `docs/TIENDA_STEAM.md` (y "a little
    something extra" para la ñapa, como el juego), volver a pasar al reseñador y la prueba de la cápsula, y cerrar.
  - **Fase 21** (rama `fase-21`): aspecto 6 con un arreglo más (D-360: escalones de tono y el sonido propio de la
    máquina) que se vuelve a medir con el robot Solo mando en los dos actos (`f21/mando2/` en la carpeta temporal; si se
    perdió, volver a correrlo desde el commit 67db9c4 o posterior). Aspecto 7: Solo mando termina los dos actos;
    lo de "nada cortado" no se cumple (ver `FASE_21.md`). Falta: anotar la medición nueva, resumen, todas las pruebas,
    cerrar.
  - **Fase 22** (rama `fase-22`): el inglés (D-371 a D-377), toda la accesibilidad de la lista (D-380 a D-388),
    la finca en su tarjeta (D-389), la reputación por la inspección o la reseña (D-390), la espiral de la poca plata
    (D-391) y P-71 revisado. Corriendo: 40 días del jugador de simuladores para la variedad (`f22/variedad/`) y el
    jurado traductor (ronda 1). Falta: la variedad, medir después (novata en los dos actos, la llegada a la finca),
    jurado de accesibilidad y jugador nuevo con capturas, cerrar.
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Ramas**: `fase-16` a `fase-19` (cerradas), `fase-20`, `fase-20-tienda`, `fase-21`, `fase-22` (en curso),
  `fase-22-ingles` (ya unida a `fase-22`).
- **Último commit**: ver `git log -1` en la rama de la fase más alta.

## Hecho
- Fases 16 a 19: ver sus `docs/fases/FASE_N.md`. Fases 20 a 22: ver "Lo hecho" en sus documentos.

## Falta
1. Cerrar la Fase 20 (arriba) y unirla a `fase-21`; cerrar la Fase 21 y unirla a `fase-22`.
2. Fase 22: lo de arriba, medir después, jurado (traductor, accesibilidad, jugador nuevo con la llegada a la finca),
   cerrar.
3. Fase 23 y `docs/TAREAS_DEL_DUENO.md`.

## Siguiente paso
- Cuando terminen: el agente de la tienda (unir `fase-20-tienda`, la ronda 2 del reseñador y la cápsula, cerrar la
  Fase 20), los robots Solo mando (anotar en `FASE_21.md` y cerrar la Fase 21) y la variedad (Fase 22). Mientras:
  el jurado traductor de la Fase 22 y sus arreglos.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
