# Jurado simulado de la Fase 23: el reseñador exigente de Steam (versión candidata 1.0.0)

> **Simulado.** Esta reseña la escribió Claude haciendo el papel de un reseñador de Steam de los que escriben largo y
> votan "No recomendado" cuando algo se ve barato o no cumple lo que promete. **Nadie jugó.** No abrí el juego. Me basé en:
> - la página de la tienda (`docs/TIENDA_STEAM.md`), las notas de la versión (`docs/NOTAS_VERSION.md`) y el kit de
>   prensa (`marketing/paquete_steam/kit_prensa/index.html`);
> - las 20 capturas de `marketing/paquete_steam/capturas/{es,en}/`, vistas una por una, y recortes ampliados de la 04 y
>   de la 05;
> - las 11 imágenes de `marketing/paquete_steam/imagenes/`;
> - los 5 GIF en inglés (primer cuadro, cuadro del medio y último cuadro de cada uno, más la transición del antes y el
>   después);
> - los dos tráileres, con un cuadro cada 3 s y cuadros sueltos de 0:25 a 0:32;
> - la guía `marketing/paquete_steam/GUIA_PASO_A_PASO.md`;
> - los registros de los robots: `docs/beta/perfiles/*.md`, `fase19/`, `fase21/mando/`, `fase22/` y `fase23/`.
>
> Para comparar usé las reseñas anteriores (`docs/beta/jurado/resenador_steam.md`, de la Fase 17, y
> `docs/beta/jurado/fase20/resenador_ronda2.md`), el informe `docs/beta/medidas/fase23/material_tienda.md` y
> `docs/beta/PROBLEMAS.md`. Cuando digo "vi" o "jugué", hablo de lo que muestran esas imágenes y esos robots. Los cuadros
> que saqué están fuera del repositorio, en `scratchpad/jurado23_resenador/`.

## 1. Mi voto y la reseña

**Voto: Recomendado** (por poco, y con un descuento de lanzamiento).

> Hace unas fases vine a destrozar este juego y hoy me toca cambiar el voto. La primera hora es su mejor carta. Tiene la
> carretilla con la sombrilla naranja en el barrio La Esperanza, las manos fileteando la mojarra roja con el pedido
> encima, el cliente que pregunta "¿Me lo deja en $1,80?" y la ñapa de limones. No he visto nada parecido en otro
> simulador de tienda. El segundo acto en Noruega ya no parece un prototipo. Hay aurora en cortinas, barcos con casco,
> contenedores, una grúa, la exportadora llena con montacargas y ocho líneas de colores con su número. La página, por
> fin, solo promete lo que se ve, y lo demás lo deja en "Y más por descubrir". Ahora, que no me vendan humo. Los
> personajes son muñecos de madera sin cara. Adentro, la planta tiene paredes rojas lisas y medio piso gris vacío. La
> "pescadería renovada" es un cuarto con una vitrina. Y la toma del tráiler que anuncia el viaje a Noruega usa las
> montañas de pirámide de antes y una pizarra en español, en el tráiler en inglés. Además, nadie ha probado que un
> jugador lento llegue al final del primer acto con esta versión. Los robots rápidos sí llegan; la "novata", con el
> código de hoy, todavía no se ha medido. Por US$14,99 con un 10 % de descuento de salida, lo recomiendo a quien le
> gusten los simuladores de tienda con alma. Si es usted de los que se fijan en los gráficos, mire primero la demo.

**En corto**
- **¿Cumple lo que promete la página?** Sí, casi todo, y es lo que más mejoró. Revisé cada punto de las
  características contra las capturas, los GIF y el tráiler, y todos se ven: primera y tercera persona, preparar a
  mano, regateo, el local abandonado, el modo construir con rejilla, los tres empleados, la plaza, la banda, las ocho
  líneas, la flota y las jaulas. Me quedan tres reparos:
  - La **ñapa**, que es el gancho del juego, casi no se ve. Solo se nota en "Limes 10 → 9" y en el globo "How kind!".
    El aviso de la captura 10 dice "E acepta, clic derecho mantiene el precio" y no muestra la ñapa como opción.
  - Las **notas de la versión** prometen más que la página: "en la Steam Deck", y nadie lo midió (P-31).
  - Las notas dicen "dos actos que se juegan de principio a fin", y eso solo está probado con robots rápidos.
