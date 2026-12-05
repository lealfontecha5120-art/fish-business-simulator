# Fase 13: el tycoon de Noruega (plan)

> Plan revisado del prompt "Fase 13 — El tycoon de Noruega" y del informe "De galletas a pescados" (análisis de My
> Cookie Factory). Entregado el 2026-12-03 en la rama `fase-13`, que sale de `fase-12` (`d9e9de9`). El dueño autorizó
> programarlo completo al pedirlo ("revisa el repo, entrégame el plan, programe todo, autorizo todo").
> **Todos los números son provisionales** hasta medirlos con el robot y el simulador (se marcan con *prov.*).
> El plan es grande para una sola fase: va en tres. **Fase 13** (este documento): la llegada a Noruega y las dos
> primeras líneas. **[Fase 14](FASE_14.md)**: la empresa crece (etapas, las otras seis líneas, personal, contratos,
> libreta). **[Fase 15](FASE_15.md)**: flota, exportación, el final y vender la empresa.
>
> **Nota de la Fase 23 (P-47)**: dos cosas de este plan cambiaron después y valen las decisiones, no el plan: el
> contrato con el supermercado no se hizo (en su lugar, los pedidos de la planta con muelle, D-289), y la finca se
> ofrece solo desde el resumen de la noche, no desde el mapa (revisión de la Fase 13, ronda 2).

## Resumen para el dueño

**Qué cambié del informe**
- La planta deja de ser "la etapa 6 después de Noruega" con especies de Colombia: es el **segundo acto en Noruega**,
  como dice su visión (finca → banda industrial → empresa), con **especies noruegas** y una **máquina propia por
  especie** (el informe repetía las mismas cinco estaciones en cada línea).
- **Ocho líneas, no nueve**: caballa, arenque, bacalao, trucha, salmón, fletán, gamba nórdica y cangrejo real
  (las de Colombia se quedan en el primer acto).
- En la banda no viajan pescados sueltos sino **bandejas**: cada una es la tanda de una caja. Así la primera caja sale
  en menos de un minuto haciendo todo a mano (D-266).
- **Una sola unidad para los precios: dólares**. El tablero dice además "se paga con N cajas" como ayuda (el informe
  mezclaba "cajas" y "cajas de incremento").
- **Ejemplar trofeo ×5** (no ×10) y el chef famoso pasa a ser un **contrato con un restaurante con estrella** en la
  planta (×3, solo filete fresco), sin tocar al chef del primer acto (×1,25).
- **Socios**: al vender la empresa se vuelve a empezar **desde la finca**, no desde la carretilla, y la fórmula se
  recalcula con la economía de la planta (la del informe usaba el dinero del primer acto).
- Las propuestas del informe para el primer acto (tableros en la ferretería, pescados especiales y chef VIP en la
  pescadería, surtidor y encargado en la pescadería, publicidad en Colombia) se **posponen**: la regla es no tocar
  el primer acto. Todas viven en la planta.

**Qué agregué**
- La **transición**: qué cuenta como terminar la pescadería, qué se conserva y qué cambia, y una **remesa** diaria de
  la pescadería que queda a cargo de un encargado.
- Las **máquinas de cada especie** con lo que producen, sus estaciones extra, su minijuego y su tablero (tabla en 3.3).
- El **cuello de botella visible** con color y además un ícono (para daltonismo).
- Un **resumen de la empresa** en la noche: cajas y ganancia por línea y qué estación frenó a cada una.
- **Velocidad del juego** (×1, ×2 y ×3) como opción de accesibilidad para la planta (Fase 14).
- Eventos con fecha de Noruega: **sol de medianoche** y **noche polar**, además del skrei que ya existe (Fase 15).
- Meta de rendimiento de la planta y el uso de **MultiMesh** para las bandejas.

**Qué descarté**
- **Averías** (aunque sean suaves): chocan con "Relajante y accesible" (D-272).
- **Energía como recurso**: Noruega es hidroeléctrica, queda solo como ambientación (D-272).
- **Ganancias mientras no se juega**: empujan a "volver para cobrar"; quedan los **días delegados** (D-273).
- **Colocación libre de máquinas** tipo Factorio: líneas fijas (D-267).
- Todo lo que el informe ya marcaba como no copiar: pagos, ofertas con reloj, números absurdos, muros que obligan
  a renacer, robar a otros y apretar botones sin parar (revisado en 3.11).

**Preguntas que decide usted** (con mi recomendación; mientras no diga otra cosa, sigo con la recomendación)
1. **¿Qué cuenta como terminar la pescadería?** *Recomiendo*: tener la pescadería abierta y el permiso de Noruega (la
   misión "Rumbo a Noruega"). Ahí se ofrece la finca. No pido los $10.000 de "Empresario del mar": el robot llega a
   Noruega con unos $1.900 a $2.600 y sería una espera larga sin nada nuevo.
2. **¿Qué pasa con la pescadería?** *Recomiendo*: la lleva un encargado y cada noche manda una remesa (la mitad de lo
   que ganó en promedio en sus últimos 7 días abiertos); se puede vender cuando quiera.
3. **¿Se puede volver a Colombia a jugar días?** *Recomiendo*: no, el viaje es de ida (una partida en otra ranura
   sirve para seguir allá). Más adelante se puede pensar en visitas.
4. **¿Dólares o coronas?** *Recomiendo*: dólares, como todo el juego (D-011): los ahorros pasan tal cual y no hay
   conversiones.
5. **Especies de la planta.** *Recomiendo*: solo noruegas, ocho líneas en el orden de 3.4.
6. **Líneas fijas o libres.** *Recomiendo*: fijas (relajante, sin rompecabezas de espacio).
7. **Vender la empresa (socios): ¿desde la finca o desde la carretilla?** *Recomiendo*: desde la finca; el primer acto
   queda hecho.
8. **Clasificaciones de Steam** ("mayor ganancia en un día"). *Recomiendo*: opcionales en la Fase 15, cuando haya App
   ID; no cambian el juego.
9. **¿Llevar al primer acto los tableros "antes → después", la libreta y los pescados especiales?** *Recomiendo*:
   después de probar el tycoon, en una fase aparte de pulido del primer acto.

