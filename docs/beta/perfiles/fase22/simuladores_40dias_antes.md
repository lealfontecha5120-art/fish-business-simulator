# Jugador sintético: Jugador de simuladores (acto 1)

> **Simulado**: lo jugó un robot con el perfil "simuladores" (tests/perfiles.gd) en las escenas de verdad. No es una persona.
> Tiempos en horas:minutos de juego a velocidad normal (el día jugado más el rato en los menús).

- Perfil: 6 s por pescado, lectura ×0.0, errores de corte 3 %, de precio 3 %, deja ir 0 % de los clientes, reserva ×0.0.
- Jugado: 6:39 (día 40), 72 novedades.
- Primera venta: a los 0:00 (0.7 min).
- Atascos de más de 2 minutos: 5.
- Tramos de más de 20 minutos sin algo nuevo: 5.
- Errores del motor: 0 · avisos: 0.
- FPS del servidor: 137 de promedio (sin pantalla: no hay llamadas de dibujo que medir).
- Efectos que suenan iguales (el mismo archivo) más de 6 veces en un minuto: 6 (scale_3 8, scale_5@1.06 8, scale_2@1.06 7, scale_4@1.06 7, scale_5 7, scale_4 7).
- Etapas: Primera mejora (día 1), Permiso de la plaza (día 2), Compra del local (día 9), Local renovado (día 11), Pescadería abierta (día 16), Casa propia (día 27).
- Días sin avanzar de etapa (el robot de siempre los anota como atascos de días): 1.

## Efectos: lo más que suena el mismo archivo en un minuto
| Archivo | Veces en un minuto (máximo) | Veces en total |
|---|---|---|
| scale_3 | 8 | 445 |
| scale_5@1.06 | 8 | 426 |
| scale_2@1.06 | 7 | 437 |
| scale_4@1.06 | 7 | 471 |
| scale_5 | 7 | 460 |
| scale_4 | 7 | 466 |
| scale | 6 | 434 |
| scale_4@0.94 | 6 | 430 |
| scale_3@0.94 | 6 | 463 |
| scale@0.94 | 6 | 448 |
| scale_2@0.94 | 6 | 456 |
| scale_2 | 6 | 474 |
| scale@1.06 | 6 | 485 |
| chop_3 | 6 | 181 |
| chop | 6 | 206 |

## Atascos (más de 2 minutos sin avanzar)
- 2:10 (día 14) en plaza, 12:24 · sin clientes en la fila
- 5:59 (día 37) en local_esperanza, 07:36 · atendiendo (3 en la fila)
- 6:09 (día 38) en local_esperanza, 07:50 · atendiendo (2 en la fila)
- 6:19 (día 39) en local_esperanza, 07:50 · atendiendo (3 en la fila)
- 6:29 (día 40) en local_esperanza, 07:36 · sin pescado para vender

## Tramos de más de 20 minutos sin algo nuevo
- de 1:11 a 1:31 (20 min), hasta: Misión: Su propio local
- de 2:35 a 2:56 (20 min), hasta: Misión: Pescadería abierta
- de 4:57 a 5:28 (31 min), hasta: Zona: Floridablanca (sector comercial)
- de 5:28 a 5:48 (20 min), hasta: Misión: Pescadería en la plaza
- de 5:55 a 6:39 (44 min), hasta: (hasta ahora)

## Cada día (variedad, aspecto 9)
Días iguales al anterior (mismo lugar, mismos eventos y mismos tipos de cliente): **10** (5, 11, 16, 20, 21, 22, 25, 26, 29, 40). Semanas sin nada nuevo: **0**.

