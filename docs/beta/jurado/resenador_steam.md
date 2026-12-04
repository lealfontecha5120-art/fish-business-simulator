# Jurado simulado: el reseñador exigente de Steam

> **Simulado.** Lo escribió Claude en el papel de un reseñador de Steam de los que escriben largo y votan "No
> recomendado" si algo se ve barato o no cumple lo que promete. Ninguna persona jugó para esta reseña. Me basé en:
> la página de la tienda (`jurado_wt/docs/TIENDA_STEAM.md`), las 13 capturas y las 7 cápsulas de `jurado_wt/marketing/`,
> el guion del tráiler (`jurado_wt/docs/TRAILER.md`), las notas de la versión, las capturas del juego con interfaz
> (`revision_visual/1280x800_*`: calle, pescadería, casa, finca, final, menús, demo y mando) y los registros de los
> seis robots (`perfiles_largo/*_acto1.md` y `jurado_wt/docs/beta/notas/`). Cuando la reseña dice "jugué", es lo que
> muestran esas capturas y esos robots. Todas las rutas son dentro de la carpeta `scratchpad/` de la sesión.

## 1. Mi voto y la reseña

**Voto: No recomendado** (por ahora; lo cambio si arreglan las filas 1 a 4 de la tabla).

> Quería que me gustara, y la primera hora casi lo logra: la carretilla con su sombrilla en el barrio La Esperanza,
> la pizarra de precios, la señora del sancocho, regatear y dar la ñapa. Se ve limpio y colorido, y la interfaz está
> bien hecha. Pero la página me promete que "siempre hay una meta cerca", y me pasé horas en la plaza con $2.800
> ahorrados sin poder comprar el local porque la reputación no subía, y nadie me dijo por qué. En otra partida gasté
> de más, amanecí en negativo y el juego me dejó morir: sin pescado, sin clientes y con los sueldos bajando, sin aviso
> ni salida. Lo que vi de la finca de Noruega, la mitad del juego y el titular de las notas, parece un prototipo:
> montañas de pirámide, una aurora que es una mancha verde, una exportadora vacía, y el final es un cuadro de texto.
> El tráiler ni la muestra. Y no sé si compro un acceso anticipado o una 1.0: la página dice las dos cosas. Colombia
> tiene alma; Noruega todavía no. Con los bloqueos arreglados y a US$9.99, cambio el voto.

**En corto**
- **¿Cumple lo que promete la página?** A medias. Cumple con la carretilla, el regateo, la ñapa, el hielo, la
  preparación, el arreglo del local y el modo construir (si uno llega). No cumple con "siempre hay una meta cerca",
  con "unas 10 horas del primer acto" (de seis robots que jugaron unas 20 horas cada uno, solo el más rápido abrió la
  pescadería y ninguno llegó a la finca) ni con un final a la altura de 23 horas de juego.
- **¿Se ve bien o barato?** Colombia se ve bien: estilizado, de colores, con detalles que se notan hechos con cariño
  (los balcones de Girón, los banderines de la Feria, la "Peluquería Yuli Estilos", el antes y después del local). La
  interfaz es limpia y se lee a 1280×800 con el texto al 120 %, y el menú de opciones es de juego grande (FSR 2, campo
  de visión, daltonismo, subtítulos, "basta un toque" para trabajar, cambiar teclas). Lo barato: los clientes son
  maniquíes parecidos, los pescados de cerca parecen juguetes, todo el segundo acto se ve de prototipo y las cápsulas
  (logo pegado sobre una captura) gritan "Simulator de bajo presupuesto" aunque el juego no lo es.
- **¿Qué me hace votar "No recomendado"?** Perder una partida de 8 horas por la plata sin salida; pasar 15 horas sin
  poder abrir la pescadería sin entender por qué; pagar por "la mayor empresa de pescado de Noruega" y encontrar un
  galpón vacío.
- **¿Qué precio me parece justo?** Hoy, **US$9.99 como mucho** (con el precio regional que sugiere Steam para
  Latinoamérica y un 10 % de descuento de lanzamiento). Con los bloqueos y el pozo de la reputación arreglados, la finca
  rehecha y el tráiler mostrándola, **US$14.99 es justo** por 20 horas o más de juego en dos actos. A US$19.99, no: a
  ese precio tendría que verse como los grandes del género. Que haya demo ayuda mucho: deja probar antes de comprar.

## 2. Problemas, del más grave al menos grave