## 1. Cómo está el proyecto hoy (revisión del repo)
- **Rama**: `fase-12` (`d9e9de9`) es la más reciente (Fase 12 cerrada, con el modo moderador). `fase-13` sale de ahí.
- **Lo que cita el informe** existe: `ToolData.describe()` (`data/tool_data.gd:57`), `world/tool_shop.gd`,
  `world/price_board.gd`, `Economy.compute_sale()` (`systems/economy.gd:23`), `GoalData.Kind`
  (`data/goal_data.gd`: STAT, REPUTATION, ZONE, LOCAL_OWNED, LOCAL_COMPLETED, HIRED, MONEY, TOOLS),
  `EmployeeData.Role` (`data/employee_data.gd`: ASSISTANT, COURIER, CLEANER), `world/shop/shop_assistant.gd` y
  `ui/goals_page.gd`. El guardado es **`systems/save_game.gd`** (no `save_game.gd` en la raíz); el formato lo arman
  `GameState.to_save_dict()` y `from_save_dict()` (versión `SAVE_VERSION = 1`, con migración de las partidas viejas).
- **Noruega hoy** (D-049, D-050): una zona de calle (`world/zones/noruega.tscn`) con la carretilla, el puesto del
  mayorista y botes; permiso de $1.300 con reputación 4,8 (`data/zones/noruega.tres`); misión 15 "Rumbo a Noruega"
  ($500) y logro "Vikingo". Al viajar entre Colombia y Noruega se vende lo de la carretilla a mitad de precio. No hay
  pescadería ni nada más allá: es el final del contenido.
- **Especies** (`data/species/`): 9. En Colombia, mojarra, bocachico, cachama, bagre, pargo y corvina; en Noruega,
  salmón ($9/kg al por mayor), bacalao ($6) y caballa ($3,5). **No están** el cangrejo real, el arenque, la trucha,
  el fletán ni la gamba.
- **Temporadas** (`data/seasons/`): Semana Santa, Feria, quincena y **skrei** (bacalao, región Noruega, días 8 a 14
  de cada ciclo de 42).
- **Empleados**: ayudante (0,7 de velocidad, $14 al día), repartidor y aseador. El chef (cliente) paga hasta ×1,25.
- **Robot**: `tests/bot_campaign.gd` juega la partida completa en las escenas de verdad; con el juego final llega a
  Noruega en unas 9 a 10 horas (día 55 a 56) con algo nuevo cada 10 u 11 minutos (`docs/balance/RITMO.md`).
  **Simulador**: `tools/economy_sim.gd` y `tools/economy_report.gd` (escribe `docs/balance/SIMULACION.md`).
- **Steam**: `autoload/steam_service.gd` desbloquea los 16 logros con GodotSteam si está; la nube guarda las partidas,
  sus copias y los logros (`docs/STEAM.md`). No hay clasificaciones.
- **Modo moderador** (D-258): sirve para probar todo esto sin jugar semanas; se le agrega la finca.

## 2. Decisión sobre cada idea

| Idea (del prompt o del informe) | Decisión | Dónde | Fase | Por qué |
|---|---|---|---|---|
| Terminar la pescadería y migrar a Noruega | Se mantiene | Transición | 13 | Es la visión. Ver 3.1 (D-261) |
| Finca con galpón viejo y banda vieja | Se mantiene | Planta | 13 | Como la fábrica abandonada; la banda funciona desde el primer minuto (D-265) |
| Primera caja en menos de un minuto | Se mantiene | Planta | 13 | Gancho 1. Bandejas y trabajo a mano corto (D-266) |
| Moneda | Dólares | Todo | 13 | D-011; los ahorros pasan tal cual (D-264) |
| Estaciones en orden con los minijuegos que existen | Se ajusta | Planta | 13–14 | Cinco por línea al empezar; lavado, control de calidad, congelado y etiquetado llegan con las etapas |
| Trabajo a mano en cualquier estación | Se mantiene | Planta | 13 | Mantener pulsado, como limpiar; nunca más clics (D-270) |
| Cuellos de botella visibles | Se mantiene | Planta | 13 | Bandejas acumuladas, color y además ícono (D-271) |
| Líneas fijas o colocación libre | Fijas | Planta | 13 | Pilar "Relajante y accesible" (D-267) |
| Frescura en la banda; cámara fría y túnel de congelado la frenan | Se mantiene | Planta | 13–14 | Con el sistema de frescura que existe; el túnel llega con la planta con muelle |
| Una máquina por especie | Se mantiene | Planta | 13–14 | Tabla 3.3. Caballa y arenque en la 13; las otras seis en la 14 |
| Especies noruegas, importadas o mezcla | Noruegas | Planta | 13–14 | Coherente con la migración; Colombia queda en el primer acto (D-268) |
| Etapas: galpón, nave, planta con muelle, complejo, flota y acuicultura, exportadora | Se mantiene | Planta | 13–15 | Cada una con su puerta y su precio a la vista |
| Final claro, escena de cierre y modo infinito | Se mantiene | Planta | 15 | "La mayor empresa de pescado de Noruega" |
| Suministro: mayorista, subasta, barcos y jaulas | Se mantiene | Planta | 13–15 | Mayorista fijo en la 13; subasta en la 14; barcos y jaulas en la 15 |
| Cuotas de pesca | Se ajusta | Planta | 15 | Solo para los barcos propios y blandas: lo que pasa de la cuota se compra en la subasta |
| Supermercados, restaurantes y exportación; contratos opcionales | Se mantiene | Planta | 14–15 | Fallar un contrato solo lo termina, sin multa |
| Precios por producto, mercado y temporada | Se mantiene | Planta | 14 | Con el sistema de temporadas que existe |
| Subproductos (harina, aceite de hígado, piel) | Se mantiene | Planta | 14 | Ingreso extra; aparece con el bacalao (aceite de hígado) |
| Escalera: tú → operarios → surtidor → jefe de planta → venta automática | Se mantiene | Planta | 13–14 | Operarios en la 13; lo demás en la 14 |
| Técnico de mantenimiento | Se descarta | — | — | Sin averías no hace falta |
| Inspector de calidad | Se ajusta | Planta | 14 | Es el laboratorio de calidad del complejo (sube los grados) |
| Conductores de montacargas y camión | Se ajusta | Planta | 14 | El montacargas es el surtidor; el camión es la mejora de camiones por hora |
| Tablero por línea: valor +25 %, operarios +0,5× hasta 5×, cuarto frío +2 hasta 30 | Se mantiene | Planta | 13 | Más la velocidad de la máquina de cada línea, el surtidor en la 14 y los camiones por hora para toda la planta |
| Tableros "antes → después" en verde y con ícono | Se mantiene | Planta | 13 | En la ferretería y la pescadería, pospuesto (regla del primer acto) |
| Árbol de investigación (I+D) | Se ajusta | Planta | 14 | Chico: frío, empaque y marca, tres niveles cada uno, con el complejo |
| Energía como recurso | Se descarta | — | — | Solo ambientación (D-272) |
| Averías suaves | Se descarta | — | — | Chocan con "Relajante" (D-272) |
| ×2 por línea, puertas de 60 cajas, ×1,37 por nivel | Se ajusta | Planta | 13 | ×2 por línea se mantiene; con el simulador, la puerta pasó a 200 cajas y los precios suben más rápido (D-269, D-281) |
| Valor sin tope solo en la planta | Se mantiene | Planta | 13 | En la calle y la pescadería sigue la referencia de cada zona |
| Premios medidos en tiempo de ganancias | Se mantiene | Planta | 13 | "Medio día de ganancia" vale igual al principio y al final (D-277) |
| Tableros en la ferretería y la pescadería | Se pospone | Primer acto | — | Regla: no tocar el primer acto (D-275) |
| Pescados especiales (de primera ×2, trofeo ×5) | Se ajusta | Planta | 14 | Vienen en el suministro; el control de calidad los separa |
| Chef famoso (×3, filete fresco) | Se ajusta | Planta | 14 | Contrato con un restaurante con estrella; el chef del primer acto no cambia (D-276) |
| Libreta de especies | Se ajusta | Planta | 14 | 8 especies × 3 grados, más productos y máquinas |
| Surtidor, encargado y contrato con supermercado en la pescadería | Se pospone | Primer acto | — | Viven en la planta (surtidor, jefe de planta, contrato) |
| Planta de proceso del informe | Se reemplaza | — | — | La reemplaza el tycoon de Noruega; se toman sus números |
| Socios (vender la empresa) | Se ajusta | Planta | 15 | Desde la finca; fórmula nueva (D-274) |
| Días delegados | Se mantiene | Planta | 14 | Con el jefe de planta; 60 % y sin eventos |
| Ganancias mientras no se juega | Se descarta | — | — | D-273 |
| Publicidad (valla, +10 % de gente) | Se ajusta | Planta | 14 | La **marca** de la empresa: más camiones y mejor precio |
| Sello de calidad (en vez del VIP) | Se mantiene | Planta | 14 | Se gana pasando inspecciones; +10 % al precio |
| Ojo de pescador (en vez de Cookie Master) | Se mantiene | Planta | 14 | Misión que sube la probabilidad de pescado de primera |
| Logro que da socios extra | Se mantiene | Planta | 15 | Al vender la empresa la primera vez |
| Jefe de planta (en vez del Gerente) | Se mantiene | Planta | 14 | Empleados ×1,5 |
| Contrato con supermercado (en vez de la venta automática) | Se mantiene | Planta | 14 | Con tope (D-278) |
| Premios de misión que escalan con el negocio | Se mantiene | Planta | 13 | D-277 |
| Clasificaciones de Steam y foto de la planta | Se ajusta | Planta | 15 | Opcionales; la foto ya existe (modo foto, F12) |
| Eventos con fecha (skrei, sol de medianoche, noche polar, ferias) | Se mantiene | Planta | 14–15 | Con el sistema de temporadas |
| Velocidad del juego | Se agrega | Planta | 14 | Accesibilidad: ×1, ×2 y ×3 en la planta |

