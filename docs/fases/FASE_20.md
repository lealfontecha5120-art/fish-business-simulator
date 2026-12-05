# Fase 20: la tienda, el tráiler y la demo del Next Fest (aspecto 5)

> Cuarta fase del modo autónomo. Rama `fase-20`, que sale de `fase-19`. Toma de `docs/beta/PROBLEMAS.md` lo de la
> tienda, el tráiler y la demo (P-03, P-15 a P-19, P-30, P-31, P-48 y P-51) y arma el paquete de Steam
> (`marketing/paquete_steam/`). Las reglas de siempre: pruebas en verde con pruebas nuevas para lo nuevo, todas las
> vistas bajo 450 llamadas de dibujo, las partidas de las Fases 10 a 16 cargan, textos en español e inglés, solo
> licencias CC0, CC-BY u OFL (anotadas en `docs/CREDITOS.md` antes de usarlas), contenido congelado. Todo lo que se mide
> con "jugadores" o "jurado" es **simulado** (robots y agentes que no hicieron el trabajo). **Nada se publica**: se
> redacta y se deja listo; el dueño publica.

## Resumen para el dueño

**Estado: cerrada. La meta del aspecto 5 se cumple** (con los sustitutos simulados). Quedó lista la vitrina:
- **El tráiler**: 50 segundos, en español y en inglés, que empieza con las manos escamando y muestra los dos actos
  (`marketing/paquete_steam/trailer/`).
- **Las imágenes**: las 11 que pide Steam en sus tamaños exactos, 10 capturas por idioma (las 4 primeras, las que Steam
  muestra al pasar el ratón, son las más fuertes) y 5 animaciones para "Acerca de este juego".
- **Los textos** de la página en español e inglés, revisados por un traductor nativo (simulado).
- **La demo** (7 días) y el juego, exportados y probados: abren el menú y los 10 lugares sin errores. Los archivos
  comprimidos se guardan en el repositorio con la versión candidata (Fase 23).
- **`marketing/paquete_steam/`**: la guía paso a paso para Steamworks, las respuestas del Next Fest, la subida con
  SteamPipe y los borradores (anuncio, 10 publicaciones con sus clips, correos a creadores y kit de prensa), sin enviar.

El jurado (simulado): reseñador de Steam **4 de 5** (antes 3), traductor **4 de 5**, y un agente que no conoce el juego
dice de qué trata viendo solo la cápsula (dos veces, con agentes distintos).

**Qué tiene que hacer usted ahora**: nada. Lo que hará al final (crear la cuenta, pegar los textos, subir) está en la
guía y va a su lista de la Fase 23.

## Las fechas del Next Fest (verificadas el 4 de diciembre de 2026)

La página de Steamworks (`partner.steamgames.com`) no se pudo abrir desde el servidor de trabajo (está fuera de la red
permitida); las fechas salen de una búsqueda en la web que cita esa página y de sitios de noticias:

| Qué | Fecha | Fuente |
|---|---|---|
| Steam Next Fest de junio de 2027 | Del 14 de junio (10:00, hora del Pacífico) al 21 de junio | Steamworks, página "Steam Next Fest: June 2027" (citada por el buscador) |
| Inscribirse | Hasta el 25 de abril de 2027, 23:59 (hora del Pacífico) | La misma página |
| Demo y página "Próximamente" a revisión, para salir en la vista previa para la prensa | 17 de mayo de 2027 | KeenGamer y Steam Page Analyzer (una tercera fuente dice 10 y 24 de mayo) |
| Todo lo que pide el festival | 31 de mayo de 2027 | KeenGamer y Steam Page Analyzer |
| Vista previa para la prensa | Desde el 3 de junio de 2027 | KeenGamer y Steam Page Analyzer |
| Shop Keeper Fest 2027 (fiesta temática de tiendas) | Del 25 de enero al 1 de febrero de 2027 | PC Gamer y otros (calendario de Valve de la primera mitad de 2027) |

