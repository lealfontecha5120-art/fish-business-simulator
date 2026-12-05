# Página de la tienda en Steam: textos listos para copiar

Reescrita en la Fase 20 (P-19, P-48, D-341) con lo que pidieron el reseñador de Steam y el traductor de inglés del
jurado (simulado, `docs/beta/jurado/`). Cada bloque entre ```` ``` ```` se copia **tal cual** en su campo de
Steamworks: va en **BBCode**, el formato de Steam (`[b]`, `[i]`, `[list]`, `[*]`, `[h2]`). El español habla de
**usted**, como el juego (D-215). La guía con el orden de las pantallas de Steamworks y qué campo es cada uno está en
`marketing/paquete_steam/GUIA_PASO_A_PASO.md`.

Lo que **no** se promete, porque no se puede mostrar o no se midió: horas exactas de juego, "siempre hay una meta
cerca", "clientes con personalidad", "viva su vida", "modo foto" y los FPS de la Steam Deck (los da la Prueba de
rendimiento cuando el dueño la corra en una).

**Las características, contra las imágenes** (Fase 23, la nota M1 del reseñador de la Fase 20): cada punto de la
lista se ve en una captura, un GIF o el tráiler (`docs/beta/medidas/fase23/material_tienda.md` dice dónde), salvo
los que son datos de la página (los logros, las partidas, el mando y la accesibilidad, que Steam también muestra en
su columna). Lo que el juego tiene pero ninguna imagen muestra (Girón y Floridablanca, la lluvia, el inspector, los
pedidos, la subasta, el laboratorio, el final) va junto en un solo punto, "Y más por descubrir", para que no se lea
como una lista de promesas. La casa y el libro de cuentas salieron de la lista por lo mismo. El inglés usa "the
plant" para la planta de Noruega, como el juego (`docs/GLOSARIO_INGLES.md`).

**Las animaciones** (GIF de `marketing/paquete_steam/gifs/`, uno por idioma desde la Fase 23): en el texto de "Acerca
de este juego" van como `[img]{STEAM_APP_IMAGE}/extras/<archivo>[/img]`. Ese es el texto que Steam escribe solo al
subir la imagen con el botón del editor; si al copiar el bloque Steam no las muestra, súbalas con ese botón y deje
cada una en el lugar marcado. El bloque en español usa los de `gifs/es/` (`tabla_es.gif`, `regateo_es.gif`...), con la
interfaz en español, y el inglés los de `gifs/en/` (`tabla_en.gif`...). Llevan el idioma en el nombre porque Steam
guarda todas las imágenes de la descripción en la misma carpeta: con el mismo nombre, el segundo pisaría al primero.

## Datos básicos

| Campo | Valor |
|---|---|
| Nombre | Fish Business Simulator |
| Tipo de lanzamiento | Versión 1.0, **no** Acceso Anticipado (D-341) |
| Fecha de salida | "Septiembre de 2027" (en Steamworks se puede poner solo el mes o "Próximamente") |
| Géneros | Simulación, Casual, Indie |
| Idiomas | Español e inglés: interfaz y subtítulos (sin voces) |
| Mando | Compatibilidad completa con mando |
| Precio sugerido | **US$14.99** (ver la razón abajo) |

**Etiquetas** (en este orden; Steam da más peso a las primeras). Fuera, como pidió el jurado: Cooking (no se cocina),
Sandbox (hay metas y un final), Life Sim (la casa es pequeña) y Early Access (D-341).

Lista final para copiar (16): `Simulation, Management, Business, Shop Keeper, Economy, Building, Casual,
Singleplayer, First-Person, Third Person, Indie, Colorful, Stylized, Relaxing, Cozy, Controller`

**Precio: US$14.99.** Los simuladores de tienda independientes de un desarrollador salen entre US$9.99 y US$19.99;
este tiene dos actos (más de 20 horas en las pruebas con robots), sin compras dentro del juego (D-010). Con US$14.99
hay espacio para un descuento de lanzamiento del 10 al 15 % sin quedar por debajo de US$12.99, y Steam sugiere los
precios de cada región a partir de este (en Colombia queda cerca de COP 30.000). La demo es gratis.

## Descripción corta (máximo 300 caracteres)

Español (234 caracteres):
```
Venda pescado con una carretilla en Bucaramanga: escame y corte cada pedido, regatee, dé la ñapa y arregle su propia pescadería. Después, cruce el océano y convierta una planta vieja de Noruega en la mayor empresa de pescado del país.
```

English (255 characters):
```
Sell fish from a street cart in Bucaramanga, Colombia: scale and cut every order, haggle, throw in a ñapa (a little something extra) and fix up your own fish shop. Then cross the ocean and turn an old fish plant in Norway into the country's biggest seafood company.
```

## Acerca de este juego

Español:
```
[h2]De la carretilla al imperio del pescado[/h2]
Todo empieza con una carretilla, un cuchillo viejo y unos pocos dólares en el barrio La Esperanza, en Bucaramanga. Compre pescado al mayorista, póngale precio, escame, eviscere y corte en postas o filetes, y atienda a vecinas, restauranteros, turistas, chefs y señoras que vienen por el pescado del sancocho. Cuide el hielo, porque con el calor el pescado se daña.
[img]{STEAM_APP_IMAGE}/extras/tabla_es.gif[/img]