## 3. El diseño del tycoon

### 3.1 La llegada (Fase 13)
- **Terminar la pescadería** (D-261): con la pescadería abierta y el permiso de Noruega, el resumen de la noche y el
  mapa ofrecen **"La finca en Noruega"** (*prov.* $2.000; era $1.500, D-281). El robot llega a Noruega con $1.900 a $2.600,
  así que la finca está a pocos días y se llega con unos $300 a $600.
- **Comprarla es mudarse** (con una pregunta clara, porque no se vuelve): desde el día siguiente se juega en la finca.
- **La pescadería** (D-262) queda a cargo de un encargado. Cada noche, el resumen dice "Pescadería en Bucaramanga:
  +$X" (la mitad del promedio de sus últimos 7 días abiertos; *prov.*). Desde la oficina de la finca se puede vender
  (al valor de siempre).
- **Se conserva**: el dinero, los logros, los récords, el libro de cuentas, las estadísticas y **las herramientas del
  jugador** (el cuchillo y el escamador aceleran el trabajo a mano en la banda). **Cambia**: la reputación y los
  empleados se quedan con la pescadería; la casa de Bucaramanga queda (se duerme en la cabaña de la finca); hay una
  **lista de misiones nueva** para el segundo acto.
- **La finca** (D-265): un **galpón viejo** con una **banda vieja que funciona** (cinco estaciones), un **cuarto frío**
  chico, el **patio de carga** donde para el camión, una **cabaña** (la cama termina el día) y terreno para crecer,
  con los lotes de las etapas siguientes a la vista y su precio.
- **Introducción** (gancho 1): llega la primera bandeja de caballa; una flecha y el objetivo llevan de estación en
  estación (mantener pulsado unos segundos en cada una); la caja sale al cuarto frío, el camión se la lleva y suena la
  caja registradora: **menos de un minuto**.
- **Moneda** (D-264): dólares.

### 3.2 La banda industrial (Fase 13)
- Lo que viaja es una **bandeja**: la tanda de una caja (3 a 6 pescados dibujados encima). Cada estación la
  transforma y al final sale una **caja** al cuarto frío (D-266).
- **Estaciones** de la línea 1 (caballa): **recepción y pesaje → eviscerado → corte → enlatadora (su máquina) →
  empaque y carga**. Cuatro son de trabajo (las hace el jugador o un operario) y la **máquina trabaja sola**, a su
  ritmo, desde el primer minuto. Las de cada especie están en 3.3. Lavado, control de calidad, congelado y
  etiquetado llegan con las etapas (Fase 14) y cada una suma valor.
- **Trabajo a mano** (D-270): mirar la estación y **mantener pulsado** (como limpiar en la pescadería), unos 3 s por
  estación (*prov.*), más rápido con el cuchillo y el escamador del jugador. En la máquina, el jugador puede ayudar
  con un **minijuego de precisión** (pulsar cuando la aguja está en la zona verde, como en las reparaciones): un
  acierto termina esa bandeja al momento y le suma +10 % a la caja; fallar nunca quita nada.
- **Operarios**: uno por estación de trabajo (cuatro por línea); trabajan solos (a 1×, de 10 a 15 s por bandeja
  según la estación; la máquina, 20 s; *prov.*). Cada contratación y cada mejora **quita una tarea**; nada pide más
  clics.
- **Cuellos de botella que se mueven**: las estaciones tardan distinto, y hay dos mejoras de velocidad (la de los
  operarios y la de la máquina). Al subir una, el freno pasa a la otra, y después al cuarto frío o al camión.
- **Cuellos de botella** (D-271): antes de cada estación caben 4 bandejas en fila. Si una estación es más lenta, se
  acumulan a la vista y su letrero se pone naranja con un ícono de reloj; si el cuarto frío se llena, la última
  estación espera (ícono de caja llena).
