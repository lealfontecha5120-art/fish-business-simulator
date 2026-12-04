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
## Precio de cada etapa: 1 = el galpón (viene con la finca), 2 = la nave, 3 = la planta con muelle, 4 = el complejo.
@export var stage_prices: PackedFloat32Array = [0.0, 6000.0, 30000.0, 150000.0]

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

@export_group("Misiones del segundo acto")
## El premio es esta parte del promedio de ganancia de los últimos días de la empresa, con un mínimo.
@export var mission_reward_share := 0.5
@export var mission_reward_days := 3
@export var mission_reward_min := 60.0
