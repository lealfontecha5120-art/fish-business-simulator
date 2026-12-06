# Tráiler: guion, tomas y montaje

Un tráiler de unos **50 segundos** para la página de Steam (Steam recomienda que muestre el juego desde el primer
segundo y que dure poco). Rehecho en la Fase 20 (P-17): el de la Fase 12 era un paseo de cámara sin manos, interfaz ni
sonidos del juego, y no mostraba la finca. Ahora **la mitad de las tomas son jugando de verdad** (por los ojos del
jugador y con el HUD: las manos en la tabla, la plata que sube al vender, el modo construir, la banda de la finca a
mano, la vista de arriba de las ocho líneas, la exportadora) y **el segundo acto ocupa el último tercio**. Todo lo que
se ve sale del juego: las tomas se graban con el **modo Movie Maker de Godot** (`--write-movie`), que guarda cada
cuadro sin saltos aunque el computador sea lento, y el montaje se arma solo con `ffmpeg`.

## Guion

Ronda 1 del jurado (Fase 20): el tráiler abre jugando (las manos en la tabla desde el primer cuadro, después el
regateo); la toma de la calle desde lejos va tercera y dura 2 s, porque en Steam el tráiler arranca sin sonido y se
juzga en los primeros segundos. Las tomas de la finca se graban con la planta produciendo (cajas y plata del día en el
HUD) y con menos neblina. Los tiempos de abajo, desde la calle, corren unos 2 s antes (el total queda en unos 50 s).

"Juego" = jugando, con la interfaz (se graba en cada idioma); "cine" = cámara de cine, sin interfaz (una sola vez,
salvo la llegada a la finca, que lleva letreros traducidos).

| Tiempo | Toma | Clase | Imagen | Texto (ES) | Texto (EN) |
|---|---|---|---|---|---|
| 0:00–0:04 | `tabla` | juego | Por los ojos del vendedor: las manos escaman, evisceran y filetean (escamador, cuchillo), las escamas saltan; el aviso "Mantenga clic: Filetear" y el HUD | Escame y corte cada pedido | Scale and cut every order |
| 0:04–0:08 | `venta` | juego | Detrás de la carretilla: la clienta regatea ("¿Me lo deja en…?"), se le da la ñapa, paga; el "+$" sobre ella, "Venta: +$" y la plata del HUD que sube; otra venta | Venda, regatee… o dé la ñapa | Sell, haggle… or throw in a ñapa |
| 0:08–0:10 | `barrio` | cine | La cámara baja sobre el barrio La Esperanza: la carretilla con su sombrilla, el vendedor y la fila (el final de la toma, 2 s) | Su carretilla en Bucaramanga, Colombia | Your cart in Bucaramanga, Colombia |
| 0:13–0:16 | `plaza` | cine | La plaza de mercado llena, por el pasillo | Gane fama en la plaza de mercado | Make a name at the market hall |
| 0:16–0:18 | `renovacion` | cine | El local abandonado: basura, paredes sucias, baldosas rotas | Arregle un local abandonado | Fix up an abandoned shop |
| 0:18–0:21 | `reformado` | cine | El mismo local con el mismo movimiento de cámara, arreglado y abierto | …y ábralo como pescadería | …and open your own fish shop |
| 0:21–0:24 | `construir` | juego | El modo construir desde arriba, con su interfaz: una vitrina, una nevera y una mesa se ponen una tras otra (la plata baja, la lista "Para abrir la pescadería" se llena) | Amóblelo a su gusto | Furnish it your way |
| 0:24–0:27 | `pescaderia` | juego | Por los ojos del dueño en la pescadería de la plaza: el ayudante, el aseador, clientes y el HUD | Contrate empleados y crezca | Hire staff and grow |
| 0:27–0:30 | `feria` | cine | La calle en la Feria de Bucaramanga, con banderines | Temporadas y fiestas | Seasons and festivals |
| 0:30–0:32 | `noruega` | cine (en cada idioma) | La llegada a la finca desde el aire: la cámara baja hacia la planta, con la exportadora, el fiordo, el carguero y las montañas detrás | Después, cruce el océano | Then cross the ocean |
| 0:32–0:36 | `banda` | juego | El primer día en la finca: las manos trabajan la bandeja en la banda (chispas, el sonido de la estación), con el HUD de la finca | Trabaje la banda con sus manos | Work the line by hand |
| 0:36–0:39 | `lineas` | juego | La vista de arriba del juego: las ocho líneas llenas, cada una con su color y su número pintado en el piso | Crezca hasta ocho líneas | Grow to eight processing lines |
| 0:39–0:42 | `exportadora` | juego | Caminando por la exportadora llena: estanterías con cajas de cada color, contenedores, el montacargas | Exporte a Japón, España y EE. UU. | Export to Japan, Spain and the US |
| 0:42–0:45 | `muelle` | cine | El muelle desde arriba: los barcos, el carguero y las jaulas de salmón en el fiordo | Muelle propio, flota y jaulas de salmón | Your own dock, fleet and salmon pens |
| 0:45–0:47 | `aurora` | cine | La noche polar: la aurora en cortinas sobre los cerros con nieve | Bajo la aurora boreal | Under the northern lights |
| 0:47–0:52 | tarjeta final | | El logo sobre la aurora desenfocada | Próximamente en Steam · Agréguelo a su lista de deseados | Coming soon to Steam · Wishlist it now |

- **Sonido**: los sonidos del juego de cada toma (el Movie Maker los guarda en el `.avi`: la caja registradora, las
  monedas, el escamador, el cuchillo, los muebles al ponerlos, la banda, los ambientes) van encima de la cumbia del
  juego (`audio/music/cumbia.ogg`, hecha por el generador del proyecto, sin problema de licencia), que entra y sale con
  fundido. La mezcla se lleva a **−16 LUFS** integrados con el pico real por debajo de **−1,5 dBTP** (`loudnorm` de
  ffmpeg en dos pasadas).
