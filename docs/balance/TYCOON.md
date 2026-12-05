# Resultados del simulador de la planta (Fase 13)

Generado por `tools/plant_report.tscn` con el modelo de verdad (`systems/plant.gd`) y un jugador sencillo
(`tools/plant_sim.gd`): hace a mano lo que no tiene operario, contrata apenas puede, ayuda donde no da abasto y
compra la mejora del freno de ahora, el valor de la caja o la puerta de la línea 2. Sin premios de misión (los
del juego adelantan un poco todo). No editar a mano: se vuelve a generar después de cada cambio de balance.

Números de hoy: finca $2.000; caballa $6,00 por caja, arenque $12,00; puerta de la línea 2 $2.400; operario $30,00 (×1.5 cada uno);
mejoras desde 2, 3 y 4 cajas (×1.45, ×1.9 y ×1.60 por nivel); el día dura 600 s.

## Metas (docs/fases/FASE_13.md, 3.9)

- La primera caja en menos de 1 minuto.
- Una compra cada 1 a 3 minutos en la primera hora (ningún rato de más de 5 minutos sin poder comprar nada).
- La línea 2 en unos 30 a 45 minutos (de 3 a 5 días).
- Ninguna mejora que se pague con más de 60 cajas antes de abrir la línea 2.

## La primera hora y la línea 2

| Llegada | Jugador | Primera caja | Primera venta | Compras en 60 min | Mayor rato sin comprar | Línea 2 | Mejora más cara antes de la línea 2 |
|---|---|---|---|---|---|---|---|
| Con pocos ahorros ($150,00) | Rápido | 30 s | 33 s | 79 | 6.1 min | 33 min (día 4) | 41 cajas |
| Con pocos ahorros ($150,00) | Normal | 34 s | 37 s | 75 | 6.3 min | 33 min (día 4) | 41 cajas |
| Con pocos ahorros ($150,00) | Lento | 42 s | 45 s | 72 | 6.2 min | 35 min (día 4) | 41 cajas |
| Típica ($450,00) | Rápido | 10 s | 13 s | 79 | 6.3 min | 28 min (día 3) | 41 cajas |
| Típica ($450,00) | Normal | 14 s | 17 s | 79 | 6.3 min | 29 min (día 3) | 41 cajas |
| Típica ($450,00) | Lento | 28 s | 31 s | 77 | 6.8 min | 30 min (día 4) | 41 cajas |
| Con muchos ahorros ($1.100) | Rápido | 13 s | 16 s | 73 | 5.9 min | 25 min (día 3) | 41 cajas |
| Con muchos ahorros ($1.100) | Normal | 14 s | 17 s | 73 | 5.5 min | 25 min (día 3) | 41 cajas |
| Con muchos ahorros ($1.100) | Lento | 42 s | 45 s | 78 | 6.2 min | 23 min (día 3) | 35 cajas |

## Ganancia de la planta por día (jugador normal: lo que pagaron los camiones menos los sueldos)

| Llegada | Día 1 | Día 2 | Día 3 | Día 4 | Día 5 | Día 6 |
|---|---|---|---|---|---|---|
| Con pocos ahorros | $712,05 (48 cajas) | $2.519 (120 cajas) | $3.502 (138 cajas) | $5.014 (178 cajas) | $8.692 (247 cajas) | $10.611 (279 cajas) |
| Típica | $1.281 (69 cajas) | $3.174 (137 cajas) | $3.663 (139 cajas) | $6.486 (217 cajas) | $8.891 (251 cajas) | $10.881 (280 cajas) |
| Con muchos ahorros | $1.508 (69 cajas) | $3.418 (140 cajas) | $4.282 (160 cajas) | $8.171 (238 cajas) | $10.380 (276 cajas) | $11.713 (284 cajas) |

## Las etapas (Fase 14): partidas de 90 días en la finca

Etapas: la nave $20.000, la planta con muelle $120.000 y el complejo $600.000. Surtidor $3.000, jefe de planta $60.000, marca desde $5.000,
laboratorio desde $50.000. Puertas desde la línea 3: la primera línea de cada etapa 800 cajas de su línea y la segunda 1500
(bacalao $19.200, trucha $72.000, salmón $76.800, fletán $288.000, gamba $307.200 y cangrejo $1.152.000).

