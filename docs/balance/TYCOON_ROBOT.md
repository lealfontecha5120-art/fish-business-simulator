# Robot del tycoon (Fases 13 a 15)

Generado por `tests/bot_tycoon.tscn` en las escenas de verdad, a velocidad ×8. Cada noche guarda la partida, la
vuelve a cargar (como cerrar y abrir el juego) y compara la finca (día, plata, líneas, operarios, mejoras, cajas,
etapa, libreta, surtidor, jefe de planta, marca y laboratorio). Con un cuarto argumento empieza en la finca como la
deja el simulador después de esos días (el mismo modelo) y sigue jugando en la escena: compra etapas, el surtidor,
la marca, el jefe de planta y el laboratorio, cumple pedidos y deja un día en manos del jefe desde el resumen.
Desde la Fase 15 compra también la flota, las jaulas, la exportadora, las rutas y sus barcos de carga, y con un
quinto argumento "vender" vende la empresa la noche del final y sigue con la segunda partida.
Al empezar desde el simulador, las misiones de antes se cumplen todas juntas en el primer momento (por eso la
ganancia del segundo día del último caso incluye muchos premios).

## Desde el final del primer acto (compra la finca y juega 3 días)

`godot --headless --path . res://tests/bot_tycoon.tscn -- 3 informe.md 8`

- Primera caja: 6 s de juego en la finca.
- La línea 2: a los 22 min.
- Compras en la primera hora: 62.
- Mayor rato sin comprar en la primera hora: 5.4 min.
- Errores: ninguno.

| Día en la finca | Cajas | Pagaron los camiones | Ganancia del día | Plata | Líneas | Operarios |
|---|---|---|---|---|---|---|
| 1 | 93 | $1912.65 | $2144.69 | $310.20 | 1 | 4 |
| 2 | 142 | $3781.35 | $4849.14 | $1809.47 | 1 | 4 |
| 3 | 214 | $7249.05 | $10005.34 | $851.20 | 2 | 8 |

### Lo que pasó

- 0:00 Logro: Cinco estrellas
- 0:00 Logro: Manos a la obra
- 0:00 Logro: ¡Abierto!
- 0:00 Logro: Todo el Área Metropolitana
- 0:00 Logro: Vikingo
- 0:00 Logro: Día de récord
- 0:00 Misión: Una nueva vida
- 0:00 Logro: Nueva vida en Noruega
- Compra la finca con $2000.00 (quedan $396.00)
- 0:04 Misión: Manos a la banda
- 0:06 Primera caja
- 0:09 Misión: La primera caja
- 1:54 Misión: Equipo completo
- 1:54 Logro: Dueño de la banda
- 1:54 Misión: La planta en marcha
- 10:48 Misión: Cien cajas
- 21:42 Misión: La segunda línea
- 21:42 Logro: Dos líneas
- 22:26 Misión: Dos líneas en marcha

### Compras de la primera hora

- 0:00 value L1
- 0:00 value L1
- 0:00 value L1
- 0:00 value L1
- 0:00 value L1
- 0:00 value L1
- 0:00 value L1
- 0:04 operario L1 Recepción y pesaje
- 0:04 operario L1 Eviscerado
- 0:12 operario L1 Corte
- 1:54 operario L1 Empaque y carga
- 1:54 machine L1
- 1:54 operators L1
- 1:54 machine L1
- 1:54 operators L1
- 1:54 machine L1
- 2:39 machine L1
- 3:24 operators L1
- 4:09 value L1
- 4:55 value L1
- 6:30 machine L1
- 6:30 operators L1
- 8:01 value L1
- 9:36 machine L1
- 10:01 operators L1
- 10:38 cold L1
- 10:50 value L1
- 10:50 value L1
- 13:11 machine L1
- 16:21 value L1
- 21:42 puerta L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:46 operario L2 Recepción y pesaje
- 22:26 operario L2 Eviscerado
- 22:26 operario L2 Fileteado
- 22:26 operario L2 Empaque y carga
- 22:26 machine L2
- 22:26 operators L2
- 22:26 machine L2
- 22:26 machine L2
- 22:26 operators L2
- 22:26 machine L2
- 22:26 operators L2
- 22:30 machine L2
- 22:30 operators L2
- 23:42 trucks L1
- 23:42 cold L1
- 23:50 trucks L1
- 23:50 cold L1
- 23:58 value L2
- 25:10 machine L2
- 26:02 value L2
- 27:50 value L2
- 29:34 value L1

## Desde la nave (empieza después de 9 días del simulador y juega 3 días)

