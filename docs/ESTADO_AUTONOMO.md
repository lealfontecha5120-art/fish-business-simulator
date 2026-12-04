# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase y paso**: **Fase 18** (primera hora y estabilidad), Paso 8 (medir después y el jurado). Los arreglos (Pasos 1 a
  7 y una segunda vuelta) están hechos y subidos; corre el jurado de la fase (dos revisores) y la prueba de estrés de
  después. **La Fase 17** quedó con su lista de problemas hecha (`docs/beta/PROBLEMAS.md`) y le faltan solo mediciones
  que corren solas (D-315): el segundo acto con los seis perfiles, las capturas de 1920×1080 y la línea base de dibujo;
  cuando terminen se documentan en `fase-17` y se unen a `fase-18`.
- **La Fase 16 está cerrada** (✅): la ronda 3 de su revisión (la última) no pasó por un hallazgo medio del montacargas,
  que se arregló igual (D-322); lo que queda está anotado.
- **Ojo**: otra sesión de Claude subió a `fase-17` el estilo caricatura de los pescados (commit `c09d6b3`). Antes de
  subir, siempre `git fetch` y, si la rama remota avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Ramas**: `fase-16` (cerrada), `fase-17` (sale de `fase-16`), `fase-18` (sale de `fase-17`; ya tiene unidas las dos).
- **Último commit**: el de este archivo (ver `git log -1` en `fase-18`).

## Hecho
- Fases 16 y 17: ver `docs/fases/FASE_16.md` y `docs/fases/FASE_17.md`. De la 17: la versión `1.0.0-beta.1`, los seis
  perfiles con el primer acto completo, la revisión visual de 1280×800 en los dos idiomas, las 140 decisiones, el jurado
  de cinco papeles y `docs/beta/PROBLEMAS.md` (72 problemas, cada uno con la fase que lo toma) e `docs/IDEAS_DESPUES.md`.
- Fase 18 (`docs/fases/FASE_18.md`): la plata nunca queda negativa sin salida (D-316), sin eventos el día 1 (D-318),
  "price board"/"cutting board" en inglés, por qué bajó la reputación (D-321), avisos legibles con opción (D-319), borde
  dorado en el pescado pedido (D-320), detalles de la primera hora y, en la segunda vuelta, nunca más de un minuto con la
  fila vacía y pescado en la carretilla. Batería `fase18`; todas juntas 3.852 OK. Medido: los seis perfiles venden antes
  de 5 minutos (0,5 a 2,2); atascos en la primera hora: 0 en mando, Deck y completista, 1 en simuladores, 3 en la novata
  y 3 en el impaciente (atendiendo con errores de corte que el juego no permite, o con la carretilla vacía).

## Falta
1. Fase 18, Paso 8: el informe del jurado de la fase (`jurado18/` en la carpeta temporal; si no está, volver a lanzar
   dos revisores: jugador nuevo y accesibilidad; inglés y economía) y sus arreglos (hasta 3 rondas); la prueba de estrés
   de después (60 días) y comparar con la de antes; la línea base de dibujo.
2. Fase 18, Paso 9: cerrar `FASE_18.md` (mediciones de antes y después), `docs/beta/PROBLEMAS.md` (estado de P-05,
   P-07 a P-11, P-28, P-37 a P-39 y P-49), la hoja de ruta y este archivo; después, la rama `fase-19` desde `fase-18`.
3. Fase 17: documentar el segundo acto de los perfiles (Paso 4), las capturas de 1920×1080 (Paso 5) y la línea base, y
   cerrarla (resumen, hoja de ruta ✅); unirla a `fase-18`.

## Siguiente paso
- Si la sesión se cortó: la carpeta temporal se pierde. Para la Fase 18, volver a correr la medición de después (los seis
  perfiles 7 días: `godot --headless --fixed-fps 60 --path . res://tests/bot_campaign.tscn -- 7 0 7 <robot.md> 4 seguir
  perfil=<id> registro=<registro.md>`; el estrés: `... bot_campaign.tscn -- 60 4 12 <informe.md> 4 estres`) y el
  jurado de la fase. Para la Fase 17, las corridas de "Siguiente paso" de la versión de este archivo en `fase-17`.
- Después, la **Fase 19** (aspectos 3 y 4: sensación al trabajar, ritmo y economía): P-01 (el pozo de la reputación:
  `rep_lost_customer` de −0,10 a −0,05, recuperación de noche y misiones 2 ↔ 3, ver `docs/beta/jurado/economia.md`),
  P-02, P-12, P-13, P-14, P-29, P-64 y P-65, con el jurado midiendo la sensación al trabajar.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
