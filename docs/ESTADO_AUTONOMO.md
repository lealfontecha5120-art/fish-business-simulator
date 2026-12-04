# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase y paso**: Fase 17 (beta congelada y auditoría), Pasos 0 a 2 hechos. Siguiente: Paso 3.
- **Ojo**: otra sesión de Claude subió a `fase-17` el estilo caricatura de los pescados (commit `c09d6b3`, ahora el
  Paso 1, D-312). Se unió con este trabajo (merge, sin forzar nada). Antes de subir, siempre `git fetch` y, si la
  rama remota avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Rama**: `fase-17` (sale de `fase-16`).
- **Último commit**: el de este archivo (ver `git log -1` en `fase-17`).
- **La Fase 16** (versión 1.0) está en su **revisión independiente, ronda 2**: la ronda 1 no pasó y sus diez
  hallazgos se corrigieron en `fase-16` (commits `71bb40c` y `598589c`, decisión D-311). Si la ronda 2 encuentra algo,
  se corrige en `fase-16` y se une a `fase-17` con `git merge fase-16`. Cuando pase, la hoja de ruta marca la 16 con ✅.

## Hecho
- Fase 16: Pasos 1 a 7, la ronda 1 de la revisión con sus arreglos y la partida completa del segundo acto con el
  robot (100 días en la finca, sin errores; el final a unas 13 horas de segundo acto).
- Fase 17, Paso 0: leídos los documentos (ver `docs/fases/FASE_17.md`), el plan de la fase, este archivo y la hoja de
  ruta con las Fases 17 a 23.
- Fase 17, Paso 1 (otra sesión): el estilo caricatura de los pescados, con sus 26 pruebas en la batería `fase17`.
- Fase 17, Paso 2: la versión `1.0.0-beta.1` (D-313), las partidas de las Fases 15 y 16 en `tests/datos/` y la prueba
  de que cargan las 21 partidas de las Fases 10 a 16.

## Falta (Fase 17)
1. Paso 3: los seis perfiles de jugador sintético sobre `tests/bot_primera_hora`, `bot_campaign` y `bot_tycoon`.
2. Paso 4: los dos actos con los seis perfiles, en segundo plano.
3. Paso 5: la revisión visual completa (1920×1080 y 1280×800, español e inglés, texto al 100 y al 120 %).
4. Paso 6: las 140 decisiones "por aprobar" (D-171 a D-310).
5. Paso 7: el jurado (jugador nuevo, reseñador de Steam, accesibilidad, traductor de inglés, economía).
6. Paso 8: `docs/beta/PROBLEMAS.md`, `docs/IDEAS_DESPUES.md`, la línea base y el cierre.

## Siguiente paso
**Fase 17, Paso 3: los seis perfiles.** Plan:
- `tests/perfiles.gd` (datos, sin escenas): los seis perfiles con sus números. Novata casual: 12 s por pescado, lee
  despacio (el doble de las esperas de `bot_primera_hora`), se equivoca en el 20 % de los cortes y de los precios.
  Jugador de simuladores: 6 s por pescado, no lee, compra apenas puede. Impaciente: salta las guías y los diálogos y
  deja ir clientes (uno de cada cuatro). Solo mando: todo lo que hace el robot con menús pasa por eventos de mando
  (`InputEventJoypadButton`/`Motion` con `Input.parse_input_event`), sin teclado ni ratón. Steam Deck: ventana de
  1280×800, texto al 120 % y calidad Baja (con Xvfb, para medir llamadas de dibujo). Completista: sigue hasta la
  libreta completa y todos los logros.
- Un argumento `perfil=<id>` en `bot_primera_hora`, `bot_campaign` y `bot_tycoon` que toma esos números, y un registro
  común por perfil (`docs/beta/perfiles/<id>.md`): minuto de la primera venta, cada atasco de más de 2 minutos (y
  dónde), cada tramo de más de 20 minutos sin algo nuevo, la curva de plata, los errores y avisos del motor, los FPS
  del servidor y las llamadas de dibujo.
- Una corrida corta de cada perfil (la primera hora) para ver que escribe su registro; las largas, en el Paso 4.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
