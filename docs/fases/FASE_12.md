# Fase 12: calidad para el Acceso Anticipado

**Estado**: ✅ terminada (Pasos 0 a 11). Nada se publicó ni se subió a Steam; lo que falta necesita su PC, su cuenta de Steam o personas (ver "Paso 11: cierre").
**Rama**: `fase-12` (sale de `fase-11`, aprobada por el equipo). No se une a `main`, `fase-10` ni `fase-11`.
**Objetivo**: subir la calidad del juego hasta dejarlo listo para salir en **Acceso Anticipado** en Steam (sin publicar nada).
**Decisiones**: `docs/DECISIONES.md`, desde D-171, con las alternativas de cada una.

## Reglas de la fase
- Prioridades al decidir: 1) cero cierres inesperados y cero partidas perdidas o dañadas; 2) que un jugador nuevo entienda y se divierta en la primera hora; 3) coherencia con `docs/GDD.md` y `docs/ESTILO.md`; 4) 60 FPS en calidad Media a 1080p en una GTX 1050; 5) la solución más pequeña.
- Cada paso cierra con: pruebas automáticas en verde (y pruebas nuevas para lo nuevo), la plaza llena dentro del límite de la Fase 11 (450 llamadas de dibujo) con los FPS medidos, un commit por paso y este archivo al día.
- Revisión de cada paso: jugar con el robot, capturas y registros; luego un subagente que no hizo el trabajo busca errores, regresiones, textos sin traducir o ilegibles, partidas viejas que no cargan y caídas de rendimiento. Se corrige y se repite (hasta 3 rondas); si algo queda peor, se vuelve atrás con git.
- Cambios de jugabilidad solo si mejoran claridad, comodidad o diversión, anotados en `docs/DECISIONES.md`. Números de balance solo en el Paso 5 y en `data/`.
- Todo texto nuevo en `translations/textos.csv`, en español y en inglés. Licencias solo CC0, CC-BY u OFL, en `docs/CREDITOS.md` antes de usarlas.
- No se hace: unir ramas, publicar o subir algo a Steam, usar assets de pago o con otras licencias, romper partidas de versiones anteriores (si cambia el formato, se migra), enviar datos de los jugadores a internet.

## Cómo se mide
- **Pruebas**: `godot --headless --path . res://tests/test_runner.tscn` (una batería a la vez: dos baterías en paralelo en copias del proyecto comparten la carpeta del usuario y se pisan los archivos de prueba).
- **Rendimiento**: `tools/arte/medir.sh` (la misma medición de la Fase 11: plaza "calle" y "llena", barrio; Forward+ y OpenGL; Media y Baja). Los FPS de verdad se miden en el PC del jugador con la Prueba de rendimiento (desde G1; antes con F3, `docs/arte/medir_fps.md`).
- **Partida completa con el robot** (nuevo, `tests/bot_campaign.tscn`): juega desde la carretilla hasta la casa en las escenas de verdad, día por día, como un jugador normal (4 s por pescado), y escribe `docs/balance/PARTIDA_ROBOT.md` con el día y el dinero de cada etapa y dónde se atasca. Corre con el tiempo del juego acelerado ×4 (el robot y los clientes hacen lo mismo; solo termina antes):
  `godot --headless --fixed-fps 60 --path . res://tests/bot_campaign.tscn -- 150 4.0 12 res://docs/balance/PARTIDA_ROBOT.md 4`
- **Prueba de estrés** (Paso 1, D-179): el mismo robot con `estres` sigue después de la casa rotando por todos los lugares, cada noche guarda la partida, la abre en un juego "nuevo", compara que quedó igual y arma la escena de cero, y anota memoria, objetos, nodos, nodos huérfanos y tiempo por cuadro de cada día (con `seguir`, solo sigue después de la casa):
  `godot --headless --fixed-fps 60 --path . res://tests/bot_campaign.tscn -- 60 4.0 7 user://estres.md 4 estres [plata inicial]`
- **Primer día de un jugador nuevo** (Paso 2, `tests/bot_primera_hora.tscn`): tarda en orientarse, en encontrar al mayorista y en leer los menús, y atiende más despacio; anota cuándo llega el primer cliente y la primera venta, los objetivos y los avisos. Con `errores` se equivoca a propósito (precio al doble, sin hielo, deja ir al primer cliente):
  `godot --headless --fixed-fps 60 --path . res://tests/bot_primera_hora.tscn -- [semilla] [errores]`
- **Pantalla de la Steam Deck**: las herramientas de captura aceptan `captura_interfaz=1.2` (texto al 120 %) y `captura_idioma=en`; la prueba automática de la Fase 12 abre todos los menús a 1280×800 con el texto al 120 % y revisa que quepan.

## Paso 0: preparar ✅

### Línea base (el mismo código con el que cerró la Fase 11)
- **Pruebas automáticas**: 2083 OK, 0 fallos (54 s). En el registro solo quedan los avisos esperados: los de las pruebas que dañan una partida a propósito para ver que se recupera de la copia.
- **Rendimiento** (medido al cerrar la Fase 11 sobre este mismo código, `tools/arte/medir.sh`; llamadas de dibujo, con las de sombras entre paréntesis):

| Escena | Forward+ Media | Forward+ Baja | OpenGL Media |
|---|---|---|---|
| Plaza, calle | 259 (116) | 182 (39) | 263 |
| Plaza llena | **310** (155) de 450 | — | 314 |
| Barrio, calle | 253 (116) | 175 (38) | 258 |

  Los FPS del servidor (2 a 5, sin tarjeta de video) solo sirven para comparar entre pasos; los de verdad se miden en el PC del jugador con F3 (`docs/arte/medir_fps.md`).

### Partida completa con el robot (D-171)
`tests/bot_campaign.tscn` jugó en las escenas de verdad, día por día, desde la carretilla hasta la casa (informe completo en `docs/balance/PARTIDA_ROBOT.md`). Se compara con la simulación de la economía de la Fase 10 (`docs/balance/PARTIDA_COMPLETA.md`, mediana de 40 partidas con 7 s por pescado; el robot atiende con 4 s):

| Etapa | Robot: día | Horas de juego | Dinero ese día | Simulación de la Fase 10: día |
|---|---|---|---|---|
| Primera mejora | 1 | 0,2 | $53.54 | — |
| Permiso de la plaza | 11 | 2,0 | $87.07 | 12 |
| Triciclo | 21 | 3,9 | $85.07 | — |
| Compra del local | 43 | 7,9 | $260.96 | 31 |
| Local renovado | 44 | 8,1 | $285.96 | 33 |
| Pescadería abierta | 48 | 8,8 | $14.49 | 45 |
| Casa propia | **76** | **13,9** | $103.53 | 83 |

- **Dónde se atasca**: en ninguna parte se bloquea; se demora esperando plata para el triciclo (días 7 a 21) y para el local (días 27 a 43). No es un bloqueo: el robot compra cada mejora apenas le alcanza (17 compras, casi 2.400 dólares hasta el día 36) y el local tiene que esperar. Es tema del Paso 5 (ritmo y balance).
- **Lo que encontró**: desde el día 58, en la pescadería, el registro se llenó con 1.348 errores "Trying to cast a freed object" del contorno dorado de la Fase 11 (al quitarlo se interrumpía si una de sus piezas ya no existía, y el borde podía quedarse pegado). Se corrige en el Paso 1.
- **Arreglos del propio robot** antes de medir (no eran del juego): quitaba la escena vieja después de poner la nueva (al salir, la vieja apagaba el día que la nueva había empezado: se quedaba quieto en la plaza); solo hacía los arreglos de mantener clic (no pintaba ni hacía los de minijuego: el local nunca quedaba listo); "botaba" el pescado dañado devolviéndolo a la carretilla y no compraba lo que pedían los clientes (con pescado viejo de otros días no vendía nada). Así juega como un jugador normal y lo que mide es del juego.
- La corrida tarda unos 20 minutos (76 días a ×4, sin ventana).

### Problemas conocidos al empezar la fase
**Registro (log)**
- La batería completa de pruebas solo deja los avisos esperados (los de las pruebas de partidas dañadas que se recuperan de la copia). Al abrir el juego, el único aviso es el del audio en el servidor (no tiene tarjeta de sonido).
- Correr dos baterías de pruebas a la vez en copias del proyecto hace fallar la de los logros: comparten la carpeta del usuario. (Solo afecta a quien prueba; se corre una a la vez.)

**Código provisional**
- La fuga de la tubería y el tablero eléctrico del local abandonado son cajas (`world/renovation/reno_object.gd`).
- El domiciliario espera junto a la canasta sin moto (`world/shop/delivery_desk.gd`).

**Pendientes de la Fase 11 (arte, bajos)**
- Contorno de piezas lejos del centro de su malla (el palo de la sombrilla); viento que mueve copas y toldos enteros; partículas lejanas que se siguen simulando; el pescado del regateo a la altura de la cadera; botes casi quietos; siluetas de ciudad algo claras de noche; bloques de la zona de pruebas al fondo de la calle del barrio; modo construir con su barra de lado a lado.
- Packs de Kenney y Quaternius que no se pudieron bajar (lista en `docs/fases/FASE_11.md`).

**Pendientes del equipo (Fases 10 y 11)**
- Medir los FPS en el PC mínimo (F3) y en una Steam Deck.
- Steamworks: cuenta, App ID, página, logros y nube (no se publica nada desde aquí).
- Pruebas con jugadores externos.

**Pendientes bajos de la revisión de confirmación del Paso 6 de la Fase 11**
- Algunos anillos de lluvia pueden quedar en el aire si el jugador está en la calzada a 1–2 m del andén; falta una captura del aseador trapeando; la mano izquierda no va en el palo del trapero.

### Pendiente
- Nada del Paso 0.

## Paso 1: estabilidad y guardado seguro ✅

### Qué se hizo
- **Guardado seguro** (`systems/save_game.gd`, D-172): la partida se escribe en un temporal que se vuelve a leer antes de reemplazar a la anterior (que pasa a ser la copia de respaldo). Al abrir se usa el temporal si está entero y es más nuevo (el juego se cerró justo antes de reemplazar la partida); si no, la partida; si no, la copia; y si ninguna está entera, se rescata lo que se pueda. Una partida dañada no se borra ni se sobrescribe: se aparta en `partidas_danadas`. Si la partida es de una versión más nueva del juego, se abre igual y antes de sobrescribirla se guarda una copia con su versión en el nombre.
- **Versión del formato y migración**: `SaveGame.migrate()` pasa cualquier partida vieja al formato de hoy (cada cambio de formato agrega ahí su paso); las partidas sin versión (Fases 4 a 6) siguen abriendo.
- **Logros seguros** (D-173): se guardan igual (temporal comprobado y reemplazo); si el archivo está dañado se usa el temporal, y si no sirve se aparta en vez de sobrescribirlo.
- **Avisos al jugador** (D-174): al empezar el día dice si se abrió la copia de respaldo porque la partida estaba dañada, si se rescató una partida con datos dañados, o si no se pudo guardar (sigue guardado el día anterior y se intenta otra vez esa noche). En la pausa, "Salir del juego (se pierde el día de hoy)" como ya decía "Menú principal" (D-175).
- **Números imposibles** (infinito o NaN, D-176): no entran al dinero ni a la reputación; si igual llegan, al guardar se escriben como un número (antes quedaban vacíos y la partida no volvía a abrir) y al abrir uno vacío vuelve al de partida nueva.
- **Errores del registro corregidos**:
  - el contorno dorado (Fase 11) fallaba al quitarse si una de sus piezas ya no existía (pescado de la vitrina vendido mientras se miraba): 1.348 errores en la partida del robot, y el borde podía quedarse pegado. Ahora salta esas piezas (prueba nueva);
  - pasar el foco a un botón un instante después de abrir un menú daba error si en ese tiempo se cerraba el menú o cambiaba la escena: una sola función segura (`UIStyle.focus_later`) en todos los menús.
- **Fuga de memoria** (D-177): el caché de formas de las mallas crecía todo el día (cada pescado tiene medidas al azar y sus cortes y espinas son cajitas de esas medidas): casi 1 MB por día, +45 MB en 60 días. Ahora tiene tope.
- **Nada cortado en la Steam Deck** (D-178): con 1280×800 y el texto al 120 % (así arranca el juego en la Deck) el tablero del local terminado se salía por los lados, la ferretería escondía "Cerrar" (sobre todo desde la segunda semana) y el resumen del día no cabía en días con noticias, temporada o muchas cifras. Ahora el panel de cada menú nunca pide más ancho del que se ve; el tablero pide 1.830 solo con sus cinco botones (que pasan a dos filas si no caben); la ferretería usa lo más ancho que cabe, lleva lo que falta para comprar en el botón ("Rep. 3.5") y el mensaje junto al dinero; y el resumen achica la lista de lugares (y si hace falta, la letra de las cifras) para caber.
- **Versión 0.12.0** (D-180).
- **Partidas de la Fase 10 reales**: además de las 5 hechas a mano, dos que jugó el robot de la Fase 10 (calle con pescado en la carretilla y pescadería con ayudante, domiciliario y pescado en las vitrinas).
- **Robot**: modo de estrés (D-179) y `seguir`; además rearma la escena como el juego al pasar del local en renovación a la pescadería abierta (antes la pescadería quedaba sin clientes en esa corrida; la partida de referencia del Paso 0 no pasó por ahí: llegó a la pescadería desde la plaza).

### Pruebas nuevas (`tests/fase12_tests.gd`)
- Guardar deja la partida y su copia y no deja el temporal; la partida lleva la versión del formato.
- Partida dañada → se abre el temporal (sin aviso: es la más reciente); partida y temporal dañados → la copia, y se le avisa al jugador; temporal entero y más nuevo que la partida → el temporal.
- Una partida de un juego más nuevo abre igual y se aparta una copia antes de sobrescribirla.
- Una partida dañada se aparta (no se borra) al reemplazarla, al borrarla y al guardar encima.
- Dinero, reputación, energía y ánimo infinitos, NaN o vacíos vuelven a valores normales; ganar, cobrar o cambiar la reputación con un número imposible no los daña; **pasando por el archivo**: con la plata en NaN se guarda un número y la partida abre; si el archivo ya tiene la plata vacía, abre la copia; si tampoco la copia sirve, se rescata la partida y se avisa.
- Cambiar de ranura olvida que la anterior era de un juego más nuevo; borrar una ranura borra sus copias; los logros del archivo y del temporal se juntan.
- Los logros se guardan sin dejar temporal, se recuperan del temporal y un archivo dañado se aparta.
- El contorno se quita bien aunque una de sus piezas ya no exista (sin el arreglo, la prueba falla).
- **Las 7 partidas guardadas con el código de la Fase 10** (`tests/datos/partidas_fase10`: día 1, plaza en el día 12, local a medio renovar, pescadería con casa, Noruega, calle con pescado y pescadería con empleados) abren con su día, su plata y su lugar, y el día empieza en su escena.
- Guardar y abrir deja todo igual en las 5 zonas, el local en renovación, la pescadería y la casa (la hora no se guarda: el juego guarda al empezar el día).
- A 1280×800 con el texto al 120 % caben el resumen (también con el plan más largo: viernes, temporada, lluvia y dos noticias), la ferretería (también con mejoras de nivel 2), el mapa, el mayorista, los precios, la compra de un local, la pausa y sus páginas (opciones, cómo jugar, misiones, cuentas), el tablero (en renovación y terminado) y los empleados del local, el menú principal, las ranuras, las opciones y los créditos.

Pruebas completas: 2132 OK, 0 fallos; el registro solo tiene los avisos esperados de las pruebas que dañan partidas o meten números imposibles a propósito.

### Prueba de estrés (D-179)
| Corrida | Días | Guardar y abrir | Errores en el registro | Objetos y nodos | Huérfanos | Memoria | ms por cuadro (sin ventana) |
|---|---|---|---|---|---|---|---|
| Semilla 7, desde cero | 60 (barrio, plaza, local, pescadería, Girón) | 60 de 60 iguales | 0 | estables | 0 | 117 → 183 MB (fuga) | 1,1–3,0 |
| Semilla 21, con $3.000 | 60 (las 4 zonas de Colombia, local, pescadería y casa) | 60 de 60 iguales | 0 | estables | 0 | 116 → 177 MB (fuga) | 1,0–2,9 |
| Semilla 7 con el arreglo | 60 | 60 de 60 iguales | 0 | estables | 0 | sube hasta 157 MB y vuelve a ~127 MB al vaciarse el caché; termina en 132 MB: acotada | 1,1–3,0 |
| Semilla 21 con el arreglo (la corrió el revisor) | 60 | 60 de 60 iguales | 0 | estables | 0 | máximo 148 MB (antes 177); baja los días 12, 32 y 53; termina en 122 MB (antes 162) | — |

- Tiempo por cuadro: en la pescadería no sube; en las calles sube entre 10 y 25 % de la primera a la segunda mitad de la corrida, en las dos semillas. Los objetos y nodos no crecen, así que no es una fuga: hay más clientes (más reputación y temporadas) y más trabajo. Queda anotado para medirlo en el PC del jugador.

- Noruega no entró en las corridas de estrés: con la plata del robot no alcanzó el permiso de $3.000 en 60 días; sus partidas de la Fase 10 sí se prueban (abren y empiezan el día) y su escena está en la medición de rendimiento de la Fase 11.

### Capturas (`docs/fases/fase12/paso1/`)
- Antes y después del tablero del local y de la ferretería a 1280×800 con el texto al 120 % (y la ferretería en inglés); la pausa con el botón nuevo. Se revisaron 50 capturas de esa pantalla (menús, avisos, calle, local, pescadería y casa) de una partida nueva: ahí los cortes eran esos dos; el revisor encontró los de partidas más avanzadas (ferretería de la segunda semana y resúmenes largos).

### Rendimiento
Igual que la línea base (`tools/arte/medir.sh`, mismas escenas): plaza llena **310 de 450** llamadas de dibujo (155 de sombras), plaza calle 259 (Baja 182), barrio 253 (Baja 175); OpenGL 263, 314 y 258 (Baja 184). Objetos, triángulos y nodos idénticos. Los FPS del servidor (2 a 12, sin tarjeta de video) cambian solo por la carga del servidor.

### Revisión independiente
- **Ronda 1: no pasa** (2 hallazgos medios). Se corrigió:
  - un NaN en la plata se escribía vacío, el guardado lo daba por bueno y en dos noches se perdían la partida y la copia (D-176);
  - en la Deck la ferretería de la segunda semana y los resúmenes con noticias o temporada se seguían cortando, y la prueba solo miraba una partida nueva (D-178; la prueba ahora tiene esos casos y el tablero terminado);
  - bajos: copia `.v2` falsa al cambiar de ranura y "Borrar" que no borraba esas copias; aviso de "dañada" cuando se abría el temporal más nuevo; el temporal más nuevo perdía contra la partida; una partida dañada se sobrescribía al guardar encima; el tablero en renovación quedaba muy ancho en PC; la ferretería se salía a lo ancho con el texto al 130–140 %; textos de los avisos y del informe.
- **Ronda 2: pasa.** Los dos medios y los bajos quedaron resueltos (lo comprobó con sus mismos experimentos: dos noches con la plata en NaN, cierres a mitad de guardado, las 7 partidas de la Fase 10, 12 días de estrés con 0 diferencias y todos los menús en la Deck en español e inglés). Bajos nuevos, ya corregidos:
  - el tablero del local de la plaza terminado (4 botones) pasaba a dos filas en PC: ahora el ancho se calcula según cuántos botones se ven;
  - con mando, en la ferretería no se leía completo qué faltaba (el globo de ayuda solo sale con el ratón): ahora sale junto al dinero al enfocar el botón;
  - el resumen se armaba un cuadro más alto al elegir otro lugar y achicaba la letra aunque ya cabía: ahora se ajusta desde como está y con un margen de 8;
  - un valor vacío por dentro de una partida (un pescado, una línea del libro) se limpia al abrir cualquier partida, no solo al rescatarla;
  - si al guardar hay que corregir un número imposible, se avisa, y un precio imposible vuelve al de referencia (no al mínimo).

### Pendiente
- Con el texto al 130–140 % en la Deck, los menús más largos (ferretería, resumen, tablero) ya no se salen a lo ancho pero se desplazan hacia abajo (rueda o mando). Resuelto en el Paso 7: se desplazan solos hasta lo enfocado (D-255).
- Con el mando, en el tablero terminado de la Deck (botones en dos filas), izquierda y derecha saltan de una fila a otra; se llega a todos los botones. Resuelto en el Paso 7 (D-247).
- Para otros pasos: el robot compra cada mejora apenas le alcanza y la compra del local se demora (Paso 5). Resuelto en el Paso 5: sigue la lista de misiones (D-197).

## Paso 2: la primera hora ✅

### Qué se hizo
- **Primer cliente seguro el día 1** (D-181): apenas hay pescado en la carretilla sale un cliente que sí compra (pide algo que hay, entero, y el precio de siempre le parece bien).
- **La primera venta se celebra** (D-182): fanfarria, confeti y el aviso "¡Su primera venta! +$… Así es el trabajo: compre, prepare y entregue".
- **Una sola indicación a la vez** (D-183): la guía del primer día va dentro del objetivo ("Primer día · paso 2 de 5"); antes eran dos tarjetas que podían decir cosas distintas a la vez. Desde el día 2 la ayuda de teclas empieza recogida ("F1: ver los controles"; con mando, el botón del mando); F1 pasa por recogida, completa y oculta, y se recuerda al cambiar de lugar. **Todos los avisos van en fila** (D-183): ninguno tapa al que se está leyendo y nada se pierde; si hay otros esperando, uno común dura lo que se tarda en leerlo; lo que responde a una tecla (cámara, color de pintura) sale de una vez.
- **Flecha dorada** (D-184): si el objetivo no cambia en 8 s el día 1 (25 s después) y el jugador está lejos de lo que tiene que usar, una flecha dorada con borde oscuro flota encima (el camión del mayorista, la pizarra, la tabla, el cliente, la caneca o el ladrón), por encima de su letrero y, bajo un techo o un toldo (la plaza, la sombrilla de la carretilla), por encima del techo. Sale como mucho 12 s, y si vuelve a hacer falta con el mismo objetivo espera cada vez más.
- **Los errores se explican una vez** (D-185): caro, cliente que se cansa, pescado que se daña, pescado dañado vendido y cliente que no encuentra lo que busca. El objetivo del hielo ahora dice por qué ("…y así se daña rápido").
- **"Cómo jugar"** (D-186): empieza por "Su primer día" en 5 pasos; "Empleados" y "Zonas" más cortos; "Abrir" como el botón del resumen.

### Robot del jugador nuevo (día 1 en el barrio)
Primera venta, en segundos de juego desde las 6:00 (mismas 5 semillas):

| Semilla | Antes: primer cliente en la fila | Antes: primera venta | Después: primer cliente en la fila | Después: primera venta |
|---|---|---|---|---|
| 1 | 55 | 69 | 41 | 65 |
| 2 | 53 | 80 | 53 | 75 |
| 3 | 67 | 82 | 52 | 67 |
| 4 | 29 | 54 | 29 | 64 |
| 5 | 34 | 54 | 34 | 61 |

- La primera venta ya llegaba antes de los 3 minutos con este jugador (que encuentra al mayorista en unos 20 s); el promedio casi no cambia (68 → 66 s) y el peor caso baja (82 → 75 s). Lo que cambia es que ya no depende de la suerte: siempre llega un cliente que compra lo que hay. (En las semillas 4 y 5 el primer cliente de la fila llegó solo y pidió algo con más trabajo; el cliente extra también cambia el azar del resto del día.)
- **Con errores** (precio al doble, sin hielo y dejando ir al primer cliente): la primera venta igual llega (a los 147 y 163 s) y el juego explicó cada error una vez, en el momento: caro (a los 53–55 s), el cliente que se cansó (132–147 s), el que no encontró lo que buscaba y el pescado que se dañó.
- Antes, sin tocar los precios, hasta 6 clientes del día 1 decían "¡Uy, qué caro!" y nada explicaba por qué: los precios de fábrica son el precio de referencia y uno de cada cuatro clientes paga menos. Ahora se explica; el número es tema del Paso 5.

### Pruebas nuevas (`tests/fase12_tests.gd`)
- Sin pescado no sale el primer cliente; con pescado sale uno que sí compra, pide algo que hay y entero aunque el precio esté un 10 % más alto; solo el día 1.
- La primera venta se celebra (aviso importante y confeti) y la segunda no.
- Cada explicación sale una vez, todas tienen texto, se guardan con la partida y en una partida vieja avanzada se dan por vistas (en una del día 1, no).
- El avance de la guía va dentro del objetivo (en una partida vieja, el paso que falta); la ayuda completa el día 1, recogida desde el día 2; F1 la abre, la oculta y la vuelve a recoger; se recuerda al cambiar de lugar; con mando nombra el botón del mando.
- Avisos en fila: una explicación no tapa el aviso de la mañana; un aviso común no acorta una explicación y sale después; lo de una tecla sale de una vez (pero no encima de una explicación); si se acumulan, se pierden los comunes más viejos y no se repiten.
- Las explicaciones salen cuando aplican: con la carretilla vacía no explica que falta variedad; en la pescadería hablan de vitrinas y del teléfono.
- Fuera del barrio el objetivo de comprar habla del puesto del mayorista (no del camión).
- La flecha: al principio no; a los pocos segundos señala al mayorista, por encima de su letrero y con borde; cerca se va; con el mismo objetivo espera más para volver, y no se queda más de 12 s; al empezar el día cuenta desde cero; bajo un toldo va por encima; al cambiar el objetivo se va.

Pruebas completas: 2194 OK, 0 fallos.

### Capturas (`docs/fases/fase12/paso2/`)
El comienzo (objetivo con "Primer día · paso 1 de 5"), la flecha sobre el camión del mayorista (encima de "E: comprar"), la primera venta con confeti, la explicación de "caro", el día 2 con la ayuda recogida y "Cómo jugar" (`tests/capture_primera_hora.tscn`), y la flecha en la plaza, por encima del techo del mercado (`tests/capture_flecha_plaza.tscn`). La 3 se tomó de nuevo en la revisión 3 (antes mostraba el aviso de venta de la ronda 1, "Venta: +$3.25", y no "¡Su primera venta!").

### Rendimiento
`tools/arte/medir.sh` (llamadas de dibujo; límite 450 en la plaza): plaza llena 308 (Forward+, Media) y 312 (OpenGL), igual que el Paso 1 (310 y 314); plaza calle 255, barrio 249. La flecha y el confeti solo cuestan cuando se ven (2 y 1 llamadas). Los FPS del servidor no sirven (no tiene tarjeta de video): se miden en el PC con F3.

### Revisión independiente
Ronda 1: **no pasó** (nada alto; 3 medios y 7 bajos). Se corrigió todo:
- (Medio) La explicación "no hay lo que busco" salía con la carretilla vacía, antes de comprar → solo sale si hay pescado.
- (Medio) Una explicación tapaba el aviso que se estaba leyendo (el de la mañana, con las notas de la noche, duraba 2 cuadros; el logro de la primera venta no se veía) y durante 6 s se descartaban los avisos comunes (el ladrón, el inspector) → todos los avisos van en fila; al empezar el día se van los avisos viejos y el de la mañana sale primero.
- (Medio) Con mando, la ayuda recogida decía "F1" → nombra el botón del mando.
- (Bajo) La flecha tapaba el letrero de lo que señala, en la plaza quedaba metida en el techo y se veía pálida sobre fachadas amarillas → va por encima del letrero, bajo techo se queda debajo y se corre hacia el jugador, y tiene borde azul noche.
- (Bajo) La flecha insistía si el jugador ignoraba un objetivo a propósito (por ejemplo, el hielo) y su contador no se reiniciaba al empezar el día → sale como mucho 12 s, cada vez espera más y se reinicia cada día.
- (Bajo) La elección de F1 se olvidaba al cambiar de lugar y F1 ya no ocultaba la ayuda → se recuerda y F1 también la oculta.
- (Bajo) En la pescadería las explicaciones hablaban de carretilla, pizarra y caneca → tienen su versión (vitrinas y teléfono).
- (Bajo) "adelante pescado limpio en la tabla" → "adelante trabajo: limpie pescado en la tabla".
- (Bajo) En una partida vieja que nunca abrió la pizarra, la guía decía "paso 5 de 5" → dice el paso que falta.
- (Encontrado al verificar) El objetivo de comprar decía "el camión blanco del MAYORISTA (… cruzando la calle)" en todas las zonas, y solo el barrio tiene camión → fuera del barrio dice "Vaya al puesto del MAYORISTA y compre pescado".
- (Bajo, opcional) El cliente seguro sale del final de la calle: con un jugador que compra a los 2 minutos, la primera venta llega hacia los 2:40. Sigue dentro de los 3 minutos; se dejó así para que nadie aparezca de la nada en medio de la calle.