- **¿Se ve bien o barato?** Las dos cosas, según la imagen.
  - Bien: la calle de Bucaramanga, la aurora con la flota (captura 03), las manos en la tabla (02) y el logo. El logo se
    lee hasta en 120×45.
  - Barato: los clientes, que son maniquíes; el interior de la planta (04); el "después" del local en inglés (07); la
    toma del puerto de Noruega del primer acto en el tráiler; y las cápsulas, con el vendedor parado con los brazos
    caídos.
  - En resumen, es un estilo low-poly honesto, más de juego para el celular que de PC. No engaña, pero tampoco luce.
- **¿Qué me haría cambiar el voto a "No recomendado"?** Tres cosas:
  - Que, al medir los dos actos (Fase 24), la novata se quede trabada horas antes de abrir la pescadería, como en el
    último registro completo (`fase19/novata_acto1_d340.md`: compra el local el día 56 y llega al día 120 sin abrir).
  - Que salga a la venta diciendo "en la Steam Deck" y en la Deck no se lea o no corra.
  - Que el tráiler y las capturas salgan con los descuidos de la tabla de abajo (filas 1 a 4). No hunden el juego, pero
    a quien ya duda le dan la razón.
- **¿El precio es justo?** **US$14,99 es justo con un descuento de lanzamiento del 10 al 15 %**, por dos actos y más
  de 15 horas aun para el robot de mando (12 h del primer acto y 16 h del segundo). A precio completo y sin descuento,
  el arte lo deja en el límite: a US$12,99 nadie se quejaría. US$19,99 no lo vale.

## 2. Las notas

| Pregunta | Nota (1 a 5) | Por qué |
|---|---|---|
| **¿Qué tan listo está para la tienda?** | **4** | Para "Próximamente" ya está listo. Todas las imágenes tienen el tamaño exacto que pide Steam. Hay 10 capturas por idioma con la interfaz en su idioma y GIF por idioma. La página está en BBCode, es honesta y no deja notas internas a la vista. El precio, las etiquetas y la clasificación están decididos. No llega a 5 por los descuidos que se ven: la toma en inglés con la pizarra en español; el letrero "PESCADERÍA" roto en la captura 05 en español; la guía, que da un orden de capturas que ya no es; los requisitos y la Steam Deck sin medir; el kit de prensa con "[Developer name]" y "[email]"; y la tarjeta final del tráiler, que dice "Coming soon" en un juego que sale como 1.0. Todo se arregla en uno o dos días, sin tocar el juego. |
| **¿El arte se ve profesional?** | **3** | Es coherente y limpio, con colores propios, una interfaz bien hecha (el HUD, el modo construir y las tarjetas) y un logo de verdad. Noruega por fuera ya está a la altura de Colombia. Pero los personajes son muñecos sin animación de cara, el interior de las naves es plano (paredes rojas lisas, techo negro, piso vacío) y las montañas son facetas grises. Las cápsulas siguen siendo una captura armada con el vendedor quieto. Se ve "indie de un solo desarrollador, bien cuidado", no "profesional". |

## 3. Hallazgos, del más grave al menos grave

Alta = me haría votar en contra o pedir el reembolso. Media = lo diría en la reseña. Baja = detalle.
"En PROBLEMAS" dice si `docs/beta/PROBLEMAS.md` ya lo tiene, o si lo dejó en "Lo que queda" el informe
`material_tienda.md` (MT).

