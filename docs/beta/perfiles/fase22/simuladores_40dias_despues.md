# Jugador sintético: Jugador de simuladores (acto 1)

> **Simulado**: lo jugó un robot con el perfil "simuladores" (tests/perfiles.gd) en las escenas de verdad. No es una persona.
> Tiempos en horas:minutos de juego a velocidad normal (el día jugado más el rato en los menús).

- Perfil: 6 s por pescado, lectura ×0.0, errores de corte 3 %, de precio 3 %, deja ir 0 % de los clientes, reserva ×0.0.
- Jugado: 6:38 (día 40), 74 novedades.
- Primera venta: a los 0:00 (0.7 min).
- Atascos de más de 2 minutos: 1.
- Tramos de más de 20 minutos sin algo nuevo: 5.
- Errores del motor: 0 · avisos: 0.
- FPS del servidor: 137 de promedio (sin pantalla: no hay llamadas de dibujo que medir).
- Efectos que suenan iguales (el mismo archivo) más de 6 veces en un minuto: 0.
- Etapas: Primera mejora (día 1), Permiso de la plaza (día 3), Compra del local (día 11), Local renovado (día 13), Pescadería abierta (día 18), Casa propia (día 33).
- Días sin avanzar de etapa (el robot de siempre los anota como atascos de días): 1.

## Efectos: lo más que suena el mismo archivo en un minuto
| Archivo | Veces en un minuto (máximo) | Veces en total |
|---|---|---|
| scale_3 | 6 | 301 |
| scale@1.06 | 6 | 287 |
| scale_4 | 6 | 304 |
| scale | 6 | 336 |
| scale_3@1.06 | 6 | 298 |
| scale_3@0.94 | 6 | 315 |
| scale_5@0.94 | 5 | 298 |
| scale_2@1.06 | 5 | 295 |
| scale_3@1.03 | 5 | 295 |
| scale_4@0.97 | 5 | 313 |
| scale_4@1.03 | 5 | 294 |
| scale_5@1.06 | 5 | 311 |
| scale_2@0.97 | 5 | 308 |
| scale_5 | 5 | 272 |
| scale_4@1.06 | 5 | 314 |

## Atascos (más de 2 minutos sin avanzar)
- 3:22 (día 21) en local_esperanza, 13:35 · sin clientes en la fila

## Tramos de más de 20 minutos sin algo nuevo
- de 1:11 a 1:31 (21 min), hasta: Cliente nuevo: Restaurantero
- de 2:26 a 2:55 (28 min), hasta: Logro: ¡Abierto!
- de 4:46 a 5:17 (31 min), hasta: Misión: Buena atención
- de 5:27 a 5:47 (21 min), hasta: Temporada: Semana Santa
- de 5:57 a 6:18 (20 min), hasta: Misión: Pescadería en la plaza

## Cada día (variedad, aspecto 9)
Días iguales al anterior (mismo lugar, mismos eventos, mismos tipos de cliente y el mismo "cliente del día"): **0**. Semanas sin nada nuevo: **0**.

