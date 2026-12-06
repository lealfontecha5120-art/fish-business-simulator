# Jugador sintético: Jugador de simuladores (acto 1)

> **Simulado**: lo jugó un robot con el perfil "simuladores" (tests/perfiles.gd) en las escenas de verdad. No es una persona.
> Tiempos en horas:minutos de juego a velocidad normal (el día jugado más el rato en los menús).

- Perfil: 6 s por pescado, lectura ×0.0, errores de corte 3 %, de precio 3 %, deja ir 0 % de los clientes, reserva ×0.0.
- Jugado: 9:33 (día 57), 106 novedades.
- Primera venta: a los 0:00 (0.7 min).
- Atascos de más de 2 minutos: 0.
- Tramos de más de 20 minutos sin algo nuevo: 5.
- Errores del motor: 0 · avisos: 0.
- FPS del servidor: 134 de promedio (sin pantalla: no hay llamadas de dibujo que medir).
- Efectos que suenan iguales (el mismo archivo) más de 6 veces en un minuto: 0.
- Etapas: Primera mejora (día 1), Permiso de la plaza (día 3), Triciclo (día 38), Compra del local (día 10), Local renovado (día 12), Pescadería abierta (día 13), Casa propia (día 27).
- Días sin avanzar de etapa (el robot de siempre los anota como atascos de días): 1.

## Efectos: lo más que suena el mismo archivo en un minuto
| Archivo | Veces en un minuto (máximo) | Veces en total |
|---|---|---|
| scale_3 | 6 | 320 |
| scale_5@0.94 | 6 | 330 |
| scale@1.06 | 6 | 318 |
| scale_5@1.06 | 5 | 322 |
| scale_3@0.97 | 5 | 335 |
| scale_2 | 5 | 346 |
| scale_4@1.06 | 5 | 336 |
| scale_2@0.94 | 5 | 313 |
| scale_5 | 5 | 323 |
| scale@0.97 | 5 | 330 |
| scale_4@0.97 | 5 | 319 |
| scale_3@0.94 | 5 | 323 |
| scale_4 | 5 | 310 |
| scale_4@1.03 | 5 | 333 |
| coins@1.12 | 5 | 188 |

## Atascos (más de 2 minutos sin avanzar)
Ninguno.

## Tramos de más de 20 minutos sin algo nuevo
- de 1:11 a 1:31 (21 min), hasta: Cliente nuevo: Restaurantero
- de 4:47 a 5:07 (20 min), hasta: Misión: Pescadería en la plaza
- de 6:42 a 7:10 (28 min), hasta: Zona: Noruega: puerto de Bergvik
- de 7:58 a 8:21 (23 min), hasta: Misión: Mil setecientos cincuenta clientes
- de 8:42 a 9:06 (24 min), hasta: Misión: Dos mil ochocientos pescados

## Cada día (variedad, aspecto 9)
Días iguales al anterior (mismo lugar, mismos eventos, mismos tipos de cliente y el mismo "cliente del día"): **0**. Semanas sin nada nuevo: **0**.