| # | Gravedad | Qué | Dónde | Por qué importa | Arreglo propuesto (pequeño) | ¿En PROBLEMAS? |
|---|---|---|---|---|---|---|
| 1 | Alta (riesgo) | **No se ha medido que un jugador lento termine el primer acto con la candidata.** Lo último completo de la novata (12 s por pescado) es de antes de los arreglos de la Fase 22: compra el local el día 56 y llega al día 120 sin abrir la pescadería, con 37 atascos. La Fase 23 solo midió la primera hora; los dos actos quedan para la Fase 24. | `docs/beta/perfiles/fase19/novata_acto1_d340.md`; `docs/fases/FASE_23.md` ("Los dos actos con un perfil"); `NOTAS_VERSION.md` ("se juegan de principio a fin") | Es la reseña negativa típica: "15 horas y no pude abrir la tienda". El precio y las notas se apoyan en esa promesa. | No fijar la fecha ni publicar las notas hasta tener la corrida de la novata de la Fase 24. Si se traba, que la misión le diga cuánto le falta y cómo conseguirlo. | Sí, en parte (P-02 "queda: la novata… 9 h sin nada nuevo"; P-14) |
| 2 | Media | **En el tráiler en inglés, la toma que vende el segundo acto ("Then cross the ocean", 0:27–0:30) es la más pobre del juego.** Muestra el puerto de Noruega del primer acto con las montañas de pirámide lisas de antes, un barco que es una caja blanca, y una pizarra **en español** ("PRECIOS POR KILO · Salmón $14,00/kg · Bacalao · Caballa", con coma decimal). | `trailer/trailer_en.mp4`, 0:27–0:30 (también en `trailer_es.mp4`, ahí sin problema de idioma) | Es justo el momento en que el comprador decide si el segundo acto vale la pena. La pizarra en español delata que la toma está mal armada. | Volver a grabar esa toma con el juego en inglés (la pizarra usa `PRICES_BOARD_TITLE`, así que es la herramienta y no el juego). Mejor aún, cambiarla por una toma del fiordo con la planta, la que ya se usa para la aurora. | No (es nuevo; MT revisó el HUD de esa toma, no la pizarra) |
| 3 | Media | **El letrero del puesto está roto en la captura 05 en español.** "PESCADERÍA" queda cortado por la viga del toldo y partido en dos ("PESCADERÍ" arriba y "A" abajo), con "Mojarra roja · en filete / Regateador" encima y la pizarra de precios montada sobre "Pedido: …". En inglés ("FISH STALL") cabe bien. | `capturas/es/05_plaza.png` (zona derecha, 1000–1700 × 380–800) | Es la quinta captura, la que ve el público de casa. Un letrero partido parece un error del juego. | Volver a sacarla con el letrero del puesto en una sola línea (que la letra se achique si no cabe) o con la cámara un poco más baja, y sin el letrero del cliente encima. | Sí, en parte (MT, "Lo que queda": el letrero del cliente tapa "PESCADERÍA"; P-41) |
| 4 | Media | **La captura 04 (la planta por dentro) se ve de prototipo y está en el grupo de las cuatro primeras.** Tiene paredes rojas lisas, techo negro y medio piso gris vacío a la derecha. Los letreros son diminutos y se montan ("Packing and loading" debajo de "Can't keep up"), y el punto de mira cae sobre la máquina. | `capturas/{en,es}/04_planta_noruega.png` | Las cuatro primeras se ven al pasar el ratón sobre la cápsula. Esta le quita fuerza a la 03, que es la mejor imagen del paquete. | Encuadrar más cerrado sobre la línea con operarios (que el piso vacío no entre), sin los letreros pequeños y sin el punto de mira. O cambiarla de lugar con la 09 (las ocho líneas desde arriba). | No (MT quitó solo el letrero cercano) |
| 5 | Media | **Las notas de la versión prometen la Steam Deck y hablan distinto de la página.** Dicen "en la Steam Deck / on Steam Deck" sin ninguna medición (la página lo evita a propósito), "Cómprese una **finca**" (la página dice "planta"), "market **square**" (el glosario y la página dicen "market hall") y "su pescadería queda con un encargado" (no lo muestra ninguna imagen). | `docs/NOTAS_VERSION.md`, líneas 23, 30, 46 y 57 | Son el anuncio del lanzamiento, lo primero que leen los que pusieron el juego en su lista de deseos. Si la Deck falla, citan esa línea en la reseña. | Quitar "en la Steam Deck" hasta que el dueño corra la Prueba de rendimiento en una. Poner "planta" y "market hall", como en la página. | Sí, la Deck (P-31); lo demás no |
| 6 | Media | **El antes y el después del local no venden la reforma en inglés.** En la 07 en inglés no hay clientes, y el cuarto tiene una vitrina, una mesa y un escritorio. En la 06 y la 07, un mostrador café grande tapa la cuarta parte de abajo a la derecha. La 07 en español sí funciona, con el ayudante fileteando y clientes. | `capturas/en/06_local_antes.png`, `capturas/en/07_local_despues.png` | "Arregle y construya" es el segundo gancho de la página. El GIF lo vende bien, pero las capturas, en inglés, no. | Repetir la 07 en inglés hasta que salgan clientes, como en la española, o usar el encuadre del GIF. Mover la cámara para que el mostrador no entre en ninguna de las dos. | Sí, en parte (MT, "El azar": la 07 en inglés quedó sin clientes) |
| 7 | Media | **Las cápsulas siguen sin acción.** El vendedor está parado a un metro de la carretilla, con los brazos caídos y mirando a nadie. En la vertical y en la de la biblioteca, la franja de Noruega queda cortada por debajo de la aurora y se vuelve una mancha oscura con barcos. Detrás del logo asoma un letrero cortado ("ERÍA", "FE…"). | `imagenes/principal_1232x706.png`, `cabecera_920x430.png`, `vertical_748x896.png`, `biblioteca_600x900.png` | Es lo primero que se ve en la búsqueda y en las listas. Un vendedor quieto dice "simulador de tienda genérico". | Volver a sacarla con el vendedor en la tabla, el raspador en alto y las escamas en el aire, y la clienta con la plata en la mano. En la vertical y la de la biblioteca, subir la diagonal para que entre la aurora. | Sí (MT, "Lo que queda"; P-18 lo dio por arreglado) |
| 8 | Media | **Tres de las diez capturas son el mismo minuto en la misma carretilla.** Son la 01 (08:24), la 02 (08:15) y la 10 (08:20), las tres del día 12, viernes, con la misma fila. En la 01, la 02 y la 10 además se repite el aviso amarillo "Mantenga clic sobre la tabla…", y en la 02 sale aunque ya se está fileteando. | `capturas/{en,es}/01`, `02` y `10` | En la galería se ven tres veces la sombrilla naranja y el mismo señor de verde; parece que el juego tiene poco que mostrar. | Cambiar la 10 por el regateo en el puesto de la plaza, o por la Feria (que ya está en el tráiler y es muy bonita). Sacar las capturas sin el aviso de ayuda. | No (el reseñador de la Fase 20 lo pidió en M2) |
| 9 | Baja | **La guía da un orden de capturas que ya no es el de los archivos.** Dice que "las cuatro primeras son la venta, la tabla, la planta de Noruega y el modo construir", pero la 03 es la aurora y el modo construir es la 08. El kit de prensa usa otro orden (01, 02, 04, 08, 10, 06…). La fila del mando sigue diciendo "(Xbox, PlayStation y Steam Deck)". | `marketing/paquete_steam/GUIA_PASO_A_PASO.md`, líneas 58 y 95–97; `kit_prensa/index.html`, líneas 171–180 | El dueño sube las capturas siguiendo la guía; con dos órdenes distintos puede equivocarse, y "Steam Deck" insinúa una verificación que no existe. | Poner en la guía "la venta, la tabla, la aurora con la flota y la planta". Ordenar el kit 01 a 10. Quitar "y Steam Deck". | No |
| 10 | Baja | **El tráiler termina en "Coming soon to Steam / Wishlist it now".** Las notas anuncian "¡Ya salió!". | `trailer/*.mp4`, últimos 5 s; `docs/TRAILER.md` | Si el mismo video sigue el día de la salida, dice lo contrario que el anuncio. | Una segunda tarjeta final, "Available now / Ya disponible", para el día del lanzamiento (solo cambia el texto de la última toma). | No |
| 11 | Baja | **La planta "trabajada a mano" sale sin producir nada.** En la toma "Work the line by hand" y en el GIF de la planta se lee "Day 12 · Friday", "$1,850" y "Boxes today: 0 · $0.00". Es la misma fecha que Colombia. | `gifs/{es,en}/planta_*.gif`, tráiler 0:31–0:34 | "Cajas hoy: 0" se lee como "aquí no pasa nada", y la fecha repetida delata la partida de prueba. | Grabarla unos minutos después de empezar el día (con 3 o 4 cajas hechas) y en otro día. | Sí, en parte (Fase 20, M4) |
| 12 | Baja | **Quedan restos de la captura.** El punto de mira blanco sale en todas: en la 03 en el cielo y en la 09 en el centro exacto. El dinero baja de $302,636 (día 46) a $283,799 (día 89). La ñapa no se ve como opción en ninguna captura. En la 01 en español, el letrero "Vecina habitual" está sobre un personaje que parece un señor. | `capturas/*/03`, `09`, `01`, `10` | Son detalles, pero un reseñador que amplía la imagen los encuentra, y en la galería grande se notan. | Ocultar la mira al capturar. Usar el día 89 con más plata. En una de las capturas de la calle, que el aviso del regateo muestre la tecla de la ñapa. | Sí, la mira de la 09 (MT); lo demás no |
| 13 | Baja | **En el GIF del antes y el después, la gente sigue apareciendo como fantasmas.** El fundido cruzado deja personas transparentes encima de la basura. | `gifs/{es,en}/antes_despues_*.gif`, cuadros 19 a 23 | Hace que se vea hecho de prisa. | Corte seco o cortina en vez de fundido. | No (Fase 20, L3) |
| 14 | Baja | **Requisitos y tráiler sin cambios desde la Fase 20.** La línea "con gráficos integrados, calidad Baja a 720p" no se midió. El i5-3550 (2012) va emparejado con un Ryzen 5 2500X (2018). El campo de DirectX lleva tres API. El tráiler pesa 3,9 Mbit/s a 30 cuadros por segundo. | `docs/TIENDA_STEAM.md`, "Requisitos"; `trailer/*.mp4` | Steam vuelve a comprimir el video, y uno de 3,9 Mbit/s queda borroso en pantalla completa. Los requisitos inventados terminan en el foro como "dicen 720p y no corre". | Quitar la frase de los gráficos integrados hasta medirla. Emparejar con un Ryzen 3 1200. Subir un original a 15–20 Mbit/s cuando se grabe en el PC con tarjeta de video. | Sí (P-31; MT, "grabar en un PC con tarjeta de video") |
| 15 | Baja | **El kit de prensa todavía tiene marcadores y restos.** Quedan "[Developer name]", "[email]" y "[Steam link]". No hay un .zip ni una biografía de dos renglones. Sigue la frase "including in Colombia / también en Colombia". El texto alternativo de la 02 dice "scaling, scales flying" y la imagen muestra el fileteado. | `kit_prensa/index.html` | Un periodista con prisa se va si no puede bajar todo de una vez. | Llenar los datos el día que existan, armar `press_kit.zip` y corregir el texto alternativo de la 02. | Sí, los datos (tarea del dueño); lo demás no |
| 16 | Baja | **El ícono de la comunidad no es el pez del logo.** Es un pez naranja plano con una moneda, y el logo tiene el pez amarillo con borde. | `imagenes/icono_comunidad_184x184.jpg` | En los grupos y en las notificaciones parece otra marca. | El pez del logo sobre el fondo azul. | No (Fase 20, L7) |
| 17 | Baja | **Las etiquetas "Cozy" y "Relaxing"** chocan con ladrones, inspecciones y la reputación que baja. "Finca" en el HUD en español contradice "planta" en la página en español. | `docs/TIENDA_STEAM.md`, "Etiquetas"; capturas en español 03, 04 y 09 ("La finca") | Quien llega por "Cozy" espera cero estrés. Quien lee "planta" y ve "La finca" sobre una fábrica se confunde. | Cambiar "Cozy" por "Time Management". En la página en español, decir una vez "la finca (su planta en Noruega)". | "Finca", sí (P-80, se dejó a propósito, D-265); las etiquetas, no |