| Día | Lugar | Clima | Temporada | Noticias | Eventos | Cliente del día | Clientes (tipo × veces) | ¿Igual al anterior? |
|---|---|---|---|---|---|---|---|---|
| 2 | barrio | rain |  | crowd  |  | sancocho | sancocho ×16, habitual ×30 |  |
| 3 | barrio | sunny |  | crowd  |  | chef | habitual ×81, semanal ×12, sancocho ×16 |  |
| 4 | plaza | cloudy |  | crowd  | thief, tourist_bus | regateador | regateador ×99, habitual ×60, sancocho ×22, semanal ×19, chef ×6, turista ×5 |  |
| 5 | plaza | cloudy |  | deal pargo, crowd  |  | chef | semanal ×32, regateador ×76, habitual ×90, chef ×25, sancocho ×52 |  |
| 6 | plaza | cloudy |  | crowd  |  | exigente | exigente ×73, chef ×11, regateador ×102, semanal ×24, habitual ×97, sancocho ×44 |  |
| 7 | plaza | sunny |  | crowd  | inspection | chef | habitual ×91, regateador ×73, exigente ×49, chef ×23, sancocho ×37, semanal ×24 |  |
| 8 | plaza | sunny |  | crowd  | tourist_bus, thief | semanal | sancocho ×20, turista ×21, semanal ×40, habitual ×52, regateador ×24, exigente ×19, chef ×7 |  |
| 9 | plaza | rain |  | crowd  | thief, tourist_bus | turista | semanal ×10, sancocho ×10, habitual ×36, exigente ×7, regateador ×24, turista ×32, chef ×2 |  |
| 10 | plaza | cloudy |  | deal corvina, crowd  | thief | sancocho | exigente ×16, sancocho ×42, regateador ×52, semanal ×18, restaurantero ×21, habitual ×49, turista ×21, chef ×4 |  |
| 11 | plaza | sunny |  | crowd  | thief, inspection | restaurantero | exigente ×23, regateador ×29, semanal ×21, restaurantero ×49, sancocho ×16, chef ×6, habitual ×50, turista ×18 |  |
| 12 | local_esperanza | rain |  | deal corvina, shortage pargo, crowd  |  | semanal |  |  |
| 13 | local_esperanza | sunny |  | crowd  |  | regateador |  |  |
| 14 | plaza | cloudy | quincena | crowd  | influencer, tourist_bus, inspection | exigente | habitual ×97, regateador ×64, exigente ×69, semanal ×46, restaurantero ×46, sancocho ×21, turista ×37, chef ×8, influencer ×1 |  |
| 15 | plaza | sunny | feria_bucaramanga | deal pargo, crowd  | thief | regateador | regateador ×96, habitual ×59, exigente ×10, restaurantero ×21, turista ×41, chef ×6, semanal ×21, sancocho ×13 |  |
| 16 | plaza | sunny | feria_bucaramanga | shortage cachama, crowd  | thief, tourist_bus | restaurantero | semanal ×24, restaurantero ×72, regateador ×39, exigente ×13, habitual ×50, sancocho ×15, turista ×35, chef ×7 |  |
| 17 | plaza | rain | feria_bucaramanga | crowd  | inspection, tourist_bus | sancocho | turista ×27, sancocho ×38, regateador ×22, habitual ×29, exigente ×7, semanal ×12, restaurantero ×13, chef ×4 |  |
| 18 | plaza | cloudy |  | crowd  | tourist_bus, inspection | restaurantero | exigente ×15, habitual ×39, regateador ×34, restaurantero ×49, chef ×4, turista ×19, sancocho ×15, semanal ×13 |  |
| 19 | local_esperanza | sunny |  | crowd  |  | semanal | habitual ×40, turista ×3, sancocho ×9, exigente ×3, regateador ×19, semanal ×15, restaurantero ×1 |  |
| 20 | local_esperanza | rain |  | crowd  | wedding | turista | regateador ×15, semanal ×3, habitual ×29, exigente ×10, boda ×1, sancocho ×4, turista ×2, restaurantero ×2 |  |
| 21 | local_esperanza | sunny |  | crowd  | influencer | semanal | habitual ×49, sancocho ×8, regateador ×21, exigente ×8, semanal ×16, restaurantero ×5, influencer ×1, turista ×3 |  |
| 22 | local_esperanza | sunny |  | crowd  |  | sancocho | habitual ×28, sancocho ×23, regateador ×10, turista ×5, exigente ×9, restaurantero ×1 |  |
| 23 | local_esperanza | sunny |  | deal corvina, crowd  | influencer | chef | exigente ×2, sancocho ×9, regateador ×20, semanal ×5, habitual ×43, turista ×2, restaurantero ×3, influencer ×1 |  |
| 24 | local_esperanza | cloudy |  | crowd  |  | regateador | habitual ×28, regateador ×22, restaurantero ×5, semanal ×6, sancocho ×8, turista ×1, exigente ×3 |  |
| 25 | local_esperanza | cloudy |  | crowd  | influencer | exigente | sancocho ×8, regateador ×12, habitual ×37, exigente ×22, restaurantero ×3, semanal ×3, influencer ×1, turista ×2 |  |
| 26 | local_esperanza | cloudy |  | crowd  |  | restaurantero | habitual ×56, regateador ×16, exigente ×10, restaurantero ×9, semanal ×5, sancocho ×6, turista ×2 |  |
| 27 | local_esperanza | rain |  | crowd  |  | regateador | habitual ×21, regateador ×16, exigente ×5, semanal ×3, turista ×2, restaurantero ×3, sancocho ×4 |  |
| 28 | local_esperanza | cloudy |  | deal bocachico, shortage mojarra, crowd  | wedding, influencer | exigente | habitual ×41, regateador ×15, semanal ×10, exigente ×27, boda ×1, turista ×3, restaurantero ×5, sancocho ×12, influencer ×1 |  |
| 29 | local_esperanza | cloudy | quincena | crowd  | influencer | turista | habitual ×35, turista ×3, exigente ×9, regateador ×19, semanal ×4, restaurantero ×3, sancocho ×4, influencer ×1 |  |
| 30 | giron | sunny |  | crowd  | inspection, tourist_bus, thief | restaurantero | turista ×59, sancocho ×9, regateador ×15, restaurantero ×52, exigente ×12, habitual ×34, semanal ×2, chef ×6 |  |
| 31 | local_esperanza | cloudy |  | crowd  |  | turista | regateador ×16, habitual ×56, restaurantero ×2, turista ×5, sancocho ×5, exigente ×5, semanal ×2 |  |
| 32 | local_esperanza | sunny |  | shortage mojarra, crowd  |  | regateador | exigente ×7, regateador ×25, habitual ×33, turista ×1, semanal ×3, sancocho ×5, restaurantero ×1 |  |
| 33 | local_esperanza | cloudy |  | crowd  | wedding, influencer | turista | habitual ×50, turista ×9, sancocho ×10, regateador ×14, exigente ×6, boda ×1, semanal ×2, restaurantero ×3, influencer ×1 |  |
| 34 | local_esperanza | cloudy |  | crowd  |  | restaurantero | habitual ×43, exigente ×7, regateador ×15, sancocho ×10, semanal ×4, restaurantero ×10, turista ×2 |  |
| 35 | local_esperanza | cloudy |  | crowd  |  | exigente | habitual ×36, exigente ×12, restaurantero ×7, sancocho ×5, semanal ×5, regateador ×11, turista ×3 |  |
| 36 | local_esperanza | rain | semana_santa | crowd  |  | chef | exigente ×3, habitual ×33, sancocho ×20, semanal ×9, regateador ×11, turista ×1, restaurantero ×1 |  |
| 37 | floridablanca | rain | semana_santa | crowd  | inspection | sancocho | sancocho ×61, chef ×28, habitual ×47, exigente ×53, restaurantero ×43, regateador ×16, semanal ×19, turista ×2 |  |
| 38 | local_esperanza | cloudy | semana_santa | shortage pargo, crowd  |  | restaurantero | sancocho ×26, habitual ×36, semanal ×20, regateador ×22, restaurantero ×15, exigente ×7, turista ×2 |  |
| 39 | local_esperanza | sunny | semana_santa | crowd  | influencer | chef | semanal ×14, exigente ×10, habitual ×60, sancocho ×24, regateador ×24, turista ×2, restaurantero ×3, influencer ×1 |  |
| 40 | local_esperanza | cloudy | semana_santa | shortage pargo, crowd  |  | semanal | sancocho ×22, regateador ×24, habitual ×44, exigente ×9, semanal ×45, turista ×1, restaurantero ×1 |  |

