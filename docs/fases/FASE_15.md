# Fase 15: la mayor empresa de pescado de Noruega (plan)

> Sigue a la [Fase 14](FASE_14.md). El diseño completo está en la [Fase 13](FASE_13.md) (secciones 3.1 a 3.12).
> Todos los números son provisionales hasta medirlos con el robot y el simulador. Rama `fase-15`, que sale de
> `fase-14`.

## Qué trae
- **Flota y acuicultura** (etapa 5): barcos propios y jaulas de salmón en el fiordo, para depender menos del
  mayorista y la subasta. **Cuotas blandas** solo para los barcos: lo que pasa de la cuota se compra en la subasta.
- **Exportadora** (etapa 6): barcos a otros mercados; Japón paga más por el salmón de calidad sushi.
- **Eventos con fecha**: el skrei (existe), la temporada de la gamba y la del cangrejo real, el **sol de medianoche**
  (días largos, más camiones) y la **noche polar** (auroras, menos luz, más demanda de ahumados).
- **El final**: "La mayor empresa de pescado de Noruega", con una escena de cierre y el **modo infinito** (se sigue
  jugando con todo).
- **Vender la empresa (socios)**: se abre con el complejo; al vender se vuelve a empezar **desde la finca** con
  socios que suben las ganancias (+2 % cada uno). Fórmula fijada con el robot (D-274). Un logro da socios extra la
  primera vez.
- **El robot juega el tycoon completo** y una **segunda partida después de vender la empresa**.
- **Clasificaciones de Steam** opcionales ("mayor ganancia en un día"), si hay App ID; no cambian el juego.
- **Arte y sonido finales** de la planta: máquinas, banda, bandejas, cajas, galpón, nave, muelle, barcos, jaulas,
  cabaña y fiordo con nieve y aurora; animaciones (rodillos, tapas, sierra, vapor y humo) y sonidos (motor de banda,
  enlatadora, sierra, vapor, montacargas, camión y gaviotas), solo con licencias CC0, CC-BY u OFL.
- **Medición en el PC** del dueño y en la Steam Deck.
- **Guardado**: socios, flota, jaulas y la partida nueva después de vender (con migración desde la Fase 14).

## Pasos
| Paso | Qué | Depende de | Tamaño |
|---|---|---|---|
| 0 | Línea base y lo que dejó pendiente la Fase 14 | — | Pequeño |
| 1 | Flota y acuicultura con cuotas blandas | 0 | Grande |
| 2 | Exportadora | 1 | Mediano |
| 3 | Eventos con fecha | 0 | Mediano |
| 4 | El final, la escena de cierre y el modo infinito | 2 | Mediano |
| 5 | Socios: vender la empresa y volver a la finca; la segunda partida del robot | 4 | Grande |
| 6 | Clasificaciones opcionales | 4 | Pequeño |
| 7 | Arte y sonido finales; medición en el PC y en la Steam Deck | 4 | Muy grande |
| 8 | Cierre: capturas, revisión independiente y documentos | 7 | Mediano |

## Pruebas (resumen)
- Los barcos y las jaulas traen pescado; pasar la cuota nunca deja la planta sin suministro.
- La exportadora vende con su precio y su mercado.
- Cada evento con fecha cae en su día y cambia lo que dice.
- El final se ve una sola vez y después se sigue jugando.
- Vender la empresa da los socios de la fórmula y deja una partida nueva desde la finca sin perder logros, récords
  ni la libreta; el robot juega esa segunda partida y la mide.
- Una partida de la Fase 14 carga en la 15 sin perder nada.

## Lo hecho

Rama `fase-15` (sale de `fase-14`, con las correcciones de su revisión). Decisiones nuevas: D-296 a D-303 y D-306.

| Paso | Estado | Qué quedó |
|---|---|---|
| 0 | ✅ | Base: partidas versión 4 con migración desde la 3; lo pendiente de la Fase 14 pasado a esta rama |
| 1 | ✅ (cambió) | La flota y la acuicultura como etapa 5: barcos con cuota blanda (premio por caja de las líneas de pesca hasta la cuota del día) y jaulas que suben la trucha y el salmón y les quitan la baja de la subasta (D-296); el muelle con sus barcos y jaulas en el fiordo |
| 2 | ✅ | La exportadora como etapa 6: rutas a Japón (salmón muy fresco), España (bacalao) y Estados Unidos (cangrejo real), con barcos de carga que suman cajas por día; el almacén y el barco de carga en la finca |
| 3 | ✅ | Temporadas de la planta (D-298): sol de medianoche, skrei, gamba, noche polar (con la aurora y menos luz) y cangrejo real |
| 4 | ✅ | El final (D-299): misión, logro y escena de cierre una sola vez; después se sigue jugando |
| 5 | ✅ | Vender la empresa a los socios desde el resumen de la noche, con doble confirmación (D-300); el simulador y el robot juegan la segunda partida |
| 6 | ❌ (decidido) | Sin clasificaciones de Steam: la regla del proyecto no deja mandar datos de los jugadores a internet (D-301) |
| 7 | ✅ (en parte) | Sonidos propios de la planta (D-302), la banda que avanza, el vapor, la sierra y la aurora; la finca llena con todo dentro del límite de dibujo (D-303). Los modelos finales de las máquinas quedan en gris mejorado (ver Pendiente) |
| 8 | ✅ | Capturas, documentos y revisión independiente (abajo) |