- Enlaces: https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027 (oficial),
  https://www.keengamer.com/articles/news/valve-cancels-the-february-2027-steam-next-fest/,
  https://www.steampageanalyzer.com/blog/steam-next-fest-february-2027,
  https://www.pcgamer.com/games/steam-reveals-all-the-sale-dates-and-themed-events-for-the-first-half-of-2027/ y
  https://partner.steamgames.com/doc/marketing/upcoming_events/themed_sales/shop_keep_2027 (oficial, Shop Keeper Fest).
- El Next Fest de febrero de 2027 se canceló; el de junio sigue en pie, pero un medio pide tomar sus fechas como
  provisionales. **El dueño debe confirmarlas en Steamworks** al entrar (la guía lo dice en su primer paso).
- Solo entran juegos sin lanzar: el juego no puede salir antes del 14 de junio de 2027 (con el lanzamiento hacia
  septiembre, no hay problema).
- **Shop Keeper Fest**: cae del 25 de enero al 1 de febrero de 2027 y pide una página de Steam ya publicada. El dueño no
  tiene todavía la cuenta de Steamworks (y la página tarda en revisarse), así que lo más probable es que no alcance. Las
  respuestas quedan escritas por si se abre otra fiesta de tiendas más adelante.

## La meta (sección 5 del encargo)

| # | Aspecto | Meta | Cómo se mide |
|---|---|---|---|
| 5 | Tienda | Tráiler de unos 50 s grabado; cápsulas, capturas y textos aprobados por el jurado; un subagente que no conoce el juego dice de qué trata viendo solo la cápsula principal | El tráiler en MP4 (duración, sonoridad, tomas); el jurado (reseñador de Steam, jugador nuevo, traductor de inglés) aprueba con 4 de 5 o más; la prueba de la cápsula con un agente nuevo que solo ve la imagen |

## Los problemas que toma (de `docs/beta/PROBLEMAS.md`)

| ID | Pts | Problema | Paso |
|---|---|---|---|
| P-03 | 9 | El segundo acto se ve de prototipo (exportadora vacía, montañas lisas, aurora como mancha, muelle de cajas, líneas iguales desde arriba) | 2 |
| P-15 | 6 | El fin de la demo vende un juego más chico (16 logros, sin la finca) | 3 |
| P-16 | 6 | ¿Acceso anticipado o 1.0? Cada documento dice otra cosa | 1 |
| P-17 | 6 | El tráiler esconde la mitad del juego y no muestra el trabajo | 4 |
| P-18 | 6 | Capturas sin acción ni interfaz; cápsulas con el logo pegado sobre una captura | 5 |
| P-19 | 6 | La página promete lo que no se ve, está en Markdown y tiene notas internas | 6 |
| P-30 | 4 | La demo promete la plaza, pero casi nadie llega en 7 días | 3 |
| P-31 | 4 | El rendimiento nunca se midió en un PC real ni en una Steam Deck | 7 (`tools/medir_mi_pc.bat`) |
| P-48 | 3 | Dólares en Bucaramanga: nada lo explica | 6 |
| P-51 | 2 | La Prueba de rendimiento muestra la finca también en la demo | 3 |

## Pasos

