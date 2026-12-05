# El material de la tienda con la versión candidata (Fase 23)

Lo que quedaba de la Fase 20 (`docs/fases/FASE_20.md`, "Lo que queda"): volver a sacar las capturas, el tráiler, los
clips y los GIF con el texto final (la Fase 22 cambió el inglés: la finca es "The plant", no "The farm"), sin la
ayuda de F1, con los GIF en los dos idiomas (el reseñador, M4) y con las características de la página revisadas contra
las imágenes (el reseñador, M1). Todo sale del juego con las herramientas de siempre; los arreglos van en las
herramientas de captura (`tools/marketing/trailer_tomas.gd` y los scripts), no en el juego.

## Qué se volvió a sacar

| Qué | Cómo | Queda en |
|---|---|---|
| Las 10 capturas en español y en inglés, a 1920×1080 en calidad Ultra (todas en PNG de menos de 2,5 MB) | `tools/marketing/capturas_tienda.sh` (y las que se repitieron, con el mismo comando de Godot que usa el script) | `marketing/paquete_steam/capturas/{es,en}/` |
| El tráiler en español y en inglés: unos 49 s, H.264 1920×1080, de menos de 25 MB cada uno; abre jugando (las manos en la tabla) | `tools/marketing/grabar_trailer.sh` (22 tomas con el Movie Maker; unas 4 horas en el servidor con otras pruebas corriendo) | `marketing/paquete_steam/trailer/` |
| Los 10 clips para redes con su versión vertical (con la interfaz en inglés, como antes) | `tools/marketing/clips_redes.sh` | `marketing/paquete_steam/borradores/clips/` |
| Los 5 GIF de "Acerca de este juego", ahora uno por idioma | `tools/marketing/gifs_tienda.sh` (arma los clips de cada idioma en una carpeta temporal) | `marketing/paquete_steam/gifs/es/*_es.gif`, `gifs/en/*_en.gif` |

## Lo que se miró a ojo

- **Las 20 capturas**, una por una, a tamaño completo (y algunas otra vez después de cada arreglo).
- **El tráiler en inglés**: un cuadro por segundo (50 cuadros) con el recuadro del HUD ampliado: en todas las tomas
  de Noruega dice "The plant" ("La Esperanza neighborhood" y "Shop at the market hall" en las de Colombia). No hay
  "farm" en ningún texto de la interfaz (en la vista de arriba de las ocho líneas, el letrero del muelle queda en el
  borde de arriba, demasiado pequeño para leerse). Además, cuatro cuadros completos de la segunda mitad (la banda,
  las ocho líneas, la exportadora, la aurora), la tira de cuadros de los dos tráileres (uno cada 2 s) y la toma de la
  venta cinco cuadros por segundo (ahí estaba el aviso encima del texto).
- **El tráiler en español**: la tira de cuadros completa.
- **Los GIF**: la primera, la del medio y la última imagen de cada uno, en los dos idiomas (el HUD en el idioma de
  cada carpeta).
- **Los clips**: un cuadro de cada uno de los 10, uno de una versión vertical y la tarjeta final del de la demo.
- **Las cápsulas** (`marketing/paquete_steam/imagenes/`): se miró la principal; no tienen interfaz ni texto del juego
  (solo el logo y el "+$8.75" que sube), así que no cambian con la Fase 22 y no se rehicieron.

## Lo que se encontró y se arregló

| Dónde | Qué se veía | Arreglo (en las herramientas de captura) |
|---|---|---|
| Capturas de la venta y de la tabla, y las tomas del tráiler con HUD | "F1: ver los controles" abajo a la izquierda: `GameState.new_game()` dejaba la ayuda en automático y el HUD la volvía a mostrar con la primera venta, aunque la herramienta la ocultaba al empezar | La herramienta pone la ayuda en el modo "oculta" (el mismo que el jugador elige con F1) después de armar la partida |
| 04, la planta | El letrero de la estación más cercana ("Eviscerado") enorme y montado sobre el de la línea de atrás | Sin los letreros a menos de 5,5 m de la cámara en esa captura |
| 06 y 07, el local antes y después | El letrero "LISTA DE TAREAS" cortado en el borde derecho | La cámara un poco girada a la derecha (la misma en las dos, para comparar) |
| 07, el local abierto | "Ánimo 40 %" en el HUD (pasar el día lo bajaba) y el letrero del ayudante blanco sobre la ventana, sin leerse | El ánimo y la energía de un día normal después de pasar el día; sin los letreros a menos de 4 m |
| 08, el modo construir | La tarjeta de arriba con un tercio en blanco (el renglón vacío del mensaje y el alto que tomó al abrir) | Sin ese renglón y la tarjeta de su alto justo (también en la toma del tráiler) |
| 05, la plaza | El jugador (en tercera persona) justo delante del letrero de su puesto, con el letrero de la carretilla y el de la caneca encima | La cámara mira hacia los puestos: el letrero "PLAZA DE MERCADO" entero y el puesto del jugador a su derecha; sin esos dos letreros |
| 01 en inglés, la venta | Un pedido de matrimonio que pasaba por la calle y ponía su aviso grande arriba | La gente que pasa es de los tipos de todos los días (sin matrimonio ni influenciadora); se repitió la captura |
| Tráiler, el muelle | Terminaba en el letrero "La flota y la acuicultura", que tapaba los barcos y salía en español también en el tráiler en inglés (el juego en inglés dice "The fleet and fish farm") | La cámara va más alta, sobre los barcos, el carguero y las jaulas, sin el letrero |
| Tráiler, la aurora | Abajo a la izquierda asomaba cortado ese mismo letrero | Empieza mirando un poco más arriba |
| Tráiler, la banda | El letrero de la estación ("Receiving and weighing") quedaba debajo del texto del montaje y no se leía ninguno de los dos | Sin los letreros de la estación en esa toma |
| Tráiler, la pescadería | El letrero del teléfono cortado por la pared ("fono") junto al texto del montaje | Sin ese letrero |
| Tráiler, la venta | El aviso "¡Misión cumplida…!" aparecía encima del texto "Venda, regatee… o dé la ñapa" mientras se iba | La toma dura 3,6 s en el montaje (antes 4,6); el tráiler queda en unos 49 s |

