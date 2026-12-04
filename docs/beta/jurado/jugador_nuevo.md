# Jurado simulado · Jugador nuevo (primera hora y comienzo de la finca)

> **Simulado**: lo escribió una IA que hace de jugador nuevo (30 años, juega algo de simuladores en Steam, no es
> experto). No es una persona y no jugó en vivo: miró las capturas y los registros de los robots (que tampoco son
> personas).
> Las capturas están en `scratchpad/revision_visual/<combinación>/<herramienta>/`. Para la finca avanzada cito
> `1280x800_es_100` y `1280x800_en_100` (las de `capturar_empresa` "al 120 %" salieron en realidad al 100 %). El
> comienzo de la finca (oferta, llegada, primera caja, tablero, primer resumen) sale de
> `scratchpad/rev13_cap/deck120_es/` (1280×800, español, 120 %, de esta madrugada), porque `capturar_finca` todavía no
> está en la revisión visual.

## 1. Notas

| Pregunta | Nota | Por qué |
|---|---|---|
| ¿Entiendo qué hacer en la primera hora? | **4 / 5** | Siempre sé el siguiente paso (la tarjeta de arriba a la derecha y la flecha dorada) y vendo en un minuto, pero no entiendo qué sube y baja la reputación ni por qué se me van los clientes, y eso es justo lo que decide si avanzo. |
| ¿Me dan ganas de seguir? | **3 / 5** | El barrio, la primera venta y la promesa de "la carretilla al imperio" me enganchan; pero si soy lento, como casi todo novato, la reputación se me cae, la plata no crece y paso más de una hora sin nada nuevo: ahí cerraría, mucho antes de llegar a la pescadería o a Noruega. |

## 2. Problemas (de lo más grave a lo menos)

