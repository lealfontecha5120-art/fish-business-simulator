class_name GameBalance
extends Resource
## Todos los números de balance del juego en un solo lugar (data/balance.tres).
## Se pueden ajustar desde el Inspector de Godot sin tocar el código.

@export_group("Dinero")
@export var starting_money := 35.0
## Al viajar a otra región, el pescado de la carretilla se vende a esta fracción del precio del mayorista.
@export var travel_sellback := 0.5
## Dinero al abrir una escena directamente con F6 desde el editor (prueba rápida del equipo).
@export var quick_test_money := 5000.0
## Un local que se compró listo (o la casa) se vende a esta fracción de su precio.
@export var ready_resale_fraction := 0.9
## Días que dura la versión demo.
@export var demo_days := 7
## Reputación de la prueba rápida (alta, para poder probar empleados, zonas y restaurantes).
@export var quick_test_reputation := 4.5
@export var ice_bag_price := 1.5
## Cuánto hielo (en %) agrega cada bolsa a la carretilla.
@export var ice_per_bag := 50.0
## Préstamo de un vecino si el jugador queda sin dinero ni pescado.
@export var rescue_loan := 20.0
## Fase 18: la parte de la ganancia de cada día que se le devuelve al vecino en la noche, mientras se le deba.
@export var loan_repay_share := 0.5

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
## Fase 19 (P-01, D-331): paciencia extra por cada persona que ya está en la fila cuando el cliente llega (0,5 = un
## 50 % más por persona). Quien atiende rápido casi nunca tiene fila; a quien atiende despacio ya no se le van todos.
@export var patience_per_person_ahead := 0.5
@export var customer_speed := 1.4
## Lo máximo que un cliente acepta pagar, como múltiplo del precio de referencia (rango aleatorio).
## Con los precios de fábrica casi nadie dice "caro" (Fase 12, Paso 5: con 0,95 lo decía cerca de 1 de cada 5
## clientes del barrio sin que el jugador hubiera tocado los precios); solo algunos regateadores y pocos más.
@export var price_tolerance_min := 1.0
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
## Fase 19 (P-01): de −0,10 a −0,05. Con −0,10, quien perdía más de 1 de cada 6 clientes (a 8 s por pescado en la plaza)
## veía la reputación bajar sin parar; ahora baja solo si se pierde más del 25 al 30 %.
@export var rep_lost_customer := -0.05
## Fase 19 (P-01): de noche, una reputación bajo `rep_recovery_target` recupera esta parte de lo que le falta para
## llegar ahí (desde 0 sube 0,25; desde 2, 0,05; nunca pasa del objetivo). Así la novata no queda en el fondo.
@export var rep_recovery_target := 2.5
@export var rep_recovery_share := 0.1
@export var rep_bad_fish := -0.3
@export var rep_too_expensive := -0.02
## Fase 19 (P-01, D-332): en un día, solo los primeros de cada especie que dicen "¡qué caro!" bajan la reputación (0 = todos).
@export var rep_too_expensive_max_per_species := 3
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

@export_group("Energía y ánimo")
## Energía que se pierde por hora de trabajo (de 100).
@export var energy_drain_per_hour := 7.0
## Energía al despertar sin casa propia (cuarto alquilado) o sin cama.
@export var energy_rented_room := 75.0
## Por debajo de esta energía se trabaja más lento.
@export var energy_tired := 30.0
@export var tired_speed := 0.85
## Ánimo base sin casa, y cuánto suma cada punto de comodidad de la casa.
@export var mood_base := 40.0
@export var mood_per_comfort := 1.5
## Propinas según el ánimo (0 → mínimo, 100 → máximo).
@export var mood_tip_min := 0.9
@export var mood_tip_max := 1.15

@export_group("Pescadería propia")
## Qué tan interesada está la gente que entra al local.
@export var shop_interest := 0.85
## Más clientes por cada punto de atractivo (decoración).
@export var shop_attraction_per_point := 0.015
## Paciencia extra de los clientes dentro del local (están cómodos).
@export var shop_patience := 1.2
## Descuento del mayorista al pedir para la pescadería (precio de distribuidor).
@export var shop_wholesale_discount := 0.1
## En una pescadería establecida la gente acepta precios un poco más altos (+ un extra por decoración).
@export var shop_price_tolerance := 1.1
@export var shop_price_tolerance_per_decor := 0.004

