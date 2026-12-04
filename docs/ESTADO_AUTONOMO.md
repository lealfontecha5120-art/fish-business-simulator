# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase y paso**: **Fase 18** (primera hora y estabilidad), Paso 8 (el jurado, ronda 2). La ronda 1 del jurado y su
  segunda ronda de arreglos (D-323) están hechas y subidas (`1e84f5a`), y se volvió a medir: los seis perfiles venden
  antes de 2,3 minutos y 4 de 6 no tienen ningún atasco (los 4 atascos que quedan son del robot). Corren la ronda 2 del
  jurado (dos revisores, informes en `jurado18/ronda2_*.md` de la carpeta temporal) y la prueba de estrés de después.
- **La Fase 17** quedó con su lista de problemas hecha (`docs/beta/PROBLEMAS.md`; desde ahora esa lista se edita solo en
  `fase-18`) y le faltan mediciones que corren solas (D-315): el segundo acto con los seis perfiles (la copia del robot
  repetía los tramos sin novedad cada noche: se limpian con `limpiar_tramos.py` de `perfiles_largo/` antes de
  copiarlos) y las capturas de 1920×1080; cuando terminen se documentan en `fase-17` y se unen a `fase-18`.
- **La Fase 16 está cerrada** (✅).
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Ramas**: `fase-16` (cerrada), `fase-17` (sale de `fase-16`), `fase-18` (sale de `fase-17`; ya tiene unidas las dos).
- **Último commit**: el de este archivo (ver `git log -1` en `fase-18`).

## Hecho
- Fases 16 y 17: ver `docs/fases/FASE_16.md` y `docs/fases/FASE_17.md`.
- Fase 18 (`docs/fases/FASE_18.md`): la plata nunca queda negativa sin salida (D-316 y D-323: el empleado que no se
  puede pagar no viene; el préstamo del vecino cubre los gastos de mañana, también llega de día si no queda pescado ni
  plata, y se devuelve con la mitad de cada venta), sin eventos el día 1 ni antes de la primera venta, inglés de la guía,
  por qué bajó la reputación, avisos legibles, borde dorado en el pescado pedido y detalles de la primera hora. Batería
  `fase18` (1.611 OK); todas juntas en una carpeta limpia, 3.886 OK y 0 fallos (correr siempre con una carpeta de datos
  nueva: los registros y copias de corridas anteriores hacen fallar 9 pruebas de la Fase 12). La prueba de estrés de
  antes: 60 días iguales al guardar y cargar, 0 errores, 0 huérfanos. `PROBLEMAS.md` con el estado de los de la Fase 18 y
  P-73 a P-77 nuevos.

## Falta
1. Fase 18, Paso 8: leer los dos informes de la ronda 2 del jurado; si piden arreglos de esta fase, una ronda 3 (la
   última); la prueba de estrés de después (`f18_ronda3/estres_acto1.md`) en la tabla del aspecto 2.
2. Fase 18, Paso 9: cerrar `FASE_18.md` (resumen y pendientes), el estado de P-09 en `PROBLEMAS.md`, la hoja de ruta
   (18 ✅) y este archivo; todas las pruebas otra vez en una carpeta limpia; después, la rama `fase-19` desde `fase-18`.
3. Fase 17: documentar el segundo acto de los perfiles (Paso 4), las capturas de 1920×1080 (Paso 5) y cerrarla
   (resumen, hoja de ruta ✅); unirla a `fase-18`.

## Siguiente paso
- Si la sesión se cortó: la carpeta temporal se pierde. Volver a lanzar la ronda 2 del jurado de la Fase 18 (dos
  revisores: jugador nuevo y accesibilidad; inglés y economía; que verifiquen los problemas de la ronda 1, que están
  resumidos en `FASE_18.md`, contra el código de `fase-18`) y la prueba de estrés (`godot --headless --fixed-fps 60
  --path . res://tests/bot_campaign.tscn -- 60 4 12 <informe.md> 4 estres`). Para la Fase 17, las corridas de
  "Siguiente paso" de la versión de este archivo en `fase-17`.
- Después, la **Fase 19** (aspectos 3 y 4: sensación al trabajar, ritmo y economía): P-01 (el pozo de la reputación:
  `rep_lost_customer` de −0,10 a −0,05, recuperación de noche y misiones 2 ↔ 3, ver `docs/beta/jurado/economia.md`),
  P-02, P-12 (en el segundo acto la novata pasa 162 y 206 minutos sin nada nuevo entre la línea 8, la flota y la
  exportadora), P-13, P-14, P-29, P-64 y P-65, con el jurado midiendo la sensación al trabajar.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
