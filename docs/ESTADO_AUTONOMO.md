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
1. La regresión de D-340 (la novata en los dos actos; el jugador de simuladores ya terminó: plaza el día 3, pescadería el
   16, casa el 30, 10 h a los 60 días) corre en la carpeta temporal de la sesión (`f19_d340/`). Cuando termine,
   anotar sus números en `FASE_19.md` ("Regresión después de D-340") en `fase-19` y unirla a `fase-20`.
2. Fase 20 (ver "Lo hecho" en `FASE_20.md`). Hecho: Paso 0, Paso 1 (D-341), la demo (P-15, P-51), la página
   (P-19, P-48, P-30), `tools/medir_mi_pc.bat` (P-31), borradores, respuestas del Next Fest, SteamPipe (D-343) y la
   guía paso a paso. **Falta**:
   - Paso 2 (P-03): un agente trabaja el arte del segundo acto en la rama `fase-20-arte` (carpeta `wt20_arte`).
     Revisarlo (capturas y llamadas de dibujo), unirlo a `fase-20` y correr todas las pruebas. Si la carpeta se perdió
     y la rama no tiene commits nuevos, hacer el arte en `fase-20` (exportadora llena, montañas con forma, aurora en
     cortinas, muelle y barcos, cada línea con su color).
   - Pasos 4 y 5 (P-17, P-18): el tráiler nuevo (tomas de la finca y tomas jugando de verdad, con sonido), los clips
     para redes, las capturas por idioma con interfaz y las cápsulas nuevas (también `fondo_pagina_1438x810`,
     `icono_comunidad_184x184` y las imágenes del anuncio 800×450 y 1920×622), todo en `marketing/paquete_steam/`.
   - Paso 7: exportar el juego y la demo, comprimirlos en `marketing/paquete_steam/builds/` (ver si caben en git:
     menos de 50 MB cada uno) y el kit de prensa en HTML.
   - Paso 8: el jurado (reseñador, jugador nuevo con la cápsula sola, traductor) hasta 3 rondas. Paso 9: cierre.

## Siguiente paso
- Revisar y unir el arte de `fase-20-arte` (Paso 2); después, los Pasos 4 y 5.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