`godot --headless --path . res://tests/bot_tycoon.tscn -- 3 informe.md 8 9`

- Primera caja: 0 s de juego en la finca.
- Etapas compradas en la escena: la 2 a los 15 min.
- Al terminar: etapa 2, 3 líneas abiertas, 12 operarios, surtidor no, jefe de planta no, marca nivel 0, laboratorio { "cold": 0, "packing": 0, "automation": 0 }.
- Pedidos cumplidos: 0; casillas de la libreta: 12 de 32; días en manos del jefe: 0.
- Compras en la primera hora: 42.
- Mayor rato sin comprar en la primera hora: 13.9 min.
- Errores: ninguno.

| Día en la finca | Cajas | Pagaron los camiones | Ganancia del día | Plata | Líneas | Operarios |
|---|---|---|---|---|---|---|
| 1 | 288 | $14238.15 | $14576.15 | $13396.45 | 2 | 8 |
| 2 | 309 | $17537.25 | $70868.85 | $1833.33 | 3 | 12 |
| 3 | 412 | $30590.45 | $41428.10 | $16394.48 | 3 | 12 |

### Lo que pasó

- Empieza después de 9 días del simulador: etapa 1, 2 líneas abiertas, 8 operarios y $8454.27
- 0:00 Primera caja
- 0:04 Misión: Una nueva vida
- 0:04 Misión: La primera caja
- 0:04 Misión: La segunda línea
- 0:04 Logro: Vikingo
- 0:04 Logro: Nueva vida en Noruega
- 0:04 Logro: Dos líneas
- 3:47 Misión: Cien cajas
- 7:57 Logro: Empresario del mar
- 9:59 Logro: Día de récord
- 14:50 Misión: La nave
- 14:50 Compra la etapa 2 (La nave)
- 17:20 Misión: Un ejemplar trofeo
- 17:20 Logro: Ejemplar trofeo
- 17:22 Misión: Bacalao de Lofoten
- 17:26 Misión: Manos a la banda
- 17:26 Misión: Dos líneas en marcha
- 17:26 Misión: La planta en marcha
- 17:58 Misión: Equipo completo
- 17:58 Logro: Dueño de la banda
- 29:59 Misión: Mil cajas
- 29:59 Logro: Mil cajas

### Compras de la primera hora

- 0:53 value L1
- 14:50 etapa 2
- 17:22 puerta L3
- 17:22 value L3
- 17:22 value L3
- 17:22 value L3
- 17:22 value L3
- 17:22 value L3
- 17:22 value L3
- 17:22 value L3
- 17:22 value L3
- 17:22 value L3
- 17:26 operario L3 Recepción y pesaje
- 17:26 value L3
- 17:26 value L3
- 17:26 value L3
- 17:26 value L3
- 17:26 value L3
- 17:26 value L3
- 17:30 operario L3 Eviscerado
- 17:30 operario L3 Abierto en mariposa
- 17:58 operario L3 Empaque y carga
- 17:58 machine L3
- 17:58 machine L3
- 17:58 operators L3
- 17:58 machine L3
- 17:58 operators L3
- 17:58 machine L3
- 17:58 machine L3
- 17:58 operators L3
- 17:58 machine L3
- 18:02 operators L3
- 18:02 machine L3
- 19:22 trucks L1
- 19:22 cold L1
- 19:42 cold L1
- 19:46 machine L3
- 19:58 trucks L1
- 19:58 cold L1
- 20:02 operators L3
- 24:18 value L3
- 28:26 value L2

## Desde el complejo (empieza después de 46 días del simulador y juega 4 días)

`godot --headless --path . res://tests/bot_tycoon.tscn -- 4 informe.md 8 46`

- Primera caja: 0 s de juego en la finca.
- Etapas compradas en la escena: la 4 a los 13 min.
- Al terminar: etapa 4, 8 líneas abiertas, 32 operarios, surtidor sí, jefe de planta sí, marca nivel 6, laboratorio { "cold": 3, "packing": 3, "automation": 3 }.
- Pedidos cumplidos: 4; casillas de la libreta: 32 de 32; días en manos del jefe: 1.
- Compras en la primera hora: 93.
- Mayor rato sin comprar en la primera hora: 6.4 min.
- Errores: ninguno.

| Día en la finca | Cajas | Pagaron los camiones | Ganancia del día | Plata | Líneas | Operarios |
|---|---|---|---|---|---|---|
| 1 | 786 | $422819.10 | $446252.09 | $37631.94 | 6 | 24 |
| 2 | 1227 | $1003520.00 | $3155113.41 | $387762.28 | 7 | 28 |
| 3 | 1578 | $2546092.80 | $3539155.84 | $266049.51 | 8 | 32 |
| 4 | 1640 | $2510252.99 | $2620854.64 | $260171.23 | 8 | 32 |