| Día | Lugar | Clima | Temporada | Noticias | Eventos | Clientes (tipo × veces) | ¿Igual al anterior? |
|---|---|---|---|---|---|---|---|
| 2 | barrio | rain |  |  |  | habitual ×43, sancocho ×3 |  |
| 3 | plaza | sunny |  |  |  | habitual ×96, semanal ×39, chef ×14, sancocho ×31 |  |
| 4 | plaza | sunny |  |  | tourist_bus, influencer, inspection | habitual ×82, regateador ×56, semanal ×26, sancocho ×29, chef ×10, turista ×5, influencer ×1 |  |
| 5 | plaza | cloudy |  |  | influencer, tourist_bus, inspection | regateador ×77, habitual ×96, sancocho ×45, semanal ×31, chef ×8, influencer ×1, turista ×5 | **sí** |
| 6 | plaza | rain |  |  | tourist_bus | semanal ×18, regateador ×63, exigente ×20, habitual ×60, sancocho ×29, chef ×8, turista ×5 |  |
| 7 | plaza | sunny |  |  |  | regateador ×76, habitual ×109, chef ×17, sancocho ×40, semanal ×26, exigente ×37 |  |
| 8 | plaza | sunny |  | deal pargo | tourist_bus | regateador ×46, semanal ×24, habitual ×63, turista ×28, sancocho ×22, exigente ×19, chef ×10 |  |
| 9 | plaza | cloudy |  |  |  | turista ×19, exigente ×18, habitual ×59, regateador ×42, sancocho ×25, semanal ×23, chef ×4 |  |
| 10 | local_esperanza | sunny |  | shortage bagre |  |  |  |
| 11 | local_esperanza | cloudy |  |  |  |  | **sí** |
| 12 | plaza | sunny |  | deal corvina, shortage bocachico | tourist_bus | turista ×36, regateador ×69, restaurantero ×33, habitual ×78, semanal ×28, sancocho ×29, exigente ×23, chef ×5 |  |
| 13 | plaza | sunny |  | deal corvina |  | exigente ×39, habitual ×84, semanal ×38, regateador ×83, restaurantero ×46, turista ×29, sancocho ×23, chef ×10 |  |
| 14 | plaza | sunny | quincena |  | wedding, rival | regateador ×83, sancocho ×40, restaurantero ×43, habitual ×106, semanal ×45, exigente ×34, turista ×36, boda ×1, chef ×8 |  |
| 15 | plaza | cloudy | feria_bucaramanga |  | inspection, tourist_bus | habitual ×59, turista ×55, regateador ×49, sancocho ×16, semanal ×24, exigente ×11, chef ×2, restaurantero ×34 |  |
| 16 | plaza | cloudy | feria_bucaramanga |  | inspection, tourist_bus | habitual ×55, chef ×7, regateador ×46, sancocho ×23, semanal ×20, turista ×41, restaurantero ×30, exigente ×19 | **sí** |
| 17 | local_esperanza | sunny | feria_bucaramanga |  |  | sancocho ×9, turista ×3, habitual ×45, semanal ×8, exigente ×13, regateador ×20, restaurantero ×3 |  |
| 18 | local_esperanza | rain |  | deal bagre |  | sancocho ×1, exigente ×3, habitual ×14, regateador ×9, semanal ×7 |  |
| 19 | local_esperanza | rain |  |  |  | turista ×3, sancocho ×4, habitual ×23, regateador ×7, exigente ×3, restaurantero ×4, semanal ×2 |  |
| 20 | local_esperanza | cloudy |  | shortage bocachico |  | exigente ×15, sancocho ×12, habitual ×46, restaurantero ×4, regateador ×23, semanal ×4, turista ×2 | **sí** |
| 21 | local_esperanza | sunny |  | shortage mojarra |  | regateador ×15, habitual ×46, semanal ×10, sancocho ×6, restaurantero ×3, turista ×5, exigente ×8 | **sí** |
| 22 | local_esperanza | sunny |  |  |  | habitual ×40, exigente ×7, regateador ×13, turista ×4, sancocho ×8, semanal ×3, restaurantero ×2 | **sí** |
| 23 | local_esperanza | rain |  |  |  | regateador ×11, habitual ×18, exigente ×2, sancocho ×2, restaurantero ×3, turista ×1 |  |
| 24 | local_esperanza | cloudy |  | deal bagre |  | sancocho ×9, habitual ×36, turista ×4, regateador ×16, semanal ×5, exigente ×8, restaurantero ×3 |  |
| 25 | local_esperanza | cloudy |  | deal corvina |  | habitual ×34, regateador ×13, sancocho ×12, exigente ×12, turista ×1, restaurantero ×4, semanal ×2 | **sí** |
| 26 | local_esperanza | cloudy |  |  |  | habitual ×52, regateador ×14, sancocho ×13, semanal ×5, restaurantero ×5, turista ×1, exigente ×8 | **sí** |
| 27 | local_esperanza | cloudy |  |  | influencer | habitual ×64, exigente ×15, regateador ×21, sancocho ×7, turista ×3, semanal ×10, restaurantero ×2, influencer ×1 |  |
| 28 | local_esperanza | sunny |  | deal corvina | wedding | exigente ×12, sancocho ×19, semanal ×8, regateador ×21, habitual ×40, turista ×3, boda ×1, restaurantero ×3 |  |
| 29 | local_esperanza | sunny | quincena |  | wedding | exigente ×6, habitual ×36, sancocho ×5, regateador ×16, boda ×1, semanal ×10, restaurantero ×3, turista ×1 | **sí** |
| 30 | local_esperanza | sunny |  |  |  | habitual ×41, turista ×3, regateador ×9, exigente ×10, sancocho ×7, semanal ×6, restaurantero ×2 |  |
| 31 | giron | cloudy |  |  | tourist_bus | turista ×58, semanal ×5, habitual ×36, regateador ×14, sancocho ×15, exigente ×11, restaurantero ×14, chef ×8 |  |
| 32 | local_esperanza | sunny |  | shortage pargo |  | habitual ×31, regateador ×10, turista ×1, exigente ×8, sancocho ×8, semanal ×4 |  |
| 33 | local_esperanza | rain |  | shortage bocachico |  | habitual ×25, semanal ×4, sancocho ×6, exigente ×6, regateador ×12, restaurantero ×1 |  |
| 34 | floridablanca | rain |  |  | rival | sancocho ×9, chef ×39, habitual ×52, regateador ×8, exigente ×69, restaurantero ×46, semanal ×13, turista ×12 |  |
| 35 | local_esperanza | rain |  |  |  | regateador ×20, sancocho ×6, restaurantero ×2, habitual ×32, exigente ×2, turista ×1, semanal ×1 |  |
| 36 | local_esperanza | rain | semana_santa | shortage mojarra |  | sancocho ×13, habitual ×30, restaurantero ×1, regateador ×16, semanal ×10, exigente ×3 |  |
| 37 | local_esperanza | rain | semana_santa | deal mojarra |  | habitual ×28, sancocho ×16, restaurantero ×1, exigente ×1, semanal ×13, turista ×1, regateador ×10 |  |
| 38 | local_esperanza | sunny | semana_santa | shortage bocachico | influencer | exigente ×10, semanal ×16, restaurantero ×4, regateador ×27, sancocho ×23, habitual ×40, turista ×2, influencer ×1 |  |
| 39 | local_esperanza | sunny | semana_santa |  |  | habitual ×52, sancocho ×25, restaurantero ×5, semanal ×22, regateador ×22, exigente ×11 |  |
| 40 | local_esperanza | rain | semana_santa |  |  | regateador ×11, habitual ×32, sancocho ×9, semanal ×9, exigente ×11, restaurantero ×7 | **sí** |

