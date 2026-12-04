# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **La Fase 18 está cerrada** (✅, `docs/fases/FASE_18.md`): tres rondas del jurado (D-323 y D-324), la medición final de
  la primera hora y la prueba de estrés final (igual las 60 veces). Todas las baterías en una carpeta limpia: 3.917 OK y
  0 fallos.
- **Siguiente fase: la 19** (aspectos 3 y 4). Su rama `fase-19` sale de `fase-18`.
- **La Fase 17** sigue con mediciones que corren solas (D-315): la segunda tanda del segundo acto (mando, Deck y
  completista, terminan hacia las 20:00 del 4 de diciembre) y las capturas de las herramientas "pocas" a 1280×800 en
  inglés al 120 % y a 1920×1080 en español al 100 %. La primera tanda del segundo acto (novata, simuladores, impaciente)
  ya terminó: las tres llegan al final el día 137, sin atascos ni errores; sus tramos sin novedad están limpios en
  `perfiles_largo/limpios/` (el más largo, 162 a 206 minutos entre la línea 8, la flota y la exportadora: P-12).
  `docs/beta/PROBLEMAS.md` se edita solo en `fase-18`/`fase-19` desde ahora.
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Ramas**: `fase-16` (cerrada), `fase-17` (sale de `fase-16`), `fase-18` (cerrada; sale de `fase-17`), `fase-19`.
- **Último commit**: el de este archivo (ver `git log -1` en la rama de la fase más alta).

## Hecho
- Fases 16, 17 (salvo sus últimas mediciones) y 18: ver sus `docs/fases/FASE_N.md`.

## Falta
1. Fase 17: documentar el segundo acto de los seis perfiles (Paso 4: copiar los registros limpios a
   `docs/beta/perfiles/` con `limpiar_tramos.py` y escribir lo que muestran en `docs/beta/notas/perfiles.md`), las
   capturas de 1920×1080 y las "pocas" (Paso 5, `docs/beta/notas/revision_visual.md`: hasta ahora no aparece nada nuevo
   frente a 1280×800) y cerrarla (resumen, hoja de ruta ✅); unir `fase-17` a `fase-18` y a `fase-19`.
2. Fase 19: plan en `docs/fases/FASE_19.md`, medir antes (la sensación al trabajar con una auditoría automática de cada
   acción y el ritmo de la novata en los dos actos), arreglar P-01, P-02, P-12, P-13, P-14, P-29, P-64 y P-65, medir
   después y el jurado (hasta 3 rondas).

## Siguiente paso
- Crear `fase-19` desde `fase-18` (si no existe) y escribir el plan de la Fase 19. Los arreglos de economía con números
  ya propuestos están en `docs/beta/jurado/economia.md` (P-01: `rep_lost_customer` de −0,10 a −0,05, recuperación de
  noche bajo 2,5 y misiones 2 ↔ 3; P-14: local de $400 a $300 y casa de $1.200 a $1.000; P-12: flota de $6 M a $4 M,
  exportadora de $15 M a $9 M y el final pide las 3 rutas).
- Si la sesión se cortó y la carpeta temporal se perdió: para la Fase 17, volver a correr el segundo acto de los perfiles
  que falten (`godot --headless --path . res://tests/bot_tycoon.tscn -- 90 <robot.md> 8 perfil=<id> registro=<md>`,
  unas 2 horas cada uno, de a tres) y las capturas (`revision_visual/capturar.sh` está descrito en `FASE_17.md`).

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