### Lo que pasó

- Empieza después de 46 días del simulador: etapa 3, 6 líneas abiertas, 24 operarios y $124015.08
- 0:00 Primera caja
- 0:15 Misión: Una nueva vida
- 0:15 Misión: La primera caja
- 0:15 Misión: La segunda línea
- 0:15 Misión: La nave
- 0:15 Misión: Bacalao de Lofoten
- 0:15 Misión: La planta con muelle
- 0:15 Logro: Vikingo
- 0:15 Logro: Empresario del mar
- 0:15 Logro: Nueva vida en Noruega
- 0:15 Logro: Dos líneas
- 1:19 Misión: Cien cajas
- 9:59 Logro: Día de récord
- 10:47 Misión: Una estrella en el plato
- 10:47 Logro: Una estrella
- 12:56 Misión: Mil cajas
- 12:56 Logro: Mil cajas
- 12:59 Misión: El complejo industrial
- 12:59 Compra la etapa 4 (El complejo industrial)
- 12:59 Misión: El jefe de planta
- 12:59 Misión: La libreta casi llena
- 13:03 Misión: Manos a la banda
- 13:03 Misión: Dos líneas en marcha
- 13:03 Misión: La planta en marcha
- 13:27 Misión: Equipo completo
- 13:27 Logro: Dueño de la banda
- 14:21 Misión: El montacargas
- 19:59 Misión: Un ejemplar trofeo
- 19:59 Logro: Ejemplar trofeo
- Día 103 en manos del jefe de planta: pagó $1222298.22
- 20:02 Misión: Ocho líneas
- 20:02 Logro: Ocho líneas
- 21:32 Misión: Pedidos cumplidos
- 22:44 Logro: La libreta completa

### Compras de la primera hora

- 3:16 value L2
- 9:40 value L1
- 12:59 etapa 4
- 12:59 jefe de planta
- 12:59 puerta L7
- 12:59 value L7
- 12:59 value L7
- 12:59 value L7
- 12:59 value L7
- 12:59 value L7
- 12:59 value L7
- 12:59 value L7
- 13:03 operario L7 Recepción y pesaje
- 13:03 value L7
- 13:03 value L7
- 13:03 value L7
- 13:03 value L7
- 13:03 value L7
- 13:03 packing
- 13:03 automation
- 13:03 cold
- 13:03 value L7
- 13:07 operario L7 Lavado
- 13:07 value L7
- 13:07 value L7
- 13:07 packing
- 13:07 automation
- 13:27 operario L7 Clasificado
- 13:27 operario L7 Empaque y carga
- 13:27 machine L7
- 13:27 machine L7
- 13:27 machine L7
- 13:27 machine L7
- 13:27 operators L7
- 13:27 machine L7
- 13:27 machine L7
- 13:27 machine L7
- 13:32 operators L7
- 13:32 machine L7
- 14:21 forklift
- 14:21 forklift
- 14:21 forklift
- 14:21 forklift
- 14:21 forklift
- 14:21 forklift
- 14:21 forklift
- 14:21 forklift
- 14:38 cold
- 16:00 forklift
- 17:38 value L7
- 20:02 puerta L8
- 20:02 value L8
- 20:02 value L8
- 20:02 value L8
- 20:02 value L8
- 20:02 value L8
- 20:02 value L8
- 20:02 value L8
- 20:02 value L8
- 20:02 value L8
- 20:06 operario L8 Tanques de agua viva
- 20:06 value L8
- 20:06 value L8
- 20:06 value L8
- 20:06 value L8
- 20:06 value L8
- 20:18 value L8
- 20:26 operario L8 Corte de patas
- 20:38 operario L8 Congelado
- 20:38 operario L8 Empaque y carga
- 20:38 machine L8
- 20:38 machine L8
- 20:38 machine L8
- 20:38 machine L8
- 20:38 operators L8
- 20:38 machine L8
- 20:58 machine L8
- 21:14 operators L8
- 21:14 machine L8
- 21:34 machine L8
- 21:50 value L7
- 22:46 value L6
- 23:58 value L5
- 25:30 value L4
- 26:42 value L3
- 28:14 value L2
- 29:26 value L1
- 30:54 value L8
- 32:42 value L7
- 34:52 value L6
- 36:39 packing
- 38:10 automation
- 39:50 cold

