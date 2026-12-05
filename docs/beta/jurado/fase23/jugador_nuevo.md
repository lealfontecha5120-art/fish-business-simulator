# Jurado simulado · Jugador nuevo (Fase 23, la candidata 1.0.0)

> **Simulado**: lo escribió una IA (Claude) en el papel de un jugador nuevo que nunca ha jugado un simulador de
> negocios largo, que compra el juego por la página de Steam y juega las primeras horas de cada acto. **Nadie jugó**:
> ni una persona ni yo. No hice el trabajo de la candidata. Lo que sigue sale de mirar imágenes, registros de robots
> (que tampoco son personas) y los textos del juego.
>
> **En qué me basé** (todo en la rama `fase-23`):
> - Lo que me prometen: `docs/TIENDA_STEAM.md` y las 10 capturas de `marketing/paquete_steam/capturas/es/` (miradas
>   una por una a 1920×1080).
> - **No hay capturas de la candidata con la primera hora, la pizarra ni la llegada a la finca**: en
>   `docs/beta/medidas/` solo hay informes `.md` (Fases 21 y 23), ningún `.png`. Para el tablero del local y el
>   resumen de la noche miré, solo como referencia de cómo se acomodan los botones, las capturas viejas de la Fase 12
>   (`docs/arte/antes_despues/fase12/G0/interfaz/local_tablero.png` y `barrio_resumen.png`) y confirmé en el código que
>   eso no cambió (`ui/renovation_board_menu.gd`).
> - Registros de los robots: la primera hora de los seis perfiles con la candidata (`docs/beta/perfiles/fase23/`), la
>   primera hora vieja (`primera_hora/`), la novata en los dos actos (`novata_acto1.md`, `novata_acto2.md` de la Fase
>   17 y `fase19/novata_acto1_d340.md`, `fase19/novata_acto2_d340.md`, que son los más nuevos de la novata entera),
>   `fase22/simuladores_40dias_despues.md` y `fase21/sonido_finca_despues.md` (la finca con el jugador de simuladores).
> - Los textos en español de `translations/textos.csv` (GOAL\_, HINT\_, TUTORIAL\_, MISSION\_, OBJ_PLANT\_, FINCA\_,
>   LOCAL\_, RENO\_, ZONE\_, HAGGLE\_, HOWTO\_).
> - Para comparar: `docs/beta/jurado/jugador_nuevo.md` (Fase 17), `docs/beta/jurado/fase21/jugador_nuevo_ronda2.md`,
>   `docs/beta/jurado/fase22/jugador_nuevo_finca_ronda1.md` y `docs/beta/PROBLEMAS.md`.

## 1. Cómo me fue