### Números medidos (simulador, `docs/balance/TYCOON.md`)
- La flota $6.000.000, la exportadora $15.000.000, la meta final un día de $7.500.000, socios con divisor 63.000.
- Llegada típica, jugador normal: la línea 8 el día 54 de la finca, la flota el 59, la exportadora el 69 y el final el
  78 (unas 13 horas de segundo acto). Al llegar al complejo la empresa ganó unos $6,3 millones: 10 socios.
- Segunda partida: con 10 socios (vendiendo en el complejo) el final llega el día 59; con unos 50 (vendiendo al
  final) el 35. Para tener el doble de socios hay que ganar cuatro veces más.

### Pruebas
- `tests/fase15_tests.gd` (batería `fase15`): las etapas 5 y 6, los barcos y la cuota, las jaulas, las rutas y sus
  barcos de carga, las temporadas de la planta, vender la empresa (socios, regalo, lo que se queda y lo que vuelve a
  cero), el final (una sola vez), las partidas versión 4 (con migración y datos dañados), el muelle y la exportadora en
  la escena, vender y el final desde el resumen, los menús nuevos en la Steam Deck al 120 y 140 % en los dos idiomas,
  y el arte y el sonido de la planta (incluida la aurora).
- Robot (`docs/balance/TYCOON_ROBOT.md`, cuarto caso): empieza en la exportadora (74 días del simulador), compra la
  ruta a Japón y dos barcos de carga, llega al final el día 133 (la escena sale esa noche), vende la empresa con 24
  socios y juega cinco días de la segunda partida, sin errores y con la partida guardada, cargada y comparada cada
  noche (versión 4). Mostró un error que se corrigió: después de vender, la primera misión pagaba millones con lo
  vendido por la empresa anterior (ahora los premios salen solo de los días de la empresa de ahora).
- Baterías en verde, 0 fallos: todas juntas 3.673 OK; `fase15` 1.578 OK, `fase14` 1.590 OK, `fase13` 1.656 OK,
  `fase12` 1.951 OK y `graficos` 1.702 OK. Todas juntas mostraron dos fallos que las de cada fase no tenían, ya
  corregidos: la descripción de la misión del final terminaba en paréntesis, y la prueba de que existe cada sonido
  leía como sonidos los nombres de las líneas de la lista de las máquinas (ahora lee el sonido de cada línea).

### Rendimiento (la finca llena con la flota, las jaulas y la exportadora; `tests/medir_finca.tscn`)
| Vista | Llamadas de dibujo |
|---|---|
| Galpón | 235 |
| Nave | 169 |
| Planta con muelle | 397 |
| Complejo | 256 |
| Patio de carga | 394 |
| Desde afuera | 400 |
| El muelle (flota y jaulas) | 83 |
| La exportadora | 83 |
| Vista desde arriba (B) | 373 |

Todas dentro del límite de 450 (D-094, D-120): sin unir las piezas fijas (D-303) la finca llena llegaba a 482. Los FPS
se miden en el PC de cada uno con la Prueba de rendimiento (en el servidor no hay tarjeta de video).

### Capturas (`docs/fases/fase15/`)
1. El muelle con los barcos y las jaulas. 2. El barco de carga. 3. La exportadora. 4. La oficina con la flota y la
exportadora. 5. La noche polar: el crepúsculo azul, la aurora y en la barra "Despejado" con la temporada. 6. El
resumen de la noche con lo exportado, la flota y el botón para vender la empresa. 7. La ventana de vender la empresa.
8. La escena del final.

### Pruebas para el dueño
- **El final**: modo moderador → La finca con todo desbloqueado. En la oficina, compre barcos, jaulas y las tres rutas;
  con un día de $7.500.000 o más de ganancia sale la escena del final esa noche (con el moderador la plata no falta,
  pero la ganancia del día hay que hacerla con la planta: mejore el valor de las líneas grandes).
- **Vender la empresa**: con el complejo comprado, en el resumen de la noche está "Vender la empresa (N socios)". Pide
  confirmar; al día siguiente la finca empieza de cero y cada caja paga más por los socios.
- **La noche polar**: cada 56 días de juego, ocho días de crepúsculo azul con la aurora sobre el fiordo (en la barra,
  "Despejado" en vez de "Soleado"). Con el moderador se puede ir directo a un día de la noche polar (por ejemplo el 89).

### Pendiente
- Medir los FPS de la finca llena (con la flota) en el PC mínimo y en la Steam Deck con la Prueba de rendimiento.
- Los modelos finales de las máquinas, la banda y los edificios (hoy en gris mejorado, con animaciones y sonido);
  el surtidor que camina con su montacargas; las gaviotas (hay el ambiente del puerto).
- Las clasificaciones de Steam, si el dueño las aprueba (D-301).
