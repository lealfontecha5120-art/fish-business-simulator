# Material para la tienda de Steam (borradores)

Generado con `tools/marketing/capture_marketing.tscn` (capturas sin interfaz) y un pequeño script de Python (ver el historial de commits). Son **borradores**: sirven para la página "Próximamente". Para el lanzamiento conviene un diseño hecho a mano o por un diseñador.

| Archivo | Uso en Steam | Tamaño |
|---|---|---|
| `steam/cabecera_920x430.png` | Cápsula de encabezado (header) | 920×430 |
| `steam/pequena_462x174.png` | Cápsula pequeña | 462×174 |
| `steam/principal_1232x706.png` | Cápsula principal | 1232×706 |
| `steam/vertical_748x896.png` | Cápsula vertical | 748×896 |
| `steam/biblioteca_600x900.png` | Cápsula de la biblioteca | 600×900 |
| `steam/biblioteca_fondo_3840x1240.png` | Fondo de la biblioteca (sin texto) | 3840×1240 |
| `steam/biblioteca_logo_1280x720.png` | Logo de la biblioteca (fondo transparente) | 1280×720 |
| `capturas/*.png` | Capturas del juego sin interfaz, incluida la calle en la Feria (`steam_feria.png`; se rehace con `-- <carpeta> temporadas`) | 1920×1080 |
| `logros/*.png` | Íconos de los 16 logros: a color (desbloqueado) y `_bloqueado` en gris. Se rehacen con `python3 tools/marketing/iconos_logros.py` | 256×256 |

- **Confirmen los tamaños en Steamworks** al subirlas: Steam los cambia a veces.
- Para nuevas capturas dentro del juego: **F10** oculta la interfaz y **F12** guarda la imagen.
- Fuente del título: **Inter Display Bold** (licencia SIL Open Font License 1.1, uso comercial permitido).
- El fondo de la biblioteca está agrandado desde 1920×1080. Para la versión final, conviene una captura a mayor resolución o una ilustración.
- La carpeta tiene un archivo `.gdignore`: Godot no la importa y no entra en el `.exe` exportado (son unos 5 MB).
