# Registro de decisiones

Cada decisión tiene número, fecha, estado y motivo. Si se cambia una decisión, no se borra: se marca como **Reemplazada** y se crea una nueva.

| ID | Fecha | Decisión | Estado | Motivo |
|---|---|---|---|---|
| D-001 | 2026-12-01 | Motor **Godot 4** | Aprobada | Gratuito, sin regalías, sus escenas y scripts son texto (Claude puede escribirlos y verificarlos), ligero para equipos modestos |
| D-002 | 2026-12-01 | Lenguaje **GDScript** (no C#) | Aprobada | No requiere .NET, exporta más fácil, es más simple de leer para el equipo y es más rápido de iterar |
| D-003 | 2026-12-01 | Versión exacta de Godot: **4.7.2 estable** (estándar, no .NET). Todo el equipo usa la misma | Aprobada | Era la última estable al iniciar la Fase 1. Mezclar versiones rompe el proyecto |
| D-004 | 2026-12-01 | Plataforma: **PC Windows en Steam**. Móvil fuera de alcance | Aprobada | Decisión del equipo |
| D-005 | 2026-12-01 | Título: **Fish Business Simulator** | Aprobada (verificar disponibilidad en Steam) | Decisión del equipo |
| D-006 | 2026-12-01 | Estilo visual en la línea de *Supermarket Simulator*, con assets propios o CC0 | Aprobada | Decisión del equipo. Se inspira, no se copia |
| D-007 | 2026-12-01 | Renderizador: **Forward+ con presets de calidad**. Si la GTX 1050 no alcanza los 60 FPS en Bajo, se evalúa el renderizador **Mobile**, y el **Compatibility** (OpenGL 3.3) como respaldo para GPU AMD antiguas | Aprobada (se valida en la Fase 1) | Godot 4 no usa DirectX 11: usa Vulkan, DirectX 12 u OpenGL. La GTX 1050 soporta Vulkan. La R9 270X tiene soporte limitado, así que debe probarse. En la página de Steam se pondrá "Vulkan / DirectX 12" en lugar de "DirectX 11" |
| D-008 | 2026-12-01 | Ambientación inicial: **Área Metropolitana de Bucaramanga** (Santander, Colombia), con barrios y personajes ficticios | Aprobada | Decisión del equipo |
| D-009 | 2026-12-01 | Primera zona internacional (fin de juego): **Noruega** | Aprobada | Decisión del equipo |
| D-010 | 2026-12-01 | Modelo: **pago único**, sin microtransacciones ni moneda premium | Aprobada | En Steam los jugadores de simuladores rechazan las microtransacciones. Reemplaza la idea de "Perlas" |
| D-011 | 2026-12-01 | Moneda del juego: **dólar (US$)** | Aprobada | Decisión del equipo. Números simples y universales para el público de Steam; sirve igual en Colombia y Noruega |
| D-012 | 2026-12-01 | Idiomas al lanzamiento: **español e inglés** | Aprobada | El inglés multiplica el público en Steam |
| D-013 | 2026-12-01 | Datos de balance (precios, especies, zonas, herramientas) en **Resources de Godot (.tres)**, no dentro del código | Aprobada | Se pueden editar sin programar |
| D-014 | 2026-12-01 | Flujo de Git: rama `main` estable; cada fase en una rama propia; el equipo prueba y aprueba antes de unir | Aprobada | Así `main` siempre funciona |
| D-016 | 2026-12-01 | Los controles se registran desde código (`autoload/settings.gd`), no en la configuración del proyecto | Aprobada | Facilita la futura reasignación de teclas desde el menú de opciones |
| D-017 | 2026-12-01 | La interfaz de la Fase 1 se construye desde código con un estilo común (`ui/ui_style.gd`) | Aprobada | Es más rápida de iterar; en la fase de arte se rehará con escenas y un tema definitivo |
| D-018 | 2026-12-01 | Un día de juego (6:00–14:00) dura **10 minutos reales** (75 s por hora) | Aprobada (se ajusta tras la prueba de diversión) | Coincide con la prueba de diversión de 10 minutos; se cambia en `data/balance.tres` |
| D-019 | 2026-12-01 | Lo comprado al mayorista llega **directo a la carretilla** | Aprobada | Evita cargar 12 pescados uno por uno; el viaje al camión sigue costando tiempo |
| D-020 | 2026-12-01 | El cliente paga **precio por kilo × peso del pescado entero**; limpiar y cortar no se cobra aparte | Aprobada | Así funciona en las pescaderías de Colombia; la preparación cuesta tiempo, no dinero |
| D-021 | 2026-12-01 | Todos los números de balance viven en `data/balance.tres` y `data/species/*.tres` | Aprobada | Se ajustan desde el Inspector de Godot sin programar |
| D-022 | 2026-12-01 | Cada zona es una **escena propia** (`world/zones/`) con un script común (`WorkSite`) y sus datos en `data/zones/` | Aprobada | Agregar zonas nuevas (Girón, Noruega) es crear la escena y su .tres |
| D-023 | 2026-12-01 | El contenido de la carretilla se guarda como **datos** en `GameState` entre días | Aprobada | Permite cambiar de zona y es la base para guardar partida (Fase 4) |
| D-024 | 2026-12-01 | El día 1 es **lunes**; el viernes tiene más demanda (tradición de comer pescado) | Aprobada | Da ritmo semanal y decisiones de compra |
| D-025 | 2026-12-01 | Plaza de mercado: **reputación 3.5 + $80** de permiso y $5 diarios | Aprobada (ajustable) | El simulador la desbloquea hacia el día 4 (~40 min) |
| D-026 | 2026-12-01 | El límite de ganancia es el **tiempo de preparación**: las mejoras de la Fase 4 apuntarán a hacerlo más rápido | Aprobada | Lo mostró el simulador (más gente no sirve si no se alcanza a atender) |
| D-027 | 2026-12-01 | Las mejoras son **niveles por categoría** (cuchillo, escamador, balanza, conservación, uniforme, vehículo), un `.tres` por nivel en `data/tools/` | Aprobada | Agregar o ajustar mejoras no requiere programar |
| D-028 | 2026-12-01 | **Ñapa** al regatear (idea del equipo): limones de regalo + 5 % de descuento | Aprobada | Tradición colombiana; decisión más interesante que solo sí o no |
| D-029 | 2026-12-01 | La partida se **guarda automáticamente al dormir**, en JSON (`user://partida.json`), con número de versión | Aprobada | Simple y seguro; si se sale a mitad del día, se repite ese día |
| D-030 | 2026-12-01 | El **puesto fijo** solo funciona en la plaza; en el barrio se usa el triciclo | Aprobada | Es un puesto físico en la plaza de mercado (GDD etapa 3) |
| D-031 | 2026-12-01 | El ciclo del día vive en una base común (`DaySite`): zonas de venta (`WorkSite`) y locales en renovación (`RenovationSite`) | Aprobada | Cualquier escena nueva (local, casa) hereda el día, el resumen y el guardado |
| D-032 | 2026-12-01 | Renovar es una **actividad del día** (en vez de vender), elegida en "Planear mañana" | Aprobada | Crea la decisión "vender hoy o invertir en el local" |
| D-033 | 2026-12-01 | Cada local es un `.tres` en `data/locals/` con conteos, costos, pagos y tiempos por tarea; una prueba verifica que la escena coincida | Aprobada | Evita que el diseño y la escena se desincronicen |
| D-034 | 2026-12-01 | Se cobra el material **al terminar** cada objeto (no al empezar) | Aprobada | Si el día termina a mitad de un trabajo, no se pierde dinero |
| D-035 | 2026-12-01 | Local renovado: **quedárselo** (para la pescadería, Fases 6–7) o **venderlo** (estilo House Flipper) | Aprobada | Dos caminos de progreso |
| D-036 | 2026-12-01 | Mapa de la ciudad como menú (Tab), con lotes de `data/locals/` y zonas futuras bloqueadas | Aprobada | Equivalente al mapa de mundos de Los Sims 4 |
| D-037 | 2026-12-01 | Modo construir con **rejilla de 0.5 m** y rotación de 90°; el reloj se detiene mientras se construye | Aprobada | Simple, preciso y sin presión de tiempo (como en Los Sims) |
| D-038 | 2026-12-01 | Muebles en `data/furniture/*.tres` con funciones (nevera, vitrina, preparación, caja, lavaplatos) y puntos de atractivo | Aprobada | La Fase 7 usará estas funciones para abrir la pescadería |
| D-039 | 2026-12-01 | Vender un mueble devuelve el **80 %**; moverlo es gratis | Aprobada | Permite experimentar sin castigo grande |
| D-040 | 2026-12-01 | Los menús se pueden apilar: cerrar uno no quita la pausa si queda otro abierto | Aprobada | Corrige el mapa abierto desde el resumen |
| D-041 | 2026-12-01 | El día tiene un **modo de actividad**: calle, renovar, pescadería abierta o casa. Se elige al dormir ("Abrir", "Amoblar", "Renovar", "Ir a casa") | Aprobada | Una sola escena por local sirve para renovar, amoblar y atender |
| D-042 | 2026-12-01 | Los clientes del local caminan por una **rejilla de 0.5 m alineada con la del modo construir** (`AStarGrid2D`); los muebles son obstáculos | Aprobada | Lo que se ve al construir es exactamente por donde pueden pasar; si se tapa la caja, la pista lo avisa |
| D-043 | 2026-12-01 | El inventario de la pescadería reutiliza la carretilla (`ShopStock` hereda de `FishCart`): 6 pescados por vitrina y 8 por nevera, siempre refrigerados | Aprobada | Reutiliza pedidos, frescura y guardado ya probados |
| D-044 | 2026-12-01 | El mayorista se llama por **teléfono** desde el local y da **10 % de descuento** (precio de distribuidor). En el local, los clientes toleran precios un poco más altos y tienen más paciencia | Aprobada (ajustable) | Sin estas ventajas, el local no rendía más que la carretilla |
| D-045 | 2026-12-01 | **Energía y ánimo** simples: la energía baja al trabajar y cansado se trabaja más lento; el ánimo depende de la comodidad de la casa y sube las propinas | Aprobada (ajustable tras la prueba) | Le da sentido a comprar y decorar la casa sin volverse un juego de supervivencia |
| D-046 | 2026-12-01 | La casa es un "local" de tipo `home` (`data/locals/casa_esperanza.tres`) con su propio catálogo de muebles (dormitorio, sala, cocina) | Aprobada | Reutiliza la compra en el mapa, el modo construir y el guardado |
| D-047 | 2026-12-01 | **Prueba rápida**: una escena abierta con F6 desde el editor da $5.000 de prueba y no guarda | Aprobada | El equipo puede probar partes avanzadas sin jugar horas y sin dañar su partida real. Nunca pasa en el juego exportado |
| D-048 | 2026-12-01 | Las **inspecciones del local** pasan a la Fase 8 y el **arte definitivo** a la Fase 9 | Aprobada | La Fase 7 se centró en que la pescadería funcione; el arte depende de los packs CC0 que elija el equipo |
| D-049 | 2026-12-01 | Cada zona y cada especie tienen una **región** ("colombia" o "norway"). El mayorista, los precios y los clientes usan solo las especies de la región; al viajar entre regiones, el pescado de la carretilla se vende a mitad de precio | Aprobada | Noruega se siente distinta (salmón, bacalao, caballa) sin duplicar sistemas |
| D-050 | 2026-12-01 | Noruega se juega por ahora con la carretilla en el puerto; tener pescadería allá queda para después | Aprobada | Mantiene la fase manejable; Noruega ya funciona como premio del final |
| D-051 | 2026-12-01 | Empleados como datos (`data/employees/`): ayudante (atiende solo, más lento) y domiciliario (habilita domicilios). Sueldo solo los días de pescadería abierta | Aprobada (ajustable) | Delegar es la progresión natural del dueño de un negocio, sin castigar los días en la calle |
| D-052 | 2026-12-01 | El ayudante no toma el pedido que el jugador ya está preparando, y los regateos los decide siempre el jugador | Aprobada | El jugador sigue al mando; evita que los dos preparen lo mismo |
| D-053 | 2026-12-01 | Domicilios en una **canasta**: se prepara en la tabla y se deja ahí. Pagan el precio del jugador con un tope (125 % del precio de referencia) más el envío. Restaurantes desde reputación 4 | Aprobada (ajustable) | Evita abusar con precios altos; los restaurantes son la "distribuidora" en pequeño |
| D-054 | 2026-12-01 | La tabla de cortar prepara para **cualquier pedido abierto** (fila completa y domicilios), empezando por el de la caja | Aprobada | Antes solo servía para el cliente de la caja y los domicilios no se podían empacar |
| D-055 | 2026-12-01 | Higiene: preparar en el local deja manchas que se limpian con clic sostenido; el inspector puntúa manchas y pescado dañado (aprueba con 70/100) | Aprobada (ajustable) | Trae la limpieza estilo House Flipper al día a día de la pescadería |
| D-056 | 2026-12-01 | **Misiones** (por partida, con premio) y **logros** (de la computadora, con su nombre para Steam) como datos en `data/missions/` y `data/achievements/` | Aprobada | Guían al jugador y quedan listos para conectar con Steam en la Fase 9 |
| D-057 | 2026-12-01 | La prueba rápida (F6) también da reputación 4.5 y no desbloquea logros | Aprobada | Para probar lo avanzado sin que los logros de prueba cuenten |
| D-058 | 2026-12-01 | Sonido y música **originales**, generados con un script (`tools/audio/generar_sonidos.py`) en formato OGG | Aprobada | Sin problemas de licencia; se ajustan cambiando números y volviendo a generar |
| D-059 | 2026-12-01 | Autoload `Audio` con canales Música y Efectos; los botones suenan solos; música y ambiente según el lugar | Aprobada | Un solo lugar para todo el sonido; volumen en Opciones |
| D-060 | 2026-12-01 | Arte hecho con figuras dentro del proyecto (personas que caminan, pescadero, pescados con forma) y **modelos 3D opcionales** por datos (`model_scene`) | Aprobada | Desde aquí no se pudieron descargar packs; así el equipo puede agregar packs CC0 sin programar |
| D-061 | 2026-12-01 | Accesibilidad: tamaño de la interfaz, trabajar con un clic (sin mantener) y reasignar teclas (teclado y ratón; el mando fijo) | Aprobada | Pedido común en Steam y necesario para jugadores con dificultades motoras |
| D-062 | 2026-12-01 | Steam por medio de **GodotSteam** opcional (`SteamService`): sin App ID o sin el complemento, el juego funciona igual | Aprobada | Se puede desarrollar y probar sin Steam; la integración se activa con un número |
| D-063 | 2026-12-01 | **Demo** con la característica de exportación `demo`: 7 días, barrio, plaza y local de La Esperanza | Aprobada (ajustable) | Para el Steam Next Fest; muestra el ciclo completo sin regalar el juego |
| D-064 | 2026-12-01 | Si no hay Vulkan ni DirectX 12, el juego cambia solo a OpenGL 3.3 | Aprobada | Cubre tarjetas como la R9 270X del requisito mínimo |
| D-065 | 2026-12-01 | Pantalla de **Créditos** con la licencia de Godot y sus componentes | Aprobada | La licencia MIT lo exige en el juego publicado |
| D-066 | 2026-12-01 | Rendimiento: los bloques fijos de cada zona se unen al cargar en mallas por trozos de 24 m (con el color en los vértices); personas de 5 piezas y pescados de 1 | Aprobada | En la plaza llena bajan las llamadas de dibujo de ~1.070 a 356; el procesador del requisito mínimo es lo que más limita |
| D-067 | 2026-12-01 | La ayuda en pantalla se arma con las teclas actuales del jugador | Aprobada | Si cambia teclas, la ayuda no queda desactualizada |
| D-068 | 2026-12-01 | Al guardar, la partida anterior queda como copia de respaldo (`.bak`); si la principal está dañada se carga la copia | Aprobada | Un corte de luz mientras guarda no hace perder la partida |
| D-069 | 2026-12-01 | "Continuar" abre el lugar del día guardado (zona, local, pescadería o casa) | Aprobada | Antes siempre abría la calle y se perdía el plan elegido al dormir |
| D-070 | 2026-12-01 | Modo foto: F10 oculta la interfaz y F12 guarda capturas en `capturas/` | Aprobada | Para las capturas y el tráiler de la tienda |
| D-071 | 2026-12-01 | Modo construir con mando: el mueble va al centro de la pantalla; la cruceta elige mueble y categoría; A, B, X, Y, LB/RB y Start. Los pisos solo con ratón | Aprobada | Para jugar en Steam Deck o con mando sin ratón; los pisos se cobran al elegirlos y la cruceta los compraría sin querer |
| D-072 | 2026-12-01 | Un local comprado listo (y la casa) se vende al 90 % de su precio; los renovados, a su valor de renovado | Aprobada (ajustable) | Evita ganar dinero comprando y vendiendo sin hacer nada |
| D-073 | 2026-12-01 | El pescado de las neveras de la pescadería pierde cada noche lo mismo que la carretilla con hielo | Aprobada (ajustable) | Antes no se dañaba nunca, aunque pasaran semanas |
| D-074 | 2026-12-01 | No se puede vender una nevera o vitrina si su pescado no cabe en las demás | Aprobada | Antes el pescado quedaba en el piso o se perdía |
| D-075 | 2026-12-01 | **Temporadas y fiestas** como datos (`data/seasons/`): Semana Santa, Feria de Bucaramanga y la temporada del bacalao en Noruega, cada 42 días | Aprobada (ajustable) | Dan variedad y momentos para planear (ahorrar, comprar pescado), con sabor colombiano |
| D-076 | 2026-12-01 | Evento de la influenciadora gastronómica (desde reputación 3): buena reseña = +reputación y +30 % de gente ese día; mala = −reputación | Aprobada (ajustable) | Un momento de tensión que premia atender rápido con pescado fresco |
| D-015 | 2026-12-01 | Assets gratuitos: solo **CC0** o licencias que permitan uso comercial. Todo se registra en `CREDITOS.md` | Aprobada | Para evitar problemas legales en Steam |
