# Material para la tienda de Steam

Rehecho en la Fase 20 (P-17 y P-18). Lo que se sube a Steam está en **`paquete_steam/`** (empiece por
`paquete_steam/LEEME.md` y `paquete_steam/GUIA_PASO_A_PASO.md`); esta carpeta guarda además las fuentes de las cápsulas
(`steam/`), las capturas sin interfaz de las fases anteriores (`capturas/`, que sirven de fondo a los íconos de los
logros) y los íconos de los logros (`logros/`). Todo sale del juego con estas herramientas:

| Qué | Cómo se rehace | Queda en |
|---|---|---|
| El tráiler (unos 50 s, español e inglés), con la mitad de las tomas jugando (manos, HUD, ventas, modo construir, la banda de la finca) y el segundo acto | `tools/marketing/grabar_trailer.sh` (guion en `docs/TRAILER.md`; unas 2 horas en un servidor sin tarjeta de video) | `paquete_steam/trailer/` (y las tomas en `builds/trailer/`, que no se sube) |
| Los 10 clips para redes, horizontales y verticales | `tools/marketing/clips_redes.sh` (con las tomas del tráiler ya grabadas) | `paquete_steam/borradores/clips/` |
| Los 5 GIF de "Acerca de este juego" por idioma (616 px de ancho, menos de 3 MB) | `tools/marketing/gifs_tienda.sh` (con las tomas del tráiler ya grabadas) | `paquete_steam/gifs/es/`, `paquete_steam/gifs/en/` |
| Las 10 capturas con la interfaz, en español y en inglés | `tools/marketing/capturas_tienda.sh` | `paquete_steam/capturas/es/`, `capturas/en/` |
| Las escenas de las cápsulas (la carretilla llena de pescado con la fila y la plata; la finca en la noche polar; la calle a lo ancho) | `godot --path . --resolution 2560x1440 res://tools/marketing/capture_capsula.tscn -- calle <archivo.png>` (y `finca`; `heroe` a `3840x1240`), guardadas como JPG de calidad 95 | `steam/escenas/calle.jpg`, `finca.jpg`, `heroe.jpg` |
| El logo en PNG transparente, en tres formas: `menu` (la del menú), `ancho` (una línea, sin el cuadro azul del ícono) y `alto` (tres pisos) | `godot --path . res://tools/marketing/render_logo.tscn -- <archivo.png> 4 ancho` (o `alto`) | `steam/logo_ancho.png`, `steam/logo_alto.png` |
| Las cápsulas y las imágenes de la página y del anuncio | `python3 tools/marketing/capsulas.py` (con las escenas y los logos de arriba) | `paquete_steam/imagenes/` |
| Los íconos de los 26 logros | `python3 tools/marketing/iconos_logros.py` | `logros/` |
| El kit de prensa | A mano: `paquete_steam/kit_prensa/index.html` (una página sin nada de afuera, enlaza a las imágenes, capturas y tráiler del paquete) | `paquete_steam/kit_prensa/` |

## Las imágenes de `paquete_steam/imagenes/`

Compuestas a propósito (no son una captura con el logo pegado encima): la calle de Bucaramanga con la carretilla en
primer plano llena de pescado sobre hielo, el vendedor, la fila y la plata que sube, y en un panel cortado en
diagonal la finca de Noruega en la noche polar (la aurora, el muelle, la flota y las jaulas): los dos actos en una
imagen. El logo va en la franja de arriba de la calle, sobre un degradado azul noche, sin el cuadro azul del ícono (se
veía de juego de celular) y con el nombre grande: se lee con la cápsula a un tercio de su tamaño.

| Archivo | Uso en Steam | Tamaño |
|---|---|---|
| `cabecera_920x430.png` | Cápsula de cabecera (y cabecera de la biblioteca) | 920×430 |
| `pequena_462x174.png` | Cápsula pequeña | 462×174 |
| `principal_1232x706.png` | Cápsula principal | 1232×706 |
| `vertical_748x896.png` | Cápsula vertical | 748×896 |
| `fondo_pagina_1438x810.png` | Fondo de la página (opcional) | 1438×810 |
| `biblioteca_600x900.png` | Cápsula de la biblioteca | 600×900 |
| `biblioteca_fondo_3840x1240.png` | Héroe de la biblioteca (sin texto) | 3840×1240 |
| `biblioteca_logo_1280x720.png` | Logo de la biblioteca (fondo transparente) | 1280×720 |
| `icono_comunidad_184x184.jpg` | Ícono de la comunidad | 184×184 |
| `anuncio_portada_800x450.png` | Portada del anuncio (evento) | 800×450 |
| `anuncio_cabecera_1920x622.png` | Cabecera del anuncio (evento) | 1920×622 |

- **Confirmen los tamaños en Steamworks** al subirlas: Steam los cambia a veces. Si cambió alguno, se ajusta en
  `tools/marketing/capsulas.py` y se vuelve a correr.
- Para nuevas capturas dentro del juego: **F10** oculta la interfaz y **F12** guarda la imagen.
- Fuentes del logo, del tráiler y de las cápsulas: **Baloo 2** y **Nunito** (licencia SIL Open Font License 1.1, uso
  comercial permitido; ver `docs/CREDITOS.md`).
- La carpeta tiene un archivo `.gdignore`: Godot no la importa y no entra en el `.exe` exportado.
