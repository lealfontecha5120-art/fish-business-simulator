# Estado del modo autónomo (Fases 17 a 23)

> Este archivo dice dónde va el trabajo. Se actualiza al cerrar cada paso y antes de que se acabe una sesión. La
> próxima sesión lo lee en la rama `fase-N` con el N más alto y sigue exactamente desde "Siguiente paso".

## Dónde va
- El dueño pidió seguir con las Fases 24 a 28 (`docs/PROMPT_FASES_24_A_28.md`). Varias ramas a la vez (D-400, D-410);
  la más alta es `fase-26`. **Las Fases 17 a 22 están cerradas.**
- **Fase 23** (`fase-23`): todo hecho menos unir `fase-23-tienda` (un agente vuelve a grabar capturas, tráiler, clips y
  GIF por idioma; informe en `docs/beta/medidas/fase23/material_tienda.md`), los zip con
  `tools/exportar/empaquetar.sh` (D-344), el jurado final (jugador nuevo y reseñador) y cerrar.
- **Fase 24** (`fase-24`, sin commits propios todavía): el ritmo. Mide la novata en el primer acto entero en
  `f24/antes/` de la carpeta temporal (`bot_campaign.tscn -- 120 0 7 <informe> 4 seguir perfil=novata registro=<md>`,
  unas 5 h). En la Fase 19 (D-340) la novata compraba el local el día 56 y no abría la pescadería (se quedaba sin
  plata); la Fase 22 agregó el préstamo con poco pescado (D-391). Según lo que muestre, arreglar los tramos largos.
- **Fase 25** (`fase-25`): pasos 1 a 4 hechos (la tarjeta "Fila de clientes", el aviso de la estación, "Cerrar el día
  ahora", la flecha hasta la primera caja). Falta el jurado de accesibilidad (ronda 1 en curso:
  `docs/beta/jurado/fase25/accesibilidad_ronda1.md`) y cerrar.
- **Fase 26** (`fase-26`): cerrada en su documento (paquete de la prueba con personas, el día entero con el juego
  exportado y como en la Deck; Wine se cae en esta máquina).
- **Fase 27** (arte: caras más expresivas y el fondo de Girón) y **Fase 28** (segunda candidata): sin empezar.
- **Ojo**: otra sesión de Claude puede subir a estas ramas. Antes de subir, siempre `git fetch` y, si la rama remota
  avanzó, `git merge origin/fase-N` (nunca `push --force`).

## Hecho
- Fases 16 a 22: ver sus `docs/fases/FASE_N.md`. Fases 23 a 26: "Lo hecho" en sus documentos.

## Falta
1. Fase 23: unir `fase-23-tienda`, los zip, el jurado final y cerrar; traer la 23 a la 24, 25 y 26.
2. Fase 24: el ritmo (ver arriba). Fase 25: el jurado y cerrar. Fase 27: el arte. Fase 28: la segunda candidata y
   `docs/TAREAS_DEL_DUENO.md` con la prueba con personas obligatoria (sección 9 del encargo nuevo).

## Siguiente paso
- Esperar al agente de la tienda, al jurado de la Fase 25 y a la novata; mientras, preparar la Fase 27.

## Cómo se corre todo (para la próxima sesión)
- Pruebas: `godot --headless --path . --import` (después de clases o textos nuevos) y
  `XDG_DATA_HOME=<carpeta propia> godot --headless --path . res://tests/test_runner.tscn -- <batería>` (fase12 a
  fase17, graficos; sin batería corren todas, unos 10 minutos).
- Capturas y mediciones con pantalla virtual: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution
  1280x720 res://tests/<herramienta>.tscn -- <salida>` (por ejemplo `medir_finca`, `capturar_maquinas`).
- Prueba de humo del juego exportado: `bash tools/exportar/prueba_humo.sh` y `... "Windows Demo"`.
- Robots: `tests/bot_primera_hora.tscn`, `tests/bot_campaign.tscn` (el primer acto, día por día) y
  `tests/bot_tycoon.tscn -- <días en la finca> <informe.md> [velocidad]` (el segundo acto; 100 días tardan unas 2 h).
