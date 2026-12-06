# Jugador sintético: Solo mando (acto 1)

> **Simulado**: lo jugó un robot con el perfil "mando" (tests/perfiles.gd) en las escenas de verdad. No es una persona.
> Tiempos en horas:minutos de juego a velocidad normal (el día jugado más el rato en los menús).

- Perfil: 8 s por pescado, lectura ×1.0, errores de corte 5 %, de precio 5 %, deja ir 0 % de los clientes, reserva ×1.0, solo mando.
- Jugado: 10:58 (día 62), 106 novedades.
- Primera venta: a los 0:00 (0.7 min).
- Atascos de más de 2 minutos: 2.
- Tramos de más de 20 minutos sin algo nuevo: 5.
- Errores del motor: 0 · avisos: 0.
- FPS del servidor: 115 de promedio (sin pantalla: no hay llamadas de dibujo que medir).
- Efectos que suenan iguales (el mismo archivo) más de 6 veces en un minuto: 0.
- Etapas: Primera mejora (día 1), Permiso de la plaza (día 3), Triciclo (día 43), Compra del local (día 13), Local renovado (día 15), Pescadería abierta (día 18), Casa propia (día 32).
- Días sin avanzar de etapa (el robot de siempre los anota como atascos de días): 1.

## Efectos: lo más que suena el mismo archivo en un minuto
| Archivo | Veces en un minuto (máximo) | Veces en total |
|---|---|---|
| scale_2@1.03 | 6 | 305 |
| scale_5@0.94 | 5 | 288 |
| scale | 5 | 292 |
| scale_4@1.06 | 5 | 291 |
| scale_4@1.03 | 5 | 285 |
| scale_3@1.03 | 5 | 284 |
| scale@1.03 | 5 | 265 |
| scale_4@0.97 | 5 | 296 |
| scale_2@0.94 | 5 | 286 |
| scale_5 | 5 | 291 |
| scale_2@0.97 | 5 | 267 |
| scale@0.97 | 4 | 292 |
| scale_4 | 4 | 289 |
| scale_3@0.97 | 4 | 312 |
| scale_4@0.94 | 4 | 284 |

## Atascos (más de 2 minutos sin avanzar)
- 0:38 (día 4) en plaza, 12:24 · sin clientes en la fila
- 2:05 (día 12) en plaza, 13:16 · sin clientes en la fila

## Tramos de más de 20 minutos sin algo nuevo
- de 0:33 a 0:53 (20 min), hasta: Cliente nuevo: Cliente exigente
- de 1:37 a 2:04 (28 min), hasta: Misión: Doscientos clientes
- de 6:44 a 7:09 (24 min), hasta: Misión: Mil cien kilos
- de 7:44 a 8:38 (54 min), hasta: Zona: Noruega: puerto de Bergvik
- de 10:24 a 10:48 (24 min), hasta: Misión: Conocido en toda la ciudad

## Cada día (variedad, aspecto 9)
Días iguales al anterior (mismo lugar, mismos eventos, mismos tipos de cliente y el mismo "cliente del día"): **0**. Semanas sin nada nuevo: **0**.

