# Resultados del simulador de la planta (Fase 13)

Generado por `tools/plant_report.tscn` con el modelo de verdad (`systems/plant.gd`) y un jugador sencillo
(`tools/plant_sim.gd`): hace a mano lo que no tiene operario, contrata apenas puede, ayuda donde no da abasto y
compra la mejora del freno de ahora, el valor de la caja o la puerta de la línea 2. Sin premios de misión (los
del juego adelantan un poco todo). No editar a mano: se vuelve a generar después de cada cambio de balance.

Números de hoy: finca $2000.00; caballa $6.00 por caja, arenque $12.00; puerta de la línea 2 $2400.00; operario $30.00 (×1.5 cada uno);
mejoras desde 2, 3 y 4 cajas (×1.45, ×1.9 y ×1.60 por nivel); el día dura 600 s.

## Metas (docs/fases/FASE_13.md, 3.9)

- La primera caja en menos de 1 minuto.
- Una compra cada 1 a 3 minutos en la primera hora (ningún rato de más de 5 minutos sin poder comprar nada).
- La línea 2 en unos 30 a 45 minutos (de 3 a 5 días).
- Ninguna mejora que se pague con más de 60 cajas antes de abrir la línea 2.

## La primera hora y la línea 2

| Llegada | Jugador | Primera caja | Primera venta | Compras en 60 min | Mayor rato sin comprar | Línea 2 | Mejora más cara antes de la línea 2 |
|---|---|---|---|---|---|---|---|
| Con pocos ahorros ($150.00) | Rápido | 30 s | 33 s | 79 | 6.1 min | 33 min (día 4) | 41 cajas |
| Con pocos ahorros ($150.00) | Normal | 34 s | 37 s | 75 | 6.3 min | 33 min (día 4) | 41 cajas |
| Con pocos ahorros ($150.00) | Lento | 42 s | 45 s | 72 | 6.2 min | 35 min (día 4) | 41 cajas |
| Típica ($450.00) | Rápido | 10 s | 13 s | 79 | 6.2 min | 28 min (día 3) | 41 cajas |
| Típica ($450.00) | Normal | 18 s | 21 s | 76 | 6.1 min | 33 min (día 4) | 41 cajas |
| Típica ($450.00) | Lento | 28 s | 31 s | 77 | 6.8 min | 30 min (día 4) | 41 cajas |
| Con muchos ahorros ($1100.00) | Rápido | 13 s | 16 s | 73 | 5.9 min | 25 min (día 3) | 41 cajas |
| Con muchos ahorros ($1100.00) | Normal | 14 s | 17 s | 73 | 5.5 min | 25 min (día 3) | 41 cajas |
| Con muchos ahorros ($1100.00) | Lento | 42 s | 45 s | 78 | 6.2 min | 23 min (día 3) | 35 cajas |

## Ganancia de la planta por día (jugador normal: lo que pagaron los camiones menos los sueldos)

| Llegada | Día 1 | Día 2 | Día 3 | Día 4 | Día 5 | Día 6 |
|---|---|---|---|---|---|---|
| Con pocos ahorros | $712.05 (48 cajas) | $2519.10 (120 cajas) | $3501.90 (138 cajas) | $5013.60 (178 cajas) | $8692.35 (247 cajas) | $10610.70 (279 cajas) |
| Típica | $1267.50 (69 cajas) | $3119.40 (137 cajas) | $3510.60 (137 cajas) | $5027.10 (178 cajas) | $8740.35 (248 cajas) | $10844.55 (281 cajas) |
| Con muchos ahorros | $1507.80 (69 cajas) | $3417.60 (140 cajas) | $4282.05 (160 cajas) | $8170.80 (238 cajas) | $10380.45 (276 cajas) | $11734.50 (284 cajas) |

## Las etapas (Fase 14): partidas de 80 días en la finca

Etapas: la nave $20000.00, la planta con muelle $120000.00 y el complejo $600000.00. Surtidor $3000.00, jefe de planta $60000.00, marca desde $5000.00,
laboratorio desde $50000.00. Puertas desde la línea 3: la primera línea de cada etapa 800 cajas de su línea y la segunda 1500
(bacalao $19200.00, trucha $72000.00, salmón $76800.00, fletán $288000.00, gamba $307200.00 y cangrejo $1152000.00).

Metas (D-284): la nave hacia los días 10 a 14 de la finca, la planta con muelle hacia los 25 a 32, el complejo
hacia los 45 a 52 y la línea 8 hacia los 55 a 60 (unas 10 horas de segundo acto, como el primero); ninguna espera
de más de dos días (20 minutos) ahorrando para una puerta o una etapa; y el mejor día, de millones como mucho.
Las esperas largas son del jugador simulado, que prefiere ahorrar cuando la mejora más barata cuesta más de lo
que le falta: siempre hay una mejora para comprar.

| Llegada | Jugador | L2 | Nave | L3 | L4 | Planta | L5 | L6 | Complejo | L7 | L8 | Surtidor | Jefe | Mejor día | Pedidos | Mayor espera |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Con pocos ahorros | Rápido | 4 | 11 | 13 | 22 | 30 | 31 | 40 | 49 | 50 | 56 | 32 | 49 | $5290819.87 | 50 | 1.9 días |
| Con pocos ahorros | Normal | 4 | 12 | 13 | 22 | 30 | 31 | 40 | 49 | 50 | 56 | 22 | 50 | $5351118.26 | 50 | 1.9 días |
| Con pocos ahorros | Lento | 4 | 12 | 14 | 22 | 30 | 32 | 41 | 50 | 51 | 56 | 32 | 50 | $5292085.30 | 50 | 1.9 días |
| Típica | Rápido | 3 | 11 | 13 | 21 | 29 | 31 | 40 | 49 | 50 | 56 | 31 | 49 | $5294891.47 | 51 | 1.9 días |
| Típica | Normal | 3 | 12 | 13 | 21 | 30 | 31 | 40 | 49 | 50 | 56 | 31 | 49 | $5299189.41 | 50 | 1.9 días |
| Típica | Lento | 4 | 11 | 12 | 22 | 30 | 31 | 40 | 49 | 50 | 56 | 32 | 49 | $5344987.73 | 50 | 2.0 días |
| Con muchos ahorros | Rápido | 3 | 11 | 12 | 20 | 29 | 30 | 39 | 48 | 49 | 55 | 21 | 48 | $5541926.62 | 51 | 1.9 días |
| Con muchos ahorros | Normal | 3 | 11 | 12 | 21 | 29 | 30 | 40 | 49 | 49 | 55 | 31 | 49 | $5380234.06 | 51 | 1.9 días |
| Con muchos ahorros | Lento | 3 | 11 | 12 | 21 | 29 | 31 | 40 | 48 | 50 | 55 | 21 | 49 | $5394098.44 | 51 | 1.9 días |

(El día de la finca en que pasó; "—" si no llegó.)

## Ganancia de un día de la finca (jugador normal)

| Llegada | Día 10 | Día 20 | Día 30 | Día 40 | Día 50 | Día 60 | Día 70 | Día 80 |
|---|---|---|---|---|---|---|---|---|
| Con pocos ahorros | $13666.20 | $35559.89 | $78577.03 | $224333.98 | $783704.07 | $3619503.69 | $4654385.02 | $4952351.61 |
| Típica | $13622.70 | $36394.64 | $85403.75 | $251279.04 | $848857.94 | $3629360.16 | $4783934.69 | $5118400.68 |
| Con muchos ahorros | $13751.10 | $35521.64 | $96494.29 | $297315.47 | $1069723.17 | $3720821.88 | $4750822.73 | $4881490.09 |

