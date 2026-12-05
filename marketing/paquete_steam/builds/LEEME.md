# El juego y la demo, exportados para Windows

Aquí van `FishBusinessSimulator.zip` y `FishBusinessSimulatorDemo.zip`, que sube `../steampipe/subir_a_steam.bat`.

Se exportaron y pasaron la prueba de humo en la Fase 20 (43,5 MB cada uno comprimido; el menú y los 10 lugares abren sin
errores), pero **se guardan en el repositorio una sola vez, con la candidata a lanzamiento (Fase 23)** (D-344): el
código todavía cambia en las Fases 21 y 22, y cada copia vieja quedaría para siempre en la historia de git.

Para hacerlos de nuevo (desde la carpeta del proyecto, con Godot 4.7.2 y sus plantillas de exportación):

```bash
tools/exportar/empaquetar.sh
```
