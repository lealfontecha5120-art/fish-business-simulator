class_name GameBalance
extends Resource
## Todos los números de balance del juego en un solo lugar (data/balance.tres).
## Se pueden ajustar desde el Inspector de Godot sin tocar el código.

@export_group("Dinero")
@export var starting_money := 35.0
@export var ice_bag_price := 1.5
## Cuánto hielo (en %) agrega cada bolsa a la carretilla.
@export var ice_per_bag := 50.0
## Préstamo de un vecino si el jugador queda sin dinero ni pescado.
@export var rescue_loan := 20.0

@export_group("Tiempo")
@export var day_start_hour := 6
@export var day_end_hour := 14
## Segundos reales que dura una hora del juego (75 s → un día de 8 h dura 10 min).
@export var real_seconds_per_game_hour := 75.0

@export_group("Mayorista")
## Variación diaria del precio del mayorista (0.15 = ±15 %).
@export var wholesale_daily_variation := 0.15

@export_group("Carretilla")
## (La capacidad depende del vehículo: data/tools/vehicle_*.tres)
## Cuánto hielo se derrite por hora de juego, en %.
@export var ice_melt_per_hour := 6.0

@export_group("Frescura")
## Frescura que pierde el pescado por hora de juego sin hielo y con hielo.
@export var freshness_loss_per_hour := 6.0
@export var freshness_loss_per_hour_iced := 1.5
## Pérdida de frescura durante la noche con y sin hielo en la carretilla.
@export var overnight_loss := 40.0
@export var overnight_loss_iced := 15.0
@export var fresh_min := 80.0
@export var good_min := 50.0
@export var regular_min := 25.0

@export_group("Clientes")
## (La afluencia y el interés de cada zona están en data/zones/*.tres)
## Multiplicador de afluencia por hora del día (desde day_start_hour, una entrada por hora).
@export var hour_flow: Array[float] = [1.0, 1.2, 1.0, 0.8, 0.6, 0.7, 0.5, 0.4]
@export var max_queue := 3
## Segundos reales que un cliente espera antes de irse.
@export var customer_patience_seconds := 70.0
@export var customer_speed := 1.4
## Lo máximo que un cliente acepta pagar, como múltiplo del precio de referencia (rango aleatorio).
@export var price_tolerance_min := 0.95
@export var price_tolerance_max := 1.3
## Probabilidad de cada preparación: entero, limpio, postas, filete.
@export var prep_weights: Array[float] = [0.25, 0.4, 0.2, 0.15]
## Propina (como fracción del pago) cuando el cliente queda muy contento.
@export var tip_fraction := 0.1
## Paciencia que recupera un cliente de varios pescados con cada entrega (fracción).
@export var multi_order_patience_refill := 0.35

@export_group("Reputación")
@export var starting_reputation := 2.5
@export var rep_happy := 0.025
@export var rep_ok := 0.01
@export var rep_lost_customer := -0.1
@export var rep_bad_fish := -0.3
@export var rep_too_expensive := -0.02
@export var rep_haggle_accept := 0.02
## Ñapa (limones y cilantro de regalo) al regatear.
@export var rep_napa := 0.05

@export_group("Preparación (segundos manteniendo clic)")
@export var time_scale := 4.0
@export var time_gut := 3.0
@export var time_steaks := 3.0
@export var time_fillet := 5.0
@export var time_pack := 1.5

@export_group("Calendario y clima")
## Afluencia por día de la semana (lunes a domingo). El viernes se come pescado.
@export var weekday_flow: Array[float] = [0.9, 0.9, 1.0, 1.0, 1.3, 1.15, 1.05]
## Probabilidad de cada clima: soleado, nublado, lluvia.
@export var weather_weights: Array[float] = [0.45, 0.35, 0.2]
## Afluencia según el clima (soleado, nublado, lluvia).
@export var weather_flow: Array[float] = [1.05, 1.0, 0.6]
## Velocidad a la que se daña el pescado según el clima.
@export var weather_decay: Array[float] = [1.3, 1.0, 0.85]
## Velocidad a la que se derrite el hielo según el clima.
@export var weather_ice_melt: Array[float] = [1.4, 1.0, 0.8]

@export_group("Eventos")
## Oferta del mayorista: una especie más barata (se anuncia el día anterior).
@export var deal_chance := 0.25
@export var deal_discount := 0.3
## Escasez: una especie más cara en el mayorista (se anuncia el día anterior).
@export var shortage_chance := 0.15
@export var shortage_increase := 0.4
## Visita del inspector sanitario.
@export var inspection_chance := 0.3
@export var inspection_fine := 6.0
@export var rep_inspection_pass := 0.1
@export var rep_inspection_fail := -0.25
## Un ladrón intenta robar un pescado de la carretilla.
@export var thief_chance := 0.2
@export var thief_speed := 3.2
## Cuántos turistas llegan en un bus.
@export var tourist_bus_size := 5

@export_group("Ñapa")
## Paquete de limones para dar ñapa al regatear.
@export var lemon_pack_price := 1.0
@export var lemon_pack_size := 10
## Descuento pequeño que se da junto con la ñapa.
@export var napa_discount := 0.05
