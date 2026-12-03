# Ritmo de la partida (Fase 12, Pasos 5 y 11)

Qué se pidió: que siempre haya una meta cercana y algo nuevo cada 15 a 30 minutos, que ningún tramo pase de
45 minutos sin novedad y que el dinero tenga en qué gastarse en cada etapa, ajustando solo valores en `data/`.

## Cómo se midió

El robot de la partida completa (`tests/bot_campaign.tscn`) juega en las escenas de verdad, día por día, desde
la carretilla del día 1 hasta que no quedan misiones. Atiende como `tests/bot_day.gd` (4 s por pescado) y cada
noche sigue la lista de misiones en orden, como un jugador que la consulta:

- guarda la plata para lo que pide la próxima misión (el permiso de una zona, un local, la casa) y con lo que
  sobra compra la mejora más barata de la ferretería; si la misión pide mejoras, las compra;
- contrata a quien la misión necesita (por ejemplo, al domiciliario para los domicilios);
- renueva el local, lo amuebla con lo mínimo y abre la pescadería; cuando la misión pide la pescadería de la
  plaza, la compra, la amuebla y trabaja allá (tiene más gente);
- el día siguiente de abrir una zona va a conocerla; para la misión del salmón trabaja en Noruega;
- siempre guarda la plata del pescado de mañana.

No mira el resumen de la noche, que además de la misión propone como "próxima meta" la mejora más barata que
alcanza, ni el objetivo de arriba a la derecha, que dice qué hacer en ese momento del día. Una persona que sigue
el resumen compra antes las mejoras y puede tardar un poco más en las compras grandes.

El tiempo de juego es lo que dura cada día a velocidad normal más 45 s en el resumen y los menús (unos 10,6
minutos por día). **Novedad** es lo que le pasa por primera vez a un jugador nuevo: una misión o un logro
cumplidos, una herramienta, un empleado, el primer mueble de cada clase, una zona, un lugar o un evento nuevos,
y cada temporada (Semana Santa y Feria). Los logros cuentan como en un computador nuevo (el robot empieza sin
los de otras partidas). Se cuenta de dos maneras:

- **Todas las novedades**, como las anota el robot.
- **Solo lo nuevo** (la cuenta estricta que pidió la revisión): solo lo que se ve o se compra por primera vez.
  No cuenta las metas de contar que agregó este paso (Clientela fija, Cara conocida, Buena atención, Domicilios a toda hora,
  Clientela grande, Pescadería con historia y Conocido en toda la ciudad), ni los logros, ni una temporada que
  vuelve; y un lugar nuevo cuenta al llegar (el robot lo anota al terminar ese día).

En las dos, lo que pasa en el mismo minuto (comprar la casa suma la misión, un logro y la cama) es un solo
**momento**.

El "antes" son los datos del comienzo del paso, con el mismo robot (el informe del Paso 0 usaba un robot que no
contrataba ni compraba mejoras mientras ahorraba, y no es comparable). Antes y después usan la misma semilla
(12), pero dos corridas con la misma semilla no salen idénticas: el robot no tarda siempre lo mismo y desde el
día 1 llegan otros clientes. La revisión repitió el "antes" y compró la casa el día 56 (aquí, el 52), con tramos
de 64 y 216 minutos (aquí, 54 y 173). Esa diferencia es mucho menor que la que hay entre antes y después; por
eso el "después" se repitió con las semillas 7 y 3 (otros clientes, clima, eventos y noticias del mercado).

## Resultado