[b]Regatee como en la plaza.[/b] Algunos clientes piden rebaja: acepte, mantenga el precio o deles la ñapa, unos limones de regalo.
[img]{STEAM_APP_IMAGE}/extras/regateo_es.gif[/img]

[b]Gane fama y crezca.[/b] Misiones con premio le dicen qué sigue: mejores cuchillos y escamadores, un triciclo, un puesto en la plaza de mercado y la fama para vender en Girón, Floridablanca y el puerto de Noruega.

[b]Arregle y construya.[/b] Compre un local abandonado y déjelo como nuevo: recoja la basura, limpie, cambie baldosas, arregle tuberías y pinte. Luego amóblelo con neveras, vitrinas y mesas en el modo construir (con deshacer) y abra su propia pescadería. Después, una segunda en la plaza.
[img]{STEAM_APP_IMAGE}/extras/antes_despues_es.gif[/img]

[b]Dirija su negocio.[/b] Contrate un ayudante de mostrador, un domiciliario para los pedidos por teléfono y un aseador, porque el inspector sanitario puede llegar cualquier día. Atienda pedidos de restaurantes, matrimonios e influenciadoras.

[b]Cada día es distinto.[/b] Lunes tranquilos y viernes llenos, sol y lluvia, noticias del mayorista, la quincena, la Semana Santa y la Feria de Bucaramanga: cada una cambia quién llega y qué pide.

[h2]Después, un acto entero en Noruega[/h2]
Cuando su pescadería ya marcha sola, compre una planta vieja a orillas de un fiordo y empiece de nuevo como industrial: trabaje la banda con sus propias manos, contrate operarios y pase de una línea de enlatado a ocho líneas de procesamiento, de la caballa en lata al cangrejo real. Crezca por etapas hasta tener muelle propio, una flota, jaulas de salmón y una exportadora con rutas a Japón, España y Estados Unidos. Cuando llegue a la cima, venda la empresa a sus socios y vuelva a empezar con una ventaja que se queda.
[img]{STEAM_APP_IMAGE}/extras/planta_es.gif[/img]
[img]{STEAM_APP_IMAGE}/extras/flota_es.gif[/img]

