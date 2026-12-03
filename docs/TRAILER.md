# Tráiler: guion, tomas y montaje

Un tráiler de unos **50 segundos** para la página de Steam (Steam recomienda que muestre el juego desde el primer segundo y que dure poco). Todo lo que se ve sale del juego: las tomas se graban con el **modo Movie Maker de Godot** (`--write-movie`), que guarda cada cuadro sin saltos aunque el computador sea lento, y un borrador del montaje se arma solo con `ffmpeg`.

## Guion

| Tiempo | Toma | Imagen | Texto en pantalla (ES) | Texto en pantalla (EN) |
|---|---|---|---|---|
| 0:00–0:05 | `barrio` | La cámara baja sobre el barrio La Esperanza: la carretilla con su sombrilla, el vendedor detrás y la fila de clientes | Bucaramanga, Colombia → Empiece con una carretilla | Bucaramanga, Colombia → Start with a fish cart |
| 0:05–0:08 | `mayorista` | El camión blanco del mayorista con sus cajas de pescado | Compre al mayorista | Buy from the wholesaler |
| 0:08–0:13 | `tabla` | Primer plano de la tabla: escamar y cortar, con las escamas que saltan | Prepare cada pedido | Prepare every order |
| 0:13–0:17 | `clientes` | Desde detrás de la carretilla, como el vendedor: las caras de la fila y el dinero que sube ("+$12.40") | Venda, regatee… o dé la ñapa | Sell, haggle… or throw in a ñapa |
| 0:17–0:21 | `plaza` | La plaza de mercado llena, desde arriba, con el puesto | Gane fama en la plaza de mercado | Make a name at the market hall |
| 0:21–0:25 | `renovacion` | El local abandonado: basura, paredes sucias, baldosas rotas | Arregle un local abandonado | Fix up an abandoned shop |
| 0:25–0:29 | `reformado` | El mismo local con el mismo movimiento de cámara: arreglado, con vitrinas y clientes | …y ábralo como pescadería | …and open your own fish shop |
| 0:29–0:34 | `pescaderia` | La segunda pescadería con el ayudante, el aseador y el domiciliario | Contrate empleados y crezca | Hire staff and grow |
| 0:34–0:39 | `giron`, `floridablanca` | Girón y Floridablanca, dos tomas cortas | De Bucaramanga… | From Bucaramanga… |
| 0:39–0:42 | `noruega` | El puerto de Noruega con las casas de colores | …hasta Noruega | …all the way to Norway |
| 0:42–0:45 | `feria` | La calle en la Feria de Bucaramanga, con banderines | Temporadas y fiestas | Seasons and festivals |
| 0:45–0:50 | tarjeta final | El logo sobre la plaza desenfocada | Acceso anticipado en Steam · Agréguelo a su lista de deseados | Coming to Steam Early Access · Wishlist it now |

- **Música**: la cumbia del juego (`audio/music/cumbia.ogg`, hecha por el generador del proyecto, sin problema de licencia), con fundido al principio y al final.
- **Textos**: abajo al centro, en Baloo 2 (la fuente del juego), con un fondo oscuro suave para que se lean sobre cualquier toma.
- **Ritmo**: tomas de 2,5 a 5 segundos, unidas con fundidos cortos (0,4 s). La primera toma lleva dos textos seguidos. Lo de "antes y después" del local usa el mismo movimiento de cámara en las dos tomas para que se note el cambio.
- Los letreros del mundo (la pizarra de precios, las fachadas) quedan en español en los dos tráileres: son parte de la calle (D-210).

## Cómo grabar las tomas

Las tomas son escenas de captura: `tools/marketing/trailer_tomas.tscn` arma cada lugar como en una partida (clientes, empleados, pescado en la tabla), sin interfaz ni globos de texto, y mueve una cámara de cine con arranque y frenada suaves. Los primeros 2 segundos de cada toma son para que el lugar se arme; el montaje los corta.

Todas las tomas y el montaje (español e inglés), en un comando:

```bash
tools/marketing/grabar_trailer.sh
```

Una sola toma (por ejemplo, para cambiar su cámara en `TAKES`, dentro de `trailer_tomas.gd`):

```bash
godot --path . --write-movie builds/trailer/tomas/tabla.avi --fixed-fps 30 --resolution 1920x1080 res://tools/marketing/trailer_tomas.tscn -- tabla
```

Con `-- tabla cuadros <carpeta>` (y una ruta completa) la toma guarda además tres cuadros en PNG: el principio, la mitad y el final del movimiento, iguales a los del video. Sin `--write-movie` sirven para revisar el encuadre sin grabar; a 1920×1080 sirven de capturas para la tienda.

Todo queda en `builds/trailer/` (no se sube a GitHub): `tomas/*.avi`, `cuadros/*.png` (tres de cada toma), `trailer_es.mp4`, `trailer_en.mp4` y una tira de cuadros de cada tráiler (`*_cuadros.jpg`) para revisarlos de un vistazo.

## Para la versión final
- **Grabar en su PC**, con calidad Ultra y a **60 cuadros por segundo** (`--fixed-fps 60`, y `FPS = 60` en `trailer_tomas.gd` y `montar_trailer.py`): el borrador se grabó a 30 en el servidor, sin tarjeta de video (el resultado es el mismo, solo tarda más).
- Revisar el montaje en un editor de video (DaVinci Resolve y Shotcut son gratuitos) si quieren cambiar los tiempos o agregar sonidos del juego encima de la música; las tomas `.avi` traen su propio sonido.
- Steam pide el tráiler en `.mp4` (H.264), 1920×1080, y recomienda subir también una versión sin texto si la página va en varios idiomas: los dos borradores (español e inglés) ya salen por separado.