| Día | Lugar | Clima | Temporada | Noticias | Eventos | Cliente del día | Clientes (tipo × veces) | ¿Igual al anterior? |
|---|---|---|---|---|---|---|---|---|
| 2 | barrio | rain |  | crowd  | inspection, influencer | sancocho | habitual ×25, sancocho ×15, influencer ×1 |  |
| 3 | barrio | cloudy |  | crowd  | inspection, thief | semanal | habitual ×65, sancocho ×11, semanal ×18 |  |
| 4 | plaza | cloudy |  | deal bagre, shortage mojarra, crowd  | thief, inspection | sancocho | habitual ×78, sancocho ×60, regateador ×54, chef ×7, semanal ×20 |  |
| 5 | plaza | cloudy |  | deal corvina, crowd  |  | semanal | regateador ×70, habitual ×83, semanal ×64, sancocho ×28, chef ×11 |  |
| 6 | plaza | cloudy |  | deal bocachico, crowd  | influencer, rival | regateador | regateador ×159, semanal ×20, habitual ×71, exigente ×24, sancocho ×28, chef ×6, influencer ×1 |  |
| 7 | plaza | cloudy |  | deal cachama, crowd  | influencer | exigente | habitual ×82, chef ×10, regateador ×87, sancocho ×36, semanal ×27, exigente ×49, influencer ×1 |  |
| 8 | plaza | rain |  | crowd  |  | turista | turista ×18, habitual ×37, semanal ×14, sancocho ×9, regateador ×26, exigente ×8, chef ×2 |  |
| 9 | plaza | rain |  | deal pargo, shortage bocachico, crowd  | wedding, thief, influencer, tourist_bus, inspection | semanal | habitual ×28, semanal ×26, turista ×12, chef ×3, regateador ×22, sancocho ×8, boda ×1, exigente ×8, influencer ×1 |  |
| 10 | plaza | rain |  | deal bagre, crowd  |  | turista | regateador ×22, turista ×20, restaurantero ×12, habitual ×29, sancocho ×9, exigente ×14, semanal ×12, chef ×4 |  |
| 11 | plaza | sunny |  | deal bagre, crowd  | tourist_bus | chef | habitual ×52, restaurantero ×37, regateador ×45, chef ×15, sancocho ×24, semanal ×16, turista ×25, exigente ×14 |  |
| 12 | plaza | cloudy |  | shortage bagre, crowd  |  | sancocho | sancocho ×62, habitual ×68, turista ×17, restaurantero ×24, exigente ×23, regateador ×54, semanal ×24, chef ×6 |  |
| 13 | plaza | rain |  | crowd  |  | restaurantero | habitual ×45, restaurantero ×45, regateador ×40, chef ×6, sancocho ×8, turista ×17, semanal ×12, exigente ×18 |  |
| 14 | local_esperanza | sunny | quincena | deal bocachico, crowd  |  | sancocho |  |  |
| 15 | local_esperanza | sunny | feria_bucaramanga | crowd  |  | exigente |  |  |
| 16 | plaza | sunny | feria_bucaramanga | shortage corvina, crowd  | thief, tourist_bus | restaurantero | restaurantero ×55, turista ×48, regateador ×34, habitual ×44, sancocho ×12, chef ×7, exigente ×19, semanal ×15 |  |
| 17 | plaza | rain | feria_bucaramanga | deal corvina, crowd  | thief, tourist_bus | chef | habitual ×41, turista ×22, exigente ×15, sancocho ×14, semanal ×14, restaurantero ×23, chef ×11, regateador ×19 |  |
| 18 | plaza | cloudy |  | deal bocachico, crowd  | tourist_bus | restaurantero | restaurantero ×42, regateador ×37, habitual ×53, sancocho ×16, turista ×19, exigente ×12, semanal ×10, chef ×4 |  |
| 19 | local_esperanza | sunny |  | shortage bocachico, crowd  |  | sancocho | habitual ×40, regateador ×15, semanal ×9, sancocho ×26, restaurantero ×6, exigente ×5, turista ×5 |  |
| 20 | local_esperanza | sunny |  | crowd  | wedding | turista | habitual ×56, exigente ×11, regateador ×17, boda ×1, semanal ×8, turista ×7, sancocho ×8, restaurantero ×1 |  |
| 21 | local_esperanza | cloudy |  | crowd  | influencer | semanal | semanal ×15, habitual ×41, regateador ×17, sancocho ×11, restaurantero ×5, exigente ×8, influencer ×1 |  |
| 22 | local_esperanza | sunny |  | crowd  |  | turista | regateador ×21, habitual ×23, sancocho ×7, restaurantero ×5, exigente ×7, turista ×8, semanal ×1 |  |
| 23 | local_esperanza | cloudy |  | crowd  |  | regateador | regateador ×29, habitual ×25, exigente ×3, restaurantero ×3, semanal ×2, sancocho ×3, turista ×2 |  |
| 24 | local_esperanza | sunny |  | crowd  |  | sancocho | sancocho ×19, habitual ×34, exigente ×8, turista ×3, semanal ×2, regateador ×10, restaurantero ×2 |  |
| 25 | local_esperanza | sunny |  | deal bagre, crowd  |  | chef | habitual ×39, sancocho ×7, restaurantero ×1, semanal ×5, regateador ×14, exigente ×7, turista ×3 |  |
| 26 | local_esperanza | sunny |  | crowd  |  | turista | regateador ×25, habitual ×59, semanal ×9, turista ×7, restaurantero ×7, exigente ×4, sancocho ×8 |  |
| 27 | local_esperanza | sunny |  | crowd  |  | restaurantero | habitual ×44, semanal ×7, sancocho ×8, regateador ×24, exigente ×6, restaurantero ×5, turista ×2 |  |
| 28 | local_esperanza | sunny |  | deal corvina, crowd  |  | chef | turista ×3, restaurantero ×5, habitual ×46, regateador ×12, exigente ×15, semanal ×6, sancocho ×10 |  |
| 29 | local_esperanza | sunny | quincena | crowd  |  | turista | sancocho ×11, regateador ×11, exigente ×11, turista ×6, habitual ×31, restaurantero ×4, semanal ×7 |  |
| 30 | local_esperanza | cloudy |  | shortage pargo, crowd  |  | sancocho | semanal ×8, sancocho ×19, habitual ×32, regateador ×8, restaurantero ×5, exigente ×5 |  |
| 31 | giron | sunny |  | crowd  | rival, inspection, thief | exigente | turista ×66, habitual ×36, restaurantero ×16, semanal ×7, chef ×13, regateador ×16, exigente ×50, sancocho ×11 |  |
| 32 | local_esperanza | cloudy |  | crowd  |  | chef | regateador ×14, habitual ×31, semanal ×6, exigente ×10, restaurantero ×5, turista ×2, sancocho ×3 |  |
| 33 | local_esperanza | cloudy |  | crowd  | influencer | exigente | exigente ×28, habitual ×48, sancocho ×14, regateador ×16, semanal ×9, turista ×3, influencer ×1, restaurantero ×2 |  |
| 34 | local_esperanza | sunny |  | crowd  |  | regateador | habitual ×35, regateador ×39, semanal ×7, exigente ×11, sancocho ×10, restaurantero ×2, turista ×1 |  |
| 35 | floridablanca | sunny |  | crowd  | inspection | exigente | exigente ×192, chef ×41, turista ×13, habitual ×58, regateador ×12, semanal ×10, sancocho ×17, restaurantero ×39 |  |
| 36 | local_esperanza | sunny | semana_santa | crowd  |  | regateador | regateador ×29, semanal ×12, sancocho ×18, habitual ×24, exigente ×6, restaurantero ×3 |  |
| 37 | local_esperanza | sunny | semana_santa | crowd  |  | restaurantero | restaurantero ×11, exigente ×11, regateador ×19, habitual ×41, turista ×2, sancocho ×18, semanal ×15 |  |
| 38 | local_esperanza | cloudy | semana_santa | crowd  |  | semanal | habitual ×49, semanal ×38, exigente ×6, sancocho ×16, regateador ×17, restaurantero ×3 |  |
| 39 | local_esperanza | rain | semana_santa | crowd  |  | restaurantero | regateador ×17, sancocho ×12, restaurantero ×7, habitual ×20, exigente ×7, semanal ×7, turista ×2 |  |
| 40 | local_plaza | sunny | semana_santa | deal mojarra, crowd  |  | regateador | regateador ×82, restaurantero ×26, semanal ×49, habitual ×42, exigente ×8, chef ×2, sancocho ×39, turista ×4 |  |
| 41 | local_plaza | cloudy | semana_santa | crowd  |  | turista | semanal ×47, regateador ×34, restaurantero ×30, turista ×29, habitual ×48, chef ×6, sancocho ×53, exigente ×16 |  |
| 42 | local_plaza | cloudy | semana_santa | crowd  |  | exigente | sancocho ×45, exigente ×38, restaurantero ×29, habitual ×54, regateador ×41, semanal ×41, turista ×12, chef ×3 |  |
| 43 | local_plaza | cloudy |  | crowd  |  | chef | regateador ×19, habitual ×31, exigente ×13, sancocho ×4, chef ×8, restaurantero ×16, semanal ×8, turista ×3 |  |
| 44 | local_plaza | cloudy | quincena | deal pargo, crowd  | influencer | sancocho | sancocho ×19, restaurantero ×16, exigente ×7, semanal ×15, habitual ×35, regateador ×23, chef ×3, turista ×9, influencer ×1 |  |
| 45 | local_plaza | cloudy |  | crowd  |  | exigente | habitual ×30, exigente ×27, regateador ×28, sancocho ×9, semanal ×5, turista ×11, restaurantero ×14, chef ×2 |  |
| 46 | local_plaza | sunny |  | deal pargo, crowd  |  | turista | turista ×17, restaurantero ×17, regateador ×22, chef ×4, exigente ×12, sancocho ×14, semanal ×6, habitual ×19 |  |
| 47 | local_plaza | cloudy |  | deal bocachico, crowd  | influencer | restaurantero | habitual ×28, sancocho ×16, turista ×11, restaurantero ×41, chef ×3, regateador ×23, semanal ×10, exigente ×9, influencer ×1 |  |
| 48 | local_plaza | sunny |  | shortage cachama, crowd  |  | turista | sancocho ×25, turista ×31, habitual ×46, regateador ×29, restaurantero ×19, semanal ×16, exigente ×10, chef ×1 |  |
| 49 | local_plaza | sunny |  | crowd  | influencer | chef | chef ×18, restaurantero ×27, habitual ×38, regateador ×36, exigente ×20, semanal ×17, sancocho ×24, turista ×11, influencer ×1 |  |
| 50 | noruega | cloudy | skrei | crowd  | wedding, thief | restaurantero | restaurantero ×132, habitual ×37, exigente ×28, semanal ×5, chef ×22, turista ×39, regateador ×5, boda ×1 |  |
| 51 | noruega | cloudy | skrei | deal caballa, crowd  | influencer | turista | turista ×83, restaurantero ×50, chef ×27, exigente ×45, semanal ×3, habitual ×30, influencer ×1, regateador ×4 |  |
| 52 | noruega | sunny | skrei | deal caballa, shortage bacalao, crowd  | tourist_bus, thief | chef | restaurantero ×58, habitual ×56, chef ×80, exigente ×33, turista ×46, semanal ×9, regateador ×12 |  |
| 53 | local_plaza | sunny |  | crowd  |  | sancocho | sancocho ×24, regateador ×14, habitual ×36, semanal ×7, exigente ×9, turista ×5, restaurantero ×18, chef ×6 |  |
| 54 | local_plaza | sunny |  | crowd  |  | turista | habitual ×42, regateador ×29, restaurantero ×21, exigente ×13, turista ×20, sancocho ×14, semanal ×11, chef ×3 |  |
| 55 | local_plaza | cloudy |  | deal bocachico, shortage corvina, crowd  |  | restaurantero | habitual ×41, restaurantero ×60, exigente ×14, semanal ×15, turista ×11, sancocho ×10, regateador ×38, chef ×4 |  |
| 56 | local_plaza | cloudy |  | shortage corvina, crowd  |  | regateador | exigente ×9, turista ×15, regateador ×66, habitual ×35, restaurantero ×16, sancocho ×12, semanal ×10, chef ×2 |  |
| 57 | local_plaza | cloudy | feria_bucaramanga | crowd  |  | turista | turista ×35, habitual ×26, restaurantero ×15, exigente ×8, semanal ×8, regateador ×17, chef ×4, sancocho ×5 |  |
| 58 | local_plaza | cloudy | feria_bucaramanga | crowd  |  | exigente | exigente ×30, regateador ×22, restaurantero ×12, sancocho ×14, habitual ×16, turista ×14, semanal ×5, chef ×1 |  |
| 59 | local_plaza | rain | feria_bucaramanga | crowd  |  | sancocho | regateador ×13, restaurantero ×6, habitual ×23, turista ×10, sancocho ×14, exigente ×7, semanal ×6, chef ×1 |  |
| 60 | local_plaza | sunny |  | crowd  | wedding | semanal | habitual ×23, semanal ×23, regateador ×23, restaurantero ×16, turista ×8, exigente ×14, boda ×1, sancocho ×4, chef ×1 |  |
| 61 | local_plaza | cloudy |  | deal corvina, crowd  |  | restaurantero | restaurantero ×50, chef ×2, sancocho ×11, semanal ×11, turista ×14, regateador ×20, habitual ×25, exigente ×9 |  |
| 62 | local_plaza | cloudy |  | crowd  | influencer | turista | habitual ×45, sancocho ×25, turista ×25, exigente ×11, restaurantero ×25, regateador ×29, semanal ×7, chef ×3, influencer ×1 |  |