- **Textos**: arriba a la izquierda (donde el HUD no tiene nada), en Baloo 2 (la fuente del juego), sobre un recuadro
  azul noche; entran y salen con un fundido corto. La primera toma lleva dos textos seguidos.
- **Ritmo**: tomas de 2,6 a 4,6 segundos, unidas con fundidos cortos (0,4 s). El "antes y después" del local usa el
  mismo movimiento de cámara en las dos tomas para que se note el cambio.
- **Interfaz**: la del juego, sin nada de las herramientas: los avisos de la mañana (el día, la bienvenida a la finca,
  "Prueba rápida") se limpian antes de grabar, la ayuda de teclas va oculta (ni siquiera la línea "F1: ver los
  controles"; Fase 23) y no hay contadores de prueba. En el tráiler en inglés, la interfaz va en inglés.
- Los letreros de la calle (la pizarra de precios, las fachadas) quedan en español en los dos tráileres: son parte
  del lugar (D-210). Los de la planta de Noruega el juego los traduce ("La exportadora" / "The export company"):
  salen en las tomas de juego y en la llegada a la finca, que se graban en cada idioma; las demás de cine no los
  muestran (Fase 23: el muelle terminaba en el letrero "La flota y la acuicultura", en español también en el tráiler
  en inglés).
- **Fase 23** (la versión candidata): todas las tomas se volvieron a grabar con el texto final (en inglés, "The
  plant"), y algunas se ajustaron: el muelle va más alto, sobre los barcos; la aurora empieza mirando un poco más
  arriba; en la banda no salen los letreros de la estación (quedaban debajo del texto del montaje) y en la
  pescadería tampoco el del teléfono. Lo revisado está en `docs/beta/medidas/fase23/material_tienda.md`.
- **Fase 28** (P-83, con las caras de la Fase 27 y el letrero del puesto en una línea): la toma de "Después, cruce el
  océano" ya no es el puerto de Noruega del primer acto (salía con la pizarra de precios en español también en el
  tráiler en inglés) sino la llegada a la finca desde el aire. Como los letreros de las naves ("La planta", "La
  exportadora") cambian con el idioma, esa toma de cine se graba en los dos idiomas (`CINE_IDIOMAS` en
  `grabar_trailer.sh`). Se volvieron a grabar todas las tomas con gente o con interfaz; la del local abandonado, el
  muelle y la aurora (cine, sin gente cerca ni interfaz) son las de la Fase 23. Lo revisado está en
  `docs/beta/medidas/fase28/material_tienda.md`.

## Cómo grabar las tomas

Las tomas son escenas de captura: `tools/marketing/trailer_tomas.tscn` arma cada lugar como en una partida (clientes,
empleados, pescado en la tabla, la finca llena) y hace lo que pasa en la toma: trabajar con un clic (el mismo camino
que mantener el clic, con las manos y los sonidos), atender la fila (`serve`, el regateo y la ñapa), poner muebles en
el modo construir. Los primeros 2 segundos de cada toma (5 en la de la venta, mientras la fila llega) son para que el
lugar se arme; el montaje los corta.

Todas las tomas (las de juego en español y en inglés) y el montaje, en un comando (en el servidor tardó unas 2 horas;
en un PC con tarjeta de video, unos minutos):

```bash
tools/marketing/grabar_trailer.sh
```

Una sola toma (por ejemplo, para cambiar su cámara en `TAKES`, dentro de `trailer_tomas.gd`):

```bash
tools/marketing/grabar_trailer.sh tabla
```

Para revisar un encuadre sin grabar, un solo cuadro (aquí, a la mitad del movimiento):

```bash
godot --path . --resolution 1920x1080 res://tools/marketing/trailer_tomas.tscn -- tabla foto 50 /tmp/tabla.png
```

- El Movie Maker graba al tamaño de la ventana del proyecto (1600×900); `grabar_trailer.sh` pone un `override.cfg`
  mientras graba para que salga a 1920×1080, y lo borra al terminar.
- Todo queda en `builds/trailer/` (no se sube a GitHub; otra carpeta con `TRAILER_OUT=<carpeta>`): `tomas/*.avi` (las
  de cine), `tomas/es/` y `tomas/en/` (las de juego), cuadros de cada toma, `trailer_es.mp4`, `trailer_en.mp4` y una
  tira de cuadros de cada tráiler (`*_cuadros.jpg`, uno cada 2 s) para revisarlos de un vistazo. Los dos tráileres se
  copian a `marketing/paquete_steam/trailer/`.
- **Clips para redes**: `tools/marketing/clips_redes.sh` arma los 10 de `marketing/paquete_steam/borradores/redes.md`
  con las mismas tomas (horizontal y vertical, 3 MB o menos cada uno).
- **Capturas de la tienda**: `tools/marketing/capturas_tienda.sh` toma un cuadro de varias de estas tomas (y de unas
  quietas, `foto_*`) en cada idioma.

## Para la versión final
- **Grabar en su PC**, con calidad Ultra y a **60 cuadros por segundo** (`--fixed-fps 60`, y `FPS = 60` en
  `trailer_tomas.gd`, `montar_trailer.py` y `clips_redes.sh`): el que está en el paquete se grabó a 30 en el servidor,
  sin tarjeta de video (el resultado es el mismo, solo tarda más).
- Steam pide el tráiler en `.mp4` (H.264), 1920×1080, y deja subir una versión por idioma: los dos (español e inglés)
  ya salen por separado.
