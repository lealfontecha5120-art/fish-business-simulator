# Fase 12: calidad para el Acceso Anticipado

**Estado**: 🚧 en curso.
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
- **Rendimiento**: `tools/arte/medir.sh` (la misma medición de la Fase 11: plaza "calle" y "llena", barrio; Forward+ y OpenGL; Media y Baja). Los FPS de verdad se miden en el PC del jugador con F3 (`docs/arte/medir_fps.md`).
- **Partida completa con el robot** (nuevo, `tests/bot_campaign.tscn`): juega desde la carretilla hasta la casa en las escenas de verdad, día por día, como un jugador normal (4 s por pescado), y escribe `docs/balance/PARTIDA_ROBOT.md` con el día y el dinero de cada etapa y dónde se atasca. Corre con el tiempo del juego acelerado ×4 (el robot y los clientes hacen lo mismo; solo termina antes).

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
