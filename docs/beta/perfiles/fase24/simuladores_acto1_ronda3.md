# Jugador sintético: Jugador de simuladores (acto 1)

> **Simulado**: lo jugó un robot con el perfil "simuladores" (tests/perfiles.gd) en las escenas de verdad. No es una persona.
> Tiempos en horas:minutos de juego a velocidad normal (el día jugado más el rato en los menús).

- Perfil: 6 s por pescado, lectura ×0.0, errores de corte 3 %, de precio 3 %, deja ir 0 % de los clientes, reserva ×0.0.
- Jugado: 9:21 (día 56), 104 novedades.
- Primera venta: a los 0:00 (0.7 min).
- Atascos de más de 2 minutos: 1.
- Tramos de más de 20 minutos sin algo nuevo: 2.
- Errores del motor: 0 · avisos: 0.
- FPS del servidor: 118 de promedio (sin pantalla: no hay llamadas de dibujo que medir).
- Efectos que suenan iguales (el mismo archivo) más de 6 veces en un minuto: 0.
- Etapas: Primera mejora (día 1), Permiso de la plaza (día 2), Triciclo (día 37), Compra del local (día 9), Local renovado (día 11), Pescadería abierta (día 13), Casa propia (día 22).
- Días sin avanzar de etapa (el robot de siempre los anota como atascos de días): 1.

## Efectos: lo más que suena el mismo archivo en un minuto
| Archivo | Veces en un minuto (máximo) | Veces en total |
|---|---|---|
| scale_4 | 6 | 327 |
| scale_3@0.97 | 5 | 297 |
| scale@0.94 | 5 | 323 |
| scale_5@1.06 | 5 | 309 |
| scale_3@0.94 | 5 | 294 |
| scale_2@0.94 | 5 | 272 |
| scale_3@1.06 | 5 | 305 |
| coins_2@0.94 | 5 | 227 |
| scale_3@1.03 | 5 | 296 |
| scale | 5 | 287 |
| done@1.10 | 5 | 260 |
| scale_2 | 5 | 314 |
| scale_5@1.03 | 5 | 302 |
| scale_3 | 5 | 281 |
| phone | 5 | 220 |

## Atascos (más de 2 minutos sin avanzar)
- 5:11 (día 32) en local_esperanza, 11:08 · atendiendo (3 en la fila)

## Tramos de más de 20 minutos sin algo nuevo
- de 4:51 a 5:33 (42 min), hasta: Misión: Mil doscientos cincuenta pescados
- de 6:19 a 6:58 (40 min), hasta: Zona: Noruega: puerto de Bergvik

## Cada día (variedad, aspecto 9)
Días iguales al anterior (mismo lugar, mismos eventos, mismos tipos de cliente y el mismo "cliente del día"): **0**. Semanas sin nada nuevo: **0**.