- **Líneas fijas** (D-267): cada línea tiene su lugar en el galpón (y después en la nave y la planta).
- **Frescura**: la bandeja pierde frescura con el sistema de siempre (clima de Noruega ×0,55). La caja vale según su
  frescura al salir (de 100 a 80 paga completo; más abajo, menos). El cuarto frío la conserva mientras espera el
  camión; el túnel de congelado (Fase 14) la detiene.

### 3.3 Una máquina por especie
Cada línea tiene su máquina, distinta en aspecto, estaciones, ritmo y minijuego. Todas en gris primero.

| # | Especie | Máquina (estación propia) | Producto | Estaciones extra | Minijuego o variante | Mejora de su máquina | Qué la hace nueva | Fase |
|---|---|---|---|---|---|---|---|---|
| 1 | Caballa | **Enlatadora**: llena latas con salsa y las sella | Caballa en lata (cajas de latas) | — | Sellar a tiempo cuando la tapa baja | Selladora más rápida | La primera máquina: ver latas salir en fila | 13 |
| 2 | Arenque | **Marinado en frascos**: capas de arenque y salmuera | Arenque en frascos | — | Echar la salmuera hasta la raya | Llenadora más rápida | Frascos de vidrio y el primer producto "gourmet" | 13 |
| 3 | Bacalao | **Secadero en rejillas** (stockfish de Lofoten) y **saladero** (klippfisk) | Bacalao seco y salado | Saladero; hígado → aceite | Colgar en la rejilla al ritmo | Más rejillas; prensa de hígado | Dos productos de una especie y el primer subproducto | 14 |
| 4 | Trucha | **Ahumadero** y separador de **huevas** | Trucha ahumada y huevas | Huevas | Mantener el humo en la franja buena | Ahumado más corto | El humo y un segundo producto pequeño y caro | 14 |
| 5 | Salmón | **Fileteadora automática**, **rayos X de espinas** y **ahumadora** | Filete y salmón ahumado | Control de espinas | Marcar la espina en la pantalla de rayos X | Fileteadora más rápida | La línea estrella: la más vistosa y la que se exporta | 14 |
| 6 | Fletán | **Sierra de rodajas** | Rodajas de fletán | — | Cortar en la marca, como el corte de siempre | Sierra más rápida | Un pescado enorme que pide sierra | 14 |
| 7 | Gamba nórdica | **Cocedor** y **peladora** | Gamba cocida y pelada | Cocción | Sacarlas en su punto | Peladora más rápida | Miles de piezas chicas: la banda se llena de rosado | 14 |
| 8 | Cangrejo real | **Tanques de agua viva**, **cocedor** y **congelado** | Patas de cangrejo congeladas | Tanques | Escoger el cangrejo grande | Más tanques | La final: viva, cara y espectacular | 14 |

### 3.4 Especies (D-268)
- **Solo noruegas** en la planta. Orden de la más barata a la final: **caballa, arenque, bacalao, trucha, salmón,
  fletán, gamba nórdica y cangrejo real**. Caballa, bacalao y salmón ya existen (son las de la calle de Noruega).
- **Falta en `data/species/`**: arenque (Fase 13), trucha, fletán, gamba nórdica y cangrejo real (Fase 14): sus
  datos, el modelo (en gris primero, después con la paleta), el ícono y los textos.
- **Temporadas reales**: el skrei (bacalao de invierno) ya existe; trae bacalao más barato y más grande. En la Fase 15,
  la temporada de la gamba y la del cangrejo, más el sol de medianoche y la noche polar (luz y demanda).

### 3.5 Etapas de la empresa
Cada etapa tiene su **puerta con el precio a la vista** (un letrero en el lote o en el portón).

| # | Etapa | Qué abre | Fase |
|---|---|---|---|
| 1 | **Galpón en la finca** | Una banda (caballa), todo a mano, operarios, cuarto frío; la línea 2 (arenque) en el mismo galpón | 13 |
| 2 | **Nave** | Dos líneas más (bacalao y trucha), surtidor (montacargas) y cámara fría | 14 |
| 3 | **Planta con muelle** | Salmón y fletán; camiones de supermercados y restaurantes; contratos; túnel de congelado | 14 |
| 4 | **Complejo industrial** | Gamba y cangrejo real; jefe de planta; laboratorio de calidad; I+D | 14 |
| 5 | **Flota y acuicultura** | Barcos propios y jaulas de salmón en el fiordo (menos dependencia del mayorista y la subasta) | 15 |
| 6 | **Exportadora** | Barcos a otros mercados (Japón paga más por el salmón de calidad sushi) | 15 |
| — | **Final** | "La mayor empresa de pescado de Noruega": escena de cierre y modo infinito | 15 |

### 3.6 Suministro y ventas
- **De dónde llega el pescado**: en la Fase 13, el **mayorista** manda las bandejas a la recepción por su cuenta
  mientras haya lugar (el costo va descontado: el tablero muestra la ganancia por caja). En la Fase 14, la **subasta**
  del puerto con precios que cambian cada día; en la Fase 15, **barcos y jaulas propios**.
- **Cuotas de pesca** (Fase 15): solo para los barcos propios y blandas (lo que pasa de la cuota se compra en la
  subasta). Nada se pierde.
- **A quién se vende**: en la Fase 13, el **camión** del patio de carga se lleva las cajas del cuarto frío (vende al
  momento). En la Fase 14, **supermercados, restaurantes y contratos opcionales** (fallar uno solo lo termina); en la
  15, la **exportación**.
- **Precios por producto, mercado y temporada** (Fase 14), con el sistema de temporadas que existe.
- **Subproductos** (Fase 14): cabezas y espinas para harina de pescado, aceite de hígado (bacalao) y piel. Un tanque
  de subproductos que se vende solo: ingreso extra por aprovecharlo todo.

### 3.7 Personal y automatización
| Peldaño | Qué hace | Contratar | Sueldo por día | Requisito | Fase |
|---|---|---|---|---|---|
| Tú | Todo a mano | — | — | — | 13 |
| **Operario** (uno por estación de trabajo, cuatro por línea) | Trabaja su estación solo, a 1× (sube con el tablero hasta 5×) | 5 cajas de su línea, y cada uno más ×1,5 | 1 caja de su línea | Haber hecho esa estación una vez | 13 |
| **Surtidor** (montacargas) | Lleva las cajas al patio de carga y repone la recepción; sin él lo hace la banda despacio | 30 cajas | 2 cajas | La nave | 14 |
| **Jefe de planta** | Empleados ×1,5 y días delegados | 120 cajas | 4 cajas | El complejo | 14 |
| **Contrato con supermercado** | Cada noche compra lo que sobró en el cuarto frío, con tope | 200 cajas | — | La planta con muelle | 14 |

