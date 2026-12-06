# El material de la tienda con el código final (Fase 28, P-83)

El material de la tienda (capturas, tráiler, GIF y clips) se volvió a sacar **una sola vez**, con el código de la Fase
28: las caras con gesto de la Fase 27 (`npc/npc_visuals.gd`), el fondo de pueblo colonial de Girón
(`world/art/backdrop_kit.gd`) y la tarjeta "Fila de clientes" de la Fase 25. Los reparos son los del reseñador de la
Fase 23 (`docs/beta/jurado/fase23/resenador_steam.md`, P-83 en `docs/beta/PROBLEMAS.md`). Los arreglos van en las
herramientas de `tools/marketing/`; en el juego solo cambió el ancho de un letrero (ver el punto 2).

Hojas de contacto (las 10 capturas chicas, por idioma): `hoja_capturas_es.jpg` y `hoja_capturas_en.jpg`, en esta
carpeta.

## Qué se rehizo y con qué comando

| Qué | Comando | Queda en |
|---|---|---|
| Las 10 capturas en español y en inglés (1920×1080, Ultra, PNG de menos de 1,1 MB) | `tools/marketing/capturas_tienda.sh` (para repetir algunas: `tools/marketing/capturas_tienda.sh es -- 04_planta_noruega 05_plaza`) | `marketing/paquete_steam/capturas/{es,en}/` |
| El tráiler en los dos idiomas (unos 49 s, H.264 1920×1080, unos 24 MB cada uno) | `tools/marketing/grabar_trailer.sh` con todas las tomas menos tres (ver abajo); para repetir una toma en un solo idioma: `TOMAS_IDIOMAS=en tools/marketing/grabar_trailer.sh venta` | `marketing/paquete_steam/trailer/` |
| Los 10 clips para redes con su versión vertical | `tools/marketing/clips_redes.sh` | `marketing/paquete_steam/borradores/clips/` |
| Los 5 GIF de "Acerca de este juego", por idioma | `tools/marketing/gifs_tienda.sh` | `marketing/paquete_steam/gifs/{es,en}/` |
| Las hojas de contacto | un script de Python de una vez (Pillow: las 10 PNG de cada carpeta a 384×216, 5 por fila, con el nombre debajo) | `docs/beta/medidas/fase28/hoja_capturas_{es,en}.jpg` |

Las tomas del tráiler se grabaron con el Movie Maker a 30 cuadros por segundo, en el servidor con otras pruebas
corriendo (de 12 a 45 minutos por toma). **Se volvieron a grabar** todas las que tienen gente o interfaz: la tabla,
la venta, el barrio, la plaza, el local arreglado, el modo construir, la pescadería, la Feria, la llegada a Noruega
(nueva), la banda, las ocho líneas y la exportadora (las de interfaz y la de Noruega, en los dos idiomas). **Quedaron
las de la Fase 23** el local abandonado, el muelle y la aurora: son de cine (sin interfaz), sin gente cerca, y nada de
lo que cambió desde entonces se ve en ellas (las caras, la fila, los avisos de las estaciones y la flecha de la banda
no salen ahí).

## P-83, punto por punto

1. **"Then cross the ocean" con la pizarra en español.** La toma `noruega` ya no es el puerto del primer acto: es la
   llegada a la finca desde el aire, bajando hacia la planta, con la exportadora, el fiordo, el carguero y las
   montañas detrás. Como los letreros de las naves van en el idioma del juego ("La finca", "La exportadora" / "The
   plant", "The export company"), esa toma de cine se graba en los dos idiomas (`CINE_IDIOMAS` en
   `grabar_trailer.sh`). Visto: el principio, la mitad y el final en español y en inglés, y la tira del tráiler en
   inglés: en inglés no queda texto en español en esa toma.