### Lo que me promete la tienda
La descripción corta me engancha ("de la carretilla a la mayor empresa de pescado del país") y es honesta: lo que no
sale en ninguna imagen va junto en "Y más por descubrir". Las capturas se ven bien y casi todas tienen interfaz, así
que entiendo que voy a trabajar con las manos (la tabla, el cuchillo, "Filetear 83 %") y regatear ("¿Me lo deja en
$1,80?"). Me compro el juego por la 02 (la tabla) y la 09 (las ocho líneas desde arriba): son dos juegos en uno.

Dos cosas me ponen expectativas que el juego no cumple del todo: las etiquetas **Relaxing** y **Cozy** (después
descubro que los clientes se cansan de esperar, hay ladrón, inspector con multas y la reputación baja) y que las
capturas están "limpias": el informe de la Fase 23 (`docs/beta/medidas/fase23/material_tienda.md`) dice que para
sacarlas se escondieron letreros que se montaban, se arregló el ánimo del HUD y se escondió la ayuda de F1. En mi
partida voy a ver los letreros montados (P-41 sigue abierto).

### La primera hora (días 1 a 6 en el barrio)
- **Minuto 0 a 1**: la tarjeta "Primer día · paso 1 de 5" me manda al camión blanco del mayorista ("dese la vuelta: está
  cruzando la calle"), el mayorista me sugiere qué comprar, la pizarra me dice con palabras si un precio es justo o
  caro, el pescado que pide el cliente brilla dorado en la carretilla. Todos los robots venden antes del minuto 1
  (la novata, a los 0,8 min; en la Fase 17 tardaba 2,2). **Aquí no me pierdo.**
- **Minuto 1 a 3**: me llueven avisos. La novata recibe en 2 minutos "¡Su primera venta!", "Ese cliente buscaba un
  pescado que usted no tiene" y "Llegó la señora del sancocho", mientras atiende la fila. Los leería a medias. Se
  pueden releer en "Últimos avisos", pero yo no sabría que existe.
- **Día 2 (minuto 10 a 20)**: me explican la reputación, la energía y el ánimo. Llega el inspector el día 2 (ya no en
  plena guía, bien). Si soy lento como la novata (12 s por pescado), la primera misión ("Primeras ventas", 20
  pescados) se cumple a los 17 minutos.
- **Días 3 a 6 (minuto 20 a 68)**: cada pocos minutos llega un tipo de cliente nuevo con su explicación (el mercado
  de la semana, el regateador, la influenciadora, el exigente). **Ningún robot pasa 20 minutos sin algo nuevo en la
  primera hora.** Pero si soy lento, **la plata no crece**: la novata tiene $78,74 el día 2 y $64,14 el día 5, y en
  toda la hora no compra ni el cuchillo de $30. Los rápidos sí: el cuchillo a los 9 a 30 minutos y la plaza a los
  30 a 42 minutos.
- **El regateo**: la tarjeta de arriba dice "E acepta, clic derecho mantiene el precio" (captura 10). La ñapa, que es
  lo que más vende la página, no está en esa tarjeta: sale abajo, en la ayuda de la mira, y en el aviso del
  regateador.

**Dónde me aburriría**: no en la primera hora. Me preocupa lo que viene después si soy lento (abajo).

### Al pasar a la plaza y al local
- **La plaza**: al llegar, un aviso me dice que hay más gente y regateo y que, si la reputación baja, vuelva al barrio.
  Eso antes no estaba (P-29) y me salva de pagar por algo que me empeora sin saber por qué. La captura 05 se ve viva,
  aunque los letreros de los clientes tapan el de mi puesto ("PESCADERÍ… A").
- **El local**: el letrero "SE VENDE" y la misión "Su propio local" me dan una meta grande. Al entrar (captura 06),
  el tablero "LISTA DE TAREAS" de la pared está **vacío** (un rectángulo naranja); la lista está en el menú que abre E.
  Arreglar (recoger, limpiar, pintar) y luego amoblar en el modo construir se entiende: la lista "Para abrir la
  pescadería" con ✓ y ✗ y el "✓ Cabe" sobre el mueble (captura 08) son muy claros.
- **La trampa del tablero**: al terminar, el tablero me pone en fila "Quedarme el local", **"Vender por $950"**,
  "Empleados", "Terminar el día" y "Cerrar". El objetivo dice "decida si se lo queda o lo vende", como si fueran
  iguales. $950 es mucha plata cuando tengo $200. El botón de vender **sigue ahí con la pescadería abierta**, al lado
  de "Empleados", que es a donde me manda la misión "Primer empleado", y vende con un solo clic, sin preguntar
  (`ui/renovation_board_menu.gd`, `_on_sell`). Si me equivoco, pierdo el local, los muebles y el camino a Noruega
  (que pide una pescadería abierta).
- **Si soy lento**: el registro más nuevo de la novata entera (Fase 19) compra el cuchillo a las 2:16 h, el local a
  las 10:42 h y en 120 días (22:52 h) **no llega a abrir la pescadería**; en el medio hay tramos de 47, 53, 65, 113 y
  234 minutos sin nada nuevo, con misiones de contar ("Quinientos pescados"). La Fase 22 arregló la espiral de la poca
  plata (P-79) y dice que la novata "se vuelve a medir", pero **en la candidata solo se midió la primera hora**; los
  dos actos enteros quedan para la Fase 24. Hoy nadie sabe si un jugador lento llega a Noruega.
- **Un susto con Noruega**: en el resumen de la noche, la zona del primer acto dice **"Noruega: puerto de Bergvik ·
  Fin del juego: salmón, bacalao y caballa"**. Leo "Fin del juego" y pienso que ahí se acaba, pero la página me
  prometió un acto entero en Noruega, y después la finca también es "en Noruega". Son dos Noruegas y la primera dice
  que es el final.

### Al llegar a Noruega (la finca)
- **La oferta**: tarjeta propia arriba del resumen (antes era un renglón en una lista con barra). La ventana dice qué
  me llevo, qué se queda (la pescadería con un encargado que me manda plata cada noche) y que el viaje es de ida; la
  confirmo dos veces. Sé lo que compro.
- **La llegada**: "Bienvenido a su finca en Noruega. La banda vieja todavía funciona: llegó la primera bandeja de
  caballa." y luego "Trabaje la bandeja en Recepción y pesaje (Mantenga clic)". Los robots sacan la primera caja a
  los 6 o 7 segundos. Después los objetivos me llevan de la mano: la máquina ("ayúdela con E cuando la aguja esté en
  verde, o espere"), la caja al cuarto frío, "Hay una mejora que le alcanza en el tablero de la línea", contratar un
  operario, abrir la línea 2 (a los 22 o 23 minutos). **Aquí tampoco me pierdo.**
- **Lo que me frena**: la palabra "finca" para una fábrica (en Colombia una finca es una granja; la ventana sí
  explica "un galpón viejo y una banda"); el letrero naranja **"No da abasto"** con un reloj sale desde el primer minuto
  sobre la máquina y parece que algo se dañó (el jurado de la Fase 22 lo dijo y no se cambió); en el HUD de la noche
  polar (captura 03) el clima "Despejado" lleva la misma estrella que en Colombia significaba reputación.
- **Después de la primera hora de la finca**: la novata tiene tramos de 20 a 40 minutos entre misión y misión, y al
  final del acto de 116 y 166 minutos sin nada nuevo. La meta final dice "un día con la ganancia que dice la oficina",
  sin el número.

## 2. Notas

| Pregunta | Nota | Por qué |
|---|---|---|
| ¿Entiendo qué hacer en la primera hora? | **4 / 5** | La guía de 5 pasos, el mayorista que sugiere, la pizarra con palabras y el pescado dorado hacen que nunca me pierda; vendo antes del minuto 1. Pierdo un punto porque en los primeros minutos salen 3 avisos juntos mientras atiendo, la tarjeta del regateo no dice cómo dar la ñapa y los letreros que flotan todavía se montan. |
| ¿Me dan ganas de seguir jugando? | **3 / 5** | La primera hora es mejor que en la Fase 17: algo nuevo cada pocos minutos y ningún tramo de 20 minutos sin nada. Pero si soy lento la plata se queda en $65 a $78 cinco días, no compro nada en la primera hora, y la última medición de la novata entera no llega a abrir la pescadería en 22 horas. La promesa de Noruega me tira, pero no sé si llego. Si fuera rápido, le pondría 4. |
| ¿Entiendo qué hacer al llegar a la finca? | **4 / 5** | La oferta, la ventana de compra y la cadena de objetivos son de lo mejor del juego: primera caja en segundos y siempre una frase con lo que sigue. Pierdo un punto por el "No da abasto" naranja del primer minuto, la palabra "finca" para una fábrica y porque no hay ni una captura de la candidata de esa llegada para confirmarlo (me baso en los textos y los robots). |

## 3. Hallazgos (de lo más grave a lo menos)

"¿En PROBLEMAS.md?" dice si ya estaba en `docs/beta/PROBLEMAS.md` (o en un jurado anterior).

| # | Gravedad | Qué | Dónde | Por qué importa | Arreglo pequeño propuesto | ¿En PROBLEMAS.md? |
|---|---|---|---|---|---|---|
| 1 | **Alta** | **El jugador lento no progresa y nadie lo midió en la candidata.** Primera hora: la novata no compra nada y su plata va de $78,74 (día 2) a $64,14 (día 5). Fase 19: cuchillo a las 2:16 h, local a las 10:42 h, nunca abre la pescadería en 22:52 h, tramos de 47 a 455 min sin nada nuevo. `docs/IDEAS_DESPUES.md`: lo que vende "deja de −$4 a $0 por día". | `docs/beta/perfiles/fase23/primera_hora_novata.md`, `fase19/novata_acto1_d340.md`; `docs/fases/FASE_23.md` (los dos actos quedan para la Fase 24) | La página dice "más de 20 horas" y "un acto entero en Noruega". Un novato como yo es justo el que se queda en el barrio sin ganar plata, y ahí cierra el juego y deja una mala reseña. | (a) Medir la novata en los dos actos (Fase 24) **antes** de publicar. (b) En el resumen, si las ventas no dejan ganancia 2 días seguidos, decirlo con la causa: "Sus ventas de hoy dejaron $0: el pescado le costó casi lo que cobró. Suba el precio de X o compre menos". (c) Si sigue igual, la opción "Ritmo tranquilo" de `IDEAS_DESPUES.md`. | **Sí**, en parte: P-02 ("queda: la novata no ahorra") y P-79 ("la novata se vuelve a medir"); el resultado no está |
| 2 | **Alta** (frecuencia rara) | **Se puede vender la pescadería con un clic, sin confirmar.** El botón "Vender por $950" está al lado de "Empleados" en el tablero, también con la pescadería abierta y amoblada; el objetivo presenta quedárselo o venderlo como iguales. | `ui/renovation_board_menu.gd` (`_sell.visible = p.completed and p.owned`, `_on_sell` sin pregunta); `GOAL_RENO_COMPLETE`; captura vieja `fase12/G0/interfaz/local_tablero.png` | Un clic equivocado (o la tentación de $950 con $200 en el bolsillo) borra horas de trabajo, los muebles y el camino a Noruega (`FINCA_NEEDS_SHOP`). La compra de la finca sí pide confirmar dos veces; esto no. | Pedir confirmación como en la finca ("¿Seguro? Pierde el local, sus muebles y sus empleados. Para ir a Noruega necesita una pescadería abierta") y esconder "Vender" cuando el local ya tiene muebles. En el objetivo: "Quédeselo para abrir su pescadería (o véndalo para ganar plata rápida)". | **No** (D-035 eligió los dos caminos; nadie miró la falta de confirmación) |
| 3 | Media | **"Fin del juego" en la zona de Noruega del primer acto**, y dos Noruegas distintas (el puerto de Bergvik para vender y la finca del segundo acto). | `ZONE_NORWAY_DESC` en el resumen de la noche ("¿Dónde trabajar mañana?"); `MISSION_NORWAY`, `MISSION_FINCA` | Leo "Fin del juego" y creo que el juego se acaba ahí; contradice la página y quita las ganas de ahorrar para eso. | "Puerto de Bergvik: salmón, bacalao y caballa. Hace frío (el pescado dura más) y todo es más caro." Y en la finca, una línea que lo una: "Su primera venta en Noruega fue en Bergvik; ahora, su propia planta". | **No** |
| 4 | Media | **Las capturas de la tienda están más limpias que el juego.** Para sacarlas se escondieron letreros que se montaban, se arregló el ánimo y se escondió la ayuda de F1; en el juego los letreros siguen montándose (en la 05 aún se ve "PESCADERÍ… A"). Y no hay capturas de la candidata de la primera hora ni de la llegada a la finca para revisar. | `docs/beta/medidas/fase23/material_tienda.md` ("Lo que se encontró y se arregló"); captura 05; `docs/beta/medidas/` sin `.png` | Quien compra por las capturas nota la diferencia en el primer minuto ("las imágenes no son del juego"). | Arreglar en el juego lo que la herramienta escondió en la carretilla y la plaza (P-41: que los letreros de los clientes no tapen el del puesto). Y sacar con la candidata, sin arreglos de herramienta, la primera venta, la pizarra y la llegada a la finca para el jurado. | **Sí**, P-41 ("Queda (Fase 23)"); lo de las capturas, en el informe de la Fase 23 ("va a la Fase 27") |
| 5 | Media | **Tres avisos juntos en los primeros 2 minutos**, con la fila llena: primera venta, "no tiene ese pescado" y la señora del sancocho (los seis robots, del minuto 0:00 al 0:02); otra vez tres seguidos entre 0:23 y 0:27 con la novata. | `docs/beta/perfiles/fase23/*.md` ("Avisos importantes del juego"); `ui/hud.gd` | El novato lee a medias justo lo que lo ayudaría; no sabe que se pueden releer en "Últimos avisos". | Guardar las explicaciones nuevas hasta que la fila quede vacía o haya pasado 1 minuto desde la anterior; la primera vez que salga un aviso, decir "(Puede releerlo en la pausa: Últimos avisos)". | **Sí**, P-73 ("queda: sacar las explicaciones con la fila vacía") |
| 6 | Media | **"No da abasto" naranja con reloj desde el primer minuto de la finca.** | `world/tycoon/plant_line_view.gd` (`_update_signs`, sin espera); jurado de la Fase 22, fila 3 | Lo primero que veo en una fábrica nueva es una alarma: creo que algo se dañó o que lo hice mal. | No mostrar el letrero hasta la primera caja vendida o el primer operario; mientras tanto, el objetivo ya me dice qué hacer. | **No** como fila (la Fase 22 solo cambió el "+10 %") |
| 7 | Media | **Etiquetas "Relaxing" y "Cozy"** para un juego con clientes que se van, ladrón, inspector con multas y reputación que baja. | `docs/TIENDA_STEAM.md` (etiquetas) | Quien compra por "Cozy" se estresa con la fila y se siente engañado; es una queja típica en las reseñas. | Quitar "Cozy" (o ponerla más abajo) y agregar "Time Management"; dejar "Relaxing" solo si hay "Ritmo tranquilo". | **No** |
| 8 | Media | **Tramos largos al final del segundo acto si soy lento**: la novata, 116 min (de 9:20 a 11:16) y 166 min al final. | `fase19/novata_acto2_d340.md` | Ya invertí 20 horas; me aburro justo antes del final. | Medir de nuevo con la candidata (Fase 24); una misión de cajas entre la exportadora y las rutas. | **Sí**, P-12 ("queda: tramos de unas 2 h") |
| 9 | Baja | **La tarjeta del regateo no dice cómo dar la ñapa**: "E acepta, clic derecho mantiene el precio". | `GOAL_HAGGLE`; captura 10 | La ñapa es el gancho de la página y la pide la misión "Con ñapa"; si no miro justo al cliente, no veo la tecla. | "E acepta, clic derecho mantiene el precio, R da la ñapa" (con `{offer_extra}`). | **No** |
| 10 | Baja | **El tablero "LISTA DE TAREAS" del local está en blanco** (captura 06), y en la pescadería abierta el mismo tablero sigue llamándose "LISTA DE TAREAS" aunque muestra "DOMICILIOS" (07). | `RENO_BOARD_LABEL`; capturas 06 y 07 | Espero ver las tareas escritas en la pared; si no las veo, no sé qué es. | Escribir en el tablero las 3 tareas que faltan con su avance; en la pescadería, cambiar el título a "TABLERO" o "PEDIDOS". | **No** (P-26 cambió los nombres solo en inglés) |
| 11 | Baja | **Tres palabras para lo mismo**: reputación (HUD), estrellas ("Llegue a 3 estrellas de reputación", "Cinco estrellas") y fama (la página: "Gane fama", "3,5 estrellas de fama"). También "Girón (casco colonial)" en el mapa y "Girón (centro histórico)" en el resumen. | `MISSION_REPUTATION_3_DESC`, `ACH_FIVE_STARS`, `TIENDA_STEAM.md`; `MAP_AREA_GIRON`, `ZONE_GIRON` | El novato cree que son cosas distintas. | "Reputación" en todo (con la estrella del HUD) y un solo nombre para Girón. | **No** |
| 12 | Baja | En el HUD de la finca, el clima "Despejado" lleva una **estrella**, la misma que en Colombia es la reputación. | Captura 03 | Por un segundo creo que tengo reputación en la finca. | Una luna para el cielo despejado de noche. | **No** |
| 13 | Baja | **"La finca"** para una fábrica de pescado. | HUD ("La finca"), `FINCA_*`, `PLANT_WELCOME` | En Colombia una finca es una granja; espero vacas. La ventana de la oferta lo aclara. | Una vez, al llegar: "Su finca: una planta de pescado vieja a orillas del fiordo". | **Sí**, P-80 ("se deja: es el nombre del lugar", D-265) |
| 14 | Baja | **La meta final no dice el número**: "llegue a la meta final: un día con la ganancia que dice la oficina". | `MISSION_PLANT_FINAL_DESC` | Para la meta más importante tengo que ir a buscar el número a la oficina. | Poner la cifra en la misión ("un día con $X de ganancia") o "(la oficina dice cuánto)" en la tarjeta de "Lo próximo". | **No** |

## 4. Qué mejoró frente a las opiniones anteriores

Frente a la Fase 17 (`docs/beta/jurado/jugador_nuevo.md`, notas 4 y 3) y la Fase 22
(`fase22/jugador_nuevo_finca_ronda1.md`, la finca 4 de 5):

- **El pozo de la reputación ya no existe** (P-01, mi problema 1 de la Fase 17): en la primera hora ningún perfil
  se hunde; la reputación llega a 4,8 en las capturas y los robots rápidos sacan "Cinco estrellas" el día 5 o 6.
- **Ya no hay plata negativa sin salida** (P-07, P-79): los cobros no bajan de $0 y llega el préstamo del vecino.
- **El resumen dice por qué bajó la reputación y qué hacer** (P-08, `SUMMARY_REP_HOW`), y el día 2 explica la
  reputación, la energía y el ánimo (P-38).
- **El pescado que pide el cliente brilla dorado** y late (P-11, P-75): ya no apunto pescado por pescado.
- **Nada de ladrón ni inspector el día 1** (P-28): en los registros, el primero llega el día 2.
- **"Paso 5 de 5: siga vendiendo hasta las 14:00"** (P-37) y **el mayorista sugiere qué comprar el primer día**
  (P-39).
- **La primera hora tiene ritmo**: 13 a 22 cosas nuevas por perfil y **ningún tramo de 20 minutos sin nada** en los
  seis (en la Fase 17, la novata pasaba de 0:26 a 1:58 sin novedad). La primera venta de la novata baja de 2,2 a
  0,8 minutos.
- **La plaza avisa** que va a ser más difícil y sugiere volver al barrio (P-29).
- **La plata se lee**: "$267.071" y "$298.124" con puntos de miles (P-20); antes contaba ceros en "$243180.00".
- **La oferta de la finca es una tarjeta propia** (P-62) y el fin de la demo ya nombra el segundo acto (P-15).
- **Las palabras de Colombia** tienen su explicación en "Cómo jugar" (P-63), y la página dice que los precios van en
  dólares (P-48).
- **En la finca**: "cajas para pagarlo: 2" ya no parece un precio en cajas (P-80), el "+10 %" de la máquina dice de
  qué es, y las dos contradicciones que vi en la Fase 22 (la misión de contratar con 4 operarios y la remesa que no
  llegaba) eran de la herramienta de capturas, no del juego.
- **La página de Steam** ya no promete lo que no se ve, y las capturas tienen interfaz, manos y decisiones (P-18,
  P-19): me dicen de verdad a qué voy a jugar.

Lo que **sigue igual** desde la Fase 17: los letreros que flotan y se montan (P-41), los avisos que llegan juntos al
principio (P-73) y el gran hueco de evidencia: **cómo le va a un jugador lento después de la primera hora**, que
ahora depende de la medición de la Fase 24.