Los precios en cajas son de la línea más cara abierta (*prov.*). El ayudante del primer acto trabajaba al 70 %; en la
planta los operarios empiezan en 1× porque la máquina hace la mitad del trabajo (D-270).

### 3.8 Mejoras y tableros (Fase 13)
- Cada línea tiene su **tablero** en la cabecera de la banda: cada mejora dice **"antes → después"** y el precio, con
  **"se paga con N cajas"** debajo. Si alcanza el dinero, se pinta de verde **y** muestra un ícono de visto bueno
  (daltonismo); si no, gris con un candado.

| Mejora | Por nivel | Tope | Precio del nivel 1 | Crece por nivel |
|---|---|---|---|---|
| Valor de la caja | +25 % | Sin tope | 2 cajas | ×1,45 (era ×1,37) |
| Velocidad de los operarios | +0,5× | 5× (8 niveles) | 3 cajas | ×1,9 (era ×1,6) |
| Velocidad de la máquina (con su nombre: "selladora más rápida") | +0,5× | 5× (8 niveles) | 3 cajas | ×1,9 (era ×1,6) |
| Cuarto frío | +2 cajas | 30 (empieza en 10) | 4 cajas | ×1,6 (era ×1,45) |
| Velocidad del surtidor (Fase 14) | +0,5× | 5× | 3 cajas | ×1,6 |
| **Camiones por hora** (toda la planta) | +0,5× | 5× | 5 cajas de la línea 1 | ×1,8 (era ×1,5) |

- **I+D** (Fase 14): frío, empaque y marca, tres niveles cada uno, para toda la empresa.

### 3.9 Economía y ritmo (*prov.*, D-269)
- **Ganancia por caja** de cada línea: **$6 × 2^(línea − 1)**: caballa $6, arenque $12, bacalao $24, trucha $48,
  salmón $96, fletán $192, gamba $384 y cangrejo real $768. Con ×2 por línea, tres niveles de valor (×1,95) igualan a
  la línea siguiente: vale la pena seguir mejorando las viejas.
- **Puerta** de cada línea: 200 cajas de esa línea (arenque $2.400; eran 60 cajas, $720: con los ahorros de la llegada
  la línea 2 se abría el primer día y a los 11 a 18 minutos, D-281).
- **Valor sin tope solo en la planta**. En la calle y la pescadería, el precio sigue topado por la referencia.
- **Tiempo**: el día dura lo mismo que siempre (10 minutos de 6:00 a 14:00). En la noche, el resumen de la empresa.
- **Premios de misión del segundo acto** = **medio día de ganancia de la empresa** (el promedio de los últimos 3 días;
  al empezar, un mínimo fijo) (D-277).
- **Metas de ritmo** (a medir en el Paso 8 con el robot y el simulador): primera caja en menos de 1 minuto; una
  mejora comprada cada 1 a 3 minutos en la primera hora; la línea 2 en unos 30 a 45 minutos; ninguna mejora que se
  pague con más de 60 cajas antes de que convenga abrir la línea siguiente; números de millones como mucho en la
  línea 8, nunca absurdos.

### 3.10 Los ganchos de My Cookie Factory
| # | Gancho | Cómo lo cubre el diseño | Fase |
|---|---|---|---|
| 1 | Primera venta en segundos | La primera bandeja a mano y el camión: menos de un minuto | 13 |
| 2 | Siempre una mejora barata a la vista | El tablero de la línea: el nivel 1 cuesta 2 cajas | 13 |
| 3 | Progreso visible | Billetes que saltan, el valor flotando sobre cada caja, el dinero subiendo, la caja registradora, la máquina que brilla al mejorar y el camión que sale lleno | 13 |
| 4 | Automatizar como premio | Cada operario quita una estación de tus manos | 13 |
| 5 | Sorpresas al azar | Pescado de primera (×2), ejemplar trofeo (×5) y el restaurante con estrella (×3) | 14 |
| 6 | Coleccionar | La libreta: especies × grados, productos y máquinas | 14 |
| 7 | La próxima puerta a la vista | El letrero de la línea siguiente y el lote de la etapa siguiente | 13 |
| 8 | Números que crecen sin ser absurdos | ×2 por línea y +25 % por nivel | 13 |
| 9 | Vender la empresa cuando todo se pone lento | Socios, opcional, nunca un muro | 15 |
| 10 | Lo social, sin multijugador | Modo foto (existe) y clasificaciones opcionales | 15 |
| 11 | Eventos con fecha | Skrei (existe), temporadas de gamba y cangrejo, sol de medianoche y noche polar | 14–15 |

### 3.11 Inconsistencias del informe, resueltas
- **Ejemplar trofeo**: un solo valor, **×5** (D-276).
- **Chef famoso**: en la planta es el **restaurante con estrella** (contrato ×3, solo filete fresco); el chef cliente
  del primer acto (×1,25) no cambia (D-276).
- **Socios**: el umbral de $10.000 del primer acto no sirve en la planta (el dinero crece distinto). La venta se abre
  con la **etapa del complejo** y la fórmula se fija con el robot: socios = raíz de (ganancia total de la empresa ÷ un
  divisor que dé unos 10 socios al llegar al complejo), **+2 % por socio**, y para duplicarlos hay que ganar 4 veces
  más (D-274). El +108 % de la tabla del informe se revisa con la segunda partida del robot.
- **Unidad de precio**: dólares; "se paga con N cajas" es solo una ayuda del tablero (D-269).
- **Cangrejo real**: se agrega a `data/species/` en la Fase 14.
- **Grados de calidad en la banda**: sí; el grado viene del suministro y la bandeja lo conserva hasta la caja
  (Fase 14).
- **Contrato con supermercado**: compra solo cajas con frescura de 50 o más y como mucho la mitad del cuarto frío
  cada noche, al 70 % (D-278).
- **Logros de Steam**: la integración existe (`autoload/steam_service.gd`).
- **Lo que no conviene copiar**: revisado. No hay pagos ni ofertas con reloj (D-010); los números no pasan de
  millones; vender la empresa es opcional; no hay robo ni multijugador; ninguna mejora pide apretar más (cada una quita
  una tarea).

### 3.12 Lo técnico
- **Partidas guardadas** (D-280): versión 2 del formato. Agrega el acto, la finca, las líneas (abiertas, mejoras,
  operarios, cajas), el camión y la remesa; en la Fase 14, los grados, los roles nuevos y las etapas; en la 15, los
  socios y la partida nueva tras vender. Las partidas viejas cargan como acto 1 sin perder nada; una prueba carga las
  de la Fase 10, la 11 y la 12.
