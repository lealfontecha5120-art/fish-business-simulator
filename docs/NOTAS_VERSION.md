# Notas de la versión / Release notes

Para el anuncio de lanzamiento en Steam y el archivo del juego. El español habla de **usted**, como el juego. El texto
entre `>` se copia tal cual; lo de "Para el equipo" no se publica. (Si activa Steam Cloud en el Paso 7 de la guía,
puede agregar "y guardado en la nube de Steam" / "and Steam Cloud saves" después de los logros.)

## Versión 1.0.0 (lanzamiento)

**Español**

> **¡Ya salió Fish Business Simulator!** De una carretilla de pescado en Bucaramanga a la mayor empresa de pescado de
> Noruega, en dos actos que se juegan de principio a fin.
>
> **Primer acto: Bucaramanga.**
> - Escame, corte y empaque cada pescado con sus manos, póngale precio en la pizarra y atienda la fila: hay quien
>   regatea, quien pide la ñapa y quien se va si espera mucho (se les nota en la cara).
> - Compre en el mayorista cada mañana, aprenda qué se vende en cada barrio (del barrio La Esperanza al centro histórico
>   de Girón) y en cada temporada (Semana Santa, la Feria de Bucaramanga) y mejore sus herramientas.
> - Pase de la carretilla a la plaza de mercado y a su propio local: arréglelo, amóblelo en el modo construir, abra la
>   pescadería con empleados, domicilios, pedidos de restaurantes y la visita del inspector.
>
> **Segundo acto: Noruega.**
> - Cómprese una finca a orillas de un fiordo; la pescadería queda con un encargado que le manda una remesa cada noche.
> - Ocho líneas de procesamiento con su banda, sus estaciones y su máquina: caballa en lata, arenque en frascos,
>   bacalao seco y salado, trucha ahumada, filete de salmón, rodajas de fletán, gamba cocida y patas de cangrejo real.
> - La empresa crece por etapas hasta la flota, las jaulas de salmón y la exportadora a Japón, España y Estados Unidos.
>   Un final para quien llegue a la cima, y después se sigue jugando; o venda la empresa a sus socios y vuelva a
>   empezar, más rápido.
>
> **Para jugar como usted quiera**: en español o en inglés; con teclado y ratón o solo con el mando; en la Steam Deck;
> subtítulos para lo que solo se oye, modo para daltonismo, tamaño del texto, una tarjeta con lo que pide la fila,
> menos movimiento, brillo, ayuda en las reparaciones y teclas que se cambian; y cierre el día a mitad cuando tenga que
> irse. 26 logros.
>
> Pago único: sin microtransacciones. Las partidas de la demo siguen en el juego completo.

**English**

> **Fish Business Simulator is out now!** From a fish cart in Bucaramanga to the biggest seafood company in Norway,
> across two acts you can play from start to finish.
>
> **Act one: Bucaramanga.**
> - Scale, cut and pack every fish by hand, set your prices on the board and serve the line: some customers haggle,
>   some ask for a ñapa (a little something extra) and some leave if they wait too long (you can see it on their
>   faces).
> - Buy from the wholesaler every morning, learn what sells in each neighborhood (from La Esperanza to the old town of
>   Girón) and each season (Holy Week, the Bucaramanga Fair) and upgrade your tools.
> - Move from the cart to the market hall and your own shop: fix it up, furnish it in build mode and open your fish
>   shop with staff, deliveries, restaurant orders and a visit from the health inspector.
>
> **Act two: Norway.**
> - Buy an old fish plant on a fjord; your shop stays with a manager who sends you money every night.
> - Eight processing lines, each with its own conveyor belt, stations and machine: canned mackerel, pickled herring,
>   dried salted cod, smoked trout, salmon fillets, halibut steaks, cooked shrimp and king crab legs.
> - Grow the company in stages up to a fishing fleet, salmon pens and an export company shipping to Japan, Spain and
>   the United States. There's an ending for those who reach the top, and you can keep playing afterwards; or sell the
>   company to your partners and start over, faster.
>
> **Play your way**: in English or Spanish; with keyboard and mouse or a controller only; on Steam Deck; captions for
> sounds, a colorblind mode, text size, a card showing what the line wants, reduced motion, brightness, repair assist
> and rebindable keys; and end the day early when you need to go. 26 achievements.
>
> One-time purchase: no microtransactions. Your demo saves carry over to the full game.