| Día | Lugar | Clima | Temporada | Noticias | Eventos | Cliente del día | Clientes (tipo × veces) | ¿Igual al anterior? |
|---|---|---|---|---|---|---|---|---|
| 2 | barrio | rain |  | deal cachama, crowd  |  | chef | habitual ×38, sancocho ×2 |  |
| 3 | barrio | sunny |  | crowd  | inspection | semanal | habitual ×70, sancocho ×15, semanal ×27 |  |
| 4 | plaza | rain |  | crowd  |  | sancocho | habitual ×44, sancocho ×35, chef ×5, regateador ×27, semanal ×8 |  |
| 5 | plaza | sunny |  | shortage cachama, crowd  |  | regateador | semanal ×25, regateador ×160, habitual ×73, chef ×4, sancocho ×29 |  |
| 6 | plaza | cloudy |  | crowd  | influencer, inspection, tourist_bus | sancocho | sancocho ×116, exigente ×25, habitual ×88, regateador ×83, semanal ×33, chef ×10, influencer ×1, turista ×5 |  |
| 7 | plaza | rain |  | deal corvina, crowd  | inspection, tourist_bus | regateador | semanal ×12, chef ×4, habitual ×49, regateador ×94, sancocho ×18, exigente ×13, turista ×5 |  |
| 8 | plaza | rain |  | crowd  | tourist_bus | turista | turista ×29, exigente ×9, habitual ×27, regateador ×19, sancocho ×11, semanal ×9, chef ×3 |  |
| 9 | plaza | cloudy |  | crowd  |  | sancocho | sancocho ×44, regateador ×31, habitual ×49, semanal ×18, turista ×16, exigente ×14, chef ×5 |  |
| 10 | plaza | sunny |  | deal pargo, crowd  | thief | regateador | regateador ×94, exigente ×18, sancocho ×20, restaurantero ×28, habitual ×50, chef ×6, turista ×11, semanal ×16 |  |
| 11 | local_esperanza | sunny |  | crowd  |  | exigente |  |  |
| 12 | local_esperanza | sunny |  | crowd  |  | restaurantero |  |  |
| 13 | plaza | sunny |  | crowd  | influencer, tourist_bus | semanal | regateador ×69, habitual ×76, semanal ×70, sancocho ×28, turista ×35, exigente ×27, restaurantero ×39, chef ×10, influencer ×1 |  |
| 14 | local_esperanza | rain | quincena | crowd  | influencer | sancocho | semanal ×7, sancocho ×16, regateador ×11, habitual ×22, exigente ×15, restaurantero ×2, turista ×1, influencer ×1 |  |
| 15 | local_esperanza | rain | feria_bucaramanga | shortage bocachico, crowd  | influencer | restaurantero | habitual ×29, sancocho ×3, restaurantero ×3, regateador ×6, exigente ×5, turista ×4, semanal ×2, influencer ×1 |  |
| 16 | local_esperanza | rain | feria_bucaramanga | crowd  |  | sancocho | habitual ×31, exigente ×2, regateador ×7, sancocho ×11, turista ×5, restaurantero ×1 |  |
| 17 | local_esperanza | rain | feria_bucaramanga | crowd  |  | regateador | regateador ×18, habitual ×22, turista ×3, exigente ×5, restaurantero ×3, semanal ×3, sancocho ×4 |  |
| 18 | local_esperanza | cloudy |  | crowd  |  | restaurantero | semanal ×5, exigente ×8, restaurantero ×6, habitual ×40, sancocho ×7, regateador ×18 |  |
| 19 | local_esperanza | rain |  | crowd  |  | semanal | semanal ×10, habitual ×20, regateador ×9, restaurantero ×4, sancocho ×6, exigente ×2, turista ×1 |  |
| 20 | local_esperanza | sunny |  | deal cachama, crowd  | wedding | turista | semanal ×5, regateador ×15, restaurantero ×5, habitual ×56, exigente ×10, boda ×1, sancocho ×10, turista ×7 |  |
| 21 | local_esperanza | cloudy |  | crowd  | influencer | sancocho | semanal ×2, habitual ×48, exigente ×6, sancocho ×22, regateador ×20, turista ×3, influencer ×1, restaurantero ×2 |  |
| 22 | local_esperanza | rain |  | crowd  | wedding | regateador | restaurantero ×4, habitual ×12, semanal ×3, regateador ×18, boda ×1, turista ×1, sancocho ×1, exigente ×1 |  |
| 23 | local_esperanza | rain |  | crowd  |  | exigente | habitual ×15, exigente ×10, semanal ×1, regateador ×7, sancocho ×4 |  |
| 24 | local_esperanza | cloudy |  | crowd  | influencer | sancocho | habitual ×25, regateador ×15, restaurantero ×4, exigente ×10, sancocho ×14, influencer ×1, semanal ×3, turista ×1 |  |
| 25 | local_esperanza | sunny |  | crowd  |  | turista | regateador ×18, habitual ×40, sancocho ×11, exigente ×8, restaurantero ×3, semanal ×7, turista ×5 |  |
| 26 | giron | sunny |  | deal bocachico, shortage bagre, crowd  | thief | regateador | sancocho ×13, habitual ×44, regateador ×57, exigente ×20, turista ×70, restaurantero ×29, chef ×14, semanal ×8 |  |
| 27 | local_esperanza | sunny |  | deal corvina, crowd  | wedding | restaurantero | exigente ×14, habitual ×40, semanal ×9, turista ×4, sancocho ×14, restaurantero ×12, boda ×1, regateador ×14 |  |
| 28 | local_esperanza | rain |  | deal cachama, crowd  |  | sancocho | habitual ×27, exigente ×3, restaurantero ×1, regateador ×12, turista ×4, sancocho ×9, semanal ×1 |  |
| 29 | local_esperanza | sunny | quincena | crowd  | influencer | semanal | regateador ×18, semanal ×24, habitual ×44, turista ×1, sancocho ×8, exigente ×8, restaurantero ×4, influencer ×1 |  |
| 30 | floridablanca | sunny |  | crowd  |  | regateador | chef ×30, exigente ×73, restaurantero ×43, habitual ×34, regateador ×33, turista ×9, sancocho ×10, semanal ×10 |  |
| 31 | local_esperanza | sunny |  | crowd  | influencer | turista | habitual ×39, regateador ×11, sancocho ×10, turista ×5, semanal ×7, exigente ×5, restaurantero ×1, influencer ×1 |  |
| 32 | local_esperanza | rain |  | deal mojarra, shortage bocachico, crowd  | influencer | semanal | habitual ×26, regateador ×7, exigente ×4, semanal ×5, sancocho ×5, restaurantero ×2, influencer ×1 |  |
| 33 | local_esperanza | rain |  | crowd  |  | regateador | regateador ×34, turista ×3, exigente ×4, habitual ×18, restaurantero ×1, sancocho ×3 |  |
| 34 | local_esperanza | cloudy |  | crowd  | influencer | chef | regateador ×27, habitual ×52, sancocho ×8, restaurantero ×5, semanal ×4, exigente ×5, turista ×1, influencer ×1 |  |
| 35 | local_esperanza | cloudy |  | deal mojarra, shortage bagre, crowd  |  | exigente | restaurantero ×5, regateador ×13, habitual ×44, semanal ×3, exigente ×13, sancocho ×6, turista ×3 |  |
| 36 | local_plaza | cloudy | semana_santa | crowd  | influencer | regateador | turista ×7, chef ×3, restaurantero ×18, semanal ×25, regateador ×53, habitual ×30, sancocho ×33, exigente ×11, influencer ×1 |  |
| 37 | local_plaza | cloudy | semana_santa | crowd  |  | semanal | regateador ×24, sancocho ×26, semanal ×61, exigente ×8, restaurantero ×14, habitual ×17, chef ×2, turista ×2 |  |
| 38 | local_plaza | sunny | semana_santa | crowd  |  | chef | semanal ×41, regateador ×36, habitual ×42, exigente ×7, sancocho ×32, restaurantero ×15, chef ×7, turista ×7 |  |
| 39 | local_plaza | sunny | semana_santa | shortage pargo, crowd  |  | regateador | regateador ×59, chef ×4, habitual ×35, restaurantero ×19, semanal ×32, sancocho ×26, exigente ×10, turista ×6 |  |
| 40 | local_plaza | sunny | semana_santa | crowd  |  | exigente | semanal ×44, habitual ×39, sancocho ×47, regateador ×27, turista ×9, restaurantero ×28, exigente ×45, chef ×6 |  |
| 41 | local_plaza | cloudy | semana_santa | deal pargo, shortage bagre, crowd  |  | regateador | sancocho ×40, turista ×18, regateador ×78, exigente ×17, semanal ×46, habitual ×46, chef ×1, restaurantero ×22 |  |
| 42 | local_plaza | sunny | semana_santa | shortage corvina, crowd  |  | turista | semanal ×57, restaurantero ×22, exigente ×15, sancocho ×49, habitual ×57, turista ×29, regateador ×40, chef ×3 |  |
| 43 | local_plaza | sunny |  | crowd  |  | chef | exigente ×6, regateador ×21, semanal ×14, restaurantero ×18, turista ×8, habitual ×26, sancocho ×5, chef ×8 |  |
| 44 | noruega | cloudy |  | deal mojarra, crowd  |  | semanal | restaurantero ×43, habitual ×44, exigente ×50, regateador ×8, turista ×45, chef ×28, semanal ×15 |  |
| 45 | noruega | sunny |  | deal bacalao, crowd  | thief | regateador | habitual ×45, turista ×47, exigente ×62, chef ×27, regateador ×27, restaurantero ×38, semanal ×7 |  |
| 46 | noruega | cloudy |  | deal salmon, crowd  | influencer | semanal | restaurantero ×33, habitual ×40, exigente ×58, semanal ×20, turista ×52, chef ×25, regateador ×8, influencer ×1 |  |
| 47 | local_plaza | rain |  | crowd  |  | exigente | regateador ×15, exigente ×19, chef ×3, restaurantero ×9, habitual ×24, turista ×10, sancocho ×5, semanal ×9 |  |
| 48 | local_plaza | cloudy |  | crowd  |  | chef | regateador ×30, habitual ×46, chef ×10, exigente ×10, sancocho ×16, semanal ×14, restaurantero ×25, turista ×15 |  |
| 49 | local_plaza | sunny |  | crowd  |  | semanal | habitual ×38, restaurantero ×21, exigente ×9, sancocho ×18, semanal ×27, regateador ×24, turista ×15, chef ×3 |  |
| 50 | local_plaza | sunny |  | shortage bocachico, crowd  |  | turista | restaurantero ×9, habitual ×28, turista ×24, chef ×2, regateador ×15, semanal ×5, sancocho ×9, exigente ×8 |  |
| 51 | local_plaza | sunny |  | deal cachama, crowd  |  | regateador | regateador ×55, habitual ×22, sancocho ×9, chef ×6, turista ×9, restaurantero ×8, exigente ×10, semanal ×7 |  |
| 52 | local_plaza | rain |  | crowd  |  | exigente | exigente ×6, sancocho ×9, regateador ×20, restaurantero ×6, turista ×3, habitual ×13, semanal ×2, chef ×1 |  |
| 53 | local_plaza | rain |  | crowd  |  | chef | exigente ×6, regateador ×18, sancocho ×3, chef ×8, habitual ×13, restaurantero ×6, turista ×3, semanal ×4 |  |
| 54 | local_plaza | cloudy |  | crowd  |  | exigente | regateador ×27, exigente ×28, habitual ×21, restaurantero ×17, sancocho ×12, semanal ×10, chef ×4, turista ×4 |  |
| 55 | local_plaza | cloudy |  | deal corvina, crowd  |  | turista | semanal ×12, regateador ×34, restaurantero ×25, habitual ×43, turista ×25, chef ×7, sancocho ×15, exigente ×19 |  |
| 56 | local_plaza | cloudy |  | deal cachama, crowd  |  | exigente | habitual ×35, exigente ×33, sancocho ×7, restaurantero ×14, turista ×13, regateador ×21, semanal ×12, chef ×1 |  |
| 57 | local_plaza | cloudy | feria_bucaramanga | crowd  | influencer | restaurantero | semanal ×4, habitual ×30, turista ×16, regateador ×19, restaurantero ×41, sancocho ×11, exigente ×8, influencer ×1, chef ×3 |  |