2. **Captura 05: "PESCADERÍA" partido.** Dos cosas. El letrero del puesto de la plaza tenía 2,8 m de ancho y la
   palabra ocupa 2,82 m (724 px de letra): se partía en "PESCADERÍ" y "A" con cualquier encuadre (también en la toma
   de la plaza del tráiler). En `world/fish_cart.tscn` el ancho del texto pasa a 3,0 m (el puesto y su tablero no
   cambian); `tests/fase20_tests.gd` mide el letrero en los dos idiomas. Y la 05 tiene otro encuadre: por el pasillo
   de la plaza, a lo largo de los puestos, con el vendedor en tercera persona, la fila a la izquierda y el puesto con
   "PESCADERÍA" (o "FISH STALL") entero al fondo.
3. **Captura 04 plana.** Otro encuadre: por el pasillo entre las dos líneas de una nave, mirando a lo largo. Las
   bandas, las máquinas, las cajas y los operarios se alejan hacia el fondo, con la nieve y los pinos por el lado
   abierto, y la cámara un poco hacia abajo para que el techo negro ocupe menos. Sin los letreros vistos por detrás
   (se leían al revés, "seniqse ed X soyaR") ni el punto de mira.
4. **Captura 07 en inglés sin clientes.** La causa era la herramienta: las capturas corrían sin `--fixed-fps` y, con
   el servidor cargado, los 300 cuadros de arranque eran minutos de juego; los clientes ya se habían ido. Ahora
   `capturas_tienda.sh` usa `--fixed-fps 30`, como el tráiler (cada cuadro es 1/30 s de juego). La 07 en inglés tiene
   cuatro clientes en la fila, más el ayudante, el aseador y el domiciliario; la española, tres.
5. **Tres capturas de la carretilla.** Quedan dos (01, la fila y la venta; 02, la tabla). La 10 pasa a Girón
   (`foto_giron`). Los lugares de las diez: el barrio (01, 02), la planta (04, 09), la flota y la aurora (03), la plaza
   (05), el local antes y después (06, 07), el modo construir (08) y Girón (10).
6. **Las caras y Girón.** La 10 es el regateo en Girón por los ojos del vendedor: el cliente que regatea de cerca,
   con bigote, la sonrisa de regatear, la mano extendida y el globo "¿Me lo deja en $1,70?"; detrás, dos
   clientes con la cara a la vista, la calle colonial con balcones de madera y, al fondo, el pueblo con techos de
   teja, palmas y la loma. También se ven caras en la 01 (la fila), la 02 (el regateador encima de la tabla), la 05 y
   la 07.

## Otros arreglos en las herramientas

| Dónde | Qué se veía | Arreglo |
|---|---|---|
| Todas las capturas | El punto de mira (el reseñador lo vio en el cielo de la 03 y en el centro de la 09) | Oculto en las capturas (`foto`); en el tráiler se deja, es lo que ve el jugador |
| 10, el regateo | El avance de la tabla ("Pedido: … / Escamar 0 %") debajo de la tarjeta de la fila | Oculto en esa captura, como la pizarra y el letrero de la carretilla en la toma de la venta |
| Tráiler, la venta en inglés | Pasó el ladrón del día y su aviso "Someone suspicious is near the cart…" salió arriba a la izquierda, debajo del texto del montaje | Las tomas y capturas de la calle no disparan los eventos del día (inspector, ladrón, bus...); se repitió la venta en inglés |
| Tráiler, la pescadería | Los avisos "Inspección aprobada (100/100)" y "Logro desbloqueado: ¡Abierto!" arriba, donde va el texto | Sin avisos en esa toma (`sin_avisos`), como en las de la finca |
| `grabar_trailer.sh` | Para repetir una toma con interfaz había que grabarla en los dos idiomas | `TOMAS_IDIOMAS=es` o `en` graba solo ese idioma |

## Lo que se miró a ojo

- **Las 20 capturas**, una por una a tamaño completo, y las dos hojas de contacto.
- **Cada toma nueva del tráiler**: el principio, la mitad y el final (los cuadros que guarda la herramienta) y cuadros
  sacados con ffmpeg dentro del tramo que usa el montaje (la venta y la tabla en los dos idiomas, la pescadería, la
  banda, el modo construir, las ocho líneas y la llegada a Noruega en inglés).
- **Los dos tráileres**: la tira de cuadros (uno cada 2 s) y un cuadro por segundo del tráiler en inglés (ver abajo).
- **Los GIF y los clips**: ver abajo.