## La plata
| Tiempo | Día | Plata |
|---|---|---|
| 0:00 | 1 | $10,26 |
| 0:10 | 1 | $36,03 |
| 0:20 | 2 | $72,48 |
| 0:30 | 3 | $41,06 |
| 0:40 | 4 | $70,02 |
| 0:50 | 5 | $131,87 |
| 1:01 | 6 | $192,87 |
| 1:11 | 7 | $253,33 |
| 1:21 | 8 | $251,48 |
| 1:31 | 9 | $322,70 |
| 1:41 | 10 | $400,91 |
| 1:52 | 11 | $224,33 |
| 2:02 | 12 | $174,33 |
| 2:12 | 14 | $40,73 |
| 2:22 | 15 | $52,09 |
| 2:32 | 16 | $151,29 |
| 2:42 | 17 | $135,33 |
| 2:52 | 18 | $165,95 |
| 3:02 | 19 | $35,04 |
| 3:12 | 20 | $50,13 |
| 3:22 | 21 | $208,69 |
| 3:32 | 22 | $305,16 |
| 3:42 | 23 | $440,69 |
| 3:52 | 24 | $439,31 |
| 4:02 | 25 | $579,82 |
| 4:12 | 26 | $695,63 |
| 4:22 | 27 | $691,93 |
| 4:32 | 28 | $823,08 |
| 4:42 | 29 | $890,75 |
| 4:52 | 30 | $767,19 |
| 5:02 | 31 | $821,05 |
| 5:12 | 32 | $925,53 |
| 5:22 | 33 | $1.088 |
| 5:32 | 34 | $32,91 |
| 5:42 | 35 | $90,86 |
| 5:52 | 36 | $195,06 |
| 6:02 | 37 | $238,49 |
| 6:12 | 38 | $338,49 |
| 6:22 | 39 | $113,35 |
| 6:32 | 40 | $67,01 |