## La plata
| Tiempo | Día | Plata | Pescados vendidos | Kilos | Clientes atendidos |
|---|---|---|---|---|---|
| 0:00 | 1 | $10,26 | 0 | 0 | 0 |
| 0:10 | 1 | $79,39 | 25 | 15 | 23 |
| 0:20 | 2 | $71,99 | 42 | 27 | 38 |
| 0:30 | 3 | $67,29 | 68 | 43 | 58 |
| 0:40 | 4 | $77,41 | 91 | 63 | 75 |
| 0:50 | 5 | $142,77 | 115 | 84 | 95 |
| 1:01 | 6 | $170,43 | 140 | 104 | 113 |
| 1:11 | 7 | $261,62 | 166 | 122 | 137 |
| 1:21 | 8 | $334,36 | 190 | 143 | 159 |
| 1:31 | 9 | $378,17 | 215 | 163 | 179 |
| 1:41 | 10 | $183,94 | 239 | 184 | 198 |
| 1:52 | 11 | $113,94 | 239 | 184 | 198 |
| 2:02 | 13 | $96,71 | 256 | 198 | 211 |
| 2:12 | 14 | $31,17 | 284 | 217 | 231 |
| 2:22 | 15 | $134,83 | 309 | 233 | 253 |
| 2:32 | 16 | $336,73 | 335 | 251 | 277 |
| 2:42 | 17 | $398,19 | 361 | 270 | 300 |
| 2:52 | 18 | $497,43 | 407 | 301 | 335 |
| 3:02 | 19 | $521,69 | 462 | 340 | 371 |
| 3:12 | 20 | $683,93 | 504 | 369 | 401 |
| 3:22 | 21 | $849,39 | 555 | 406 | 437 |
| 3:32 | 22 | $843,87 | 605 | 439 | 463 |
| 3:42 | 23 | $865,18 | 645 | 468 | 489 |
| 3:52 | 24 | $949,89 | 693 | 503 | 517 |
| 4:02 | 25 | $975,76 | 759 | 553 | 559 |
| 4:12 | 26 | $795,40 | 800 | 579 | 591 |
| 4:22 | 27 | $1.039 | 856 | 619 | 633 |
| 4:32 | 28 | $63,77 | 923 | 662 | 682 |
| 4:42 | 29 | $145,48 | 985 | 703 | 726 |
| 4:52 | 30 | $272,55 | 1035 | 738 | 757 |
| 5:02 | 31 | $350,24 | 1082 | 770 | 792 |
| 5:12 | 32 | $132,63 | 1129 | 803 | 831 |
| 5:22 | 33 | $47,31 | 1181 | 847 | 867 |
| 5:32 | 34 | $122,65 | 1247 | 891 | 911 |
| 5:42 | 35 | $28,89 | 1310 | 931 | 957 |
| 5:52 | 36 | $5,37 | 1360 | 966 | 1000 |
| 6:02 | 37 | $266,19 | 1446 | 1040 | 1052 |
| 6:12 | 38 | $389,97 | 1544 | 1125 | 1115 |
| 6:22 | 39 | $506,55 | 1639 | 1204 | 1173 |
| 6:32 | 40 | $586,13 | 1720 | 1270 | 1224 |
| 6:42 | 41 | $888,48 | 1800 | 1338 | 1274 |
| 6:52 | 42 | $1.019 | 1892 | 1415 | 1331 |
| 7:02 | 43 | $1.151 | 1983 | 1487 | 1381 |
| 7:12 | 44 | $454,31 | 2046 | 1544 | 1421 |
| 7:22 | 45 | $422,67 | 2077 | 1581 | 1445 |
| 7:32 | 46 | $838,54 | 2109 | 1614 | 1473 |
| 7:42 | 47 | $794,47 | 2150 | 1657 | 1503 |
| 7:52 | 48 | $1.163 | 2217 | 1710 | 1552 |
| 8:02 | 49 | $1.711 | 2319 | 1796 | 1622 |
| 8:12 | 50 | $1.911 | 2411 | 1874 | 1690 |
| 8:22 | 51 | $2.232 | 2490 | 1939 | 1751 |
| 8:32 | 52 | $2.561 | 2579 | 2011 | 1811 |
| 8:42 | 52 | $2.773 | 2644 | 2065 | 1853 |
| 8:52 | 53 | $3.050 | 2686 | 2102 | 1882 |
| 9:02 | 54 | $3.236 | 2764 | 2169 | 1943 |
| 9:12 | 55 | $3.781 | 2850 | 2235 | 2000 |
| 9:22 | 56 | $3.926 | 2938 | 2304 | 2064 |

