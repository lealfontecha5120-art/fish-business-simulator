# Jugador sintético: Jugador de simuladores (acto 1)

> **Simulado**: lo jugó un robot con el perfil "simuladores" (tests/perfiles.gd) en las escenas de verdad. No es una persona.
> Tiempos en horas:minutos de juego a velocidad normal (el día jugado más el rato en los menús).

- Perfil: 6 s por pescado, lectura ×0.0, errores de corte 3 %, de precio 3 %, deja ir 0 % de los clientes, reserva ×0.0.
- Jugado: 1:01 (día 6), 19 novedades.
- Primera venta: a los 0:00 (0.7 min).
- Atascos de más de 2 minutos: 0.
- Tramos de más de 20 minutos sin algo nuevo: 0.
- Errores del motor: 0 · avisos: 0.
- FPS del servidor: 135 de promedio (sin pantalla: no hay llamadas de dibujo que medir).
- Efectos que suenan iguales (el mismo archivo) más de 6 veces en un minuto: 0.
- Etapas: Primera mejora (día 1), Permiso de la plaza (día 3).
- Días sin avanzar de etapa (el robot de siempre los anota como atascos de días): 0.

## Efectos: lo más que suena el mismo archivo en un minuto
| Archivo | Veces en un minuto (máximo) | Veces en total |
|---|---|---|
| scale_2@1.03 | 6 | 58 |
| scale_4 | 6 | 52 |
| scale | 5 | 59 |
| done@1.10 | 5 | 48 |
| scale_2@0.94 | 5 | 56 |
| scale_5@1.06 | 5 | 65 |
| scale_5@0.97 | 4 | 53 |
| scale_4@1.03 | 4 | 51 |
| scale@0.94 | 4 | 50 |
| scale_3@1.06 | 4 | 43 |
| scale_2 | 4 | 54 |
| scale_4@0.97 | 4 | 55 |
| chop_2@0.94 | 4 | 32 |
| scale_5@1.03 | 4 | 51 |
| scale_2@0.97 | 4 | 41 |

## Atascos (más de 2 minutos sin avanzar)
Ninguno.

## Tramos de más de 20 minutos sin algo nuevo
Ninguno.

## Cada día (variedad, aspecto 9)
Días iguales al anterior (mismo lugar, mismos eventos, mismos tipos de cliente y el mismo "cliente del día"): **0**. Semanas sin nada nuevo: **0**.

| Día | Lugar | Clima | Temporada | Noticias | Eventos | Cliente del día | Clientes (tipo × veces) | ¿Igual al anterior? |
|---|---|---|---|---|---|---|---|---|
| 2 | barrio | rain |  | crowd  |  | sancocho | habitual ×28, sancocho ×17 |  |
| 3 | barrio | sunny |  | shortage bagre, crowd  | thief | semanal | semanal ×19, habitual ×76, sancocho ×12 |  |
| 4 | plaza | rain |  | crowd  |  | sancocho | sancocho ×34, habitual ×44, regateador ×34, chef ×5, semanal ×12 |  |
| 5 | plaza | sunny |  | crowd  | thief | semanal | sancocho ×34, semanal ×79, regateador ×81, habitual ×90, chef ×7 |  |
| 6 | plaza | cloudy |  | shortage bagre, crowd  |  | sancocho | regateador ×83, habitual ×85, sancocho ×109, exigente ×27, semanal ×26, chef ×11 |  |

## La plata
| Tiempo | Día | Plata |
|---|---|---|
| 0:00 | 1 | $10,26 |
| 0:10 | 1 | $87,94 |
| 0:20 | 2 | $63,96 |
| 0:30 | 3 | $77,25 |
| 0:40 | 4 | $104,33 |
| 0:50 | 5 | $223,03 |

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
- 0:25 (día 3) Evento nuevo: thief
- 0:30 (día 3) Zona: Plaza de mercado
- 0:30 (día 3) Misión: A la plaza de mercado
- 0:30 (día 4) Cliente nuevo: Regateador
- 0:31 (día 4) Cliente nuevo: Chef de restaurante
- 0:36 (día 4) Logro: La ñapa
- 0:42 (día 5) Logro: Cien pescados
- 0:49 (día 5) Misión: Con ñapa
- 0:49 (día 5) Logro: Cinco estrellas
- 0:51 (día 6) Cliente nuevo: Cliente exigente

## Avisos importantes del juego
- 0:00  ¡Su primera venta! +$1,98. Así es el trabajo: compre, prepare y entregue. ¡Siga así!
- 0:02  Ese cliente buscaba un pescado que usted no tiene. No es grave: cuando pueda, lleve una especie más en la carretilla y le comprarán más clientes.
- 0:02  Llegó la señora del sancocho: casi siempre pide pescado en postas para la olla, a veces dos, y espera con calma.
- 0:10  Arriba a la derecha: la reputación trae más clientes (baja si se cansan de esperar o les parecen caros los precios); la energía vuelve al dormir; y el ánimo, cuando tenga casa propia y la arregle, sube y trae propinas.
- 0:17  A ese cliente le pareció caro. Cada cliente paga distinto: si le pasa seguido, baje un poco el precio en la pizarra.
- 0:20  Llegó el mercado de la semana: lleva dos o tres pescados enteros o limpios de una vez. Tenga de sobra en la carretilla.
- 0:30  Aquí hay más gente que en La Esperanza y regatean más: con herramientas básicas se le pueden juntar los clientes. Si la reputación le baja, vuelva un tiempo al barrio y compre mejores herramientas.
- 0:35  Llegó un regateador: le va a pedir rebaja. Puede aceptar, decir que no o darle la ñapa (limones y cilantro) para que se vaya contento.

## Errores y avisos del motor
Ninguno.
