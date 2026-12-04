# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase y paso**: Fase 17 (beta congelada y auditoría): Pasos 0 a 3 y 6 hechos; del Paso 4, el primer acto con los
  seis perfiles está hecho y el segundo acto corre; los Pasos 5 (capturas) y 7 (jurado) están a medias.
- **Ojo**: otra sesión de Claude subió a `fase-17` el estilo caricatura de los pescados (commit `c09d6b3`, ahora el
  Paso 1, D-312). Se unió con este trabajo (merge, sin forzar nada). Antes de subir, siempre `git fetch` y, si la
  rama remota avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Rama**: `fase-17` (sale de `fase-16`).
- **Último commit**: el de este archivo (ver `git log -1` en `fase-17`).
- **La Fase 16** (versión 1.0) está en su **revisión independiente, ronda 3** (la última): las rondas 1 y 2 no
  pasaron y sus hallazgos se corrigieron en `fase-16` (D-311 y D-314; último commit `894e217`, ya unido a `fase-17`).
  Si la ronda 3 encuentra algo, se corrige en `fase-16` y se une con `git merge fase-16`; si queda algo medio sin
  arreglar después de la ronda 3, se anota por qué y se sigue (regla de las 3 vueltas). Cuando cierre, la hoja de ruta
  marca la 16 con ✅.
- **Una pausa**: la sesión llegó al límite de uso y la máquina se reinició hacia las 15:13 (hora del servidor): se
  perdieron las corridas del segundo acto y parte de las capturas, y se relanzaron. Lo que corre en segundo plano vive
  en la carpeta temporal de la sesión: si se corta otra vez, se relanza con los comandos de "Siguiente paso".

## Hecho
- Fase 16: Pasos 1 a 7, la ronda 1 de la revisión con sus arreglos y la partida completa del segundo acto con el
  robot (100 días en la finca, sin errores; el final a unas 13 horas de segundo acto).
- Fase 17, Paso 0: leídos los documentos (ver `docs/fases/FASE_17.md`), el plan de la fase, este archivo y la hoja de
  ruta con las Fases 17 a 23.
- Fase 17, Paso 1 (otra sesión): el estilo caricatura de los pescados, con sus 26 pruebas en la batería `fase17`.
- Fase 17, Paso 2: la versión `1.0.0-beta.1` (D-313), las partidas de las Fases 15 y 16 en `tests/datos/` y la prueba
  de que cargan las 21 partidas de las Fases 10 a 16.
- Fase 17, Paso 3: los seis perfiles (`tests/perfiles.gd`) y su registro (`tests/registro_perfil.gd`) en los tres
  robots; la primera hora de cuatro perfiles en `docs/beta/perfiles/primera_hora/`.
- Fase 17, Paso 4 (primer acto): los seis perfiles jugaron el primer acto (120 días; el completista hasta Noruega);
  sus registros están en `docs/beta/perfiles/` (con un `LEEME.md` que dice cómo leerlos) y lo que muestran, en
  `docs/beta/notas/perfiles.md`. Lo más grave: **el pozo de la reputación** (quien va a 8 s por pescado y se equivoca un
  poco pierde el 15–20 % de los clientes, la reputación le baja a 1,2–1,6 y nunca llega a la reputación 3 que pide el
  local) y **la plata negativa sin salida**.
- El robot del segundo acto (`tests/bot_tycoon.gd`) ahora escribe su registro y su informe cada noche.
- Fase 17, Paso 6: las 140 decisiones revisadas (`docs/beta/decisiones/`; ninguna "por aprobar" en DECISIONES.md).
- Notas de trabajo para la lista de problemas, en `docs/beta/notas/`: lo que vi en las capturas (`revision_visual.md`),
  lo que muestran los perfiles (`perfiles.md`) y lo que dejaron las decisiones (`decisiones.md`).
- Línea base del sonido medida (sin subir todavía; va en `FASE_17.md` con el Paso 8): ningún recorte en los 56 efectos
  ni en la música; la música de juego va de −20,9 a −18,1 LUFS (2,8 LU; la meta de la Fase 21 es ±1); Semana Santa y
  el ruido de la banda de la finca dan un saltito al dar la vuelta.

## Falta (Fase 17)
1. Paso 4: el segundo acto con los seis perfiles (corriendo).
2. Paso 5: la revisión visual completa (hechas y revisadas las de 1280×800 en inglés y en español al 120 %; faltan las
   de 1920×1080 y las de una sola combinación).
3. Paso 7: el jurado (jugador nuevo, reseñador de Steam, accesibilidad, traductor de inglés, economía), corriendo.
4. Paso 8: `docs/beta/PROBLEMAS.md`, `docs/IDEAS_DESPUES.md`, la línea base y el cierre.

## Siguiente paso
Corren a la vez (en la carpeta temporal de la sesión; si la sesión se cortó, se pierden y se vuelven a lanzar):
1. **Paso 4, el segundo acto con los seis perfiles**: desde una copia limpia de `fase-17`, para cada perfil
   `godot --headless --path . res://tests/bot_tycoon.tscn -- 90 <robot.md> 8 perfil=<id> registro=<registro.md>` (100
   días el completista), cada una con su `XDG_DATA_HOME`, de a 3 (unas 2 a 3 horas cada una). Los registros van a
   `docs/beta/perfiles/<id>_acto2.md` y `<id>_acto2_robot.md`.
2. **Paso 5, las capturas de la revisión visual**: las herramientas `tests/capture_*.tscn` y `tests/capturar_*.tscn`
   con `xvfb-run`, `--resolution 1920x1080` o `1280x800` y las variables `captura_idioma=es|en` y
   `captura_interfaz=1.0|1.2`. Las de más texto (menús, calle, pescadería, empresa, final, mando, demo, primera hora)
   en las 8 combinaciones; las demás en la de la Steam Deck (1280×800, inglés, 120 %) y en la base (1920×1080,
   español, 100 %). Después: hojas de contacto y mirarlas una por una; lo que se vea mal va a
   `docs/beta/notas/revision_visual.md` y a `docs/beta/PROBLEMAS.md`.
3. **Paso 7, el jurado**: cinco revisores que no hicieron el trabajo, cada uno con su papel, sobre las capturas, los
   registros de los perfiles y los textos; cada uno deja una tabla `| # | Gravedad | Frecuencia | Problema | Dónde |
   Propuesta |`. Se guardan en `docs/beta/jurado/`.
4. **La Fase 16, revisión ronda 3**: si encuentra algo, se arregla en `fase-16` y se une a `fase-17`.

Después: el Paso 8 (`docs/beta/PROBLEMAS.md` ordenado por gravedad × frecuencia con la fase que toma cada problema,
`docs/IDEAS_DESPUES.md`, la línea base en `docs/fases/FASE_17.md` y el cierre: resumen para el dueño, hoja de ruta,
este archivo y la rama `fase-18` desde `fase-17`).

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
