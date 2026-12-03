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
| Pargo rojo (Fase 9) | 9.00 | 13.00 | 4.00 | 0.90 kg | ≈ $3.60 | rápido (×1.1) |
| Corvina (Fase 9) | 6.50 | 9.50 | 3.00 | 1.20 kg | ≈ $3.60 | normal (×1.0) |

El pargo rojo y la corvina casi no se piden en el barrio (×0.15 y ×0.3), pero sí en Girón y sobre todo en Floridablanca (×2.2 y ×1.6). Así el comienzo no cambia y las zonas avanzadas rinden más. En el simulador, un jugador normal pasa de $44 a unos $56 por día en Floridablanca.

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

## 7. Herramientas y mejoras (Fase 4)

Se compran en la **ferretería** (barrio y plaza). Archivos: `data/tools/*.tres`.

| Categoría | Nivel 2 | Nivel 3 | Nivel 4 |
|---|---|---|---|
| Cuchillo (eviscerar, postas, filete) | Cocina, **$30**: ×1.4 | Fileteador, **$90** (rep. 3.0): ×1.8 | Profesional, **$220** (rep. 3.5): ×2.4 |
| Escamador | Cepillo, **$45**: ×1.6 | Eléctrico, **$160** (rep. 3.0): ×2.8 | — |
| Balanza | Digital, **$60**: precios +5 %, empacar ×1.25 | Con etiquetas, **$180** (rep. 3.5): precios +8 %, empacar ×1.6 | — |
| Conservación | Nevera portátil, **$70**: hielo −50 %, daño con hielo −20 % | Vitrina, **$300** (rep. 4.0): hielo −75 %, daño con hielo −50 % | — |
| Uniforme | Delantal y guantes, **$35**: paciencia +10 %, inspector ×2 | Completo, **$120** (rep. 3.5): paciencia +20 %, propinas +25 % | — |
| Vehículo | Triciclo, **$180**: 20 pescados, sombra −15 % de daño | Puesto fijo, **$400** (rep. 4.0 + permiso de plaza): 30 pescados, +15 % de gente, **solo en la plaza** | — |

**Ñapa**: paquete de 10 limones por $1. Al regatear, **R** da ñapa: cobra el precio menos 5 % (en vez de 15 %), el cliente siempre acepta y la reputación sube +0.05.

## 8. Ritmo de progreso (simulado)

Jugador normal (7 s por pescado) que compra mejoras en orden y guarda $30 de reserva. Detalle completo en [SIMULACION.md](SIMULACION.md).

| Meta | Objetivo (GDD) | Simulado |
|---|---|---|
| Primera mejora (cuchillo de cocina) | ~20 min | día 2–3 (20–30 min) ✅ |
| Escamador de cepillo | ~40 min | día 4 (40 min) ✅ |
| Permiso de la plaza | ~1 h | día 7–11 (70–110 min) ✅ |
| Triciclo | ~1.5 h | día 17 (~3 h); antes si se prioriza ⚠️ |
| Juego de cuchillos profesional | — | día ~35 (~6 h) |
| Ganancia diaria | — | de ≈ $20–25 al inicio a ≈ $60–80 con buenas herramientas |

Las metas siguientes (local propio ~$900–1.200 y casa ~$2.500) se ajustarán en las Fases 5 a 7.

## 9. Renovación de locales (Fase 5)

Archivo: `data/locals/local_esperanza.tres`.

| Tarea | Cantidad | Material c/u | Tiempo c/u (sin mejoras) | Pago al terminar la tarea |
|---|---|---|---|---|
| Basura | 20 | — | instantáneo | $10 |
| Manchas | 30 | — | 6 s | $20 |
| Baldosas | 12 | $3 | 6 s | $10 |
| Grietas | 8 | $2 | 7 s | $10 |
| Vidrios | 4 | $8 | 8 s | $10 |
| Tubería | 1 | $15 | minijuego | $10 |
| Electricidad | 1 | $20 | minijuego | $10 |
| Pintar paredes | 9 | $4 | 14 s | $20 |
| **Total** | **85** | **$155** | **≈ 8 min de clic + caminar ≈ 12–20 min** | **$100** |

Precio $400 (Fase 12, Paso 5; antes $450; requiere reputación 3.0) · valor renovado $950 · ganancia si se vende ≈ $495.

Herramientas de renovación: limpieza ×1.6 ($40) y ×2.8 ($150, rep. 3.0); construcción ×1.5 ($60) y ×2.2 ($180, rep. 3.5). La construcción también agranda la zona verde del minijuego.

## 10. Muebles y locales (Fase 6)

Archivos: `data/furniture/*.tres` y `data/locals/*.tres`.