@export_group("Influenciadora gastronómica (evento)")
## Probabilidad diaria de que llegue (desde esta reputación).
@export var influencer_chance := 0.15
@export var influencer_min_reputation := 3.0
## Buena reseña: sube la reputación y llega más gente el resto del día.
@export var influencer_rep_good := 0.3
@export var influencer_flow_bonus := 1.3
## Mala reseña (la hace esperar, pescado no fresco o muy caro).
@export var influencer_rep_bad := -0.3

@export_group("Pedido para un matrimonio (evento)")
## Probabilidad diaria (desde esta reputación). Los viernes y sábados es el doble.
@export var wedding_chance := 0.08
@export var wedding_min_reputation := 3.0
## No llega en los primeros días (la carretilla todavía es pequeña y se está aprendiendo). Fase 19 (D-336): del día 4
## al 8; con la paciencia según la fila (D-331) la reputación sube antes y el encargo caía en la primera hora.
@export var wedding_min_day := 8
## Al entregarlo todo: reputación extra. Si la organizadora se cansa de esperar: menos reputación.
@export var wedding_rep_bonus := 0.2
@export var wedding_rep_penalty := -0.15

@export_group("La competencia (evento)")
## Probabilidad diaria (desde este día de la partida).
@export var rival_chance := 0.07
@export var rival_min_day := 5
## Lo que aceptan pagar los clientes el resto del día (0.88 = 12 % menos).
@export var rival_price_factor := 0.88

@export_group("Higiene e inspección del local")
## Probabilidad de que escamar o eviscerar en el local deje una mancha en el piso.
@export var shop_mess_chance := 0.12
## Segundos para limpiar una mancha (con las herramientas básicas).
@export var shop_mess_clean_seconds := 1.5
## Probabilidad diaria de que el inspector visite la pescadería.
@export var shop_inspection_chance := 0.3
@export var shop_inspection_earliest_hour := 8.0
@export var shop_inspection_latest_hour := 12.5
## Segundos que se queda revisando.
@export var shop_inspection_seconds := 3.0
## Puntaje mínimo (de 100) para aprobar.
@export var shop_inspection_pass_score := 70
## Puntos que se pierden por cada mancha y por cada pescado dañado en el inventario.
@export var shop_inspection_mess_penalty := 8
@export var shop_inspection_bad_fish_penalty := 15
@export var shop_inspection_fine := 30.0
@export var rep_shop_inspection_pass := 0.15
@export var rep_shop_inspection_fail := -0.2

@export_group("Domicilios y restaurantes")
## Pedidos a domicilio por hora de juego (con reputación 3 y en hora normal).
@export var delivery_orders_per_hour := 0.6
## Pedidos pendientes como máximo al mismo tiempo.
@export var delivery_max_pending := 3
## Minutos de juego para completar un domicilio antes de que se cancele.
@export var delivery_deadline_minutes := 120.0
## Probabilidad de que un domicilio pida una especie que el local tiene en ese momento.
@export var delivery_in_stock_chance := 0.75
## Lo que se cobra por cada envío, aparte del pescado.
@export var delivery_fee := 2.5
## Un domicilio paga su precio por kilo, pero como máximo este múltiplo del precio de referencia.
@export var delivery_max_price_factor := 1.25
## Minutos de juego que tarda el domiciliario en volver.
@export var delivery_trip_minutes := 25.0
@export var rep_delivery_done := 0.03
@export var rep_delivery_expired := -0.08
## Pedidos de restaurantes: desde esta reputación, más grandes y mejor pagados.
@export var restaurant_min_reputation := 4.0
@export var restaurant_order_chance := 0.3
@export var restaurant_quantity_min := 3
@export var restaurant_quantity_max := 5
@export var restaurant_bonus := 0.15
@export var restaurant_deadline_minutes := 180.0