**Contando todas las novedades, ningún tramo pasa de 45 minutos** con ninguna de las tres semillas (el más
largo, de 32 a 43 minutos), hay un momento con algo nuevo cada 10 u 11 minutos (antes, cada 25) y la mitad de
las veces pasan menos de 10 minutos. Antes había cuatro tramos largos: 54 minutos antes del local y casi tres
horas sin nada antes de la casa, de Floridablanca y de Noruega. Siempre hay una meta cercana: el resumen de la
noche dice qué pide la próxima misión, cuánto cuesta y su premio (por ejemplo, "Misión: Compre el permiso de
exportación para vender en Noruega ($1300.00) · premio $500.00").

**Contando solo lo nuevo** (sin las metas de contar, los logros ni las temporadas que vuelven) hay algo nuevo
cada 15 o 16 minutos (antes, cada 34; y antes había tramos de 173 y 376 minutos), pero quedan de uno a tres
ahorros de 48 a 64 minutos por semilla: en la plaza mientras se junta para el local (54 y 64 minutos con dos
semillas), entre Girón y Semana Santa mientras se junta para la casa (48 y 59) y antes de Noruega (54 con dos
semillas). En cada uno cae al menos una meta de contar con su aviso y su premio ("Clientela fija" en la plaza,
"Buena atención" antes de la casa y, antes de Noruega, "Domicilios a toda hora", "Conocido en toda la ciudad"
o "Pescadería con historia"), y el resumen dice cuánto cuesta la compra que sigue. Ver los límites, abajo.

La plata no se queda corta (ningún día cierra con menos de $20) y no se acumula sin uso antes de Noruega: lo
más que se juntó fue de $1.452 a $1.600, la noche en que alcanzó para el permiso (antes, $3.050).

| | Antes | Después | Después (semilla 7) | Después (semilla 3) |
|---|---|---|---|---|
| Días jugados | 98 | 58 | 59 | 61 |
| Horas de juego | 17:25 | 10:16 | 10:25 | 10:48 |
| Novedades | 69 | 88 | 91 | 89 |
| Momentos con novedad (uno cada) | 41 (25 min) | 60 (10 min) | 58 (11 min) | 58 (11 min) |
| La mitad de las veces, en menos de | 9 min | 10 min | 10 min | 10 min |
| Tramo más largo sin novedad | 194 min | 35 min | 43 min | 32 min |
| Tramos de más de 45 min | 4 (54, 173, 172, 194) | 0 (ninguno) | 0 (ninguno) | 0 (ninguno) |
| Solo lo nuevo: momentos (uno cada) | 31 (34 min) | 41 (15 min) | 38 (16 min) | 40 (16 min) |
| Solo lo nuevo: tramo más largo | 376 min | 59 min | 54 min | 64 min |
| Solo lo nuevo: tramos de más de 45 min | 4 (54, 173, 64, 376) | 2 (54, 59) | 1 (54) | 3 (64, 48, 54) |
| Días con menos de $20 al cerrar | 0 | 0 | 0 | 0 |
| Plata más alta guardada | $3050 | $1452 | $1525 | $1600 |
| Permiso de la plaza | 0:43 (día 4) | 0:22 (día 2) | 0:43 (día 4) | 0:32 (día 3) |
| Compra del local | 2:31 (día 14) | 1:47 (día 10) | 2:20 (día 13) | 2:09 (día 12) |
| Pescadería abierta | 4:09 (día 24) | 3:06 (día 18) | 3:26 (día 20) | 3:17 (día 19) |
| Casa propia | 9:10 (día 52) | 6:30 (día 37) | 6:29 (día 37) | 6:30 (día 37) |
| Noruega | 17:03 (día 96) | 9:54 (día 56) | 9:42 (día 55) | 9:54 (día 56) |

"Antes" se jugó hasta el día 98 porque las compras grandes tardaban más; "después" llega a Noruega en unas 10
horas (antes, 17). El robot sigue jugando hasta cumplir el salmón y las metas de contar que faltan.

![Dinero a lo largo de la partida](dinero.png)

![Novedades a lo largo de la partida](novedades.png)

Detalle día por día y la lista de novedades: [ritmo_antes.md](ritmo_antes.md), [ritmo_despues.md](ritmo_despues.md),
[ritmo_despues_semilla7.md](ritmo_despues_semilla7.md) y [ritmo_despues_semilla3.md](ritmo_despues_semilla3.md).

## Qué se cambió (solo en `data/` y los textos de las misiones)

La idea: siempre hay una compra cercana en la lista de misiones (un empleado, mejoras, una zona, la casa, la
segunda pescadería, Noruega), y casi todas llevan a algo nuevo que ya existía en el juego. Las metas de contar
(clientes atendidos, domicilios, días en la pescadería) van al final de la lista, después de Noruega y de "Rey del
salmón" (vender en Noruega, que va justo después del permiso para que el resumen diga qué hacer allá): se cumplen
solas por el camino (el juego revisa todas las misiones, no solo la próxima, y avisa con su premio) y no tapan
ninguna compra en el resumen de la noche. Sus metas están puestas para que caigan en medio de los ahorros más
largos (amoblar la primera pescadería, la casa, amoblar la segunda y el permiso de Noruega). En la primera versión del paso iban
antes de Noruega, y mientras se ahorraba para el permiso el resumen mostraba "Clientela grande (1.200/1.800)"
en vez de Noruega. La única que va antes es "Clientela fija": cae en la plaza, un día o dos antes de que
alcance para el local. "Local impecable" (3 inspecciones aprobadas), que ya existía, también pasó al final:
depende de cuándo llega el inspector y, antes de la casa, tapaba la compra siguiente durante semanas.

**Misiones** (`data/missions/`; las nuevas, en negrita; el premio entre paréntesis):

| # | Misión | Qué pide | Antes |
|---|---|---|---|
| 1–5 | Primeras ventas, Buena fama, Mejores herramientas, Con ñapa, A la plaza | igual | igual |
| 6 | **Clientela fija** ($40) | Vender 250 pescados (cae en la plaza, a mitad del ahorro para el local) | — |
| 7–9 | Su propio local, Como nuevo, Pescadería abierta | igual; renovar paga $120 | renovar pagaba $80 |
| 10 | Primer empleado | igual | igual |
| 11 | **Manos extra** ($60) | Tener 2 empleados (el ayudante sube mucho la ganancia) | — |
| 12 | Domicilios al día | 4 domicilios | 10 (con 6, esperar las entregas tomó hasta 48 minutos) |
| 13 | **Equipo profesional** ($80) | 9 mejoras de la ferretería | — |
| 14 | Turismo en Girón | El permiso de Girón ($250) | iba después de la casa |
| 16 | Hogar, dulce hogar ($120) | La casa ($1.200) | la casa costaba $2.000 y el premio era $150 |
| 17 | Clientes exigentes ($280) | El permiso de Floridablanca ($300) | costaba $600 y el premio era $150 |
| 18 | **Pescadería en la plaza** ($40) | Comprar el local de la plaza ($400, listo para amoblar; pide tener arreglado el de La Esperanza) | el local existía ($1.100) y nada lo pedía |
| 19 | **Lo mejor de la ferretería** ($120) | 14 mejoras | — |
| 20 | Rumbo a Noruega ($500) | El permiso de exportación ($1.300) | costaba $3.000 |
| 21 | Rey del salmón ($500) | Vender 50 kg en Noruega (igual; ahora va justo después del permiso: el resumen de esa noche dice qué hacer allá) | iba después de las metas de contar, y la noche en que se compraba Noruega el resumen mostraba una de ellas (revisión 2) |
| 22 | **Buena atención** ($80) | Que el ayudante de mostrador venda 250 pescados (con 300, una semilla pasó 47 minutos entre llegar a Girón y esta misión) | — |
| 23 | **Domicilios a toda hora** ($100) | 100 domicilios | — |
| 24 | **Cara conocida** ($50) | 400 clientes atendidos (cae mientras se amobla la primera pescadería; va antes de las otras de clientes para que la lista se lea en orden) | — |
| 25 | **Clientela grande** ($300) | 1600 clientes atendidos (suele caer justo antes de amoblar la segunda pescadería) | — |
| 26 | **Pescadería con historia** ($150) | 35 días en la pescadería (mientras se ahorra para Noruega) | — |
| 27 | **Conocido en toda la ciudad** ($150) | 2100 clientes atendidos (mientras se ahorra para Noruega) | — |
| 28 | Semana Santa | igual | igual |
| 29 | Local impecable ($100) | 3 inspecciones aprobadas (igual) | iba antes de la casa: depende de cuándo llega el inspector (del día 22 al 55 en las corridas) y mientras tanto tapaba en el resumen las compras que seguían |

Comprar algo que pide una misión y venderlo enseguida no deja ganancia (regla de la Fase 9, D-072): un local o
una casa listos se venden al 90 % de su precio, así que el premio por comprarlos no pasa del 10 % (la segunda
pescadería paga $40 y la casa $120). En la primera versión del paso la segunda pescadería pagaba $350 y
comprarla y venderla dejaba $310; esa plata pasó a "Clientes exigentes" y "Clientela grande", que caen justo
antes y durante el amoblado de la segunda pescadería (una prueba lo vigila).

**Precios** (`data/locals/`, `data/zones/`, `data/furniture/`):

| Qué | Antes | Ahora | Por qué |
|---|---|---|---|
| Local de La Esperanza | $450 | $400 | El ahorro en la plaza pasaba de 45 minutos |
| Vitrina pequeña | $240 | $180 | Con el local renovado se esperaba casi una hora solo por ella para abrir |
| Casa | $2.000 | $1.200 | Era el ahorro más largo de la pescadería (casi 3 horas sin nada) |
| Permiso de Floridablanca | $600 | $300 | Después de la casa, el ahorro pasaba de 45 minutos (con $350, en la primera versión del paso, todavía tardaba 54 con una semilla) |
| Local de la plaza (segunda pescadería) | $1.100 | $400 | Es chico y listo; así es una meta a mitad del juego y no un ahorro de 2 horas. Se compra después de arreglar el de La Esperanza (si no, a ese precio sería un atajo para no renovar) |
| Lavaplatos industrial | $140 | $100 | El local de la plaza no trae lavaplatos; con la vitrina y la nevera, amoblarlo tomaba 6 días sin nada nuevo |
| Permiso de Noruega | $3.000 | $1.300 | Sigue siendo la zona más cara. Con $3.000 el ahorro final pasaba de 3 horas; con $1.800 (primera versión del paso) quedaban de 75 a 86 minutos sin nada nuevo antes de Noruega |

## El dinero en cada etapa

| Etapa | En qué se gasta la plata |
|---|---|
| Calle (barrio y plaza) | Pescado, hielo y limones cada día; las primeras mejoras ($30 a $90); el permiso de la plaza ($80); el local ($400) |
| Local en obra | Los materiales de cada arreglo (unos $155 en total) |
| Amoblar | La pescadería mínima ($530: nevera, vitrina, mesa y caja) |
| Pescadería | Contratar (de $25 a $120) y los sueldos ($8 a $14 por día); 14 mejoras; Girón ($250), la casa ($1.200 y la cama), Floridablanca ($300), la segunda pescadería ($400 y $630 de muebles) |
| Antes de Noruega | El permiso ($1.300) |
| Después | Las mejoras que quedan (cuchillo profesional, vitrina refrigerada, camioneta), muebles y decoración de las pescaderías y la casa (la comodidad sube el ánimo y las propinas) |

Con los precios nuevos la plata no se queda corta ni sobra antes de Noruega: ningún día cierra con menos de
$20 (el robot siempre guarda la del pescado de mañana) y lo más que se junta es lo de la compra que sigue (de
$1.452 a $1.600 la noche en que alcanza para el permiso de Noruega; antes, $3.050). Lo que sobra entre las
compras grandes se va en mejoras, empleados y muebles.

## Límites de la medición y lo que falta

- El robot no es una persona: atiende a 4 s por pescado y entrega sin apuntar, pone los muebles de noche sin
  usar el modo construir (aunque los paga), compra primero las mejoras más baratas (el triciclo llega tarde), no
  decora la pescadería ni amuebla la casa más allá de la cama, y no sube los precios en la pescadería. Un
  jugador nuevo más lento tarda más en cada compra (y los tramos se alargan); uno que decora y sube los precios
  gana más.
- Trabaja casi siempre en su pescadería (después de abrirla, solo va a las zonas el día en que las conoce): no
  mide a quien prefiere vender en la calle de Girón o de Floridablanca.
- Las metas de contar (clientes atendidos, domicilios, días en la pescadería) caen unos días antes o después
  según cómo se juegue; por eso hay varias, repartidas en los ahorros largos.
- No mide lo que pasa después de Noruega: el robot para cuando se acaban las misiones. Para entonces gana de
  $100 a $330 por día en la pescadería (y en Noruega, con el salmón, hasta unos $700), y quedan pocas cosas
  caras que comprar (las mejoras que faltan, muebles y decoración): lo más probable es que la plata se acumule.
- Contando solo lo nuevo quedan ahorros de 48 a 64 minutos (en la plaza antes del local, entre Girón y la casa
  y antes de Noruega; de uno a tres por semilla). Se dejaron así: en cada uno cae una meta de contar con su
  aviso y su premio y el resumen dice cuánto falta, y bajar más los precios acortaría esos ahorros pero dejaría
  más plata sin uso después. Con el juego final (los Pasos 6 a 10, el bloque de gráficos y la tolerancia de
  precio nueva) quedan tres, de 53 a 64 minutos, en dos de tres semillas (ver "Medición final con el juego
  terminado").
- Falta probarlo con jugadores (Paso 9, `docs/PRUEBAS_JUGADORES.md`): ver si los tramos que el robot cubre con
  metas de contar se sienten como algo nuevo.

## Medición final con el juego terminado (Paso 11)

El mismo robot y las mismas tres semillas, con el juego final: los Pasos 6 a 10 (clientes nuevos que pagan más,
la quincena, temporadas que cambian quién llega y eventos en la pescadería), el bloque de gráficos (no cambia
reglas ni precios) y la tolerancia de precio nueva (D-246: con los precios de fábrica casi nadie dice "caro").
"Paso 11" es la medición de antes del bloque de gráficos y de la tolerancia nueva; "Final", la de ahora. Detalle
día por día: [ritmo_final.md](ritmo_final.md), [ritmo_final_semilla7.md](ritmo_final_semilla7.md) y
[ritmo_final_semilla3.md](ritmo_final_semilla3.md).

| | Paso 11, semilla 12 | Final, semilla 12 | Paso 11, semilla 7 | Final, semilla 7 | Paso 11, semilla 3 | Final, semilla 3 |
|---|---|---|---|---|---|---|
| Días jugados | 58 | 56 | 59 | 59 | 58 | 56 |
| Horas de juego | 10:16 | 9:54 | 10:27 | 10:27 | 10:16 | 9:54 |
| Novedades | 94 | 92 | 94 | 94 | 93 | 93 |
| Momentos con novedad (uno cada) | 59 (10 min) | 59 (10 min) | 59 (11 min) | 59 (11 min) | 57 (11 min) | 57 (10 min) |
| La mitad de las veces, en menos de | 9 min | 10 min | 9 min | 10 min | 10 min | 9 min |
| Tramo más largo sin novedad | 43 min | 44 min | 54 min | 32 min | 43 min | 43 min |
| Tramos de más de 45 min | 0 (ninguno) | 0 (ninguno) | 1 (54) | 0 (ninguno) | 0 (ninguno) | 0 (ninguno) |
| Solo lo nuevo: momentos (uno cada) | 39 (16 min) | 38 (16 min) | 40 (16 min) | 40 (16 min) | 39 (16 min) | 42 (14 min) |
| Solo lo nuevo: tramo más largo | 54 min | 64 min | 64 min | 58 min | 64 min | 44 min |
| Solo lo nuevo: tramos de más de 45 min | 2 (54, 54) | 2 (53, 64) | 2 (54, 64) | 1 (58) | 1 (64) | 0 (ninguno) |
| Días con menos de $20 al cerrar | 0 | 0 | 0 | 0 | 0 | 0 |
| Plata más alta guardada | $2542 | $2649 | $2874 | $1931 | $2776 | $2343 |
| Permiso de la plaza | 0:32 (día 3) | 0:22 (día 2) | 0:43 (día 4) | 0:22 (día 2) | 0:32 (día 3) | 0:22 (día 2) |
| Compra del local | 1:47 (día 10) | 1:47 (día 10) | 2:09 (día 12) | 1:58 (día 11) | 1:58 (día 11) | 1:37 (día 9) |
| Pescadería abierta | 3:06 (día 18) | 2:44 (día 16) | 3:17 (día 19) | 3:17 (día 19) | 3:06 (día 18) | 2:44 (día 16) |
| Casa propia | 5:58 (día 34) | 5:36 (día 32) | 6:09 (día 35) | 6:19 (día 36) | 5:58 (día 34) | 5:47 (día 33) |
| Noruega | 8:50 (día 50) | 8:18 (día 47) | 8:50 (día 50) | 9:22 (día 53) | 8:39 (día 49) | 8:50 (día 50) |

- **Ningún tramo de más de 45 minutos sin novedad** en las tres semillas, contando todas las novedades (el más
  largo, de 32 a 44 minutos; antes, la semilla 7 tenía uno de 54 mientras amueblaba la segunda pescadería en Semana
  Santa). Hay algo nuevo cada 10 u 11 minutos y la mitad de las veces pasan menos de 10.
- **Se llega un poco antes a todo**: el permiso de la plaza el día 2, el local del día 9 al 11, la pescadería del 16
  al 19, la casa del 32 al 36 y Noruega del 47 al 53 (de 8 h 18 min a 9 h 22 min). Con la tolerancia nueva se
  pierden menos ventas por "caro" en la calle.
- **Contando solo lo nuevo**, algo nuevo cada 14 a 16 minutos; quedan tres tramos de 53 a 64 minutos en dos de las
  tres semillas (antes, cinco en las tres): con la semilla 12, 53 minutos en la plaza ahorrando para el local
  (caen los logros "Cien pescados", "Cinco estrellas" y "Semana redonda") y 64 después de Noruega, cuando solo
  quedan metas de contar; con la semilla 7, 58 minutos entre Girón y la casa (cae la meta "Buena atención"). La
  semilla 3 no tiene ninguno.
- **La plata**: ningún día cierra con menos de $20; antes de Noruega no se acumula, y después llega a tener de
  $1.931 a $2.649 (queda "Empresario del mar", $10.000).
- **Sin errores**: 0 errores y 0 avisos en el registro de las tres corridas. La memoria no crece: entre 137 y
  186 MB según el lugar (antes, de 128 a 158: el bloque de gráficos agrega mallas, como el desgaste de los pisos),
  y el último día menos que el quinto (de 147 a 152 MB contra 168 a 172).
- Se ganan 15 de los 16 logros (falta "Empresario del mar") y las 28 misiones.
- **La primera hora con la tolerancia nueva** (`tests/bot_primera_hora.tscn`, el jugador nuevo del Paso 2, ocho
  semillas, el día 1 en el barrio sin tocar los precios):

| | Tolerancia de 0,95 a 1,3 (antes) | De 1,0 a 1,3 (ahora) |
|---|---|---|
| Clientes que dijeron "caro" | 33 de 176 (1 de cada 5) | 12 de 156 (1 de cada 13) |
| Atendidos | 130 | 125 |
| Se cansaron de esperar | 13 | 19 |
| Primera venta | de 54 a 68 s | igual (de 54 a 68 s) |

  Los que ya no dicen "caro" hacen la fila: el robot del jugador nuevo, que atiende despacio, deja ir a algunos
  más por la espera (lo que enseña la paciencia, no el precio).

**Variedad de los días** (`tools/balance/variedad_dias.py`, la medición del Paso 6, con la semilla 12; el antes es
el juego del Paso 5; "Final" es la corrida del Paso 11 antes del bloque de gráficos. Con la corrida final de ahora
sale parecido: en los días 5 a 20, 8,1 cosas distintas por día y 69 % de días con evento o temporada; en la
pescadería, 8,4 cosas distintas y un parecido del 68 % entre un día y el siguiente):

**Días 5 a 20**
| | Antes del Paso 6 | Paso 6 | Final |
|---|---|---|---|
| Días | 16 | 16 | 16 |
| Cosas distintas por día (promedio) | 6.2 | 7.6 | 8.3 |
| Eventos por día (promedio) | 0.75 | 0.81 | 1.25 |
| Días con evento o temporada | 56 % | 56 % | 62 % |
| Tipos de cliente por día (promedio) | 4.3 | 6.0 | 6.6 |
| Parecido entre un día y el siguiente | 54 % | 56 % | 61 % |
| Clases de cosas en todo el tramo | 20 | 20 | 21 |

**Días en la pescadería hasta la casa** (semilla 12)
| | Antes del Paso 6 | Paso 6 | Final |
|---|---|---|---|
| Días | 14 | 15 | 15 |
| Cosas distintas por día (promedio) | 5.3 | 7.9 | 7.4 |
| Eventos por día (promedio) | 0.00 | 0.53 | 0.07 |
| Días con evento o temporada | 0 % | 47 % | 13 % |
| Tipos de cliente por día (promedio) | 4.6 | 6.9 | 6.7 |
| Parecido entre un día y el siguiente | 77 % | 65 % | 77 % |
| Clases de cosas en todo el tramo | 11 | 17 | 16 |

Con la semilla 12 la pescadería tuvo un solo evento antes de la casa (en el Paso 6, con la misma semilla, ocho):
es suerte. Con las tres semillas hay 0,25 eventos por día en la pescadería, lo que dan sus probabilidades (la
influenciadora, 15 % por día; el matrimonio, 8 %, el doble los viernes y sábados). Con las tres semillas, en la
pescadería hasta la casa: 7,7 cosas distintas por día, 6,8 tipos de cliente, un evento o una temporada en el 31 %
de los días (de 13 a 47 % según la semilla) y un parecido del 74 % entre un día y el siguiente. Después de la casa
los días traen más tipos de cliente (7,4) y el 60 % tiene un evento o una temporada, pero se parecen igual (76 %):
es el tramo que más pide algo nuevo después del Acceso Anticipado.

## Cómo repetir la medición

```bash
# Antes (en una copia con los datos de antes) y después: unos 25 minutos cada una, sin ventana.
godot --headless --fixed-fps 60 --path . res://tests/bot_campaign.tscn -- 220 4 12 res://docs/balance/ritmo_despues.md 4 seguir
# Medición final (Paso 11): las semillas 12, 7 y 3, unos 18 minutos las tres a la vez.
godot --headless --fixed-fps 60 --path . res://tests/bot_campaign.tscn -- 220 4 12 res://docs/balance/ritmo_final.md 4 seguir
godot --headless --fixed-fps 60 --path . res://tests/bot_campaign.tscn -- 220 4 7 res://docs/balance/ritmo_final_semilla7.md 4 seguir
godot --headless --fixed-fps 60 --path . res://tests/bot_campaign.tscn -- 220 4 3 res://docs/balance/ritmo_final_semilla3.md 4 seguir
# La primera hora (Paso 2) con la tolerancia de precio: ocho semillas, unos 3 minutos cada una.
for s in 1 2 3 4 5 6 7 8; do godot --headless --fixed-fps 60 --path . res://tests/bot_primera_hora.tscn -- $s; done
# Curvas y tabla, con las dos cuentas (necesita matplotlib):
python3 tools/balance/curvas_ritmo.py
```