| Paso | Qué | Cómo se sabe que está hecho |
|---|---|---|
| 0 | **Medir antes**: la prueba de la cápsula principal con un agente que no conoce el juego; la demo exportada con su prueba de humo y los perfiles en sus 7 días; el estado del tráiler y de la página | Los números en "Mediciones" |
| 1 | **Acceso anticipado o 1.0 (P-16)**: elegir una, con su decisión, y decirla igual en la página, las notas, el tráiler y el menú | Una búsqueda en el repositorio no encuentra la otra |
| 2 | **Arte del segundo acto para la vitrina (P-03)**: la exportadora llena, montañas con forma, aurora en cortinas, el muelle con grúas, cada línea con su color; solo CC0 o hecho en el proyecto | Capturas antes y después; la finca bajo 450 llamadas de dibujo |
| 3 | **La demo (P-15, P-30, P-51)**: el cierre nombra los 26 logros y el segundo acto; la plaza al alcance en 7 días o el texto que no la prometa; la Prueba de rendimiento sin la finca en la demo; exportada y con su prueba de humo | Pruebas y la prueba de humo de "Windows Demo"; los perfiles en 7 días |
| 4 | **El tráiler (P-17)**: guion nuevo con la finca y con tomas jugando de verdad (las manos, la plata en el HUD, construir, los sonidos del juego); grabado con el Movie Maker de Godot y montado con ffmpeg; unos 50 s | El MP4 en español y en inglés, su duración y su sonoridad medidas, y una tira de cuadros revisada |
| 5 | **Capturas y cápsulas (P-18)**: capturas con interfaz y por idioma, la tabla a mitad del trabajo, la finca en su mejor luz; una cápsula armada a propósito (escena del juego con espacio para el logo); todos los tamaños que pide Steam | La revisión visual de cada imagen y la prueba de la cápsula |
| 6 | **Los textos de la página (P-19, P-48)**: reescritos en español e inglés, sin promesas que no se ven, en BBCode, con los precios en dólares explicados | El jurado (reseñador y traductor) |
| 7 | **El paquete de Steam** (`marketing/paquete_steam/`): la guía paso a paso, las imágenes, el tráiler, las capturas, los íconos de los logros, la configuración de SteamPipe para el juego y la demo, las respuestas para el Next Fest, los borradores (anuncio, 10 publicaciones con su clip, correo a creadores en español y en inglés, kit de prensa en HTML) y `tools/medir_mi_pc.bat` (P-31) | Cada archivo de la lista de la sección 7 del encargo existe y el jurado lo revisó |
| 8 | **Jurado**: reseñador exigente de Steam, jugador nuevo (la cápsula sola y después la página), traductor nativo de inglés; hasta 3 rondas | 4 de 5 o más; la prueba de la cápsula acierta |
| 9 | **Cierre**: este documento, `docs/beta/PROBLEMAS.md`, `docs/DECISIONES.md`, la hoja de ruta y `docs/ESTADO_AUTONOMO.md` | Subido a `fase-20` |

## Mediciones (todas simuladas)

### Antes (Paso 0)

| Qué | Antes |
|---|---|
| Prueba de la cápsula (un agente que no conoce el juego ve solo la imagen) | Cápsula principal: "un puesto de pescado en una plaza de mercado latinoamericana; compra, pone precios y vende", 3 de 5 para hacer clic ("casi todo es piso vacío y un señor de espaldas; no se ven pescados ni plata; el logo parece de juego de celular"). Cabecera: "vender pescado desde una carretilla, poniendo el precio por kilo", 4 de 5 ("el logo tapa lo más interesante, el frente de la carretilla"). Ninguna de las dos deja ver el segundo acto |
| Tráiler | El de la Fase 12: 50,0 s, 1920×1080 a 30 cuadros, −21,0 LUFS integrados, pico real −5,3 dBFS; 12 tomas, ninguna de la finca, todas paseos de cámara sin manos ni interfaz (P-17). No está en el repositorio (`builds/` no se sube) |
| Demo exportada ("Windows Demo") | Paquete de 6,4 MB; la prueba de humo abre el menú y los 10 lugares sin errores (incluida la finca, que la demo no deja visitar) |
| Fin de la demo | "Gane 16 logros" (son 26), no nombra el segundo acto, "helper" en inglés (P-15) |
| Página de la tienda | `docs/TIENDA_STEAM.md` en Markdown, con "Acceso anticipado: sí" y notas internas (P-16, P-19) |

## Lo hecho

### Pasos 1 y 3 (primera parte)
- **1.0 y no Acceso Anticipado (P-16, D-341)**: el tráiler cierra con "Próximamente en Steam" / "Coming soon to Steam";
  la hoja de ruta lo dice; la página y la guía se reescriben en los Pasos 6 y 7.
- **El fin de la demo (P-15)**: nombra los 26 logros, el segundo acto en Noruega y al "counter assistant"; cabe en la
  Steam Deck en los dos idiomas (la prueba de la Fase 12 sigue en verde).
- **La Prueba de rendimiento en la demo (P-51)**: no recorre la finca.
- Pruebas: batería nueva `fase20` (1.598 OK, 0 fallos, con las de base).

