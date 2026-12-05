# Jurado de accesibilidad, Fase 25, ronda 2

> **Simulado.** Lo escribió un agente (Claude) en el papel de experto en accesibilidad de juegos. No hizo este trabajo,
> no es el jurado de la ronda 1 y no probó en una Steam Deck. Revisé:
> - las 14 capturas de `docs/beta/medidas/fase25/` (español e inglés, 1280×800, texto al 120 %), una por una;
> - la ronda 1 (`accesibilidad_ronda1.md`) y el "Paso 5" de `docs/fases/FASE_25.md`;
> - para confirmar lo que no se ve en las capturas: `translations/textos.csv`, `ui/pause_menu.gd`,
>   `world/tycoon/plant_station.gd`, `world/tycoon/plant_site.gd` y `tests/capturar_fase25.gd`.
>
> No corrí las pruebas. No cambié nada del repositorio fuera de este archivo.

## 1. Nota

**4 / 5** (ronda 1: 3,5)

Sube medio punto porque ya hay prueba visual de casi todo lo que pide la meta: "No da abasto" en pantalla, la tarjeta en
la pescadería, la flecha de la finca, pedidos de dos pescados y la página de Accesibilidad con la opción nueva. El
regateo ya va aparte, en dorado y con su pescado. No llega a 5 porque el aviso de la estación lenta no dice cuál es ni
qué hacer (y el objetivo dice lo contrario), el inglés de la línea más importante suena raro, la confirmación de cerrar
el día no se ve en ninguna captura y todo sigue hablando de teclado y ratón en una Steam Deck.

## 2. La pregunta de la meta

> "A 1280×800 con el texto al 120 %, en español y en inglés, ¿lo que el jugador tiene que leer para actuar (el pedido
> del cliente, la oferta del regateo, el estado de la máquina o estación que mira) se lee siempre, aunque un poste o la
> cabeza del jugador tapen el letrero 3D? ¿Hay algo cortado o encimado?"

**SÍ, con reparos.**

- **Pedido del cliente: SÍ.** En la calle mirando la fila (`1_fila_mirando`), de espaldas a ella (`2_fila_de_espaldas`)
  y en la pescadería (`3b_pescaderia_fila`), en los dos idiomas, la tarjeta da los pedidos completos, con cantidad
  ("2 × Pargo rojo · entero", "2 × Bocachico · en filete"). En la pescadería es justo donde más falta hace: el letrero
  3D "Pedido: Mojarra roja · en filete" es blanco sobre pared blanca y casi no se lee; la tarjeta sí.
- **Oferta del regateo: SÍ.** "Regateando: Regateador, por Bocachico. Ofrece $7,60; usted pide $9,50" / "Haggling:
  Haggler, for the Bocachico. Offers $7.60; you asked $9.50", en dorado, arriba de la lista, se lee igual de espaldas.
  Ya no se confunde con la fila: quien regatea no aparece numerado. Reparo: no hay captura con **dos** regateando a la
  vez, ni de un regateo dentro de la pescadería; "siempre" está mostrado para el caso típico, no para el peor.
- **Estado de la estación que mira: SÍ, pero incompleto.** `5_finca_no_da_abasto` muestra "No da abasto" / "Can't keep
  up" en la pastilla de abajo, centrada y grande. Pero en el caso de la máquina lista, el código pone "No da abasto" en
  una línea suelta **sin el nombre de la estación** (`plant_station.gd`, línea 55–56) y sin decir qué hacer, y el
  objetivo de arriba dice a la vez "La Enlatadora trabaja sola: … o espere". Se lee; se entiende a medias.
- **Cortado o encimado: NO hay nada cortado ni encimado en la interfaz de juego.** La tarjeta de la fila queda a ~10 px
  de la del pescado y muy lejos de la del objetivo (crece hacia arriba y aún le sobran ~300 px). La página de
  Accesibilidad cabe en los dos idiomas. Lo único "cortado" es el fondo detrás de la pausa (subtítulo y objetivo
  partidos por el borde del panel) porque casi no se oscurece. En inglés el pedido largo se sigue partiendo en mal
  lugar ("2 × Red snapper · / whole"), pero no se corta.

## 3. Problemas de la ronda 1

- **A1 (alta), captura de "No da abasto": ARREGLADO.** `5_finca_no_da_abasto` es/en lo muestra; queda el detalle de
  que falta el nombre de la estación (R3).
- **A2 (media), quién regatea y por cuál pescado: ARREGLADO en lo principal.** Va aparte, en dorado y con el pescado;
  quedan el tipo usado como nombre ("Regateando: Regateador") y "Vecina habitual" dos veces en la lista (R4, R9).