## Desde la exportadora hasta el final y la venta (Fase 15: empieza después de 74 días del simulador y juega 9 días)

`godot --headless --path . res://tests/bot_tycoon.tscn -- 9 informe.md 8 74 vender`

Con el quinto argumento "vender", la noche del final cierra la escena del final y vende la empresa a los socios; los
días 5 a 9 son la segunda partida (desde la finca con una línea, la plata de arranque y los socios). Por eso "Al
terminar" muestra la empresa nueva (etapa 1) y la flota, las jaulas y las rutas en cero. Los premios de las misiones
de la segunda partida salen solo de sus propios días (antes de corregirlo, el robot mostró que la primera pagaba
millones con lo vendido por la empresa anterior).

- Primera caja: 0 s de juego en la finca.
- Etapas compradas en la escena: ninguna.
- Al terminar: etapa 1, 2 líneas abiertas, 8 operarios, surtidor no, jefe de planta no, marca nivel 0, laboratorio { "cold": 0, "packing": 0, "automation": 0 }.
- Pedidos cumplidos: 4; casillas de la libreta: 32 de 32; días en manos del jefe: 1.
- Fase 15: barcos 0, jaulas 0, rutas {  }, socios 24; el final el día 133; la venta de la empresa: 24 socios.
- Compras en la primera hora: 71.
- Mayor rato sin comprar en la primera hora: 6.9 min.
- Errores: ninguno.

| Día en la finca | Cajas | Pagaron los camiones | Ganancia del día | Plata | Líneas | Operarios |
|---|---|---|---|---|---|---|
| 1 | 1790 | $6653316.90 | $6990805.25 | $3275245.85 | 8 | 32 |
| 2 | 1785 | $6215555.62 | $6433834.14 | $321312.41 | 8 | 32 |
| 3 | 1786 | $6479816.36 | $12320365.75 | $4119514.42 | 8 | 32 |
| 4 | 1788 | $7485511.29 | $10524126.03 | $5225570.93 | 8 | 32 |
| 5 | 116 | $3503.38 | $3232.13 | $612.26 | 2 | 8 |
| 6 | 232 | $10994.97 | $10922.97 | $1614.15 | 2 | 8 |
| 7 | 269 | $15561.12 | $15489.12 | $964.12 | 2 | 8 |
| 8 | 286 | $18489.92 | $18417.92 | $6331.79 | 2 | 8 |
| 9 | 287 | $19996.39 | $19924.39 | $4127.55 | 2 | 8 |

### Lo que pasó

- Empieza después de 74 días del simulador: etapa 6, 8 líneas abiertas, 32 operarios y $3722537.98
- 0:00 Primera caja
- 0:00 Misión: Una nueva vida
- 0:00 Misión: La segunda línea
- 0:00 Misión: La nave
- 0:00 Misión: Bacalao de Lofoten
- 0:00 Misión: La planta con muelle
- 0:00 Misión: El complejo industrial
- 0:00 Misión: Ocho líneas
- 0:00 Misión: La flota propia
- 0:00 Misión: Mercados lejanos
- 0:00 Logro: Vikingo
- 0:00 Logro: Empresario del mar
- 0:00 Logro: Nueva vida en Noruega
- 0:00 Logro: Dos líneas
- 0:00 Logro: Ocho líneas
- 0:14 Misión: La primera caja
- 0:30 Misión: Una estrella en el plato
- 0:30 Logro: Una estrella
- 0:47 Misión: Cien cajas
- 5:44 Misión: Mil cajas
- 5:44 Logro: Mil cajas
- 9:59 Logro: Día de récord
- Día 130 en manos del jefe de planta: pagó $3964308.27
- 21:36 Misión: Pedidos cumplidos
- 29:58 Misión: Ojo de pescador
- 39:58 Misión: La mayor empresa de Noruega
- 39:58 Logro: La mayor empresa de Noruega
- Día 133: ¡la mayor empresa de pescado de Noruega! (Empezó con una carretilla en Bucaramanga y hoy su empresa es la más grande de Noruega: 133 días de trabajo, 8763 cajas vendidas en la finca y $31752245.44 ganados con la empresa.)
- 39:58 Logro: Socios
- Día 133: vende la empresa y empieza de nuevo con 24 socios
- 40:02 Misión: Manos a la banda
- 40:02 Misión: La planta en marcha
- 41:41 Misión: Equipo completo
- 41:41 Logro: Dueño de la banda
- 44:43 Misión: Dos líneas en marcha
- 59:57 Logro: Semana redonda

### Compras de la primera hora