Ronda 2: **no pasó** por un problema medio anterior a la fase, que cae en la primera hora; lo propio del paso, solo detalles bajos. Se corrigió todo:
- (Medio, de la Fase 2) En el medio del camión del mayorista E no hacía nada: el rayo de la mira tocaba piezas del furgón que no se usan (y la flecha manda justo ahí) → si el rayo toca una pieza de algo que se usa (el furgón, la caja de hielo o la báscula de un puesto), cuenta como ese algo.
- (Bajo) La flecha volvía sobre el camión después de cada cliente si el jugador no compraba hielo, y un objetivo nuevo heredaba la espera del anterior → la espera se cuenta por cosa (no por objetivo) y sobre una misma cosa sale como mucho 3 veces al día.
- (Bajo) En el modo foto la flecha gastaba su tiempo y no volvía en todo el día, y una explicación se perdía con la interfaz oculta → en el modo foto no corre el tiempo de la flecha ni el de los avisos.
- (Bajo) Bajo un toldo la flecha bajaba y tapaba el globo del cliente; con el triciclo, el choque de los vehículos guardados (ocultos) contaba como techo; en la plaza tapaba "DE" de "BODEGA" → la flecha va por encima del toldo, la sombrilla o el techo, y lo que no se ve no cuenta.
- (Bajo) "¡Su primera venta!" salía después de "Venta" y del logro → la primera venta no repite el aviso de "Venta", la celebración sale antes que las misiones y los logros, y los avisos importantes pasan adelante de los comunes en la fila.
- (Bajo) Una explicación de ayer salía en la mañana, fuera de contexto → al empezar el día se van todos los avisos; una explicación que no alcanzó a salir vuelve a poder salir cuando aplique.
- (Bajo) La explicación del pescado dañado no salía nunca en la pescadería → ahora sí.
- (Bajo) La ayuda oculta con F1 pasaba a una partida nueva → una partida nueva vuelve a la ayuda automática.
- (Bajo) La captura de la plaza mostraba la clave sin traducir (se tomó antes de importar) y la prueba no lo notaba → captura nueva y la prueba revisa que haya traducción.
- (Bajo) Textos: "(RB the phone)" y "deséchelo (Clic derecho)" → "con {tecla} en el teléfono" y "deséchelo con {tecla}"; se quitaron 6 textos que ya no se usaban (la tarjeta vieja de la guía).

Ronda 3 (la última): **no pasó** por un problema alto que venía de la Fase 4 y que la corrección de la mira de la ronda 2 volvió engañoso; lo demás, bajo. Se corrigió todo:
- (Alto) Desde detrás de la carretilla no se le podía entregar el pedido al primer cliente: el triciclo y el puesto, guardados (ocultos), seguían chocando, y la pared invisible del puesto, entre la carretilla y la acera, atajaba la mira; desde la ronda 2 la mira la tomaba por la carretilla ("E: guardar en la carretilla" y el pescado volvía a la carretilla). El robot no lo notaba porque entrega sin la mira → los vehículos guardados ya no chocan y una pieza que no se ve no cuenta para la mira. Prueba nueva con la mira de verdad: detrás de la carretilla, con el pedido en la mano, la mira toma al cliente y al pulsar E él lo recibe (sin la corrección, la prueba falla).
- (Bajo) En la pescadería, con un pescado en la mano, la mira decía "guardar en la carretilla" → "guardar el pescado aquí".
- (Bajo) Sin hielo, el objetivo "compre hielo" tapaba el pedido del cliente que esperaba y la flecha lo mandaba al mayorista → con un cliente esperando sale primero su pedido; el hielo, entre cliente y cliente.
- (Bajo, de antes de la fase) "¡Logro desbloqueado: ¡Primera venta!!" → "Logro desbloqueado: ¡Primera venta!".
- (Bajo) Documentos: este informe y la herramienta de la captura de la plaza todavía decían que bajo un techo la flecha se quedaba debajo; la captura 3 mostraba el aviso de venta de la ronda 1 → corregidos, y la captura 3 se tomó de nuevo.

### Pendiente
- Paso 5: con los precios de fábrica uno de cada cuatro clientes dice que está caro (la tolerancia de precio va de 0,95 a 1,3 del precio de referencia). Resuelto al montar el Paso 5 sobre el bloque de gráficos: la tolerancia va de 1,0 a 1,3 y casi nadie lo dice (D-246).
- La flecha está en la calle; en el local y la pescadería se agrega si las pruebas con jugadores muestran que se pierden ahí.
- Con errores a propósito y mala suerte la primera venta puede tardar mucho (semilla 4: 573 s, con el precio al doble y dejando ir al primer cliente); el juego explica cada error. Con las semillas 1 y 2 llega a los 147 y 163 s, como antes.

## Paso 3: que el trabajo diario se sienta bien ✅

### Qué se hizo
- **Cada paso responde al instante** (D-187): al terminar de escamar, eviscerar, cortar o empacar suena un tono que sube con cada paso (al quedar listo, otro), el pescado da un saltito y saltan chispitas del color del paso; al empacar se ve cuánto pesa. Al reponer hielo, al limpiar una mancha y al cobrar también hay sonido y chispitas. Todo en el mismo cuadro (menos de 100 ms).
- **El ritmo sigue a las herramientas** (D-188): con un mejor escamador o cuchillo el golpe suena más seguido y las manos van más rápido.
- **Pequeños premios** (D-189): monedas con la propina, justo después de la caja; la mejor venta del día (desde la tercera) con la cifra dorada, un aviso arriba y más monedas; ya estaban la caja registradora, el número que sube y el cliente feliz.
- **Minijuego justo y claro** (D-190): el borde de la zona cuenta, el avance en puntos (● ● ○) y sonidos de acierto, error y listo.

### Pruebas nuevas (`tests/fase12_tests.gd`)
- Al terminar de escamar: sonido, saltito y chispitas en el mismo cuadro; al empacar, sonido de listo y el peso; al reponer hielo, sonido y chispitas.
- Con un escamador de nivel 3 el golpe suena más seguido y las manos van más rápido.
- Con propina suenan monedas después de la caja; las primeras ventas no son "mejor venta"; una más grande se celebra con la cifra dorada, un solo aviso con la propina y sus monedas aunque haya propina; una más chica no; la primera venta marca el récord y los domicilios no adelantan la "mejor venta".
- Lo que limpia el aseador no suena "listo"; lo que limpia el jugador, sí.
- En el minijuego el borde cuenta, se marca un punto y suena; el error suena distinto y resta.

### Capturas
`docs/fases/fase12/paso3/`: un paso terminado (chispitas y saltito), empacado con el peso, la mejor venta del día (aviso arriba y cifra dorada sobre el cliente) y el minijuego con un acierto (● ○ ○). Herramienta: `tests/capture_trabajo.tscn` (con `--fixed-fps 30`: sin tarjeta de video cada cuadro tarda casi un segundo y las partículas cortas ya no se verían).

### Rendimiento
Medido con los Pasos 3 y 4 juntos (el 4 solo cambia el sonido): plaza llena 308 llamadas de dibujo (Forward+, Media) y 312 (OpenGL), igual que el Paso 2. Las chispitas y el saltito son partículas cortas que se borran solas (1 llamada mientras se ven).

### Revisión independiente
Ronda 1: **no pasó** (un medio y siete bajos). Se corrigió:
- (Medio) Con propina, las monedas de la mejor venta no sonaban (el mismo sonido no se repite en menos de 0,05 s) y las de la propina casi no se oían bajo la caja → las de la propina suenan 0,15 s después de la caja y más fuertes, y las de la mejor venta siempre (0,4 s después, un poco más agudas).
- (Bajo) El día 1 una venta chica podía salir como "mejor venta" → la primera venta de la partida también marca el récord.
- (Bajo) En la pescadería con domicilios la primera venta de mostrador salía como "mejor venta" → los domicilios no cuentan como ventas en persona.
- (Bajo) Cobrar no tenía partícula → saltan chispitas doradas. El hielo se compra en el menú del mayorista, que pausa el juego: el sonido es inmediato y las chispitas salen al cerrar el menú (se deja así).
- (Bajo) Lo que limpia el aseador sonaba "listo" en todo el local → ya no.
- (Bajo) El letrero de la mejor venta se montaba sobre el de la carretilla y el aviso borraba "propina" → una sola cifra (dorada) sobre el cliente y un solo aviso con la propina.
- (Bajo) El golpe y las manos tenían un tope menor que el trabajo, y fregar y arreglar sonaban siempre igual → todo llega a 3 veces y esos sonidos también se aceleran.
- (Bajo) El margen del minijuego agranda la zona un 25 % en el nivel básico → anotado para el Paso 5 (balance).

Ronda 2: **pasó** (las ocho correcciones quedaron bien; nada alto ni medio). También se corrigieron sus seis detalles bajos:
- Las manchas del local en obra terminaban sin chispitas → ahora saltan (como en la pescadería).
- El bloque de hielo sonaba como un pescado al ponerlo en la carretilla → suena a hielo.
- Los domicilios cobraban sin chispitas → ahora saltan.
- La cifra dorada de la mejor venta casi no se leía sobre la sombrilla naranja y el peso subía detrás de la tarjeta del objetivo en la Steam Deck → todas las cifras flotantes tienen el borde más grueso y el peso sube menos.
- Los puntos del minijuego (● ○) no están en las fuentes del juego (en un PC sin esa fuente se verían como cuadritos) → se dibujan.
- El margen del minijuego dejaba contar con la aguja entera afuera (hasta unos 9 px) → ahora es media aguja (4 px): cuenta cuando la aguja toca la zona.
- Además, el tono que sube varía un poco al azar (±2 %, sin dejar de subir), para no sonar idéntico cada vez.

### Pendiente
- Nada de este paso.

## Paso 4: sonido ✅

### Qué se hizo
- **Grabaciones reales donde se pudo** (D-191): desde el servidor solo responde GitHub, así que se usaron sonidos CC0 de Kenney bajados de ahí. De los kits oficiales: colocar un mueble (4 tomas) y rotarlo, el fondo de pájaros e insectos de Floridablanca y Girón y tres motos que pasan por la calle del barrio. De los packs RPG Audio e Interface Sounds (revisión 2): monedas, cortar, agarrar, empacar, el pescado al apoyarlo, botones, "listo" y multa. De Music Jingles (revisión 3): las fanfarrias de misiones y logros, del inicio y del cierre del día (tambor metálico). Levantar un mueble ahora también suena. Los originales están en `assets/descargas/kenney/` y en `docs/CREDITOS.md`.
- **Lista de qué bajar** (`docs/SONIDOS.md`): para cada sonido del juego, qué buscar y dónde (packs de Kenney y búsquedas en Freesound con licencia CC0). Lo que se baje se pone en `assets/descargas/sonidos/` con el nombre del sonido del juego y el generador lo usa solo, con el mismo volumen (D-192).
- **Generador mejorado** (`tools/audio/generar_sonidos.py`): 2 a 4 variaciones de los 14 sonidos que más se repiten, con timbres y largos distintos, elegidas sin repetir la última y con un cambio leve de tono (D-193); ambientes nuevos de lluvia, ciudad (Floridablanca) y plaza colonial con campana (Girón), y todos de 30 a 40 s; música nueva: una segunda cumbia, la de la plaza, la de Floridablanca, la de Girón, la de la Feria, la de Semana Santa, una segunda nórdica y una tranquila para el resumen del día (D-194). Cada pieza da la vuelta sin tropezar (dura justo sus compases).
- **Música y ambiente por zona y momento** (D-194): cada zona tiene dos piezas que se turnan por día y también dentro del día, con un fundido cruzado de 2 s; la Feria y la Semana Santa tienen la suya; al terminar el día suena la del resumen. Cada zona tiene su ambiente y, si llueve y se está afuera, la lluvia suena encima.
- **Mezcla** (D-195): buses de música, efectos, ambiente e interfaz; volúmenes parejos (tabla de abajo); la música baja 10 dB por 2,5 s en las celebraciones.

### Volúmenes antes y después
Medidos en los archivos (la parte que suena, en dB; el servidor no tiene salida de audio, así que la mezcla se revisó con números y espectrogramas, no de oído):

| Grupo | Antes del Paso 4 | Después |
|---|---|---|
| Efectos (23 antes, 25 ahora) | de -12,8 (cliente bravo) a -29,3 (empacar): 16,5 dB de diferencia | de -14,2 (silbato) a -27,9 (empacar; con la ponderación K, más parecida a lo que se oye, -24,4 dentro del juego) |
| Ambientes (4 antes, 7 ahora) | de -19,5 (pescadería) a -28,0 (mercado) | de -25,2 a -26,9 |
| Música (2 antes, 10 ahora) | -16,9 y -18,6 | de -17,1 a -18,6; la del resumen, -20,0 (más tranquila a propósito) |
| Dentro del juego (archivo más el volumen de cada llamada) | de -18 (silbato) a -30 (empacar y fregar) | avisos de -18,2 a -24,5; trabajo de -22,7 a -28,5 (ponderación K: -19,2 a -25,8); las tomas de un sonido, parejas (cortar: -23,0 a -22,7) |

### Pruebas nuevas
- `tests/fase12_tests.gd`: los 4 buses van al general; los sonidos que se repiten tienen de 2 a 4 variaciones (casi todos) y la misma no suena dos veces seguidas; monedas, listo y multa tienen sus grabaciones; las dos piezas de la zona se turnan dentro del día; en la casa se oye la calle más bajita; colocar y rotar un mueble tienen su sonido; el tono que sube usa siempre la misma toma; **cada sonido que pide el código existe** (revisa todos los `Audio.play`); la música cambia con el día, la Feria, la Semana Santa y Noruega; cada zona tiene sus dos piezas; en la casa suena la de su zona aunque ayer se haya trabajado en Noruega; cada zona tiene su ambiente; la lluvia suena afuera y no adentro; al terminar el día suena la música del resumen; al celebrar la música baja y vuelve.
- `tests/fase6_tests.gd`: rotar y levantar un mueble suenan.
- A mano (en una copia): con dos sonidos en `assets/descargas/sonidos/` el generador los pone con el mismo volumen del sintetizado (-18,2 y -18,3 dB), borra la variación sintetizada que sobra e ignora un nombre que el juego no tiene. Dos corridas seguidas del generador dejan los 69 archivos idénticos (revisión 3).
- Revisión 3: al turnar las piezas hay un fundido cruzado (dos reproductores en el bus de música); el tono de los pasos y del minijuego tiene nota (1,00 de la energía en su frecuencia; el clic de los botones, 0,26); la prueba de sonidos que faltan también mira las dos opciones de una condición, los que pide `audio.gd` por dentro y `STEP_SOUNDS`.
- Con el script del revisor (`bucle_musica.py`), las 10 piezas dan la vuelta con un número exacto de pulsos (desfase de 0 a 7 ms, el ruido de la medición; antes hasta -189 ms o un pulso entero).

### Rendimiento
`tools/arte/medir.sh`: plaza llena 308 llamadas de dibujo (Forward+, Media) y 312 (OpenGL), igual que el Paso 2 (el sonido no dibuja nada; hay dos nodos más: el reproductor de la lluvia y el segundo de música). Los archivos de sonido pesan 4,0 MB en total.

### Revisión independiente
Ronda 1 (junto con el Paso 3): **no pasó** (dos medios y ocho bajos). Se corrigió:
- (Medio) La música tropezaba cada vez que daba la vuelta: para empalmar se cortaba un trozo del comienzo y el último compás quedaba corto (de -65 a -189 ms, o un pulso entero en la cumbia B) → cada pieza dura justo sus compases y lo que suena después del final se suma al comienzo.
- (Medio) Con las variaciones, el tono que sube con cada paso de la tabla y con cada acierto del minijuego a veces bajaba → cuando se pide un tono, suena siempre la primera toma.
- (Bajo) La lluvia seguía sonando a -40 dB en el menú y adentro → al irse se detiene.
- (Bajo) En la casa después de un día en Noruega sonaba la música nórdica → se elige por la región de hoy.
- (Bajo) La música era por región, no por zona → cada zona tiene sus dos piezas (3 nuevas: plaza, Floridablanca y Girón).
- (Bajo) Reemplazos: la música real puesta en `audio/music/` se perdía al correr el generador; las pruebas exigían 4 tomas; cada corrida cambiaba los 64 archivos → la música también va en `assets/descargas/sonidos/`; las pruebas aceptan de 1 a 4 tomas; el generador solo reescribe lo que cambió.
- (Bajo) El cliente feliz tenía una sola toma → tres.
- (Bajo) Los volúmenes medidos eran de los archivos; dentro del juego empacar y fregar quedaban en -30 dB → se ajustó el volumen de cada llamada (tabla de arriba).
- (Bajo) Varias variaciones eran casi iguales → cambian de timbre y de largo.
- (Bajo) Mercado, puerto y lluvia daban la vuelta cada 18 s → 38 s (el mercado, con más voces de hombres, mujeres y niños, cerca y lejos).

Ronda 2: **no pasó** (un medio y ocho bajos). Se corrigió todo:
- (Medio) Los packs de Kenney que pedía la lista de qué bajar (RPG Audio e Interface Sounds) sí estaban copiados en GitHub → se bajaron de copias confiables (la de RPG Audio es la del repositorio oficial de Godot, idéntica archivo por archivo a otra que trae el texto CC0; la de Interface Sounds trae la licencia original) y 8 sonidos más del juego son grabaciones reales. Impact Sounds no tiene una copia confiable: queda en la lista de qué bajar.
- (Bajo) "colonial" era a la vez música y ambiente y una música real terminaba en el ambiente de Girón → la música de reemplazo lleva el prefijo `musica_`.
- (Bajo) La música y los ambientes reales quedaban en mono a 22 050 Hz → quedan en estéreo y con su frecuencia.
- (Bajo) La guía decía que las pruebas aceptaban de 1 a 4 tomas y no era así, y el generador borraba `.import` de variaciones que volvía a escribir → las pruebas toman un sonido con varias tomas para probar que no se repite, la guía dice lo que piden, y solo se borran las variaciones que sobran.
- (Bajo) Los ambientes bajaban 2 o 3 dB en cada vuelta y las motos pasaban siempre en el mismo segundo → empalme de igual potencia, voces y carros en todo el largo, y la calle dura 75 s con tres motos.
- (Bajo) La música del día se repetía unas 15 veces → las dos piezas de la zona se turnan dentro del día.
- (Bajo) El puerto quedaba más bajo que los otros ambientes y las tomas de un mismo sonido variaban hasta 4,5 dB → todos los ambientes de -25,2 a -26,8 dB y las tomas igualadas por volumen.
- (Bajo) El tono que sube sonaba idéntico cada vez → varía un poco (±2 %) sin dejar de subir.
- (Bajo, opcional) El local en obra y la casa no tenían ambiente → se oye la calle de afuera, más bajita.

Ronda 3 (la última): **no pasó** (tres medios y siete bajos). Como era la última ronda, lo que había quedado peor se revirtió y se hizo por otro camino:
- (Medio) Al turnar las piezas dentro del día, la que terminaba se cortaba en seco y quedaba 60 ms en silencio (lo trajo la ronda 2) → la siguiente empieza 2 s antes de que termine la que suena y una sube mientras la otra baja (dos reproductores). Medido grabando la salida del juego en los 5 cambios de zona: sin corte ni silencio; lo único por debajo de -60 dB es una pausa de 20 ms que la cumbia B tiene antes de un golpe (también cuando suena sola).
- (Medio) El tono que sube en la tabla y el minijuego había pasado al clic de Kenney, que casi no tiene tono → se volvió al tono sintetizado, ahora como sonido propio (`step`, una nota de 1300 Hz); el clic queda para los botones.
- (Medio) Music Jingles sí estaba en GitHub, en dos copias con el texto CC0 → los 85 archivos son idénticos (md5) entre las dos; las fanfarrias de misiones, logros, zonas nuevas y primera venta (2 tomas), el inicio y el cierre del día son de tambor metálico (una escalera que sube y la misma que baja). Impact Sounds tiene una copia (sin otra para comparar): `docs/SONIDOS.md` ahora lo dice así.
- (Bajo) Volúmenes: las tomas de un sonido quedaban hasta 3,2 dB distintas y algunas por debajo del objetivo por el tope de pico → todas las tomas con el mismo volumen; un limitador baja solo el golpe de las que pasarían del tope (0,89, para que el formato no pase de 1,0) y lo que aun así falta lo anota el generador en `audio/volumen_grabaciones.gd`, que el juego suma al tocarlas (sin pasar de 0 dB). La documentación tiene los números medidos de nuevo (tabla de arriba).
- (Bajo) El zumbido de la pescadería subía 3 dB en cada vuelta → el zumbido da vueltas exactas en el bucle y solo el rumor se empalma (alrededor de la vuelta: -25,8 a -25,2 dB, como el resto).
- (Bajo) Girón y Floridablanca daban la vuelta cada 28 s y la campana sonaba unas 43 veces al día → 58 s con la grabación de Kenney completa (cerrada en bucle); la campana suena una vez por vuelta (unas 10 al día) y los pitos en momentos al azar.
- (Bajo) Las tres tomas de los botones eran muy distintas (un tic, un pitido y un golpe grave) → dos tics cortos parecidos (`click_001` y `click_002`).
- (Bajo) Las grabaciones reales se pasaban a 22 050 Hz y perdían brillo → quedan con su frecuencia (44 100 o 48 000 Hz); también los reemplazos del equipo.
- (Bajo) La prueba de sonidos que faltan no veía las dos opciones de una condición, lo que pide `audio.gd` por dentro ni `STEP_SOUNDS` → ahora sí (y no confunde una lista como `["dirt", "paint"]` con sonidos).
- (Bajo) Las tomas sintetizadas de escamar, fregar y hielo cambiaban sobre todo de ritmo → también de timbre (el filtro cambia de 35 a 40 % entre tomas).

### Pendiente
- Bajar los sonidos que faltan de `docs/SONIDOS.md` desde un PC con internet (kenney.nl, sobre todo Impact Sounds, y Freesound) y ponerlos en `assets/descargas/sonidos/`; anotarlos antes en `docs/CREDITOS.md`.
- Escuchar en el PC los sonidos de Kenney, que se eligieron por su nombre y sus medidas (sin oírlos).
- Escuchar la mezcla en el PC, con parlantes y con audífonos.
- Música: si aparece cumbia libre (CC-BY, sin "NC") de buena calidad, cambiarla por la del generador.

## Bloque de gráficos y rendimiento (G0 a G9)

Se hizo antes que los Pasos 5 a 11 (así lo pidió el equipo): primero que el juego corra parejo en los PCs de los
jugadores y se vea lo mejor posible, después el resto de la fase sobre esa base. Sus decisiones empiezan en la
D-221 (de la D-196 a la D-220 quedan para los Pasos 5 a 11).

### Metas
| Equipo | Meta |
|---|---|
| PC mínimo (GTX 1050, 1080p, calidad Media) | 60 FPS de promedio y el 1 % más lento por encima de 45 |
| Steam Deck (1280×800, su propio nivel) | 40 FPS estables |
| Calidad Baja | jugable a 720p con gráficos integrados (Intel UHD 620 o Radeon Vega 8) |
| Sin tirones | ningún cuadro de más de 50 ms al entrar a una zona ni la primera vez que aparece un efecto |
| En el servidor | llamadas de dibujo: ninguna escena más de 10 % sobre la línea base de G0 ni por encima de 450; CPU del juego por cuadro (proceso + física): que no suba; memoria de video: que no suba más de 15 % |

### Cómo se mide en el bloque
- `tools/arte/medir.sh [salida] [dibujo|carga|todo]`: además de `tests/benchmark.tscn` (llamadas de dibujo de la plaza "calle" y "llena" y del barrio, en Forward+ y OpenGL, Media y Baja), con `carga` o `todo` corre `tests/medir_carga.tscn` en los 9 lugares, con ventana y sin dibujar (D-221). `tools/arte/tabla_medicion.py` arma las tablas (y la comparación antes → después con dos archivos).
- `tests/medir_efectos.tscn` (G2): en el barrio cuenta las compilaciones de sombreadores y el cuadro más lento la primera vez que aparece cada cosa (una vuelta mirando alrededor, el pescado, un cliente, los destellos, el confeti, el dinero que sube, la flecha, el contorno, las manos y la lluvia).
- `tests/medir_dibujo.tscn` (G3): de qué se componen las llamadas de dibujo (piezas a la vista, con sombra, transparentes y mallas repetidas).
- Capturas: `tools/arte/capturas_estilo.sh` (zonas en 4 condiciones, interiores de día y de noche y, desde G0, el trabajo en primera persona: tabla, carretilla y vitrina) y `tools/arte/capturas_menus.sh` (la interfaz). Las de cada paso quedan en `docs/arte/antes_despues/fase12/<paso>/`.
- Los FPS de verdad se miden en el PC con la **Prueba de rendimiento** (G1, `docs/arte/medir_fps.md`).

### G0: línea base y diagnóstico ✅
Medido sobre el código del Paso 4 con la medición ampliada (D-221), en el servidor (dibujo por software:
`llvmpipe`). Todo queda en `docs/arte/antes_despues/fase12/G0/` (`medicion.txt` y las capturas).

#### Medición
| Escena | Renderizador | Calidad | Llamadas de dibujo (sombras) | Objetos | Triángulos | Memoria de video (MB) | Objetos del motor | FPS en el servidor |
|---|---|---|---|---|---|---|---|---|
| plaza calle | Forward+ | medio | 254 (116) | 914 | 224.301 | 312 | 4.311 | 2,4 |
| plaza calle | Forward+ | bajo | 177 (39) | 835 | 189.554 | 248 | 4.311 | 3,8 |
| plaza llena | Forward+ | medio | 310 (155) | 1.156 | 279.928 | 317 | 4.746 | 2,3 |
| barrio calle | Forward+ | medio | 248 (116) | 915 | 194.000 | 306 | 3.880 | 2,6 |
| barrio calle | Forward+ | bajo | 170 (38) | 836 | 126.750 | 242 | 3.885 | 3,9 |
| plaza calle | OpenGL | medio | 258 (0) | 914 | 224.429 | 77 | 4.304 | 2,6 |
| plaza calle | OpenGL | bajo | 179 (0) | 835 | 189.682 | 56 | 4.304 | 10,2 |
| plaza llena | OpenGL | medio | 314 (0) | 1.156 | 280.056 | 81 | 4.739 | 2,1 |
| barrio calle | OpenGL | medio | 253 (0) | 915 | 194.128 | 68 | 3.873 | 3,2 |

Carga y tirones (con ventana, en el servidor; compilaciones "al dibujar / al preparar la escena": las de al dibujar son los tirones de la primera vez):

| Lugar | Carga (s) | Congelado más largo (ms) | Compilaciones al cargar | Al entrar (2 s) | En 60 s de juego | Memoria de video (MB) | Nodos |
|---|---|---|---|---|---|---|---|
| barrio | 11,20 | — | 16 / 35 | 0 / 0 | 1 / 1 | 306 | 1.027 |
| plaza | 10,63 | — | 16 / 29 | 0 / 0 | 1 / 1 | 314 | 1.369 |
| giron | 9,10 | — | 15 / 29 | 0 / 0 | 1 / 1 | 317 | 1.311 |
| floridablanca | 10,45 | — | 16 / 29 | 0 / 0 | 1 / 1 | 307 | 1.109 |
| noruega | 12,64 | — | 20 / 37 | 0 / 0 | 1 / 1 | 308 | 1.193 |
| local | 9,18 | — | 12 / 32 | 0 / 0 | 0 / 0 | 632 | 888 |
| pescaderia | 13,10 | — | 15 / 40 | 0 / 0 | 14 / 40 | 668 | 1.093 |
| casa | 7,69 | — | 8 / 24 | 0 / 0 | 0 / 0 | 617 | 706 |
| local_plaza | 6,89 | — | 8 / 24 | 0 / 0 | 0 / 0 | 624 | 622 |

CPU del juego por cuadro, sin dibujar (`--headless`, 60 s a velocidad normal):

| Lugar | Carga (s) | Congelado más largo (ms) | Promedio (ms) | 1 % más lento (ms) | Peor cuadro (ms) | Cuadros de más de 50 ms (al entrar / en 60 s) |
|---|---|---|---|---|---|---|
| barrio | 0,37 | — | 0,53 | 1,2 | 21,8 | 0 / 0 |
| plaza | 0,46 | — | 0,87 | 2,9 | 43,0 | 0 / 0 |
| giron | 0,49 | — | 0,63 | 2,1 | 27,2 | 0 / 0 |
| floridablanca | 0,31 | — | 0,90 | 3,3 | 31,4 | 0 / 0 |
| noruega | 0,34 | — | 0,86 | 3,5 | 30,3 | 0 / 0 |
| local | 0,15 | — | 0,32 | 0,8 | 3,8 | 0 / 0 |
| pescaderia | 0,29 | — | 1,61 | 3,5 | 26,7 | 0 / 0 |
| casa | 0,16 | — | 0,27 | 0,6 | 1,0 | 0 / 0 |
| local_plaza | 0,11 | — | 0,29 | 0,7 | 2,7 | 0 / 0 |

Qué dice:
- **CPU del juego**: muy poca, de 0,3 a 1,6 ms por cuadro (la pescadería es la más cargada, con la gente
  comprando); ningún cuadro de más de 50 ms ni al entrar ni en un minuto de juego. A 60 FPS hay 16,7 ms por
  cuadro: el juego depende de la tarjeta de video, no del procesador.
- **Tirones**: casi todas las compilaciones de sombreadores se hacen al cargar; al entrar (2 s), ninguna. En el
  minuto de juego aparece 1 en las zonas y **14 en la pescadería** (lo que sale después: clientes, la venta, los
  efectos): ahí estaban los tirones de la primera vez.
- **Memoria de video**: las zonas usan unos 310 MB y los interiores el doble (620 a 670 MB).
- **Llamadas de dibujo**: la plaza llena, 310 (155 de sombras) de 450. De qué se componen (`tests/medir_dibujo.tscn`,
  plaza llena en Media): 94 superficies a la vista (34 de gente, 12 de pescado) y 90 que proyectan sombra, 58 de
  ellas las cápsulas que dan la sombra de cada persona; con los 4 cortes de la sombra del sol, cada una se dibuja
  hasta 4 veces.
- **Carga**: en el servidor tarda de 7 a 13 s con ventana (el dibujo por software compila despacio) y de 0,1 a 0,5 s
  sin dibujar; mientras carga, la imagen queda congelada.

#### Capturas
`docs/arte/antes_despues/fase12/G0/`: las 5 zonas en 4 condiciones (día, amanecer, lluvia y noche) con 6 vistas
(puesto, mayorista, calle, tercera persona y, nuevas, trabajando en la tabla y la carretilla), los 4 interiores de día
y de noche (con la vitrina de la pescadería) y la interfaz.