## La plata
| Tiempo | Día | Plata |
|---|---|---|
| 0:00 | 1 | $10,42 |
| 0:10 | 1 | $52,30 |
| 0:20 | 2 | $67,95 |
| 0:30 | 3 | $110,96 |
| 0:40 | 4 | $155,90 |
| 0:50 | 5 | $196,57 |
| 1:01 | 6 | $262,51 |
| 1:11 | 7 | $303,53 |
| 1:21 | 8 | $358,76 |
| 1:31 | 9 | $195,61 |
| 1:41 | 10 | $125,61 |
| 1:51 | 12 | $46,95 |
| 2:01 | 13 | $78,35 |
| 2:11 | 14 | $91,03 |
| 2:21 | 15 | $98,06 |
| 2:31 | 16 | $164,95 |
| 2:41 | 17 | $35,33 |
| 2:51 | 18 | $34,73 |
| 3:01 | 19 | $186,05 |
| 3:11 | 20 | $241,97 |
| 3:21 | 21 | $392,04 |
| 3:31 | 22 | $363,57 |
| 3:41 | 23 | $596,97 |
| 3:51 | 24 | $633,59 |
| 4:01 | 25 | $753,01 |
| 4:11 | 26 | $772,82 |
| 4:21 | 27 | $987,03 |
| 4:31 | 28 | $111,89 |
| 4:41 | 29 | $172,97 |
| 4:51 | 30 | $229,18 |
| 5:01 | 31 | $136,08 |
| 5:11 | 32 | $174,96 |
| 5:21 | 33 | $295,53 |
| 5:31 | 34 | $288,77 |
| 5:41 | 35 | $345,94 |
| 5:51 | 36 | $5,54 |
| 6:01 | 37 | $0,00 |
| 6:11 | 38 | $0,05 |
| 6:21 | 39 | $0,89 |
| 6:31 | 40 | $0,78 |

