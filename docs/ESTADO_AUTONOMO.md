# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase y paso**: **Fase 19** (aspectos 3 y 4), rama `fase-19` (sale de `fase-18`). Hechos los Pasos 1 a 6 (D-325 a
  D-329: el pozo de la reputación, los precios del ritmo, el final con las rutas, la plaza, el escamador en la banda y
  el sol del amanecer). Corren las mediciones de la novata (antes y después) con el registro nuevo, que cuenta además
  la primera vez de cada evento, temporada y tipo de cliente. Falta el Paso 7 (la respuesta de cada acción: sonido,
  partícula y animación en el mismo cuadro), medir después, el jurado y el cierre.
- **La Fase 18 está cerrada** (✅). **La Fase 17** sigue con mediciones que corren solas (D-315): la segunda tanda del
  segundo acto y las capturas "pocas"; la primera tanda del segundo acto ya terminó (`perfiles_largo/limpios/`).
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Ramas**: `fase-16` (cerrada), `fase-17`, `fase-18` (cerrada), `fase-19` (en curso).
- **Último commit**: el de este archivo (ver `git log -1` en `fase-19`).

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