## 4. Qué mejoró frente a las reseñas anteriores

**Frente a la Fase 17 (mi voto entonces fue "No recomendado"):**
- **Los bloqueos de la partida.** Según PROBLEMAS, la plata en negativo sin salida (P-07) y el pozo de la reputación
  (P-01) están arreglados. Los robots lo confirman. El de mando, que antes pasaba 15 horas sin poder abrir la
  pescadería, ahora la abre el día 22–24, juega 12 horas el primer acto y 16 el segundo. En la primera hora de la
  candidata, los seis perfiles venden antes del primer minuto y tienen 0 o 1 atasco que sea del juego.
- **Noruega ya no parece un prototipo por fuera.** La aurora tiene cortinas, los barcos tienen casco y hay grúa,
  contenedores, la exportadora llena con montacargas y las líneas con color y número. La captura 03 es la mejor del
  paquete.
- **El tráiler** empieza jugando, con las manos en la tabla, el regateo y la plata en el HUD, y tiene cinco tomas del
  segundo acto. Ya no es un paseo de cámara.
- **La página**: ya no promete "siempre hay una meta cerca", "clientes con personalidad", "modo foto" ni los FPS.
  Salieron Cooking, Sandbox y Life Sim. Está en BBCode y sin notas internas. Es una 1.0 y lo dice igual en todas partes.
  La plata lleva separador de miles. La demo dice 26 logros. El menú ya no muestra "beta" ni "Modo moderador".