- **A3 (media), "(su precio, $9,50)": ARREGLADO.** Ahora "usted pide $9,50"; en inglés "you asked" queda flojo (R4).
- **A4 (media), cerrar el día sin confirmar: ARREGLADO en el código, NO probado en imagen.** Pide una segunda pulsada
  ("¿Seguro? Pulse otra vez: el día termina ya"), pero ninguna captura la muestra y no tiene tiempo límite (R5).
- **A5 (media), faltaban capturas: ARREGLADO casi todo.** Hay pescadería, flecha, Accesibilidad y pedidos dobles;
  faltan dos regateando a la vez y la confirmación de la pausa (R6).

Bajos de la ronda 1: A6 arreglado en español (tarjeta a 430), sigue en inglés; A11 arreglado solo en la opción ("Show
customer orders on screen"); A7, A8, A9, A10, A12, A13 y A14 siguen igual.

## 4. Problemas que quedan

| # | Gravedad | Captura | Qué está mal | Arreglo concreto |
|---|---|---|---|---|
| R1 | **Media** | Todas | Es para Steam Deck y todo dice teclado y ratón: "E acepta, clic derecho mantiene el precio", "Mantenga clic", "E con la aguja en verde", "WASD". Lo que hay que leer para actuar incluye el botón, y con mando ese botón está mal. No hay ni una captura con mando (ya lo pedía la Fase 22 y A13). | Una captura de `1_fila_mirando` y `5_finca_no_da_abasto` con el mando conectado, comprobando que `{interact}`/`{hold}` muestran los glifos del mando en el objetivo, la pastilla y la caja de controles. Si alguno queda fijo en "E" o "clic", pasarlo por el mismo reemplazo. |
| R2 | **Media** | `5_finca_no_da_abasto` es/en | Mensajes que se contradicen: la pastilla dice "No da abasto" y el objetivo, a la vez, "La Enlatadora trabaja sola: ayúdela… o espere" / "…or just wait". Y "No da abasto" dice el problema, no qué hacer (A10 sigue). | Cuando la estación que se mira no da abasto, la pastilla: "No da abasto: ayúdela con E en verde, o mejórela en el tablero" / "Can't keep up: help with E in the green, or upgrade it at the line board". En el objetivo, si la máquina no da abasto, no ofrecer "o espere"; usar `OBJ_PLANT_SLOW`. |
| R3 | **Media** | `5_finca_no_da_abasto` es/en | En la máquina lista, "No da abasto" sale en una línea suelta **sin el nombre de la estación** (`plant_station.gd`: `"\n" + tr("SIGN_SLOW")`). Si el letrero 3D queda tapado, el jugador no sabe de qué máquina habla; se apoya en el objetivo, que puede estar diciendo otra cosa. | Usar `shown` también ahí: segunda línea "Enlatadora · No da abasto" / "Canning machine · Can't keep up". |
| R4 | **Media** | `1`, `2`, `3` en | La línea clave suena a error en inglés: "Haggling: Haggler, for the Bocachico. Offers $7.60; you asked $9.50". "Haggling: Haggler" parece un texto sin rellenar, "you asked" en pasado no calza (el precio sigue en pie) y se parte entre "Offers" y "$7.60". | "Haggler wants the Bocachico for $7.60 (you're asking $9.50)" o, para cualquier tipo de cliente, "%s is haggling over the %s: offers %s, you're asking %s". Poner espacio que no se parte entre "Offers" y la cifra. |
| R5 | Media | `3_pausa_cerrar_dia` es/en | La confirmación existe pero no se ve en ninguna captura, y es frágil: es el mismo botón, sin tiempo límite y sin mover el foco. Con mando, dos toques rápidos de A (o la tecla repetida) cierran el día igual; y si pulsa una vez, se va a otro botón y vuelve minutos después, el segundo toque cierra sin volver a avisar. | Captura `3_pausa_cerrar_dia_confirmar` es/en. Volver al texto normal si el foco sale del botón o tras 3 s, e ignorar la segunda pulsada si llega antes de 0,4 s. Mejor aún, un diálogo con el foco en "Seguir jugando". |
| R6 | Media | Falta captura | "Siempre" no está mostrado para el peor caso de la tarjeta: dos clientes regateando a la vez, un regateo en la pescadería, y en inglés con nombres largos ("Neighborhood regular: 2 × Red snapper · whole" + "More in line"). | Agregar a `capturar_fase25.gd` esa vista en los dos idiomas, y una prueba que mida que la tarjeta no toca la del objetivo ni la del pescado. |
| R7 | Baja | `1`, `2`, `3` en | El pedido largo se sigue partiendo en mal lugar en inglés: "2 × Red snapper · / whole". En español ya no. | Espacios que no se parten dentro del pedido (U+00A0 alrededor de " · " y entre "2 ×" y el pescado), o sangría para la segunda línea. |
| R8 | Baja | `1`, `2`, `3` es | "Regateando: Regateador, por Bocachico.": falta el artículo y repite la palabra. El FASE_25.md dice "por el Bocachico", la captura no. | "Regateando: el regateador, por el bocachico. Ofrece $7,60; usted pide $9,50". |
| R9 | Baja | `1`, `2` es/en | "Vecina habitual" / "Neighborhood regular" sale en los renglones 1 y 3. Con el regateo aparte ya no engaña, pero cuesta decir "atienda a la vecina" sin saber cuál. | Si se repite el tipo, numerar o variar: "Vecina habitual (otra)" / "Another neighborhood regular", o un nombre de pila. |
| R10 | Baja | `3_pausa_cerrar_dia` es/en | El fondo casi no se oscurece: "y espera con calma", "…ación 2.5 / 5", "…st day · step 5 of 5" se leen cortados por el borde del panel (A8). "Guardar un reporte" / "Save a report" sigue junto a "Cerrar el día ahora (se guarda…)" (A7). | Oscurecer el fondo al 60–70 % u ocultar subtítulo y objetivo con la pausa abierta. "Reportar un error" / "Report a bug". |
| R11 | Baja | `5_finca_no_da_abasto` es/en | "· 19%" no dice qué es. | "avance 19 %" / "19% done". |
| R12 | Baja | `4_finca_flecha_primera_caja` es/en | La flecha se ve bien, pero si queda fuera de la vista no hay nada en pantalla que diga hacia dónde girar (A9). | Triángulo dorado en el borde de la pantalla apuntando a la estación cuando la flecha queda fuera. |
| R13 | Baja | `4_finca` y `5_finca` en, `6_accesibilidad` es/en | Inglés y detalles: "Work the tray at Receiving and weighing" suena a traducción ("Process the tray…"); "(Mantenga clic)" / "(Hold click)" con mayúscula dentro del paréntesis; "Sure? Press again: the day ends now" choca con los otros avisos ("Are you sure? Press again to…"). La opción "Pedidos de la fila en pantalla" / "Show customer orders on screen" no dice que también apaga la oferta del regateo. | "Process the tray at Receiving and weighing (hold click)"; "(mantenga clic)"; "Are you sure? Press again to end the day now." / "¿Está seguro? Pulse otra vez para cerrar el día ya."; opción "Pedidos y regateo de la fila en pantalla" / "Show customer orders and offers on screen". |
| R14 | Baja | `4_finca` es | "Bienvenido a su finca" da por hecho que el jugador es hombre; el resto del juego trata de "usted" sin género. | "Le damos la bienvenida a su finca en Noruega". |
| R15 | Baja | `6_accesibilidad` es/en | Los interruptores apagados son un punto gris sobre azul oscuro: poco contraste. Y la fila encendida se pinta entera de turquesa, que se parece a una fila con foco; con mando no se sabe dónde está el foco. | Borde claro de 2 px en el interruptor apagado y "Sí/No" al lado; marcar el foco con el borde dorado de los botones de la pausa, distinto del relleno de "encendido". |
| R16 | Baja | `1`/`2`/`3` y `4`/`5` | Las dos versiones no son el mismo momento: $15,82 contra $13.84, "Nublado" contra "Sunny" en la pescadería, "Soleado" contra "Cloudy" en la finca (A12). | Fijar semilla, plata y clima en `capturar_fase25.gd`. |
| R17 | Baja | `2`, `3`, `3b` es/en | El subtítulo dice que la señora del sancocho "casi siempre pide postas" / "steaks", y en las dos capturas pide "en filete". Un jugador que lee el subtítulo puede cortar mal. | En la captura, darle un pedido en postas; o revisar que el pedido real siga lo que dice el subtítulo. |

Tuteo: no encontré ningún "tú" en español; todo va de "usted" ("usted pide", "Pulse otra vez", "Trabaje la bandeja",
"ayúdela", "llame al mayorista").

## En resumen

Lo que el jugador tiene que leer para vender (pedido y oferta) ya está resuelto y probado en los dos idiomas, incluso de
espaldas y en la pescadería. Lo que falta está en la finca (el aviso de "No da abasto" sin nombre y sin qué hacer,
contradiciendo al objetivo), en el inglés de la línea del regateo, en mostrar la confirmación de cerrar el día y en
probar la Steam Deck con mando.
