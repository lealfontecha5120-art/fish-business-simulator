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
- Mayor rato sin comprar en la primera hora: 6.6 min.
- Errores: ninguno.

| Día en la finca | Cajas | Pagaron los camiones | Ganancia del día | Plata | Líneas | Operarios |
|---|---|---|---|---|---|---|
| 1 | 1790 | $6653334.24 | $6990822.59 | $3275263.19 | 8 | 32 |
| 2 | 1785 | $6238346.95 | $6457865.01 | $345360.62 | 8 | 32 |
| 3 | 1786 | $6482716.38 | $12330999.38 | $4154196.26 | 8 | 32 |
| 4 | 1789 | $7611493.49 | $10658408.16 | $5394534.90 | 8 | 32 |
| 5 | 116 | $3503.38 | $3232.13 | $612.26 | 2 | 8 |
| 6 | 232 | $11034.28 | $10962.28 | $1653.46 | 2 | 8 |
| 7 | 270 | $15645.93 | $15573.93 | $1088.24 | 2 | 8 |
| 8 | 285 | $18414.88 | $18342.88 | $6380.87 | 2 | 8 |
| 9 | 288 | $20114.71 | $20042.71 | $4294.95 | 2 | 8 |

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
- Día 133: ¡la mayor empresa de pescado de Noruega! (Empezó con una carretilla en Bucaramanga y hoy su empresa es la más grande de Noruega: 133 días de trabajo, 8764 cajas vendidas en la finca y $31909325.41 ganados con la empresa.)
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
- 28:14 value L5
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
- 50:51 value L1
- 51:24 trucks L1
- 51:24 cold L1
- 51:36 machine L1
- 51:36 operators L1
- 52:01 trucks L1
- 52:01 cold L1
- 52:05 value L2
- 52:30 machine L2
- 52:55 operators L2
- 53:20 value L1
- 53:49 value L2
- 54:42 value L1
- 55:36 machine L1
- 56:01 machine L2
- 56:59 value L2
- 57:52 value L1
- 58:46 value L2
