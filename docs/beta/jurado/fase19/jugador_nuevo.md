# Jurado de la Fase 19: el jugador nuevo

> **Revisión simulada, hecha por un agente.** Nadie de carne y hueso jugó. Lo que leí: los registros de robots con
> perfil que juegan en las escenas de verdad (`f19_hora`, `f19_hora2`, `f19_v3`, `f19_antes`), el código
> (`world/customer_spawner.gd`, `autoload/game_state.gd`, `ui/day_summary.gd`, `ui/hud.gd`, `ui/how_to_play.gd`,
> `tests/bot_campaign.gd`, `tests/bot_day.gd`, `tests/perfiles.gd`), los datos (`data/missions`, `data/customers`,
> `data/locals`, `data/furniture`) y los textos nuevos de `translations/textos.csv`, leídos en español y en inglés como
> los leería alguien que nunca jugó. No hice ningún cambio. El segundo acto de la novata (`f19_v3/novata_acto2.md`)
> todavía estaba corriendo (iba en el día 72); aquí solo lo nombro.

## 1. En pocas palabras

- **La primera hora mejoró y ya está bien.** Algo nuevo cada 10 minutos más o menos, la reputación ya no se hunde y
  los clientes difíciles llegan de a uno.
- **Las primeras 8 a 9 horas del primer acto ya no son un pozo.** Antes de la fase, la novata tenía reputación 0 y $13
  al día 120. Ahora llega a 5 estrellas el día 25 y saca la plaza el día 26.
- **Lo que no se arregló es la plata.** La jugadora lenta casi no gana: en la plaza, del día 72 al 120, gana en promedio
  −$0,06 por día. Pasa 9 horas y media sin nada nuevo y nunca llega al local. El registro exagera parte del problema (lo
  explico abajo), pero no lo inventa.

## 2. Cómo se vive el primer acto, jugando despacio

### La primera hora (días 1 a 7)

**Qué muestran los registros** (`f19_hora/novata.md`, a 12 s por pescado):
- 11 novedades en 80 minutos: la primera venta al minuto, la primera misión a los 17 min, el ladrón y la inspección el
  día 2, el "mercado de la semana" el día 3, el regateador y la ñapa el día 4 y el cliente exigente el día 6. El tramo
  más largo sin nada nuevo es el último, de 23 min.
- La reputación sube de 2,7 a 4,1 en 7 días y se pierde 1 cliente por día. Antes de la fase
  (`f19_antes/novata_acto1.md`) eran 69 atascos en 120 días y la reputación terminaba en 0.