| # | Gravedad | Frecuencia | Problema | Dónde (pantalla o captura) | Qué lo arreglaría |
|---|---|---|---|---|---|
| 1 | Alta | a veces (siempre si atiendo a 8 s por pescado o más) | **El pozo de la reputación.** Si soy lento, los clientes se cansan de esperar; cada uno que se va baja la reputación 0,1 y cada venta la sube apenas entre 0,01 y 0,025. Con menos reputación viene menos gente (con 0, la mitad), no junto plata para el cuchillo y todo empeora. El juego nunca me dice por qué baja ni qué hacer: el aviso "se cansó de esperar" sale una sola vez en toda la partida. Robots: la novata (12 s) llega a reputación 0 el día 13 y compra su primera mejora el día 82; los de mando y Steam Deck (8 s) bajan de casi 4 a 1,5 en la plaza y terminan con unos $2.800 sin poder comprar el local de $400 (pide 3,0). | HUD ("Reputación 2.5 / 5", sin flecha ni causa); resumen del día (`1280x800_es_120/capture_screenshots/barrio_resumen.png`: "Reputación: 2.5 → 3.6 de 5", sin motivo); el local ("Necesita reputación 3.0 para comprarlo"). Registros `perfiles_largo/novata_acto1*.md`, `mando_acto1_robot.md`, `deck_acto1_robot.md`. | (a) En el resumen, decir por qué cambió y qué hacer: "Bajó 0,7: 7 clientes se cansaron de esperar. Pruebe: compre menos pescado, compre el cuchillo o vuelva al barrio". (b) Repetir el aviso cuando el problema se repite (como mucho una vez por día). (c) Castigar menos (por ejemplo −0,04 por cliente perdido) o dejar que la reputación se recupere un poco cada noche. (d) Los primeros días, fila de 2 o más paciencia. |
| 2 | Alta | siempre (más largo si soy lento) | **Horas sin nada nuevo.** Pasados los primeros 20 a 30 minutos, el mismo día de 10 minutos se repite sin metas nuevas. Novata: de 0:26 a 1:58 y de 2:09 a 7:37 sin novedad; mando y Deck: tramos de hasta 183 min; simuladores: 146 min; aun el completista, 75 min. Ahí es donde yo cerraría. | Registros `perfiles_largo/*_acto1.md` (tramos de más de 20 min) y `*_acto1_robot.md` (tramos de más de 45 min). | Metas chicas cada 10 a 15 min al principio ("atienda 5 clientes sin que se vaya nadie", "venda un filete", "dé una ñapa"), una primera mejora más barata que se pueda comprar el día 2 aun yendo lento, y clientes y eventos nuevos repartidos en las primeras horas. Mostrar "Lo próximo" con una barra de avance. |
| 3 | Alta | a veces | **Sin plata no hay salida.** Si la plata llega a cero o a negativo, no puedo comprar pescado, no vendo nada y los gastos siguen; el juego no avisa ni ofrece nada. Novata: de −$0,70 a −$7,82 los días 25, 31, 39, 56, 75, 78 y 81, con 0 clientes atendidos. Simuladores, ya con pescadería: −$17 el día 48 y −$2.459 el día 120, con la reputación de 5 a 0. | Mayorista (`capture_screenshots/barrio_menu_mayorista.png`), resumen del día. Registros `perfiles_largo/novata_acto1_robot.md`, `simuladores_acto1*.md`, `hallazgos.md`. | Que el mayorista fíe unos pescados ("le fío 5 mojarras, me paga mañana"); un aviso en el resumen ("No le alcanza para mañana: compre solo 5 de los baratos"); que sueldos y servicios se suspendan sin plata; una misión de rescate. |
| 4 | Media | a veces | **En la plaza me va peor y nadie me avisa.** La "Próxima meta" me lleva a comprar el permiso de la plaza temprano (día 4 a 12); ahí hay más gente y regateo, se me van más clientes y la reputación baja (completista: de 3,73 a 2,40 en 3 días; mando y Deck no se recuperan). Pagué por algo que me empeora y no entiendo por qué. | Resumen del día ("Próxima meta: permiso para Plaza de mercado"), la plaza. Registros `completista_acto1_robot.md`, `mando_acto1_robot.md`. | Al comprar el permiso: "La plaza tiene más gente y más regateo: con herramientas básicas se le pueden ir clientes". Si la reputación baja 3 días seguidos, sugerir volver al barrio. O pedir el cuchillo y el delantal antes de la plaza. |
| 5 | Media | siempre (los primeros días) | **No sé cuál pescado es el que pide el cliente.** Pide "Bocachico · entero" y en la carretilla hay varios pescados sin nombre; la mojarra roja y el pargo rojo se parecen, y el bocachico, el bagre y la cachama también. Tengo que apuntar uno por uno: eso me hace lento y me lleva al problema 1. | `capture_primera_hora/5_dia2_ayuda_recogida.png`, `capture_screenshots/barrio_carretilla.png`. | Los primeros días, resaltar con un borde dorado el pescado que sirve para el pedido (o que la flecha lo señale), o poner etiquetas chiquitas sobre cada pescado de la carretilla. |
| 6 | Media | a veces | **El ladrón (o el inspector) llega el primer día, en plena guía.** La tarjeta dice "Primer día · paso 2 de 5" y debajo "¡Un ladrón se lleva su pescado! Alcáncelo, mírelo y pulse E": creería que atrapar al ladrón es el paso 2. En los robots, el inspector llegó el día 1 a los 10 minutos (novata y completista). | `1280x800_es_120/capture_screenshots/barrio_carretilla.png` (y las demás de la calle). | Nada de ladrón ni inspector hasta terminar la guía del primer día; o esconder el "paso X de 5" cuando un evento ocupa la tarjeta. |
| 7 | Media | siempre (en la demo) | **El final de la demo no cuenta lo de Noruega.** "En el juego completo" habla de la pescadería, Girón y "al final, en Noruega", pero no de la finca ni de la empresa (la mitad del juego). Si juego la demo, no sé que el juego se vuelve una empresa con fábrica: me falta el gancho del "imperio". | `1280x800_es_120/capture_demo/4_fin_de_la_demo.png` (igual en inglés). | Un renglón más: "Múdese a Noruega y levante una empresa: 8 líneas, barcos propios y exportaciones a Japón, España y Estados Unidos". |
| 8 | Media | siempre (en el segundo acto) | **En la finca la plata no tiene puntos de miles.** "$243180.00", "Comprar · $2000000.00 · faltan $1756820.00", "Meta final: un día con $7500000.00 de ganancia": tengo que contar ceros. | `1280x800_es_100/capturar_empresa/04_la_nave.png`, `09_oficina_empresa.png`, `10_oficina_abajo.png`, `12_resumen_empresa.png`. | "$243.180" en español y "$243,180" en inglés; sin centavos en cifras grandes; "7,5 millones" en la meta. |
| 9 | Media | a veces (más adelante en la finca) | **La oficina y el resumen de la finca se vuelven listas larguísimas.** Ocho líneas con cuatro números cada una, subasta, pedidos, mejoras, rutas...; la ganancia del día queda abajo del todo y no sé qué me conviene comprar. Al llegar a la finca es corta y se entiende. | `1280x800_es_100/capturar_empresa/09_oficina_empresa.png`, `10_oficina_abajo.png`, `12_resumen_empresa.png`. | Una caja "Lo próximo" arriba (la meta y la mejor compra), secciones que se abren y se cierran, y la ganancia del día arriba y con color. |
| 10 | Baja | siempre | "Primer día · paso 5 de 5" sale justo con la primera venta y no dice cuál es el paso 5 (terminar el día a las 14:00); pensé que la guía ya había terminado. | `1280x800_es_120/capture_primera_hora/3_primera_venta.png`. | "Paso 5 de 5: siga vendiendo hasta las 14:00", con el reloj resaltado. |
| 11 | Baja | siempre | Desde el minuto 1 veo Reputación, Energía y "Ánimo 40 %" sin explicación; el ánimo bajo parece algo malo y solo se explica cuando tengo casa, horas después. | `capture_primera_hora/1_comienzo.png`; `capture_shop/casa.png` ("Más comodidad = mejor ánimo = más propinas"). | Una frase corta la primera vez (o al pasar el ratón) para cada número; o mostrar el ánimo solo cuando importa (con la casa). |
| 12 | Baja | siempre (el primer día) | El mayorista no me dice cuánto ni qué comprar el primer día: con $33 podría gastarlo todo en pargo rojo y quedarme sin variedad. | `capture_screenshots/barrio_menu_mayorista.png`. | El primer día, una sugerencia ("para hoy: 5 mojarras y 5 bocachicos") o resaltar los baratos. |
| 13 | Baja | a veces | Letreros flotantes que se montan o se salen: los pedidos se cortan por la izquierda de la carretilla y "Tra..." (la caneca) a la derecha; en la pescadería, "Aseador: va a limpiar una mancha", "Teléfono" y "LISTA DE TAREAS" encimados, y un "...stas" cortado arriba a la izquierda. | `capture_screenshots/barrio_carretilla.png`, `capture_primera_hora/3_primera_venta.png`, `1280x800_es_120/capture_shop/tienda_aseador.png` y `tienda_desde_puerta.png`. | Mantener los letreros dentro de la pantalla, apilarlos y, cerca del mostrador, mostrar solo el de quien estoy mirando. |
| 14 | Baja | siempre (si lo abro) | "Cómo jugar" es un muro de texto con muchas secciones; solo lo leería si estoy perdido, y entonces no encuentro lo mío. | `capture_primera_hora/6_como_jugar.png`. | Abrirlo en la sección de lo que estoy haciendo (calle, pescadería, finca), con frases cortas y un dibujito por sección. |
| 15 | Baja | rara (una vez) | La oferta de la finca (la mitad del juego) es un renglón naranja dentro de la lista con barra de "¿Dónde trabajar mañana?"; se puede pasar por alto (la misión "Una nueva vida" sí dice dónde está). | `rev13_cap/deck120_es/12_resumen_oferta_finca.png`. | Una tarjeta aparte, arriba del resumen: "¡Nuevo! Una finca en Noruega". |
| 16 | Baja | rara | Palabras muy colombianas (caneca, icopor, trapero, ñapa) sin explicación para quien no es de allá; y los precios con "$" y centavos ("$4.40/kg") suenan a dólares en Bucaramanga. | `capture_screenshots/barrio_menu_ferreteria.png`, la pizarra de precios (`capture_primera_hora/1_comienzo.png`). | Un glosario corto en "Cómo jugar" (o al pasar el ratón); aclarar que es plata "del juego" o redondear. |