**Pescadería mínima** (nevera $150 + vitrina pequeña $180 + mesa de acero $110 + caja $90; el local de La Esperanza ya trae lavaplatos) = **$530** (Fase 12, Paso 5: la vitrina pequeña bajó de $240 a $180; se esperaba casi una hora solo por ella). El local de la plaza no trae lavaplatos: su pescadería mínima suma el lavaplatos industrial ($100; antes $140) = **$630**. Con decoración y un piso nuevo, unos $750–900.

| Local | Estado | Precio | Requisitos | Tamaño | Valor |
|---|---|---|---|---|---|
| La Esperanza (barrio) | abandonado | $400 (antes $450) | reputación 3.0 | 80 m² | $950 renovado |
| Plaza de mercado | listo | $400 (antes $1.100; Fase 12, Paso 5) | reputación 3.5 + permiso de la plaza + La Esperanza renovada | 48 m² | $360 de venta (90 % del precio, por estar listo) |

Ritmo esperado: el local de La Esperanza entre los días 12 y 18, renovado en 1 o 2 días y amoblado lo mínimo unos 5 a 8 días después. El de la plaza es la segunda pescadería de la misión "Pescadería en la plaza": se compra después de Floridablanca y se abre unos 3 o 4 días después. Su premio es de $40 (antes $350): comprarlo y venderlo enseguida no debe dejar ganancia (D-072); con $350 dejaba $310. Lo que se quitó pasó a "Clientes exigentes" (abrir Floridablanca, de $150 a $280) y a "Clientela grande" (1.600 clientes, de $100 a $300), que se cumplen justo antes y durante el amoblado, para que la segunda pescadería abra a la misma altura de la partida. Con la casa pasa lo mismo: su misión paga $120 (antes $150; $1.200 − $1.080 de venta).

## 11. Pescadería abierta, casa, energía y ánimo (Fase 7)

Archivos: `data/balance.tres` (grupos "Energía y ánimo" y "Pescadería propia"), `data/locals/*.tres` y `data/furniture/*.tres`.

**Pescadería abierta**
| Número | Valor | Efecto |
|---|---|---|
| Interés base de los transeúntes | 0.85 | Parte de los que pasan por la zona que entran al local |
| Atractivo por punto de decoración | +1.5 % | Más decoración = más clientes |
| Paciencia en el local | × 1.2 | Esperan más que en la calle |
| Descuento de distribuidor (teléfono) | 10 % | El pescado cuesta menos que en el camión |
| Tolerancia de precio en el local | × 1.1, +0.4 % por punto de decoración | Aceptan precios algo más altos |
| Servicios (luz y agua) | $4 por día abierto | Costo fijo del local |
| Capacidad | 6 por vitrina, 8 por nevera | Inventario máximo |

El robot abrió la pescadería de La Esperanza (mínima, sin decoración) 2 días: 21 y 28 clientes atendidos y $20–39 de ganancia por día, con las herramientas del inicio. Con herramientas y decoración debería superar a la carretilla. **Falta la opinión del equipo** sobre si se siente mejor.

**Casa**: "Casa en La Esperanza", $1.200 (Fase 12, Paso 5; antes $2.000), reputación 4.0. Muebles de casa:

| Mueble | Precio | Descanso | Comodidad |
|---|---|---|---|
| Cama sencilla | $120 | 1 | 2 |
| Cama doble | $280 | 2 | 5 |
| Sofá | $160 | — | 5 |
| Televisor | $220 | — | 6 |
| Comedor | $130 | — | 3 |
| Biblioteca | $80 | — | 3 |
| Estufa | $180 | — | 2 |
| Nevera de casa | $200 | — | 2 |
| Mesón de cocina | $110 | — | 2 |

La decoración (plantas, lámparas, pisos) también suma comodidad.

**Energía y ánimo**
| Número | Valor |
|---|---|
| Gasto de energía | 7 % por hora de juego (un día de 6:00 a 14:00 gasta 56 %) |
| Despertar sin casa (cuarto alquilado) | 75 % → cansado hacia las 12:30 |
| Despertar con cama propia | 100 % → nunca se cansa en un día normal |
| Cansado | menos de 30 %: trabaja al 85 % de velocidad y camina un 10 % más lento |
| Ánimo | 40 + 1.5 por punto de comodidad (máximo 100) |
| Propinas según el ánimo | × 0.90 (ánimo 0) a × 1.15 (ánimo 100); con 40 queda igual |

**Prueba rápida** (`quick_test_money`): $5.000 al abrir una escena con F6 desde el editor.

## 12. Zonas nuevas, empleados, domicilios e higiene (Fase 8)

