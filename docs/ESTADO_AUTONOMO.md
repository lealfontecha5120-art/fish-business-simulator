# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- **Fase y paso**: dos fases abiertas a la vez (D-350).
  - **Fase 20** (rama `fase-20`): falta unir el trabajo del agente de la tienda (rama `fase-20-tienda`), exportar el
    juego y la demo al paquete, el resto del jurado (reseñador y cápsula; el traductor ya pasó: 4/5, arreglado) y
    cerrar. Ver `docs/ESTADO_AUTONOMO.md` en `fase-20` y `docs/fases/FASE_20.md`.
  - **Fase 21** (rama `fase-21`, sale de `fase-20`): sonido e interfaz. Ver `docs/fases/FASE_21.md` ("Lo hecho" y
    "Pendiente") y D-350 a D-358.
- **Fases 17 y 18 cerradas** y unidas a las siguientes.
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).
- **Ramas**: `fase-16` a `fase-19` (cerradas), `fase-20` y `fase-21` (en curso).
- **Último commit**: ver `git log -1` en la rama de la fase más alta.

## Hecho
- Fases 16 a 19: ver sus `docs/fases/FASE_N.md`.

## Falta
1. **Fase 20**: unir `fase-20-tienda` (revisar hojas de contacto, tráiler, cápsulas, kit de prensa), correr todas las
   pruebas, exportar a `marketing/paquete_steam/builds/`, jurado (reseñador y cápsula sola) y cierre. Después, unir
   `fase-20` a `fase-21` (`git merge fase-20` en `fase-21`).
2. **Fase 21**: hechos P-04, P-20, P-22, P-32, P-33, P-40, P-42, P-43, P-52, P-54, P-55, P-56, P-67, P-68, P-73, P-76,
   P-77 (con pruebas en la batería `fase21`). Faltan: P-21 (la oficina y el resumen de la finca), P-34 (pantalla del
   final), P-41, P-44, P-50, P-53, P-74; el perfil Solo mando en los dos actos (corre en la carpeta temporal
   `f21/mando/`, separado de la sesión; si se perdió, volver a correrlo); las capturas a 1280×800 al 120 % en los dos
   idiomas; el jurado (accesibilidad, jugador nuevo); medir después; estados en `PROBLEMAS.md`; cerrar.
3. Fases 22 y 23.

## Siguiente paso
- Fase 20: unir `fase-20-tienda` cuando el agente termine. Mientras, Fase 21: P-21 y P-34, y luego las capturas.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
