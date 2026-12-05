# Fase 26: personas y hardware (aspecto 11)

> Rama `fase-26`, que sale de `fase-25` (D-410: las Fases 24 a 26 avanzan a la par mientras los robots largos de la
> 24 miden). Sigue `docs/PROMPT_FASES_24_A_28.md`. Lo medido con robots o agentes es **simulado**; esta fase prepara
> lo que solo personas y hardware de verdad pueden decir.

## Resumen para el dueño

**Estado: en curso.**

**Qué tiene que hacer usted ahora**: nada (la prueba con personas es la tarea 2 de `docs/TAREAS_DEL_DUENO.md`).

## La meta
| # | Aspecto | Meta |
|---|---|---|
| 11 | Listo para personas y hardware | Un paquete de prueba que el dueño prepara en 10 minutos (exportación, guion, formulario y una herramienta que resume los registros de sesión sin internet); el juego exportado arranca, juega un día y guarda con el ejecutable de Windows (con Wine si se puede; si no, se dice) y con la configuración de la Deck (1280×800, calidad Baja, mando) |

## Lo hecho

### Paso 1: el paquete de la prueba con personas
- `docs/beta/personas/LEEME.md`: preparar en 10 minutos (el zip ya exportado, borrar la carpeta del juego, la hoja),
  y dónde dejar los resultados (una carpeta por fecha y por jugador).
- `docs/beta/personas/FORMULARIO.md`: la hoja de una página por jugador (lo que pasa minuto a minuto, las 10
  preguntas del final y la Prueba de rendimiento).
- `tools/prueba_personas/resumir_sesiones.py` (solo Python estándar, sin internet): lee los `sesion_*.txt` y escribe
  `RESUMEN.md` con, por jugador, cuánto jugó, el minuto de la primera venta, los días y lo que duró cada uno, cada
  atasco y dónde, las flechas, las metas, los F8 y en qué momento cerró (o si se cerró solo); y los atascos que se
  repiten entre jugadores, primero los de más jugadores.
- `docs/PRUEBAS_JUGADORES.md` apunta a todo esto.
- Pruebas: batería nueva `fase26` (la herramienta con registros de ejemplo en `tests/datos/sesiones_ejemplo/`, y que
  el registro del juego siga escribiendo lo que la herramienta busca).

### Paso 2: el juego exportado juega un día, también como en la Steam Deck
- `tools/exportar/humo_dia.gd` (un guion de afuera: no va dentro del juego) corre con el paquete exportado: partida
  nueva en el barrio, compra pescado y hielo, cierra el día (el resumen guarda), abre la partida y revisa que siga en el
  día siguiente con la misma plata. Con `SteamDeck=1` y una pantalla de 1280×800 revisa además el nivel Steam Deck
  (calidad Media al 75 % con FSR 1 y tope de 40 FPS) y el texto al 120 %.
- `tools/exportar/prueba_humo.sh` lo corre después de abrir cada lugar. Resultado con la rama de hoy: **todo OK** (los
  10 lugares, el día entero y como en la Deck).
- Lo que esto **no** prueba: el `.exe` de Windows en Windows (aquí corre el paquete con el Godot de Linux) ni una Deck
  de verdad (el control del panel táctil, el sonido, el calor). Eso queda para el dueño (`tools/medir_mi_pc.bat` y la
  prueba con personas).

