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
| Típica ($450.00) | Rápido | 10 s | 13 s | 79 | 6.3 min | 28 min (día 3) | 41 cajas |
| Típica ($450.00) | Normal | 14 s | 17 s | 79 | 6.3 min | 29 min (día 3) | 41 cajas |
| Típica ($450.00) | Lento | 28 s | 31 s | 77 | 6.8 min | 30 min (día 4) | 41 cajas |
| Con muchos ahorros ($1100.00) | Rápido | 13 s | 16 s | 73 | 5.9 min | 25 min (día 3) | 41 cajas |
| Con muchos ahorros ($1100.00) | Normal | 14 s | 17 s | 73 | 5.5 min | 25 min (día 3) | 41 cajas |
| Con muchos ahorros ($1100.00) | Lento | 42 s | 45 s | 78 | 6.2 min | 23 min (día 3) | 35 cajas |

## Ganancia de la planta por día (jugador normal: lo que pagaron los camiones menos los sueldos)

| Llegada | Día 1 | Día 2 | Día 3 | Día 4 | Día 5 | Día 6 |
|---|---|---|---|---|---|---|
| Con pocos ahorros | $712.05 (48 cajas) | $2519.10 (120 cajas) | $3501.90 (138 cajas) | $5013.60 (178 cajas) | $8692.35 (247 cajas) | $10610.70 (279 cajas) |
| Típica | $1280.70 (69 cajas) | $3173.70 (137 cajas) | $3663.45 (139 cajas) | $6485.85 (217 cajas) | $8891.25 (251 cajas) | $10880.55 (280 cajas) |
| Con muchos ahorros | $1507.80 (69 cajas) | $3417.60 (140 cajas) | $4282.05 (160 cajas) | $8170.80 (238 cajas) | $10380.45 (276 cajas) | $11713.20 (284 cajas) |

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
| Con pocos ahorros | Rápido | 4 | 11 | 13 | 21 | 29 | 30 | 39 | 48 | 49 | 55 | 22 | 48 | $7688696.88 | 51 | 2.7 días |
| Con pocos ahorros | Normal | 4 | 12 | 13 | 21 | 29 | 30 | 39 | 48 | 49 | 55 | 22 | 48 | $7689508.76 | 51 | 2.7 días |
| Con pocos ahorros | Lento | 4 | 12 | 13 | 21 | 29 | 31 | 40 | 48 | 49 | 55 | 31 | 49 | $7572146.24 | 51 | 2.8 días |
| Típica | Rápido | 3 | 11 | 12 | 21 | 29 | 30 | 39 | 48 | 49 | 55 | 14 | 48 | $7759995.91 | 51 | 2.8 días |
| Típica | Normal | 3 | 11 | 12 | 21 | 28 | 29 | 38 | 47 | 49 | 54 | 13 | 48 | $7877343.04 | 52 | 2.7 días |
| Típica | Lento | 4 | 11 | 12 | 21 | 29 | 30 | 39 | 48 | 49 | 55 | 14 | 48 | $7639927.33 | 51 | 2.8 días |
| Con muchos ahorros | Rápido | 3 | 11 | 12 | 20 | 28 | 29 | 38 | 47 | 48 | 54 | 30 | 47 | $7788215.72 | 52 | 2.7 días |
| Con muchos ahorros | Normal | 3 | 11 | 12 | 20 | 29 | 30 | 39 | 47 | 48 | 54 | 21 | 48 | $7618406.16 | 51 | 2.8 días |
| Con muchos ahorros | Lento | 3 | 11 | 12 | 21 | 29 | 30 | 39 | 48 | 48 | 54 | 30 | 48 | $7658930.08 | 51 | 2.8 días |

(El día de la finca en que pasó; "—" si no llegó.)

## Ganancia de un día de la finca (jugador normal)

| Llegada | Día 10 | Día 20 | Día 30 | Día 40 | Día 50 | Día 60 | Día 70 | Día 80 |
|---|---|---|---|---|---|---|---|---|
| Con pocos ahorros | $13536.60 | $40885.41 | $105711.89 | $400878.14 | $1494964.98 | $3952490.57 | $5700652.20 | $7429840.42 |
| Típica | $13792.80 | $40976.91 | $158184.43 | $426684.23 | $1578272.09 | $4017826.33 | $5905404.20 | $7761749.52 |
| Con muchos ahorros | $13785.60 | $41420.96 | $111668.93 | $425603.73 | $1556596.27 | $3886445.80 | $5712052.75 | $7618406.16 |

## La mayor empresa de Noruega (Fase 15)

La flota y la acuicultura $6000000.00, la exportadora $15000000.00; el final, con la exportadora, un día de $7500000.00 de ganancia. Socios =
raíz de (ganancia total ÷ $63000.00), +2 % cada uno al precio de cada caja. Llegada típica y jugador normal (que para
la flota y la exportadora ahorra: solo compras chicas mientras junta).

Metas (D-297): la flota hacia el día 60, la exportadora hacia el 70 y el final hacia el 75 a 80; unos 10 socios al
llegar al complejo; y una segunda partida con socios que llegue al final bastante antes.

Los socios salen de todo lo ganado por las empresas (como en el juego, GameState.partners_if_sold), con los 2 de
regalo de la primera venta: la segunda partida suma lo que ganó la primera hasta que se vendió.

| Partida | Socios al empezar | L8 | Complejo | Flota | Exportadora | Final | Socios al llegar al complejo | Mejor día |
|---|---|---|---|---|---|---|---|---|
| Primera | 0 | 54 | 47 | 59 | 69 | 78 | 10 | $9811686.34 |
| Segunda (vendió en el complejo) | 12 | 44 | 39 | 48 | 56 | 58 | 14 | $16092155.02 |
| Segunda (vendió al final) | 51 | 27 | 24 | 30 | 35 | 35 | 51 | $29735911.94 |

