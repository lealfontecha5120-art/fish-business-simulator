> Esta es una revisión de jurado SIMULADA (hecha por una IA, no por una persona real). Juzgo solo por las capturas.

# Jurado 21 · Jugador nuevo · Ronda 1

Soy alguien que nunca ha jugado Fish Business Simulator. Vi las 37 capturas (1280×800, texto al 120 %):
- `f21/capturas/menus_en/` (8), `f21/capturas/barrio_en/` (11), `f21/cap/despues_1.2_*` (4),
- `f21/capturas/empresa_es/` (6), `f21/final/` (8).

## Lo que me gusta

- Los **menús** (principal, opciones, accesibilidad, teclas, partidas) son limpios, se leen bien al 120 % y el botón con foco tiene borde amarillo: siempre sé dónde estoy.
- **Ferretería** (`barrio_menu_ferreteria.png`): la tabla "Lo que tienes / Próxima mejora / Precio" con el efecto ("cuts 1.4× faster") es muy clara. Entiendo qué compro.
- **Mayorista** (`barrio_menu_mayorista.png`): precio por kilo, peso y "≈ costo" en columnas. Fácil.
- **Resumen del día 1** (`barrio_resumen.png`): la parte "Plan tomorrow" (clima, ofertas, próxima meta, misión, dónde trabajar) me dice qué hacer mañana. Muy buena idea.
- **Libro de cuentas** (`cuentas.png`): la gráfica de barras se entiende de un vistazo.
- La calle de Bucaramanga tiene color y vida; la aurora en Noruega (`05_noche_polar_aurora.png`) es preciosa.
- El título final "The biggest fish company in Norway" con "You started with a cart and an old knife in Bucaramanga" es emotivo.
- La versión en español usa coma decimal ($169,18) y punto de miles ($25.000): bien localizado.
- Accesibilidad completa (tamaño de texto, daltonismo, subtítulos de sonidos, duración de mensajes).

## Problemas

### J1 · alta · Las etiquetas de los clientes se montan unas encima de otras
- **Capturas:** `barrio_clientes.png`, `barrio_vehiculo_mejorado.png`, `despues_1.2_clientes.png`, `barrio_carretilla_3p.png`
- **Qué pasa:** encima de la carretilla flotan 5 o 6 textos a la vez ("2 × Bocachico · in steaks", "Red tilapia · cleaned", "Regular neighbor", "Order: …", "Scaling 60%", "Would you take $2.10?", "Fish: 10/12 · Ice 48%"). Se tapan entre sí. "Trash bin" / "Caneca de basura" en letra grande tapa el pedido del cliente. En `barrio_vehiculo_mejorado.png` el toldo del triciclo corta "Scaling 6…" y la oferta del regateador ("Would you take $2.10?") es diminuta e ilegible. Justo lo que más necesito leer (qué pide el cliente y cuánto ofrece) es lo que no se lee.
- **Arreglo:** mostrar el detalle solo del cliente al que miro; los demás, un icono pequeño. Apilar etiquetas sin solaparse. Ocultar la etiqueta de la caneca cuando hay clientes cerca. La oferta de regateo, en un panel del HUD, no en el mundo.

### J2 · alta · El aviso de arriba tapa letreros y etiquetas del mundo
- **Capturas:** `barrio_carretilla.png`, `despues_1.2_carretilla.png`, `03_la_exportadora.png`
- **Qué pasa:** el aviso amarillo de arriba a la izquierda se dibuja encima de etiquetas ("2 × Bocachico · in steaks" se ve detrás del aviso; "chama · filleted" queda cortado en el borde izquierdo). En la exportadora, el letrero gigante "The export house" queda detrás del aviso y se mezclan los dos textos: cuesta leer ambos.
- **Arreglo:** fondo del aviso más opaco, y no dibujar etiquetas del mundo debajo de los paneles del HUD (o empujarlas fuera).