| Día | Lugar | Clima | Temporada | Noticias | Eventos | Cliente del día | Clientes (tipo × veces) | ¿Igual al anterior? |
|---|---|---|---|---|---|---|---|---|
| 2 | barrio | rain |  | crowd  |  | sancocho | sancocho ×16, habitual ×24 |  |
| 3 | plaza | rain |  | shortage cachama, crowd  | tourist_bus | semanal | semanal ×35, chef ×6, sancocho ×17, habitual ×46, turista ×5 |  |
| 4 | plaza | cloudy |  | crowd  | inspection | chef | habitual ×82, sancocho ×24, semanal ×21, regateador ×50, chef ×18 |  |
| 5 | plaza | rain |  | crowd  | influencer | regateador | regateador ×87, habitual ×48, sancocho ×21, semanal ×13, chef ×2, influencer ×1 |  |
| 6 | plaza | rain |  | crowd  | tourist_bus | exigente | sancocho ×25, habitual ×67, regateador ×56, semanal ×21, exigente ×27, turista ×5, chef ×7 |  |
| 7 | plaza | sunny |  | shortage pargo, crowd  | inspection, tourist_bus | chef | habitual ×123, regateador ×84, sancocho ×32, semanal ×27, exigente ×34, chef ×26, turista ×5 |  |
| 8 | plaza | cloudy |  | crowd  | thief, tourist_bus | sancocho | habitual ×48, exigente ×16, sancocho ×48, regateador ×31, semanal ×12, turista ×23, chef ×3 |  |
| 9 | plaza | sunny |  | crowd  |  | regateador | regateador ×85, sancocho ×23, turista ×14, habitual ×48, exigente ×16, semanal ×15, chef ×2 |  |
| 10 | local_esperanza | sunny |  | deal bocachico, crowd  |  | exigente |  |  |
| 11 | local_esperanza | sunny |  | crowd  |  | turista |  |  |
| 12 | plaza | sunny |  | shortage bagre, crowd  | tourist_bus, wedding, inspection | exigente | habitual ×60, chef ×6, regateador ×62, exigente ×54, sancocho ×30, turista ×24, semanal ×24, restaurantero ×39, boda ×1 |  |
| 13 | plaza | sunny |  | deal cachama, crowd  | wedding, tourist_bus | chef | semanal ×41, sancocho ×43, restaurantero ×43, turista ×38, habitual ×116, regateador ×89, exigente ×27, chef ×23, boda ×1 |  |
| 14 | local_esperanza | cloudy | quincena | crowd  |  | turista | sancocho ×6, regateador ×20, habitual ×44, turista ×11, exigente ×13, semanal ×13, restaurantero ×5 |  |
| 15 | local_esperanza | sunny | feria_bucaramanga | crowd  |  | semanal | habitual ×36, semanal ×9, turista ×8, regateador ×18, sancocho ×6, restaurantero ×1, exigente ×16 |  |
| 16 | local_esperanza | sunny | feria_bucaramanga | deal bocachico, crowd  |  | chef | habitual ×41, exigente ×9, regateador ×13, sancocho ×5, turista ×6, semanal ×1 |  |
| 17 | local_esperanza | sunny | feria_bucaramanga | crowd  |  | sancocho | habitual ×50, regateador ×14, sancocho ×19, semanal ×5, exigente ×8, turista ×6, restaurantero ×2 |  |
| 18 | local_esperanza | rain |  | crowd  |  | restaurantero | regateador ×7, habitual ×19, sancocho ×4, restaurantero ×3, semanal ×2, exigente ×3, turista ×1 |  |
| 19 | local_esperanza | cloudy |  | deal bocachico, shortage pargo, crowd  |  | turista | restaurantero ×4, habitual ×37, regateador ×22, sancocho ×16, exigente ×12, semanal ×8, turista ×2 |  |
| 20 | local_esperanza | cloudy |  | deal cachama, crowd  | wedding, influencer | sancocho | restaurantero ×4, habitual ×37, semanal ×5, regateador ×10, sancocho ×27, exigente ×7, boda ×1, influencer ×1, turista ×1 |  |
| 21 | local_esperanza | sunny |  | crowd  |  | semanal | regateador ×24, semanal ×12, habitual ×43, sancocho ×7, exigente ×9, restaurantero ×5, turista ×1 |  |
| 22 | local_esperanza | cloudy |  | crowd  |  | chef | habitual ×30, turista ×7, sancocho ×5, semanal ×3, regateador ×22, exigente ×9, restaurantero ×3 |  |
| 23 | local_esperanza | cloudy |  | crowd  | influencer | regateador | habitual ×24, exigente ×3, sancocho ×6, regateador ×30, turista ×4, restaurantero ×4, influencer ×1, semanal ×3 |  |
| 24 | local_esperanza | cloudy |  | deal bocachico, crowd  |  | chef | habitual ×44, regateador ×19, semanal ×2, turista ×2, sancocho ×7, restaurantero ×2, exigente ×4 |  |
| 25 | local_esperanza | sunny |  | deal bocachico, crowd  |  | semanal | sancocho ×3, semanal ×10, habitual ×28, exigente ×9, turista ×2, regateador ×17, restaurantero ×1 |  |
| 26 | giron | rain |  | crowd  | influencer, inspection, thief | sancocho | exigente ×20, chef ×13, turista ×33, sancocho ×15, restaurantero ×15, habitual ×28, semanal ×5, regateador ×14, influencer ×1 |  |
| 27 | local_esperanza | sunny |  | crowd  |  | turista | habitual ×47, regateador ×13, sancocho ×13, semanal ×6, exigente ×11, restaurantero ×3, turista ×7 |  |
| 28 | floridablanca | rain |  | crowd  | inspection | semanal | restaurantero ×31, exigente ×52, semanal ×20, habitual ×41, turista ×10, chef ×22, regateador ×10, sancocho ×5 |  |
| 29 | local_esperanza | sunny | quincena | crowd  |  | chef | habitual ×53, turista ×4, exigente ×9, regateador ×22, semanal ×9, sancocho ×6, restaurantero ×3 |  |
| 30 | local_esperanza | cloudy |  | crowd  |  | semanal | sancocho ×6, semanal ×21, regateador ×11, habitual ×25, exigente ×10, turista ×2 |  |
| 31 | local_esperanza | cloudy |  | crowd  |  | turista | regateador ×13, habitual ×40, sancocho ×8, exigente ×6, restaurantero ×2, semanal ×2, turista ×1 |  |
| 32 | local_esperanza | sunny |  | crowd  |  | exigente | exigente ×16, habitual ×32, regateador ×9, turista ×2, semanal ×7, sancocho ×3, restaurantero ×5 |  |
| 33 | local_esperanza | rain |  | crowd  |  | chef | habitual ×27, regateador ×9, semanal ×3, exigente ×1, sancocho ×2, turista ×1 |  |
| 34 | local_esperanza | sunny |  | crowd  |  | semanal | regateador ×22, semanal ×13, habitual ×40, restaurantero ×8, sancocho ×11, exigente ×7 |  |
| 35 | local_esperanza | rain |  | shortage pargo, crowd  |  | exigente | habitual ×18, exigente ×10, regateador ×12, sancocho ×8, turista ×1, semanal ×4 |  |
| 36 | local_plaza | cloudy | semana_santa | deal bagre, crowd  |  | turista | semanal ×26, turista ×20, sancocho ×35, exigente ×13, habitual ×26, regateador ×23, restaurantero ×22, chef ×1 |  |
| 37 | local_plaza | sunny | semana_santa | deal cachama, crowd  |  | semanal | habitual ×23, regateador ×30, semanal ×55, sancocho ×32, restaurantero ×14, turista ×4, exigente ×9, chef ×5 |  |
| 38 | local_plaza | cloudy | semana_santa | crowd  |  | exigente | regateador ×31, restaurantero ×14, semanal ×25, habitual ×33, exigente ×24, sancocho ×45, chef ×2 |  |
| 39 | local_plaza | sunny | semana_santa | deal corvina, crowd  |  | sancocho | sancocho ×68, habitual ×26, restaurantero ×21, semanal ×31, regateador ×19, exigente ×12, turista ×5, chef ×2 |  |
| 40 | local_plaza | cloudy | semana_santa | crowd  |  | semanal | semanal ×89, habitual ×34, restaurantero ×16, sancocho ×33, regateador ×28, exigente ×11, chef ×3, turista ×9 |  |
| 41 | local_plaza | cloudy | semana_santa | crowd  |  | chef | sancocho ×44, semanal ×43, chef ×14, habitual ×61, exigente ×27, regateador ×33, restaurantero ×31, turista ×9 |  |
| 42 | local_plaza | cloudy | semana_santa | crowd  |  | semanal | turista ×11, sancocho ×34, semanal ×93, regateador ×19, exigente ×13, habitual ×37, restaurantero ×15 |  |
| 43 | noruega | cloudy |  | crowd  |  | regateador | habitual ×46, regateador ×21, semanal ×10, exigente ×56, restaurantero ×50, turista ×37, chef ×22 |  |
| 44 | noruega | sunny |  | crowd  |  | chef | chef ×61, habitual ×38, turista ×43, restaurantero ×34, exigente ×45, semanal ×4, regateador ×5 |  |
| 45 | noruega | sunny |  | crowd  | thief, influencer | semanal | turista ×46, regateador ×10, restaurantero ×44, habitual ×60, exigente ×53, chef ×28, semanal ×18, influencer ×1 |  |
| 46 | local_plaza | cloudy |  | crowd  | influencer | chef | exigente ×9, restaurantero ×10, regateador ×26, habitual ×23, turista ×12, sancocho ×10, semanal ×7, chef ×7, influencer ×1 |  |
| 47 | local_plaza | sunny |  | crowd  |  | turista | exigente ×13, habitual ×39, regateador ×29, sancocho ×24, restaurantero ×15, turista ×25, semanal ×9, chef ×3 |  |
| 48 | local_plaza | cloudy |  | deal mojarra, crowd  |  | semanal | sancocho ×20, turista ×17, habitual ×36, restaurantero ×24, regateador ×30, semanal ×38, exigente ×11, chef ×2 |  |
| 49 | local_plaza | rain |  | crowd  |  | sancocho | regateador ×19, turista ×15, restaurantero ×12, habitual ×23, semanal ×7, sancocho ×14, exigente ×7, chef ×1 |  |
| 50 | local_plaza | sunny |  | crowd  |  | turista | regateador ×21, habitual ×30, sancocho ×8, turista ×26, restaurantero ×17, exigente ×6, chef ×6, semanal ×3 |  |
| 51 | local_plaza | sunny |  | deal pargo, crowd  |  | semanal | semanal ×18, habitual ×24, restaurantero ×15, regateador ×15, sancocho ×11, chef ×5, turista ×10, exigente ×8 |  |
| 52 | local_plaza | cloudy |  | crowd  |  | regateador | restaurantero ×11, sancocho ×8, habitual ×24, regateador ×48, turista ×8, semanal ×5, exigente ×7 |  |
| 53 | local_plaza | cloudy |  | crowd  |  | restaurantero | exigente ×10, restaurantero ×40, habitual ×26, regateador ×19, turista ×7, semanal ×14, chef ×4, sancocho ×7 |  |
| 54 | local_plaza | sunny |  | crowd  |  | regateador | regateador ×61, turista ×17, habitual ×39, restaurantero ×14, semanal ×10, exigente ×10, sancocho ×12, chef ×3 |  |
| 55 | local_plaza | sunny |  | crowd  |  | restaurantero | restaurantero ×43, semanal ×20, sancocho ×22, regateador ×30, habitual ×35, exigente ×6, chef ×4, turista ×13 |  |
| 56 | local_plaza | sunny |  | deal pargo, crowd  | influencer | chef | habitual ×39, restaurantero ×28, regateador ×26, exigente ×14, chef ×11, turista ×15, sancocho ×11, semanal ×14, influencer ×1 |  |