**Frente a la Fase 20 (4 de 5 en la tienda):**
- **M1 arreglado.** Las características ahora son solo lo que se ve, y lo demás va junto en "Y más por descubrir". Es
  la mejor decisión de esta fase.
- **M4 arreglado.** Hay GIF por idioma, con el nombre del idioma para que Steam no los pise. La toma del muelle ya no
  muestra el letrero en español en el tráiler en inglés.
- **M2, en parte.** La mejor imagen, la aurora con la flota, subió al puesto 3, y el modo construir pesado salió de las
  cuatro primeras. Pero la planta (04) quedó en ese grupo y la carretilla se sigue repitiendo tres veces.
- **Las capturas están más limpias.** Ya no sale "F1: ver los controles", el letrero de la lista de tareas no se corta,
  el ánimo no queda en 40 %, el pedido de matrimonio no está encima de la venta y dice "The plant" en vez de "The
  farm".
- **La toma de la venta del tráiler** ya no tiene el aviso de misión encima del texto.
- **Sin cambios:** las cápsulas (M3), el fundido de fantasmas del GIF (L3), el peso del tráiler (L4), los requisitos
  (L5), el kit sin .zip (L6), el ícono de la comunidad (L7) y la guía con "Steam Deck" (L8).
- **Lo nuevo que encontré:** la pizarra en español del tráiler en inglés (fila 2), el letrero roto de la 05 en español
  (fila 3) y las notas de la versión que no dicen lo mismo que la página (fila 5).