### J3 · alta · El dinero no cuadra entre pantallas
- **Capturas:** `barrio_resumen.png`, `barrio_menu_mayorista.png`, `barrio_vehiculo_mejorado.png`, `03_comprar_la_nave.png` → `04_la_nave.png`, `06_resumen_con_vender.png`, `08_el_final.png`
- **Qué pasa:**
  - HUD dice $142.79; el resumen del día dice "Today's profit $20.79" y "Total money $1,900".
  - Mayorista: "Money $1,900 · Fish 10/20", pero el HUD de la calle dice "Fish 10/12".
  - Tengo $25.000, compro la nave por $20.000 y luego tengo $243.180.
  - Resumen acto 2: "Today's profit −$4,297" pero el total sube de $29,993,180 a $29,995,703.
  - Final: "Days of work 1", "Customers served 0", "Earned with the company $90,000,000" (y tengo unos $30 M).
  - Sé que aparece "Quick test (F6)", pero como jugador nuevo pienso que el juego está roto.
- **Arreglo:** en el resumen mostrar "Dinero al empezar → ganancia → dinero al terminar" para que la cuenta se vea. Revisar que las cifras del final salgan de la misma partida. En modo prueba, marcar los números como de prueba.

### J4 · media · Formato de dinero distinto en cada sitio y cifras grandes difíciles
- **Capturas:** `menu_principal.png`/`partidas.png` ($1,241 vs $86.00), `barrio_resumen.png` ($1,900 vs $20.79), `06_resumen_con_vender.png` ($11.75 vs $1,143), `04_oficina_flota_y_exportadora.png` ("best so far: $0.00" junto a "$7,500,000"), `01_muelle_flota_y_jaulas.png` ($29,993,180)
- **Qué pasa:** a veces hay centavos y a veces no, en la misma lista. "$29,993,180" en el HUD hay que contarlo dígito a dígito.
- **Arreglo:** una sola regla (p. ej. centavos solo por debajo de $1,000 en todas partes) y abreviar cifras grandes en el HUD: "$29.99 M".

### J5 · media · Dos mensajes a la vez y el paso del tutorial no avanza
- **Capturas:** `barrio_carretilla.png`, `barrio_ferreteria.png`, `barrio_mayorista.png`, `barrio_local_en_venta.png`
- **Qué pasa:** arriba a la izquierda dice "A tourist is here…" o "A haggler is here…", y a la derecha "First day · step 2 of 5: A thief is running off with your fish!". Luego el paso 2 de 5 cambia a "A customer wants a discount" sin pasar a 3 de 5. No sé cuál seguir, y el ladrón no se ve en pantalla. Una alarma urgente (ladrón) tiene el mismo estilo que un consejo.
- **Arreglo:** un solo mensaje principal a la vez; alertas urgentes en rojo y con flecha hacia el ladrón; que el contador de pasos avance o no mostrar número si el paso cambia de tema.

### J6 · media · Mensajes viejos que nunca se van
- **Captura:** `05_noche_polar_aurora.png` (y todo `f21/final/`)
- **Qué pasa:** en el día 89 sigue arriba "Welcome to your farm in Norway… the first tray of mackerel is here" y el objetivo "The box goes to the cold room and the truck takes it". Parece que el juego se quedó pegado.
- **Arreglo:** que el aviso desaparezca después de unos segundos y que el objetivo se actualice o se oculte cuando ya no aplica.

### J7 · media · El resumen nocturno del acto 2 es un muro de texto
- **Captura:** `06_resumen_con_vender.png`
- **Qué pasa:** unas 20 líneas iguales, del mismo color, sin separar ingresos y gastos. Líneas con 0 cajas igual dicen "slowed by: …". La línea 7 llega casi hasta la columna "Plan tomorrow". "Worker wages: $6,820" y a la vez la misión dice "Hire your first worker (0/1)": ¿tengo trabajadores o no? No encuentro rápido la cifra importante.
- **Arreglo:** tabla con columnas (Línea · Cajas · Vendido · Cuello de botella), ocultar líneas sin producción, bloques "Ingresos" (verde) y "Gastos" (rojo), y el resultado del día grande arriba.

### J8 · media · La pantalla final pierde fuerza
- **Captura:** `08_el_final.png`
- **Qué pasa:** el título es bonito, pero la ventana sale encima del resumen nocturno, que se ve detrás y distrae. Las cifras (1 día, 0 clientes, $90 M) no tienen sentido. El texto dice que puedo vender la empresa, pero solo hay botón "Keep playing".
- **Arreglo:** pantalla final propia con fondo oscuro o desenfocado (o la aurora), cifras revisadas y dos botones: "Seguir jugando" y "Vender la empresa".