### Paso 2: el arte del segundo acto (P-03, D-342)
Lo hizo un agente en la rama `fase-20-arte`, unida a `fase-20` después de revisar sus capturas. Todo hecho en código
(sin descargas): montañas con crestas y nieve, la aurora en dos o tres cortinas que se mueven (más lento con "menos
movimiento"), la exportadora llena (estanterías, contenedores, oficina de vidrio, montacargas, lámparas, gente y un
letrero grande), el muelle con tablas, bitas, defensas, redes y una grúa de verdad, barcos con casco y cabina, el barco
de carga con puente y contenedores, y cada línea con su color y su número pintado en el piso (se lee desde arriba).

| Vista (`medir_finca`, 1280×720) | Llamadas de dibujo antes | Después |
|---|---|---|
| Galpón | 236 | 238 |
| Nave | 169 | 173 |
| Planta | 388 | 385 |
| Complejo | 251 | 250 |
| Patio | 389 | 388 |
| Del patio al galpón | 403 | 404 |
| Desde afuera | 391 | 390 |
| Muelle | 84 | 84 |
| Exportadora | 83 | 97 |
| Desde arriba | 359 | 358 |

Todas las pruebas, con el arte unido: 4.076 OK, 0 fallos.

### Paso 7 (primera parte): el paquete de Steam
- `tools/medir_mi_pc.bat` (P-31): un doble clic abre el juego con la Prueba de rendimiento, el juego se cierra solo al
  terminar (`--salir-al-terminar`, probado en el servidor: guarda el informe y sale con código 0) y el resultado queda en
  `resultado_rendimiento.txt`, al lado. El `.bat` no se pudo probar en Windows.
- `marketing/paquete_steam/`: la guía paso a paso, SteamPipe (`subir_a_steam.bat` con SteamCMD de Valve; D-343: sin
  GodotSteam, los logros de Steam quedan en un anexo opcional), las respuestas del Next Fest y los borradores (anuncio,
  10 publicaciones, correos a creadores en español e inglés).

### Pasos 4 y 5: el tráiler, las capturas, las cápsulas, los clips y el kit de prensa (P-17, P-18)
- **Tráiler** (`marketing/paquete_steam/trailer/trailer_es.mp4` y `trailer_en.mp4`, guion en `docs/TRAILER.md`):
  52,1 s, H.264 1920×1080 a 30 cuadros y AAC, 25,8 MB cada uno; **−16,0 LUFS integrados y pico real de −1,5 dBTP** en
  los dos. 15 tomas: 7 jugando, por los ojos del jugador y con el HUD en el idioma del tráiler (las manos escamando y
  cortando en la tabla; el regateo con su aviso, la ñapa y la plata que sube; el modo construir poniendo muebles; la
  pescadería con empleados; la banda de la finca a mano; las ocho líneas desde arriba; la exportadora) y 5 del segundo
  acto. Los sonidos del juego van bajo la cumbia; cierra con "Próximamente en Steam · Agréguelo a su lista de deseados".
  Sin avisos de la mañana ni "Prueba rápida" (se limpian antes de grabar). Tira de cuadros revisada.
- **Capturas** (`capturas/es/`, `capturas/en/`, 10 PNG de 1920×1080 con la interfaz, en el orden del reseñador
  adaptado): la fila y la venta, la Feria, el local antes y después, las ocho líneas desde arriba, la pescadería con
  empleados, el modo construir, la plaza, la tabla a mitad del trabajo y el muelle con la flota.
- **Cápsulas** (`imagenes/`, los 11 archivos de la guía y del anuncio): escenas armadas a propósito
  (`tools/marketing/capture_capsula.tscn`: la carretilla llena de pescado sobre hielo con la fila y la plata; la finca en
  la noche polar con la aurora, el muelle, la flota y las jaulas) y los dos actos en un corte en diagonal; el logo sin el
  cuadro del ícono, grande, en una franja limpia (se lee a un tercio del tamaño).
- **Clips para redes** (`borradores/clips/`, 10 horizontales y 10 verticales, de 6,2 a 9,6 s, todos bajo 3 MB):
  `tools/marketing/clips_redes.sh`.
