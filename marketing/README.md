# Material para la tienda de Steam (borradores)

Rehecho al cerrar la Fase 12 con los gráficos nuevos (después del bloque de gráficos G0 a G9): las capturas se tomaron de nuevo (la carretilla con su tabla de precios, la plaza, Girón, Noruega y la Feria), con cinco cuadros de las tomas del tráiler (la tabla, la fila desde detrás de la carretilla, el local abandonado, el mismo local arreglado y la pescadería con clientes); las cápsulas salen de las capturas, y los íconos de los 16 logros llevan de fondo un recorte de una captura, teñido con el color del logro, con su dibujo encima. Se genera con:
- `tools/marketing/capture_marketing.tscn -- marketing/capturas` (y `-- marketing/capturas temporadas` para la Feria, y `-- marketing/capturas finca` para el segundo acto: la planta, el muelle y la noche polar): capturas sin interfaz;
- `tools/marketing/render_logo.tscn -- marketing/steam/logo.png 3`: el logo del juego (`ui/game_logo.gd`) en PNG;
- `python3 tools/marketing/capsulas.py`: las cápsulas con ese logo sobre las capturas;
- `python3 tools/marketing/iconos_logros.py`: los íconos de los logros (con las capturas ya tomadas: les sirven de fondo);
- `tools/marketing/grabar_trailer.sh`: las tomas del tráiler con el Movie Maker de Godot y el borrador montado en español y en inglés (guion en `docs/TRAILER.md`; queda en `builds/trailer/`, que no se sube a git).

Son **borradores**: sirven para la página "Próximamente". Para el lanzamiento conviene un diseño hecho a mano o por un diseñador.

| Archivo | Uso en Steam | Tamaño |
|---|---|---|
| `steam/cabecera_920x430.png` | Cápsula de encabezado (header) | 920×430 |
| `steam/pequena_462x174.png` | Cápsula pequeña | 462×174 |
| `steam/principal_1232x706.png` | Cápsula principal | 1232×706 |
| `steam/vertical_748x896.png` | Cápsula vertical | 748×896 |
| `steam/biblioteca_600x900.png` | Cápsula de la biblioteca | 600×900 |
| `steam/biblioteca_fondo_3840x1240.png` | Fondo de la biblioteca (sin texto) | 3840×1240 |
| `steam/biblioteca_logo_1280x720.png` | Logo de la biblioteca (fondo transparente) | 1280×720 |
| `capturas/*.png` | Capturas del juego sin interfaz, incluida la calle en la Feria (`steam_feria.png`; se rehace con `-- <carpeta> temporadas`), y cinco cuadros del tráiler: `steam_tabla.png`, `steam_clientes.png`, `steam_renovacion.png`, `steam_reformado.png` y `steam_pescaderia.png` (se copian de `builds/trailer/cuadros/` después de `grabar_trailer.sh`: `tabla_100`, `clientes_50`, `renovacion_0`, `reformado_0` y `pescaderia_100`) | 1920×1080 |
| `logros/*.png` | Íconos de los 26 logros: a color (desbloqueado) y `_bloqueado` en gris. Se rehacen con `python3 tools/marketing/iconos_logros.py` | 256×256 |

- **Confirmen los tamaños en Steamworks** al subirlas: Steam los cambia a veces.
- Para nuevas capturas dentro del juego: **F10** oculta la interfaz y **F12** guarda la imagen.
- Fuentes del logo y de las cápsulas: **Baloo 2** y **Nunito** (licencia SIL Open Font License 1.1, uso comercial permitido; ver `docs/CREDITOS.md`).
- El fondo de la biblioteca está agrandado desde 1920×1080. Para la versión final, conviene una captura a mayor resolución o una ilustración.
- La carpeta tiene un archivo `.gdignore`: Godot no la importa y no entra en el `.exe` exportado (son unos 11 MB).