### J9 · media · Paneles transparentes: se ve texto detrás
- **Capturas:** `barrio_menu_ferreteria.png`, `04_oficina_flota_y_exportadora.png`
- **Qué pasa:** en la ferretería se ve "HARDWARE STORE" fantasma detrás de la columna "You have" ("Hand cart (level 1)" queda encima del letrero). En la oficina se ve "The export house" detrás del título "The company".
- **Arreglo:** paneles más opacos o con desenfoque de fondo.

### J10 · media · Panel "The company": línea cortada y botones ambiguos
- **Captura:** `04_oficina_flota_y_exportadora.png`
- **Qué pasa:** la primera línea visible ("Partners: 12 (+24% on every box's price)") sale cortada por la mitad bajo el título. Los botones "✓ Buy · $2,000,000" tienen una palomita: ¿ya lo compré o no? "Maxed out" y "Route open" no parecen ni botón ni estado.
- **Arreglo:** margen entre título y lista al hacer scroll. Botón "Comprar barco · $2,000,000" sin palomita, y estado "Comprado ✓" en gris cuando ya se tiene.

### J11 · media · Contador de cajas con valor $0
- **Capturas:** `04_la_nave.png`, `05_la_planta_con_muelle.png`, `01_muelle_flota_y_jaulas.png`, `05_noche_polar_aurora.png`
- **Qué pasa:** "Cajas hoy: 5 · $0,00" / "Boxes today: 5 · $0.00", pero luego el resumen dice que se vendieron por cientos o miles de dólares. Parece que mis cajas no valen nada.
- **Arreglo:** mostrar el valor estimado o escribir "5 cajas · por vender".

### J12 · media · En la planta no sé dónde ir
- **Capturas:** `01_lotes_de_las_etapas.png`, `04_la_nave.png`, `05_la_planta_con_muelle.png`, `06_el_complejo.png`
- **Qué pasa:** el objetivo dice "Trabaje la bandeja en Recepción y pesaje (Mantenga clic)", pero los letreros de las estaciones son minúsculos (texto blanco y naranja de unos pocos píxeles) y no hay flecha ni marcador. En la vista exterior un árbol enorme tapa media pantalla.
- **Arreglo:** marcador/flecha hacia la estación del objetivo (como el cono amarillo de la calle), letreros más grandes al acercarse y poner la cámara inicial sin árboles delante.

### J13 · media · "La finca" / "The farm" confunde
- **Capturas:** `01_lotes_de_las_etapas.png`, `03_la_exportadora.png`, `05_noche_polar_aurora.png`
- **Qué pasa:** me dicen "Welcome to your farm in Norway", pero veo una planta de proceso con bandas, no una granja. Además aparecen "la nave", "el galpón", "la banda" sin explicar.
- **Arreglo:** llamarla "la planta" o explicar en una línea qué es "la finca". Glosario corto en la ayuda (F1).

### J14 · baja · El cuadro de controles siempre ocupa una esquina
- **Capturas:** todas las de juego (p. ej. `barrio_vista_larga.png`)
- **Qué pasa:** el recuadro de teclas ocupa casi 1/6 de la pantalla todo el tiempo, también el día 89.
- **Arreglo:** mostrarlo los primeros días y luego solo con F1, o encogerlo a una línea.

### J15 · baja · Menú principal: "Moderator mode" y "Continue" confusos
- **Capturas:** `menu_principal.png`, `partidas.png`
- **Qué pasa:** un botón "Moderator mode" no significa nada para un jugador nuevo. "Continue (day 4)" no dice qué partida es; la lista muestra primero la partida del día 23.
- **Arreglo:** ocultar "Moderator mode" (o explicarlo con tooltip) y escribir "Continue (Game 3 · day 4)".

### J16 · baja · Palabras sin traducir o que no coinciden
- **Capturas:** `barrio_carretilla.png` (controles "R: ñapa"), `barrio_menu_mayorista.png` ("Limes for ñapas"), `barrio_ferreteria.png` (aviso "lemons and cilantro")
- **Qué pasa:** "ñapa" no lo conozco en inglés. El aviso habla de "lemons and cilantro" y el mayorista vende "limes".
- **Arreglo:** "R: ñapa (free little extra)" la primera vez, y usar la misma palabra en todo el juego.