## 3. Lo que me gustó

- El barrio se siente Colombia: colores, letreros ("Peluquería Yuli Estilos", "Miscelánea La 33", el camión "Pescados
  del Magdalena"), la vecina habitual, "¡Gracias, vecino!", la ñapa, el trato de usted.
- Nunca me pierdo al empezar: la tarjeta dice qué hacer, la flecha dorada señala el camión y vendo en un minuto (los
  robots, entre 0,5 y 2,2 min), con confeti y "¡Su primera venta!".
- Los avisos dicen la causa y el remedio ("A ese cliente le pareció caro... baje un poco el precio en la pizarra").
- La ferretería dice qué hace cada mejora ("corta 1.4× más rápido") y para qué ("Mejores herramientas = atender más
  rápido = más clientes y más dinero"); el letrero "SE VENDE $400.00" me da una meta grande desde el día 1.
- El resumen del día planea mañana (clima, meta, misión) y la partida se guarda sola.
- La finca es un giro buenísimo: la primera caja sale en segundos, el tablero dice "se paga con 2 cajas", el resumen
  dice "Lo que más la frenó: Enlatadora" y la ventana de la oferta explica bien qué me llevo y qué se queda.
- Opciones y accesibilidad completas (tamaño del texto, mantener pulsado o un toque, daltonismo, subtítulos); todo se
  lee a 1280×800.

## Anexo A. Pantalla por pantalla

| Pantalla (captura) | Lo que entiendo | Lo que no entiendo / dónde me pierdo | Ganas de seguir o de cerrar |
|---|---|---|---|
| Menú principal (`1280x800_es_120/capture_menus/menu_principal.png`) | "Nueva partida"; "De la carretilla al imperio". | Nada. | Seguir: el subtítulo promete un imperio. |
| Opciones, accesibilidad, teclas (`opciones.png`, `accesibilidad.png`, `cambiar_teclas.png`) | Todo, en español claro; el tamaño del texto y "mantener pulsado" están bien explicados. | "Al bajar la escala, usar: AMD FSR 2" no lo entiendo, pero no lo necesito. | Neutro. |
| Comienzo, día 1 (`capture_primera_hora/1_comienzo.png`) | "Primer día · paso 1 de 5: Vaya al camión blanco del MAYORISTA (dese la vuelta: está cruzando la calle)". Teclas abajo a la izquierda. | ¿Quién soy, por qué vendo pescado? No hay historia ni meta grande. "Ánimo 40 %": ¿estoy triste? | Seguir: sé qué hacer en 5 segundos. |
| Ir al mayorista (`2_flecha_mayorista.png`, `capture_screenshots/barrio_mayorista.png`) | Flecha dorada sobre el camión; "E: comprar". | Nada. | Seguir. |
| Menú del mayorista (`barrio_menu_mayorista.png`) | Precio por kilo, peso, costo aproximado, "Comprar 1 / 5", hielo y limones. | Cuánto y qué comprar con $33; para qué los limones (después entiendo: la ñapa). | Neutro. |
| Pizarra de precios (sin captura; texto: "Verde: precio justo. Amarillo: algo caro. Rojo: muchos clientes no lo pagarán.") | Los colores me dicen si me paso. | Que un precio caro también baja la reputación. | Bien. |
| Atender (`barrio_carretilla.png`, `barrio_clientes.png`) | El globo dice qué quiere ("Mojarra roja · limpio"); en la tabla veo "Escamar 60 %". | Cuál pescado es cuál; muchos globos chiquitos a la vez; los de la izquierda se cortan. | Seguir, aunque me siento lento. |
| Primera venta (`3_primera_venta.png`) | "¡Su primera venta! +$3.25", con confeti. | "Paso 5 de 5" ya, ¿y cuál es? Tengo menos plata que al empezar ($33 → $28.87): es normal, pero se siente raro. | Seguir: me gustó. |
| Le pareció caro (`4_explicacion_caro.png`) | Causa y remedio claros. | Que también baja la reputación (no lo dice). | Seguir. |
| Ladrón en plena guía (`1280x800_es_120/capture_screenshots/barrio_*.png`) | Tengo que alcanzarlo y pulsar E. | ¿Es el paso 2 de la guía? | Me distrae; no me haría cerrar. |
| Ferretería (`barrio_ferreteria.png`, `barrio_menu_ferreteria.png`) | Qué tengo, qué sigue, qué hace y cuánto cuesta. | Nada. | Seguir: quiero el cuchillo. |
| Local "SE VENDE $400" (`barrio_local_en_venta.png`) | Una meta grande y visible. | Que pide reputación 3,0 (me entero al intentarlo). | Seguir. |
| Resumen del día (`barrio_resumen.png`) | Ventas, gastos, ganancia, clientes; "Planear mañana" con clima y meta; se guarda solo. | Por qué subió o bajó la reputación; la lista de zonas con barra se ve apretada. | Seguir si el día fue bueno; si perdí plata y clientes, nadie me dice qué cambiar. |
| Día 2 (`5_dia2_ayuda_recogida.png`) y "Cómo jugar" (`6_como_jugar.png`) | Las teclas se recogen ("F1: ver los controles"); la tarjeta sigue guiando. | "Cómo jugar" es largo. | Seguir. |
| Pescadería y casa (horas después; `capture_shop/*.png`) | La tarjeta sigue diciendo qué hacer ("Cliente en la caja: ... Tome el pescado (vitrina o nevera)"); la casa explica el ánimo; el modo construir es claro. | Letreros encimados cerca del mostrador. | Seguir: se ve el progreso. |
| Fin de la demo (`capture_demo/*.png`) | Lo que logré y lo que trae el juego completo. | No menciona la finca ni la empresa. | Me faltaría el gancho de Noruega. |
| Oferta de la finca (`rev13_cap/deck120_es/12_resumen_oferta_finca.png`, `13_la_finca_en_noruega.png`) | Qué me llevo, qué se queda, que el viaje es de ida, cuánto cuesta. | Que está en un renglón de una lista con barra. | ¡Seguir! "De ida" da un poco de miedo, pero emociona. |
| Llegada a la finca (`rev13_cap/deck120_es/01_llegada.png`, `1280x800_es_100/capturar_empresa/01_lotes_de_las_etapas.png`) | "Trabaje la bandeja en Recepción y pesaje (Mantenga clic)"; letreros "Sin operario". | El cambio de juego (de vender a una fábrica) sorprende; el galpón se ve vacío. | Seguir: es un juego nuevo dentro del juego. |
| Primera caja y tablero (`rev13_cap/deck120_es/03_linea_andando.png`, `09_menu_tablero.png`) | "¡Primera caja vendida! $6.00"; "Hay una mejora que le alcanza en el tablero de la línea: Valor de la caja ($12.00)"; "se paga con 2 cajas". | Nada. | Seguir: comprar y ver crecer engancha. |
| Resumen de la finca, día 1 (`rev13_cap/deck120_es/11_resumen_finca.png`) | Cajas, "Lo que más la frenó: Enlatadora", la siguiente misión. | Nada. | Seguir. |
| La empresa más adelante (`1280x800_es_100/capturar_empresa/*.png`) | Los portones con su precio, la vista desde arriba, la libreta. | La oficina y el resumen son largos; la plata sin puntos de miles. | Me cansaría de leer; no me haría cerrar. |

## Anexo B. ¿El juego me saca de donde se atascan los robots?

| Robot y momento | Qué le pasa | Qué le muestra el juego | ¿Me ayudaría a salir? |
|---|---|---|---|
| Novata, día 1 (primera hora) | En la corrida de la primera hora atiende 4, se le van 7 y a 7 les pareció caro, con 2 atascos de más de 2 min; en la corrida larga termina el día 1 con −$11,89. | Cuatro avisos, una vez cada uno ("caro", "se cansó", "no tiene", "primera venta"), y los conteos en el resumen. | A medias: bajaría precios al ver "Les pareció caro: 7"; nadie me dice que cada cliente perdido baja la reputación ni que compre menos pescado o el cuchillo primero. |
| Novata, días 6 a 81 (horas 1 a 15) | Reputación entre 0 y 0,5; plata entre $0 y $60; primera mejora el día 82; de 2:09 a 7:37 sin nada nuevo. | "Próxima meta: Cuchillo de cocina ($30.00) en la ferretería". Nada sobre la reputación en 0. | No. Cerraría hacia la hora 2. |
| Novata, días 25, 31, 39, 56, 75, 78 y 81 | Plata negativa, sin pescado, 0 clientes atendidos. | Nada; el mayorista no fía. | No. |
| Mando y Steam Deck (8 s), plaza, días 35 a 120 | Reputación 1,2 a 1,9 (bajó de casi 4); plata de $700 a unos $2.800; el local pide 3,0. | "Necesita reputación 3.0 para comprarlo". | No: me dice el requisito, no el cómo, y no sugiere volver al barrio. |
| Simuladores, pescadería, días 48 a 120 | De −$17 a −$2.459, 0 clientes, reputación de 5 a 0. | Nada. | No: tendría que empezar otra partida. |
| Impaciente (deja ir 1 de cada 4 clientes) | La reputación baja; triciclo el día 54. | El aviso "se cansó de esperar", una vez. | Poco. |
| Completista (7 s) | Casa propia el día 52 (9:18 h), algo nuevo cada 9 min; pero en la plaza la reputación cae de 3,73 a 2,40 en 3 días. | Los conteos del resumen. | Sale solo, porque es rápido. |
| Finca (novata, simuladores e impaciente; corridas cortadas en el día 17 de la finca por el reinicio, `perfiles_largo/cortadas/`) | Primera caja a los 6 o 7 s, línea 2 a los 22 o 23 min, 75 compras en la primera hora, nunca más de 5 o 6 min sin comprar; la novata, desde la hora 1:51, 86 min sin nada nuevo. | La tarjeta siempre dice lo siguiente (trabajar la bandeja, la mejora que alcanza, contratar). | Sí: en la primera hora de la finca no me perdería. |

> Ojo: los robots no aprenden. Los "errores de corte" de la novata casi no le pasan a una persona (la tabla solo hace
> los pasos que pide el pedido), pero sus 12 s por pescado sí son los de un novato. Por eso creo que el pozo de la
> reputación es real.

## Anexo C. Lo que miré

- Capturas: `1280x800_en_120` (primera hora, calle, menús, demo, pescadería y `capturar_empresa`, que salió al
  100 %), `1280x800_en_100` (primera hora completa; la calle, el mayorista y la oficina para comparar),
  `1280x800_es_120` (menús, calle y pescadería una por una; primera hora y demo en hojas de contacto),
  `1280x800_es_100/capturar_empresa` (recortes de la oficina, el portón y el resumen) y el comienzo de la finca en
  `rev13_cap/deck120_es/` (01, 03, 09, 11, 12 y 13). No miré `capture_pad` ni `capturar_final` (no son de la primera
  hora ni del comienzo de la finca).
- No conté como problema la plata de prueba de las capturas ($1900, $952, $25000), el letrero "Prueba rápida (F6)"
  (solo sale en el editor) ni el botón "Modo moderador" (solo en versiones de prueba).
- Registros: los seis del primer acto (`perfiles_largo/*_acto1*.md`, el completista ya terminado), los de la primera
  hora (`wt17/docs/beta/perfiles/primera_hora/*.md`) y los del segundo acto cortados por el reinicio
  (`perfiles_largo/cortadas/*_acto2*.md`). Textos de `jurado_wt/translations/textos.csv` (HOWTO_\*, GOAL_\*, HINT_\*,
  SUMMARY_\*) y, para confirmar, el código de los avisos y de la reputación (`autoload/game_state.gd`,
  `world/customer_spawner.gd`, `world/work_site.gd`).