Metas (D-284): la nave hacia los días 10 a 14 de la finca, la planta con muelle hacia los 25 a 32, el complejo
hacia los 45 a 52 y la línea 8 hacia los 55 a 60 (unas 10 horas de segundo acto, como el primero); ninguna espera
de más de dos días (20 minutos) ahorrando para una puerta o una etapa; y el mejor día, de millones como mucho.
Las esperas largas son del jugador simulado, que prefiere ahorrar cuando la mejora más barata cuesta más de lo
que le falta: siempre hay una mejora para comprar.

| Llegada | Jugador | L2 | Nave | L3 | L4 | Planta | L5 | L6 | Complejo | L7 | L8 | Surtidor | Jefe | Mejor día | Pedidos | Mayor espera |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Con pocos ahorros | Rápido | 4 | 11 | 13 | 21 | 29 | 30 | 39 | 48 | 49 | 55 | 22 | 48 | $11.764.542 | 61 | 1.7 días |
| Con pocos ahorros | Normal | 4 | 12 | 13 | 21 | 29 | 31 | 39 | 48 | 49 | 55 | 14 | 49 | $11.554.073 | 61 | 1.8 días |
| Con pocos ahorros | Lento | 4 | 12 | 13 | 22 | 29 | 30 | 39 | 48 | 50 | 55 | 14 | 49 | $11.329.220 | 61 | 1.7 días |
| Típica | Rápido | 3 | 11 | 12 | 21 | 29 | 30 | 39 | 48 | 49 | 55 | 14 | 48 | $12.065.025 | 61 | 1.7 días |
| Típica | Normal | 3 | 11 | 12 | 21 | 29 | 30 | 39 | 47 | 48 | 54 | 21 | 47 | $11.964.150 | 61 | 1.7 días |
| Típica | Lento | 4 | 11 | 12 | 21 | 29 | 30 | 39 | 48 | 49 | 55 | 30 | 48 | $11.699.294 | 61 | 1.7 días |
| Con muchos ahorros | Rápido | 3 | 11 | 12 | 20 | 28 | 30 | 38 | 47 | 48 | 54 | 30 | 48 | $12.032.571 | 62 | 1.7 días |
| Con muchos ahorros | Normal | 3 | 11 | 12 | 20 | 28 | 29 | 38 | 47 | 48 | 54 | 30 | 47 | $11.852.420 | 62 | 1.7 días |
| Con muchos ahorros | Lento | 3 | 11 | 12 | 21 | 29 | 30 | 39 | 48 | 49 | 54 | 30 | 48 | $12.582.204 | 61 | 1.7 días |

(El día de la finca en que pasó; "—" si no llegó.)

## Ganancia de un día de la finca (jugador normal)

| Llegada | Día 10 | Día 20 | Día 30 | Día 40 | Día 50 | Día 60 | Día 70 | Día 80 |
|---|---|---|---|---|---|---|---|---|
| Con pocos ahorros | $13.693 | $40.108 | $88.208 | $375.608 | $1.335.772 | $4.109.510 | $7.766.666 | $9.609.948 |
| Típica | $13.682 | $40.112 | $118.607 | $413.174 | $1.562.785 | $4.180.037 | $7.955.435 | $9.514.117 |
| Con muchos ahorros | $13.783 | $43.146 | $144.347 | $416.338 | $1.611.462 | $4.153.928 | $8.190.146 | $9.676.888 |

## La mayor empresa de Noruega (Fase 15)

La flota y la acuicultura $2.500.000, la exportadora $5.000.000; el final, con la exportadora, un día de $4.000.000 de ganancia. Socios =
raíz de (ganancia total ÷ $63.000), +2 % cada uno al precio de cada caja. Llegada típica y jugador normal (que para
la flota y la exportadora ahorra: solo compras chicas mientras junta).

Metas (D-297): la flota hacia el día 60, la exportadora hacia el 70 y el final hacia el 75 a 80; unos 10 socios al
llegar al complejo; y una segunda partida con socios que llegue al final bastante antes.

Los socios salen de todo lo ganado por las empresas (como en el juego, GameState.partners_if_sold), con los 2 de
regalo de la primera venta: la segunda partida suma lo que ganó la primera hasta que se vendió.

| Partida | Socios al empezar | L8 | Complejo | Flota | Exportadora | Final | Socios al llegar al complejo | Mejor día |
|---|---|---|---|---|---|---|---|---|
| Primera | 0 | 54 | 47 | 55 | 58 | 61 | 10 | $12.273.415 |
| Segunda (vendió en el complejo) | 12 | 44 | 39 | 45 | 48 | 50 | 14 | $16.347.022 |
| Segunda (vendió al final) | 29 | 34 | 30 | 35 | 37 | 39 | 29 | $22.074.049 |