- **Rendimiento** (D-279): **60 FPS en el PC mínimo** (GTX 1050, Media, 1080p) con la planta llena (8 líneas y hasta
  400 bandejas) y 40 en la Steam Deck. Bandejas y cajas con **MultiMesh** (una por línea) y objetos reusados; las
  máquinas lejanas, con menos detalle. La Prueba de rendimiento suma un recorrido por la planta.
- **Arte y sonido**: todo en gris primero. Lista de modelos (cada máquina, banda, bandeja, caja, cuarto frío, camión,
  galpón, nave, muelle, barcos, jaulas, cabaña, fiordo con nieve y aurora), animaciones (rodillos, tapas, sierra,
  vapor, humo) y sonidos (motor de banda, enlatadora, sierra, vapor, montacargas, camión, gaviotas). El arte final va
  en un paso aparte (Fase 15).
- **Cámara y controles**: a pie en la finca; en la nave y la planta, una **pasarela elevada**, una **vista desde
  arriba** y **"ir a la línea"** (Fase 14).
- **Interfaz**: el resumen de la empresa en la noche (Fase 13), los tableros (Fase 13), la libreta (Fase 14).
- **Accesibilidad**: color con ícono, velocidad del juego (Fase 14) y textos con el tamaño de letreros de siempre.
- **Textos** en español e inglés para todo.
- **Logros de Steam nuevos** con nombre y condición (en cada fase); la nube no cambia (guarda las partidas);
  clasificaciones opcionales (Fase 15).
- **Pruebas** para cada mecánica; el robot juega el tycoon completo (Fases 13 a 15) y una segunda partida después de
  vender la empresa (Fase 15).
- **Hoja de balance y simulador** al día con cada número nuevo (`docs/balance/TYCOON.md`, `tools/plant_sim.gd`).
- **GDD** al día con el acto de Noruega.

## 4. División en fases
| Fase | Contenido | Tamaño |
|---|---|---|
| **13** (este documento) | La llegada, la finca y el galpón, la banda, la caballa y su enlatadora, el arenque y su marinado, operarios, tableros, camión y cuarto frío, misiones del segundo acto, guardado v2, robot y simulador del tycoon | Grande |
| **[14](FASE_14.md)** | Nave, planta con muelle y complejo; las otras seis líneas y sus máquinas; surtidor, jefe de planta, contratos, subasta, subproductos, grados, libreta, marca, I+D, días delegados, velocidad del juego, cámara de la planta, MultiMesh | Muy grande |
| **[15](FASE_15.md)** | Flota y acuicultura, exportadora, eventos con fecha, final y modo infinito, socios y segunda partida, clasificaciones, arte y sonido finales, medición en el PC | Grande |

## 5. Fase 13 paso a paso
Cada paso termina con sus pruebas en verde, el robot, la decisión anotada y los textos en español e inglés.

| Paso | Qué | Depende de | Tamaño |
|---|---|---|---|
| 0 | Preparar: rama, línea base (pruebas, robot, rendimiento), modelo de datos (`LineData`, estaciones) | — | Pequeño |
| 1 | Guardado versión 2 y el acto (con migración y pruebas de partidas viejas) | 0 | Mediano |
| 2 | La transición: la finca en el mapa y el resumen, la pregunta de mudarse, la remesa de la pescadería | 1 | Mediano |
| 3 | La finca en gris: galpón, banda, cinco estaciones, cuarto frío, patio de carga, cabaña | 1 | Grande |
| 4 | La banda: bandejas, estaciones, trabajo a mano, cuellos de botella, frescura | 3 | Grande |
| 5 | La enlatadora de la caballa y su minijuego; el camión y la venta | 4 | Mediano |
| 6 | Operarios y el tablero de la línea (antes → después, verde con ícono) y los camiones por hora | 5 | Mediano |
| 7 | La línea 2: arenque (datos, máquina de marinado) y su puerta; el resumen de la empresa | 6 | Mediano |
| 8 | Misiones y logros del segundo acto; simulador de la planta y robot del tycoon; números medidos | 7 | Mediano |
| 9 | Cierre: capturas, revisión independiente, documentos, prueba de diversión de 10 minutos | 8 | Mediano |

### Pruebas de cada paso (`tests/fase13_tests.gd`)
- **Paso 1**: una partida de la Fase 10, 11 y 12 carga como acto 1 sin perder nada; una del acto 2 se guarda y carga
  con sus líneas, mejoras y operarios; datos imposibles (NaN, negativos, niveles absurdos) vuelven a valores válidos.
- **Paso 2**: la finca solo se ofrece con la pescadería abierta y el permiso de Noruega; comprarla pasa al acto 2 y
  lleva a la finca; la remesa es la mitad del promedio de los últimos 7 días abiertos; vender la pescadería paga su
  valor y quita la remesa; el modo moderador y la demo no rompen nada.
- **Paso 3**: la escena abre sin errores; tiene cinco estaciones en orden, el cuarto frío, el patio de carga, la
  cabaña y los letreros de las puertas; nada choca de más (el jugador llega a cada estación).
- **Paso 4**: una bandeja pasa por las cinco estaciones (las cuatro de trabajo a mano y la máquina sola) y sale una caja; antes de una estación lenta se
  acumulan bandejas (y se ve el ícono); con el cuarto frío lleno la última estación espera; la frescura baja y cambia
  el valor de la caja.
- **Paso 5**: la enlatadora hace latas; el acierto suma +10 % y fallar no quita; el camión se lleva las cajas, paga
  y suena; la primera caja se vende en menos de un minuto haciendo todo a mano.
- **Paso 6**: un operario trabaja su estación solo; cada mejora sube lo que dice el tablero (antes → después); el
  precio sube ×1,45, ×1,9 y ×1,6; los topes se respetan; verde con ícono si alcanza; los camiones por hora acortan la
  espera.
- **Paso 7**: el arenque existe con sus textos; la puerta cuesta 200 cajas de arenque; al abrirla la línea 2 funciona
  igual que la 1 con su máquina; el resumen de la noche dice cajas, ganancia y cuello de botella por línea.
- **Paso 8**: las misiones del segundo acto solo aparecen en el acto 2 y pagan medio día de ganancia; los logros
  nuevos se ganan; el simulador y el robot escriben sus informes y los números quedan medidos.
- **Paso 9**: todas las baterías en verde (fase10, fase11, fase12, graficos, fase13), capturas antes y después y la
  revisión independiente.

