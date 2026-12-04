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