## Novedades
- 0:00 (día 1) Cliente nuevo: Vecina habitual
- 0:00 (día 1) Cliente nuevo: Señora del sancocho
- 0:00 (día 1) Logro: ¡Primera venta!
- 0:08 (día 1) Misión: Primeras ventas
- 0:09 (día 1) Herramienta: Cuchillo de cocina
- 0:09 (día 1) Misión: Mejores herramientas
- 0:11 (día 2) Misión: Buena fama en el barrio
- 0:20 (día 2) Zona: Plaza de mercado
- 0:20 (día 2) Misión: A la plaza de mercado
- 0:20 (día 3) Cliente nuevo: Mercado de la semana
- 0:20 (día 3) Cliente nuevo: Chef de restaurante
- 0:30 (día 4) Cliente nuevo: Regateador
- 0:32 (día 4) Evento nuevo: tourist_bus
- 0:32 (día 4) Cliente nuevo: Turista
- 0:32 (día 4) Evento nuevo: influencer
- 0:32 (día 4) Cliente nuevo: Influenciadora gastronómica
- 0:34 (día 4) Logro: La ñapa
- 0:35 (día 4) Evento nuevo: inspection
- 0:44 (día 5) Logro: Cien pescados
- 0:48 (día 5) Logro: Cinco estrellas
- 0:51 (día 6) Cliente nuevo: Cliente exigente
- 0:52 (día 6) Misión: Con ñapa
- 1:04 (día 7) Misión: Ciento cincuenta pescados
- 1:11 (día 7) Logro: Semana redonda
- 1:31 (día 9) Misión: Su propio local
- 1:44 (día 11) Misión: Como nuevo
- 1:44 (día 11) Logro: Manos a la obra
- 1:44 (día 12) Cliente nuevo: Restaurantero
- 1:48 (día 12) Misión: Doscientos clientes
- 1:59 (día 13) Misión: Clientela fija
- 2:04 (día 14) Temporada: Quincena
- 2:05 (día 14) Evento nuevo: wedding
- 2:05 (día 14) Cliente nuevo: Organizadora de un matrimonio
- 2:08 (día 14) Evento nuevo: rival
- 2:15 (día 15) Temporada: Feria de Bucaramanga
- 2:27 (día 16) Logro: Fiestero
- 2:28 (día 16) Misión: Un cuarto de tonelada
- 2:35 (día 17) Logro: ¡Abierto!
- 2:56 (día 19) Misión: Pescadería abierta
- 3:02 (día 19) Logro: Impecable
- 3:05 (día 19) Misión: Primer empleado
- 3:05 (día 19) Logro: Jefe
- 3:15 (día 20) Misión: Manos extra
- 3:19 (día 21) Misión: Cara conocida
- 3:27 (día 22) Misión: Quinientos pescados
- 3:28 (día 22) Logro: A domicilio
- 3:33 (día 22) Misión: Domicilios al día
- 3:33 (día 22) Misión: Cuatrocientos kilos
- 3:36 (día 22) Herramienta: Delantal y guantes
- 3:46 (día 23) Herramienta: Trapero y cepillo
- 3:54 (día 24) Misión: Seiscientos cincuenta pescados
- 3:56 (día 24) Herramienta: Escamador de cepillo
- 4:06 (día 25) Herramienta: Balanza digital
- 4:13 (día 26) Misión: Seiscientos clientes
- 4:17 (día 26) Herramienta: Taladro y espátula
- 4:20 (día 27) Misión: Local impecable
- 4:22 (día 27) Misión: Seiscientos kilos
- 4:27 (día 27) Herramienta: Nevera portátil
- 4:27 (día 27) Misión: Hogar, dulce hogar
- 4:27 (día 27) Logro: Casa propia
- 4:37 (día 28) Herramienta: Cuchillo fileteador
- 4:39 (día 29) Misión: Buena atención
- 4:47 (día 29) Herramienta: Uniforme completo
- 4:47 (día 29) Misión: Equipo profesional
- 4:57 (día 30) Zona: Girón (centro histórico)
- 4:57 (día 30) Misión: Turismo en Girón
- 5:28 (día 33) Zona: Floridablanca (sector comercial)
- 5:28 (día 33) Misión: Clientes exigentes
- 5:28 (día 33) Logro: Todo el Área Metropolitana
- 5:48 (día 35) Misión: Pescadería en la plaza
- 5:48 (día 36) Temporada: Semana Santa
- 5:55 (día 36) Misión: Semana Santa