## La plata
| Tiempo | Día | Plata | Pescados vendidos | Kilos | Clientes atendidos |
|---|---|---|---|---|---|
| 0:00 | 1 | $10,26 | 0 | 0 | 0 |
| 0:10 | 1 | $73,65 | 22 | 13 | 21 |
| 0:21 | 2 | $102,90 | 40 | 25 | 36 |
| 0:32 | 3 | $103,92 | 63 | 40 | 56 |
| 0:42 | 4 | $112,33 | 76 | 49 | 67 |
| 0:53 | 5 | $145,68 | 98 | 67 | 85 |
| 1:04 | 6 | $185,82 | 117 | 81 | 102 |
| 1:15 | 7 | $260,82 | 138 | 99 | 122 |
| 1:25 | 8 | $307,23 | 157 | 113 | 138 |
| 1:36 | 9 | $326,84 | 177 | 127 | 154 |
| 1:47 | 10 | $369,43 | 199 | 145 | 174 |
| 1:58 | 11 | $395,79 | 219 | 160 | 189 |
| 2:08 | 12 | $445,56 | 234 | 173 | 202 |
| 2:19 | 13 | $229,64 | 254 | 187 | 217 |
| 2:30 | 14 | $159,64 | 254 | 187 | 217 |
| 2:40 | 16 | $99,98 | 268 | 200 | 225 |
| 2:50 | 17 | $138,09 | 288 | 217 | 241 |
| 3:00 | 18 | $170,08 | 305 | 230 | 255 |
| 3:10 | 19 | $47,90 | 325 | 246 | 270 |
| 3:20 | 20 | $124,29 | 346 | 258 | 283 |
| 3:30 | 21 | $256,95 | 368 | 273 | 301 |
| 3:40 | 22 | $307,14 | 389 | 287 | 317 |
| 3:50 | 23 | $353,28 | 415 | 304 | 339 |
| 4:00 | 24 | $244,44 | 447 | 326 | 368 |
| 4:10 | 25 | $361,87 | 491 | 359 | 402 |
| 4:21 | 25 | $586,17 | 538 | 393 | 435 |
| 4:31 | 26 | $689,71 | 600 | 438 | 484 |
| 4:42 | 27 | $794,16 | 667 | 483 | 534 |
| 4:53 | 28 | $907,62 | 717 | 521 | 577 |
| 5:04 | 29 | $977,20 | 787 | 570 | 621 |
| 5:14 | 30 | $912,06 | 845 | 609 | 664 |
| 5:25 | 31 | $939,29 | 868 | 624 | 687 |
| 5:36 | 32 | $100,24 | 934 | 668 | 732 |
| 5:47 | 33 | $286,89 | 1004 | 717 | 785 |
| 5:57 | 34 | $389,62 | 1074 | 765 | 838 |
| 6:08 | 35 | $411,89 | 1097 | 782 | 857 |
| 6:19 | 36 | $62,69 | 1167 | 829 | 892 |
| 6:30 | 37 | $50,12 | 1235 | 878 | 935 |
| 6:40 | 38 | $87,25 | 1312 | 937 | 985 |
| 6:51 | 39 | $60,70 | 1382 | 988 | 1021 |
| 7:02 | 40 | $192,47 | 1467 | 1052 | 1074 |
| 7:13 | 41 | $285,58 | 1548 | 1116 | 1117 |
| 7:23 | 42 | $339,70 | 1630 | 1186 | 1168 |
| 7:34 | 43 | $392,13 | 1717 | 1256 | 1218 |
| 7:45 | 44 | $496,36 | 1789 | 1314 | 1270 |
| 7:56 | 45 | $698,56 | 1863 | 1382 | 1330 |
| 8:06 | 46 | $898,64 | 1939 | 1443 | 1381 |
| 8:17 | 47 | $1.028 | 2021 | 1507 | 1441 |
| 8:28 | 48 | $1.212 | 2108 | 1579 | 1504 |
| 8:39 | 49 | $653,58 | 2193 | 1649 | 1568 |
| 8:49 | 50 | $669,93 | 2219 | 1678 | 1583 |
| 9:00 | 51 | $1.313 | 2244 | 1708 | 1603 |
| 9:11 | 52 | $982,94 | 2270 | 1739 | 1626 |
| 9:22 | 53 | $1.205 | 2346 | 1800 | 1685 |
| 9:32 | 54 | $1.362 | 2379 | 1827 | 1705 |
| 9:43 | 55 | $1.698 | 2461 | 1895 | 1769 |
| 9:54 | 56 | $1.912 | 2560 | 1982 | 1838 |
| 10:05 | 57 | $2.281 | 2640 | 2051 | 1896 |
| 10:15 | 58 | $2.590 | 2727 | 2123 | 1955 |
| 10:26 | 59 | $3.035 | 2806 | 2190 | 2007 |
| 10:37 | 60 | $3.250 | 2885 | 2260 | 2060 |
| 10:48 | 61 | $3.384 | 2943 | 2304 | 2097 |