#### Los 15 problemas visuales más importantes (revisor independiente)
Ordenados por cuánto se ven al jugar y por gravedad, con el paso del bloque que los arregla:

| # | Problema | Se ve | Paso |
|---|---|---|---|
| 1 | Los textos sobre los clientes (pedido, tipo y paciencia) se montan, se cortan en el borde y tapan caras | mucho · grave | G5 |
| 2 | El pescado no se ve apetitoso: aletas de papel, bigotes del bagre como patas, salmón lila, montón de cápsulas que se atraviesan | mucho · grave | G5 |
| 3 | Las personas no tienen manos ni cara con ánimo (muñones, sin boca) | mucho · grave | G4 |
| 4 | Los clientes parecen copias (todas las vecinas con blusa salmón y pañoleta amarilla), algunas calvas, zapatos de bloque | mucho · medio | G4 |
| 5 | La carretilla parece de cartón: hielo y tabla como bloques blancos, el palo de la sombrilla clavado en el pescado | mucho · medio | G5 |
| 6 | Pisos de un solo color (51 % a 80 % de la mitad de abajo de la imagen) | mucho · medio | G6 |
| 7 | Con un menú abierto, el HUD asoma cortado por los bordes del panel | mucho · medio | G6 |
| 8 | La pescadería es una caja blanca: vitrina sin luz, pescado repetido, letrero sin letras | mucho · medio | G5 y G7 |
| 9 | Clientes metidos unos dentro de otros (en la fila de la pescadería y en Girón) | a ratos · grave | G4 |
| 10 | La lluvia es una neblina lechosa y el piso sigue seco | a ratos · medio | G6 y G7 |
| 11 | Los fondos terminan en bloques (zona de pruebas al fondo del barrio, pared plana en la plaza, conos iguales en Noruega) | a ratos · medio | G6 |
| 12 | El local en venta, la ferretería y el local abandonado siguen hechos de cajas | a ratos · medio | G6 |
| 13 | Ventanas de los interiores como calcomanías y los interiores iguales de día y de noche | a ratos · medio | G7 |
| 14 | Floridablanca y Noruega lavadas y grises (poco contraste) | a ratos · medio | G7 |
| 15 | Los árboles son bolas | a ratos · leve | G6 |

Lo que ya se ve bien y no se toca: el HUD en tarjetas con íconos y el aviso de abajo con la tecla dibujada; el menú
principal y los menús sencillos; la calle del barrio de día (nada quemado); el carácter de Girón y de Noruega; la
pizarra de precios y los letreros grandes. Legibilidad (además del n.º 1 y el n.º 7): letras muy pequeñas en la
pescadería ("LISTA DE TAREAS", "Teléfono"), DOMICILIOS en naranja claro sobre beige, "Caneca de basura" más grande
que los pedidos, "✓ Elegida" gris sobre gris en el resumen, la lista de zonas cortada abajo, gastos del mismo color
que las ganancias, "No cabe" solo con rojo (sin ícono) y FISKEGROSSIST sin una línea en español. Ningún texto del
juego sin traducir.

### G1: medir en el PC real ✅
#### Qué se hizo
- **Prueba de rendimiento** (D-222): en Opciones del menú principal ("Prueba de rendimiento", al lado de
  "Controles") o al abrir el juego con `-- --benchmark` o `--prueba-rendimiento`. Recorre 30 s con la cámara fija el
  barrio, la plaza llena, Girón, Noruega con lluvia y la pescadería con clientes (siempre la misma gente, a las
  10:00); entra a cada lugar como el juego (desde G2: carga en segundo plano y precalentado, tapado por una pantalla).
  Mide sin límite de FPS y sin sincronización vertical. Arriba dice el lugar y los segundos que faltan; Esc o B la
  cancelan y nada más de lo que se toque llega al juego. El informe trae FPS de promedio, el 1 % más lento, el peor cuadro, los
  tirones (cuadros de más de 50 ms) y la carga de cada lugar, la tarjeta de video y su controlador, el procesador,
  el sistema, la resolución (y la de la imagen 3D), la escala, el método de escalado, la calidad, la sincronización
  vertical, el límite de FPS y si cumple la meta de esas opciones (con un margen del 2 % por el ruido de la medición). Se guarda en `rendimiento/prueba_<fecha>.txt`
  (carpeta del juego) y "Copiar resultado" lo deja listo para pegar. No se manda nada por internet.
- **Calidad automática la primera vez** (D-223): por la tarjeta de video y una prueba de hasta 10 s sobre el fondo
  del menú, sin sincronización vertical; avisa arriba ("Calidad gráfica: Media, elegida para su PC. Puede cambiarla en Opciones") y se cambia en
  Opciones. A quien ya tenía el juego no se le cambia nada.
- **Nivel Steam Deck** (D-224): se pone solo la primera vez en la Deck: Media al 75 % con FSR 1 hasta 1280×800,
  40 FPS, sincronización vertical y ventana sin bordes; la primera vez avisa cómo poner la pantalla a 40 Hz.
- **Límite de FPS** (D-225): 30, 40, 60, 120 o sin límite (las opciones guardadas con 144 pasan a sin límite);
  en pausa y en los menús, 30 como mucho (salvo el minijuego de precisión y el modo construir); minimizado, 10.
- `docs/arte/medir_fps.md` explica cómo correr la prueba, qué dice y qué enviar.

#### Pruebas nuevas (`tests/graficos_tests.gd`)
Límite de FPS con pausa, menús y ventana minimizada; migración de la lista de FPS de antes; calidad automática
(qué calidad sugiere cada tarjeta, cuándo sostiene la meta y qué decide con lo medido); nivel Steam Deck; el informe
en español y en inglés; un recorrido corto por los cinco lugares; el botón solo en el menú principal.

#### Capturas
`docs/arte/antes_despues/fase12/G1/`: la tarjeta de la calidad automática mientras mide y el aviso después, el aviso
de arriba durante la prueba y el informe, en español y en inglés (con ventana en el servidor; allí, como la tarjeta
es por software, elige Baja al 75 %).

#### Rendimiento
No cambia lo que se dibuja en el juego (la prueba es una escena aparte): las llamadas de dibujo y la CPU por cuadro
quedan como en G0.

#### Revisión independiente
**Ronda 1: no pasa** (dos altos y cinco medios). Todo corregido:
- **Alto**: Esc no cancelaba la prueba: abría la pausa del lugar, el juego quedaba en pausa (los lugares siguientes
  se medían con la gente quieta) y al volver el menú principal no respondía; saliendo por la pausa quedaba sin tope
  de FPS. Ahora un nodo al final de la raíz recibe todo antes que nadie: Esc o B cancelan y nada más llega al juego
  (Tab, el modo construir...); mientras mide nada pausa; al salir por donde sea se quita la pausa, el tope forzado y
  la medición, y el menú principal nunca empieza en pausa. La ayuda de teclas del lugar ("Esc: pausa") se oculta.
- **Alto**: la calidad automática medía con la sincronización vertical de fábrica: con una pantalla de 60 Hz nunca
  pasaba de 60 y quedaba Baja en casi cualquier PC. Ahora mide sin ella; si la pantalla no deja apagarla, sostener
  su frecuencia cuenta.
- **Medios**: el ratón quedaba escondido en el informe; Opciones mostraba la calidad de antes de la calidad
  automática (ahora cada control vuelve a leer su opción al abrir); los 30 FPS de la pausa también caían en el
  minijuego de precisión (la aguja saltaba el doble) y en el modo construir; el informe decía "no cumple" a un PC
  clavado a 60 con 59,9 (ahora mide sin sincronización vertical y con un margen del 2 %); la Deck a 60 Hz con 40 FPS va
  a tirones (ahora un aviso, la primera vez, dice cómo poner 40 Hz).
- **Bajos**: las RX Vega 56/64 (dedicadas) empezaban en Baja; el aviso no decía que también bajó la escala 3D; la meta
  decía "calidad Media" aunque se probara en Alta; minimizado (5 FPS) el juego andaba al 67 % (ahora 10); "núcleos"
  eran hilos; una traducción con los "%" mal dejaba el informe vacío (ahora sale con un formato de respaldo).
- Pruebas nuevas: cancelar con Esc (y que Tab no abra nada), salir por donde sea sin dejar pausa ni tope, el menú
  principal sin pausa, Opciones al día, el minijuego y el modo construir sin los 30 FPS, minimizado sin atrasarse, el
  margen de la meta, los "%" de cada traducción del informe, las Vega y la pantalla de 60 Hz.
### G2: CPU, carga en segundo plano y tirones ✅
#### Qué se hizo
- **Pantalla de carga** (D-226): al cambiar de lugar la escena se carga en otro hilo con una barra de avance y el
  logo; se arma detrás de la pantalla y se desvanece al final. Mientras tapa, el juego queda en pausa y nada de lo
  que se toque llega al juego; un segundo cambio de escena mientras carga se ignora. Sin pantalla (las pruebas)
  cambia de escena como antes.
- **Precalentado** (D-227): con la escena armada y la pantalla encima, 4 cuadros con una muestra de todo lo que
  sale después (cada pescado de la zona y unas postas empacadas, una persona, destellos, confeti, el dinero que
  sube, la flecha, el contorno, las manos con sus herramientas y la lluvia) y una vuelta de la cámara de 90° en 90°.
  No queda nada en la escena ni cambia nada del juego.
- **No se simula lo que no se ve** (D-228): la gente fuera de la pantalla se anima 5 veces por segundo; las
  partículas de ambiente se quedan quietas fuera de la pantalla o más lejos de lo que se dibujan.
- **Exportación**: la carpeta `docs/` ya no se importa (`docs/.gdignore`: 17 imágenes de capturas entraban al
  juego). El paquete del juego pesa 6,1 MB (la música y los sonidos en OGG son 4 MB); no hay texturas grandes ni
  archivos sin usar, y la música ya se lee de a poco desde el disco (OGG en streaming).
- La Prueba de rendimiento (G1) entra a cada lugar igual que el juego.
- Herramientas: `tests/medir_efectos.tscn` (compilaciones y peor cuadro la primera vez que aparece cada cosa),
  `tests/capturar_ventana.tscn` (capturas que solo existen con ventana: la pantalla de carga y la prueba) y
  `tools/arte/tabla_medicion.py`.

#### Pruebas nuevas (`tests/graficos_tests.gd`)
La pantalla de carga (pausa, entrada bloqueada, al terminar sin pausa, el segundo pedido ignorado); el precalentado
(la muestra completa, que se quita toda, que no cambia dinero, carretilla ni gente, y que la vuelta de la cámara la
deja como estaba); la gente fuera de la pantalla y las partículas fuera de la pantalla (y que sin pantalla andan
todas, para medir lo peor); desde la medición, que la gente que no se ve se pone al día en cuadros distintos.

#### Medición (G0 → G2, mismo servidor, la máquina sin otras pruebas)
Las llamadas de dibujo, los objetos y los triángulos no cambian (G2 es CPU y carga): plaza llena 310 de 450.

**Carga con ventana** (en el servidor, dibujo por software; compilaciones "al dibujar / al preparar la escena": las
de al dibujar son las que dan tirones la primera vez):

| Lugar | Carga (s) | Congelado más largo (ms) | Compilaciones al cargar | Al entrar (2 s) | En 60 s de juego | Memoria de video (MB) | Nodos |
|---|---|---|---|---|---|---|---|
| barrio | 11,20 → **16,06** | 8.961 | 16 / 35 → **29 / 45** | 0 / 0 → **0 / 0** | 1 / 1 → **0 / 0** | 306 → **313** (+2 %) | 1.027 → **1.023** |
| plaza | 10,63 → **13,17** | 8.112 | 16 / 29 → **26 / 38** | 0 / 0 → **0 / 0** | 1 / 1 → **0 / 0** | 314 → **321** (+2 %) | 1.369 → **1.372** |
| giron | 9,10 → **15,06** | 8.385 | 15 / 29 → **26 / 38** | 0 / 0 → **0 / 0** | 1 / 1 → **0 / 0** | 317 → **323** (+2 %) | 1.311 → **1.305** |
| floridablanca | 10,45 → **13,19** | 8.139 | 16 / 29 → **26 / 38** | 0 / 0 → **0 / 0** | 1 / 1 → **0 / 0** | 307 → **314** (+2 %) | 1.109 → **1.121** |
| noruega | 12,64 → **16,01** | 10.485 | 20 / 37 → **30 / 46** | 0 / 0 → **0 / 0** | 1 / 1 → **0 / 0** | 308 → **315** (+2 %) | 1.193 → **1.222** |
| local | 9,18 → **11,77** | 5.876 | 12 / 32 → **22 / 49** | 0 / 0 → **0 / 0** | 0 / 0 → **0 / 0** | 632 → **635** (+0 %) | 888 → **896** |
| pescaderia | 13,10 → **14,36** | 8.698 | 15 / 40 → **22 / 52** | 0 / 0 → **0 / 0** | 14 / 40 → **12 / 36** | 668 → **673** (+1 %) | 1.093 → **1.109** |
| casa | 7,69 → **10,14** | 4.609 | 8 / 24 → **18 / 41** | 0 / 0 → **0 / 0** | 0 / 0 → **0 / 0** | 617 → **620** (+0 %) | 706 → **707** |
| local_plaza | 6,89 → **10,72** | 4.772 | 8 / 24 → **18 / 41** | 0 / 0 → **0 / 0** | 0 / 0 → **0 / 0** | 624 → **626** (+0 %) | 622 → **623** |

**CPU del juego por cuadro** (sin dibujar, 60 s a velocidad normal):

| Lugar | Carga (s) | Congelado más largo (ms) | Promedio (ms) | 1 % más lento (ms) | Peor cuadro (ms) | Cuadros de más de 50 ms (al entrar / en 60 s) |
|---|---|---|---|---|---|---|
| barrio | 0,37 → **0,48** | 343 | 0,53 → **0,47** (-11 %) | 1,2 → **1,5** | 21,8 → **25,3** | 0 / 0 → **0 / 0** |
| plaza | 0,46 → **0,60** | 464 | 0,87 → **0,72** (-17 %) | 2,9 → **3,0** | 43,0 → **24,3** | 0 / 0 → **0 / 0** |
| giron | 0,49 → **0,63** | 528 | 0,63 → **0,51** (-19 %) | 2,1 → **1,3** | 27,2 → **20,7** | 0 / 0 → **0 / 0** |
| floridablanca | 0,31 → **0,47** | 364 | 0,90 → **0,69** (-23 %) | 3,3 → **3,5** | 31,4 → **21,9** | 0 / 0 → **0 / 0** |
| noruega | 0,34 → **0,36** | 259 | 0,86 → **0,65** (-24 %) | 3,5 → **3,4** | 30,3 → **27,0** | 0 / 0 → **0 / 0** |
| local | 0,15 → **0,37** | 201 | 0,32 → **0,32** (+0 %) | 0,8 → **0,8** | 3,8 → **3,8** | 0 / 0 → **0 / 0** |
| pescaderia | 0,29 → **0,34** | 209 | 1,61 → **1,52** (-6 %) | 3,5 → **3,0** | 26,7 → **31,0** | 0 / 0 → **0 / 0** |
| casa | 0,16 → **0,23** | 134 | 0,27 → **0,29** (+7 %) | 0,6 → **0,7** | 1,0 → **3,6** | 0 / 0 → **0 / 0** |
| local_plaza | 0,11 → **0,26** | 143 | 0,29 → **0,27** (-7 %) | 0,7 → **0,7** | 2,7 → **2,6** | 0 / 0 → **0 / 0** |


- **Ningún tirón de sombreadores al jugar en las zonas**: en G0 cada zona compilaba 1 + 1 en el primer minuto; ahora
  0. La carga con ventana tarda de 1 a 6 s más en el servidor porque ahí se compila lo que antes salía jugando (con
  una tarjeta de video son milisegundos); el cuadro congelado más largo (de 4,6 a 10,5 s en el servidor) es al
  armar la escena, con la pantalla de carga encima.
- **CPU del juego**: de 6 a 24 % menos por cuadro en las zonas y la pescadería (la gente que no se ve se anima
  menos seguido); ningún cuadro de más de 50 ms. Al revisar la medición apareció que toda la gente que no se ve se
  ponía al día en el mismo cuadro, cada 0,2 s (un pico pequeño, pero evitable): ahora cada persona lo hace en su
  propio momento (prueba nueva; la medición final está en G9).
- **La primera vez de cada efecto** (`tests/medir_efectos.tscn`, el barrio en Media): las compilaciones al dibujar
  bajan de 14 a 7 (la vuelta de la cámara, el cliente y la lluvia ya no compilan nada); quedan el pescado en la mano
  (2), el contorno (2), las manos con herramientas (2) y el confeti (1). En Baja, 0 antes y después.
- **Pendiente**: en la pescadería todavía se compilan 12 + 36 en el primer minuto de juego (antes 14 + 40), con lo que aparece en el local después de entrar (clientes, empleados y pedidos).
  Con `medir_que_compila=1` (desde la ronda 2 de la revisión dice qué se dibuja por primera vez, también fuera de la
  pantalla): de los cinco momentos del primer minuto en que compila, dos coinciden con la llegada de un cliente (su
  cuerpo, su sombra y su globo, todavía fuera de la pantalla) y en los otros tres no aparece ni cambia nada que se
  dibuje; con la misma cantidad cada vez (2 al dibujar y 6 al preparar). No se arregla agregando cosas al
  precalentado: queda para verlo en un PC con tarjeta de video (aquí cada compilación es por software).
- Memoria de video: de 0 a 2 % más.

#### Capturas
`docs/arte/antes_despues/fase12/G2/`: la pantalla de carga al entrar al barrio desde el menú (con su avance) y el
barrio ya cargado, en español y en inglés (`en/`).

### G3: la tarjeta de video ✅
#### Qué se hizo
- **Sombras por calidad** (D-230): en Media la sombra del sol usa 2 cortes (el primero, de 9 m, deja nítidos el
  puesto y la fila) en vez de 4; en Baja 1 y desde Alta 4. La sombra de cada persona (una cápsula que no se ve)
  solo se dibuja hasta 15 m en Baja, 30 en Media, 45 en Alta y siempre en Ultra.
- **Partículas por calidad** (D-229): en Baja el 45 % (la lluvia, 630 gotas de 1.400), en Ultra el 130 %; las que
  avisan de algo (confeti, destellos, polvo al trabajar) no cambian.
- **Efectos caros a media resolución** (D-231): oclusión ambiental y luz rebotada a media resolución salvo en
  Ultra; en Media, la oclusión más liviana.
- **El sol se mueve una vez por minuto de juego** (D-232): antes, cada cuadro hacía recalcular la luz del cielo.
- **Atlas de reflejos de 4 sondas** (D-233; `project.godot`): con las 64 de fábrica los interiores usaban cerca de
  250 MB más de memoria de video que las zonas.
- **Bordes** (D-234): se comparó FXAA, MSAA 2×, MSAA 4× y TAA con gente caminando frente a la cámara
  (`tests/capturar_bordes.tscn`): FXAA en Baja y MSAA en las demás; TAA no (deja estelas en lo que se mueve).
- **Lo que ya estaba y se revisó**: lo fijo de cada zona unido en mallas grandes (Fase 11), los rangos de
  visibilidad que ya había (el empedrado, las tablas del muelle, los pájaros y las partículas) y las matas, cables
  y marcas del piso en mallas unidas.
  `tests/medir_dibujo.tscn` muestra de qué se componen las llamadas de dibujo: ninguna pieza repetida suelta pasa
  de unas pocas, así que MultiMesh no ahorra (los 7 pájaros por zona se quedan como están, D-253). Las
  transparencias: la neblina es la de distancia (no volumétrica), las partículas de ambiente son pocas y pequeñas
  y el vidrio solo está en vitrinas y ventanas.
- **Respaldo OpenGL**: el barrio en las cuatro condiciones con `--rendering-driver opengl3`
  (`docs/arte/antes_despues/fase12/G3/opengl/`): sin cierres ni errores de script (al salir, el motor avisa de
  dos texturas sin liberar, como siempre en ese modo); sin oclusión ni resplandor, como siempre en ese modo.
- Herramientas: `tests/medir_dibujo.tscn` y `tests/capturar_bordes.tscn`.

#### Pruebas nuevas (`tests/graficos_tests.gd`)
Partículas por calidad (y las que avisan, iguales); el sol se mueve una vez por minuto de juego; la sombra de la
gente según la distancia y la calidad, y la memoria de reflejos.

#### Medición (G0 → G3, llamadas de dibujo en el servidor)
| Escena | Renderizador | Calidad | Llamadas de dibujo (sombras) | Objetos | Triángulos | Memoria de video (MB) | Objetos del motor | FPS en el servidor |
|---|---|---|---|---|---|---|---|---|
| plaza calle | Forward+ | medio | 254 (116) → **204** (66) (-20 %) | 914 → **863** | 224.301 → **203.029** | 312 → **312** (+0 %) | 4.311 → **4.320** | 2,4 → **2,8** |
| plaza calle | Forward+ | bajo | 177 (39) → **165** (27) (-7 %) | 835 → **823** | 189.554 → **187.801** | 248 → **248** (+0 %) | 4.311 → **4.320** | 3,8 → **4,2** |
| plaza llena | Forward+ | medio | 310 (155) → **244** (89) (-21 %) | 1.156 → **1.089** | 279.928 → **256.281** | 317 → **317** (+0 %) | 4.746 → **4.755** | 2,3 → **2,2** |
| barrio calle | Forward+ | medio | 248 (116) → **202** (70) (-19 %) | 915 → **869** | 194.000 → **151.413** | 306 → **306** (+0 %) | 3.880 → **3.891** | 2,6 → **2,7** |
| barrio calle | Forward+ | bajo | 170 (38) → **170** (38) (+0 %) | 836 → **836** | 126.750 → **126.715** | 242 → **242** (+0 %) | 3.885 → **3.891** | 3,9 → **3,8** |
| plaza calle | OpenGL | medio | 258 (0) → **207** (0) (-20 %) | 914 → **863** | 224.429 → **203.157** | 77 → **75** (-3 %) | 4.304 → **4.313** | 2,6 → **2,7** |
| plaza calle | OpenGL | bajo | 179 (0) → **167** (0) (-7 %) | 835 → **823** | 189.682 → **187.929** | 56 → **56** (+0 %) | 4.304 → **4.313** | 10,2 → **9,3** |
| plaza llena | OpenGL | medio | 314 (0) → **247** (0) (-21 %) | 1.156 → **1.089** | 280.056 → **256.409** | 81 → **81** (+0 %) | 4.739 → **4.748** | 2,1 → **1,4** |
| barrio calle | OpenGL | medio | 253 (0) → **207** (0) (-18 %) | 915 → **869** | 194.128 → **151.541** | 68 → **68** (+0 %) | 3.873 → **3.889** | 3,2 → **2,7** |

- **En Media, de 20 a 21 % menos llamadas de dibujo** en las zonas: la sombra del sol con 2 cortes en vez de 4 baja
  las llamadas de sombras de 155 a 89 en la plaza llena (310 → **244** en total) y de 116 a 66-70 en la calle de la
  plaza y del barrio. En Baja la sombra ya tenía un corte: solo baja la sombra de la gente lejana (177 → 165 en la
  plaza; igual en el barrio, donde no hay gente lejos). Lo mismo con OpenGL (314 → 247).
- Los triángulos bajan con los cortes de sombra (cada corte dibuja otra vez lo que proyecta sombra); la memoria de
  video de las zonas no cambia (el atlas de reflejos más chico es de los interiores: ver G9).
- Los FPS del servidor (dibujo por software) no cambian de forma que diga algo.

#### Bordes (capturas en `docs/arte/antes_despues/fase12/G3/bordes/`)
En las capturas con gente caminando (`G3/bordes/`), con MSAA 2× y 4× los postes, las rejas y las letras de los letreros quedan nítidos; FXAA suaviza un poco todo; TAA deja todo más borroso (las letras pequeñas de "La 33" y las rayas de la cortina se pierden) y, con la cámara o la gente en movimiento, deja estelas. En el servidor, la plaza llena en Media con cada forma de suavizar: FXAA 258 llamadas, 336 MB y 3,1 FPS; MSAA 2× 258 llamadas, 350 MB y 2,9 FPS; MSAA 4× 258 llamadas, 403 MB y 1,8 FPS; TAA 258 llamadas, 360 MB y 2,5 FPS. Las llamadas de dibujo no cambian; la memoria y los FPS del servidor (dibujo por software) no dicen cuánto cuesta cada una en una tarjeta de video: con la Prueba de rendimiento en su PC se ve si MSAA pesa (si pesa, Gráficos avanzados → Bordes → FXAA).

### G4: personajes ✅
#### Qué se hizo
- En `assets/descargas/` no están Kenney Mini Characters ni los personajes de Quaternius (siguen en la lista de
  descargas): se mejoraron los propios (D-235). Manos con cuatro dedos y pulgar; cara con cejas, boca y tres
  expresiones (sonrisa, enojo y boca abierta) que siguen el ánimo que el juego ya calcula, y la boca se mueve al
  regatear; peinados nuevos (rizos y trenzas), ropa por tipo (cuello de la blusa, camisa estampada del turista,
  tirantes del regateador, corbata del exigente, collar, carné del inspector, cintas reflectivas del domiciliario)
  y zapatos con suela y punta. El jugador usa el mismo modelo.
- Una malla y un material por persona, el mismo esqueleto (los gestos de la Fase 11 siguen sirviendo) y la misma
  cápsula de choque.
- **Cada cliente distinto** (D-236): tono propio de la camisa del color de su tipo, a veces a rayas; gorro o
  pañoleta a veces y de otro color; nadie calvo salvo algunos regateadores; los empleados, el inspector, el
  domiciliario y el ladrón con su uniforme.
- **Nadie atraviesa a nadie en las filas** (D-237): en la calle, quien pasa junto a la fila se corre hacia las
  fachadas y quien espera da un paso corto al frente (solo el dibujo: el punto de entrega no cambia); en la
  pescadería los puestos de la fila quedan a 0,9 m o más y cada cliente mira la vitrina desde una casilla libre.

#### Pruebas nuevas
El cuerpo (dedos, cara, zapatos, una malla y un material, el mismo esqueleto), las expresiones según el ánimo, la
variedad sin perder el color del tipo, quien pasa junto a la fila de la carretilla y los puestos de la pescadería.

#### Capturas (`docs/arte/antes_despues/fase12/G4/`)
Un cliente de cada tipo, los empleados, el inspector, el domiciliario y el ladrón, antes (G0) y después, de cuerpo
entero y de cerca.

### G5: el puesto de trabajo ✅
#### Qué se hizo
- **Pescado y hielo** (D-238): los 9 pescados con agallas, brillo en el ojo, piel mojada, aletas con grosor (de 1 a
  1,3 cm; antes de 6 a 8 mm), los bigotes del bagre caídos sobre el hielo y el salmón plateado (su carne rosada
  en postas y filetes); hielo translúcido con trozos picados encima en la carretilla y la vitrina.
- **La carretilla y la pescadería**: portacuchillos y una pesa colgante con su dial; la sombrilla al costado (antes
  tapaba la pizarra de precios desde el puesto); la vitrina con un tubo de luz; zócalo de azulejo blanco con
  cenefa turquesa y dos afiches en la pescadería.
- **Globos cortos** (D-239): el pedido (y el tipo de cliente solo en el primero de la fila) con la paciencia como
  una barra de color debajo (antes "Paciencia 71 %"); con los colores para daltonismo, naranja y azul.
- **Textos de la pescadería que se leen** (D-240): el letrero dice "PESCADERÍA" en una línea; "LISTA DE TAREAS" y
  "Teléfono" al doble de tamaño; DOMICILIOS en blanco con contorno.

#### Pruebas nuevas
El pescado mojado, el hielo picado (y que se esconde sin hielo), la tabla, el portacuchillos, la pesa y la
vitrina con luz; los globos cortos con la barra (y sus colores para daltonismo).

#### Capturas (`docs/arte/antes_despues/fase12/G5/`)
Los 9 pescados enteros y en cortes, antes (G0) y después; el trabajo en la tabla, la carretilla y la vitrina en
las capturas de las zonas e interiores (`G9/`).

### G6: los pendientes de arte ✅
#### Qué se hizo
- **Pendientes de las Fases 11 y 12** (D-241): el contorno de lo que se señala se calcula según hacia dónde mira
  cada cara (el palo de la sombrilla ya no se ve gordo); las copas se doblan desde el tronco y las lonas de la
  plaza se mecen; los botes suben y bajan con las olas; el pescado del regateo va en la mano; de noche las
  siluetas de la ciudad son más oscuras que el cielo y tienen ventanas encendidas; las barras del modo construir
  son compactas; las salpicaduras de lluvia solo caen sobre piso parejo y el piso mojado tiene charcos; la mano
  izquierda va en el trapero; tubería y tablero eléctrico en el local abandonado; el fondo de la plaza con salida
  a la calle. (La moto del domiciliario se puso y se quitó en la revisión: dentro de la pescadería quedaba en la
  puerta y se atravesaba.)
- **Se quitó la zona de pruebas** que quedaba en medio de la calle del barrio desde la Fase 1 (una rampa, seis
  escalones, una caja y una pared): eran bloques de prueba, no del juego; nada los usaba.
- **Pisos, árboles y montañas** (D-248): el desgaste de los pisos en una malla por zona, siempre por debajo de lo
  pintado (asfalto con parches, manchas de aceite y grietas; andenes con juntas, manchas, grietas y hojas; en los
  pisos que ya tenían su dibujo, el pasillo de la plaza, Girón y Noruega, solo manchas, grietas y hojas), copas de
  árbol en grupos con huecos, el guayacán con racimos más grandes y montañas de Noruega distintas entre sí.
