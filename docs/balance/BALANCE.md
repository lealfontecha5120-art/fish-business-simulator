# Hoja de balance

Todos los números viven en archivos que se editan desde el **Inspector de Godot** sin programar:

| Archivo | Qué contiene |
|---|---|
| `data/balance.tres` | Dinero inicial, tiempos, frescura, hielo, clientes, reputación, clima, calendario y eventos |
| `data/species/*.tres` | Cada especie: precio de compra y de referencia, peso, demanda y daño |
| `data/zones/*.tres` | Cada zona: afluencia, interés, tipos de cliente, demanda, precios, costo diario y desbloqueo |
| `data/customers/*.tres` | Cada tipo de cliente: paciencia, cuánto paga, propinas, pedidos y regateo |

Después de cambiar algo, ejecute el simulador para ver el efecto (ver al final).

## 1. Especies (precio por kilo, en US$)

| Especie | Compra (±15 %/día) | Referencia barrio | Ganancia/kg | Peso promedio | Ganancia por pescado | Se daña |
|---|---|---|---|---|---|---|
| Mojarra roja | 3.00 | 5.00 | 2.00 | 0.50 kg | ≈ $1.00 | normal (×1.0) |
| Bocachico | 2.60 | 4.40 | 1.80 | 0.65 kg | ≈ $1.17 | rápido (×1.2) |
| Cachama | 2.80 | 4.60 | 1.80 | 0.85 kg | ≈ $1.53 | lento (×0.9) |
| Bagre | 5.00 | 8.00 | 3.00 | 1.25 kg | ≈ $3.75 | lento (×0.8) |

La mojarra es la que más se pide, pero el bagre es el que más deja por pescado. Por eso la plaza, donde se pide más bagre, rinde más.

## 2. Zonas

| | Barrio La Esperanza | Plaza de mercado |
|---|---|---|
| Personas por hora | 10 | 17 |
| Interés en comprar | 60 % | 50 % |
| Fin de semana | ×1.15 | ×1.35 |
| Precio de referencia | ×1.00 | ×0.97 |
| Costo diario | $2 (permiso de calle) | $5 (arriendo) |
| Clientes | Sobre todo vecinas habituales | Regateadores, restauranteros y turistas |
| Más demanda de | Mojarra, bocachico | Bagre (×2.5), cachama (×1.6) |
| Bus de turistas | Nunca | 35 % de los días |
| Desbloqueo | Desde el inicio | Reputación 3.5 + $80 de permiso |

## 3. Tipos de cliente

| Tipo | Paciencia | Paga (tolerancia) | Propina | Pide | Especial |
|---|---|---|---|---|---|
| Vecina habitual | ×1.3 | ×1.0 | ×1.0 | Lo normal | Acepta pescado regular |
| Regateador | ×1.0 | ×0.92 | — | Lo normal | Pide 15 % de descuento. Si no se lo dan, 60 % paga igual |
| Turista | ×0.9 | ×1.25 | ×2.0 | Filete (50 %), bagre | Llega en bus en la plaza |
| Restaurantero | ×1.6 | ×0.95 | ×0.5 | 2–3 pescados, postas, bagre | Recupera paciencia con cada entrega |
| Exigente | ×0.8 | ×1.15 | ×1.5 | Variado | Solo acepta pescado **fresco** (≥80) |

Paciencia base: 70 s reales. Precio máximo que acepta un cliente: referencia × (0.95 a 1.30) × su tolerancia.

## 4. Calendario, clima y eventos

| Día | Lun | Mar | Mié | Jue | **Vie** | Sáb | Dom |
|---|---|---|---|---|---|---|---|
| Afluencia | ×0.9 | ×0.9 | ×1.0 | ×1.0 | **×1.3** | ×1.15 | ×1.05 |

| Clima | Probabilidad | Gente | Daño del pescado | Hielo se derrite |
|---|---|---|---|---|
| Soleado | 45 % | ×1.05 | ×1.3 | ×1.4 |
| Nublado | 35 % | ×1.0 | ×1.0 | ×1.0 |
| Lluvia | 20 % | ×0.6 | ×0.85 | ×0.8 |

| Evento | Probabilidad diaria | Efecto |
|---|---|---|
| Oferta del mayorista | 25 % (se anuncia el día antes) | Una especie −30 % |
| Escasez | 15 % (se anuncia el día antes) | Una especie +40 % |
| Inspector sanitario | 30 % | Pescado dañado: multa $6 y −0.25 de reputación. Todo bien: +0.1 |
| Ladrón | 20 % | Roba un pescado; si lo atrapa (E), lo recupera (+0.05 de reputación) |
| Bus de turistas | Según la zona (plaza 35 %) | Llegan 5 turistas con ganas de comprar |

## 5. Reputación (0 a 5)

| Acción | Cambio |
|---|---|
| Cliente muy contento | +0.03 |
| Cliente satisfecho | +0.01 |
| Aceptar un regateo | +0.02 |
| Cliente que se cansa de esperar | −0.10 |
| Vender pescado dañado | −0.30 |
| Precio muy caro (no compra) | −0.02 |

La afluencia va de ×0.5 (1 estrella) a ×2.0 (5 estrellas).

## 6. Resultados del simulador

Resultados completos en **[SIMULACION.md](SIMULACION.md)**, que se genera solo. Resumen (reputación 3.0, día nublado):

| Jugador | Barrio | Plaza |
|---|---|---|
| Rápido (4 s por pescado) | ≈ $32/día | ≈ $43/día |
| Normal (7 s) | ≈ $23/día | ≈ $28/día |
| Lento (10 s) | ≈ $17/día | ≈ $20/día (y pierde más clientes) |

**Conclusión de diseño**: el límite es el **tiempo de preparación**, no la cantidad de gente. Por eso las mejoras de herramientas de la Fase 4 (cuchillos y escamadores más rápidos) serán la forma natural de ganar más, sobre todo en la plaza.

## 7. Ritmo de progreso y precios propuestos para la Fase 4

Con un jugador normal (≈ $25/día, cada día = 10 minutos):

| Meta (GDD) | Tiempo objetivo | Día aprox. | Precio propuesto |
|---|---|---|---|
| Primera mejora (cuchillo de cocina) | ~20 min | día 2–3 | **$30** |
| Escamador de cepillo | ~40 min | día 4–5 | **$45** |
| Nevera portátil (hielo dura el doble) | ~1 h | día 6 | **$70** |
| Permiso de la plaza | ~40 min | día 4 (simulado) | $80 + reputación 3.5 (ya en el juego) |
| Triciclo con toldo (+capacidad) | ~1.5 h | día 9–10 | **$180** |
| Puesto fijo en la plaza | ~3 h | día 18 | **$400** |
| Primer local (Fase 5–6) | ~5–6 h | día 30–36 | **$900–1.200** |
| Casa (Fase 7) | ~10 h | día 60 | **$2.500** |

Estos precios se confirmarán en la Fase 4 con el simulador.

## 8. Cómo volver a medir
```bash
# Simulador rápido (segundos): escribe docs/balance/SIMULACION.md
godot --headless --path . res://tools/economy_report.tscn -- 150
# Robot en la escena real (más lento, prueba todo junto): <días> <segundos por pescado> <zona>
godot --headless --fixed-fps 60 --path . res://tests/bot_day.tscn -- 3 5 plaza
```