- Los avisos salen en buen orden y se leen sin esfuerzo: primero la primera venta ("Así es el trabajo: compre, prepare
  y entregue"), después el cliente que buscaba otro pescado, cómo leer la barra de arriba, el cliente que se cansó ("Atienda
  en orden y, cuando no haya nadie, adelante trabajo") y el cliente al que le pareció caro.
- Con D-336, el matrimonio ya no cae en la primera hora: en `f19_hora2/simuladores.md` no aparece, y el día 5 que antes
  fue un desastre (1 atendido y 6 perdidos) ahora deja 25 atendidos y 0 perdidos.

**Qué entiende un jugador nuevo**: qué hacer en el día (comprar, preparar, entregar), que la fila importa y que el precio
importa. Que el regateador llegue el día 4 y no el día 1 ayuda mucho: el aviso de regatear aparece cuando ya sabe
vender.

**Qué lo confunde** (lo que muestran los registros):
- **El primer día termina con pérdida.** En el resumen de la novata dice "Ganancia del día: −$15,29" (v3) o "−$7,29"
  (hora), y en el del impaciente, "−$19,87". Eso pasa aunque no se le fue ningún cliente y acaba de ver "¡Siga así!". El
  pescado que quedó en la carretilla sale contado, pero sin su valor. Al de simuladores el primer día le da +$67, porque
  vende todo.
- En 120 días, la novata termina con pérdida 54 días (45 %). Quien juega despacio ve números en rojo un día sí y otro
  no, y nadie le dice por qué.

### De la hora 1 a la 9 (días 8 a 50, más o menos)

**Qué muestran los registros** (`f19_v3/novata_acto1.md`):
- El turista llega el día 9 y el restaurantero el 10. La influenciadora y el matrimonio llegan el día 13, después la
  quincena y la feria. La escalera de misiones (150 pescados, 200 clientes, 250 kg, 500 pescados, 400 kg) cae a las
  2:36, 4:20, 6:02, 8:32 y 9:13.
- Los tramos sin nada nuevo son de 31 a 68 minutos (seis pasan de 30 min). No cumple la meta de 30 min, pero se siente
  mucho mejor que los 204 y 158 minutos de antes.
- La primera mejora llega el día 23 (4:23 h), la plaza el día 26 (4:57 h) y "Cinco estrellas" el día 25. **Para una
  jugadora lenta, llegar a 5 estrellas es algo nuevo y alcanzable.** Bien hecho.

**Supuesto (no lo muestra el registro)**: una persona compraría la primera mejora mucho antes. Después de "Primeras
ventas", la misión que guía es "Mejores herramientas: compre una mejora en la ferretería" ($30), y el día 3 la novata
ya tenía $77 en `f19_hora`. El robot no la compra porque su perfil guarda el doble de la plata de siempre
(`reserva ×2.0`, es decir, $80, más la plata para la próxima meta). El tramo de 68 minutos antes del día 23 se debe
sobre todo al robot.

### De la hora 9 en adelante (días 50 a 120): donde se aburriría

**Qué muestran los registros**:
- La plata llega a unos $300 el día 47 y después se queda entre $360 y $440 desde el día 70 hasta el 120.
- La última misión de la escalera (600 kg) se cumple el día 71, a las 13:33 h. **Desde ahí, 567 minutos (9 h 27 min)
  sin nada nuevo** hasta el final de la prueba. El robot solo ve llegar otra vez las mismas temporadas.
- Ganancia por día (`novata_acto1_robot.json`): +$5,50 en el barrio, +$5,95 del día 27 al 71 (con los premios de las
  misiones, y la de Semana Santa da $150) y **−$0,06 del día 72 al 120**. Sin los premios, el puesto en la plaza no
  deja ganancia: vende unos $65 al día y gasta unos $65. La curva de la plata se aplana justo cuando se acaba la
  escalera: lo que hacía avanzar eran los premios, no el negocio.
- En 120 días compró una sola mejora (el cuchillo) y nunca compró el local ($300, pide reputación 3, y ella tuvo 3,5 a
  5 todo el tiempo).

**Cuánto de esto es del robot** (lo vi en el código de las pruebas, no es un supuesto):
- La novata **bota el pescado entero** en 1 de cada 5 cortes (`tests/bot_day.gd`: "bota ese y saca otro"). En el
  juego no existe el "corte mal hecho": es la manera de imitar errores, y cuesta unos $10 por día en pescado.
- Cada mañana pone 1 de cada 5 precios a 0,6 o a 1,6 veces lo normal, y no los corrige aunque lea el aviso (D-332, (c)).
- Para comprar el local, el robot pide $300 + $80 de reserva + $120 = $500 (`tests/bot_campaign.gd`). El resumen
  marcaba "$420" como la próxima meta, y ella nunca pasó de $439. **Una persona lo habría comprado el día 47 con
  $300**, y la renovación le habría traído cosas nuevas (tareas pagadas de $10 a $20, la misión del local de $60 y la de
  renovar de $120).

**Supuesto**: aun así, después de renovar hacen falta unos $500 en muebles para abrir la pescadería (nevera $150,
vitrina pequeña $180, caja $90 y la mesa). Si una persona lenta y sin desperdicio gana unos $10 a $15 por día, son de 35
a 50 días más, de 6 a 9 horas, sin metas intermedias. La pausa larga no desaparece: llega después y dura menos. A esa
velocidad, el segundo acto queda a más de 20 horas. El registro del segundo acto arranca de una partida preparada en el
día 56, no de la de la novata.

**Para comparar**: el jugador de simuladores (6 s por pescado) tiene $341 a la hora y 15 minutos y podría comprar el
local en la primera hora. La novata, en el mejor caso, a las 8,5 h. Si se juega a la mitad de la velocidad, el mismo
paso tarda 7 veces más.

## 3. Problemas

### Alta

**A-1. El negocio en la calle no deja plata a quien va lento; sin los premios de las misiones, el primer acto se para.**
- *Lo que muestran los registros*: del día 72 al 120, la ganancia promedio es −$0,06 por día, con 24 días de 49 en
  pérdida. La plata queda plana entre $360 y $440 por 50 días. El tramo sin nada nuevo es de 567 min, el más largo de la
  prueba (antes de la fase era de 664). La plata se aplana el mismo día en que se acaba la escalera de misiones (día 71).
- *Lo que supongo*: con una persona el tramo sería más corto (no bota 1 de cada 5 pescados y compraría el local con
  $300), pero los ~$500 de muebles con $10 a $15 por día dejan otra pausa de 6 a 9 horas. La meta de la fase (ningún
  tramo de más de 30 min) no se cumple en el primer acto. Lo que falta no son más misiones: es que vender en la plaza
  deje ganancia a 12 s por pescado. Por ejemplo, que el margen no dependa tanto de la velocidad, que se vea cuánto se
  perdió en pescado sin vender o un paso intermedio más barato hacia la pescadería. Esto es para el jurado de economía:
  no propongo números.

### Media

**M-1. El registro del robot exagera el problema y no deja ver lo que viviría una persona.**
- *Lo que muestran el código y los registros*: la novata bota el pescado en el 20 % de los cortes, cosa que en el juego
  no pasa, y para comprar el local pide $500 cuando el local cuesta $300. Además no compra la primera mejora ($30) hasta
  el día 23, aunque la misión que guía se la pide desde el día 2 y tiene la plata.
- *Por qué importa*: las cuentas de la fase (los 567 min y la "novata que nunca llega al local") mezclan el juego con
  las reglas del robot. Antes de ajustar más la economía, convendría una vuelta con una novata que compre "como lee el
  resumen" (la misión que guía, apenas le alcanza) y que corte despacio en vez de botar pescado.

**M-2. El resumen no explica los días en pérdida.**
- *Registros*: el día 1 termina con pérdida para la novata (−$15,29 y −$7,29) y para el impaciente (−$19,87). En 120
  días, la novata termina 54 en rojo.
- *Supuesto*: alguien nuevo lee "Ganancia del día: −$15" después de "¡Siga así!" y cree que lo está haciendo mal,
  cuando lo que pasó es que compró pescado que sigue en la carretilla. Una línea como "el pescado que quedó vale unos
  $X" o "hoy compró más de lo que vendió" lo diría.

**M-3. Varias de las "novedades" con que se mide el ritmo no las ve el jugador.**
- *Código*: los nombres de los tipos de cliente (`CTYPE_*`) no se muestran en ninguna parte del juego. Solo los usa el
  registro de los robots. D-333 cuenta "Cliente nuevo: Turista" o "Mercado de la semana" como algo nuevo, pero el
  jugador solo ve a alguien de otro color o con sombrero. El regateador, el restaurantero (pide varios pescados) y el
  exigente (rechaza el pescado que no está fresco) sí se notan, por lo que hacen.
- *Por qué importa*: de las 42 novedades de la v3, 9 son "Cliente nuevo". En la primera hora, los tramos medidos se ven
  más cortos de lo que se sienten. **Supuesto**: un aviso chico la primera vez que llega cada tipo ("Llegó un turista:
  da buenas propinas y pide filete") haría que D-333 se notara de verdad y, además, enseñaría.

**M-4. El impaciente se quedó un día entero sin plata y sin vender** (`f19_hora2/impaciente.md`).
- *Registros*: el día 5 termina con $0,16, el día 6 atiende a 0 y pierde a 8, y el préstamo del vecino llega recién esa
  noche. En `f19_hora` (antes de D-336) también terminó la primera hora con $0,08.
- *Supuesto*: el préstamo solo llega si no queda **ningún** pescado que se pueda vender (`_check_rescue_loan`). Con un
  pescado que nadie pide en la carretilla y $0, el día se pierde entero. No es de esta fase, y el perfil compra
  herramientas sin guardar casi nada, pero es justo lo que haría alguien impaciente en su primera hora.

### Baja

- **B-1. El aviso de precio caro dice "lo normal", pero la pizarra dice "Precio del barrio"**, y no dice dónde se
  cambia: el aviso viejo sí decía "baje un poco el precio en la pizarra", y en la pescadería se cambia en el teléfono. Un
  jugador nuevo no une "lo normal" con la columna de la pizarra. El texto en sí se entiende bien en los dos idiomas.
- **B-2. El aviso de precio caro puede salir aunque se cobre el precio de siempre.** *Supuesto, visto en el código*: el
  aviso sale con el tercer "¡qué caro!" de una especie sin mirar si el precio está por encima del normal, y algunos
  clientes aguantan menos (multiplicador de 0,92, días de precios bajos). Diría "usted cobra $6/kg; lo normal es $6/kg.
  Si lo baja, vende más", lo que suena raro. El registro no lo puede mostrar, porque solo anota los avisos importantes.
- **B-3. Muchas metas de contar lo mismo.** "Cien pescados" (logro), "Ciento cincuenta pescados", "Clientela fija"
  (250 pescados), "Doscientos clientes", "Cara conocida" (400 clientes), "Quinientos pescados"… En la lista de misiones
  se ven como relleno. Se cumplen solas y no tapan la misión que guía (D-334 lo cuida bien), así que molestan poco.
- **B-4. El aviso de precio no aparece en el registro del robot** (va por `notify`, no por `notify_important`). Con
  los registros no se puede saber si una persona lo alcanza a ver en medio del trabajo. En el código dura lo que tarda
  en leerse, unos 10 s, así que *supongo* que sí.

## 4. La nota

| | Fase 18 (jurado anterior) | Ahora |
|---|---|---|
| Entiende qué hacer en la primera hora | 4,5 | **4,5** (los clientes de a uno y el matrimonio el día 8 ayudan; el día 1 en rojo confunde) |
| Ganas de seguir, jugando despacio, en el primer acto | 3 | **3** (de la hora 1 a la 9 mejoró mucho; después, 9 horas iguales sin plata) |

**Nota a la experiencia de un jugador nuevo en el primer acto: 3,5 de 5.**

Esta fase arregló de verdad la reputación. Una persona lenta ya no se hunde y hasta llega a 5 estrellas, y la primera
hora está bien. La nota no sube más porque, para quien juega despacio, vender en la calle sigue sin dejar plata, y
el primer acto vuelve a quedarse quieto cuando se acaban las misiones de la escalera. Una parte de eso es del robot (M-1),
y lo que dé una novata que compre como lee el resumen dirá si esto es una Alta de verdad o una Media.