## Novedades
- 0:00 (día 1) Cliente nuevo: Vecina habitual
- 0:00 (día 1) Cliente nuevo: Señora del sancocho
- 0:00 (día 1) Logro: ¡Primera venta!
- 0:08 (día 1) Misión: Primeras ventas
- 0:09 (día 1) Misión: Buena fama en el barrio
- 0:09 (día 1) Herramienta: Cuchillo de cocina
- 0:09 (día 1) Misión: Mejores herramientas
- 0:14 (día 2) Evento nuevo: inspection
- 0:14 (día 2) Evento nuevo: influencer
- 0:14 (día 2) Cliente nuevo: Influenciadora gastronómica
- 0:23 (día 3) Cliente nuevo: Mercado de la semana
- 0:26 (día 3) Evento nuevo: thief
- 0:31 (día 3) Zona: Plaza de mercado
- 0:31 (día 3) Misión: A la plaza de mercado
- 0:32 (día 4) Cliente nuevo: Regateador
- 0:32 (día 4) Cliente nuevo: Chef de restaurante
- 0:33 (día 4) Logro: La ñapa
- 0:53 (día 6) Cliente nuevo: Cliente exigente
- 0:55 (día 6) Logro: Cien pescados
- 0:56 (día 6) Evento nuevo: rival
- 1:08 (día 7) Misión: Con ñapa
- 1:11 (día 7) Logro: Cinco estrellas
- 1:14 (día 7) Logro: Semana redonda
- 1:15 (día 8) Cliente nuevo: Turista
- 1:20 (día 8) Misión: Ciento cincuenta pescados
- 1:27 (día 9) Evento nuevo: wedding
- 1:27 (día 9) Cliente nuevo: Organizadora de un matrimonio
- 1:32 (día 9) Evento nuevo: tourist_bus
- 1:37 (día 10) Cliente nuevo: Restaurantero
- 2:04 (día 12) Misión: Doscientos clientes
- 2:16 (día 13) Misión: Clientela fija
- 2:18 (día 13) Herramienta: Delantal y guantes
- 2:18 (día 13) Misión: Su propio local
- 2:19 (día 14) Temporada: Quincena
- 2:30 (día 15) Temporada: Feria de Bucaramanga
- 2:32 (día 15) Misión: Como nuevo
- 2:32 (día 15) Logro: Manos a la obra
- 2:40 (día 16) Misión: Doscientos kilos
- 2:48 (día 17) Logro: Fiestero
- 2:58 (día 18) Misión: Doscientos cincuenta clientes
- 2:58 (día 18) Misión: Trescientos pescados
- 3:05 (día 18) Herramienta: Trapero y cepillo
- 3:06 (día 19) Logro: ¡Abierto!
- 3:12 (día 19) Misión: Un cuarto de tonelada
- 3:27 (día 21) Misión: Pescadería abierta
- 3:31 (día 21) Logro: Impecable
- 3:37 (día 21) Misión: Primer empleado
- 3:37 (día 21) Logro: Jefe
- 3:48 (día 22) Misión: Manos extra
- 4:02 (día 24) Logro: A domicilio
- 4:08 (día 24) Misión: Cara conocida
- 4:12 (día 25) Misión: Quinientos pescados
- 4:17 (día 25) Misión: Domicilios al día
- 4:20 (día 25) Herramienta: Escamador de cepillo
- 4:22 (día 26) Misión: Cuatrocientos kilos
- 4:31 (día 26) Herramienta: Balanza digital
- 4:38 (día 27) Misión: Seiscientos cincuenta pescados
- 4:41 (día 27) Herramienta: Taladro y espátula
- 4:48 (día 28) Misión: Local impecable
- 4:52 (día 28) Herramienta: Nevera portátil
- 4:58 (día 29) Misión: Seiscientos clientes
- 5:03 (día 29) Herramienta: Cuchillo fileteador
- 5:10 (día 30) Misión: Seiscientos kilos
- 5:14 (día 30) Herramienta: Uniforme completo
- 5:14 (día 30) Misión: Equipo profesional
- 5:14 (día 30) Zona: Girón (centro histórico)
- 5:14 (día 30) Misión: Turismo en Girón
- 5:28 (día 32) Misión: Buena atención
- 5:35 (día 32) Misión: Hogar, dulce hogar
- 5:35 (día 32) Logro: Casa propia
- 5:45 (día 33) Misión: Mil pescados
- 5:57 (día 34) Zona: Floridablanca (sector comercial)
- 5:57 (día 34) Misión: Clientes exigentes
- 5:57 (día 34) Logro: Todo el Área Metropolitana
- 6:08 (día 36) Temporada: Semana Santa
- 6:12 (día 36) Misión: Ochocientos kilos
- 6:14 (día 36) Misión: Semana Santa
- 6:18 (día 36) Logro: Día de récord
- 6:18 (día 36) Herramienta: Hidrolavadora
- 6:18 (día 36) Misión: Pescadería en la plaza
- 6:32 (día 38) Misión: Mil doscientos cincuenta pescados
- 6:44 (día 39) Misión: Mil clientes
- 7:09 (día 41) Misión: Mil cien kilos
- 7:12 (día 41) Herramienta: Escamador eléctrico
- 7:19 (día 42) Misión: Mil seiscientos pescados
- 7:23 (día 42) Herramienta: Balanza con impresora de etiquetas
- 7:33 (día 43) Herramienta: Triciclo con toldo
- 7:44 (día 44) Herramienta: Kit profesional de construcción
- 7:44 (día 44) Misión: Lo mejor de la ferretería
- 8:38 (día 49) Zona: Noruega: puerto de Bergvik
- 8:38 (día 49) Misión: Rumbo a Noruega
- 8:38 (día 49) Logro: Vikingo
- 8:39 (día 50) Temporada: Temporada del bacalao (skrei)
- 8:41 (día 50) Misión: Dos mil doscientos pescados
- 8:49 (día 50) Herramienta: Juego profesional de acero inoxidable
- 8:57 (día 51) Misión: Rey del salmón
- 8:58 (día 51) Misión: Clientela grande
- 8:59 (día 51) Herramienta: Vitrina refrigerada
- 9:10 (día 52) Herramienta: Puesto fijo en la plaza
- 9:22 (día 54) Misión: Domicilios a toda hora
- 9:38 (día 55) Misión: Mil setecientos cincuenta clientes
- 9:56 (día 57) Misión: Dos toneladas
- 10:05 (día 58) Misión: Pescadería con historia
- 10:23 (día 59) Misión: Dos mil clientes
- 10:24 (día 59) Misión: Dos mil ochocientos pescados
- 10:48 (día 62) Misión: Conocido en toda la ciudad