- **Frentes de la ferretería y del local en venta** (D-249; sin tapar sus letreros, de cerca y desde 8 y 12 m,
  `G6/frente_*.jpg`) y **letreros noruegos** con una línea en el idioma del jugador (D-250).
- **El HUD se esconde con un menú abierto** (D-242) y "✓ Elegida" se lee en el resumen del día.

#### Pruebas nuevas
Lo de la calle (contorno, viento, botes, siluetas de noche, sin la zona de pruebas, charcos), lo de la gente
(regateo, trapero, domiciliario) y lo del local (tubería y tablero, moto, barras del modo construir); el HUD con
los menús; el desgaste de los pisos en las cinco zonas (una malla sin sombra ni choques) y los frentes del barrio.

### G7: luz y color ✅
#### Qué se hizo
- **Color por zona y lluvia** (D-243): Floridablanca menos expuesta y con más contraste y color, Noruega con más
  contraste y color, la plaza con menos neblina; con lluvia el día es más oscuro, con más contraste y menos color
  (antes era una neblina lechosa casi tan clara como el sol).
- **Interiores** (D-244): las ventanas tienen marco, travesaños, alféizar y dos reflejos en el vidrio; las lámparas
  ya alumbraban (Fase 11).
- **Vida en las ventanas** (D-251): cortinas de colores y matas en las ventanas de Floridablanca.
- **Nitidez con FSR** (D-252): se deja en 0,25 (`docs/arte/antes_despues/fase12/G7/fsr/`: 100 %, FSR 1 al 75 % con
  nitidez 0, 0,25 y 0,6, y FSR 2).

#### Pruebas nuevas
Con lluvia cada zona es más oscura, con más contraste y menos color; las ventanas de la pescadería con marco y
reflejos; los letreros noruegos con su línea traducida.

### G8: opciones gráficas completas ✅
#### Qué se hizo
- **Calidad Personalizada y Gráficos avanzados** (D-245): Opciones → "Más…" (al lado de la calidad) abre cada
  parte por separado: sombras del sol, sombras de la gente, oclusión ambiental, luz rebotada, bordes, resplandor,
  reflejos, partículas, neblina, distancia de dibujo y gente decorativa (nunca los clientes). Cada parte tiene su
  ayuda (qué hace y cuánto pesa) en una línea que sigue al foco. Se aplica sin reiniciar. Elegir de Baja a Ultra
  pone cada parte en su nivel; cambiar una parte deja "Personalizada". Las opciones guardadas de antes toman las
  partes de su calidad.
- La escala 3D, el método de escalado, el límite de FPS, la sincronización vertical y el campo de visión siguen en
  Opciones, ahora con su ayuda corta (D-254).
- Cabe en la Steam Deck con el texto al 120 % (el panel va a cuatro columnas si hay ancho; si no, a dos). Opciones
  va a lo ancho solo si cabe de verdad (se mide con sus textos), y en el modo construir la lista de la derecha no
  se monta sobre las otras tarjetas con el texto grande (D-256, D-257).

#### Pruebas nuevas
Cada calidad pone sus partes y cambiar una deja Personalizada; las partes se guardan y cargan (y las opciones de
antes toman las de su calidad); la neblina, la distancia de dibujo y la gente decorativa en la escena (los
clientes nunca se esconden y las sombras de la gente siguen su opción); el panel y Opciones caben en la Steam Deck
al 120 %, la ayuda sigue al foco y todos sus textos existen en español e inglés.

#### Capturas
`docs/arte/antes_despues/fase12/G8/`: Opciones, Accesibilidad y Gráficos avanzados en la Steam Deck al 120 %
(`deck_120/`); a 1280×720 en `G9/interfaz/`.

### G9: cierre del bloque ✅
#### Antes y después (G0 → final, en el servidor, la máquina sin otras pruebas)
| Escena | Renderizador | Calidad | Llamadas de dibujo (sombras) | Objetos | Triángulos | Memoria de video (MB) | Objetos del motor | FPS en el servidor |
|---|---|---|---|---|---|---|---|---|
| plaza calle | Forward+ | medio | 254 (116) → **220** (68) (-13 %) | 914 → **879** | 224.301 → **296.266** | 312 → **329** (+5 %) | 4.311 → **4.830** | 2,4 → **2,7** |
| plaza calle | Forward+ | bajo | 177 (39) → **170** (27) (-4 %) | 835 → **828** | 189.554 → **200.314** | 248 → **266** (+7 %) | 4.311 → **4.830** | 3,8 → **4,1** |
| plaza llena | Forward+ | medio | 310 (155) → **258** (93) (-17 %) | 1.156 → **917** | 279.928 → **414.437** | 317 → **350** (+10 %) | 4.746 → **5.265** | 2,3 → **3,4** |
| barrio calle | Forward+ | medio | 248 (116) → **212** (72) (-15 %) | 915 → **879** | 194.000 → **169.531** | 306 → **308** (+1 %) | 3.880 → **4.362** | 2,6 → **2,9** |
| barrio calle | Forward+ | bajo | 170 (38) → **179** (39) (+5 %) | 836 → **845** | 126.750 → **143.237** | 242 → **244** (+1 %) | 3.885 → **4.359** | 3,9 → **4,5** |
| plaza calle | OpenGL | medio | 258 (0) → **223** (0) (-14 %) | 914 → **879** | 224.429 → **296.394** | 77 → **106** (+38 %) | 4.304 → **4.823** | 2,6 → **2,8** |
| plaza calle | OpenGL | bajo | 179 (0) → **172** (0) (-4 %) | 835 → **828** | 189.682 → **200.442** | 56 → **87** (+55 %) | 4.304 → **4.823** | 10,2 → **9,6** |
| plaza llena | OpenGL | medio | 314 (0) → **261** (0) (-17 %) | 1.156 → **917** | 280.056 → **414.565** | 81 → **136** (+68 %) | 4.739 → **5.258** | 2,1 → **2,3** |
| barrio calle | OpenGL | medio | 253 (0) → **217** (0) (-14 %) | 915 → **879** | 194.128 → **169.659** | 68 → **74** (+9 %) | 3.873 → **4.352** | 3,2 → **3,9** |

Carga y tirones (con ventana, en el servidor; compilaciones "al dibujar / al preparar la escena": las de al dibujar son los tirones de la primera vez):

| Lugar | Carga (s) | Congelado más largo (ms) | Compilaciones al cargar | Al entrar (2 s) | En 60 s de juego | Memoria de video (MB) | Nodos |
|---|---|---|---|---|---|---|---|
| barrio | 11,20 → **15,40** | 9.250 | 16 / 35 → **29 / 47** | 0 / 0 → **0 / 0** | 1 / 1 → **0 / 0** | 306 → **315** (+3 %) | 1.027 → **1.190** |
| plaza | 10,63 → **14,55** | 8.880 | 16 / 29 → **26 / 40** | 0 / 0 → **0 / 0** | 1 / 1 → **0 / 0** | 314 → **343** (+9 %) | 1.369 → **1.565** |
| giron | 9,10 → **15,24** | 8.130 | 15 / 29 → **26 / 40** | 0 / 0 → **0 / 0** | 1 / 1 → **0 / 0** | 317 → **330** (+4 %) | 1.311 → **1.489** |
| floridablanca | 10,45 → **14,29** | 9.067 | 16 / 29 → **26 / 40** | 0 / 0 → **0 / 0** | 1 / 1 → **0 / 0** | 307 → **323** (+5 %) | 1.109 → **1.305** |
| noruega | 12,64 → **15,73** | 10.521 | 20 / 37 → **30 / 48** | 0 / 0 → **0 / 0** | 1 / 1 → **0 / 0** | 308 → **324** (+5 %) | 1.193 → **1.408** |
| local | 9,18 → **12,07** | 5.688 | 12 / 32 → **24 / 52** | 0 / 0 → **0 / 0** | 0 / 0 → **0 / 0** | 632 → **188** (-70 %) | 888 → **1.080** |
| pescaderia | 13,10 → **15,14** | 10.007 | 15 / 40 → **27 / 60** | 0 / 0 → **0 / 0** | 14 / 40 → **10 / 30** | 668 → **226** (-66 %) | 1.093 → **1.311** |
| casa | 7,69 → **9,96** | 4.181 | 8 / 24 → **20 / 44** | 0 / 0 → **0 / 0** | 0 / 0 → **0 / 0** | 617 → **170** (-72 %) | 706 → **891** |
| local_plaza | 6,89 → **10,82** | 4.869 | 8 / 24 → **20 / 44** | 0 / 0 → **0 / 0** | 0 / 0 → **0 / 0** | 624 → **179** (-71 %) | 622 → **807** |

CPU del juego por cuadro, sin dibujar (`--headless`, 60 s a velocidad normal):

| Lugar | Carga (s) | Congelado más largo (ms) | Promedio (ms) | 1 % más lento (ms) | Peor cuadro (ms) | Cuadros de más de 50 ms (al entrar / en 60 s) |
|---|---|---|---|---|---|---|
| barrio | 0,37 → **0,45** | 329 | 0,53 → **0,53** (+0 %) | 1,2 → **1,2** | 21,8 → **19,9** | 0 / 0 → **0 / 0** |
| plaza | 0,46 → **0,69** | 539 | 0,87 → **0,81** (-7 %) | 2,9 → **2,5** | 43,0 → **19,8** | 0 / 0 → **0 / 0** |
| giron | 0,49 → **0,77** | 594 | 0,63 → **0,54** (-14 %) | 2,1 → **1,4** | 27,2 → **22,7** | 0 / 0 → **0 / 0** |
| floridablanca | 0,31 → **0,54** | 403 | 0,90 → **0,78** (-13 %) | 3,3 → **7,5** | 31,4 → **27,1** | 0 / 0 → **0 / 0** |
| noruega | 0,34 → **0,61** | 479 | 0,86 → **0,76** (-12 %) | 3,5 → **3,9** | 30,3 → **20,2** | 0 / 0 → **0 / 0** |
| local | 0,15 → **0,29** | 174 | 0,32 → **0,31** (-3 %) | 0,8 → **0,7** | 3,8 → **5,4** | 0 / 0 → **0 / 0** |
| pescaderia | 0,29 → **0,41** | 247 | 1,61 → **1,56** (-3 %) | 3,5 → **3,0** | 26,7 → **37,1** | 0 / 0 → **0 / 0** |
| casa | 0,16 → **0,34** | 170 | 0,27 → **0,30** (+11 %) | 0,6 → **0,6** | 1,0 → **2,6** | 0 / 0 → **0 / 0** |
| local_plaza | 0,11 → **0,25** | 130 | 0,29 → **0,27** (-7 %) | 0,7 → **0,6** | 2,7 → **2,5** | 0 / 0 → **0 / 0** |

**La primera vez de cada efecto** (`tests/medir_efectos.tscn`, el barrio; compilaciones "al dibujar / al preparar"; final, con la pantalla de carga y el precalentado como en el juego):

| Efecto | Media, G0 | Media, final | Baja, G0 | Baja, final |
|---|---|---|---|---|
| vuelta | 4 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| pescado | 2 / 2 | 2 / 2 | 0 / 1 | 0 / 1 |
| cliente | 1 / 1 | 0 / 0 | 0 / 1 | 0 / 0 |
| destellos | 0 / 1 | 0 / 1 | 0 / 1 | 0 / 1 |
| confeti | 1 / 0 | 1 / 0 | 0 / 0 | 0 / 0 |
| dinero | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| flecha | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| contorno | 3 / 6 | 2 / 5 | 0 / 5 | 0 / 4 |
| manos | 2 / 5 | 2 / 5 | 0 / 4 | 0 / 4 |
| lluvia | 1 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| **en total al dibujar** | **14** | **7** | **0** | **0** |

- **Llamadas de dibujo**: plaza llena en Media **258** (G0: 310; -17 %); el único que sube es el barrio en Baja, +5 %
  (170 → 179: el desgaste del piso y los frentes); el más alto, 261 de 450 (meta: no más de 10 % sobre G0 ni sobre 450). ✅
- **CPU del juego por cuadro** (sin dibujar, 60 s a velocidad normal; meta: que no suba): baja en las zonas de 7 a
  14 % (la plaza de 0,87 a 0,81 ms; Girón, Floridablanca y Noruega de 0,63 a 0,90 ms a 0,54 a 0,78 ms) y queda igual en
  el barrio (0,53 ms) y los interiores (0,27 a 1,56 ms); la casa pasa de 0,27 a 0,30 ms, del tamaño del ruido de la
  medición en el servidor. Ningún cuadro de más de 50 ms en los 60 s; el 1 % más lento sube en Floridablanca (de 3,3 a
  7,5 ms, lejos de los 16,7 ms de 60 FPS).
- **Memoria de video** (meta: no más de 15 % sobre G0): con Forward+, el renderizador del juego en los equipos de las
  metas, la plaza llena pasa de 317 a 350 MB (**+10 %**), la calle de la plaza +5 a +7 % y el barrio +1 %; los
  interiores bajan de unos 620 a 670 MB a 170 a 230 MB (-66 a -72 %, por el atlas de reflejos de D-233). Con OpenGL
  (el respaldo para equipos sin Vulkan) sube más en proporción, porque ahí se parte de poco: la plaza llena de 81 a
  136 MB (+68 %; la calle de la plaza +29 a +31 MB, el barrio +6 MB). Es la gente nueva de G4 (más triángulos y las
  caras con expresiones en cada persona): queda en "Pendiente" (D-259).
- **Carga y tirones**: al entrar, 0 compilaciones en todos los lugares; en el primer minuto de juego, **0 en las
  zonas** (G0: 1 + 1 en cada una) y en la pescadería 10 al dibujar y 30 al preparar (G0: 14 y 40; ver G2). La carga
  con ventana tarda de 10 a 16 s en el servidor (G0: de 7 a 13): lo que antes se compilaba jugando ahora se compila
  detrás de la pantalla de carga (con una tarjeta de video son milisegundos).
- Los FPS del servidor (dibujo por software, de 1 a 10) no dicen nada de un PC con tarjeta de video: las metas de
  60 FPS (GTX 1050), 40 en la Steam Deck y Baja a 720p con gráficos integrados se comprueban con la Prueba de
  rendimiento (G1) en esos equipos (ver "Pendiente").

#### Capturas finales (`docs/arte/antes_despues/fase12/G9/`)
Las mismas vistas de G0 (las 5 zonas en 4 condiciones, los 4 interiores de día y de noche y el trabajo en primera
persona) con el juego final, y las hojas de comparación antes | después de día de cada lugar en `G9/comparacion/`;
la interfaz en `G9/interfaz/`.

#### Revisión independiente
**Ronda 1 (G3 a G8 y lo último): G3 y G7 pasan; G4, G5, G6 y G8 no** (un alto, cinco medios y varios bajos). Sin
cierres y sin partidas ni opciones viejas que no carguen. Todo lo alto y medio se corrigió, con pruebas nuevas:
- **Alto (G6)**: el frente nuevo de la ferretería tapaba su letrero (solo asomaban la F y la A). La cortina se quitó
  y la cornisa va encima de la fachada, detrás del plano del letrero (captura `G6/frente_ferreteria.jpg`).
- **Medios**: con "Gente decorativa: Poca" o "Distancia de dibujo" elegidas antes de entrar, la zona no las aplicaba
  (los vendedores y los kits se arman después): ahora la zona las aplica al terminar de armarse (G8). La moto del
  domiciliario quedaba en la puerta de la pescadería y se atravesaba: se quitó (adentro del local no tenía lugar; se
  lo reconoce por el casco, la caja y las cintas). La caja de la cortina del local en venta tapaba el precio: se
  quitó (`G6/frente_local_en_venta.jpg`). El letrero de la pescadería se partía en "PESCAD" / "ERÍA" y la franja
  tapaba la segunda línea: ahora va en una línea, por encima de la franja (G5). El tono de la camisa acercaba a la
  señora del sancocho y la influenciadora, y al matrimonio y el exigente: varía la mitad y una prueba mide que
  ningún par de tipos se confunda (G4).
- **Bajos corregidos**: el desgaste del piso cruzaba la línea amarilla de Floridablanca y repetía las juntas de los
  pisos que ya tienen su dibujo (el pasillo de la plaza, las piedras de Girón, las tablas y las losas de Noruega):
  ahora queda debajo de la pintura y sin juntas sobre esos pisos (y sin tapas de alcantarilla repetidas);
  "Mayorista de pescado" quedaba cortado por el toldo noruego; los toldos de Floridablanca nunca salían (se
  quitaron y se corrigió D-251); la ayuda de "Distancia de dibujo" prometía más de lo que hace.
- **Bajos que quedan anotados**: la gente nueva cuesta más (de 4.214 a 9.116 triángulos por persona y la memoria
  de video de la plaza con 30 personas de 316 a 347 MB, dentro de la meta: ver la medición); quien pasa junto a la
  fila puede rozar un instante a quien espera (0,42 m de centro a centro; nadie queda trabado ni dentro de una
  pared); las rayas y los tirantes del regateador quizá quedan dentro de la barriga (sospecha, no visto); una
  calidad guardada fuera de la lista (por ejemplo 99) carga como Personalizada (antes, como Ultra).

**Ronda 2 (las correcciones de la ronda 1 y el montaje): no pasa por dos medios; todo corregido, con pruebas nuevas.**
Las tres baterías pasaron (graficos 1.290, fase12 1.518 y fase11 1.326 bien); sin cierres y sin partidas ni opciones
viejas que no carguen. Lo que encontró y cómo se corrigió:
- *Medio*: en el modo construir con el texto al 140 % a 1080p, la lista de la derecha se montaba sobre la tarjeta de
  arriba (71 px) y sobre el catálogo (24 px); en la Steam Deck al 140 % y a 1080p al 120 %, sobre la tarjeta de
  arriba. Ahora la tarjeta de arriba nunca llega a la columna de la lista (con el texto grande es más angosta y más
  alta) y la lista va a su altura de siempre si cabe; si no, entre la tarjeta de arriba y el catálogo (D-256). Una
  prueba lo mide a 1080p y en la Steam Deck, al 100, 120 y 140 %, en español e inglés y con un mueble elegido.
- *Medio*: desde la calle, el faldón del toldo de la ferretería tapaba la mitad de arriba de "FERRETERÍA" desde más
  de 4 m (la carretilla está a unos 12). Medido con la letra de verdad (mayúsculas de 30 cm; con su contorno llegan a
  unos 2,38 m), el borde del toldo inclinado ya quedaba a 2,30 m. Ahora la lona arranca 2 cm por encima de donde
  estaba la tabla plana del toldo (2,45 m) y sube hacia la pared con menos inclinación, con un faldón de 4 cm: las
  mayúsculas se ven desde cualquier distancia y la tilde hasta unos 10 m (D-249). Una prueba lo calcula con la letra
  del letrero desde 2,5 hasta 30 m, y `tests/capturar_frentes.tscn` captura también desde 8 y 12 m
  (`G6/frente_ferreteria_8m.jpg` y `frente_ferreteria_12m.jpg`).
- *Bajos corregidos*: a 1080p con el texto al 115 % la vista ancha de Opciones no cabía (se elegía con un ancho fijo
  de 1.600 y mide unos 1.700): ahora se elige midiendo el panel con sus textos (D-257); derecha desde "Más…" saltaba a
  los botones de abajo (ahora va a "Modo de ventana" en la vista ancha y se queda con una opción por fila); abrir un
  lugar con F6 en el editor se anotaba en el registro como la Prueba de rendimiento (ahora solo cuenta mientras se
  mide). Pruebas nuevas: las flechas de verdad en Opciones, el desgaste del piso bajo la pintura (la línea amarilla y
  los trazos del eje), sin juntas del desgaste sobre los pisos con dibujo propio, el letrero noruego por encima del
  faldón de su toldo y el modo construir con el texto grande.
- *Bajos que quedan*: la prueba de las camisas pasa justa (0,093 contra 0,09): ese umbral es el que separa los
  tipos, así que falla si el tono los acerca más. La sospecha de que el desgaste parpadee de lejos con OpenGL no se
  vio en una captura del barrio en ese modo.

**Ronda 3 (pasa: ni altos ni medios; tres bajos, corregidos).** Las tres baterías pasaron (graficos 1.301, fase12
1.519 y fase11 1.326 bien), sin cierres. El revisor midió el modo construir en 120 casos (1080p y Steam Deck; 100, 120
y 140 %; español e inglés; pescadería y casa; con y sin mueble; ratón, teclado y mando; un mensaje largo) sin que nada
se monte, leyó "FERRETERÍA" entera desde 4, 8 y 12 m (con la tilde) y comprobó que cada prueba nueva falla si se quita
su corrección. Los bajos y cómo se corrigieron:
- Al cambiar el idioma con Opciones abierto no se volvía a medir el ancho (al 115 %, de inglés a español, la vista
  ancha se salía): ahora se mide otra vez dos cuadros después del cambio (D-257), con su prueba.
- Con las flechas o la cruceta, izquierda y derecha sacaban el foco de la lista hacia los botones de abajo (venía de
  antes; en la Steam Deck, A ahí arrancaba la Prueba de rendimiento): ahora, con una opción por fila, el foco se queda
  y, en la vista ancha, va a la opción de al lado en la misma fila ("Modo de ventana" vuelve a "Más…"). Una prueba
  pulsa izquierda y derecha en cada opción a 1080p y en la Deck.
- La prueba del toldo calculaba el faldón con la fórmula y no fallaba si el dibujo volvía a lo de antes: ahora mide
  los vértices de la malla que de verdad se dibuja delante del letrero.

#### Pendiente del bloque
- Correr la Prueba de rendimiento en una GTX 1050 (Media, 1080p), en un PC con gráficos integrados (Baja, 720p) y en
  la Steam Deck, y pegar los resultados: con ellos se ajusta lo que haga falta en el orden acordado (luz rebotada,
  reflejos, distancia de sombras, oclusión a media resolución, partículas, gente decorativa, distancia de dibujo y,
  al final, la escala con FSR) y la calidad automática.
- Con OpenGL (el respaldo para equipos sin Vulkan), la memoria de video de la plaza llena sube de 81 a 136 MB por la
  gente nueva (D-259); si un equipo con OpenGL va justo, un nivel de detalle para la gente lejana.
- Los packs de la lista de descargas mejorarían personas, muebles, botes, frutas, árboles e íconos.

## Paso 5: ritmo, progresión y balance ✅

### Qué se hizo
- **Medir la partida completa con el robot** (D-197): el robot de la partida completa sigue cada noche la lista de misiones en orden (guarda para la compra que pide la próxima misión; compra mejoras con lo que sobra o si la misión las pide; contrata a quien hace falta; conoce cada zona nueva; amuebla y abre la segunda pescadería), guarda siempre la plata del pescado de mañana, empieza sin logros de otras partidas y anota cada novedad (misión, logro, herramienta, empleado, primer mueble de cada clase, zona, lugar, evento y temporada) con el tiempo de juego a velocidad normal más 45 s de menús por día. El antes y el después usan el mismo robot y la misma semilla; como dos corridas con la misma semilla no salen idénticas, el después se repitió con otras dos semillas.
- **Dos cuentas de las novedades** (revisión del Paso 5): "todas las novedades", como las anota el robot, y "solo lo nuevo", sin las metas de contar, los logros ni las temporadas que vuelven (y un lugar nuevo cuenta al llegar). Lo que pasa en el mismo minuto es un solo momento. `tools/balance/curvas_ritmo.py` hace las dos cuentas y el gráfico marca en gris los tramos de más de 45 minutos sin nada nuevo.
- **Metas cercanas entre las compras grandes** (D-196), solo con datos (`data/missions`, `data/locals`, `data/zones`, `data/furniture`) y textos nuevos en español e inglés:
  - misiones nuevas: "Clientela fija" (250 pescados, en la plaza mientras se ahorra para el local), "Manos extra" (2 empleados), "Equipo profesional" (9 mejoras), "Pescadería en la plaza" (la segunda pescadería, en el local de la plaza que ya existía), "Lo mejor de la ferretería" (14 mejoras) y, al final de la lista, metas de contar que se cumplen solas por el camino: "Cara conocida" (400 clientes), "Buena atención" (el ayudante vende 250 pescados), "Domicilios a toda hora" (100), "Clientela grande" (1.600 clientes), "Pescadería con historia" (35 días) y "Conocido en toda la ciudad" (2.100 clientes); "Local impecable" (3 inspecciones aprobadas, ya existía) también pasó al final, porque depende de cuándo llega el inspector y antes de la casa tapaba la compra siguiente. Sus metas están puestas para que caigan en medio de los ahorros más largos: amoblar la primera pescadería, la casa, amoblar la segunda y el permiso de Noruega;
  - orden: Girón antes de la casa; Floridablanca, la segunda pescadería, las mejoras y Noruega antes de las metas de contar (así el resumen de la noche muestra la compra que viene mientras se ahorra para ella), y justo después de Noruega, "Rey del salmón" (qué hacer allá);
  - precios: local de La Esperanza $400 (antes $450), vitrina pequeña $180 ($240), casa $1.200 ($2.000), Floridablanca $300 ($600), local de la plaza $400 ($1.100; pide tener arreglado el de La Esperanza), lavaplatos $100 ($140), Noruega $1.300 ($3.000); premio de renovar $120 ($80); la primera misión de domicilios pide 4 (10);
  - comprar algo que pide una misión y venderlo enseguida no deja ganancia (D-072): la segunda pescadería paga $40 y la casa $120, y esa plata pasó a "Clientes exigentes" ($280) y "Clientela grande" ($300), que caen justo antes de amoblar la segunda pescadería.
- **El resumen dice qué pide la misión**: "Misión: Compre el permiso de exportación para vender en Noruega ($1300.00) · premio $500.00" (antes solo el nombre) y, si todavía no tiene la reputación que pide la compra, también la dice ("$1300.00; pide reputación 4.8"); en el mapa, un local listo dice "Valor de venta".
- **Informe** `docs/balance/RITMO.md` con la tabla de antes y después (las dos cuentas, tres semillas), las curvas (`dinero.png`, `novedades.png`) y el detalle día por día (`ritmo_antes.md`, `ritmo_despues.md` y dos semillas más en `ritmo_despues_semilla7.md` y `ritmo_despues_semilla3.md`).
- Al medir apareció un problema del robot que también le puede pasar a una persona: gastando toda la plata en muebles se quedó sin pescado, los clientes se fueron y la reputación cayó a 0. El robot ahora guarda la plata del pescado; en el Paso 7 el juego avisa al comprar muebles si no queda para el pescado.

### Antes y después (robot de la partida completa)
| | Antes | Después | Después (semilla 7) | Después (semilla 3) |
|---|---|---|---|---|
| Días jugados | 98 | 58 | 59 | 61 |
| Horas de juego | 17:25 | 10:16 | 10:25 | 10:48 |
| Novedades | 69 | 88 | 91 | 89 |
| Momentos con novedad (uno cada) | 41 (25 min) | 60 (10 min) | 58 (11 min) | 58 (11 min) |
| La mitad de las veces, en menos de | 9 min | 10 min | 10 min | 10 min |
| Tramo más largo sin novedad | 194 min | 35 min | 43 min | 32 min |
| Tramos de más de 45 min | 4 (54, 173, 172, 194) | 0 (ninguno) | 0 (ninguno) | 0 (ninguno) |
| Solo lo nuevo: momentos (uno cada) | 31 (34 min) | 41 (15 min) | 38 (16 min) | 40 (16 min) |
| Solo lo nuevo: tramo más largo | 376 min | 59 min | 54 min | 64 min |
| Solo lo nuevo: tramos de más de 45 min | 4 (54, 173, 64, 376) | 2 (54, 59) | 1 (54) | 3 (64, 48, 54) |
| Días con menos de $20 al cerrar | 0 | 0 | 0 | 0 |
| Plata más alta guardada | $3050 | $1452 | $1525 | $1600 |
| Permiso de la plaza | 0:43 (día 4) | 0:22 (día 2) | 0:43 (día 4) | 0:32 (día 3) |
| Compra del local | 2:31 (día 14) | 1:47 (día 10) | 2:20 (día 13) | 2:09 (día 12) |
| Pescadería abierta | 4:09 (día 24) | 3:06 (día 18) | 3:26 (día 20) | 3:17 (día 19) |
| Casa propia | 9:10 (día 52) | 6:30 (día 37) | 6:29 (día 37) | 6:30 (día 37) |
| Noruega | 17:03 (día 96) | 9:54 (día 56) | 9:42 (día 55) | 9:54 (día 56) |

Contando todas las novedades, ningún tramo pasa de 45 minutos con ninguna de las tres semillas (el más largo, de 32 a 43 minutos) y hay un momento con algo nuevo cada 10 u 11 minutos (antes, cada 25). Contando solo lo nuevo (sin las metas de contar, los logros ni las temporadas que vuelven) hay algo nuevo cada 15 o 16 minutos (antes, cada 34, con tramos de 173 y 376 minutos), pero quedan de uno a tres ahorros de 48 a 64 minutos por semilla: en la plaza antes del local, entre Girón y la casa y antes de Noruega; en cada uno cae al menos una meta de contar con su aviso y su premio (ver Pendiente). La plata no se queda corta (ningún día cierra con menos de $20) ni se acumula antes de Noruega (lo más, de $1.452 a $1.600, la noche del permiso; antes, $3.050). La casa llega en unas 6,5 horas (día 37) y Noruega en unas 10 (día 55 o 56). Para llegar ahí hicieron falta catorce versiones de los datos (D-196; el detalle, en `docs/balance/RITMO.md`).

### Los pendientes de los Pasos 1 y 2 (resueltos al montar el paso sobre el bloque de gráficos)
- **El robot ya no compra cada mejora apenas le alcanza** (pendiente del Paso 1): desde este paso sigue la lista de
  misiones: ahorra para la compra que pide la próxima y solo compra mejoras con lo que sobra o cuando una misión
  las pide (D-197). La compra del local pasó del día 14 (2 h 31 min, con el robot del Paso 0) a los días 9 a 11 (de 1 h 37 min a 1 h 58 min) con el robot y el juego
  finales.