## Avisos importantes del juego
- 0:00  ¡Su primera venta! +$2,75. Así es el trabajo: compre, prepare y entregue. ¡Siga así!
- 0:03  Ese cliente buscaba un pescado que usted no tiene. No es grave: cuando pueda, lleve una especie más en la carretilla y le comprarán más clientes.
- 0:03  Llegó la señora del sancocho: casi siempre pide pescado en postas para la olla, a veces dos, y espera con calma.
- 0:10  Arriba a la derecha: la reputación trae más clientes (baja si se cansan de esperar o les parecen caros los precios); la energía vuelve al dormir; y el ánimo, cuando tenga casa propia y la arregle, sube y trae propinas.
- 0:20  Aquí hay más gente que en La Esperanza y regatean más: con herramientas básicas se le pueden juntar los clientes. Si la reputación le baja, vuelva un tiempo al barrio y compre mejores herramientas.
- 0:20  Llegó el mercado de la semana: lleva dos o tres pescados enteros o limpios de una vez. Tenga de sobra en la carretilla.
- 0:21  A ese cliente le pareció caro. Cada cliente paga distinto: si le pasa seguido, baje un poco el precio en la pizarra.
- 0:33  Llegó un regateador: le va a pedir rebaja. Puede aceptar, decir que no o darle la ñapa (limones y cilantro) para que se vaya contento.
- 0:47  Llegó un turista: suele pedir filete, paga bien y deja la mejor propina.
- 0:51  Llegó un cliente exigente: solo compra pescado fresco y espera poco, pero paga más y deja buena propina. El hielo ayuda.
- 1:44  Llegó el restaurantero: lleva dos o tres pescados, casi siempre en postas, y espera con calma.
- 1:48  Un cliente se cansó de esperar y se fue. Atienda en orden y, cuando no haya nadie, adelante trabajo: limpie pescado en la tabla.

## Errores y avisos del motor
Ninguno.