### Para el equipo: qué cambió desde la primera candidata (Fases 24 a 29)

No se publica tal cual. La versión sigue siendo 1.0.0 (el número de archivo de Windows pasa a 1.0.0.3). Todo lo medido
es simulado; los detalles están en `docs/fases/FASE_24.md` a `FASE_29.md`.

- **Ritmo** (Fase 24): la lista para abrir la pescadería dice desde cuánto se consigue cada cosa; 20 metas chicas más en
  el primer acto (de 200 kilos a 2.800 pescados) y 17 de cajas en el segundo; el final del segundo acto más cerca (la
  flota $2,5 M, la exportadora $5 M, las rutas desde $1,5 M, el día final de $4 M). El jugador de simuladores termina
  los dos actos en 18 horas sin ningún tramo de más de 30 minutos sin algo nuevo; a la novata le quedan cuatro en el
  primer acto, mientras ahorra (P-89).
- **Vender un local pide una segunda pulsada** y la zona de Noruega ya no dice "Fin del juego" (Fase 24).
- **El texto en la Steam Deck** (Fase 25): la tarjeta "Fila de clientes", el aviso de la estación de la finca que no da
  abasto, "Cerrar el día ahora" en la pausa y la flecha hasta la primera caja.
- **Personas y hardware** (Fase 26): el paquete de la prueba con personas y la prueba de humo con la configuración de
  la Deck.
- **Caras y Girón** (Fase 27): siete gestos con ojos y párpados; Girón con fondo de pueblo colonial.
- **Lo que quedó abierto** (Fase 29): las caras se leen de lejos (cejas y boca más gruesas a 2–5 m), regatear tiene
  su cara ("¿cuánto?"), el fondo de Girón con ventanas y balcones que se ven, seis metas chicas más en el primer acto
  (26 en total desde la Fase 24, y 17 de cajas), la pausa más oscura y el pedido de la tarjeta de la fila en un renglón.
- **Formato de las partidas**: no cambió; las partidas de las Fases 10 a 27 cargan (prueba en `tests/fase28_tests.gd`).

### Para el equipo: qué cambió desde la beta (1.0.0-beta.1, Fase 17)

No se publica tal cual; sirve para escribir anuncios de parches y para saber qué probar. Todo lo medido es simulado
(robots y agentes, Fases 17 a 23); los detalles están en `docs/fases/FASE_18.md` a `FASE_23.md`.

- **Primera hora** (Fase 18): los seis perfiles simulados venden su primer pescado antes de 5 minutos; la primera
  venta guiada paso a paso, explicaciones el día 2, préstamo del vecino si se queda sin plata.
- **Estabilidad** (Fase 18): 60 días de prueba de estrés guardando y cargando cada noche, sin errores ni partidas
  dañadas; todas las vistas bajo 450 llamadas de dibujo.
- **Sensación al trabajar y ritmo** (Fase 19): cada acción responde en el mismo cuadro con sonido, partícula y
  animación; metas chicas a lo largo de los dos actos; la economía de la novata ya no se hunde.
- **Tienda y demo** (Fase 20): tráiler de 50 s, cápsulas, capturas y GIF; la demo de 7 días del primer acto.
- **Sonido, interfaz y mando** (Fase 21): música pareja (0,1 LU), ningún efecto idéntico más de 6 veces por minuto,
  la plata con separador de miles, símbolos que se ven en cualquier computadora, texto del mundo más grande, los
  avisos se releen; el perfil Solo mando termina los dos actos.
- **Segundo acto, variedad, inglés y accesibilidad** (Fase 22): la oferta de la finca con su tarjeta, el cliente del
  día, unos 160 textos en inglés corregidos con un glosario, subtítulos, pizarra de precios con palabras, mirar con
  el teclado, correr con un toque, tamaño de la mira, menos movimiento, brillo, ayuda en las reparaciones, la marca
  dorada, las causas de la reputación y la espiral de la poca plata.
- **Candidata** (Fase 23): créditos con la licencia de las fuentes recogida, la versión 1.0.0 y los documentos al día.
- **Formato de las partidas**: no cambió desde la beta; las partidas de las Fases 10 a 16 cargan (prueba en
  `tests/fase17_tests.gd`).