## La plata
| Tiempo | Día | Plata | Pescados vendidos | Kilos | Clientes atendidos |
|---|---|---|---|---|---|
| 0:00 | 1 | $10,26 | 0 | 0 | 0 |
| 0:10 | 1 | $95,60 | 25 | 17 | 23 |
| 0:20 | 2 | $44,95 | 46 | 30 | 40 |
| 0:30 | 3 | $93,84 | 73 | 52 | 62 |
| 0:40 | 4 | $156,29 | 101 | 75 | 84 |
| 0:50 | 5 | $236,67 | 128 | 98 | 109 |
| 1:01 | 6 | $309,70 | 156 | 121 | 131 |
| 1:11 | 7 | $363,92 | 183 | 144 | 158 |
| 1:21 | 8 | $409,17 | 208 | 163 | 181 |
| 1:31 | 9 | $228,69 | 233 | 187 | 206 |
| 1:41 | 10 | $178,69 | 233 | 187 | 206 |
| 1:51 | 12 | $136,91 | 255 | 205 | 221 |
| 2:01 | 13 | $137,30 | 280 | 227 | 237 |
| 2:11 | 14 | $132,74 | 308 | 246 | 261 |
| 2:21 | 15 | $219,73 | 335 | 264 | 283 |
| 2:31 | 16 | $389,78 | 363 | 285 | 310 |
| 2:41 | 17 | $557,39 | 389 | 303 | 334 |
| 2:51 | 18 | $621,02 | 424 | 326 | 364 |
| 3:01 | 19 | $754,27 | 479 | 363 | 405 |
| 3:11 | 20 | $898,53 | 534 | 402 | 444 |
| 3:21 | 21 | $948,42 | 599 | 450 | 498 |
| 3:31 | 22 | $1.097 | 674 | 503 | 548 |
| 3:41 | 23 | $66,24 | 718 | 535 | 591 |
| 3:51 | 24 | $193,57 | 784 | 576 | 637 |
| 4:01 | 25 | $359,11 | 839 | 615 | 678 |
| 4:11 | 26 | $135,45 | 882 | 643 | 712 |
| 4:21 | 27 | $273,70 | 939 | 680 | 750 |
| 4:31 | 28 | $331,34 | 979 | 708 | 782 |
| 4:41 | 29 | $492,10 | 1036 | 753 | 820 |
| 4:51 | 30 | $186,24 | 1109 | 802 | 868 |
| 5:01 | 31 | $1,16 | 1147 | 828 | 889 |
| 5:11 | 32 | $13,29 | 1170 | 843 | 909 |
| 5:21 | 33 | $16,90 | 1183 | 850 | 920 |
| 5:31 | 34 | $79,78 | 1238 | 887 | 957 |
| 5:41 | 35 | $65,05 | 1299 | 926 | 999 |
| 5:51 | 36 | $26,18 | 1348 | 964 | 1036 |
| 6:01 | 37 | $225,21 | 1438 | 1035 | 1091 |
| 6:11 | 38 | $365,26 | 1536 | 1113 | 1141 |
| 6:21 | 39 | $613,88 | 1634 | 1199 | 1200 |
| 6:31 | 40 | $811,18 | 1730 | 1277 | 1251 |
| 6:41 | 41 | $1.072 | 1827 | 1360 | 1306 |
| 6:51 | 42 | $1.218 | 1921 | 1432 | 1357 |
| 7:01 | 43 | $521,09 | 1997 | 1497 | 1399 |
| 7:11 | 44 | $375,96 | 2027 | 1528 | 1426 |
| 7:21 | 45 | $817,69 | 2059 | 1566 | 1454 |
| 7:31 | 46 | $643,24 | 2102 | 1609 | 1487 |
| 7:41 | 47 | $819,93 | 2178 | 1671 | 1544 |
| 7:51 | 48 | $1.487 | 2260 | 1738 | 1616 |
| 8:01 | 49 | $1.711 | 2350 | 1813 | 1684 |
| 8:11 | 50 | $2.048 | 2441 | 1888 | 1742 |
| 8:21 | 51 | $2.346 | 2526 | 1956 | 1797 |
| 8:31 | 52 | $2.722 | 2613 | 2031 | 1859 |
| 8:41 | 53 | $3.103 | 2707 | 2110 | 1915 |
| 8:51 | 54 | $3.314 | 2797 | 2181 | 1973 |
| 9:01 | 55 | $3.791 | 2890 | 2254 | 2036 |
| 9:11 | 56 | $4.039 | 2969 | 2322 | 2090 |