## 6. El primer paso jugable
**La finca con una sola especie (caballa), su máquina en gris (la enlatadora) y una prueba de diversión de 10
minutos** (al terminar el Paso 6). En la prueba se juega desde la compra de la finca: la primera caja en menos de un
minuto, contratar operarios, comprar mejoras en el tablero y ver los cuellos de botella. Preguntas: ¿se entiende qué
hacer?, ¿se siente bien pasar de hacerlo todo a mano a ser dueño?, ¿siempre hay algo barato que comprar?, ¿los 10
minutos se pasan rápido? El robot mide lo mismo (tiempo a la primera caja, mejoras compradas, dinero por minuto).

## 7. Decisiones de esta fase
D-260 a D-280 en `docs/DECISIONES.md`.

## 8. Lo hecho (2026-12-04)

Todo en la rama `fase-13`. El primer paso jugable está: la finca con la caballa, su enlatadora en gris y la línea 2
(arenque) detrás de su puerta.

| Paso | Qué quedó | Dónde |
|---|---|---|
| 0 y 1 | El modelo de la planta (líneas con cinco estaciones, bandejas, cuarto frío, camión, operarios, mejoras y puertas) y el acto 2 en el estado del juego. Partidas versión 2: las de antes cargan como primer acto (se probaron 15, de las Fases 10, 11 y 12) y los datos dañados vuelven a valores válidos | `systems/plant.gd`, `data/line_data.gd`, `data/plant_balance.*`, `data/lines/`, `autoload/game_state.gd`, `systems/save_game.gd` |
| 2 | La oferta de la finca en el resumen de la noche (va primera en la lista), la pregunta de mudarse con lo que se lleva y lo que se queda, la compra que se guarda enseguida, la remesa de cada noche y vender la pescadería desde la oficina | `ui/finca_offer_menu.gd`, `ui/day_summary.gd`, `ui/plant_office_menu.gd` |
| 3 | La finca en gris: galpón con portón al patio de carga, la banda, la oficina, la cabaña (dormir termina el día), el camión, el fiordo con montañas y pinos | `world/tycoon/finca.tscn`, `finca_builder.gd`, `plant_site.gd` |
| 4 | Las bandejas por la banda (se deslizan de fila en fila), el trabajo a mano (mantener pulsado, más rápido con el cuchillo), las filas que se acumulan, la frescura | `world/tycoon/plant_line_view.gd`, `plant_station.gd` |
| 5 | La enlatadora: trabaja sola; su minijuego (pulsar con la aguja en verde) termina la bandeja con +10 % y fallar no quita nada. El camión se lleva las cajas y paga | `ui/machine_gauge.gd` |
| 6 | Los operarios y el tablero de cada línea (antes → después, "se paga con N cajas", verde con visto bueno), los camiones para toda la planta, los letreros "Sin operario", "No da abasto" (con un reloj) y "Cuarto frío lleno" | `ui/plant_board_menu.gd` |
| 7 | El arenque (sus datos, su marinadora en gris) y su puerta; el resumen de la noche de la empresa (cajas, ventas y qué frenó cada línea); Tab abre la oficina | `data/lines/02_arenque.tres`, `ui/plant_door_menu.gd` |
| 8 | 8 misiones y 4 logros del segundo acto (con sus íconos borrador y `docs/STEAM.md`); el premio de cada misión es medio día de ganancia o su mínimo; el simulador y el robot del tycoon; los números medidos (D-281) | `data/missions/4*.tres`, `data/achievements/17-20`, `tools/plant_sim.gd`, `tools/plant_report.gd`, `tests/bot_tycoon.gd` |
| 9 | Capturas, pruebas, documentos y revisión independiente | `docs/fases/fase13/`, `tests/fase13_tests.gd` |

También: la finca en el modo moderador (con "todo abierto", las dos líneas y se puede contratar en cada estación),
la página de Metas por acto (en la finca, primero las de Noruega y después las de Colombia), la ayuda de teclas de la
finca (sin ñapa ni modo construir; Tab: oficina), la barra de arriba sin la reputación (se quedó con la pescadería) y
con las cajas de hoy.

### Números medidos (provisionales, D-281)
Del simulador (`docs/balance/TYCOON.md`, tres jugadores y tres llegadas) y del robot en las escenas de verdad
(`docs/balance/TYCOON_ROBOT.md`):

| Meta | Resultado |
|---|---|
| La primera caja en menos de 1 minuto | 10 a 45 s (el robot, que no camina: 6 s) ✅ |
| La línea 2 en unos 30 a 45 minutos | 23 a 35 min, días 3 o 4 (el robot: 23 min) ✅ (al borde para quien llega con muchos ahorros) |
| Ninguna mejora de más de 60 cajas antes de la línea 2 | 41 cajas como mucho ✅ |
| Una compra cada 1 a 3 minutos en la primera hora | Unas 75 a 84 compras (una cada 45 a 50 s, casi todas al principio); el mayor rato sin comprar, unos 6 minutos, es el ahorro para la puerta. Se dejó así: es "siempre una mejora barata a la vista" |
| Números que crecen sin ser absurdos | La ganancia de la planta pasa de unos $1.300 el primer día a unos $11.000 el sexto (el robot, de $2.100 a $17.300, con premios y remesa). Con las dos líneas al máximo, la planta llega a unas 288 cajas por día; después solo sube el valor de la caja |

### Pruebas
`tests/fase13_tests.gd` (batería `fase13`): el modelo (la primera caja a mano, operarios y cuello de botella que se
mueve, mejoras y topes, cuarto frío y camión, guardar y cargar, datos imposibles), las partidas versión 2 y las
viejas, la finca en gris, la primera caja en la escena (con el minijuego), el tablero, la puerta, el fin del día y
el resumen, el día siguiente con sueldos, la mudanza desde el resumen de la pescadería (remesa y venta), las
misiones del segundo acto, la finca del moderador y los cuatro menús nuevos en la Steam Deck al 120 % en los dos
idiomas. Las baterías viejas se ajustaron donde el diseño cambió: la de ritmo de las misiones (Fase 12) mira solo las
del primer acto y acepta "Una nueva vida" después de "Rey del salmón"; la de los logros cuenta 20.

### Capturas
En `docs/fases/fase13/`: la llegada (`01_llegada.jpg`), el galpón (`02`), la línea andando con sus operarios
(`03`), la enlatadora con su minijuego (`04`), el tablero (`05`), el patio de carga (`06`), la línea 2 tapada (`07`),
la finca desde afuera (`08`), el menú del tablero (`09`), la oficina (`10`), el resumen de la finca (`11`), el
resumen de la pescadería con la oferta (`12`) y la pregunta de mudarse (`13`).