Alta = me haría votar en contra o pedir reembolso. Media = lo diría en la reseña. Baja = detalle.

| # | Gravedad | Frecuencia | Problema | Dónde | Qué lo arreglaría |
|---|---|---|---|---|---|
| 1 | Alta | a veces | **La plata queda en negativo y la partida muere sin salida.** El robot que compra apenas puede gastó todo la noche del día 47, amaneció con −$17 y desde ahí no pudo comprar pescado: 0 clientes desde el día 49, los sueldos y los servicios siguieron bajando (−$2.459 el día 120) y la reputación cayó de 5 a 0. Ni un aviso, ni un fiado, ni un despido automático. Perder así una partida de 8 horas es reseña negativa segura (y ya pasó el plazo del reembolso, lo que enoja más). | Juego, primer acto con dos pescaderías (perfil "simuladores": `perfiles_largo/simuladores_acto1.md`; `jurado_wt/docs/beta/notas/perfiles.md`) | Avisar antes de gastar lo que hace falta para el día siguiente; fiado del mayorista o un préstamo chico; suspender los sueldos (con aviso) cuando no hay plata; un aviso en el resumen: "Se quedó sin plata: haga esto". Una prueba automática: ningún perfil pasa más de un día sin poder comprar pescado. |
| 2 | Alta | a veces (4 de 6 perfiles; los 2 de mando) | **La reputación se hunde y nadie explica por qué.** Con mando y en la Steam Deck (8 s por pescado, 5 % de errores) el robot se queda en la plaza con 1,5 a 2,1 de reputación, pierde de 3 a 6 clientes al día y no puede comprar el local (pide 3,0) desde el día 30–41 hasta el 120, con unos $2.800 ahorrados: 15 horas sin abrir la pescadería. La novata llega a 0, pasa más de 5 horas sin nada nuevo y compra su primera mejora el día 82; su primer día atiende 4 clientes y pierde 7. Las explicaciones de la primera vez duran 6 s para textos de hasta 146 letras. Y la página vende el juego "completo con mando". | Juego, primer acto (`perfiles_largo/mando_acto1_robot.md` y `deck_acto1_robot.md`, "esperando Compra del local (LOCAL_NEEDS_REPUTATION)"; `novata_acto1.md`; D-183/D-185 en `jurado_wt/docs/beta/notas/decisiones.md`) | En el resumen de la noche: "Su reputación bajó por: 5 clientes cansados de esperar, 3 'muy caro'", con el consejo concreto ("mañana trabaje en el barrio, es más tranquilo"). Cuando una compra espera reputación, decir cuánto falta y cómo subirla. Que perder clientes en la plaza baje menos la reputación, o un piso. Explicaciones que esperen al jugador y se puedan volver a leer. |
| 3 | Alta | siempre (segundo acto) | **La mitad del juego se ve de prototipo.** Nieve plana, montañas como pirámides lisas, naves con paredes lisas y techo negro, letreros de las estaciones que no se leen, ocho líneas iguales vistas desde arriba, un muelle de tablas lisas con barcos de cajas, la exportadora es un galpón vacío con un letrero chico en el medio y la aurora es una mancha verde borrosa. Al lado de las calles de Colombia, parece otro juego, y es lo que más venden las notas de la versión. | Juego, finca (`revision_visual/1280x800_en_120/capturar_empresa/01` a `08`; `capturar_final/01` a `05`, sobre todo `03_la_exportadora.png` y `05_noche_polar_aurora.png`) | Una pasada de arte antes de venderla: llenar la exportadora (cajas, contenedores, montacargas, gente); ventanas, luces, tuberías y carteles grandes en las naves; que cada línea se distinga (color, producto en la banda, cartel); montañas con forma y textura; aurora en cortinas que se mueven; muelle con grúas, redes, cajas y bitas. |
| 4 | Alta | siempre (al final de cada acto) | **La página promete un ritmo y una duración que no se ven.** "Siempre hay una meta cerca" y "unas 10 horas del primer acto", pero de seis robots que jugaron unas 20 horas cada uno, solo el más rápido abrió la pescadería y ninguno llegó a la finca. Hay tramos de 1,5 a 2,5 horas sin nada nuevo a mitad del acto (7:49–10:15 y 5:11–6:33) y de 10 a 14 horas después de la última meta (mando 6:33–19:41, Deck 6:44–20:45); en el segundo acto, unas 5 horas sin etapa nueva entre la línea 8 y la exportadora. Una parte es culpa del robot, pero la promesa está en negrita en la página. | Página ("Siempre hay una meta cerca"; "Acceso anticipado": 23 horas) y juego (`perfiles_largo/*_acto1.md`; tanda D-283 a D-310 en `jurado_wt/docs/beta/notas/decisiones.md`) | Metas intermedias en los tramos largos (pedidos especiales, misiones de contar con premio, eventos), la próxima compra siempre visible con "le faltan $X o N días", y medir la duración con perfiles normales, no solo con el robot perfecto. Mientras tanto, quitar el "siempre" y dar la duración como rango. |
| 5 | Media | siempre | **¿Acceso anticipado o versión 1.0?** La página dice "Acceso anticipado: sí", las notas dicen "¡está completo!" (1.0.0), el tráiler cierra con "Acceso anticipado en Steam", el menú muestra "v1.0.0-beta.1" y las respuestas de acceso anticipado dicen "Lo deciden ustedes". Si no lo saben ustedes, yo tampoco. | Página (`TIENDA_STEAM.md`: Datos básicos y Acceso anticipado), `NOTAS_VERSION.md`, `TRAILER.md` (tarjeta final), menú principal | Elegir una. Mi consejo: acceso anticipado, diciendo con honestidad qué falta (el arte de la finca y el ritmo), con plazo y precio escritos, y cambiar "¡está completo!" por "los dos actos ya se juegan de principio a fin". Publicar sin "beta" en el número de versión. |
| 6 | Media | siempre | **El tráiler esconde la mitad del juego.** En 50 segundos no hay ni una toma de la finca, la banda, la flota o la exportadora; "…hasta Noruega" es la calle del primer acto (3 s). Si las notas venden el segundo acto y el tráiler no lo muestra, sospecho que es porque se ve peor. | `TRAILER.md`; `jurado_wt/tools/marketing/trailer_tomas.gd` (no tiene tomas de la finca) | Dos o tres tomas de la finca (la banda con operarios y el jugador trabajando, la vista desde arriba con las líneas llenas, la aurora ya rehecha) entre 0:34 y 0:45, con el texto "…hasta la mayor empresa de Noruega"; juntar Girón y Floridablanca en una sola toma para hacer espacio. |
| 7 | Media | siempre | **El tráiler es un paseo de cámara por escenas armadas.** No hay manos, cuchillo, interfaz ni una sola decisión del jugador, y solo suena la música: ni el cuchillo, ni la caja, ni el regateo. En un simulador, el comprador quiere ver qué va a hacer. | `TRAILER.md` (todas las tomas salen de `trailer_tomas.tscn`, sin interfaz) | Grabar jugando de verdad la mitad de las tomas: escamar con las escamas en el aire, el regateo con la ñapa, la plata que sube en el HUD, colocar una vitrina en el modo construir. Que el primer segundo sea acción y no paisaje, con los sonidos del juego encima de la música. Regrabar a 60 cuadros en un PC con tarjeta de video. |
| 8 | Media | siempre | **Las capturas de la finca muestran lo peor del juego.** `steam_finca_muelle` es casi toda blanca y vacía; `steam_finca_aurora` es una mancha verde sobre pirámides grises; y la página sugiere poner una de ellas entre las cinco primeras. | `jurado_wt/marketing/capturas/steam_finca_muelle.png` y `steam_finca_aurora.png`; `TIENDA_STEAM.md`, Capturas, punto 11 | No subirlas hasta rehacer el arte (fila 3). Por ahora, de la finca solo `steam_finca_planta`, y del sexto lugar en adelante. Cuando la finca se vea bien, sí: una entre las cinco primeras, porque muestra que el juego crece. |
| 9 | Media | siempre | **Las cápsulas son el logo pegado sobre una captura.** En la de encabezado, la pizarra de precios, el chef y la carretilla pelean con el logo; la de la biblioteca corta la pizarra ("R KILO", "5.00/kg"); la vertical es media imagen de piso vacío; el fondo de la biblioteca está agrandado desde 1920×1080. Así se ven los "Simulator" de bajo presupuesto, y es lo primero que ve la gente en la búsqueda y en las listas. | `jurado_wt/marketing/steam/*.png` (su propio README dice que son borradores) | Una ilustración hecha para la cápsula (ver la sección 3). Sin presupuesto: una escena armada a propósito con cámara baja, el vendedor y la carretilla de protagonistas, el fondo desenfocado y espacio limpio para el logo; nunca una captura recortada. |
| 10 | Media | siempre | **La captura del corazón del juego no muestra nada.** `steam_tabla` es un pescado rojo quieto sobre una tabla vacía: no hay cuchillo, manos, escamas ni pedido. La página promete "preparación del pescado paso a paso". | `jurado_wt/marketing/capturas/steam_tabla.png` | Tomarla en el PC a mitad del trabajo: escamas en el aire, el cuchillo, el pescado medio cortado y el pedido del cliente a la vista. |
| 11 | Media | siempre | **Ninguna captura tiene interfaz, y faltan el modo construir y la casa.** La lista de la página pide "el modo construir desde arriba" y "la casa amoblada", pero no hay archivo de ninguna de las dos. Sin HUD, el juego parece un paseo y no un simulador de negocio. | `TIENDA_STEAM.md`, Capturas (puntos 6 y 9); `jurado_wt/marketing/capturas/` | Dos o tres capturas con interfaz por idioma (Steam deja subir capturas distintas por idioma): el modo construir desde arriba (como `revision_visual/1280x800_es_120/capture_shop/casa_construir.png`), la pescadería con el pedido y la plata, y la oficina o el libro de cuentas. |
| 12 | Media | siempre (para quien llega) | **El final, después de unas 23 horas, es un cuadro de texto** encima del resumen de la noche, con "1 days of work" en inglés y "$90000000.00". El documento de diseño hablaba de una escena de cierre. | Juego (`revision_visual/1280x800_en_120/capturar_final/08_el_final.png`; `jurado_wt/ui/ending_menu.gd`) | Una escena corta: la cámara sale de la planta, pasa por el muelle y la flota, y termina en la carretilla de Bucaramanga; los números de toda la partida (días, kilos, la primera venta); el plural bien armado. |
| 13 | Media | siempre (segundo acto) | **Los millones salen sin separador de miles**: "$243180.00", "$29993180.00", "Buy · $2000000.00 · $1756820.00 short". En un tycoon, leer la plata de un vistazo es lo principal. | Juego, HUD y oficina de la finca (`capturar_empresa`, `capturar_final`) | Separador según el idioma ($29,993,180 en inglés, $29.993.180 en español) y abreviar en el HUD ($29,9 M). |
| 14 | Media | siempre (segundo acto) | **La oficina y el resumen de la noche son paredes de texto**: ocho renglones iguales ("Line 1: … boxes made: 1, sold: 1 · $13.07 · slowed by…") y listas largas de compras; cuesta ver qué conviene hacer. | Juego (`capturar_empresa/09_oficina_empresa.png`, `10_oficina_abajo.png`, `12_resumen_empresa.png`) | Una tarjeta por línea con el ícono del producto, las cajas del día en una barra y el cuello de botella en rojo; arriba, "lo que más le conviene comprar ahora"; una gráfica de ganancia como la del libro de cuentas. |
| 15 | Media | siempre (demo) | **El final de la demo vende un juego más chico**: dice "16 logros" (son 26) y no nombra la finca ni la empresa. Es lo último que ve quien prueba la demo en un Next Fest. | Demo (`revision_visual/1280x800_en_120/capture_demo/4_fin_de_la_demo.png`; `DEMO_END_FULL` en `jurado_wt/translations/textos.csv`) | Actualizar: 26 logros y "el segundo acto: su propia empresa en un fiordo de Noruega, con ocho líneas, flota y exportación". |
| 16 | Media | a veces | **La demo promete la plaza de mercado, pero casi nadie llega en 7 días.** La plaza pide 3,5 de reputación y $80: los robots de mando y Deck llegaron el día 12 y el 10, la novata y el impaciente nunca, y solo los dos más rápidos el día 4. | Página ("Texto de la demo") y demo (`perfiles_largo/*_acto1.md`, "Zona: Plaza de mercado") | En la demo, una misión guiada que abra la plaza hacia el día 4, o cambiar el texto a "venda en el barrio y gane fama para llegar a la plaza de mercado". |
| 17 | Media | a veces | **Requisitos y FPS que nadie midió.** La página promete 60 FPS en una GTX 1050 y "40 FPS estables" en la Steam Deck, pero todo se probó en un servidor sin tarjeta de video. Como recomendado pide 16 GB de RAM y una GTX 1060 para un juego de 115 MB con este estilo, lo que espanta a quien tiene un PC modesto. La tabla en español todavía dice "(estimado, por confirmar)". | Página, Requisitos del sistema | Medir con la Prueba de rendimiento en una GTX 1050, en gráficos integrados y en una Deck antes de publicar; poner solo lo medido y quitar las notas internas. |
| 18 | Baja | siempre | **Etiquetas que no corresponden**: "Cooking" (aquí no se cocina), "Sandbox", "Life Sim" (la casa es un cuarto) y "Cozy"/"Relaxing" con ladrones, multas y la plata que se acaba. Quien llega por esas etiquetas se siente engañado. | Página, Etiquetas sugeridas | Quitar Cooking, Sandbox y Life Sim; probar "Automation" (la banda de la finca) y "Time Management". |
| 19 | Baja | siempre | **"Viva su vida… decórela" promete más de lo que hay**: la casa es un solo cuarto, el dormitorio tiene dos camas para elegir y hay unos 20 muebles de casa. | Página ("Viva su vida") y juego (`capture_shop/casa_construir.png`) | Más muebles y decoración (cuadros, alfombras, color de las paredes), o bajar el tono: "Compre su casa y amóblela". |
| 20 | Baja | siempre | **"Modo foto"** en las características es solo ocultar la interfaz (F10) y guardar la imagen (F12). | Página, Características | Quitarlo de la lista, o hacer uno de verdad (cámara libre, ocultar al jugador, desenfoque). |
| 21 | Baja | siempre | **"Clientes con personalidad"**: son maniquíes parecidos con un letrero encima ("Regular neighbor", "Picky customer"); se distinguen por la ropa. | Página, Características; juego | Decir "clientes distintos: vecinas, chefs, turistas, regateadores…", o darles frases cortas al regatear. |
| 22 | Baja | a veces | **Letreros flotantes que se tapan o se cortan**: en la pescadería sale "none" (es "Phone" tapado por la cabeza del cliente) y en español "éfono"; los pedidos de la carretilla se salen por el borde. Parecen textos de depuración. | Juego (`capture_shop/tienda_clientes.png` en inglés y en español; `revision_visual/hallazgos.md`) | Que los letreros no se monten, que se escondan detrás de las cosas o salgan solo al mirar; el del teléfono, como ícono. |
| 23 | Baja | siempre | **En la Noruega del primer acto los clientes van en pantaloneta, gafas de sol y sombrero de paja** en un muelle con montañas nevadas, frente a la misma carretilla con sombrilla. | `jurado_wt/marketing/capturas/steam_noruega.png` | Ropa de frío para esa zona (chaquetas, gorros) y un puesto nórdico. |
| 24 | Baja | siempre | **El fondo de Girón son cajas lisas azuladas** en la neblina; se ven como bloques sin terminar. | `jurado_wt/marketing/capturas/steam_giron.png` (fondo, a la derecha de la palma) | Siluetas con forma (techos, cerros) o más neblina. |
| 25 | Baja | siempre | **Dólares en Bucaramanga** ($4.40 el kilo de bocachico): a un colombiano le rompe la ilusión que el resto del juego arma con la ñapa y el sancocho. | Juego y página (decisión D-011) | Es decisión del equipo; al menos decirlo en la página ("precios en dólares para todos los jugadores") o una opción para ver pesos colombianos. |
| 26 | Baja | rara | **"Modo moderador" y "v1.0.0-beta.1"** en el menú principal de las capturas. | Juego, menú principal (`capture_menus/menu_principal.png`) | Confirmar que la versión que se sube a Steam no es de depuración (sin el botón) y que lleva el número final. |
| 27 | Baja | siempre (segundo acto) | **El escamador no sirve en la banda**, aunque es una mejora que se compra (solo cuenta el cuchillo). | Juego (tanda D-255 a D-282 en `jurado_wt/docs/beta/notas/decisiones.md`) | Que cuente en la banda, o decir en la ferretería que solo sirve en Colombia. |
| 28 | Baja | siempre | **"Acerca de este juego" es largo** (8 párrafos y 14 viñetas) y no tiene ni un GIF. | Página | Tres o cuatro GIF cortos entre párrafos: escamar, regatear con ñapa, el antes y después del local, la banda de la finca. |
| 29 | Baja | siempre | **Nombre genérico**: "Fish Business Simulator" no cuenta lo único que tiene (de Bucaramanga a Noruega) y se pierde entre los "X Simulator". | Página y cápsulas | Si el nombre ya está decidido, que la cápsula y la primera línea de la página cuenten la historia. |