## Novedades
- 0:00 (día 1) Cliente nuevo: Vecina habitual
- 0:00 (día 1) Logro: ¡Primera venta!
- 0:01 (día 1) Cliente nuevo: Señora del sancocho
- 0:07 (día 1) Misión: Primeras ventas
- 0:08 (día 1) Misión: Buena fama en el barrio
- 0:09 (día 1) Herramienta: Cuchillo de cocina
- 0:09 (día 1) Misión: Mejores herramientas
- 0:20 (día 2) Herramienta: Delantal y guantes
- 0:20 (día 2) Zona: Plaza de mercado
- 0:20 (día 2) Misión: A la plaza de mercado
- 0:20 (día 3) Cliente nuevo: Mercado de la semana
- 0:20 (día 3) Cliente nuevo: Chef de restaurante
- 0:23 (día 3) Evento nuevo: tourist_bus
- 0:23 (día 3) Cliente nuevo: Turista
- 0:30 (día 4) Cliente nuevo: Regateador
- 0:31 (día 4) Logro: La ñapa
- 0:31 (día 4) Evento nuevo: inspection
- 0:40 (día 4) Logro: Cien pescados
- 0:46 (día 5) Misión: Con ñapa
- 0:47 (día 5) Evento nuevo: influencer
- 0:47 (día 5) Cliente nuevo: Influenciadora gastronómica
- 0:47 (día 5) Logro: Cinco estrellas
- 0:51 (día 6) Cliente nuevo: Cliente exigente
- 0:58 (día 6) Misión: Ciento cincuenta pescados
- 1:11 (día 7) Logro: Semana redonda
- 1:14 (día 8) Evento nuevo: thief
- 1:29 (día 9) Misión: Doscientos clientes
- 1:31 (día 9) Herramienta: Trapero y cepillo
- 1:31 (día 9) Misión: Su propio local
- 1:43 (día 11) Misión: Como nuevo
- 1:43 (día 11) Logro: Manos a la obra
- 1:43 (día 12) Cliente nuevo: Restaurantero
- 1:46 (día 12) Evento nuevo: wedding
- 1:46 (día 12) Cliente nuevo: Organizadora de un matrimonio
- 1:49 (día 12) Misión: Doscientos kilos
- 1:49 (día 12) Misión: Clientela fija
- 2:03 (día 13) Herramienta: Escamador de cepillo
- 2:03 (día 14) Temporada: Quincena
- 2:04 (día 14) Logro: ¡Abierto!
- 2:06 (día 14) Misión: Doscientos cincuenta clientes
- 2:07 (día 14) Logro: Impecable
- 2:08 (día 14) Misión: Trescientos pescados
- 2:13 (día 14) Misión: Un cuarto de tonelada
- 2:13 (día 15) Temporada: Feria de Bucaramanga
- 2:24 (día 16) Misión: Pescadería abierta
- 2:24 (día 16) Logro: Fiestero
- 2:34 (día 16) Misión: Primer empleado
- 2:34 (día 16) Logro: Jefe
- 2:38 (día 17) Misión: Local impecable
- 2:44 (día 17) Misión: Manos extra
- 2:56 (día 19) Logro: A domicilio
- 3:01 (día 19) Misión: Cara conocida
- 3:01 (día 19) Misión: Domicilios al día
- 3:04 (día 19) Herramienta: Balanza digital
- 3:06 (día 20) Misión: Quinientos pescados
- 3:10 (día 20) Misión: Cuatrocientos kilos
- 3:14 (día 20) Herramienta: Taladro y espátula
- 3:24 (día 21) Herramienta: Nevera portátil
- 3:28 (día 22) Misión: Seiscientos cincuenta pescados
- 3:35 (día 22) Herramienta: Cuchillo fileteador
- 3:35 (día 22) Misión: Hogar, dulce hogar
- 3:35 (día 22) Logro: Casa propia
- 3:43 (día 23) Misión: Seiscientos clientes
- 3:45 (día 23) Herramienta: Uniforme completo
- 3:45 (día 23) Misión: Equipo profesional
- 3:58 (día 25) Misión: Seiscientos kilos
- 4:05 (día 25) Herramienta: Hidrolavadora
- 4:05 (día 25) Zona: Girón (centro histórico)
- 4:05 (día 25) Misión: Turismo en Girón
- 4:19 (día 27) Misión: Buena atención
- 4:26 (día 27) Zona: Floridablanca (sector comercial)
- 4:26 (día 27) Misión: Clientes exigentes
- 4:26 (día 27) Logro: Todo el Área Metropolitana
- 4:37 (día 29) Misión: Mil pescados
- 4:46 (día 29) Herramienta: Escamador eléctrico
- 4:46 (día 29) Misión: Pescadería en la plaza
- 4:51 (día 30) Misión: Ochocientos kilos
- 5:33 (día 34) Misión: Mil doscientos cincuenta pescados
- 5:42 (día 35) Misión: Mil clientes
- 5:47 (día 36) Temporada: Semana Santa
- 5:53 (día 36) Misión: Semana Santa
- 5:57 (día 36) Logro: Día de récord
- 5:57 (día 36) Herramienta: Balanza con impresora de etiquetas
- 6:07 (día 37) Herramienta: Triciclo con toldo
- 6:10 (día 38) Misión: Mil cien kilos
- 6:18 (día 38) Herramienta: Kit profesional de construcción
- 6:18 (día 38) Misión: Lo mejor de la ferretería
- 6:19 (día 39) Misión: Mil seiscientos pescados
- 6:58 (día 42) Zona: Noruega: puerto de Bergvik
- 6:58 (día 42) Misión: Rumbo a Noruega
- 6:58 (día 42) Logro: Vikingo
- 7:09 (día 43) Herramienta: Juego profesional de acero inoxidable
- 7:14 (día 44) Misión: Rey del salmón
- 7:19 (día 44) Herramienta: Vitrina refrigerada
- 7:29 (día 45) Herramienta: Puesto fijo en la plaza
- 7:43 (día 47) Misión: Dos mil doscientos pescados
- 7:49 (día 47) Misión: Clientela grande
- 8:03 (día 49) Misión: Domicilios a toda hora
- 8:13 (día 50) Misión: Mil setecientos cincuenta clientes
- 8:26 (día 51) Misión: Dos toneladas
- 8:41 (día 53) Misión: Pescadería con historia
- 8:52 (día 54) Misión: Dos mil ochocientos pescados
- 8:55 (día 54) Misión: Dos mil clientes
- 9:13 (día 56) Misión: Conocido en toda la ciudad