## Novedades
- 0:00 (día 1) Cliente nuevo: Vecina habitual
- 0:00 (día 1) Cliente nuevo: Señora del sancocho
- 0:00 (día 1) Logro: ¡Primera venta!
- 0:07 (día 1) Misión: Primeras ventas
- 0:08 (día 1) Misión: Buena fama en el barrio
- 0:09 (día 1) Herramienta: Cuchillo de cocina
- 0:09 (día 1) Misión: Mejores herramientas
- 0:20 (día 2) Herramienta: Delantal y guantes
- 0:20 (día 3) Cliente nuevo: Mercado de la semana
- 0:25 (día 3) Evento nuevo: inspection
- 0:30 (día 3) Zona: Plaza de mercado
- 0:30 (día 3) Misión: A la plaza de mercado
- 0:30 (día 4) Cliente nuevo: Chef de restaurante
- 0:31 (día 4) Cliente nuevo: Regateador
- 0:41 (día 5) Logro: La ñapa
- 0:44 (día 5) Logro: Cien pescados
- 0:50 (día 6) Cliente nuevo: Cliente exigente
- 0:52 (día 6) Evento nuevo: influencer
- 0:52 (día 6) Cliente nuevo: Influenciadora gastronómica
- 0:57 (día 6) Evento nuevo: tourist_bus
- 0:57 (día 6) Cliente nuevo: Turista
- 0:58 (día 6) Logro: Cinco estrellas
- 1:04 (día 7) Misión: Ciento cincuenta pescados
- 1:04 (día 7) Misión: Con ñapa
- 1:11 (día 7) Logro: Semana redonda
- 1:31 (día 10) Cliente nuevo: Restaurantero
- 1:39 (día 10) Evento nuevo: thief
- 1:41 (día 10) Misión: Su propio local
- 1:54 (día 12) Misión: Como nuevo
- 1:54 (día 12) Logro: Manos a la obra
- 1:56 (día 13) Misión: Doscientos clientes
- 1:59 (día 13) Misión: Clientela fija
- 2:03 (día 13) Misión: Doscientos kilos
- 2:04 (día 14) Temporada: Quincena
- 2:05 (día 14) Logro: ¡Abierto!
- 2:08 (día 14) Logro: Impecable
- 2:14 (día 15) Temporada: Feria de Bucaramanga
- 2:17 (día 15) Misión: Trescientos pescados
- 2:20 (día 15) Misión: Doscientos cincuenta clientes
- 2:25 (día 16) Misión: Pescadería abierta
- 2:27 (día 16) Logro: Fiestero
- 2:31 (día 16) Misión: Un cuarto de tonelada
- 2:35 (día 16) Misión: Primer empleado
- 2:35 (día 16) Logro: Jefe
- 2:45 (día 17) Misión: Manos extra
- 2:58 (día 19) Logro: A domicilio
- 3:01 (día 19) Misión: Domicilios al día
- 3:05 (día 19) Herramienta: Trapero y cepillo
- 3:06 (día 20) Evento nuevo: wedding
- 3:06 (día 20) Cliente nuevo: Organizadora de un matrimonio
- 3:10 (día 20) Misión: Quinientos pescados
- 3:11 (día 20) Misión: Cara conocida
- 3:13 (día 20) Misión: Local impecable
- 3:15 (día 20) Herramienta: Escamador de cepillo
- 3:20 (día 21) Misión: Cuatrocientos kilos
- 3:26 (día 21) Herramienta: Balanza digital
- 3:36 (día 22) Herramienta: Taladro y espátula
- 3:43 (día 23) Misión: Seiscientos cincuenta pescados
- 3:46 (día 23) Herramienta: Nevera portátil
- 3:56 (día 24) Herramienta: Cuchillo fileteador
- 4:06 (día 25) Herramienta: Uniforme completo
- 4:06 (día 25) Misión: Equipo profesional
- 4:06 (día 25) Zona: Girón (centro histórico)
- 4:06 (día 25) Misión: Turismo en Girón
- 4:16 (día 26) Misión: Seiscientos clientes
- 4:18 (día 27) Misión: Seiscientos kilos
- 4:26 (día 27) Misión: Buena atención
- 4:27 (día 27) Herramienta: Hidrolavadora
- 4:27 (día 27) Misión: Hogar, dulce hogar
- 4:27 (día 27) Logro: Casa propia
- 4:43 (día 29) Misión: Mil pescados
- 4:47 (día 29) Zona: Floridablanca (sector comercial)
- 4:47 (día 29) Misión: Clientes exigentes
- 4:47 (día 29) Logro: Todo el Área Metropolitana
- 5:07 (día 31) Misión: Pescadería en la plaza
- 5:10 (día 32) Misión: Ochocientos kilos
- 5:30 (día 34) Misión: Novecientos clientes
- 5:32 (día 34) Misión: Mil doscientos cincuenta pescados
- 5:48 (día 36) Temporada: Semana Santa
- 5:52 (día 36) Misión: Mil clientes
- 5:53 (día 36) Misión: Semana Santa
- 5:58 (día 36) Logro: Día de récord
- 5:58 (día 36) Herramienta: Escamador eléctrico
- 6:08 (día 37) Misión: Mil cien kilos
- 6:09 (día 37) Herramienta: Balanza con impresora de etiquetas
- 6:17 (día 38) Misión: Mil seiscientos pescados
- 6:19 (día 38) Herramienta: Triciclo con toldo
- 6:29 (día 39) Herramienta: Kit profesional de construcción
- 6:29 (día 39) Misión: Lo mejor de la ferretería
- 6:42 (día 41) Misión: Mil ochocientos pescados
- 7:10 (día 43) Zona: Noruega: puerto de Bergvik
- 7:10 (día 43) Misión: Rumbo a Noruega
- 7:10 (día 43) Logro: Vikingo
- 7:20 (día 44) Herramienta: Juego profesional de acero inoxidable
- 7:24 (día 45) Misión: Rey del salmón
- 7:30 (día 45) Herramienta: Vitrina refrigerada
- 7:40 (día 46) Herramienta: Puesto fijo en la plaza
- 7:48 (día 47) Misión: Dos mil doscientos pescados
- 7:50 (día 47) Misión: Domicilios a toda hora
- 7:58 (día 48) Misión: Clientela grande
- 8:21 (día 51) Misión: Mil setecientos cincuenta clientes
- 8:29 (día 51) Misión: Dos toneladas
- 8:42 (día 53) Misión: Pescadería con historia
- 9:06 (día 55) Misión: Dos mil ochocientos pescados
- 9:12 (día 55) Misión: Dos mil clientes
- 9:28 (día 57) Misión: Conocido en toda la ciudad