## 3. Qué pondría primero y por qué

### La cápsula
Ninguna de las cápsulas de hoy sirve como cápsula principal: todas son el logo pegado sobre una captura, y la de
encabezado (la que más se ve: búsqueda, listas, cola de descubrimiento) es la más recargada. Si me obligan a elegir
entre las que hay, uso de base la **principal (`principal_1232x706.png`, la plaza de mercado)**: el logo queda sobre una
zona tranquila y la imagen tiene profundidad y se lee "mercado latinoamericano".

Lo que pondría de verdad es **una ilustración hecha para la cápsula**: en primer plano, el vendedor con delantal y la
carretilla con la sombrilla naranja y blanca en una calle de colores de Bucaramanga, con una vecina pidiendo; arriba,
como promesa, un fiordo con montañas nevadas, la planta y la aurora. Logo grande con espacio limpio. La misma
ilustración, reencuadrada, para el encabezado, la principal, la vertical y la biblioteca. Es la historia del juego en
una sola imagen ("de la carretilla al imperio del pescado") y lo separa de todos los "Simulator" que se ven iguales.

### La primera captura: `steam_clientes.png`
Explica el juego en un segundo: usted está detrás de la carretilla, la fila de clientes lo mira, el pescado está sobre
el hielo y sube "+$8.75". Tiene colores, caras y el ciclo completo (atender y cobrar). Las primeras 4 o 5 capturas son
las que más se ven (también al pasar el ratón sobre la cápsula), así que este sería mi orden:

1. `steam_clientes.png`: la venta, con la plata que sube.
2. `steam_feria.png`: la más bonita; vende el lugar (la calle en fiesta, con banderines).
3. `steam_renovacion.png` y 4. `steam_reformado.png`: el antes y el después, un gancho que ya probaron los juegos de
   arreglar casas.
5. **Nueva**: la pescadería con interfaz (el pedido, la plata y los empleados), en calidad Ultra y por idioma.
6. **Nueva**: el modo construir desde arriba (pescadería o casa).
7. `steam_plaza.png`.
8. `steam_finca_planta.png`, o mejor una nueva desde arriba con las ocho líneas llenas, solo después de la pasada de arte
   (cuando la finca se vea bien, súbala al puesto 4 o 5).
9. `steam_tabla.png`, **retomada** con el cuchillo y las escamas en el aire.
10. `steam_giron.png`.

Fuera por ahora: `steam_finca_muelle.png` y `steam_finca_aurora.png` (fila 8), `steam_noruega.png` hasta que los
clientes tengan ropa de frío (fila 23) y `steam_carretilla.png` (repite lo que ya muestra la cápsula).

### Frases de la tienda
**Funcionan** (son la identidad del juego; no las toquen):
- "De la carretilla al imperio del pescado." Gancho claro en seis palabras.
- "Regatee como en la plaza… o deles la ñapa, unos limones de regalo." Ningún otro simulador tiene esto.
- "Cuide el hielo, porque con el calor el pescado se daña." Una mecánica entera en una línea.
- "Señoras que vienen por el pescado del sancocho", "la quincena", "lunes tranquilos y viernes llenos": sabor local de
  verdad.