**Zonas** (`data/zones/*.tres`):

| Zona | Región | Personas/hora | Nivel de precios | Costo diario | Permiso |
|---|---|---|---|---|---|
| Girón | Colombia | 15 (fin de semana ×1.6, bus de turistas 50 %) | 1.08 | $6 | reputación 4.0 + $250 |
| Floridablanca | Colombia | 22 (clientes exigentes) | 1.18 | $9 | reputación 4.5 + $300 (antes $600) |
| Noruega (puerto de Bergvik) | Noruega | 20 | 1.0 (frío: el pescado se daña al 55 %) | $20 | reputación 4.8 + $1.300 (antes $3.000; $1.800 en la primera versión del Paso 5, que dejaba de 75 a 86 minutos solo ahorrando) |

**Especies de Noruega** (`data/species/`):

| Especie | Compra $/kg | Referencia $/kg | Peso |
|---|---|---|---|
| Salmón | 9.0 | 14.0 | 1.0–1.8 kg |
| Bacalao | 6.0 | 10.0 | 0.8–1.5 kg |
| Caballa | 3.5 | 6.0 | 0.3–0.5 kg |

Simulador (jugador normal, reputación 3, sin mejoras), ganancia por día: barrio $24, plaza $29, Girón $30, Floridablanca $44, Noruega $98. El robot en Noruega con reputación 5 y mejoras: $190–725 por día.

**Empleados** (`data/employees/*.tres`):

| Empleado | Sueldo por día abierto | Al contratar | Reputación |
|---|---|---|---|
| Ayudante de mostrador (velocidad 70 % del jugador) | $14 | $30 | 3.5 |
| Domiciliario con moto | $10 | $120 | 4.0 |
| Aseador (limpia al 60 % de la velocidad del jugador: 2,5 s por mancha más lo que camina) | $8 | $25 | 3.0 |

Por qué el aseador cuesta $8: un día con mucho trabajo deja unas 8 manchas. El inspector llega el 30 % de los días y con 4 manchas ya se reprueba (multa de $30 y −0,2 de reputación). En promedio el aseador se paga solo en la multa evitada y además le ahorra tiempo al jugador.

**Domicilios**:
- Pedidos: 0.6 por hora con reputación 3, más con más reputación. Como máximo 3 pendientes; el 75 % pide algo que hay en el local.
- Tiempo: 120 minutos de juego.
- Pago: precio por kilo del jugador con tope del 125 % del de referencia, más $2,50 de envío.
- Reputación: +0.03 al entregar, −0.08 si se cancela.
- **Restaurantes** (desde reputación 4): 30 % de los pedidos, 3 a 5 pescados, +15 % de pago, 180 minutos.

El robot con ayudante y domiciliario (reputación 4–5) ganó $87–304 por día, contra $74–186 sin empleados.

**Higiene e inspección**:
- Manchas: 12 % de probabilidad por cada escamado o eviscerado en el local; 1,5 s para limpiar cada una.
- Inspector: 30 % de los días, entre las 8:00 y las 12:30. Puntaje: 100 − 8 por mancha − 15 por pescado dañado; aprueba con 70.
- Aprobar: reputación +0.15. Reprobar: multa de $30 y reputación −0.2.

**Misiones**: 28 (Fase 12, Paso 5; antes 17), con premios de $15 a $500 (total $3.500; antes $2.190). Ninguna misión que pide comprar algo listo paga más de lo que se pierde al venderlo enseguida (lo revisa una prueba). **Logros**: 16 (los tres nuevos: siete días seguidos con ganancia, un día de $300 y 30 pescados en la Feria).

**Prueba rápida (F6)**: $5.000 y reputación 4.5.

## 13. Demo y prueba rápida (Fase 9)
- **Demo**: `demo_days` = 7 días. Solo barrio, plaza y local de La Esperanza.
- **Prueba rápida (F6)**: $5.000 y reputación 4.5; no guarda la partida ni desbloquea logros.

## 14. Duración de la partida completa (simulada)
Tabla completa en [PARTIDA_COMPLETA.md](PARTIDA_COMPLETA.md) (`tools/campaign_report.tscn`, 20 partidas de un jugador normal que primero ahorra para el local y los muebles).

| Meta | Horas de juego (mediana) |
|---|---|
| Permiso de la plaza | 2,2 h |
| Compra el local | 6,0 h |
| Abre la pescadería | 8,6 h |
| Compra la casa | 15,9 h |
| Llega a Noruega | 22,9 h |

