# Jurado de accesibilidad, Fase 25, ronda 1

> **Simulado.** Lo escribió un agente (Claude) en el papel de experto en accesibilidad de juegos y de jugador nuevo.
> No hizo este trabajo y no probó en una Steam Deck. Revisé:
> - las 8 capturas de `docs/beta/medidas/fase25/` (español e inglés, 1280×800, texto al 120 %), una por una;
> - el cambio `95e6d96..61ebb2b` en `fase-25` (`hud.gd`, `pause_menu.gd`, `plant_station.gd`, `plant_site.gd`,
>   `day_site.gd`, `options_menu.gd`, `textos.csv`, `capturar_fase25.gd`, `fase25_tests.gd`);
> - `docs/fases/FASE_25.md` y la ronda 2 de la Fase 22.
>
> No corrí las pruebas. No cambié nada del repositorio fuera de este archivo.

## Nota

**Accesibilidad de lo que se ve: 3,5 / 5** (Fase 22, ronda 2: 4)

Lo bueno, y es mucho:
- La tarjeta "Fila de clientes" sí resuelve el problema de fondo: en `2_fila_de_espaldas` el jugador mira la calle, no
  se ve ni un globo 3D, y aun así el pedido de los tres primeros y la oferta del regateo se leen enteros, en los dos
  idiomas.
- El texto de la tarjeta mide unos 16 px de alto de línea (tamaño de detalle ×1,2), blanco sobre azul noche casi
  opaco: buen contraste, nada cortado, nada encima de otra tarjeta. Queda a unos 10 px de la tarjeta del pescado.
- El aviso de la estación en la finca (`4_finca`) se lee bien: pastilla oscura, letra grande, centrado.
- La pausa cabe entera al 120 % en los dos idiomas y los tres botones de salida dicen claro qué se guarda y qué se
  pierde.

Por qué baja medio punto:
- La captura que debía probar "No da abasto" **no lo muestra** (dice "esperando una bandeja").
- La tarjeta confunde quién regatea: el que se llama "Regateador" no es el que regatea, y "Vecina habitual" sale dos
  veces.
- "Cerrar el día ahora" no pide confirmar y no tiene vuelta atrás.
- Faltan capturas de la pescadería, de la página de Accesibilidad con la opción nueva y del peor caso de la tarjeta.

## La pregunta de la meta

> "A 1280×800 con el texto al 120 %, en los dos idiomas, ¿lo que el jugador tiene que leer para actuar (el pedido del
> cliente, la oferta del regateo, el estado de la máquina que mira) se lee siempre, aunque un poste o la cabeza del
> jugador tapen el letrero 3D? ¿Hay algo cortado o encimado?"

**NO, todavía no.** Está cerca: con tres arreglos chicos y una ronda de capturas pasa a SÍ.

Por qué:
1. **Pedido y oferta en la calle: SÍ.** `1_fila_mirando` y `2_fila_de_espaldas` (es/en) lo prueban, incluso de
   espaldas a la fila. Nada cortado ni encimado en la interfaz.