## Las características de la página (el reseñador, M1)

La lista de `docs/TIENDA_STEAM.md` (y la del kit de prensa, igual) quedó con lo que se ve, en los dos idiomas:

| Punto | Dónde se ve |
|---|---|
| Primera y tercera persona | Capturas 01, 02 (primera) y 05 (tercera) |
| Preparar a mano: escamar, eviscerar y cortar | Captura 02, GIF de la tabla, tráiler 0:00 |
| Clientes de muchos tipos, regateo y ñapa | Capturas 01 y 10 (vecina habitual, chef, turista; "¿Me lo deja en…?"), GIF del regateo, tráiler 0:04 |
| Misiones con premio y 26 logros | La tarjeta de la misión en las capturas 01, 02 y 10 y en el tráiler. Los logros los muestra Steam |
| Un local abandonado para arreglar y abrir | Capturas 06 y 07, GIF del antes y después, tráiler |
| Modo construir con rejilla, girar y deshacer | Captura 08 (la rejilla y las teclas R y Z) y tráiler |
| Ayudante de mostrador, aseador y domiciliario | Captura 07 (los tres con su letrero) y la pescadería del tráiler |
| De la calle a la plaza, temporadas y fiestas | Capturas 01 y 05; la Feria de Bucaramanga en el tráiler |
| El segundo acto: la banda a mano, ocho líneas con operarios, muelle, flota, jaulas y exportadora | Capturas 03, 04 y 09; GIF de la planta y de la flota; tráiler desde 0:32 |
| Partidas, mando y accesibilidad | Son datos de la página (Steam muestra el mando y la accesibilidad en su columna) |

Lo que el juego tiene pero ninguna imagen muestra (Girón y Floridablanca, la lluvia, el inspector, los pedidos de
restaurantes y matrimonios, la subasta, el laboratorio, el final) quedó junto en un punto, "Y más por descubrir",
como propuso el reseñador; la casa y el libro de cuentas salieron de la lista. "Cinco zonas" pasó a "de la calle del
barrio a la plaza de mercado". El inglés dice "the plant" (`docs/GLOSARIO_INGLES.md`).

## Los GIF por idioma

`gifs/es/` y `gifs/en/` traen los mismos cinco (la tabla, el regateo, el antes y el después, la planta y la flota),
de 616 px de ancho y menos de 3 MB, con el idioma en el nombre (`tabla_es.gif`, `tabla_en.gif`...): Steam guarda
todas las imágenes de la descripción en la misma carpeta y con el mismo nombre la del segundo idioma pisaría la del
primero. El bloque en español de `docs/TIENDA_STEAM.md` usa los `_es` y el inglés los `_en`; la guía paso a paso dice
cuáles subir con cada pestaña. El del antes y el después y el de la flota no tienen interfaz (son tomas de cine), así
que en los dos idiomas son la misma imagen. Los GIF de un solo idioma de la Fase 20 se borraron.
`tests/fase20_tests.gd` revisa las dos carpetas, el peso, la guía y que cada bloque use solo los de su idioma.

## Lo que queda

- **Lo que no es de las herramientas** (se ve en las capturas; es del juego):
  - El modo construir: el panel de abajo tiene un renglón vacío (el de la información del mueble) y la lista de
    teclas de arriba sigue siendo larga (tres renglones).
  - En la vista de arriba de las ocho líneas el punto de mira queda en el centro de la imagen.
  - En la plaza, el letrero del cliente que espera en el puesto ("Mojarra roja · en filete / Regateador") tapa parte
    del letrero "PESCADERÍA" del puesto.
  - En la captura 09 en inglés se lee pequeño el letrero del muelle "The fleet and fish farm": es el nombre del
    glosario para la acuicultura ("farm" solo en "fish farm"), no la planta.
- **El azar**: las capturas de la calle y del local cambian un poco cada vez (la gente que pasa, quién entra). La 07
  en inglés quedó sin clientes adentro (con el ayudante, el aseador y el domiciliario); se probó otra vez y salió
  peor (el aseador tapando el borde izquierdo), así que se dejó la primera.
- **Grabar en un PC con tarjeta de video** a 60 cuadros por segundo para la versión final (`docs/TRAILER.md`, "Para
  la versión final"): estas se grabaron a 30 en el servidor.
- La cápsula: el letrero cortado detrás del logo y el vendedor quieto siguen como en la Fase 20 (no se tocaron aquí).