### J17 · baja · Local en venta sin indicación
- **Captura:** `barrio_local_en_venta.png`
- **Qué pasa:** "FOR SALE $300.00" grande, pero no dice cómo comprarlo (en el camión sí sale "E: buy").
- **Arreglo:** "E: ver el local" al mirarlo, o "Disponible desde $300" en gris si no me alcanza.

### J18 · baja · Libro de cuentas: gráfica sin cifras
- **Captura:** `cuentas.png`
- **Qué pasa:** las barras no tienen valores ni eje. El día 8 es una rayita rosada casi invisible: ¿perdí o fue cero? Dice "18 recorded days" pero la gráfica muestra D5–D18.
- **Arreglo:** valor encima de cada barra, barras rojas hacia abajo para pérdidas y título "Últimos 14 días".

### J19 · baja · Iconos y estados que no explican nada
- **Capturas:** `05_noche_polar_aurora.png`, `barrio_vehiculo_mejorado.png`, todas
- **Qué pasa:** el clima "Clear" usa una estrella, igual que la reputación. "Mood 40%" siempre está en 40 % y no sé qué cambia. Reputación 5.0/5 en el día 1.
- **Arreglo:** icono de luna/sol para "despejado"; tooltip o línea en F1 sobre qué hace el ánimo.

### J20 · baja · Resumen del día 1: lista de barrios cortada y espacio vacío
- **Captura:** `barrio_resumen.png`
- **Qué pasa:** la lista "Where to work tomorrow?" se corta (la tercera opción asoma a medias) mientras la columna izquierda tiene mucho espacio vacío abajo. La reputación sube de 2.5 a 3.6 con 0 clientes atendidos y no dice por qué.
- **Arreglo:** dar más alto a la lista y explicar la subida ("+1.1 por atrapar al ladrón", por ejemplo).

### J21 · baja · Diálogo "Comprar la nave" con un párrafo largo
- **Captura:** `03_comprar_la_nave.png`
- **Qué pasa:** un párrafo de 6 líneas con muchos términos (surtidor, montacargas, ejemplares trofeo, banda). Cuesta saber qué gano.
- **Arreglo:** lista corta con viñetas: "+2 líneas: bacalao seco, trucha ahumada", "Subasta del puerto", "Pescado de primera (marca azul) y trofeo (dorada)".

### J22 · baja · El aviso de "Prueba rápida" ocupa tres líneas
- **Capturas:** `01_lotes_de_las_etapas.png` a `05_la_planta_con_muelle.png`
- **Qué pasa:** el aviso de modo prueba ocupa 3 líneas arriba todo el tiempo y tapa la vista.
- **Arreglo:** una etiqueta pequeña "PRUEBA · no se guarda" en una esquina.

## Respuestas rápidas

- **¿Qué no puedo leer?** Las etiquetas encimadas sobre la carretilla, la oferta del regateador y los letreros de las estaciones de la planta.
- **¿Qué se ve roto?** El dinero que no cuadra, los mensajes que no se van, las etiquetas detrás del aviso y la línea cortada en "The company".
- **¿Me dice qué hacer?** En la calle, sí (objetivo, "Plan tomorrow", "Next goal"). En Noruega, poco: no hay flecha y el objetivo está pegado.
- **¿El dinero se lee bien?** En menús y tiendas sí. En el HUD de Noruega y en los resúmenes, no: formatos mezclados y cuentas que no cuadran.
- **Oficina / resumen nocturno (acto 2):** mucha información útil, pero en un muro de texto sin jerarquía.
- **Pantalla final:** buen título y buen mensaje, pero cifras incoherentes y sale encima del resumen.

## Nota "interfaz clara y legible": **3 / 5**

Los menús y las tiendas están muy bien. Bajan la nota la calle llena de etiquetas encimadas, el dinero que no cuadra y el acto 2 (resumen, panel de empresa y final) con demasiado texto y poca guía.

Conteo: 3 alta · 10 media · 9 baja (22 en total).