### Pruebas para el dueño
| # | Prueba | Cómo probarlo | Qué debe pasar | ✅/❌ |
|---|---|---|---|---|
| 1 | **Prueba de diversión de 10 minutos** | Desde el editor (F5) → menú principal → "Modo moderador" → Lugar: "La finca en Noruega", sin "Todo abierto", Entrar. Jueguen 10 minutos sin mirar este documento. | Se entiende qué hacer; la primera caja sale en menos de un minuto; contratar operarios se siente como pasar de trabajar a ser dueño; siempre hay algo barato que comprar; los 10 minutos se pasan rápido. **Cuéntenme qué sintieron.** | ⬜ |
| 2 | La mudanza | Con una partida que tenga la pescadería abierta y el permiso de Noruega, terminen el día. | El resumen ofrece la finca arriba de la lista; "Ver la finca" dice qué se lleva y qué se queda; al comprarla, mañana se juega en la finca. | ⬜ |
| 3 | La remesa y vender | En la finca, Tab (oficina). | Dice la remesa de cada noche; "Vender" pregunta antes y paga lo de siempre. | ⬜ |
| 4 | Los letreros | Contraten los cuatro operarios y miren la banda un rato. | La enlatadora dice "No da abasto" con un reloj y las bandejas se acumulan delante; al mejorarla, el letrero pasa a otra estación. | ⬜ |
| 5 | La línea 2 | Junten $2.400 y abran la puerta del arenque. | Se quita la lona y la línea 2 funciona igual, con su marinadora. | ⬜ |
| 6 | Partidas de antes | Abran una partida de antes de esta fase. | Carga igual que siempre, en el primer acto. | ⬜ |

### Revisión independiente
**Ronda 1: no pasó** (un alto, tres medios y nueve bajos; sin cierres ni partidas dañadas: las 15 partidas viejas
cargan, comprar la finca y cerrar el juego en el resumen sigue bien, datos dañados del acto 2 cargan una planta
válida, la Steam Deck al 120 y 140 % en los dos idiomas). Todo se corrigió:
- *Alto*: dos "Aceptar" seguidos compraban la finca (la ventana abría con el foco en Comprar). Ahora abre con el
  foco en Volver y la pausa corta del resumen, y Comprar pregunta antes ("Sí, comprar y mudarse").
- *Medios*: se podía salir caminando de la finca y caer al vacío (ahora tiene un borde y, si alguien cae, vuelve a
  la recepción); "se paga con N cajas" no era lo que tarda en recuperarse (ahora "cuesta lo que N cajas"); la misión
  de la finca quedaba antes de las 8 de contar de Colombia (ahora es la última del primer acto, el robot de la
  partida completa termina al llegar a ella y las órdenes de las demás quedaron como en la Fase 12; D-282).
- *Bajos*: el letrero de la máquina va al frente (el techo lo tapaba); "Cuarto frío lleno" tiene su ícono de caja
  llena; en la finca no hay temporadas de la calle (el skrei salía en la barra y el resumen); el tablero abre en el
  primer botón que se puede usar y, después de comprar, el foco queda en una compra y no en Cerrar; "Equipo completo"
  y "Dueño de la banda" piden una línea entera; un local de pescadería sin terminar se vende al mudarse (al 90 %) y la
  finca lo avisa; un botón que no alcanza dice cuánto falta; el título del tablero sin dos ":"; las pruebas que no
  probaban (la misión de la segunda línea, qué frenó la línea, la Steam Deck al 140 %, y el robot ahora carga la
  partida de verdad cada noche y la compara).

**Ronda 2: no pasó** (un medio y cinco bajos; todas las correcciones de la ronda 1 funcionan con teclado y mando de
verdad, el borde aguanta corriendo y saltando, las baterías en verde y sin cierres ni partidas dañadas). Todo se
corrigió (D-283):
- *Medio*: de noche en la finca, Tab abría el mapa de Colombia y dejaba comprar un local que no servía para nada
  (sin remesa y sin poder venderlo). Ahora en la finca Tab no hace nada en el resumen, la finca no abre el mapa
  aunque algo lo pida, y comprar un local desde la finca da un motivo ("Desde la finca en Noruega no se compran
  locales en Colombia").
- *Bajos*: la pregunta de la compra tiene su propio texto ("¿Está seguro? Pulse otra vez para comprar la finca y
  mudarse") y no repite el aviso del viaje de ida; al cerrar la ventana de la finca el foco vuelve a "Ver la finca"
  con la pausa corta (un segundo "Aceptar" ya no pasa el día); después de contratar, el foco pasa al botón que quedó
  en su lugar y no salta arriba de todo; "Equipo completo" dice "cada estación de una línea"; y las pruebas que
  faltaban: el borde se prueba corriendo contra los cuatro lados y una esquina, la versión más larga de la ventana
  de la finca (primer acto, local sin terminar y la pregunta hecha) en la Steam Deck al 140 % en los dos idiomas, y
  el ícono del cuarto frío lleno.

**Ronda 3: pasó** (sin altos ni medios; las baterías en verde, el robot sin errores, y probado con teclas y botones
de mando de verdad y con mutaciones: quitar cada corrección hace fallar su prueba). Los cuatro bajos se
corrigieron igual:
- Después de comprar la finca, el foco quedaba en "Ver la finca", que ya estaba escondido: ahora, después de la
  pausa corta (de verdad: el foco se da al terminar), va a "Siguiente día".
- Abrir y cerrar la ventana de la finca sin comprar volvía la elección de mañana a la pescadería: ahora solo cambia
  si se compró.
- En el tablero, al comprar el último nivel de una mejora (o de los camiones), el foco saltaba arriba de todo: ahora
  queda en el botón que ocupó su lugar, como al contratar.
- Las pruebas usan la tecla Tab de verdad en el resumen de la noche de la compra (todavía en la escena de Colombia)
  y en el primer acto (ahí sí abre el mapa), esperan la pausa antes de abrir y cerrar la ventana de la finca, y
  miran dónde queda el foco después de comprar.

### Pendiente
- Medir los FPS de la finca en el PC y en la Steam Deck (la Prueba de rendimiento suma la planta en la Fase 14,
  con MultiMesh, D-279). En el servidor, la finca con las dos líneas andando no pasa de unos 950 nodos.
- Sonidos propios de las máquinas (hoy usan los que ya había: caja registradora, monedas, fanfarria) y el arte final
  (Fase 15).
- Las compras de la primera hora quedaron más seguidas que la meta (una cada 45 a 50 s); si en la prueba de
  diversión se siente a demasiado, se suben los precios del valor de la caja.
- El robot de la partida completa (primer acto) no compra la finca: el del tycoon empieza al final del primer acto.
