class_name PlantBalance
extends Resource
## Números de la planta del segundo acto (Fase 13). Todos provisionales: se miden con el robot y el simulador
## (tools/plant_sim.gd, docs/balance/TYCOON.md). Ver docs/fases/FASE_13.md, secciones 3.2, 3.7, 3.8 y 3.9.

@export_group("La finca y la pescadería")
## Precio de la finca (comprarla es mudarse a Noruega).
@export var finca_price := 2000.0
## La remesa de cada pescadería: esta parte del promedio de lo que ganó en sus últimos días abiertos.
@export var remittance_share := 0.5
@export var remittance_days := 7

@export_group("Las etapas de la empresa (Fase 14)")
## Precio de cada etapa: 1 = el galpón (viene con la finca), 2 = la nave, 3 = la planta con muelle, 4 = el complejo,
## 5 = la flota y la acuicultura y 6 = la exportadora (Fase 15).
## Fase 19 (P-12): la flota de $6 M a $4 M y la exportadora de $15 M a $9 M (cada una cuesta cerca de un día de ganancia
## cuando se llega; antes había casi 5 horas con una sola cosa nueva entre la línea 8 y la exportadora).
## Fase 24 (D-430, aspecto 4b): la flota de $4 M a $2,5 M y la exportadora de $9 M a $5 M.
@export var stage_prices: PackedFloat32Array = [0.0, 20000.0, 120000.0, 600000.0, 2500000.0, 5000000.0]

@export_group("La banda")
## Bandejas que caben en fila antes de cada estación.
@export var tray_queue := 4
## Segundos de trabajo a mano por estación (mantener pulsado), sin herramientas.
@export var manual_seconds := 2.5
## El mayorista deja una bandeja en la recepción cada tantos segundos mientras haya lugar.
@export var supply_seconds := 1.5
## Lo que suma a la caja un acierto en el minijuego de la máquina.
@export var machine_bonus := 0.1
## Frescura que pierde por segundo una bandeja en la banda y una caja en el cuarto frío.
@export var band_decay_per_second := 0.08
@export var cold_decay_per_second := 0.01
## Desde esta frescura la caja paga completo; con menos, baja hasta `min_value_factor` (frescura 0).
@export var full_value_freshness := 80.0
@export var min_value_factor := 0.5

@export_group("Mejoras")
## Por nivel: +25 % de valor, +0,5× de velocidad, +2 cajas de cuarto frío.
@export var value_step := 0.25
@export var speed_step := 0.5
@export var max_speed := 5.0
@export var cold_base := 10
@export var cold_step := 2
@export var cold_max := 30
## Precio del nivel 1 en cajas de la línea y cuánto crece por nivel.
@export var value_boxes := 2.0
@export var value_growth := 1.45
@export var operators_boxes := 3.0
@export var operators_growth := 1.9
@export var machine_boxes := 3.0
@export var machine_growth := 1.9
@export var cold_boxes := 4.0
@export var cold_growth := 1.6
## Camiones por hora (para toda la planta): precio en cajas de la línea 1.
@export var trucks_boxes := 5.0
@export var trucks_growth := 1.8

@export_group("Operarios")
## Contratar: cajas de su línea; cada operario más de la misma línea cuesta ×hire_growth.
@export var hire_boxes := 5.0
@export var hire_growth := 1.5
## Sueldo por día, en cajas de su línea.
@export var wage_boxes := 1.0

@export_group("El camión")
## Segundos que tarda en volver a 1× y cuántas cajas se lleva por viaje.
@export var truck_trip_seconds := 40.0
@export var truck_capacity := 12
## Segundos para cargar cada caja y para salir después de la última.
@export var truck_load_seconds := 0.35
@export var truck_wait_seconds := 2.5