[h2]Características[/h2]
[list]
[*]Un simulador de pescadería en primera y tercera persona: de la carretilla en la calle a su propia pescadería.
[*]El pescado se prepara a mano, paso a paso: escamar, eviscerar y cortar cada pedido.
[*]Clientes de muchos tipos (vecinas, chefs, turistas...), el regateo y la ñapa colombiana.
[*]Misiones con premio que le dicen qué sigue, y 26 logros.
[*]Un local abandonado para arreglar y abrir como pescadería.
[*]Modo construir con rejilla, girar y deshacer, para amoblar la pescadería.
[*]Empleados: un ayudante de mostrador, un aseador y un domiciliario.
[*]De la calle del barrio a la plaza de mercado, con temporadas y fiestas como la Feria de Bucaramanga.
[*]Un segundo acto en Noruega: trabaje la banda con sus manos, crezca hasta ocho líneas de procesamiento con operarios y tenga muelle propio, flota, jaulas de salmón y una exportadora.
[*]Y más por descubrir: Girón y Floridablanca, días de lluvia, el inspector sanitario, pedidos de restaurantes y matrimonios y, en Noruega, la subasta de pescado, el laboratorio y un final, con juego libre después.
[*]Tres partidas y guardado automático cada noche.
[*]Se juega completo con mando.
[*]Accesibilidad: tamaño del texto, colores para daltonismo, menos movimiento y destellos, subtítulos de los sonidos importantes, cambiar teclas, sensibilidad de la cámara y trabajar con un clic.
[/list]

[i]Los precios del juego se muestran en dólares estadounidenses en todos los idiomas.[/i]
```

English:
```
[h2]From Street Cart to Seafood Empire[/h2]
It all starts with a cart, an old knife and a few dollars in the La Esperanza neighborhood of Bucaramanga, Colombia. Buy fish from the wholesaler, set your prices, scale, gut and cut steaks or fillets, and serve neighbors, restaurant owners, tourists, chefs and locals who need fish for their sancocho, Colombia's beloved stew. Keep your ice topped up, because fish spoils in the heat.
[img]{STEAM_APP_IMAGE}/extras/tabla_en.gif[/img]

[b]Haggle like a local.[/b] Some customers ask for a discount: accept, hold your price or throw in a [i]ñapa[/i], a little something extra, like a few free limes.
[img]{STEAM_APP_IMAGE}/extras/regateo_en.gif[/img]

[b]Make a name for yourself.[/b] Missions with rewards tell you what's next: better knives and scalers, a tricycle, a stall at the market hall, and the reputation to sell in Girón, Floridablanca and a Norwegian harbor.

[b]Fix up and build.[/b] Buy an abandoned shop and make it shine: pick up the trash, clean, replace tiles, fix the pipes and paint. Then furnish it with fridges, display cases and tables in build mode (with undo) and open your own fish shop. Later, a second one at the market hall.
[img]{STEAM_APP_IMAGE}/extras/antes_despues_en.gif[/img]

[b]Run your business.[/b] Hire a counter assistant, a delivery rider for phone orders and a cleaner, because the health inspector can show up any day. Take on orders from restaurants, weddings and food influencers.

[b]Every day is different.[/b] Quiet Mondays and packed Fridays, sun and rain, wholesaler news, payday, Holy Week and the Bucaramanga Fair: each one changes who shows up and what they want.

[h2]Then, a Whole New Act in Norway[/h2]
Once your fish shop runs itself, buy an old fish plant on a fjord and start fresh as an industrialist: work the conveyor belt by hand, hire workers, and grow from one canning line to eight processing lines, from canned mackerel to king crab. Expand into a dockside plant, your own fishing fleet and salmon pens, and ship exports to Japan, Spain and the United States. When you reach the top, sell the company to your partners and start over with a permanent bonus.
[img]{STEAM_APP_IMAGE}/extras/planta_en.gif[/img]
[img]{STEAM_APP_IMAGE}/extras/flota_en.gif[/img]

[h2]Features[/h2]
[list]
[*]A first- and third-person fish shop simulator, from a street cart to your own fish shop.
[*]Prepare every order by hand, step by step: scale, gut and cut.
[*]All kinds of customers (neighborhood regulars, chefs, tourists…), haggling and the Colombian ñapa.
[*]Missions with rewards that tell you what's next, and 26 achievements.
[*]An abandoned shop to fix up and open as your own fish shop.
[*]Grid-based build mode with rotate and undo, to furnish your fish shop.
[*]Staff: a counter assistant, a cleaner and a delivery rider.
[*]From the neighborhood streets to the market hall, with seasons and festivals like the Bucaramanga Fair.
[*]A second act in Norway: work the conveyor belt by hand, grow to eight processing lines with workers, and run your own dock, fleet, salmon pens and export company.
[*]And more to discover: Girón and Floridablanca, rainy days, the health inspector, restaurant and wedding orders, and in Norway the fish auction, a lab and an ending, with free play afterwards.
[*]Three save slots and nightly autosave.
[*]Full controller support.
[*]Accessibility: text size, colorblind-friendly colors, reduced motion and flashes, captions for important sounds, key remapping, camera sensitivity and a one-click mode instead of holding the button.
[/list]