- **Con los precios de fábrica casi nadie dice "caro"** (pendiente del Paso 2, D-246): la tolerancia de precio va
  de 1,0 a 1,3 del precio de referencia (antes de 0,95); está en `data/game_balance.gd`. Un cliente habitual ya
  nunca dice "caro" a los precios de fábrica; los que pagan menos de lo normal (el regateador, el restaurantero y
  el mercado de la semana) a veces sí, y así el precio sigue importando. Con los datos de cada zona, en el barrio
  pasa de 1 de cada 5 clientes a 1 de cada 14 y en la plaza de 1 de cada 5 a 1 de cada 10. Con el robot de la primera hora (ocho semillas, el día 1 en el barrio sin tocar los
  precios), 12 de 156 clientes dijeron "caro" (1 de cada 13); con la tolerancia de antes, 33 de 176 (1 de cada
  5). Detalle en `docs/balance/RITMO.md`.
- La partida completa se midió otra vez con el juego final (ver "Paso 11: cierre").

### Pruebas nuevas
- `tests/fase12_tests.gd`: las misiones tienen sus textos en español e inglés, un orden distinto cada una, una meta que el juego sabe contar y lo que piden existe; cada línea de los textos tiene sus columnas (una coma sin comillas partía el inglés); Girón y Floridablanca cuestan menos que la casa y Noruega es la meta más cara; después de la casa van primero las compras, Noruega incluida, y después las metas de contar (ninguna tapa una compra en el resumen); una partida vieja conserva sus misiones cumplidas y sigue con la primera que falta; comprar lo que pide una misión y venderlo enseguida no deja ganancia; un local vendido cuenta para la misión que lo pedía; el resumen de la noche dice qué pide la misión, cuánto cuesta y su premio (y cómo va una misión de contar).
- `tests/fase6_tests.gd`: la prueba del modo construir usa el precio de la vitrina de los datos; el local listo de la plaza pide primero arreglar el de La Esperanza y cuesta más por metro cuadrado que el abandonado.
- `tests/fase8_tests.gd`: comprar el local abandonado cumple su misión y, con él arreglado, el local de la plaza cumple la de la segunda pescadería; la línea de la misión en el resumen.
- Revisión 2 (`tests/fase12_tests.gd`): "Rey del salmón" va justo después de Noruega; las metas de clientes van de menor a mayor; ninguna descripción de misión termina en paréntesis; el resumen dice la reputación que falta (y no la dice si ya la tiene) y "desde" en "Su propio local"; muchas misiones o logros cumplidos de una vez se avisan juntos y caben en la fila de avisos.
- Todas las pruebas: 2295 OK, 0 fallos (el registro solo tiene los avisos esperados de las pruebas que dañan partidas a propósito).

### Problemas encontrados al cerrar
- La suite completa encontró que, con el local de la plaza a $400 (el mismo precio que el abandonado y ya listo), se podía comprar primero ese y saltarse la renovación: una prueba de la Fase 6 pedía que el local listo costara más. En vez de subirle el precio (alargaba el ahorro de la mitad del juego por encima de 45 minutos), ahora pide tener arreglado el de La Esperanza: es para la segunda pescadería, y el mapa lo dice (dato nuevo `requires_completed_local` en `data/locals/`; ese local se compra desde el mapa). El robot ya lo compraba en ese orden, así que la medición no cambia.
- Con la casa a $1.300, una de las tres semillas tardó 54 minutos en juntarla después de la última novedad: ese ahorro cae en Semana Santa, cuando el pescado del mayorista sube un 15 % y el robot (que no sube sus precios) gana la mitad que otros días. La casa bajó a $1.200 (y su premio a $120, para que comprarla y venderla siga sin dejar ganancia).
- En la corrida siguiente, con una semilla "Local impecable" (3 inspecciones aprobadas) se cumplió el día 55: como iba antes de la casa, el resumen la mostró como próxima misión durante semanas y el robot se saltó la segunda pescadería (quedó un tramo de 54 minutos antes de Noruega). Pasó al final de la lista, con las metas de contar. En esa misma corrida, esperar las 6 entregas de la primera misión de domicilios tomó 48 minutos: ahora pide 4.
- Con eso, otra semilla pasó 47 minutos entre llegar a Girón y la misión del ayudante (300 pescados), mientras juntaba para la casa: ahora pide 250 y cae en medio de ese ahorro.

### Capturas (`docs/fases/fase12/paso5/`)
La lista de misiones con las metas cercanas, el resumen del día con la próxima misión, lo que pide y su premio, y la segunda pescadería en el local de la plaza (`tests/capture_ritmo.tscn`; tomadas de nuevo con los datos finales).

### Rendimiento
`tools/arte/medir.sh`: plaza llena **310 de 450** llamadas de dibujo (Forward+, Media; 155 de sombras) y 314 (OpenGL); plaza calle 254 (Baja 177), barrio 248 (Baja 170). Es lo mismo que en los Pasos 1 a 4: el paso solo cambió datos, textos y menús, no escenas. Los FPS del servidor (1,0 a 2,6, sin tarjeta de video) no sirven; se miden en el PC con F3.

### Revisión independiente
**Ronda 1: no pasa** (2 problemas medios y varios bajos). Lo que encontró y cómo se corrigió:
- **Comprar la segunda pescadería y venderla enseguida dejaba $310** (y la casa, $20): rompía la regla de la Fase 9 de que comprar y vender no da ganancia (D-072). Ahora el premio por comprar algo listo no pasa del 10 % de su precio (la segunda pescadería paga $40 y la casa $120; un local listo se vende al 90 %) y la plata pasó a "Clientes exigentes" ($280) y "Clientela grande" ($300). Una prueba compra y vende cada local que pide una misión y revisa que no deje ganancia.
- **"Ningún tramo de más de 45 minutos" dependía de contar las metas de contar como novedad**: contando solo lo nuevo, antes de Noruega quedaban de 75 a 86 minutos ahorrando $1.800 sin nada que ver ni comprar, y el promedio contaba por separado lo que pasa en el mismo minuto. Además, mientras se ahorraba para Noruega el resumen de la noche mostraba una meta de contar y no el permiso, y los documentos decían que el robot sigue "el objetivo de la pantalla" (sigue la lista de misiones). Se corrigió así: Noruega cuesta $1.300 y su misión va antes de las metas de contar (el resumen la muestra mientras se ahorra); el informe cuenta de las dos maneras y por momentos (`tools/balance/curvas_ritmo.py` hace las dos cuentas y el gráfico marca en gris los tramos sin nada nuevo); D-196, D-197, `RITMO.md` y el GDD dicen qué sigue el robot. Contando solo lo nuevo todavía quedan ahorros de 48 a 64 minutos (de uno a tres por semilla, cada uno con una meta de contar en medio): están dichos en `RITMO.md` y en lo pendiente.
- **Bajos, corregidos**: una partida vieja que vendió el local de la plaza ya no se queda trabada en "Pescadería en la plaza" (un local vendido cuenta para su misión); "Buena atención" dice pescados (cuenta pescados, no clientes); "Como nuevo" ya no dice "o listo para amoblar"; el resumen dice qué pide la misión, cuánto cuesta y su premio ("Misión: Compre el permiso de exportación para vender en Noruega ($1300.00) · premio $500.00"); en el mapa, un local listo dice "Valor de venta" (no "Valor después de renovar"); la fase ya no habla de un letrero en la plaza (ese local se compra en el mapa); `BALANCE.md` con Floridablanca a $350, la cuenta vieja de misiones (17 y $2.190) y el requisito del local de la plaza; `RITMO.md` con los tramos del "antes" bien ubicados y la advertencia de que dos corridas con la misma semilla no salen iguales; el error del motor que imprimía `fase12_tests.gd` al revisar un pescado ya borrado.
- **Bajos que quedan anotados**: una partida vieja recibe de una vez las misiones nuevas que ya cumplió (la de Noruega, 9 misiones y $1.195, con muchos avisos juntos), y la casa o el local de la plaza comprados a los precios viejos ahora se venden al 90 % del precio nuevo. No rompe nada y solo pasa una vez.
- **Lo que no mide el robot** quedó en los límites de `RITMO.md`: lo que pasa después de Noruega, un jugador más lento (el robot tarda 4 s por pescado, entrega sin apuntar y pone los muebles sin el modo construir) y uno que trabaja en las zonas (el robot pasa casi todos los días en su pescadería).

**Ronda 2: pasa** (solo bajos). El revisor jugó otra partida completa con el robot (semilla 21: 62 días y 10 h 58 min; contando todas las novedades, algo nuevo cada 11 minutos y el tramo más largo de 43; contando solo lo nuevo, un ahorro de 54 minutos antes de Noruega, como dice el informe), cargó 7 partidas de la Fase 10 y 4 guardadas con la base, revisó la lista de misiones y el resumen a 1280×800 con el texto al 120 % en los dos idiomas y midió el rendimiento (310 de 450). Lo que encontró y cómo se corrigió:
- **La noche en que se compraba Noruega, el resumen ya no hablaba de Noruega**: mostraba una meta de contar ("Entregue 100 domicilios") durante 52 minutos. "Rey del salmón" (vender 50 kg en Noruega) va ahora justo después del permiso, así que esa noche el resumen dice qué hacer allá.
- **El resumen no decía la reputación que pide una compra**: con 4,6 de reputación se juntaban los $1.300 de Noruega y el mapa no dejaba comprar (pide 4,8). Ahora, si todavía no la tiene, la dice ("($1300.00; pide reputación 4.8)"); "Su propio local" dice "desde $400.00" (antes "0/1").
- **Una partida vieja perdía avisos**: la de Noruega de la Fase 10 cumple de una vez 9 misiones y 5 logros, y la fila de avisos guarda 6 (se veían 7 y se perdían 7). Cuando son más de tres, salen las dos primeras y un aviso con las demás y sus premios ("Y 7 misiones más cumplidas (premios: $405.00). Véalas en Esc → Misiones y logros."); lo mismo con los logros.
- **Textos**: "Buena atención" es ahora una orden que dice quién vende ("Haga que su ayudante de mostrador venda 250 pescados"). En el resumen quedaban dos paréntesis seguidos ("Atienda a 1.600 clientes (en total) (1540/1600)", y lo mismo con la tecla de "Con ñapa" y de "Su propio local"): esas descripciones ya no terminan en paréntesis ("Use F para dar 10 ñapas al regatear", "Abra el mapa con Tab y compre un local") y los números de cuatro cifras van sin punto, como el avance ("Atienda a 1600 clientes en total (1540/1600)"). En la lista, "Cara conocida" (400 clientes) va antes de las de 1600 y 2100.
- **Documentos**: `docs/balance/BALANCE.md` tenía los números viejos de la casa ($130 de premio y $1.170 de venta; son $120 y $1.080) y un comentario del robot decía que sigue "el objetivo de la pantalla" (sigue la lista de misiones): corregidos.
- **Se deja como está (anotado)**: contratar a los dos primeros empleados y despedirlos enseguida deja $55 una sola vez (no se puede repetir, y bajar esos premios movería lo medido); lo comprado a los precios viejos se vende al 90 % del precio nuevo (la casa comprada a $2.000, en $1.080; el local de la plaza comprado a $1.100, en $360); y, contando solo lo nuevo, los ahorros de 48 a 64 minutos (pendiente). El orden nuevo de las misiones no cambia lo medido: las que se movieron van después de Noruega, donde el robot termina.

### Pendiente
- Probar el ritmo con jugadores (Paso 9): si los tramos que el robot cubre con metas de contar se sienten como algo nuevo, y cuánto tarda una persona en cada compra.
- Contando solo lo nuevo quedan ahorros de 48 a 64 minutos (en la plaza antes del local, entre Girón y la casa y antes de Noruega; de uno a tres por semilla): se vuelven a medir en el Paso 11 con los clientes, las temporadas y los eventos del Paso 6.
- Una partida vieja recibe de una vez las misiones nuevas que ya cumplió (ahora con los avisos juntos), y la casa o el local de la plaza comprados a los precios viejos se venden al 90 % del precio nuevo ($1.080 y $360: $720 y $630 menos que antes del Paso 5).
- Contratar a los dos primeros empleados y despedirlos enseguida deja $55 una sola vez.
- El robot compra primero las mejoras más baratas (el triciclo llega tarde), no decora y no sube los precios: una persona puede ir más rápido o más lento.
- La partida a Noruega quedó más corta que la meta provisional del GDD (25–30 h): ver D-196. Lo que pasa después de Noruega no se midió.

## Paso 6: variedad ✅

### Qué se hizo
- **Clientes con pedidos distintos** (D-199, `data/customers/`): la **señora del sancocho** (postas de bocachico, bagre o cachama; paciente y con buena propina), el **chef de restaurante** (filetes de pargo o corvina muy frescos; paga más y espera menos) y el **mercado de la semana** (2 o 3 pescados enteros o limpios del mismo; paga un poco menos). Cada zona tiene sus pesos: la señora del sancocho llega más al barrio y a la plaza, el chef a Floridablanca y a Noruega, y el mercado de la semana a la plaza.
- **La quincena** (D-199): un día de pago cada 15 días (desde el día 14). Llega un 25 % más de gente, con un poco más de ganas de comprar, y más clientes del mercado de la semana. Se anuncia como las otras temporadas: en el resumen de la noche anterior y en el aviso de la mañana. Si cae el mismo día que una fiesta, gana la fiesta (`priority` nuevo en `data/seasons/`).
- **Temporadas que cambian cómo se juega** (D-198): cada temporada puede cambiar quién llega, qué tan seguido pasa cada evento y cuánto pide cada cliente (`customer_weights`, `event_chances` y `quantity_bonus` en `data/seasons/`). En Semana Santa llegan familias que compran para la semana y señoras del sancocho, casi no hay matrimonios y cada cliente pide un pescado más (menos el regateador, que así sigue regateando y pidiendo la ñapa, y la influenciadora); en la Feria hay el doble de turistas y de ladrones y más influenciadoras; en la temporada del bacalao, más restauranteros y chefs. La tabla está en `docs/balance/BALANCE.md`.
- **Eventos también en la pescadería** (D-200): la organizadora de un matrimonio y la influenciadora llegan también a la pescadería, con la misma probabilidad que en la calle y según la temporada. El pedido del matrimonio dice que lo que falte se pide por el teléfono. Los eventos que solo tienen sentido en la calle (ladrón, competencia, bus de turistas) siguen allá.
- **Medir la variedad**: el robot de la partida completa anota cada día lo que tuvo de distinto (eventos, noticias del mercado, temporada, lluvia y los tipos de cliente que hicieron la fila), y `tools/balance/variedad_dias.py` compara dos corridas.

### Antes y después (robot, misma semilla)
Dos partidas del robot de la carretilla a la casa (semilla 12, 36 días cada una): "antes" con el juego del Paso 5 y "después" con este paso (`docs/balance/variedad_antes.md` y `variedad_despues.md`, con sus `.json`). Se midió antes de los últimos ajustes del Paso 5 (precios de la casa y de las misiones, que no cambian quién llega ni qué eventos pasan); el Paso 11 vuelve a medir con el juego final. "Cosas distintas" cuenta, en cada día, los eventos, las noticias del mercado, la temporada, la lluvia y cada tipo de cliente que llegó; "parecido" es qué parte de esas cosas se repite al día siguiente (sin contar la lluvia).

**Días 5 a 20** (la plaza y el comienzo de la pescadería):

| | Antes | Después |
|---|---|---|
| Cosas distintas por día (promedio) | 6,2 | 7,6 |
| Tipos de cliente por día (promedio) | 4,3 | 6,0 |
| Eventos por día (promedio) | 0,75 | 0,81 |
| Días con un evento o una temporada | 56 % | 56 % |
| Parecido entre un día y el siguiente | 54 % | 56 % |

**Días en la pescadería** (18 antes, 17 después):

| | Antes | Después |
|---|---|---|
| Cosas distintas por día (promedio) | 5,3 | 7,9 |
| Tipos de cliente por día (promedio) | 4,6 | 6,8 |
| Eventos por día (promedio) | 0 | 0,47 |
| Días con un evento o una temporada | 17 % | 47 % |
| Parecido entre un día y el siguiente | 78 % | 65 % |
| Clases de cosas distintas en todo el tramo | 12 | 19 |

Lo que más cambió es la pescadería: antes no pasaba ningún evento allá (de la hora 4 a la 12 de la partida los días se parecían mucho) y ahora casi la mitad de los días traen un matrimonio, una influenciadora o una temporada, y llegan más tipos de cliente. En los días 5 a 20, cada día trae más cosas distintas (más tipos de cliente), pero el parecido entre un día y el siguiente casi no cambia (54 % y 56 %): los clientes nuevos llegan casi todos los días, así que también se repiten. Lo que hace distinto un día de otro en ese tramo siguen siendo los eventos, las noticias del mercado y las temporadas.

Ejemplo del día 20 (en la pescadería): antes, exigente, habitual, regateador, turista, oferta de corvina y escasez de pargo; después, la organizadora del matrimonio con su pedido, habitual, regateador, mercado de la semana y turista.

### Pruebas nuevas
- `tests/fase12_tests.gd`: la quincena cae cada 15 días y, si coincide con una fiesta, gana la fiesta; tiene su nombre y su explicación en los dos idiomas; los clientes nuevos llegan en sus zonas; en Semana Santa llegan más familias y piden un pescado más, pero el regateador y la influenciadora no, y si no alcanza para el de más, el cliente lleva lo que pensaba llevar; cada tipo de cliente tiene su ropa (delantal terracota la señora del sancocho, chaqueta negra y delantal blanco el chef, que no se confunde con el restaurantero de blanco, bolsa de mercado el mercado de la semana); en la Feria hay más ladrones (en 2.000 días simulados); en la pescadería pueden llegar el matrimonio y la influenciadora, y nada de la calle; la organizadora del matrimonio hace la fila con su pedido de varios pescados y su pedido dice que lo que falte se pide por el teléfono.

### Capturas (`docs/fases/fase12/paso6/`)
Semana Santa en la plaza, desde detrás de la carretilla (familias que piden varios pescados), el aviso de la quincena en la mañana y la organizadora del matrimonio en la pescadería (`tests/capture_variedad.tscn`). `4_ropa_clientes.jpg`: los tipos de cliente con su ropa, después de la ronda 2 (el chef de chaqueta negra junto al restaurantero de blanco).

### Rendimiento
Plaza llena (el peor caso de `tools/arte/medir.sh`): **310 de 450** llamadas de dibujo (Forward+, Media; 155 de sombras) y 314 (OpenGL), lo mismo que en el Paso 5 (los clientes nuevos no suman llamadas). La medición completa, con todos los pasos, está en el Paso 10. Los FPS del servidor (0,8 y 1,0, sin tarjeta de video y con otras pruebas corriendo) no sirven; se miden en el PC con F3.

### Revisión independiente
**Ronda 1 (Pasos 6 y 7 juntos): en el Paso 6, solo bajos.** Lo que encontró y cómo se corrigió:
- La víspera de la quincena, el resumen se contradecía ("Mañana empieza: Quincena. Hoy pagaron la quincena…"): la explicación ya no dice "hoy" ("Día de pago: llega más gente y con más ganas de comprar.").
- En Semana Santa no había regateo ni ñapa en toda la semana: cada cliente pedía un pescado más y el regateo (con su ñapa) solo pasa cuando el cliente lleva uno. Ahora el regateador y la influenciadora no piden uno más (`CustomerSpawner.season_extra`, con su prueba).
- Los clientes nuevos se parecían a otros (la señora del sancocho llevaba el mismo pañuelo que la vecina habitual, el mercado de la semana no llevaba bolsa y el chef no tenía chaqueta): ahora cada uno tiene su ropa (delantal terracota, bolsa de mercado, chaqueta blanca con delantal oscuro), y una prueba revisa que ningún tipo de cliente quede sin ropa propia.
- El GDD no hablaba de los clientes nuevos ni de la quincena: ya están en la tabla de clientes y en las temporadas.
- Opinión de balance (no es un error): con los clientes nuevos, el chef y la señora del sancocho, en una corrida del robot la pescadería ganó un 15 % más por día ($108 → $125). Se vuelve a medir con la partida completa en el Paso 11; los números del balance no se tocan fuera del Paso 5.

**Ronda 2 (Pasos 6 y 7 juntos): PASA, solo bajos.** Comprobó las correcciones de la ronda 1 (la víspera de la quincena, el regateo en Semana Santa, la ropa de la señora del sancocho y del mercado de la semana, el GDD). Lo que encontró en el Paso 6 y cómo se corrigió:
- Los avisos de temporada no decían lo que cambia para el jugador: el de Semana Santa ahora dice que casi todos llevan un pescado más y el de la Feria que hay el doble de ladrones en la calle ("cuide la carretilla"), en los dos idiomas.
- En Semana Santa, con la carretilla variada (2 o 3 de cada especie), el mercado de la semana y el restaurantero compraban menos que un día normal: pedían 3 o 4, no alcanzaba y el pedido bajaba a uno. Ahora, si no alcanza para el de más, el cliente lleva lo que pensaba llevar y solo si tampoco alcanza baja a uno (`world/customer_spawner.gd`, con su prueba).
- El chef y el restaurantero se veían casi iguales (los dos con chaqueta blanca de cocina; solo cambiaba el delantal, que en la fila apenas se nota): ahora el chef lleva chaqueta negra con botones claros y delantal blanco, y el restaurantero sigue de blanco. La prueba de la ropa revisa que una chaqueta sea oscura y la otra clara.

### Pendiente
- Probar con jugadores (Paso 9) si la variedad se nota y si las temporadas piden prepararse distinto.

## Paso 7: comodidad ✅

### Qué se hizo
- **Autoguardado al terminar cada día** (D-201): la partida se guarda apenas termina el día, antes del resumen, y el resumen dice que ya quedó guardada (o que se intentará otra vez). Si el juego se cierra en el resumen (o se cae), al abrirla se sigue con el día siguiente en el lugar que el resumen proponía, y el menú principal y la lista de partidas dicen ese día (y la lista, ese lugar). Antes, lo ganado ese día se perdía si se cerraba antes de elegir dónde trabajar mañana.
- **Modo construir: deshacer, rotar y mover sin perder dinero** (D-202): Z (LT en el mando) deshace lo último hecho desde que se entró (comprar, vender, mover o cambiar el piso). Lo comprado en esta misma vez se vende por lo que costó; lo de antes, al 80 % como siempre. Al salir se olvida lo hecho (así no se puede comprar, salir y vender al precio completo). Rotar (R) y mover (clic sobre un mueble) ya no costaban; ahora se pueden deshacer.
- **Menos pasos en lo repetitivo** (D-203): el mayorista muestra el último pedido con lo que cuesta hoy y un botón lo repite hasta donde alcancen el espacio y la plata: primero el hielo (sin hielo el pescado se daña en la tarde), después el pescado, y los limones solo hasta tener los del pedido (los que sobran quedan en la carretilla y siguen en el pedido). Se usa una vez por visita (un doble clic no compra dos veces) y, en la calle, después de un día en la pescadería (donde no se compra hielo) lleva el hielo que falta. Al comprar muebles avisa si no queda para el pescado de siempre (lo que le pasó al robot en el Paso 5).
- **Empleados con órdenes claras** (D-204): en Empleados, en la fila del ayudante, se elige qué hace: "Solo la fila" o "La fila y los domicilios" (la de fábrica: cuando no hay nadie en la fila prepara los domicilios y los deja en la canasta, sin llevarse el pescado que todavía necesita alguien de la fila). El domiciliario dice sobre su cabeza si está esperando pedidos o cuántos hay por preparar, y el tablero dice cuándo vuelve cuando sale a repartir; el objetivo no le pide al jugador el domicilio que ya está preparando el ayudante.
- **Todos los menús con teclado y con mando** (D-205): el modo construir se usa también con el teclado solo (coma y punto: mueble; Re Pág y Av Pág: categoría; Enter: colocar o levantar; Retroceso: cancelar; Z: deshacer). Esas teclas son fijas y salen en la ayuda del modo construir; si en Cambiar teclas se elige una de ellas para otra acción, el juego dice que es fija y la acción que la usa, y una tecla guardada por una versión anterior que ahora choca con ellas vuelve a la de fábrica (el aviso de la mañana lo dice una vez). Cada menú abre con el foco adentro, las flechas y la cruceta no lo sacan del menú, y Esc o B lo cierran.

### Cuánto trabajo se ahorra
| Qué | Antes | Ahora |
|---|---|---|
| Comprar el pedido de siempre en el mayorista | unos 9 clics (cada especie, hielo y limones) | 1 clic ("Repetir el último pedido") |
| Comprar un mueble por error | se vendía al 80 % (se perdía el 20 %) | Z lo deshace y devuelve todo |
| Cerrar el juego en el resumen del día | se perdía lo ganado ese día | ya quedó guardado |
| Domicilios con el ayudante (robot de un día, 4 días en la pescadería, 4 segundos por pescado como una persona; 3 corridas de cada orden) | "Solo la fila": de 8 a 13 domicilios entregados (los prepara el jugador) y de 8 a 10 cancelados | "La fila y los domicilios": de 17 a 21 entregados y de 2 a 7 cancelados; el ayudante preparó de 27 a 38 pescados de los domicilios y la ganancia de los 4 días pasó de $458–$548 a $591–$736 |

La medición es con `tests/bot_day.tscn -- 4 4 tienda_empleados` (con `solo_fila` al final para la otra orden): 4 días en los que el robot tarda 4 segundos en cada pescado. Los números cambian entre corridas por el clima, porque un restaurante puede pedir varios pescados de una especie que ya no hay, y porque un domicilio cuenta como entregado solo si va completo (lo que se alcanzó a mandar de uno incompleto se paga al cerrar). En la primera versión de este informe el comando decía `-- 4 300`, pero el segundo número es cuántos segundos tarda el robot en cada pescado, no la duración del día: con 300 el robot casi no atiende y el ayudante queda casi solo (de 0 a 4 domicilios entregados con "La fila y los domicilios" y ninguno con "Solo la fila", con 13 a 20 cancelados). Por eso el revisor no podía repetir las cifras; las de antes (8 contra 19 entregados) eran de una sola corrida a 4 segundos. En ninguna corrida hubo errores.

### Los pendientes del Paso 1 (resueltos al montar el paso sobre el bloque de gráficos)
- **Con el texto al 130–140 % en la Steam Deck** (D-255): el resumen, la ferretería y el mayorista no caben en la
  altura de la pantalla con la letra al máximo; se desplazan solos hasta el botón enfocado con el mando o el
  teclado (y con la rueda). Una prueba enfoca el último botón de cada uno al 140 % y comprueba que queda a la vista.
- **El tablero de dos filas con el mando** (D-247): izquierda y derecha se quedan en su fila; arriba y abajo
  cambian de fila (antes, en la punta de una fila, derecha saltaba a la otra fila y parecía que se perdía el foco).

### Pruebas nuevas
`tests/fase12_tests.gd` (sección del Paso 7): el día se guarda al terminar y se sigue al abrir la partida en el lugar que proponía el resumen (y el menú principal y la lista de partidas dicen el día siguiente); deshacer comprar, vender, mover y el piso sin perder plata, y que lo comprado antes de entrar se vende al 80 %; repetir el pedido compra lo mismo (y lo que no alcanza, no), primero el hielo, y repetirlo dos veces no compra limones de más; las dos órdenes del ayudante (en la fila del ayudante, y Empleados cabe en la Steam Deck con tres empleados), el estado del domiciliario y la hora de vuelta en el tablero; el ayudante no se lleva para un domicilio el pescado que necesita la fila; el objetivo no pide el domicilio del ayudante; cada acción tiene su nombre en Cambiar teclas, las nuevas no chocan, una tecla fija no se puede asignar y una tecla vieja que choca vuelve a la de fábrica; cada menú del juego abre con el foco adentro, se navega con flechas, cruceta y Tab sin salirse, y se cierra con Esc y con B. Ronda 2: un doble clic en repetir no compra dos veces y el botón vuelve al abrir otra vez; en la calle, un pedido de la pescadería lleva el hielo que falta; los limones que sobran siguen en el pedido; en la pescadería dice que las neveras y vitrinas están llenas; la lista de partidas dice el lugar de mañana; el ayudante guarda el pescado de quien va llegando a la fila; el mensaje de la orden lleva su punto; una tecla vieja que ahora es fija se avisa una sola vez; y la prueba de la Steam Deck abre Empleados y el mayorista también en inglés. `tests/fase6_tests.gd`: vender la caja comprada antes de entrar al modo construir devuelve el 80 %.

### Capturas (`docs/fases/fase12/paso7/`)
El mayorista con "Repetir el último pedido", el modo construir con el teclado (y el aviso de deshacer), Empleados con las órdenes del ayudante, y el estado del domiciliario con los domicilios por preparar en el tablero (`tests/capture_comodidad.tscn`).

### Rendimiento
Plaza llena (el peor caso de `tools/arte/medir.sh`): **310 de 450** llamadas de dibujo (Forward+, Media; 155 de sombras) y 314 (OpenGL), lo mismo que en el Paso 6: deshacer, repetir el pedido y las órdenes de los empleados no dibujan nada en la calle. La medición completa, con todos los pasos, está en el Paso 10. Los FPS del servidor (1,1 y 1,0, sin tarjeta de video y con otras pruebas corriendo) no sirven; se miden en el PC con F3.