## Avisos importantes del juego
- 0:00  ¡Su primera venta! +$1,98. Así es el trabajo: compre, prepare y entregue. ¡Siga así!
- 0:01  Llegó la señora del sancocho: casi siempre pide pescado en postas para la olla, a veces dos, y espera con calma.
- 0:02  Ese cliente buscaba un pescado que usted no tiene. No es grave: cuando pueda, lleve una especie más en la carretilla y le comprarán más clientes.
- 0:10  Arriba a la derecha: la reputación trae más clientes (baja si se cansan de esperar o les parecen caros los precios); la energía vuelve al dormir; y el ánimo, cuando tenga casa propia y la arregle, sube y trae propinas.
- 0:21  Llegó el mercado de la semana: lleva dos o tres pescados enteros o limpios de una vez. Tenga de sobra en la carretilla.
- 0:30  Aquí hay más gente que en La Esperanza y regatean más: con herramientas básicas se le pueden juntar los clientes. Si la reputación le baja, vuelva un tiempo al barrio y compre mejores herramientas.
- 0:31  A ese cliente le pareció caro. Cada cliente paga distinto: si le pasa seguido, baje un poco el precio en la pizarra.
- 0:41  Llegó un regateador: le va a pedir rebaja. Puede aceptar, decir que no o darle la ñapa (limones y cilantro) para que se vaya contento.
- 0:52  Llegó un cliente exigente: solo compra pescado fresco y espera poco, pero paga más y deja buena propina. El hielo ayuda.
- 1:08  Llegó un turista: suele pedir filete, paga bien y deja la mejor propina.
- 1:33  Llegó el restaurantero: lleva dos o tres pescados, casi siempre en postas, y espera con calma.
- 3:12  Un cliente se cansó de esperar y se fue. Atienda en orden y, cuando no haya nadie, adelante trabajo: limpie pescado en la tabla.
- 7:40  Un pescado se dañó. Sáquelo de la vitrina o la nevera y deséchelo con {right_click_lc}: si el inspector lo encuentra, lo multa.

## Errores y avisos del motor
Ninguno.