## Novedades
- 0:00 (día 1) Cliente nuevo: Vecina habitual
- 0:00 (día 1) Logro: ¡Primera venta!
- 0:01 (día 1) Cliente nuevo: Señora del sancocho
- 0:09 (día 1) Misión: Primeras ventas
- 0:09 (día 1) Herramienta: Cuchillo de cocina
- 0:09 (día 1) Misión: Mejores herramientas
- 0:11 (día 2) Misión: Buena fama en el barrio
- 0:20 (día 2) Herramienta: Delantal y guantes
- 0:20 (día 3) Cliente nuevo: Mercado de la semana
- 0:30 (día 3) Herramienta: Trapero y cepillo
- 0:30 (día 3) Zona: Plaza de mercado
- 0:30 (día 3) Misión: A la plaza de mercado
- 0:30 (día 4) Cliente nuevo: Regateador
- 0:31 (día 4) Cliente nuevo: Chef de restaurante
- 0:31 (día 4) Logro: La ñapa
- 0:34 (día 4) Evento nuevo: thief
- 0:37 (día 4) Evento nuevo: tourist_bus
- 0:37 (día 4) Cliente nuevo: Turista
- 0:42 (día 5) Misión: Con ñapa
- 0:42 (día 5) Logro: Cien pescados
- 0:46 (día 5) Logro: Cinco estrellas
- 0:50 (día 6) Cliente nuevo: Cliente exigente
- 1:03 (día 7) Misión: Ciento cincuenta pescados
- 1:09 (día 7) Evento nuevo: inspection
- 1:11 (día 7) Logro: Semana redonda
- 1:31 (día 10) Cliente nuevo: Restaurantero
- 1:33 (día 10) Misión: Doscientos clientes
- 1:43 (día 11) Misión: Clientela fija
- 1:51 (día 11) Misión: Su propio local
- 2:03 (día 13) Misión: Como nuevo
- 2:03 (día 13) Logro: Manos a la obra
- 2:03 (día 14) Temporada: Quincena
- 2:08 (día 14) Evento nuevo: influencer
- 2:08 (día 14) Cliente nuevo: Influenciadora gastronómica
- 2:13 (día 15) Temporada: Feria de Bucaramanga
- 2:26 (día 16) Logro: Fiestero
- 2:26 (día 16) Misión: Un cuarto de tonelada
- 2:55 (día 19) Logro: ¡Abierto!
- 3:06 (día 20) Evento nuevo: wedding
- 3:06 (día 20) Cliente nuevo: Organizadora de un matrimonio
- 3:15 (día 21) Misión: Pescadería abierta
- 3:17 (día 21) Logro: Impecable
- 3:24 (día 21) Misión: Primer empleado
- 3:24 (día 21) Logro: Jefe
- 3:30 (día 22) Misión: Cara conocida
- 3:35 (día 22) Misión: Manos extra
- 3:37 (día 23) Misión: Quinientos pescados
- 3:43 (día 23) Misión: Cuatrocientos kilos
- 3:50 (día 24) Logro: A domicilio
- 3:53 (día 24) Misión: Domicilios al día
- 3:55 (día 24) Herramienta: Escamador de cepillo
- 4:05 (día 25) Herramienta: Balanza digital
- 4:06 (día 26) Misión: Seiscientos cincuenta pescados
- 4:15 (día 26) Herramienta: Taladro y espátula
- 4:24 (día 27) Misión: Seiscientos clientes
- 4:26 (día 27) Herramienta: Nevera portátil
- 4:32 (día 28) Misión: Seiscientos kilos
- 4:36 (día 28) Herramienta: Cuchillo fileteador
- 4:46 (día 29) Herramienta: Uniforme completo
- 4:46 (día 29) Misión: Equipo profesional
- 4:46 (día 29) Zona: Girón (centro histórico)
- 4:46 (día 29) Misión: Turismo en Girón
- 5:17 (día 33) Misión: Buena atención
- 5:27 (día 33) Herramienta: Hidrolavadora
- 5:27 (día 33) Misión: Hogar, dulce hogar
- 5:27 (día 33) Logro: Casa propia
- 5:47 (día 36) Temporada: Semana Santa
- 5:52 (día 36) Misión: Semana Santa
- 5:57 (día 36) Herramienta: Escamador eléctrico
- 5:57 (día 36) Zona: Floridablanca (sector comercial)
- 5:57 (día 36) Misión: Clientes exigentes
- 5:57 (día 36) Logro: Todo el Área Metropolitana
- 6:18 (día 38) Misión: Pescadería en la plaza
- 6:32 (día 40) Misión: Local impecable