- "Recoja la basura, limpie, cambie baldosas, arregle tuberías y pinte." Concreto, y las capturas del antes y el después
  lo prueban.

**No funcionan** (prometen más de lo que se ve, y un reseñador se las devuelve citadas):
- "Siempre hay una meta cerca." Los robots pasan horas sin nada nuevo (fila 4).
- "Unas 23 horas… unas 10 del primer acto." Se midió con el robot perfecto (fila 4).
- "Clientes con personalidad", "Viva su vida", "modo foto" (filas 19 a 21).
- "Con la noche polar y la aurora": no prometan lo que la captura todavía no puede mostrar (filas 3 y 8).
- "¡Fish Business Simulator está completo!" al lado de "Acceso anticipado" (fila 5).
- "Juego completo con mando… 40 FPS estables" sin haberlo medido en una Deck (fila 17).
- Notas internas que no pueden llegar a la página: "Lo deciden ustedes", "(estimado, por confirmar)".

**Descripción corta que propondría** (la actual sirve, pero es una lista de cinco verbos):
- ES: "Venda pescado con una carretilla en Bucaramanga: regatee, dé la ñapa y arregle su propia pescadería. Después,
  cruce el océano y levante la mayor empresa de pescado de Noruega."
- EN: "Sell fish from a cart in Bucaramanga, Colombia: haggle, throw in a ñapa and fix up your own fish shop. Then cross
  the ocean and build the biggest fish company in Norway."