### Revisión independiente
**Ronda 1 (Pasos 6 y 7 juntos): en el Paso 7, no pasa** (dos medios). Lo que encontró y cómo se corrigió:
- **Empleados no cabía en la Steam Deck con el ayudante contratado** (1.103 px de alto en una pantalla de 1.000): la orden del ayudante pasó a su propia fila (dos botones en lugar de la descripción) y su explicación al mensaje de abajo. La prueba de la Steam Deck ahora abre Empleados con los tres empleados contratados (en la ronda 2 también en inglés: antes solo lo hacía en español).
- **"Repetir el último pedido" con poca plata dejaba la carretilla sin hielo** (compraba primero todo el pescado): ahora compra primero el hielo.
- Bajos, corregidos: al seguir una partida guardada al final del día se repetía el mismo lugar aunque el resumen proponía otro (por ejemplo, una pescadería que ya no podía abrir): ahora se usa la misma elección del resumen. El menú principal decía "Continuar (día 6)" y la partida abría en el 7 (también al reemplazar o borrar): ahora dice el 7. El "vuelve en X min" del domiciliario nunca se veía (se esconde mientras reparte): ahora lo dice el tablero. Repetir dos veces compraba limones de más: ahora compra solo los que faltan para el pedido. El ayudante se podía llevar para un domicilio un pescado que todavía necesitaba la fila: ahora no lo toma. Teclas: el mensaje decía que la Z la usaba "Deshacer" pero esas teclas no se pueden cambiar; ahora dice que es una tecla fija, y una tecla guardada por una versión anterior que choca con las nuevas vuelve a la de fábrica. "Domiciliario: pedidos por preparar: 2" llevaba dos veces los dos puntos: ahora "(2)".
- Anotado como pendiente (ya venía de antes): mientras el jugador prepara un pescado para el cliente de la caja, el ayudante no le ayuda con los otros pescados de ese cliente.

**Ronda 2 (Pasos 6 y 7 juntos): PASA, solo bajos.** Comprobó las correcciones de la ronda 1 (Empleados cabe en la Steam Deck con los tres empleados, 940 de 1.000 px, en español y en inglés; repetir con poca plata compra primero el hielo; la partida cerrada en el resumen sigue en el lugar que proponía; el tablero dice cuándo vuelve el domiciliario; los limones; las teclas fijas) y que las partidas viejas abren igual. Lo que encontró en el Paso 7 y cómo se corrigió:
- Un doble clic en "Repetir el último pedido" compraba dos veces (y el mensaje solo contaba la segunda): el botón se apaga después de usarlo y vuelve al abrir otra vez el mayorista.
- El ayudante se podía llevar para un domicilio el pescado de una clienta que todavía caminaba hacia la fila: ahora cuenta también a los que van llegando.
- Después de un día en la pescadería, "Repetir" en la calle no compraba hielo (allá el pedido no lo lleva): en la calle ahora compra el que falta para llenar la carretilla.
- Si sobraban limones, "Repetir" no los compraba (bien) pero tampoco los dejaba en el pedido, y al otro día ya no venían: ahora siguen en el pedido.
- En la pescadería, cuando no cabía más, decía "La carretilla está llena": ahora dice que las neveras y vitrinas están llenas (también el botón Comprar, que venía de antes).
- La lista de partidas decía el lugar del día que terminó (por ejemplo, la casa) y la partida abría en la calle: ahora dice el lugar que va a abrir.
- Faltaba un punto en "Orden del ayudante: …" y la descripción del ayudante hablaba de "la orden de abajo" antes de contratarlo, cuando abajo no hay nada: corregidos en los dos idiomas.
- Una tecla guardada que ahora es fija volvía a la de fábrica sin decir nada: el aviso de la mañana lo dice una vez.
- El documento decía que la prueba de la Steam Deck abría Empleados en inglés, pero solo lo hacía en español: ahora también en inglés. Las cifras de domicilios eran de una sola corrida y no se repetían (el revisor obtuvo 7 entregados y 17 cancelados en una corrida, y 1 y 15 en otra): se midió tres veces con cada orden y la tabla de arriba da los rangos y por qué varían.

### Pendiente
- Probar con jugadores (Paso 9) si las dos órdenes del ayudante se entienden y si "Repetir el último pedido" se usa.
- Ya venía de antes: mientras el jugador prepara un pescado para el cliente de la caja, el ayudante no le ayuda con los otros pescados de ese mismo cliente (se nota con el matrimonio de 5 pescados).
- Las teclas del modo construir son fijas: si hiciera falta cambiarlas, agregarlas a Cambiar teclas.

## Paso 8: accesibilidad e idiomas ✅

### Qué se hizo
- **Página Accesibilidad** (D-206): en Opciones, un botón "Accesibilidad" (al lado de "Cambiar teclas") abre una página con el tamaño del texto, mantener pulsado para trabajar, los colores para daltonismo, menos movimiento y destellos y los subtítulos. La sensibilidad del mando quedó junto a la del ratón. Así Opciones sigue cabiendo en la Steam Deck con el texto al 120 % (antes, con cuatro opciones más, había que desplazarse).
- **Colores para daltonismo** (D-207): cambia el verde de estado por azul y el rojo por naranja (se distinguen con cualquier tipo de daltonismo) solo donde el color dice "bien" o "mal": la paciencia de los clientes, el mueble del modo construir (cabe o no cabe), la gráfica y el libro de cuentas, el destello del minijuego, la inspección, las misiones cumplidas y (después de la revisión) la pizarra de precios, los pines del mapa, el mayorista y el tablero de obras. Las ayudas que nombran esos colores dicen azul y naranja con la opción. Los estados siguen llevando ícono, número o texto.
- **Menos movimiento y destellos** (D-208): el juego no tiene temblor de cámara; la opción quita la flecha que flota y gira, el pequeño rebote de los menús y el destello del minijuego (los aciertos se ven en los puntos y el texto, y se oyen).
- **Sensibilidad de la cámara**: la del ratón ya estaba; ahora también la del mando.
- **Subtítulos de los sonidos importantes** (D-209): apagados de fábrica; con la opción, el teléfono, el silbido del ladrón, el cliente que se va molesto, la multa y la fanfarria salen escritos ("[Suena el teléfono]") encima del aviso de abajo, hasta tres a la vez y unos 3,5 segundos cada uno.
- **Inglés completo y natural** (D-210): se revisó a mano todo el inglés nuevo de la Fase 12 (los consejos, el primer día, los clientes nuevos, los empleados, las misiones, la ayuda del modo construir) y se corrigió lo que sonaba traducido. Una prueba abre todos los menús en inglés a 1280×800 con el texto al 120 % y revisa que quepan y que ningún botón ni lista corte su texto. Los letreros de las fachadas (panadería, droguería...) quedan en español: son parte de la ciudad; los que sirven para jugar están traducidos.
- **Steam Deck**: la lista de lo que revisa Valve, cómo está el juego en cada punto y cómo se comprobó quedó en `docs/STEAM.md` (texto legible a 1280×800, los botones del mando en pantalla, todo con los controles por defecto, sin lanzadores externos, sin campos para escribir y por eso sin teclado en pantalla; el rendimiento en una Deck queda por medir). En la Deck las ayudas usan los nombres de sus botones (L1, R1, L2, R2, Vista y Menú) y no los de Xbox.

### Pruebas nuevas
`tests/fase12_tests.gd` (sección del Paso 8): las opciones nuevas se guardan y se cargan (y las partidas viejas sin ellas quedan como antes); la página Accesibilidad abre con el foco adentro, se navega con el mando y cabe en la Deck; los colores de estado cambian con la opción (y vuelven sin ella); menos movimiento quita la flecha que flota y el rebote; la sensibilidad del mando mueve la cámara más o menos; cada sonido importante saca su subtítulo solo con la opción, sin repetirse y sin pasar de tres; todos los menús caben en inglés a 1280×800 con el texto al 120 %; la Deck empieza en pantalla completa y con el texto grande, los botones del mando tienen nombre y no hay campos para escribir. Revisión ronda 1: con los colores para daltonismo cambian la pizarra (y su ayuda), los pines del mapa, la escasez del mayorista y la ayuda del modo construir, y sin la opción quedan como antes; en la Deck salen L1, R1, L2, Menú y Vista, también en las ayudas (R1 en vez del clic derecho). Ronda 2: la ayuda del mando, la del modo construir y "Cómo jugar" dicen los nombres de la Deck en español y en inglés (y los de Xbox sin ella); ningún texto lleva una marca de botón desconocida; el lote elegido del mapa conserva el color de su estado y lleva el anillo, con la opción y sin ella. Ronda 3: esa prueba corre de verdad (el corredor cuenta como fallo cada error de script); ningún lote tapa el nombre de un barrio en español ni en inglés, ni elegido; el resumen del día cabe a lo ancho en la Steam Deck al 140 %, y al 100 % queda como antes.

### Capturas (`docs/fases/fase12/paso8/`)
A 1280×800 con el texto al 120 %, como en la Steam Deck, en español y en inglés: la página Accesibilidad, Opciones, y la fila de clientes con la paciencia en los colores de siempre y con los colores para daltonismo y los subtítulos (`tests/capture_accesibilidad.tscn`).

### Rendimiento
Plaza llena (el peor caso de `tools/arte/medir.sh`): **310 de 450** llamadas de dibujo (Forward+, Media; 155 de sombras) y 314 (OpenGL), lo mismo que en el Paso 7: los subtítulos y los colores para daltonismo son interfaz y solo se dibujan cuando aparecen. La medición completa, con todos los pasos, está en el Paso 10. Los FPS del servidor (1,4 y 1,4, sin tarjeta de video y con otras pruebas corriendo) no sirven; se miden en el PC con F3.

### Revisión independiente
**Ronda 1 (no pasa: un medio y dos bajos).** El revisor comprobó Opciones y la página Accesibilidad, los subtítulos, el inglés, el mando en los menús y el rendimiento (310 y 314 llamadas). Lo que encontró y cómo se corrigió:
- *Medio*: la pizarra de precios seguía en verde, amarillo y rojo con los colores para daltonismo (`ui/price_menu.gd` tenía los colores fijos) y su ayuda decía "Verde… Rojo…". Ahora lo justo sale azul y lo muy caro naranja (el amarillo de "algo caro" queda: se distingue de los dos) y la ayuda dice esos colores con la opción. Se buscaron los demás textos que nombran colores: la ayuda del modo construir ("verde = cabe, rojo = no cabe") tenía el mismo problema y también tiene su versión; el minijuego no, porque su zona es siempre verde.
- *Bajo*: los pines del mapa, la oferta y la escasez del mayorista y las tareas terminadas del tablero de obras no cambiaban con la opción. Ahora sí; en el mapa, lo suyo pasa a blanco, porque con la opción el azul ya dice "se puede comprar".
- *Bajo*: `docs/STEAM.md` prometía íconos del mando y decía que la Deck usa los nombres de Xbox, pero el juego escribe nombres y en la Deck los botones se llaman L1, R1, L2, R2, Vista y Menú. Ahora en la Deck salen esos nombres y el documento dice que son nombres escritos, no íconos (Valve acepta los de la Deck o los de Xbox); los íconos dibujados quedan pendientes.

**Ronda 2 (no pasa: un medio y dos bajos en el Paso 8).** El revisor comprobó que la pizarra, la ayuda del modo construir, el mayorista, el tablero de obras y los pines del mapa cambian con la opción (no quedan verdes ni rojos de estado fijos en la interfaz ni en el mundo) y que en la Deck los avisos, las misiones y el resumen dicen R1, L2, Vista y Menú. Lo que encontró y cómo se corrigió:
- *Medio*: en la Deck, un mismo botón salía con dos nombres, a veces en la misma pantalla. Tres textos escritos a mano seguían con los de Xbox: la ayuda del mando (el día 1 sale abierta: "RB: lanzar / no", "Start: pausa", "Back: mapa"), la del modo construir ("LT: deshacer · LB/RB: girar · Start: salir") y la frase del mando de "Cómo jugar", mientras el aviso de al lado decía "R1: lanzar". Ahora esos textos llevan marcas (`{pad_rb}`, `{pad_start}`...) que el juego cambia por el nombre del botón: en la Deck, R1, L2, L1/R1, Menú y Vista; con un mando de Xbox, lo de antes. Una prueba revisa los tres textos en español y en inglés, con la Deck y sin ella. (El equipo también lo había encontrado mientras esperaba el informe.)
- *Bajo*: en el mapa, con los colores para daltonismo, el lote elegido (dorado) y los que todavía no se pueden comprar (naranja) se veían casi iguales; solo cambiaba el tamaño. Ahora el elegido conserva el color de su estado y lo marca un anillo blanco con borde oscuro, con la opción y sin ella (sin la opción, el dorado y el naranja claro también se parecían).
- *Bajo*: `docs/STEAM.md` todavía decía que en la Deck las ayudas muestran "LB, RB…" y que "Cambiar teclas" muestra los botones del mando (muestra solo el teclado, porque esos botones no se cambian), y D-210 decía que los nombres de la Deck están impresos en la consola (Vista y Menú son botones con dibujos: dos cuadros y tres rayas). Corregido. Los nombres "Vista" y "Menú" se dejaron: "botón Vista" no encaja en frases como "Abra el mapa con Vista"; se verá con jugadores de la Deck.

**Ronda 3 (pasa: ni altos ni medios; tres bajos en el Paso 8, corregidos).** El revisor comprobó en el juego que en la Steam Deck todas las ayudas nombran los mismos botones, en español y en inglés (y sin la Deck, los de Xbox): ninguna de las 72 marcas de botón queda sin cambiar. También comprobó que el lote elegido del mapa lleva su anillo con y sin daltonismo, que las partidas viejas abren igual y que la plaza llena sigue en 310. Lo que encontró y cómo se corrigió:
- *Bajo*: la prueba nueva del anillo no corría. El mapa no estaba en la escena y la prueba se caía antes de revisar nada. Además, el corredor de pruebas no contaba una prueba que se cae a la mitad, así que el total salía con 0 fallos. Ahora el mapa se agrega a la escena y el corredor cuenta cada error de script como un fallo (`tests/test_runner.gd`, D-220). También se corrigió una prueba del registro que mandaba un fin de día a medias.
- *Bajo*: en inglés, el lote de la casa tapaba el segundo renglón de "La Esperanza neighborhood" en el mapa. El lote bajó un poco, a la altura del local del barrio. Una prueba revisa que ningún lote, ni el elegido con su anillo, tape el nombre de un barrio en los dos idiomas.
- *Bajo*: con el texto al 140 % (el máximo) y en español, el resumen del día era más ancho que la pantalla de la Steam Deck, contra lo que promete D-178. Ahora, si no cabe, la columna de resultados parte renglones; con el texto normal queda igual. Una prueba lo mide en español y en inglés, al 100 y al 140 %.

### Pendiente
- Probar en una Steam Deck de verdad: rendimiento, lectura del texto y los nombres de los botones.
- Íconos dibujados de los botones (con Steam Input), si Valve los pide para el sello "Verificado".
- Probar los colores para daltonismo con jugadores que los necesiten.
- Ver con jugadores de la Deck si "Vista" y "Menú" se entienden (en la consola esos dos botones tienen dibujos, no letras).

## Paso 9: kit de pruebas con jugadores ✅

### Qué se hizo
- **Registro de la sesión, solo con permiso** (D-211, `autoload/session_log.gd`): la primera vez que se va a jugar sale "¿Nos ayuda a mejorar el juego?" con el foco en "No, gracias" (Esc o B también dicen que no). La respuesta queda en Opciones, donde se puede cambiar. Si el jugador acepta, cada vez que abre el juego se escribe un archivo de texto en `registro/` (quedan los últimos 20), con la hora de cada línea: cuándo empieza y termina cada día (cuánto duró y cuánto de eso fue pausa o menús), cada objetivo nuevo, cuándo sale la flecha dorada, "atascado" a los 3 minutos con el mismo objetivo (sin contar la pausa; después a los 6, 12...), misiones, logros y en qué momento cierra el juego (con el día, la hora, el lugar y el objetivo). El archivo nunca sale de la computadora: el juego no usa ninguna clase de red (lo revisa una prueba).
- **F8 guarda un reporte de error** (D-212): crea `reportes/reporte_<fecha>_<hora>/` con la captura de la pantalla (tomada antes de que salga el aviso), el registro de la sesión (o, si está apagado, cómo iba la partida), `version.txt` (versión, Godot, sistema, idioma, ventana, tamaño del texto, calidad, tarjeta de video y procesador), el registro del motor (`godot.log`) y una copia de la partida. Un aviso dice dónde quedó. Funciona en el menú y jugando, y F8 no se puede asignar a otra acción. Quedan los últimos 20 reportes, y otra F8 dentro de 2 segundos no hace otro.
- **Guía para las pruebas con jugadores** (D-213, `docs/PRUEBAS_JUGADORES.md`): a quién invitar, cómo observar sin ayudar (devolver las preguntas y ayudar solo después de 5 minutos atascado, anotándolo), pensar en voz alta, la hoja de notas (minuto, qué hacía, qué pasó y el tipo: atasco, error, diversión, molestia, lectura o ayuda), 10 preguntas para el final, cómo leer el registro y una tabla de problemas ordenada por cuántos jugadores los tuvieron y qué tan graves son.
- **El juego exportado se veía magenta** (D-214): al exportar la versión de Windows y abrir cada lugar con el paquete exportado salieron 965 errores "La paleta no tiene el color". Al convertir `art/palette.tres` a binario, Godot 4.7.2 deja vacías sus listas, y en el `.exe` todo lo que usa la paleta salía magenta. Ahora los recursos se exportan como texto (`editor/export/convert_text_resources_to_binary=false`); una prueba vigila el ajuste y `tools/exportar/prueba_humo.sh` exporta el paquete y abre el menú y los 8 lugares sin ventana: todo abre sin errores (paquete de 5,8 MB).

### Lo nuevo sobre el bloque de gráficos
- `docs/PRUEBAS_JUGADORES.md` pide a cada probador la **Prueba de rendimiento** de su PC (después de la sesión,
  para no tapar la calidad automática de la primera vez): "Copiar resultado" y pegarlo en su hoja; al final se
  juntan todos y, si un PC no llega a la meta de su calidad, se pegan en el chat para ajustar los gráficos.

### Pruebas nuevas
- `tests/fase12_tests.gd`: la pregunta del registro sale una sola vez, con el foco en "No, gracias", y cabe en la Steam Deck en español e inglés; con el registro apagado no se escribe nada; encendido anota el comienzo y el final de cada día (con el tiempo en pausa y menús), los objetivos, la flecha, el atasco a los 3 minutos (sin contar la pausa) y el cierre; F8 guarda la captura, el registro, la versión, el registro del motor y la partida, y no se puede reasignar; el juego no usa clases de red; los recursos se exportan como texto. Revisión ronda 1: otra F8 enseguida no hace otro reporte y quedan solo los últimos 20 (sin tocar otras carpetas). Ronda 2: con 20 reportes y 20 registros con fecha "del futuro" (el reloj del PC atrás), el reporte y el registro nuevos no se borran y quedan 20. Ronda 3: con el reloj atrás, la sesión siguiente no borra el registro anterior y tres F8 seguidas quedan las tres; lo que no es un registro, en la carpeta del registro, queda; y la prueba de la pregunta del registro mide de verdad al 120 % en los dos idiomas (al cambiar el idioma volvía al 100 %).

### Capturas (`docs/fases/fase12/paso9/`)
La pregunta del registro y el aviso de F8 a 1600×900 (`tests/capture_registro.tscn`, en español; que el inglés cabe en la Steam Deck lo revisan las pruebas), y un ejemplo del registro (`ejemplo_registro.txt`) y de la versión que guarda el reporte (`ejemplo_version.txt`). La ruta del aviso de F8 dice «FBS Paso 9» porque la captura se tomó en una copia de trabajo con otro nombre; en el juego dice «Fish Business Simulator».

### Rendimiento
Plaza llena (el peor caso de `tools/arte/medir.sh`): **310 de 450** llamadas de dibujo (Forward+, Media; 155 de sombras) y 314 (OpenGL), lo mismo que en el Paso 8. El registro de la sesión escribe unas pocas líneas por día (al empezar y terminar el día, los objetivos y los atascos) y no dibuja nada; F8 solo trabaja cuando se pulsa. La medición completa, con todos los pasos, está en el Paso 10. Los FPS del servidor (1,5 y 1,3, sin tarjeta de video y con otras pruebas corriendo) no sirven; se miden en el PC con F3.

### Revisión independiente
**Ronda 1 (no pasa: dos bajos).** El revisor comprobó que sin permiso no se escribe nada, que el juego no usa clases de red, que F8 funciona en los menús, la guía y la prueba de humo del paquete exportado. Lo que encontró y cómo se corrigió:
- *Bajo*: `docs/PRUEBAS_JUGADORES.md` decía que el reporte se puede apagar en Opciones, pero F8 funciona siempre. Ahora dice que F8 funciona siempre porque solo guarda algo cuando el jugador la pulsa, y qué trae el reporte con el registro apagado.
- *Bajo*: F8 no tenía tope: cada pulsación hacía otra carpeta con su captura. Ahora quedan los últimos 20 reportes (como los registros) y otra F8 dentro de 2 segundos no hace otro.

**Ronda 2 (no pasa por un medio del Paso 8; aquí, un bajo).** El revisor comprobó que la espera de 2 segundos funciona, que el tope solo borra carpetas `reporte_` y que la guía ya dice que F8 funciona siempre. Lo que encontró y cómo se corrigió:
- *Bajo*: F8 podía borrar el reporte que acababa de hacer y aun así decir que lo guardó. El tope deja las 20 carpetas con el nombre "más alto", y el nombre lleva la fecha del PC: con el reloj atrás (cambio de hora, pila del PC gastada, una fecha mal puesta que se corrigió) y 20 reportes "más nuevos", se borraba el nuevo. Ahora la carpeta recién hecha nunca se borra al podar: se borran las más viejas de las otras. Lo mismo con el archivo del registro que se acaba de abrir.

**Ronda 3 (pasa: ni altos ni medios; dos bajos en el Paso 9, corregidos).** El revisor comprobó que con 20 reportes y 20 registros "del futuro" el reporte y el registro nuevos quedan, que otra F8 enseguida no hace otro reporte y que en `reportes/` no se borra nada que no sea un reporte. Lo que encontró y cómo se corrigió:
- *Bajo*: el tope del registro borraba cualquier archivo de la carpeta `registro/` (por ejemplo, unas notas del equipo), no solo los registros. Ahora solo cuenta y borra los archivos `sesion_`.
- *Bajo*: con el reloj del PC atrás, cada F8 nueva borraba la anterior (y cada sesión, el registro anterior), porque se borraban los de nombre "más bajo". Ahora se borran primero los de nombre "mayor" que el recién hecho (son de cuando el reloj iba adelante: los más viejos de verdad) y después los más viejos. Con el reloj atrás, tres F8 seguidas quedan las tres.

### Pendiente
- Hacer las pruebas con jugadores con la guía (necesita personas: no se puede desde el servidor).
- Exportar en el PC con la plantilla de Windows y abrir el `.exe` (la prueba de humo del servidor usa el paquete con el ejecutable de Linux).

## Paso 10: preparar el lanzamiento (sin publicar nada) ✅

### Qué se hizo
- **Final claro de la demo** (D-216): en la demo, el resumen de cada día dice cuántos días quedan ("Demo: quedan 2 días.", "Demo: mañana es el último día.") y el aviso de la mañana del día 7 dice que es el último. El resumen de ese día ya no planea mañana (sin el mapa ni "¿Dónde trabajar mañana?"): dice que la demo terminó y su botón, "Terminar la demo", abre una página nueva (`ui/demo_end_page.gd`) con lo que logró el jugador (días, clientes, kilos vendidos, misiones y dinero), lo que trae el juego completo y la invitación a agregarlo a la **lista de deseados**. Con Steam abierto y el App ID del juego completo puesto, un botón abre la página de la tienda en el overlay de Steam (nunca el navegador); sin eso queda la invitación escrita. De ahí se vuelve al menú principal. Todo en español e inglés, y cabe en la Steam Deck.
- **App ID de la demo** (D-217): la demo exportada usa `fish_business/steam_app_id.demo` y el botón de la tienda `fish_business/steam_full_game_app_id`; el juego completo sigue con `steam_app_id`. Se probó exportando las dos versiones con números de prueba (la demo leyó el suyo y el juego completo el suyo) y se dejaron en 0.
- **La partida de la demo sigue en el juego completo**: es el mismo archivo en la misma carpeta; una prueba guarda en la demo y la carga sin la demo, más allá del día 7 y con todo el mapa. El último día de la demo también se guarda al terminar, así que con el juego completo se sigue en el día 8. La demo no abre partidas que ya pasaron sus 7 días (la suya terminada o una del juego completo): en la lista dicen que se siguen en el juego completo, y "Continuar" lleva a la última que sí puede abrir.
- **Página de Steam al día** (`docs/TIENDA_STEAM.md`, D-215): descripción, "Acerca de este juego" y características con lo de la Fase 12 (clientes y pedidos nuevos, la quincena, temporadas que cambian el juego, misiones con premio, deshacer en el modo construir, guardado al terminar el día, empleados con órdenes, opciones de accesibilidad), en español (de usted, como el juego) y en inglés; respuestas de borrador para el acceso anticipado; requisitos con el tamaño medido; el texto de la demo corregido (decía que en la demo se empieza a renovar el local, pero en 7 días no se alcanza a comprar).
- **Tráiler** (`docs/TRAILER.md`, D-218): guion de unos 50 segundos con 12 tomas y su texto en español e inglés. Las tomas se graban con el modo Movie Maker de Godot (`--write-movie`) desde una escena de captura (`tools/marketing/trailer_tomas.tscn`) y `tools/marketing/montar_trailer.py` arma el borrador (cortes, fundidos, textos, música y tarjeta final). `tools/marketing/grabar_trailer.sh` hace todo.
- **Marketing al día**: las capturas de `marketing/capturas/` se tomaron de nuevo con el juego actual (la carretilla con su tabla de precios, la plaza, Girón, Noruega y la Feria, con los clientes de ahora) y las cápsulas de `marketing/steam/` salen de ellas (`tools/marketing/capsulas.py`); los íconos de los 16 logros (`marketing/logros/`) se rehicieron con `tools/marketing/iconos_logros.py` y quedaron iguales (los logros no cambiaron). El tráiler se grabó completo en el servidor: las 12 tomas con el Movie Maker a 1920×1080 y 30 cuadros por segundo, y los dos borradores de 50 segundos, en español y en inglés (`trailer_es.mp4` y `trailer_en.mp4`, unos 40 MB cada uno, en `builds/trailer/`, que no se sube a git). `builds/` queda fuera de lo que importa Godot (`grabar_trailer.sh` pone `builds/.gdignore`) y de las dos exportaciones (`builds/*` en `export_presets.cfg`).
- **Logros y nube según `docs/STEAM.md`**: una prueba compara los 16 logros del juego con la tabla del documento (nombre de API y título), revisa sus textos en español e inglés y sus dos íconos, y que la nube de Steam lleve las tres partidas con sus copias y los logros (los archivos que escribe el juego), y nunca las opciones, `registro/` ni `reportes/` (el registro de la sesión no debe salir de la computadora sin que el jugador lo decida). `docs/STEAM.md` dice ahora los tres patrones de Auto-Cloud (las partidas, sus copias y los logros), la cuota y qué no se sube (las opciones, porque son de cada computadora, y las carpetas del registro, los reportes y las fotos). En la partida completa del robot (Paso 5), con las tres semillas, se ganan 15 de los 16 logros hasta llegar a Noruega; el que falta, "Empresario del mar" (tener $10.000), es para después.

### Lo nuevo sobre el bloque de gráficos
- **Requisitos de la tienda desde las metas de rendimiento** (`docs/TIENDA_STEAM.md`, en español e inglés): mínimo
  GTX 1050 o R9 270X (Media a 1080p, 60 FPS) y, con Intel UHD 620 o Radeon Vega 8, Baja a 720p; recomendado GTX
  1060 o RX 580 (Alta a 1080p); la Steam Deck con su nivel propio a 40 FPS.
- **Material de la tienda con los gráficos nuevos**: las capturas de `marketing/capturas/` se tomaron otra vez con el juego final: la carretilla con su tabla de precios, la plaza, Girón, Noruega y la Feria (`tools/marketing/capture_marketing.tscn`), y cinco cuadros de las tomas del tráiler grabadas con el Movie Maker de Godot a 1920×1080 (la tabla, la fila desde detrás de la carretilla, el local abandonado, el mismo local arreglado y la pescadería con clientes); las cápsulas de `marketing/steam/` salen de ellas (`tools/marketing/capsulas.py`) y los íconos de los 16 logros (`marketing/logros/`, con su versión bloqueada) llevan de fondo un recorte de una captura teñido con el color del logro (`tools/marketing/iconos_logros.py`). El tráiler completo (las 12 tomas a 60 cuadros por segundo, en Ultra) se graba en su PC con `tools/marketing/grabar_trailer.sh`: en el servidor se grabaron solo las cinco tomas de las que salen capturas.

### Pruebas nuevas
`tests/fase12_tests.gd` (sección del Paso 10): los días que quedan en el resumen; el aviso del último día; el resumen del último día sin plan de mañana y sin mapa (tampoco con la tecla del mapa); la página del fin de la demo (lo logrado, sin botón de la tienda sin Steam, el foco en "Volver al menú principal", Esc o B no la cierran; cabe en la Steam Deck en español e inglés); la partida de la demo en el juego completo; el botón de la tienda con un Steam de prueba (sin App ID o con el overlay apagado no sale; con todo, abre la página del juego completo); la variante de la demo del App ID; los 16 logros y la nube contra `docs/STEAM.md`. Revisión ronda 1: el último día de la demo se guarda y el juego completo sigue en el día 8; la demo no abre la suya terminada ni una del juego completo (la lista lo dice, "Continuar" las salta y cargarlas no hace nada); las opciones no van a la nube; las dos exportaciones dejan fuera `builds/`. Ronda 2: el resumen del último día de la demo dice si el día quedó guardado; si no se pudo, "Terminar la demo" lo intenta otra vez y, si vuelve a fallar, la página del final lo dice (y cabe en la Steam Deck con esa nota, en español e inglés); en la demo, el mapa dice "No está en la demo" en la casa y en el local de la plaza (y el menú del letrero SE VENDE también, por si algún día lo tienen), y el local del barrio se sigue comprando.