- 0:00 value L1
- 5:28 value L8
- 10:01 value L7
- 11:23 route:japan
- 14:25 ship:japan
- 19:54 ship:japan
- 21:38 value L6
- 28:30 value L5
- 30:46 value L4
- 37:08 value L3
- 40:02 operario L1 Recepción y pesaje
- 40:02 puerta L2
- 40:02 value L1
- 40:02 value L1
- 40:02 value L2
- 40:02 value L1
- 40:02 value L2
- 40:02 value L1
- 40:02 value L2
- 40:06 operario L1 Eviscerado
- 40:56 operario L1 Corte
- 41:41 operario L1 Empaque y carga
- 41:41 operario L2 Recepción y pesaje
- 41:41 machine L1
- 42:27 operario L2 Eviscerado
- 43:12 operario L2 Fileteado
- 43:53 operators L1
- 43:53 machine L1
- 43:53 operators L1
- 44:43 operario L2 Empaque y carga
- 44:43 machine L2
- 44:43 operators L2
- 44:43 value L1
- 44:43 machine L1
- 45:28 machine L2
- 45:28 value L2
- 45:28 value L1
- 46:18 value L2
- 46:18 value L1
- 46:18 machine L1
- 47:08 operators L1
- 47:08 machine L2
- 47:08 operators L2
- 47:49 value L2
- 47:49 value L1
- 48:34 value L2
- 48:34 value L1
- 49:12 cold L1
- 49:20 machine L1
- 49:20 operators L1
- 49:20 machine L2
- 50:01 operators L2
- 50:01 value L2
- 50:55 value L1
- 51:28 trucks L1
- 51:28 cold L1
- 51:36 machine L1
- 51:36 operators L1
- 52:09 value L2
- 52:34 trucks L1
- 52:34 cold L1
- 52:38 machine L2
- 53:03 operators L2
- 53:28 value L1
- 53:53 value L2
- 54:51 value L1
- 55:15 machine L1
- 56:13 machine L2
- 57:07 value L2
- 58:05 value L1
- 58:59 value L2

## La partida completa del segundo acto (Fase 16: desde el final del primer acto, 100 días en la finca)

Fase 16, Paso 3: sin los atajos del simulador. Empieza con la partida del final del primer acto, compra la finca y
juega 100 días seguidos en las escenas de verdad (a velocidad ×8), guardando y cargando cada noche. Llega al final (la
exportadora y el día de la meta) a los 790 minutos de juego en la finca (unas 13 horas), sin errores en los 100 días.

Generado por `tests/bot_tycoon.tscn`: llega desde la pescadería con el permiso de Noruega, compra la finca
en el resumen de la noche y juega 100 días en la finca, en las escenas de verdad (ver el encabezado del
script). Llega con $396.00 después de comprar la finca, con la remesa de la pescadería cada noche.

- Primera caja: 6 s de juego en la finca.
- La línea 2: a los 22 min.
- Compras en la primera hora: 75.
- Mayor rato sin comprar en la primera hora: 5.4 min.
- Errores: ninguno.

