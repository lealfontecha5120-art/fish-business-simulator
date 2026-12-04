# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase y paso**: **Fase 19** (aspectos 3 y 4), rama `fase-19`, Paso 8 (medir después), **tercera vuelta**. Hechos:
  Pasos 1 a 7 (D-325 a D-330) y, en las vueltas 2 y 3, D-331 (paciencia según la fila), D-332 (un precio caro baja la
  reputación pocas veces por día), D-333 (los clientes nuevos llegan de a uno), D-334 (17 metas chicas al final de la
  lista de cada acto) y D-335 (lo que pidió el jurado de sensación en la ronda 1, que dio 3 de 5). El simulador de la
  finca compra las rutas (final el día 79) y `docs/balance/TYCOON.md` está al día.
- **Corriendo** (carpeta temporal de la sesión, se pierde si se reinicia): la novata en los dos actos con todo
  (`f19_v3/`), la ronda 2 del jurado de sensación (`jurado19b/sensacion.md`) y, de la Fase 17, el segundo acto del
  completista (`perfiles_largo/`; el de mando y el de Deck ya terminaron).
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Ramas**: `fase-16` (cerrada), `fase-17`, `fase-18` (cerrada), `fase-19` (en curso).
- **Último commit**: ver `git log -1` en `fase-19`.

## Hecho
- Fases 16, 17 (salvo sus últimas mediciones) y 18: ver sus `docs/fases/FASE_N.md`. Fase 19: ver `FASE_19.md`.

## Falta
1. Fase 19: leer la tercera vuelta de la novata (tramos de más de 30 minutos en los dos actos; si siguen, una vuelta
   más es la última permitida: anotar por qué y dejar la mejor versión); la ronda 2 del jurado de sensación (si queda
   bajo 4, arreglar y ronda 3); el jurado de economía y ritmo y el de jugador nuevo; medir los seis perfiles en la
   primera hora (`bot_primera_hora`, para no romper la Fase 18), la prueba de estrés y las llamadas de dibujo; cerrar
   (FASE_19, `docs/beta/PROBLEMAS.md`, hoja de ruta, este archivo) y crear `fase-20`.
2. Fase 17: documentar el segundo acto de los seis perfiles (Paso 4: `limpiar_tramos.py`, copiar a
   `docs/beta/perfiles/`, `docs/beta/notas/perfiles.md`), cerrarla y unir `fase-17` a `fase-18` y `fase-19`.

## Siguiente paso
- Esperar `f19_v3/progreso.txt` ("termina" de los dos) y comparar con las vueltas anteriores (tabla en `FASE_19.md`,
  "Mediciones"). Si la sesión se cortó y se perdió la carpeta temporal: volver a correr la novata con el comando de
  `FASE_19.md` (primer acto: `bot_campaign.tscn -- 120 0 7 <robot.md> 4 seguir perfil=novata registro=<md>`; segundo
  acto: `bot_tycoon.tscn -- 90 <robot.md> 8 perfil=novata registro=<md>`) y el jurado de sensación con capturas nuevas
  (`tests/capturar_fase19.tscn`).

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