### Capturas (`docs/fases/fase12/paso10/`)
El resumen de un día de la demo con los días que quedan, el aviso del último día, el resumen del último día, la página del fin de la demo en español y en inglés (`tests/capture_demo.tscn`), y las tiras de cuadros de los dos tráileres (`trailer_es_cuadros.jpg` y `trailer_en_cuadros.jpg`: un cuadro de cada toma con su texto y la tarjeta final con la invitación a la lista de deseados).

### Prueba de humo de la demo exportada
`tools/exportar/prueba_humo.sh "Windows Demo"` exporta la demo (paquete de 5,8 MB) y abre sin ventana el menú principal y los ocho lugares (las cinco zonas, los dos locales y la casa): todo abre sin errores. La misma prueba con el juego completo (`"Windows"`, 5,8 MB) también pasa. Después de la revisión se repitió con los cuadros del tráiler en `builds/` (antes subían el paquete a 29 MB): las dos siguen en 5,8 MB y abren sin errores. Falta abrir el `.exe` en un Windows de verdad (aquí no hay).

### Rendimiento
Medición completa con `tools/arte/medir.sh` sobre el juego con los Pasos 0 a 10: plaza llena **310 de 450** llamadas de dibujo (Forward+, Media; 155 de sombras) y 314 (OpenGL); plaza calle 254 (Baja 177), barrio 248 (Baja 170); con OpenGL, plaza calle 258 (Baja 179) y barrio 253. Es lo mismo que en el Paso 5: los Pasos 6 a 10 no suman llamadas de dibujo (los clientes nuevos usan los mismos cuerpos, y la demo, el registro de la sesión y los subtítulos son interfaz que solo se dibuja cuando aparece). Los FPS del servidor (1,3 a 6,7, sin tarjeta de video) no sirven; se miden en el PC con F3.

### Revisión independiente
**Ronda 1 (no pasa: un medio y tres bajos).** El revisor comprobó la página del fin de la demo, la tienda, los 16 logros, que la nube no lleva `registro/` ni `reportes/`, las partidas viejas, el rendimiento (310 y 314) y las 2.563 pruebas. Lo que encontró y cómo se corrigió:
- *Medio*: los cuadros del tráiler (`builds/trailer/cuadros/`) entraban al juego y a la demo exportados: Godot los importaba y las exportaciones llevan todo lo importado, así que el paquete pasaba de 5,8 a 29 MB. Ahora `grabar_trailer.sh` pone `builds/.gdignore` (Godot no importa esa carpeta) y las dos exportaciones dejan fuera `builds/*`. Medido otra vez con los cuadros ahí: 5,8 MB las dos; una prueba vigila los dos ajustes. El tamaño de la página de Steam (unos 115 MB, el `.exe` de 109 MB con el paquete adentro) ya era el del paquete limpio.
- *Bajo*: la demo abría partidas del juego completo de cualquier día (y las seguía como demo, con lugares que la demo no tiene). Ahora no abre las que pasaron sus 7 días: en la lista dicen que se siguen en el juego completo, el botón Cargar no está y "Continuar" lleva a la última que sí puede abrir.
- *Bajo*: el último día de la demo no se guardaba al terminar, así que en el juego completo se repetía el día 7. Ahora se guarda como los demás días y el juego completo sigue en el día 8 (la demo no la abre, por lo de arriba).
- *Bajo*: la nube subía las opciones (`settings.cfg`): unas opciones de un PC (en ventana, en Ultra) le quitaban a la Steam Deck la pantalla completa y el texto al 120 % de la primera vez. Ahora la nube lleva solo las partidas y los logros (D-219); `docs/STEAM.md` y su prueba lo dicen. Las fotos de las obras tampoco viajan: en otra computadora el tablero de obras sale sin ellas, sin fallar.
- *Sugerencia*: las capturas de la tienda eran todas de la calle. Se agregan cuadros del tráiler final (la tabla de cortar, la fila desde detrás de la carretilla, el local abandonado y el mismo local arreglado, y la pescadería por dentro con clientes), que se graba al cerrar la fase (Paso 11): el chef cambió de chaqueta en el Paso 6, así que el tráiler, las capturas y las cápsulas se rehacen una sola vez, con el juego terminado. No tienen texto de interfaz, así que sirven para las dos páginas; los letreros de la ciudad quedan en español a propósito (D-210).

**Ronda 2 (no pasa por un medio del Paso 8; aquí, cuatro bajos).** El revisor comprobó que en la demo no hay forma de seguir jugando después del día 7 (cargar, "Continuar", el mapa, "Nueva partida" sobre una ranura), que una partida dañada o de una versión vieja abre bien en la demo, que la demo terminada sigue en el juego completo en el día 8, las 2.616 pruebas, las partidas viejas, las dos exportaciones con los cuadros del tráiler en `builds/` (5,8 MB cada una, todo abre sin errores) y la nube. Lo que encontró y cómo se corrigió:
- *Bajo*: un renglón de `docs/STEAM.md` todavía decía que las opciones van a la nube. Ahora dice que van la partida y los logros, y que las opciones se quedan en cada computadora.
- *Bajo*: en la demo, el mapa dejaba "Comprar" apagado en la casa y en el local de la plaza sin decir por qué. Ahora dice "No está en la demo", como las zonas del resumen (el menú del letrero SE VENDE también, aunque hoy esos dos lugares no tienen letrero: solo lo tiene el local del barrio, que sí está en la demo).
- *Bajo*: si guardar fallaba el último día de la demo, nadie se enteraba y no había otro intento (se perdía ese día: el juego completo seguía en el día 7). Ahora el resumen de ese día dice si quedó guardado; si no, "Terminar la demo" lo intenta otra vez y, si vuelve a fallar, la página del final lo dice.
- *Bajo*: este informe decía que tres cuadros del tráiler ya estaban en las capturas de la tienda, pero `marketing/capturas/` seguía con las cinco de la calle. Corregido el texto: se agregan con el tráiler final, al cerrar la fase (Paso 11). Las capturas con la interfaz en inglés y del modo construir, que pidió el revisor, quedan en Pendiente.

**Ronda 3 (pasa: ni altos ni medios; un bajo en el Paso 10, corregido).** El revisor comprobó la demo en el juego, en español y en inglés, con y sin el permiso de la plaza. El mapa dice "No está en la demo". El último día dice si se guardó, y el segundo intento guarda el día 7. Si guardar falla dos veces, la página del final lo avisa y en el disco sigue entera la partida del día 6. Todo cabe en la Steam Deck. Lo que encontró y cómo se corrigió:
- *Bajo*: D-216 y este informe hablaban de un letrero SE VENDE en la casa y en el local de la plaza, que no existe: el único letrero es el del local del barrio. Corregido el texto. También se corrigió la prueba de la página del fin de la demo, que al cambiar el idioma volvía a medir al 100 % en vez de al 120 %.

### Pendiente
- Poner los App ID (juego, demo y juego completo para el botón) cuando Steamworks los dé, e inscribir la demo en el Steam Next Fest.
- Grabar el tráiler final en su PC (60 cuadros por segundo, calidad Ultra) y revisarlo en un editor de video.
- Capturas de la tienda con la interfaz en inglés y del modo construir: las de `marketing/capturas/` no tienen interfaz (sirven para las dos páginas). En su PC, con el juego en inglés y en Ultra, F12 guarda la pantalla con la interfaz (F10 la oculta).
- Probar en Steam (con GodotSteam instalado) el botón de la lista de deseados del final de la demo, los logros y la nube.

## Paso 11: cierre ✅

### Resumen para el equipo
El juego quedó listo para el Acceso Anticipado en todo lo que se puede hacer desde aquí: guarda de forma segura
(una partida ya no se pierde por un corte de luz ni por un número dañado), la primera hora guía sin estorbar,
el trabajo diario se siente y se oye, siempre hay una meta cercana (Noruega llega en unas 8 a 9 horas, sin ningún
tramo de más de 45 minutos sin novedad), los días cambian con clientes nuevos, la quincena y las temporadas, es
más cómodo (autoguardado, deshacer, repetir el pedido), tiene opciones de accesibilidad e inglés completo, trae un
kit para probar con jugadores y está preparado el lanzamiento (página de Steam, demo con final claro, tráiler,
logros y nube). Antes de los Pasos 5 a 11 se hizo el **bloque de gráficos y rendimiento** (G0 a G9): una Prueba
de rendimiento dentro del juego para medir en su PC, calidad automática, nivel Steam Deck, pantalla de carga sin
tirones al jugar, personajes con manos y cara, el puesto de trabajo y las zonas con más detalle, y opciones
gráficas por partes. Nada se publicó ni se subió a Steam. Lo que falta necesita su PC, su cuenta de Steam o
personas (ver "Pendiente", la lista de descargas y la lista de pruebas al final).

### Medición final contra la línea base del Paso 0 y de G0
Todo se midió en el servidor sobre el juego final (los Pasos 0 a 11 y el bloque de gráficos, con las
correcciones de los revisores), con la máquina sin otras pruebas.

| | Paso 0 (línea base) | G0 (antes del bloque de gráficos) | Final |
|---|---|---|---|
| Pruebas automáticas | 2.083 bien, 0 fallos | — | **2.932 bien, 0 fallos** |
| Llamadas de dibujo, plaza llena (Forward+, Media) | 310 | 310 | **258** (meta: no más de 341 ni de 450) |
| Llamadas de dibujo, plaza llena (OpenGL, Media) | 314 | 314 | **261** |
| Memoria de video, plaza llena (Media) | — | 317 MB | **350 MB** (+10 %; meta: no más de +15 %) |
| CPU del juego por cuadro, plaza (sin dibujar) | — | 0,87 ms | **0,81 ms** (-7 %) |
| Compilaciones de sombreadores en el primer minuto de juego (las 5 zonas) | — | 10 | **0** |
| Errores en la partida completa del robot | 1.348 (desde el día 58) | — | **0** (y 0 avisos, en tres partidas) |
| Juego exportado (prueba de humo) | no se medía | 6,1 MB (el paquete) | **6,0 MB** (el juego completo y la demo); los nueve lugares abren sin errores con el paquete exportado |

- La medición final se hizo con `tools/arte/medir.sh` (todo), `tests/medir_efectos.tscn` y las cuatro formas de suavizar bordes, con la máquina sin otras pruebas; las tablas G0 → final están en G9.
- Los FPS del servidor (de 1 a 10, sin tarjeta de video) no sirven para las metas; los de verdad se miden en su PC
  y en la Steam Deck con la **Prueba de rendimiento** (Opciones → Prueba de rendimiento; `docs/arte/medir_fps.md`).

### Partida completa con el robot
El robot jugó **tres partidas completas** (semillas 12, 7 y 3) en las escenas de verdad, desde la carretilla del
día 1 hasta después de Noruega, sobre el juego final: de 56 a 59 días y de 9 h 54 min a 10 h 27 min de juego (37
minutos las tres a la vez, sin ventana). Se compara con los datos del Paso 0 jugados por el mismo robot; el
detalle y la medición de antes del bloque de gráficos están en `docs/balance/RITMO.md`, sección "Medición final".

| | Datos del Paso 0 | Final (tres semillas) |
|---|---|---|
| Errores en el registro | 1.348 (desde el día 58, del contorno dorado; con el robot del Paso 0) | **0** (y 0 avisos) |
| Casa propia | día 52 (9 h 10 min) | día 32 a 36 (5 h 36 min a 6 h 19 min) |
| Noruega | día 96 (17 h 3 min) | día 47 a 53 (8 h 18 min a 9 h 22 min) |
| Algo nuevo cada | 25 minutos | 10 u 11 minutos |
| Tramos de más de 45 minutos sin nada nuevo | 4 (hasta 194 minutos) | **0** en las tres partidas |
| Días que cierran con menos de $20 | 0 | 0 |
| Lo más que se junta (después de Noruega) | $3.050 | $1.931 a $2.649 |
| Memoria | — | entre 137 y 186 MB según el lugar, sin crecer: el último día, menos que el quinto |
| Logros y misiones | 15 logros, 17 misiones | 15 de 16 logros y las 28 misiones |

- **Cero errores**: las tres partidas terminan sin un solo error ni aviso en el registro, y la memoria no crece.
- **Ningún tramo largo**: contando todas las novedades, el más largo es de 32 a 44 minutos (antes del bloque de
  gráficos y de la tolerancia nueva, la semilla 7 tenía uno de 54). Contando solo lo nuevo, quedan tres tramos de
  53 a 64 minutos en dos de las tres semillas (uno, después de Noruega): quedan en "Pendiente".
- **Con los precios de fábrica casi nadie dice "caro"** (D-246): con el robot de la primera hora, 1 de cada 13
  clientes del día 1 (antes, 1 de cada 5).
- Falta un solo logro, "Empresario del mar" ($10.000), que es para después de Noruega.

### Material de la tienda, grabado otra vez con los gráficos nuevos
Con los gráficos nuevos (después de G0 a G9 y de las correcciones de los revisores):
- `marketing/capturas/` (10 imágenes de 1920×1080, sin interfaz: sirven para las dos páginas): `steam_carretilla.png`, `steam_clientes.png`, `steam_feria.png`, `steam_giron.png`, `steam_noruega.png`, `steam_pescaderia.png`, `steam_plaza.png`, `steam_reformado.png`, `steam_renovacion.png`, `steam_tabla.png`.
- `marketing/steam/`: las cápsulas de la tienda, armadas con el logo sobre esas capturas.
- `marketing/logros/`: los íconos de los 16 logros y su versión bloqueada, con un recorte de una captura de fondo.
- El tráiler: el guion y las tomas siguen en `docs/TRAILER.md`; el borrador completo se graba en su PC (ver "Pendiente").

### Lo hecho en cada paso
- **Bloque de gráficos y rendimiento (G0 a G9)**, hecho antes de los Pasos 5 a 11: la línea base y los 15
  problemas visuales más importantes (D-221); la **Prueba de rendimiento** dentro del juego, la calidad automática
  la primera vez, el nivel Steam Deck y el límite de FPS (D-222 a D-225); la **pantalla de carga**, el precalentado
  y no simular lo que no se ve (D-226 a D-228); sombras, partículas, oclusión y reflejos según la calidad, el sol
  por minuto y bordes con MSAA (D-229 a D-234); personas con manos, cara y expresiones, cada cliente distinto y
  nadie atraviesa a nadie en las filas (D-235 a D-237); el puesto de trabajo y los textos de la pescadería (D-238 a
  D-240); los pendientes de arte, los pisos, los árboles, las montañas, los frentes y los letreros (D-241, D-242,
  D-248 a D-250); luz y color por zona y con lluvia, ventanas y FSR (D-243, D-244, D-251, D-252); calidad
  Personalizada y Gráficos avanzados, con una ayuda corta en cada opción (D-245, D-254).
- **Paso 0, preparar**: línea base (2083 pruebas, 310 llamadas de dibujo en la plaza llena), un robot que juega
  la partida completa en las escenas de verdad (D-171) y la lista de problemas conocidos (entre ellos, 1.348
  errores del contorno dorado desde el día 58).
- **Paso 1, estabilidad y guardado seguro**: la partida se escribe en un temporal que se comprueba antes de
  reemplazar a la anterior, que queda de copia (D-172), y las partidas viejas se migran; los logros, igual
  (D-173); el juego avisa si abrió la copia o no pudo guardar (D-174); los números imposibles no entran al
  dinero ni a la reputación (D-176); la memoria ya no crece día tras día (tope en el caché de mallas, D-177); los menús caben en la Steam Deck
  (D-178); prueba de estrés de 60 días (D-179); versión 0.12.0 (D-180).
- **Paso 2, la primera hora**: un primer cliente que sí compra (D-181), la primera venta se celebra (D-182),
  una sola indicación a la vez (D-183), una flecha dorada cuando el jugador se pierde (D-184), cada error se
  explica la primera vez (D-185) y "Cómo jugar" empieza por el primer día (D-186).
- **Paso 3, el trabajo diario**: cada paso de la tabla responde al instante con sonido, un saltito y chispitas
  (D-187); el ritmo sigue a las herramientas (D-188); la propina y la mejor venta del día se notan (D-189); el
  minijuego es más justo y claro (D-190).
- **Paso 4, sonido**: grabaciones CC0 de Kenney donde se pudo (D-191), una carpeta de reemplazos y la lista de
  qué bajar (D-192, `docs/SONIDOS.md`), variaciones que no se repiten (D-193), música y ambiente por zona,
  temporada y momento (D-194) y una mezcla con volúmenes medidos (D-195).
- **Paso 5, ritmo y balance**: metas cercanas entre las compras grandes (misiones nuevas y precios en `data/`)
  y el resumen de la noche dice qué pide la próxima misión, cuánto cuesta y su premio (D-196); medido con el
  robot en tres semillas (D-197): de 17 a unas 10 horas hasta Noruega y algo nuevo cada 10 u 11 minutos (antes,
  cada 25); con los precios de fábrica casi nadie dice "caro" (D-246).
- **Paso 6, variedad**: tres clientes nuevos (la señora del sancocho, el chef y el mercado de la semana) y la
  quincena (D-199); las temporadas cambian quién llega, los eventos y cuánto se pide (D-198); el matrimonio y la
  influenciadora también llegan a la pescadería (D-200).
- **Paso 7, comodidad**: autoguardado al terminar el día (D-201); deshacer en el modo construir (D-202); repetir
  el último pedido del mayorista (D-203); órdenes para el ayudante (D-204); todos los menús con teclado y con
  mando (D-205), el tablero de dos filas sin saltos de fila (D-247) y, con el texto al 140 %, los menús largos
  se desplazan hasta lo enfocado (D-255).
- **Paso 8, accesibilidad e idiomas**: página Accesibilidad (D-206) con colores para daltonismo (D-207), menos
  movimiento y destellos (D-208), subtítulos de los sonidos importantes (D-209) y la sensibilidad del mando;
  inglés revisado a mano y probado a 1280×800 con el texto al 120 % (D-210); en la Steam Deck, las ayudas
  nombran sus botones (L1, R1, Vista, Menú); lista de la Steam Deck en `docs/STEAM.md`. Desde la revisión, una
  prueba que se cae a la mitad cuenta como fallo (D-220).
- **Paso 9, kit de pruebas con jugadores**: registro de la sesión solo si el jugador acepta y sin salir de la
  computadora (D-211); F8 guarda un reporte de error (D-212); guía `docs/PRUEBAS_JUGADORES.md` con 10 preguntas
  (D-213), que pide a cada probador la Prueba de rendimiento de su PC; la exportación de Windows se veía
  magenta y se corrigió, con una prueba de humo (D-214).
- **Paso 10, lanzamiento**: página de Steam al día y de usted (D-215); la demo de 7 días con final claro e
  invitación a la lista de deseados (D-216) y su propio App ID (D-217); tráiler de 50 segundos grabado con el
  Movie Maker en español e inglés (D-218); capturas y cápsulas nuevas; la nube de Steam lleva solo las partidas y
  los logros (D-219); los 16 logros y la nube comprobados contra `docs/STEAM.md`; los requisitos de la
  tienda salen de las metas de rendimiento, y las capturas, las cápsulas y los íconos de los logros se rehicieron
  con los gráficos nuevos.
- **Paso 11, cierre**: la medición final contra la línea base del Paso 0 y de G0 (todas las pruebas, el
  rendimiento y tres partidas completas del robot), el material de la tienda con los gráficos nuevos, una sola
  lista de descargas y este informe.

### Decisiones importantes y por qué
- **Medir en el PC de cada jugador** (D-222): en el servidor no hay tarjeta de video, así que la Prueba de
  rendimiento recorre cinco lugares en su PC, dice si cumple la meta de sus opciones y deja el resultado listo para
  pegar; con eso se ajustan los gráficos sin adivinar.
- **Tapar la carga y precalentar** (D-226, D-227): los tirones de la primera vez pasan a la pantalla de carga; en
  las zonas ya no se compila nada al jugar.
- **Gráficos por partes** (D-245): las cuatro calidades siguen siendo la forma fácil; quien tiene un PC justo baja
  solo lo que le pesa, con una ayuda que dice qué hace cada parte.
- **Personajes propios mejorados** (D-235): los packs de Kenney y Quaternius no se pudieron bajar; se hicieron
  manos, cara y ropa en el mismo cuerpo, sin una llamada de dibujo más por persona.
- **Casi nadie dice "caro" con los precios de fábrica** (D-246): un jugador nuevo que no tocó los precios no debe
  leer "caro" a cada rato; el regateador sigue enseñando que el precio importa.
- **Medir con un robot que juega la partida entera en las escenas de verdad** (D-171, D-197), no con una
  simulación de la economía: es lo único que encuentra lo que pasa el día 58 (los 1.348 errores del Paso 0) y
  mide el ritmo como lo vive un jugador.
- **Guardado en dos tiempos con copia** (D-172) y **números imposibles fuera** (D-176): la prioridad 1 es no
  perder partidas. Un cierre a mitad de guardar ya no daña nada, y un NaN en la plata, que hacía perder la
  partida y su copia en dos noches, ya no entra.
- **Una sola indicación a la vez y un primer cliente seguro** (D-181, D-183): en la primera hora el jugador
  nunca recibe dos instrucciones distintas, y su primera venta llega en unos 2 o 3 minutos.
- **Sonidos reales solo de Kenney, bajados de GitHub** (D-191, D-192): desde el servidor no se llega a
  kenney.nl ni a Freesound. Lo demás quedó sintetizado y en una lista de qué bajar; lo que se baje entra solo, con
  el mismo volumen.
- **Ritmo con lo que ya existía** (D-196): las misiones son la columna de la partida y solo se tocaron números en
  `data/`. La partida a Noruega quedó en unas 9 horas con el juego final (unas 10 en el Paso 5), más corta que la meta
  provisional del GDD (25–30 h):
  se prefirió que nunca falte una meta cercana.
- **Variedad con datos** (D-198, D-199): cada temporada dice en `data/seasons/` quién llega, qué eventos pasan y
  cuánto se pide; sin código nuevo para cada una.
- **Autoguardado al terminar el día, no a mitad** (D-201): es el momento más seguro (nada a medio vender) y el
  menú dice el día que de verdad abre.
- **Deshacer sin ganar plata** (D-202): lo recién comprado se devuelve completo solo mientras no se sale del
  modo construir.
- **Registro de la sesión opcional y local** (D-211): "No, gracias" es la respuesta fácil (foco y Esc), el archivo
  queda en la computadora y el juego no tiene ninguna conexión a internet; F8 junta todo en una carpeta (D-212).
- **Exportar los recursos como texto** (D-214): con la opción de fábrica el `.exe` salía magenta; lo encontró la
  prueba de humo del juego exportado.
- **Demo con final propio** (D-216, D-217): 7 días, una página final con lo logrado y la invitación; el botón de
  la tienda solo sale con Steam y abre el overlay, nunca el navegador.
- **Una prueba que se cae cuenta como fallo** (D-220): antes, una prueba que se caía a la mitad no llegaba a sus
  comprobaciones y el total salía limpio igual; ahora cada error de script es un fallo, así que "0 fallos" quiere
  decir que todas las pruebas llegaron al final.

### Lo que encontraron los revisores y cómo se corrigió
Cada paso tuvo un revisor que no hizo el trabajo; el detalle está en la sección de cada paso.

- **Paso 1** (2 rondas): la primera no pasó por dos problemas medios: un NaN en la plata hacía perder la partida
  y su copia en dos noches, y en la Steam Deck quedaban menús cortados. Se corrigieron (D-176, D-178) y la
  segunda ronda pasó, con sus mismos experimentos (cierres a mitad de guardado, partidas de la Fase 10, estrés).
- **Paso 2** (3 rondas; la última no pasó y se corrigió todo): medios: la explicación de "no hay lo que busco"
  salía con la carretilla vacía, una explicación tapaba el aviso que se estaba leyendo y la ayuda decía "F1" con
  mando; E no hacía nada en el medio del camión del mayorista (de la Fase 2). En la tercera, un problema alto que
  venía de la Fase 4: desde detrás de la carretilla no se le podía entregar el pedido al primer cliente (los
  vehículos guardados seguían chocando y una pared invisible atajaba la mira). Se corrigió con una prueba que usa
  la mira de verdad.
- **Paso 3** (2 rondas): un medio (con propina, las monedas de la mejor venta no sonaban) y bajos; la segunda
  ronda pasó.
- **Paso 4** (3 rondas; la última no pasó): la música tropezaba al dar la vuelta, el tono que sube a veces
  bajaba, los packs de Kenney que pedía la lista sí estaban en GitHub, y en la tercera la música se cortaba
  60 ms al turnar piezas y el tono de la tabla había pasado a un clic. Lo que había quedado peor se revirtió y se
  hizo por otro camino, medido grabando la salida del juego.
- **Paso 5** (2 rondas): comprar la segunda pescadería y venderla enseguida dejaba $310, y "ningún tramo de más
  de 45 minutos" dependía de contar las metas de contar. Se corrigió (los premios por comprar algo listo no pasan
  del 10 % de su precio; Noruega a $1.300 y antes de las metas de contar; el informe cuenta de las dos maneras) y
  la segunda ronda pasó con otra partida completa del robot.
- **Paso 6** (2 rondas, solo bajos): la víspera de la quincena se contradecía, en Semana Santa no había regateo,
  los clientes nuevos se parecían a otros (el chef al restaurantero hasta la segunda ronda: ahora lleva chaqueta
  negra), los avisos de temporada no decían lo que cambia y en Semana Santa algunos clientes compraban menos que
  un día normal.
- **Paso 7** (2 rondas): medios: Empleados no cabía en la Steam Deck con el ayudante contratado y "Repetir el
  último pedido" con poca plata dejaba la carretilla sin hielo. Bajos de la segunda ronda: un doble clic compraba
  dos veces, el ayudante tomaba el pescado de quien caminaba a la fila, faltaba el hielo en la calle después de un
  día en la pescadería, los limones, dos mensajes, la lista de partidas y las cifras de domicilios de una sola
  corrida.
- **Paso 8** (3 rondas; la tercera pasó): la primera no pasó por un medio: con los colores para daltonismo, la pizarra de precios
  seguía en verde y rojo y su ayuda decía "Verde… Rojo…" (la del modo construir, igual). Bajos: los pines del
  mapa, el mayorista y el tablero de obras no cambiaban, y `docs/STEAM.md` prometía íconos del mando. Ahora todo
  eso cambia con la opción, las ayudas dicen azul y naranja, y en la Steam Deck los botones se llaman como los
  suyos (L1, R1, Vista, Menú). En la segunda, otro medio: en la Deck, la ayuda de controles, la del modo construir y "Cómo jugar" seguían
  con los nombres de Xbox mientras los avisos decían R1, Vista y Menú; ahora todas usan los de la Deck. La tercera
  pasó y sus bajos se corrigieron: una prueba que se caía sin que se contara (ahora el corredor cuenta cada error
  de script como un fallo, D-220), el lote de la casa que en inglés tapaba el nombre del barrio en el mapa y el
  resumen del día, que con el texto al 140 % era más ancho que la pantalla de la Deck.
- **Paso 9** (3 rondas; la tercera pasó): en la primera, dos bajos: la guía decía que el reporte de F8 se podía apagar, y F8 no tenía tope (cada
  pulsación hacía otra carpeta con su captura). Ahora quedan los últimos 20 reportes y otra F8 dentro de 2
  segundos no hace otro. En la segunda y la tercera, bajos del tope: con el reloj del PC atrás, F8 podía borrar el reporte
  recién hecho (o el anterior), y el tope del registro borraba cualquier archivo de su carpeta. Corregidos.