| Día en la finca | Cajas | Pagaron los camiones | Ganancia del día | Plata | Líneas | Operarios |
|---|---|---|---|---|---|---|
| 1 | 93 | $1912.65 | $2144.69 | $310.20 | 1 | 4 |
| 2 | 142 | $3781.35 | $4849.14 | $1809.47 | 1 | 4 |
| 3 | 213 | $7215.30 | $9971.59 | $817.45 | 2 | 8 |
| 4 | 274 | $10470.45 | $10534.24 | $2881.70 | 2 | 8 |
| 5 | 281 | $11815.50 | $15457.29 | $8063.51 | 2 | 8 |
| 6 | 288 | $13087.65 | $13151.44 | $5953.83 | 2 | 8 |
| 7 | 287 | $13622.40 | $13686.19 | $3831.60 | 2 | 8 |
| 8 | 287 | $14084.40 | $14148.19 | $8345.82 | 2 | 8 |
| 9 | 288 | $14261.25 | $21124.04 | $9469.86 | 2 | 8 |
| 10 | 339 | $20681.88 | $39182.60 | $1957.81 | 3 | 12 |
| 11 | 410 | $30393.71 | $32541.89 | $5767.57 | 3 | 12 |
| 12 | 412 | $34956.54 | $36738.48 | $15248.56 | 3 | 12 |
| 13 | 413 | $33991.85 | $35717.99 | $12068.52 | 3 | 12 |
| 14 | 412 | $34849.01 | $36716.98 | $28530.08 | 3 | 12 |
| 15 | 412 | $37464.54 | $39438.35 | $13453.45 | 3 | 12 |
| 16 | 413 | $35491.62 | $37203.66 | $21286.75 | 3 | 12 |
| 17 | 413 | $45254.42 | $47163.18 | $68449.93 | 3 | 12 |
| 18 | 490 | $62697.13 | $71920.93 | $10510.28 | 4 | 16 |
| 19 | 528 | $70135.64 | $74083.42 | $27129.45 | 4 | 16 |
| 20 | 527 | $76336.02 | $80619.65 | $32556.02 | 4 | 16 |
| 21 | 527 | $77068.69 | $81554.99 | $31013.15 | 4 | 16 |
| 22 | 528 | $77696.76 | $82097.77 | $59957.98 | 4 | 16 |
| 23 | 528 | $68152.58 | $72395.56 | $17735.79 | 4 | 16 |
| 24 | 527 | $75794.99 | $80530.61 | $98266.40 | 4 | 16 |
| 25 | 528 | $77073.20 | $118693.84 | $56760.24 | 4 | 16 |
| 26 | 604 | $123759.06 | $171920.26 | $31210.40 | 5 | 20 |
| 27 | 658 | $161986.64 | $174785.02 | $17531.80 | 5 | 20 |
| 28 | 659 | $194318.88 | $324885.43 | $49258.19 | 5 | 20 |
| 29 | 661 | $198318.86 | $208719.41 | $83264.33 | 5 | 20 |
| 30 | 659 | $169164.41 | $178273.33 | $43477.73 | 5 | 20 |
| 31 | 660 | $198175.76 | $208556.48 | $134906.21 | 5 | 20 |
| 32 | 660 | $209364.73 | $220206.76 | $114129.15 | 5 | 20 |
| 33 | 660 | $205395.04 | $215695.19 | $199992.47 | 5 | 20 |
| 34 | 710 | $259469.25 | $294513.82 | $28703.25 | 6 | 24 |
| 35 | 781 | $356101.29 | $608494.26 | $220121.49 | 6 | 24 |
| 36 | 787 | $442497.21 | $463567.68 | $197154.18 | 6 | 24 |
| 37 | 785 | $443992.68 | $464905.00 | $82112.78 | 6 | 24 |
| 38 | 784 | $451761.00 | $473484.48 | $97126.27 | 6 | 24 |
| 39 | 786 | $439543.45 | $460679.93 | $53119.86 | 6 | 24 |
| 40 | 785 | $465676.74 | $488107.60 | $281563.73 | 6 | 24 |
| 41 | 784 | $480099.07 | $503868.71 | $512460.94 | 6 | 24 |
| 42 | 1035 | $792510.99 | $1310988.96 | $99069.26 | 7 | 28 |
| 43 | 1437 | $1304818.26 | $1368609.13 | $184965.32 | 7 | 28 |
| 44 | 1431 | $1407679.28 | $1475941.37 | $105205.23 | 7 | 28 |
| 45 | 1460 | $1496566.47 | $1569301.53 | $103799.20 | 7 | 28 |
| 46 | 1676 | $1929825.30 | $2025867.71 | $196404.17 | 7 | 28 |
| 47 | 1667 | $2030216.38 | $2130550.06 | $1214111.71 | 7 | 28 |
| 48 | 1760 | $3985109.06 | $5392247.03 | $431044.69 | 8 | 32 |
| 49 | 1788 | $3966561.27 | $4123629.08 | $611083.10 | 8 | 32 |
| 50 | 1789 | $3629765.63 | $3793102.03 | $543627.26 | 8 | 32 |
| 51 | 1785 | $3837637.73 | $4009997.98 | $1107221.86 | 8 | 32 |
| 52 | 1789 | $3918174.00 | $4096091.82 | $1426639.60 | 8 | 32 |
| 53 | 1790 | $4472036.45 | $4670898.14 | $1796075.80 | 8 | 32 |
| 54 | 1787 | $4195632.82 | $4385413.09 | $1184203.99 | 8 | 32 |
| 55 | 1789 | $4038630.96 | $4221465.32 | $1737901.35 | 8 | 32 |
| 56 | 1785 | $4182549.88 | $4372295.25 | $2056848.80 | 8 | 32 |
| 57 | 1790 | $4456591.85 | $4657352.77 | $2234739.25 | 8 | 32 |
| 58 | 1788 | $3875296.07 | $4049480.73 | $1333847.19 | 8 | 32 |
| 59 | 1789 | $4626293.05 | $4834055.76 | $849639.41 | 8 | 32 |
| 60 | 1867 | $4922825.91 | $5142726.39 | $3248572.12 | 8 | 32 |
| 61 | 1847 | $5141247.54 | $7607652.39 | $776224.51 | 8 | 32 |
| 62 | 1849 | $5945566.99 | $6184795.06 | $2213019.57 | 8 | 32 |
| 63 | 1847 | $6281846.90 | $6519948.72 | $2855613.99 | 8 | 32 |
| 64 | 1848 | $6326083.60 | $6566947.83 | $2927341.46 | 8 | 32 |
| 65 | 1849 | $6375114.17 | $6617912.62 | $2367213.54 | 8 | 32 |
| 66 | 1847 | $5996095.27 | $6223347.27 | $879078.68 | 8 | 32 |
| 67 | 1849 | $6043885.18 | $6272142.84 | $2996601.78 | 8 | 32 |
| 68 | 1784 | $6533849.60 | $6781306.63 | $818983.78 | 8 | 32 |
| 69 | 1790 | $6423183.02 | $6664704.81 | $2656999.70 | 8 | 32 |
| 70 | 1785 | $7067163.49 | $7319100.64 | $5116100.34 | 8 | 32 |
| 71 | 1790 | $8091336.99 | $8368794.87 | $3076736.42 | 8 | 32 |
| 72 | 1786 | $7541144.57 | $7797350.96 | $5422948.27 | 8 | 32 |
| 73 | 1789 | $7554212.47 | $7817045.69 | $1485285.35 | 8 | 32 |
| 74 | 1789 | $7455536.54 | $7713932.01 | $3162871.27 | 8 | 32 |
| 75 | 1784 | $7496339.30 | $7750092.28 | $4580024.75 | 8 | 32 |
| 76 | 1790 | $8062417.40 | $8339711.11 | $6262233.94 | 8 | 32 |
| 77 | 1786 | $7562371.24 | $7824552.68 | $7088087.73 | 8 | 32 |
| 78 | 1790 | $7652277.02 | $7914912.70 | $7645618.22 | 8 | 32 |
| 79 | 1790 | $7991634.52 | $16028308.46 | $4673926.68 | 8 | 32 |
| 80 | 1787 | $8380716.87 | $8652148.79 | $2146075.47 | 8 | 32 |
| 81 | 1788 | $8609864.16 | $8871163.91 | $3017239.38 | 8 | 32 |
| 82 | 1787 | $9531196.92 | $9814654.09 | $3651893.47 | 8 | 32 |
| 83 | 1788 | $9295952.65 | $9576872.63 | $5494318.05 | 8 | 32 |
| 84 | 1786 | $9348375.94 | $9628539.62 | $7218705.97 | 8 | 32 |
| 85 | 1790 | $9551227.56 | $9838539.54 | $8748006.03 | 8 | 32 |
| 86 | 1788 | $9488685.33 | $9770113.26 | $1035031.29 | 8 | 32 |
| 87 | 1786 | $10248497.66 | $15273078.14 | $1908109.43 | 8 | 32 |
| 88 | 1790 | $10342031.82 | $10607142.05 | $6735251.48 | 8 | 32 |
| 89 | 1788 | $11333099.24 | $11617293.02 | $9169783.24 | 8 | 32 |
| 90 | 1788 | $10759346.99 | $11033777.01 | $724182.47 | 8 | 32 |
| 91 | 1785 | $10915910.41 | $11193600.97 | $2091783.44 | 8 | 32 |
| 92 | 1790 | $10747240.76 | $11025027.79 | $3290811.23 | 8 | 32 |
| 93 | 1790 | $11757384.07 | $12055630.08 | $5198327.92 | 8 | 32 |
| 94 | 1787 | $11248066.93 | $11529560.93 | $6059684.65 | 8 | 32 |
| 95 | 1789 | $10886688.98 | $11164064.34 | $6008799.32 | 8 | 32 |
| 96 | 1786 | $10943069.70 | $11228790.51 | $5776569.86 | 8 | 32 |
| 97 | 1790 | $10531937.02 | $10807953.58 | $4536126.19 | 8 | 32 |
| 98 | 1789 | $11461788.57 | $11754326.20 | $3624574.79 | 8 | 32 |
| 99 | 1785 | $11438115.58 | $11726239.16 | $2035810.12 | 8 | 32 |
| 100 | 1789 | $12977811.14 | $13269247.91 | $1307660.25 | 8 | 32 |