@export_group("La empresa grande (Fase 14)")
## Grados del pescado (desde la nave): de primera y ejemplar trofeo, y lo que multiplican la caja.
@export var grade_prime_chance := 0.06
@export var grade_trophy_chance := 0.012
@export var grade_prime_mult := 2.0
@export var grade_trophy_mult := 5.0
## La subasta del puerto (desde la nave): cada día cada línea paga hasta ± esta parte.
@export var market_spread := 0.12
## El surtidor con su montacargas (desde la nave): contratarlo, su sueldo, cuántas cajas más lleva el camión y cada
## mejora del montacargas.
@export var forklift_hire := 3000.0
@export var forklift_wage := 100.0
@export var forklift_capacity := 6
@export var forklift_capacity_step := 3
@export var forklift_level_cost := 1500.0
@export var forklift_growth := 1.7
@export var forklift_max := 10
## El jefe de planta (desde el complejo): contratarlo, su sueldo, cuánto más rápidos van los operarios y la parte de
## la ganancia de un día que se deja en sus manos.
@export var manager_hire := 60000.0
@export var manager_wage := 600.0
@export var manager_mult := 1.5
@export var delegate_share := 0.6
## La marca (desde la planta con muelle): +5 % al precio por nivel.
@export var brand_step := 0.05
@export var brand_base := 5000.0
@export var brand_growth := 2.2
@export var brand_max := 10
## El laboratorio (desde el complejo): tres investigaciones de tres niveles.
@export var research_base := 50000.0
@export var research_growth := 3.0
@export var research_max := 3
## Frío: la frescura baja esta parte menos por nivel y el cuarto frío lleva esta cantidad de cajas más.
@export var cold_decay_cut := 0.3
@export var cold_research_capacity := 4
## Empaque: +10 % al valor por nivel. Automatización: +0,25× a operarios y máquinas por nivel.
@export var packing_step := 0.1
@export var automation_step := 0.25
## Pedidos (desde la planta con muelle): el del supermercado o el restaurante y el del restaurante con estrella.
@export var contract_boxes := 30
@export var contract_mult := 1.25
@export var star_boxes := 10
@export var star_mult := 3.0
@export var star_min_fresh := 90.0
## La inspección (desde la planta con muelle): la probabilidad de que venga un día, la frescura promedio para
## pasarla y los días del sello de calidad (+10 % al precio).
@export var inspection_chance := 0.15
@export var inspection_fresh := 85.0
@export var seal_days := 7
@export var seal_bonus := 0.1
## Cada casilla nueva de la libreta paga esta parte del promedio de ventas de un día (con un mínimo).
@export var notebook_share := 0.05
@export var notebook_min := 20.0

@export_group("La mayor empresa de Noruega (Fase 15)")
## La flota (desde la etapa 5): cada barco propio suma esta parte al valor de las cajas de las líneas de pesca (las
## que no son de cría), en las primeras `boat_quota` cajas del día de cada línea (la cuota, blanda: lo que pasa se
## vende al precio de siempre). Hasta `boat_max` barcos; cada uno cuesta más que el anterior.
@export var boat_base := 1500000.0
@export var boat_growth := 1.8
@export var boat_max := 4
@export var boat_bonus := 0.15
@export var boat_quota := 400
## Las jaulas del fiordo (desde la etapa 5): cada una suma esta parte al valor de las líneas de cría (trucha y
## salmón), y con al menos una la subasta nunca les baja el precio.
@export var cage_base := 500000.0
@export var cage_growth := 1.6
@export var cage_max := 4
@export var cage_bonus := 0.25
## La exportadora (etapa 6): cada ruta lleva hasta `route_capacity` cajas por día de su línea (más
## `ship_capacity` por cada barco de carga de más) y las paga más caras. Fase 19 (jurado de economía, B1; D-340): las
## rutas suben ×1,25 ($4 M, $5 M y $6,25 M; antes ×1,5: $4 M, $6 M y $9 M). La novata simulada pasaba 77 y 133 minutos
## juntando para la segunda y la tercera, que el final pide.
## Fase 24 (D-430): desde $1,5 M ($1,5 M, $1,9 M y $2,3 M): el jugador de simuladores pasaba 71 minutos juntando.
@export var route_base := 1500000.0
@export var route_growth := 1.25
@export var route_capacity := 200
@export var ship_base := 2000000.0
@export var ship_growth := 1.7
@export var ship_capacity := 100
@export var ship_max := 5
## Socios (vender la empresa, desde el complejo): socios = raíz de (ganancia total de la empresa ÷ este número), cada
## uno +2 % al precio de las cajas; la primera venta da socios de regalo. Al vender se empieza de nuevo en la finca con
## esta plata.
@export var partner_divisor := 63000.0
@export var partner_bonus := 0.02
@export var partner_first_gift := 2
@export var restart_money := 2500.0
## El final: "La mayor empresa de pescado de Noruega" con la exportadora y un día de esta ganancia.
## Fase 24 (D-430): $4 M (antes $7,5 M): con la flota, la exportadora y las rutas más baratas, el final llega hacia el día
## 61 de la finca y no el 73 (tools/plant_report.tscn), para que el jugador de simuladores termine en menos de 20 horas.
@export var final_day_profit := 4000000.0

@export_group("Misiones del segundo acto")
## El premio es esta parte del promedio de ganancia de los últimos días de la empresa, con un mínimo.
@export var mission_reward_share := 0.5
@export var mission_reward_days := 3
@export var mission_reward_min := 60.0