- **Paso 10** (3 rondas; la tercera pasó): en la primera, un medio: los cuadros del tráiler entraban al juego exportado (el paquete pasaba de
  5,8 a 29 MB); ahora quedan fuera y la prueba de humo lo confirma. Bajos: la demo abría partidas del juego
  completo, su último día no se guardaba y la nube subía las opciones. Se corrigió todo (D-216, D-218, D-219).
  En la segunda, bajos: el mapa de la demo no decía por qué no se puede comprar la casa (ahora dice "No está
  en la demo"), el último día no avisaba si no se pudo guardar (ahora lo dice y lo intenta otra vez) y dos textos
  de los documentos. En la tercera, solo un texto de los documentos.
- **G1 y G2** (1 ronda, no pasó; todo corregido): Esc no cancelaba la Prueba de rendimiento y dejaba el juego en
  pausa, y la calidad automática medía con la sincronización vertical (con una pantalla de 60 Hz casi cualquier PC
  quedaba en Baja); medios y bajos del informe, la Steam Deck a 60 Hz y Opciones (ver G1).
- **G3 a G8**: 3 rondas. La primera (G3 y G7 pasan; G4, G5, G6 y G8 no, por un alto y cinco medios; todo
  corregido, ver G9): el frente nuevo de la ferretería tapaba su letrero; dos partes de Gráficos avanzados no se
  aplicaban al entrar a una zona; la moto del domiciliario quedaba en la puerta de la pescadería; el precio del
  local en venta y la segunda línea del letrero de la pescadería quedaban tapados; el tono de las camisas acercaba
  dos pares de tipos de cliente. La segunda (sobre esas correcciones y el montaje) no pasó por dos medios: en el
  modo construir con el texto al 120 o 140 % la lista de la derecha se montaba sobre las otras tarjetas, y desde
  más de 4 m el toldo de la ferretería seguía tapando la mitad de arriba de su letrero. Corregido, con pruebas. La
  tercera pasó; sus tres bajos (Opciones al cambiar el idioma, izquierda y derecha con el mando en Opciones y una
  prueba del toldo que no protegía) se corrigieron.
- **Montaje de los Pasos 5 a 11 sobre el bloque de gráficos**: 1 ronda, no pasó por tres problemas medios; todo corregido, con pruebas nuevas. La batería
  `fase12` salía en rojo por un error de script (el foco tardío del resumen buscaba la escena después de salir de
  ella); "Más…" (Gráficos avanzados) no se alcanzaba con el mando en la Steam Deck (con el texto al 120 % el
  ancho salía 1599,9999 o 1600 según el redondeo: ahora la Deck siempre va con una opción por fila y derecha
  desde la calidad lleva a "Más…"); la Prueba de rendimiento anotaba cinco días falsos en el registro de la
  sesión (ahora, una línea al empezar y otra al terminar). Bajos: en el modo construir al 140 % la tarjeta del
  catálogo tapaba 16 px de la lista; el fin de la demo volvía al menú sin pantalla de carga; los requisitos de
  la tienda nombraban otra tarjeta AMD que los demás documentos y prometían una meta que no existe para el
  recomendado (ahora dice "estimado, por confirmar"); la guía de pruebas no nombraba la carpeta `rendimiento`; la
  prueba del tablero no exigía dos filas y la barra de paciencia con daltonismo no tenía prueba. La tolerancia
  de precio nueva se midió con el robot (ver "Partida completa con el robot"). Nada se perdió al juntar los dos
  lados, y las partidas y opciones viejas (de la Fase 10, del Paso 4, de `fase-12-p11` y de G8) cargan bien.

### Pendiente (lo que solo pueden hacer ustedes)
**Descargas**: ver la lista de abajo (una sola, con el enlace, la licencia y la carpeta de cada cosa).

**Steamworks** (pasos en `docs/STEAM.md`; nada se publicó desde aquí)
- Cuenta, App ID del juego y de la demo, página en "Próximamente", los 16 logros con sus nombres de API, la nube
  (Auto-Cloud con tres patrones: las partidas, sus copias y los logros) y GodotSteam.
- Poner los App ID en Proyecto → Configuración (`steam_app_id`, `steam_app_id.demo` y
  `steam_full_game_app_id`) e inscribir la demo en el Steam Next Fest.
- Probar con Steam abierto: los logros, la nube y el botón de la lista de deseados del final de la demo.

**Mediciones en su PC** (aquí no hay tarjeta de video: solo se cuentan llamadas de dibujo y la CPU)
- Correr la **Prueba de rendimiento** (Opciones → Prueba de rendimiento, unos 3 minutos; `docs/arte/medir_fps.md`)
  en una GTX 1050 o el PC más débil que tengan (calidad Media a 1080p), en un PC con gráficos integrados (Intel
  UHD 620 o Radeon Vega 8, calidad Baja a 720p) y en la Steam Deck, y pegarme cada resultado ("Copiar
  resultado"): con eso ajusto lo que haga falta en el orden acordado y la calidad automática.
- Exportar el `.exe` de Windows y de la demo (`docs/EXPORTAR.md`) y abrirlos en un Windows de verdad.
- Una Steam Deck: además de la prueba, la lectura del texto y si se entienden los nombres de los botones ("Vista" y
  "Menú" tienen dibujos en la consola, no letras); íconos dibujados con Steam Input si Valve los pide para el
  sello "Verificado".
- Grabar el tráiler final a 60 cuadros por segundo en calidad Ultra (`tools/marketing/grabar_trailer.sh`, las 12
  tomas) y revisarlo en un editor de video.
- Capturas de la tienda con la interfaz en inglés y del modo construir: las de `marketing/capturas/` no tienen
  interfaz. En su PC, con el juego en inglés y en Ultra, F12 guarda la pantalla con la interfaz.
- Escuchar el sonido y la música con parlantes y con audífonos (los sonidos de Kenney se eligieron sin oírlos).

**Pruebas con personas**
- Las pruebas con jugadores con `docs/PRUEBAS_JUGADORES.md` (y la Prueba de rendimiento de cada PC): si la primera
  hora se entiende, si las metas de contar se sienten como algo nuevo, cuánto tarda una persona en cada compra, si
  las temporadas se notan y si se entienden las órdenes del ayudante.
- Los colores para daltonismo con jugadores que los necesiten.

**Del juego (bajos, anotados en cada paso)**
- Ritmo (Pasos 5 y 11): contando todas las novedades, ningún tramo pasa de 45 minutos en las tres partidas del
  robot. Contando solo lo nuevo (sin metas de contar, logros ni temporadas que vuelven), quedan tres tramos de 53
  a 64 minutos en dos de las tres partidas: en la plaza ahorrando para el local, entre Girón y la casa y después de
  Noruega. Ver con jugadores si se sienten largos. La partida a Noruega dura unas 8 a 9 horas (la meta provisional
  del GDD era de 25 a 30); después de Noruega el robot jugó solo 6 a 9 días.
- Partidas viejas (Paso 5): reciben de una vez las misiones nuevas que ya cumplieron (con los avisos juntos), y
  la casa o el local de la plaza comprados a los precios viejos se venden al 90 % del precio nuevo. Contratar a
  los dos primeros empleados y despedirlos enseguida deja $55 una sola vez.
- La flecha dorada solo está en la calle (Paso 2); se agrega en el local y la pescadería si las pruebas con
  jugadores muestran que se pierden ahí.
- El ayudante no ayuda con los otros pescados del cliente que el jugador está atendiendo (Paso 7, viene de
  antes); las teclas del modo construir son fijas.
- Mapa de la ciudad: el color del estado de cada lote (se puede comprar, todavía no, suyo) se nota poco sobre
  el botón oscuro del lote (viene de la Fase 11); la tarjeta de la derecha dice el estado. Ver con jugadores si
  hace falta pintar el botón entero.
- Domicilios (Paso 7): aun con el ayudante en "La fila y los domicilios", en 4 días se cancelan de 2 a 7 (por
  ejemplo, cuando un restaurante pide una especie que se acabó). Ver con jugadores si se entiende por qué.
- Gráficos (bloque G): los resultados de la Prueba de rendimiento en el PC mínimo, con gráficos integrados y en la Steam
  Deck (ver "Mediciones en su PC"); en la pescadería todavía se compilan sombreadores la primera vez que aparece
  la gente del local (G2); la gente nueva cuesta el doble de triángulos (dentro de la meta con Forward+; con
  OpenGL la plaza llena pasa de 81 a 136 MB de memoria de video, D-259); quien pasa junto a la fila puede rozar un
  instante a quien espera; los packs de la lista de descargas mejorarían personas, muebles,
  botes, frutas, árboles e íconos.

### Extra: modo moderador (pedido después del Paso 11)
Para recorrer todas las facetas del juego sin jugar semanas (D-258):
- **Cómo se abre**: en el menú principal, abajo a la izquierda, "Modo moderador" (con el mando: abajo desde "Salir").
  Sale al jugar desde el editor de Godot (F5) o en una exportación de depuración; en el juego exportado para los
  jugadores, solo si se abre con `--moderador` (en Windows, un acceso directo con `--moderador` al final; en Steam,
  Propiedades → Opciones de lanzamiento). Nunca en la demo.
- **Qué se elige**: el lugar (las cinco zonas, el local del barrio en obra o con la pescadería abierta y amoblada, el
  local de la plaza para amoblar y la casa), el día (1 a 126; dice el día de la semana y la temporada o fiesta de ese
  día en esa región: la quincena el 14, la Feria el 15, Semana Santa desde el 36, el skrei de Noruega desde el 8), el
  clima, la reputación, **dinero infinito** y **todo abierto** (las cinco zonas, los locales y la casa comprados y las
  mejores herramientas).
- **En la partida** (Esc → Modo moderador): cambiar de día, lugar o clima (se vuelve a entrar al lugar), una hora
  más, terminar el día (sale el resumen) o hacer que pase ahora un evento: en la calle la inspección, el ladrón, el bus
  de turistas, la influenciadora, el pedido de un matrimonio u otro vendedor; en la pescadería abierta, la
  influenciadora y el matrimonio. Del resumen se sigue al día siguiente como siempre.
- **Seguro para las partidas**: va sobre la prueba rápida, así que nada se guarda (las tres partidas y su copia quedan
  como estaban) y no cuenta para los logros; las fotos de las obras van a una carpeta aparte; sí muestra las
  explicaciones de la primera vez. Una partida nueva o
  cargar una partida sale del modo moderador.
- Prueba nueva (`tests/fase12_tests.gd`, `_test_moderator`): el día con su temporada, todo abierto, el dinero que no
  baja, sin logros, cada lugar (la pescadería amoblada y terminada, el local otra vez en obra, la casa con cama, el
  skrei en Noruega), los eventos que pasan al momento, la hora y el fin del día con el botón del panel (queda el
  resumen con el juego en pausa), que nada se guarde con el guardado de la noche encendido (comparando las partidas
  y los logros de verdad; si el moderador guardara, la prueba falla), las fotos de las obras en su carpeta aparte, que
  no se ofrezca en la demo, el botón del menú con el mando, el panel en la Steam Deck al 120 % en los dos idiomas (en el
  menú y en la pausa) y sus textos. Capturas en `docs/fases/fase12/moderador/`.
- **Revisión independiente, ronda 1: no pasó** (un alto y cuatro medios; sin cierres, y las partidas y los logros
  quedaron intactos en todos los caminos). Todo se corrigió:
  - *Alto*: al entrar a un local, el moderador tomaba la foto de "antes" (y al terminar una obra, la de "después")
    sobre las del jugador en `user://fotos/`. Ahora las fotos de la prueba rápida y del moderador van a
    `user://fotos_prueba/`.
  - *Medios*: terminar el día desde el panel dejaba el resumen con el juego andando y el ratón capturado (ahora el
    panel se cierra y el resumen queda con su pausa); la pescadería abierta salía amoblada pero con toda la obra sin
    hacer (ahora un local terminado se ve terminado); el botón del menú principal no se alcanzaba con el mando (ahora,
    abajo desde "Salir"); la prueba de "nada se guarda" miraba otros archivos y no podía fallar (ahora mira los de
    verdad y falla si el moderador guarda).
- **Revisión independiente, ronda 2: pasa** (sin altos ni medios, dos bajos). Comprobó las correcciones de la ronda 1
  con los archivos reales del jugador (las partidas 1 y 3 con sus copias, los logros y las fotos quedaron iguales en
  todos los caminos, con pantalla y sin ella), los nueve lugares con los días 1, 15, 36 y 126 y los tres climas, los
  eventos, el resumen, la Steam Deck al 120 y 140 % en los dos idiomas y 17 mutaciones de la prueba. Los dos bajos se
  corrigieron:
  - Con Tab se llegaba al botón del moderador detrás de Opciones, Créditos o las ranuras, y abría el panel debajo de
    la página. Ahora el botón se ve solo con la columna del menú a la vista y no abre nada con otra página encima.
  - La prueba no cubría cuatro correcciones de la ronda 1. Ahora también revisa que F8 en el modo moderador lo diga y
    no copie la partida del jugador, que los lugares cambien de idioma al volver a abrir el panel, que la pescadería
    abierta tenga las paredes pintadas y que izquierda y derecha no saquen el foco de la fila de eventos (y lo del
    botón con Opciones abierta).
  - *Bajos*: no se ofrece en la demo, ni con `--moderador` (abriría lo que la demo no tiene); el botón se esconde
    mientras se mide la calidad la primera vez; los lugares cambian de idioma; la cruceta se queda en su fila en
    "Ahora"; F8 dice que es el modo moderador y no copia la partida del jugador.

### Lista de descargas (una sola, para el equipo)
Desde el servidor no se puede bajar nada de kenney.nl, quaternius.com ni freesound.org (están bloqueados); lo que
hacía falta se hizo en el proyecto con la paleta o salió de los Starter Kits de Kenney en GitHub. Todo lo de esta
lista es **CC0** (se puede usar en un juego comercial sin pedir permiso). Antes de usar cada archivo: anotarlo en
`docs/CREDITOS.md` (archivo, autor, enlace, licencia y fecha). Godot no importa `assets/descargas/` (tiene
`.gdignore`): los modelos se pasan a la paleta con `godot --headless --path . -s tools/arte/convertir_kenney.gd` y
los sonidos con `python3 tools/audio/generar_sonidos.py`.

**Modelos** (del .zip, los `.glb` sueltos en la carpeta, con su carpeta `Textures/` si la trae, como `assets/descargas/kenney/racing/`; cada modelo que se use se agrega a la lista `MODELS` del convertidor con su escala)

| # | Pack | Enlace | Licencia | Carpeta exacta | Para qué |
|---|---|---|---|---|---|
| 1 | Mini Characters (Kenney) | https://kenney.nl/assets/mini-characters | CC0 | `assets/descargas/kenney/mini-characters/` | Personas con más forma (hoy, figuras propias mejoradas en G4) |
| 2 | Ultimate Modular Men (Quaternius) | https://quaternius.com (pack "Ultimate Modular Men") | CC0 | `assets/descargas/quaternius/modular-men/` | Otra opción para las personas, con más ropa |
| 3 | Ultimate Modular Women (Quaternius) | https://quaternius.com (pack "Ultimate Modular Women") | CC0 | `assets/descargas/quaternius/modular-women/` | Lo mismo, mujeres |
| 4 | Furniture Kit (Kenney) | https://kenney.nl/assets/furniture-kit | CC0 | `assets/descargas/kenney/furniture-kit/` | Muebles de la casa (cama, sofá, comedor, biblioteca) |
| 5 | Car Kit (Kenney) | https://kenney.nl/assets/car-kit | CC0 | `assets/descargas/kenney/car-kit/` | Carros parqueados en la calle (la moto ya es de Kenney) |
| 6 | Watercraft Kit (Kenney) | https://kenney.nl/assets/watercraft-kit | CC0 | `assets/descargas/kenney/watercraft-kit/` | Botes de pesca del muelle de Noruega |
| 7 | Food Kit (Kenney) | https://kenney.nl/assets/food-kit | CC0 | `assets/descargas/kenney/food-kit/` | Frutas y verduras de los puestos de la plaza |
| 8 | Nature Kit (Kenney) | https://kenney.nl/assets/nature-kit | CC0 | `assets/descargas/kenney/nature-kit/` | Árboles, palmas y matas de las zonas |
| 9 | Game Icons (Kenney) | https://kenney.nl/assets/game-icons | CC0 | `assets/descargas/kenney/game-icons/` | Íconos del HUD (hoy dibujados en `ui/hud_icon.gd`) |
| 10 | UI Pack (Kenney) | https://kenney.nl/assets/ui-pack | CC0 | `assets/descargas/kenney/ui-pack/` | Paneles y botones de los menús |
| 11 | Input Prompts (Kenney) | https://kenney.nl/assets/input-prompts | CC0 | `assets/descargas/kenney/input-prompts/` | Teclas y botones del mando dibujados (la Steam Deck los pide para "Verificado") |

**Sonidos** (detalle de cada uno en `docs/SONIDOS.md`; cada archivo con el nombre del sonido del juego, `.ogg`,
`.wav` o `.flac`, de 2 a 4 tomas: `register.ogg`, `register_2.ogg`...)

| # | Qué | Enlace | Licencia | Carpeta exacta y nombres |
|---|---|---|---|---|
| 12 | Impact Sounds (Kenney): martillo y golpes | https://kenney.nl/assets/impact-sounds | CC0 | `assets/descargas/kenney/impact-sounds/` (el pack entero) y las tomas elegidas copiadas a `assets/descargas/sonidos/` como `hammer.ogg`, `hammer_2.ogg`, `hammer_3.ogg` (`impactPlank_medium_*`) |
| 13 | Caja registradora | https://freesound.org/search/?q=cash+register (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/register.ogg`, `register_2.ogg` |
| 14 | Escamar | https://freesound.org/search/?q=scraping+scales (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/scale.ogg` a `scale_3.ogg` |
| 15 | Vísceras (húmedo y blando) | https://freesound.org/search/?q=squelch (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/gut.ogg` a `gut_3.ogg` |
| 16 | Hielo con pala | https://freesound.org/search/?q=ice+cubes+scoop (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/ice.ogg` a `ice_3.ogg` |
| 17 | Cepillo o trapo | https://freesound.org/search/?q=scrub+brush (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/scrub.ogg` a `scrub_3.ogg` |
| 18 | Movimiento rápido | https://freesound.org/search/?q=whoosh+short (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/whoosh.ogg` |
| 19 | Cliente contento | https://freesound.org/search/?q=happy+customer (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/happy.ogg` a `happy_3.ogg` |
| 20 | Cliente molesto | https://freesound.org/search/?q=annoyed+sigh (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/angry.ogg` |
| 21 | Teléfono fijo | https://freesound.org/search/?q=telephone+ring+short (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/phone.ogg` |
| 22 | Silbato de policía | https://freesound.org/search/?q=police+whistle (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/whistle.ogg` |
| 23 | Ambiente de mercado | https://freesound.org/search/?q=market+crowd (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/market.ogg` |
| 24 | Ambiente de calle de barrio | https://freesound.org/search/?q=street+ambience+latin (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/street.ogg` |
| 25 | Lluvia sobre un toldo | https://freesound.org/search/?q=rain+on+tarp (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/rain.ogg` |
| 26 | Puerto (olas y gaviotas) | https://freesound.org/search/?q=harbor+seagulls+waves (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/harbor.ogg` |
| 27 | Local tranquilo (nevera) | https://freesound.org/search/?q=fridge+hum (filtro "Creative Commons 0") | CC0 | `assets/descargas/sonidos/shop.ogg` |
| 28 | (Opcional) Cumbia libre | https://freemusicarchive.org (filtrar CC BY, sin "NC" ni "ND") | CC-BY (con el autor en `CREDITS_SOUND`) | `assets/descargas/sonidos/musica_cumbia.ogg` (hecha para repetirse sin corte) |

Si `slap` o `chop` (ya reales) no convencen al escucharlos: tomas de Impact Sounds (`impactSoft_*`,
`impactWood_light_*`) como `slap.ogg`... y `chop.ogg`... en la misma carpeta.

### Lista de pruebas (marquen ✅ o ❌)
Para el juego exportado (`docs/EXPORTAR.md`) o desde el editor (F5). Los archivos del jugador quedan en
`%APPDATA%\Godot\app_userdata\Fish Business Simulator\` (en Windows). Si algo sale ❌, F8 guarda un reporte con
la captura, el registro y la partida de ese momento: mándenme la carpeta.

**Abrir y guardar**

| # | Prueba | Cómo probarlo | Qué debe pasar | ✅/❌ |
|---|---|---|---|---|
| 1 | El juego exportado abre | Exporten "Windows" (`docs/EXPORTAR.md`), copien el `.exe` a otra carpeta o a otro PC y ábranlo. | Menú principal con "v0.12.0-fase12", colores normales (nada magenta), sin ventanas de error. | ⬜ |
| 2 | Partidas viejas | Con una partida de la Fase 10 u 11 en su PC: Continuar o Cargar. | Abre en su día, con su plata, sus locales y sus empleados. | ⬜ |
| 3 | Cerrar a mitad del día | Jueguen unos minutos y cierren con Alt+F4. Abran otra vez y pulsen Continuar. | Abre al comienzo de ese día (solo se pierde lo de hoy), sin avisos de partida dañada. | ⬜ |
| 4 | Guardado al terminar el día | Terminen un día y cierren el juego en el resumen de la noche. Ábranlo. | El menú dice "Continuar (día N)" con el día siguiente, y abre en el lugar que proponía el resumen. | ⬜ |
| 5 | Partida dañada | Con una partida de dos días o más y el juego cerrado, abran `partida_1.json` con el Bloc de notas, borren la mitad y guarden. Abran el juego y continúen. | Abre la copia de respaldo y al empezar el día avisa que la partida estaba dañada. | ⬜ |

**La primera hora**

| # | Prueba | Cómo probarlo | Qué debe pasar | ✅/❌ |
|---|---|---|---|---|
| 6 | Primer día | Nueva partida, sin ayuda de nadie. | El objetivo dice qué hacer ("Primer día · paso 1 de 5"); el primer cliente compra; la primera venta se celebra (fanfarria, confeti y aviso). | ⬜ |
| 7 | Flecha dorada | El día 1, quédense quietos lejos del camión del mayorista unos 10 segundos. | Una flecha dorada señala el camión. | ⬜ |
| 8 | Errores explicados | Pongan un precio muy alto en la pizarra y dejen esperar a un cliente. | Una sola vez, un aviso explica qué pasó y qué hacer. | ⬜ |

**El trabajo diario y el sonido**

| # | Prueba | Cómo probarlo | Qué debe pasar | ✅/❌ |
|---|---|---|---|---|
| 9 | La tabla | Preparen un pescado: escamar, eviscerar, cortar y empacar. | Cada paso suena con un tono que sube, el pescado da un saltito y saltan chispitas; al empacar dice cuánto pesa. | ⬜ |
| 10 | Música y ambiente | Jueguen un día en el barrio y otro en la plaza (y en Girón o Floridablanca si los tienen). | Cada zona tiene su música y su ambiente; los cambios no cortan; con lluvia, afuera se oye la lluvia. | ⬜ |
| 11 | La mezcla | Escuchen con parlantes y con audífonos; prueben los volúmenes de Opciones. | Nada suena mucho más fuerte que lo demás; música, efectos y ambiente se ajustan por separado. | ⬜ |

**Metas y variedad**

| # | Prueba | Cómo probarlo | Qué debe pasar | ✅/❌ |
|---|---|---|---|---|
| 12 | Próxima misión | Terminen un día. | El resumen dice la próxima misión, qué pide, cuánto cuesta y su premio. | ⬜ |
| 13 | Misiones y logros | Esc → Misiones y logros. | La lista se lee en orden, con el premio de cada misión. | ⬜ |
| 14 | La quincena | Jueguen hasta el día 14 (o carguen una partida más avanzada). | La noche antes, el resumen la anuncia; ese día llega más gente. | ⬜ |
| 15 | Clientes nuevos | Jueguen en la plaza o en la pescadería. | Llegan la señora del sancocho (delantal terracota, pide postas), el chef (chaqueta negra, filetes muy frescos) y el mercado de la semana (bolsa, 2 o 3 pescados). | ⬜ |

**Comodidad**

| # | Prueba | Cómo probarlo | Qué debe pasar | ✅/❌ |
|---|---|---|---|---|
| 16 | Deshacer | En la pescadería, B (modo construir), compren un mueble y pulsen Z. | El mueble se va y vuelve toda la plata. | ⬜ |
| 17 | Repetir el pedido | Compren en el mayorista; al otro día pulsen "Repetir el último pedido". | Compra primero el hielo y después el mismo pescado, hasta donde alcancen la plata y el espacio. | ⬜ |
| 18 | Órdenes del ayudante | Con el ayudante contratado, en Empleados elijan "Solo la fila". | El ayudante atiende la fila y ya no prepara domicilios. | ⬜ |
| 19 | Construir con el teclado | En el modo construir, sin ratón: coma y punto (mueble), Re Pág y Av Pág (categoría), Enter (colocar), Retroceso (cancelar), Z (deshacer). | Todo funciona. | ⬜ |

**Accesibilidad, idiomas y mando**

| # | Prueba | Cómo probarlo | Qué debe pasar | ✅/❌ |
|---|---|---|---|---|
| 20 | Página Accesibilidad | Esc → Opciones → Accesibilidad: cambien el tamaño del texto (85 a 140 %), los colores para daltonismo, menos movimiento y los subtítulos. Cierren y abran el juego. | Cada opción hace lo que dice y se recuerda. | ⬜ |
| 21 | Daltonismo | Con esa opción, miren la paciencia de los clientes y el mueble del modo construir. | El verde de "bien" pasa a azul y el rojo de "mal" a naranja. | ⬜ |
| 22 | Subtítulos | Con esa opción, esperen una llamada en la pescadería o un ladrón en la calle. | Sale escrito, por ejemplo "[Suena el teléfono]", sin tapar nada importante. | ⬜ |
| 23 | Inglés | Opciones → Idioma → English; jueguen 15 minutos y abran todos los menús. | Nada en español, nada cortado, nada que suene raro. | ⬜ |
| 24 | Mando | Conecten un mando y jueguen un día sin teclado. | La ayuda muestra los botones del mando, todos los menús se usan con el mando y su sensibilidad de cámara se puede cambiar. | ⬜ |
| 25 | Steam Deck (si tienen una) | Jueguen en la Deck. | El texto se lee; las ayudas, los avisos y "Cómo jugar" nombran los botones de la Deck (L1, R1, Vista, Menú) y nunca hace falta escribir. | ⬜ |

**Kit de pruebas con jugadores**

| # | Prueba | Cómo probarlo | Qué debe pasar | ✅/❌ |
|---|---|---|---|---|
| 26 | Permiso del registro | En un PC donde nunca se jugó (o borrando `settings.cfg`), pulsen Nueva partida. | Pregunta "¿Nos ayuda a mejorar el juego?" con el foco en "No, gracias"; Esc también dice que no. | ⬜ |
| 27 | Registro de la sesión | Acepten, jueguen un día y cierren. Pueden probarlo sin internet. | Aparece `registro\sesion_<fecha>_<hora>.txt` con el tiempo de cada día, dónde se atascó y cómo se cerró el juego. | ⬜ |
| 28 | F8 | Pulsen F8 en la calle, en la pausa y en el resumen. | Avisa "Reporte guardado" y crea `reportes\reporte_<fecha>_<hora>\` con `captura.png`, `registro.txt`, `version.txt`, `godot.log` y `partida.json`. | ⬜ |
| 29 | La guía | Hagan una prueba con alguien de afuera siguiendo `docs/PRUEBAS_JUGADORES.md`. | Se puede hacer sin preguntarme nada. | ⬜ |

**La demo y el lanzamiento**

| # | Prueba | Cómo probarlo | Qué debe pasar | ✅/❌ |
|---|---|---|---|---|
| 30 | La demo | Exporten "Windows Demo" y jueguen los 7 días. | Cada noche dice los días que quedan; el día 7 avisa que es el último; el resumen del día 7 dice que el día quedó guardado; "Terminar la demo" abre una página con lo logrado y la invitación a la lista de deseados, y de ahí vuelve al menú. En el mapa, la casa y el local de la plaza dicen "No está en la demo". | ⬜ |
| 31 | De la demo al juego completo | Con la partida de la demo, abran el juego completo y pulsen Continuar. | Sigue la misma partida, más allá del día 7 y con todo el mapa. | ⬜ |
| 32 | Página de Steam | Lean `docs/TIENDA_STEAM.md` en español y en inglés. | Dice lo que hay en el juego, de usted y en inglés natural. | ⬜ |
| 33 | Tráiler | Vean los borradores `trailer_es.mp4` y `trailer_en.mp4` (van con la entrega; no están en git) o grábenlo en su PC con `tools/marketing/grabar_trailer.sh` (ver `docs/TRAILER.md`). | Unos 50 segundos con el juego de hoy, textos claros y la invitación final. | ⬜ |
| 34 | Imágenes de la tienda | Miren `marketing/capturas/`, `marketing/steam/` y `marketing/logros/`. | Muestran el juego de hoy y tienen las medidas de Steam. | ⬜ |
| 35 | Logros y nube en Steam | Con Steamworks y GodotSteam listos (`docs/STEAM.md`): ganen "¡Primera venta!" y jueguen en dos PC con la misma cuenta. | El logro sale en Steam y la partida pasa de un PC al otro. | ⬜ |

**Rendimiento y gráficos**

| # | Prueba | Cómo probarlo | Qué debe pasar | ✅/❌ |
|---|---|---|---|---|
| 36 | Prueba de rendimiento en el PC mínimo | En una GTX 1050 (o el PC más débil que tengan), calidad Media a 1080p: Opciones → Prueba de rendimiento (unos 3 minutos) y "Copiar resultado" (`docs/arte/medir_fps.md`). | 60 FPS de promedio y el 1 % más lento sobre 45 ("Cumple la meta"). **Péguenme el resultado** aunque cumpla. | ⬜ |
| 37 | Prueba de rendimiento en la Steam Deck | En la Deck, con su nivel (se pone solo la primera vez) y la pantalla a 40 Hz: la misma prueba. | 40 FPS estables ("Cumple la meta"). **Péguenme el resultado.** | ⬜ |
| 38 | Gráficos integrados | En un portátil con Intel UHD 620 o Radeon Vega 8: calidad Baja a 720p y la prueba. | Jugable (30 FPS de promedio). Péguenme el resultado. | ⬜ |
| 39 | Calidad automática | En un PC donde nunca se abrió el juego (o borrando `settings.cfg`), ábranlo. | Una tarjeta dice que está midiendo (hasta 10 s) y después avisa la calidad elegida; Opciones la muestra. | ⬜ |
| 40 | Pantalla de carga | Cambien de lugar varias veces (el mapa, entrar al local, ir a la casa). | Sale la pantalla de carga con su barra; al entrar no hay tirones y nada de lo que se toque mientras carga pasa en el juego. | ⬜ |
| 41 | Gráficos avanzados | Opciones → "Más…": cambien las sombras, la gente decorativa y la neblina. | Cambia al instante, la calidad pasa a "Personalizada", cada parte dice qué hace y, al cerrar y abrir el juego, sigue igual. | ⬜ |

**Modo moderador**

| # | Prueba | Cómo probarlo | Qué debe pasar | ✅/❌ |
|---|---|---|---|---|
| 42 | Modo moderador | Desde el editor (F5) o con el juego abierto con `--moderador`: menú principal → "Modo moderador" (abajo a la izquierda). Elijan el barrio, el día 15 y lluvia; Entrar. En la partida, Esc → Modo moderador: "Que pase: ladrón" y después vayan a la pescadería abierta. | El día 15 dice que es la Feria; la plata no baja al comprar; el evento pasa al momento; la pescadería abre amoblada. Al volver al menú, sus partidas siguen como estaban. | ⬜ |