### Lo que pasó

- 0:00 Logro: Cinco estrellas
- 0:00 Logro: Manos a la obra
- 0:00 Logro: ¡Abierto!
- 0:00 Logro: Todo el Área Metropolitana
- 0:00 Logro: Vikingo
- 0:00 Logro: Día de récord
- 0:00 Misión: Una nueva vida
- 0:00 Logro: Nueva vida en Noruega
- Compra la finca con $2000.00 (quedan $396.00)
- 0:04 Misión: Manos a la banda
- 0:06 Primera caja
- 0:09 Misión: La primera caja
- 1:54 Misión: Equipo completo
- 1:54 Logro: Dueño de la banda
- 1:54 Misión: La planta en marcha
- 10:48 Misión: Cien cajas
- 21:42 Misión: La segunda línea
- 21:42 Logro: Dos líneas
- 22:30 Misión: Dos líneas en marcha
- 49:58 Misión: Mil cajas
- 49:58 Logro: Mil cajas
- 69:58 Logro: Semana redonda
- 81:19 Logro: Empresario del mar
- 88:19 Misión: La nave
- 88:19 Compra la etapa 2 (La nave)
- 94:15 Misión: Un ejemplar trofeo
- 94:15 Logro: Ejemplar trofeo
- 94:15 Misión: Bacalao de Lofoten
- 243:19 Misión: La planta con muelle
- 243:19 Compra la etapa 3 (La planta con muelle)
- 256:21 Misión: El montacargas
- 270:39 Misión: Pedidos cumplidos
- 270:39 Misión: Una estrella en el plato
- 270:39 Logro: Una estrella
- 344:48 Misión: La libreta casi llena
- 349:52 Misión: Ojo de pescador
- 411:57 Misión: El complejo industrial
- 411:57 Compra la etapa 4 (El complejo industrial)
- 411:57 Misión: El jefe de planta
- Día 99 en manos del jefe de planta: pagó $635861.11
- 469:49 Misión: Ocho líneas
- 469:49 Logro: Ocho líneas
- 474:09 Logro: La libreta completa
- 605:32 Misión: La flota propia
- 605:32 Compra la etapa 5 (La flota y la acuicultura)
- 789:03 Misión: Mercados lejanos
- 789:03 Compra la etapa 6 (La exportadora)
- 789:40 Misión: La mayor empresa de Noruega
- 789:40 Logro: La mayor empresa de Noruega
- Día 136: ¡la mayor empresa de pescado de Noruega! (Empezó con una carretilla en Bucaramanga y hoy su empresa es la más grande de Noruega: 136 días de trabajo, 88413 cajas vendidas en la finca y $208881901.95 ganados con la empresa.)
- 867:56 Misión: Al mundo entero