## Avisos importantes del juego
- 0:00  ¡Su primera venta! +$1,98. Así es el trabajo: compre, prepare y entregue. ¡Siga así!
- 0:01  Llegó la señora del sancocho: casi siempre pide pescado en postas para la olla, a veces dos, y espera con calma.
- 0:02  Ese cliente buscaba un pescado que usted no tiene. No es grave: cuando pueda, lleve una especie más en la carretilla y le comprarán más clientes.
- 0:10  Arriba a la derecha: la reputación trae más clientes (baja si se cansan de esperar o les parecen caros los precios); la energía vuelve al dormir; y el ánimo, cuando tenga casa propia y la arregle, sube y trae propinas.
- 0:20  Aquí hay más gente que en La Esperanza y regatean más: con herramientas básicas se le pueden juntar los clientes. Si la reputación le baja, vuelva un tiempo al barrio y compre mejores herramientas.
- 0:21  Llegó el mercado de la semana: lleva dos o tres pescados enteros o limpios de una vez. Tenga de sobra en la carretilla.
- 0:23  A ese cliente le pareció caro. Cada cliente paga distinto: si le pasa seguido, baje un poco el precio en la pizarra.
- 0:24  Llegó un turista: suele pedir filete, paga bien y deja la mejor propina.
- 0:31  Llegó un regateador: le va a pedir rebaja. Puede aceptar, decir que no o darle la ñapa (limones y cilantro) para que se vaya contento.
- 0:57  Llegó un cliente exigente: solo compra pescado fresco y espera poco, pero paga más y deja buena propina. El hielo ayuda.
- 1:44  Llegó el restaurantero: lleva dos o tres pescados, casi siempre en postas, y espera con calma.
- 1:50  Un cliente se cansó de esperar y se fue. Atienda en orden y, cuando no haya nadie, adelante trabajo: limpie pescado en la tabla.

## Errores y avisos del motor
Ninguno.