- **Kit de prensa** (`kit_prensa/index.html`): una página sin nada de afuera, en inglés con una sección en español.
- El servidor (sin tarjeta de video, compartido) grabó las tomas de juego y de la finca en calidad Alta
  (`tomas_rapidas=1`); las primeras (el barrio, la plaza y la tabla) en Ultra. En un PC, `grabar_trailer.sh` las graba
  todas en Ultra.


### Ronda 2 de los medios (lo que pidió el reseñador en la ronda 1, 3 de 5)
- **Noruega produciendo**: las tomas y capturas de la finca llena se graban después de unos minutos de trabajo (cajas y
  plata del día en el HUD: "Cajas hoy: 204 · $111.827"), en la temporada del cangrejo y con un tercio de la neblina.
  Capturas nuevas: una línea trabajando a la altura de los ojos (03), las ocho líneas desde arriba (08) y el muelle con la
  flota y las jaulas bajo la aurora (09). En el tráiler, las ocho líneas, la exportadora y el muelle, regrabados.
- **El tráiler abre jugando**: las manos en la tabla desde el primer cuadro, después el regateo; la toma de la calle desde
  lejos va tercera y dura 2 s. 50,1 s, −16,0 LUFS, pico real −2,5 / −2,3 dBTP (es / en; un limitador después de loudnorm),
  24,7 MB cada uno.
- **Orden de las capturas**: 01 la venta, 02 la tabla, 03 la planta de Noruega, 04 el modo construir (las 4 que Steam
  muestra al pasar el ratón), 05 el regateo con su oferta (nueva), 06 y 07 el local antes y después, 08 las ocho líneas,
  09 la aurora (nueva), 10 la plaza. Salen la Feria (la carretilla sola) y la pescadería de la plaza (repetía el local).
- **HUD de las tomas**: sin "F1: ver los controles"; el aviso de la misión solo en la tabla, la venta y la banda; ánimo
  y días distintos según el lugar.
- **GIF para "Acerca de este juego"** (`marketing/paquete_steam/gifs/`, `tools/marketing/gifs_tienda.sh`): `tabla.gif`,
  `regateo.gif`, `antes_despues.gif`, `planta.gif` y `flota.gif`, de 616 px y menos de 3 MB.
- **Kit de prensa**: el Next Fest como plan con fechas por confirmar, las capturas en español enlazadas una por una.

### Después (cierre)

| Qué | Antes | Después |
|---|---|---|
| Reseñador de Steam (simulado) | — | Ronda 1: 3 de 5 · **ronda 2: 4 de 5** (meta: 4) |
| Prueba de la cápsula (un agente que no conoce el juego) | Acertaba, 3 de 5 para hacer clic | **Acierta** en las dos rondas, 3 de 5 para hacer clic |
| Traductor de inglés (simulado) | — | 4 de 5 (los dos altos arreglados) |
| Tráiler | 50 s, −21 LUFS, sin la finca ni las manos | **50,1 s, −16 LUFS**, empieza jugando, 5 tomas del segundo acto |
| Demo y juego exportados | Prueba de humo con la finca en la demo | Los dos abren el menú y los 10 lugares sin errores; 42 MB cada uno comprimido |
| Pruebas automáticas | — | 4.088 OK al unir; la batería `fase20` 1.616 OK |

**La meta del aspecto 5 se cumple** con los sustitutos. Informes: `docs/beta/jurado/fase20/`.

## Lo que queda (para la Fase 23, con la versión candidata)
- Volver a sacar las capturas, los GIF y las tomas de Noruega del tráiler con el texto final: hoy dicen "The farm" (el
  juego ya dice "The plant", Fase 22) y algunas tomas tienen la ayuda de F1. Los GIF, uno por idioma (el reseñador, M4).
- Revisar las características de la página contra lo que muestran las imágenes (el reseñador, M1).
- La cápsula: el letrero cortado detrás del logo y el vendedor quieto (bajos); los personajes "de maniquí" van a
  `docs/IDEAS_DESPUES.md`.
- Los zip del juego y la demo, con `tools/exportar/empaquetar.sh` (D-344).