[i]In-game prices are shown in US dollars in every language.[/i]
```

## Requisitos del sistema

Salen de las metas de rendimiento del juego (Fase 12, bloque de gráficos): el mínimo es el PC con el que el juego
debe ir a 60 FPS en calidad Media a 1080p. En el servidor de trabajo no hay tarjeta de video, así que **no se
midieron**: la página los llama "estimados" y no promete FPS ni nombra gráficos integrados (jurado de la Fase 20,
ronda 1). El dueño puede confirmarlos con `tools/medir_mi_pc.bat` (con la prueba con personas, la tarea 2 de su lista). En Steamworks, cada fila va en su campo; lo de
"Notas adicionales" va en el campo de ese nombre.

| Campo | Mínimo | Recomendado |
|---|---|---|
| Sistema operativo | Windows 10 de 64 bits | Windows 10/11 de 64 bits |
| Procesador | Intel i5-3550 / AMD Ryzen 5 2500X | Intel i5-8400 / AMD Ryzen 5 2600 |
| Memoria | 8 GB de RAM | 16 GB de RAM |
| Gráficos | NVIDIA GTX 1050 / AMD R9 270X | NVIDIA GTX 1060 / AMD RX 580 |
| DirectX / API | Vulkan, DirectX 12 u OpenGL 3.3 | Vulkan o DirectX 12 |
| Almacenamiento | 300 MB disponibles | 300 MB disponibles |
| Notas adicionales | Requisitos estimados: calidad Media a 1080p. Con gráficos integrados, calidad Baja a 720p. | Requisitos estimados: calidad Alta a 1080p. |

| Field | Minimum | Recommended |
|---|---|---|
| OS | Windows 10 64-bit | Windows 10/11 64-bit |
| Processor | Intel i5-3550 / AMD Ryzen 5 2500X | Intel i5-8400 / AMD Ryzen 5 2600 |
| Memory | 8 GB RAM | 16 GB RAM |
| Graphics | NVIDIA GTX 1050 / AMD R9 270X | NVIDIA GTX 1060 / AMD RX 580 |
| DirectX / API | Vulkan, DirectX 12 or OpenGL 3.3 | Vulkan or DirectX 12 |
| Storage | 300 MB available space | 300 MB available space |
| Additional Notes | Estimated requirements: Medium quality at 1080p. With integrated graphics, Low quality at 720p. | Estimated requirements: High quality at 1080p. |

## Texto de la demo (P-30)

La demo dura 7 días (unos 75 minutos). La plaza de mercado está en la demo, pero pide 3,5 estrellas de fama: los
robots más rápidos llegan cerca del día 10, así que el texto no la promete.

Español:
```
Juegue los primeros 7 días en el barrio La Esperanza: compre al mayorista, prepare cada pedido, regatee con sus clientes y cumpla sus primeras misiones. Al final verá todo lo que trae el juego completo, y su partida de la demo sigue en el juego completo en la misma computadora.
```

English:
```
Play your first 7 days in the La Esperanza neighborhood: buy from the wholesaler, prepare every order, haggle with customers and complete your first missions. At the end, you'll get a look at everything in the full game, and your demo progress carries over to it on the same PC.
```

## Capturas, tráiler e imágenes
- Las capturas (de 5 a 10, a 1920×1080, en orden), el tráiler y las cápsulas están en `marketing/paquete_steam/`, con
  la lista de qué va en cada lugar en su `GUIA_PASO_A_PASO.md`.
- El guion del tráiler y cómo se graba: `docs/TRAILER.md`.
- Los íconos de los 26 logros: `marketing/logros/` (`marketing/README.md` dice cómo se rehacen).