## Avisos importantes del juego
- 0:00  ¡Su primera venta! +$1,98. Así es el trabajo: compre, prepare y entregue. ¡Siga así!
- 0:01  Ese cliente buscaba un pescado que usted no tiene. No es grave: cuando pueda, lleve una especie más en la carretilla y le comprarán más clientes.
- 0:02  Llegó la señora del sancocho: casi siempre pide pescado en postas para la olla, a veces dos, y espera con calma.
- 0:10  Arriba a la derecha: la reputación trae más clientes (baja si se cansan de esperar o les parecen caros los precios); la energía vuelve al dormir; y el ánimo, cuando tenga casa propia y la arregle, sube y trae propinas.
- 0:24  Llegó el mercado de la semana: lleva dos o tres pescados enteros o limpios de una vez. Tenga de sobra en la carretilla.
- 0:32  Aquí hay más gente que en La Esperanza y regatean más: con herramientas básicas se le pueden juntar los clientes. Si la reputación le baja, vuelva un tiempo al barrio y compre mejores herramientas.
- 0:32  A ese cliente le pareció caro. Cada cliente paga distinto: si le pasa seguido, baje un poco el precio en la pizarra.
- 0:32  Llegó un regateador: le va a pedir rebaja. Puede aceptar, decir que no o darle la ñapa (limones y cilantro) para que se vaya contento.
- 0:56  Llegó un cliente exigente: solo compra pescado fresco y espera poco, pero paga más y deja buena propina. El hielo ayuda.
- 1:15  Llegó un turista: suele pedir filete, paga bien y deja la mejor propina.
- 1:30  Un cliente se cansó de esperar y se fue. Atienda en orden y, cuando no haya nadie, adelante trabajo: limpie pescado en la tabla.
- 1:48  Llegó el restaurantero: lleva dos o tres pescados, casi siempre en postas, y espera con calma.
- 5:14  Un pescado se dañó. Bótelo en la caneca: si el inspector lo encuentra, lo multa. Con hielo el pescado dura más.

## Errores y avisos del motor
Ninguno.