- Con las temporadas (Semana Santa y Feria), la partida completa queda en unas 23 h, un poco por debajo de la meta de la hoja de ruta (25–30 h). Sin temporadas eran 24 h.
- **La casa llega más tarde** que las ~10 h previstas en la Fase 7. Pero el simulador es pesimista con la pescadería: el robot jugando de verdad ganó $87–304 por día con empleados.
- Fase 12, Paso 5: se midió la partida completa con el robot en las escenas de verdad y se ajustaron los precios y las misiones para que no haya tramos largos sin novedad: ver la sección 18 y [RITMO.md](RITMO.md).

## 15. Temporadas y fiestas
| Temporada | Región | Cuándo | Duración | Gente | Pagan | Mayorista | Especies |
|---|---|---|---|---|---|---|---|
| Semana Santa | Colombia | día 36, y cada 42 días | 7 días | ×1.6 | ×1.1 | ×1.15 | bocachico ×1.6, bagre ×1.3 |
| Feria de Bucaramanga | Colombia | día 15, y cada 42 días | 3 días | ×1.25 | ×1.05 | igual | buses de turistas ×2.5 |
| Temporada del bacalao | Noruega | día 8, y cada 42 días | 7 días | ×1.15 | igual | bacalao ×0.7 | bacalao ×1.8 |
| Quincena (Fase 12, Paso 6) | Colombia | día 14, y cada 15 días | 1 día | ×1.25 | ×1.05 | igual | igual |

**Cómo cambian el juego** (Fase 12, Paso 6; `customer_weights`, `event_chances` y `quantity_bonus` de cada temporada):

| Temporada | Quién llega | Eventos | Pedidos |
|---|---|---|---|
| Semana Santa | Mercado de la semana ×3, señora del sancocho ×2,5, turistas ×0,7 | Matrimonios ×0,3 (casi no hay bodas) | Cada cliente pide un pescado más, menos el regateador (así sigue regateando y pidiendo la ñapa) y la influenciadora (prueba uno); si no alcanza para el de más, lleva lo que pensaba llevar |
| Feria de Bucaramanga | Turistas ×2 | Ladrones ×2, influenciadora ×1,5 | igual |
| Temporada del bacalao | Restauranteros ×2, chefs ×1,5 | igual | igual |
| Quincena | Mercado de la semana ×1,5 | igual | igual |

Si dos temporadas caen el mismo día, gana la de mayor prioridad: las fiestas (10) antes que la quincena (0).

**Clientes nuevos** (`data/customers/`, Fase 12, Paso 6):

| Cliente | Qué pide | Paciencia | Paga | Propina | Dónde llega más |
|---|---|---|---|---|---|
| Señora del sancocho | Postas de bocachico, bagre o cachama; 1 o 2 | ×1,5 | ×1,0 | ×1,3 | Barrio y plaza |
| Chef de restaurante | Filetes de pargo o corvina, muy frescos (calidad buena o mejor) | ×0,8 | ×1,25 | ×1,2 | Floridablanca y Noruega |
| Mercado de la semana | 2 o 3 enteros o limpios del mismo | ×1,4 | ×0,95 | ×0,9 | Plaza |

El simulador de la partida completa las tiene en cuenta (más gente y precios algo más altos esos días): adelantan la partida cerca de 1 h.

## 16. Eventos de la Fase 10
- **Pedido para un matrimonio**: 8 % de los días desde reputación 2,5 (16 % los viernes y sábados). Encarga 4–6 pescados iguales (limpios o en postas), con 3,2 veces la paciencia normal y 25 % más de tolerancia al precio. Al entregarlo: reputación +0,2. Si se va: −0,15.
- **La competencia**: 7 % de los días desde el día 5. Lo que aceptan pagar los clientes ese día baja al 88 %.

## 17. Cómo volver a medir
```bash
# Simulador rápido (segundos): escribe docs/balance/SIMULACION.md
godot --headless --path . res://tools/economy_report.tscn -- 150
# Robot en la escena real (más lento, prueba todo junto): <días> <segundos por pescado> <zona o "tienda">
godot --headless --fixed-fps 60 --path . res://tests/bot_day.tscn -- 3 5 plaza
godot --headless --fixed-fps 60 --path . res://tests/bot_day.tscn -- 2 5 tienda
```

## 18. Ritmo de la partida con el robot (Fase 12, Paso 5)
El robot de la partida completa (`tests/bot_campaign.tscn`) juega día por día en las escenas de verdad y sigue las misiones como un jugador nuevo. Con él se midió cuánto tarda cada etapa y cada cuánto pasa algo nuevo (misión, logro, herramienta, empleado, mueble, zona, lugar, evento o temporada), antes y después de ajustar los números. Resultados, curvas y lo que se cambió: [RITMO.md](RITMO.md).