## Avisos importantes del juego
- 0:00  ¡Su primera venta! +$1,98. Así es el trabajo: compre, prepare y entregue. ¡Siga así!
- 0:01  Llegó la señora del sancocho: casi siempre pide pescado en postas para la olla, a veces dos, y espera con calma.
- 0:06  Ese cliente buscaba un pescado que usted no tiene. No es grave: cuando pueda, lleve una especie más en la carretilla y le comprarán más clientes.
- 0:10  Arriba a la derecha: la reputación trae más clientes (baja si se cansan de esperar o les parecen caros los precios); la energía vuelve al dormir; y el ánimo, cuando tenga casa propia y la arregle, sube y trae propinas.
- 0:30  Aquí hay más gente que en La Esperanza y regatean más: con herramientas básicas se le pueden juntar los clientes. Si la reputación le baja, vuelva un tiempo al barrio y compre mejores herramientas.
- 0:31  Llegó un regateador: le va a pedir rebaja. Puede aceptar, decir que no o darle la ñapa (limones y cilantro) para que se vaya contento.
- 0:31  A ese cliente le pareció caro. Cada cliente paga distinto: si le pasa seguido, baje un poco el precio en la pizarra.
- 0:37  Llegó un turista: suele pedir filete, paga bien y deja la mejor propina.
- 0:45  Llegó el mercado de la semana: lleva dos o tres pescados enteros o limpios de una vez. Tenga de sobra en la carretilla.
- 0:57  Llegó un cliente exigente: solo compra pescado fresco y espera poco, pero paga más y deja buena propina. El hielo ayuda.
- 1:32  Llegó el restaurantero: lleva dos o tres pescados, casi siempre en postas, y espera con calma.
- 3:09  Un cliente se cansó de esperar y se fue. Atienda en orden y, cuando no haya nadie, adelante trabajo: limpie pescado en la tabla.
- 5:57  Un pescado se dañó. Bótelo en la caneca: si el inspector lo encuentra, lo multa. Con hielo el pescado dura más.

## Errores y avisos del motor
Ninguno.
