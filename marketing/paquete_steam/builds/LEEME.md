# El juego y la demo, exportados para Windows

Aquí están `FishBusinessSimulator.zip` (el juego, versión 1.0.0, archivo 1.0.0.3) y `FishBusinessSimulatorDemo.zip`
(la demo de 7 días del primer acto), que sube `../steampipe/subir_a_steam.bat`. Se exportaron con el código final de
la segunda candidata y lo arreglado en la Fase 29 (D-415, D-439) y pasaron la prueba de humo: el menú, los 10 lugares y la finca abren sin errores,
y un día entero se juega, se guarda y se vuelve a abrir (también con la configuración de la Steam Deck). Pesan unos
42 MB cada uno comprimidos. El commit exacto con que se hicieron está en `docs/fases/FASE_29.md`.

No hay que hacer nada con ellos: la guía (Paso 7) dice cuándo hacer doble clic en `subir_a_steam.bat`.

Si algún día el código cambia (un parche), se rehacen así (desde la carpeta del proyecto, con Godot 4.7.2 y sus
plantillas de exportación):

```bash
tools/exportar/empaquetar.sh
```