## Cómo quedó

| Qué | Resultado |
|---|---|
| Capturas | 20 PNG de 0,52 a 1,02 MB (ninguna pasó a JPG). El orden y los nombres son los de la Fase 23 |
| Tráiler | 49,1 s cada uno, H.264 1920×1080 a 30 cuadros por segundo, 3,9 Mbit/s: 24,1 MB (por debajo de los 30 MB que revisa la prueba) |
| Tráiler en inglés, cuadro a cuadro (uno por segundo) | Todos los textos de la interfaz en inglés; "Then cross the ocean" sobre la llegada a la finca con "The plant", "The processing hall" y "The export company"; ningún aviso encima del texto del montaje |
| Tráiler en español | La tira completa: "Después, cruce el océano" con "La finca" y "La exportadora"; lo demás como en inglés |
| Clips | 10 horizontales y 10 verticales, de 1,7 a 2,9 MB. Visto un cuadro de cada uno, la vertical de Noruega y la tarjeta final de la demo |
| GIF | 5 por idioma, de 2,2 a 2,9 MB, 616 px de ancho. Vistos el primer, el del medio y el último cuadro de los 10. El del regateo termina con el aviso "¡Misión cumplida…!" (sin texto del montaje encima, es la interfaz del juego) |
| Pruebas | `fase20_`: 1742 OK, 0 fallos; `fase23_`: 1752 OK, 0 fallos |

En la toma de la plaza del tráiler la cámara pasa de lado frente al puesto: "PESCADERÍA" ya está en una línea,
pero el final de la palabra queda detrás del toldo naranja del puesto mientras la cámara pasa (en la captura 05, que
lo mira de frente, se lee entera).

## Lo que quedó igual y por qué

- **Las cápsulas, el logo, los íconos de los logros y las capturas sin interfaz** (`marketing/paquete_steam/imagenes/`,
  `marketing/capturas/`): el pedido era dejarlos como están. Las cápsulas siguen con el vendedor quieto (reseñador,
  hallazgo 7) y las capturas sin interfaz son de antes de las caras.
- **Los textos de la tienda** (`docs/TIENDA_STEAM.md`): no hizo falta tocarlos; las características se siguen viendo
  en las capturas (la plaza en la 05, el regateo en la 10, "primera y tercera persona" en la 02 y la 05). En el kit de
  prensa cambiaron solo el texto alternativo y el pie de la 04, la 05 y la 10, y en la guía, la frase de las cuatro
  primeras capturas (ahora la venta, la tabla, la aurora con la flota y la planta; el reseñador, hallazgo 9).
- **El orden de las capturas y sus nombres**: igual que en la Fase 23 (`10_regateo.png` sigue llamándose así, ahora
  en Girón), para no cambiar la guía, el kit ni la prueba.
- **La 06 y la 07** van con la misma cámara de siempre, para comparar el antes y el después; el mostrador café de
  abajo a la derecha sigue (el reseñador, hallazgo 6).
- **La tarjeta final del tráiler** sigue diciendo "Próximamente en Steam / Coming soon to Steam" (la prueba de la Fase
  20 lo pide; el día del lanzamiento hará falta la otra, hallazgo 10).

## Lo que queda

- En la 05 en inglés el letrero "HARDWARE STORE" del puesto de la derecha queda cortado por el borde de arriba (en
  español "FERRETERÍA" cabe).
- La tarjeta de la misión de la 01 y la 02 sigue diciendo "Mantenga clic sobre la tabla…" (es lo que se ve hacer en
  la 02; en la 01 sobra), y el aviso del regateo no nombra la ñapa (es el texto del juego).
- En la 09 se lee pequeño el letrero del muelle, y en la banda del tráiler sigue "Cajas hoy: 0" (es el primer día a
  mano).
- **Grabar en un PC con tarjeta de video** a 60 cuadros por segundo para la versión final (`docs/TRAILER.md`): estas
  se grabaron a 30 en el servidor.
- P-83 se puede dar por arreglado en `docs/beta/PROBLEMAS.md` (no se tocó aquí, para no chocar con las otras tareas de
  la Fase 28).