2. **Estado de la máquina: no probado del todo.** El estado normal se lee ("Enlatadora: trabaja sola, esperando una
   bandeja"). Pero lo nuevo de esta fase, "No da abasto", no aparece en ninguna captura: la captura que lleva ese
   nombre muestra justo el caso en que no se dice. Hay una prueba automática, pero la meta pide verlo.
3. **"Siempre" no está mostrado.** La tarjeta sale también en la pescadería, y no hay captura de ella. Tampoco del
   peor caso: pedidos de dos pescados ("a veces dos", dice la señora del sancocho), dos personas regateando a la vez,
   nombres largos en inglés. La tarjeta crece hacia arriba y no se ve si sigue sin chocar.
4. **Se lee, pero se entiende mal.** En la captura 1 la tarjeta dice "Vecina habitual regatea" y justo debajo
   "1. Regateador: Bocachico · limpio". Un jugador nuevo cree que el regateo es por el bocachico, o por el pargo de la
   otra "Vecina habitual" (fila 3). Si la meta es "leer para actuar", esto cuenta.
5. **Encimado menor:** en la pausa, el subtítulo y la tarjeta del objetivo siguen nítidos detrás del panel y quedan
   cortados por su borde ("y espera con calma", "…día · paso 5 de 5"). Es fondo, pero con poco oscurecido se ve como
   texto cortado.

## Problemas

| # | Gravedad | Captura | Qué está mal | Arreglo concreto |
|---|---|---|---|---|
| A1 | **Alta** | `4_finca_no_da_abasto` es/en | La captura de la meta no muestra "No da abasto" / "Can't keep up". Muestra "Enlatadora: trabaja sola, esperando una bandeja", que es el caso en que, desde el commit `61ebb2b`, a propósito no se dice. El Paso 2 no tiene ni una prueba visual. | En `capturar_fase25.gd`, antes de la foto, poner trabajo en la estación lenta (una bandeja en su `queue` o `busy`) y mirar una estación **a mano** con operario, no la máquina. Así se ve el caso largo: "Fileteado · No da abasto: trabaja un operario (40 %) · Mantenga clic: ayudar". Revisar que esa pastilla quepa a 1280 px en inglés. |
| A2 | Media | `1_fila_mirando` y `2_fila_de_espaldas` es/en, y la tarjeta en `3_pausa` | La línea del regateo no dice **qué pescado** se regatea, y usa el tipo de cliente como nombre. Por eso: (a) "Vecina habitual" sale dos veces (la que regatea y la fila 3, con pargo rojo a $13/kg); (b) en inglés, "Neighborhood regular is haggling" y luego "1. Haggler: Bocachico" (el "Haggler" no es quien regatea). Un jugador nuevo puede rechazar una oferta justa creyendo que es por el pargo. Nota: la captura lo provoca al poner a regatear a una "habitual", pero en el juego también puede pasar. | Cambiar la línea a "**Regateando ahora** — Vecina habitual, Mojarra roja · entera: ofrece $7,60 (usted pide $9,50)" / "**Haggling now** — Neighborhood regular, Red tilapia · whole: offers $7.60 (you asked $9.50)". Darle el color dorado del título y una raya que la separe de la lista. Si dos clientes de la fila tienen el mismo tipo, decirlo distinto ("otra vecina habitual"). |
| A3 | Media | `1`, `2` y `3` es | "(su precio, $9,50)": en "usted" puede leerse como "el precio de ella". Además, la coma de antes choca con la coma decimal de "$9,50". | "(usted pide $9,50)" o "(precio de la pizarra: $9,50)". En inglés, "(your price: $9.50)" se entiende, pero "(board price: $9.50)" calza con la pizarra. |
| A4 | Media | `3_pausa_cerrar_dia` es/en | "Cerrar el día ahora" cierra **sin preguntar**, no tiene vuelta atrás y está justo encima de "Menú principal", del mismo tamaño. A las 06:13 del día 1 (como en la captura), un toque de más con el mando bota todo el día de venta. | Pedir confirmación: "¿Cerrar el día ya? Se acaba la venta de hoy y se guarda la partida. Mañana sigue en el día 2." con [Cerrar el día] [Seguir jugando], y el foco en "Seguir jugando". |
| A5 | Media | No hay captura | Faltan pruebas de "siempre": (a) la tarjeta en la **pescadería**, que tiene más tarjetas; (b) la página de **Accesibilidad al 120 %** con la fila nueva "Pedidos de la fila en pantalla" (la Fase 22 la vio caber, pero ahora tiene una opción más); (c) el **peor caso** de la tarjeta: pedido doble, dos regateando, "Más en la fila", en inglés; (d) la **flecha dorada** en la finca (en `4_finca` no se ve). | Agregar a `capturar_fase25.gd` las cuatro vistas, en los dos idiomas al 120 %. Agregar una prueba que mida que la tarjeta no pasa por encima de la tarjeta del objetivo en el peor caso. |
| A6 | Baja | `1`, `2` y `3` es/en | El pedido se parte en mala parte: "Cachama · en / filete", "Red snapper · / whole". Cuesta leerlo de un vistazo. | Poner espacios que no se parten dentro del pedido ("en filete", y " · "), o ensanchar la tarjeta de 380 a unos 430, o poner el pedido en su propia línea con sangría bajo el nombre. |
| A7 | Baja | `3_pausa` es/en | "Guardar un reporte" / "Save a report" queda al lado de "Cerrar el día ahora (se guarda lo de hoy)". Quien busca "guardar" puede tocar el reporte creyendo que guarda la partida. | "Reportar un error" / "Report a bug". |
| A8 | Baja | `3_pausa` es/en | El fondo de la pausa casi no se oscurece. El subtítulo y el objetivo se leen detrás del panel, cortados por su borde. | Oscurecer el fondo al 60–70 % o esconder subtítulos y objetivo mientras la pausa está abierta. La tarjeta de la fila puede quedar. |
| A9 | Baja | `4_finca` es/en | El objetivo es "Recepción y pesaje" y el jugador está en la enlatadora, pero no se ve la flecha dorada que ahora debía salir "enseguida". La flecha es 3D, encima del objeto: si queda detrás del jugador, no hay nada en pantalla que diga hacia dónde girar. | Cuando la flecha queda fuera de la vista, mostrar un triángulo dorado en el borde de la pantalla que apunte hacia ella. |
| A10 | Baja | Código, sin captura | "No da abasto" dice el problema pero no qué hacer. Además, puede salir junto a "esperando lugar más adelante" (estación terminada, con cola), que dice lo contrario. | "No da abasto: ayude (mantenga clic) o ponga un operario" / "Can't keep up: help (hold) or hire a worker". No decirlo cuando la estación espera lugar más adelante. |
| A11 | Baja | Textos en inglés | Suenan raros: "Line orders on screen" (opción), "Work the tray at Receiving and weighing", "works on its own", "R: ñapa" (la palabra sola no le dice nada a quien juega en inglés). | "Show customer orders on screen"; "Process the tray at Receiving and weighing (hold click)"; "runs on its own, waiting for a tray"; "R: ñapa (freebie)". |
| A12 | Baja | `1`/`2` y `4` | Las dos versiones no muestran el mismo momento: plata $14,86 contra $15.13, "Nublado" contra "Sunny". No se pueden comparar renglón por renglón. | Fijar la semilla y el clima en `capturar_fase25.gd`. |
| A13 | Baja | Todas | Es la Steam Deck, pero todo dice teclado y ratón ("Mantenga clic", "E acepta, clic derecho…", "WASD"). Sigue sin haber capturas con mando (ya estaba en la Fase 22). | Una captura con el mando conectado, para ver que los avisos muestran los botones del mando. |
| A14 | Baja | `1_fila_mirando` es/en | El subtítulo ofrece tres salidas (aceptar, decir que no, ñapa) y el objetivo solo dos (E, clic derecho). La tarjeta no dice ninguna tecla. | En la línea del regateo de la tarjeta, al menos el primer día: "E acepta · clic derecho no · R ñapa". |

No encontré errores de "tú" en español: todo va de "usted" ("Puede aceptar", "siga vendiendo", "Trabaje la bandeja",
"Mantenga clic").

## Como jugador nuevo

**¿La tarjeta de la fila se entiende o estorba?**
- Se entiende la idea al primer vistazo: título dorado, lista numerada, "Más en la fila: 1". Es justo lo que uno
  quiere cuando el globo queda detrás del poste o de la sombrilla. De espaldas a la fila es una salvación.
- Lo que confunde es la primera línea. Leí "Vecina habitual regatea" y después "1. Regateador", y pensé que eran la
  misma persona o que el regateador era otro que también iba a regatear. Tampoco supe por qué pescado era la oferta.
  Eso hay que arreglarlo (A2, A3).
- Estorba un poco por la suma, no por ella sola. En la captura 1 hay cinco cajas de texto a la vez: subtítulo,
  objetivo, estado, controles y fila, más los globos 3D que dicen lo mismo. Las cajas no se montan, pero el ojo no
  sabe dónde ir. Sugiero que, mientras alguien regatea, esa línea vaya en dorado y arriba, y que la tarjeta se achique
  a una línea cuando hay un solo cliente. Está bien que se pueda apagar, y que venga encendida.

**¿Se entiende la pausa?**
- Sí. "Cerrar el día ahora (se guarda lo de hoy)" frente a "Menú principal (se pierde el día de hoy)" dice muy claro
  cuál usar si me tengo que ir. En inglés, "End the day now (today is saved)" y "(today's progress will be lost)"
  también se entienden.
- Lo que no dice es qué pasa con el resto del día: ¿se acaban las ventas?, ¿qué pasa con el pescado que queda? Y no
  pregunta antes de hacerlo. Con una confirmación que lo diga en una frase (A4), queda perfecta.