### Compras de la primera hora

- 0:00 value L1
- 0:00 value L1
- 0:00 value L1
- 0:00 value L1
- 0:00 value L1
- 0:00 value L1
- 0:00 value L1
- 0:04 operario L1 Recepción y pesaje
- 0:04 operario L1 Eviscerado
- 0:12 operario L1 Corte
- 1:54 operario L1 Empaque y carga
- 1:54 machine L1
- 1:54 operators L1
- 1:54 machine L1
- 1:54 operators L1
- 1:54 machine L1
- 2:39 machine L1
- 3:24 operators L1
- 4:09 value L1
- 4:55 value L1
- 6:30 machine L1
- 6:30 operators L1
- 8:01 value L1
- 9:36 machine L1
- 10:01 operators L1
- 10:38 cold L1
- 10:50 value L1
- 10:50 value L1
- 13:11 machine L1
- 16:21 value L1
- 21:42 puerta L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:42 value L2
- 21:46 operario L2 Recepción y pesaje
- 22:30 operario L2 Eviscerado
- 22:30 operario L2 Fileteado
- 22:30 operario L2 Empaque y carga
- 22:30 machine L2
- 22:30 operators L2
- 22:30 machine L2
- 22:30 machine L2
- 22:30 operators L2
- 22:30 machine L2
- 22:30 operators L2
- 22:34 machine L2
- 22:34 operators L2
- 23:46 trucks L1
- 23:46 cold L1
- 23:54 trucks L1
- 23:54 cold L1
- 23:58 value L2
- 25:10 machine L2
- 26:02 value L2
- 27:50 value L2
- 29:14 value L1
- 31:02 machine L1
- 31:30 operators L1
- 33:10 machine L2
- 33:38 operators L2
- 35:42 value L2
- 37:50 value L1
- 40:31 value L2
- 43:12 value L1
- 45:53 machine L2
- 46:43 operators L2
- 50:01 value L2
- 50:51 value L1
- 55:57 value L2
