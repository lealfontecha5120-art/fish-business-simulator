# Fase 14: la empresa crece (plan)

> Sigue a la [Fase 13](FASE_13.md), donde está el diseño completo del tycoon (secciones 3.1 a 3.12). Todos los
> números son provisionales hasta medirlos con el robot y el simulador. Rama `fase-14`, que sale de `fase-13`.

## Qué trae
- **Etapas 2 a 4**: la **nave** (bacalao y trucha), la **planta con muelle** (salmón y fletán, camiones de
  supermercados y restaurantes, contratos y túnel de congelado) y el **complejo industrial** (gamba nórdica y
  cangrejo real, jefe de planta, laboratorio de calidad e I+D). Cada una con su lote y su precio a la vista desde la
  finca.
- **Las otras seis líneas** con su máquina (tabla 3.3 de la Fase 13): secadero y saladero del bacalao (y el aceite de
  hígado), ahumadero y huevas de la trucha, fileteadora con rayos X y ahumadora del salmón, sierra del fletán, cocedor
  y peladora de la gamba, y tanques, cocedor y congelado del cangrejo real.
- **Especies nuevas** en `data/species/`: trucha, fletán, gamba nórdica y cangrejo real (el arenque llega en la 13),
  con modelo en gris, ícono y textos.
- **Personal**: el **surtidor** (montacargas) y el **jefe de planta** (empleados ×1,5 y días delegados).
- **Suministro**: la **subasta** del puerto con precios que cambian cada día (además del mayorista).
- **Ventas**: supermercados y restaurantes con precios por producto y temporada; **contratos opcionales** (fallar uno
  solo lo termina); el **restaurante con estrella** (×3, solo filete fresco); el **contrato con supermercado** que
  compra lo que sobra cada noche (al 70 %, con tope).
- **Grados de calidad**: normal, de primera (×2) y ejemplar trofeo (×5), que vienen en el suministro; el control de
  calidad los separa y la bandeja conserva su grado hasta la caja.
- **Subproductos**: harina de pescado, aceite de hígado y piel, en un tanque que se vende solo.
- **La libreta**: 8 especies × 3 grados, más productos y máquinas descubiertas.
- **Marca e I+D**: la marca de la empresa (más camiones y mejor precio) y un árbol chico (frío, empaque y marca, tres
  niveles cada uno). **Sello de calidad** (+10 % al precio, por inspecciones) y la misión **"Ojo de pescador"**.
- **Días delegados**: con el jefe de planta, un día se puede dejar en sus manos (60 % de la ganancia, sin eventos).
- **Velocidad del juego** (×1, ×2 y ×3) en la planta, como opción de accesibilidad.
- **Cámara**: pasarela elevada en la nave y la planta, vista desde arriba e "ir a la línea".
- **Rendimiento**: bandejas y cajas con MultiMesh y menos detalle en las máquinas lejanas; la Prueba de rendimiento
  recorre la planta llena (meta: 60 FPS en el PC mínimo y 40 en la Steam Deck, D-279).
- **Guardado**: grados, roles nuevos, etapas, contratos y la libreta (con migración desde la Fase 13).

## Pasos
| Paso | Qué | Depende de | Tamaño |
|---|---|---|---|
| 0 | Línea base y lo que dejó pendiente la Fase 13 | — | Pequeño |
| 1 | La nave: el lote, la compra, la escena y la cámara de la pasarela | 0 | Grande |
| 2 | Bacalao (secadero, saladero, aceite de hígado) y trucha (ahumadero, huevas); subproductos | 1 | Grande |
| 3 | Surtidor y cámara fría; subasta | 1 | Mediano |
| 4 | La planta con muelle: salmón, fletán, túnel de congelado, supermercados, restaurantes y contratos | 2, 3 | Muy grande |
| 5 | Grados, control de calidad, restaurante con estrella y la libreta | 4 | Grande |
| 6 | El complejo: gamba y cangrejo real, jefe de planta, laboratorio, I+D, marca, sello y días delegados | 5 | Muy grande |
| 7 | Velocidad del juego, vista desde arriba e "ir a la línea"; MultiMesh y medición | 6 | Mediano |
| 8 | Misiones, logros, robot y simulador; números medidos | 7 | Mediano |
| 9 | Cierre: capturas, revisión independiente y documentos | 8 | Mediano |

## Pruebas (resumen; el detalle se escribe al empezar cada paso)
- Cada etapa se compra solo con su precio y su requisito, y abre sus líneas.
- Cada máquina hace su producto con sus estaciones extra; su minijuego solo suma.
- El surtidor mueve cajas y repone; sin él la planta sigue funcionando más despacio.
- Los contratos se cumplen o terminan sin multa; el del supermercado respeta el tope (frescura 50 o más, hasta la
  mitad del cuarto frío, al 70 %).
- Los grados pasan de la bandeja a la caja y pagan ×2 y ×5; el restaurante con estrella solo acepta filete fresco.
- La libreta se llena y se guarda.
- Un día delegado paga el 60 % y no tiene eventos.
- Con la planta llena se cumple la meta de FPS en la medición.
- Una partida de la Fase 13 carga en la 14 sin perder nada.

## Lo hecho

Rama `fase-14` (sale de `fase-13` con las tres rondas de revisión de la Fase 13). Decisiones nuevas: D-284 a D-294, y D-295, D-304 y D-305 de las revisiones.

| Paso | Estado | Qué quedó |
|---|---|---|
| 0 | ✅ | Base: las correcciones de la Fase 13 pasadas a esta rama; partida versión 3 con migración desde la 2 |
| 1 | ✅ (cambió) | La nave con su lote, su portón con el precio, la ventana de compra y su edificio. En vez de la pasarela elevada: la vista desde arriba sin techos (B) e "Ir a la línea" desde la oficina (D-292) |
| 2 | ✅ | Bacalao (secadero y saladero) y trucha (ahumadero); el tanque de subproductos de cada línea se vende solo cada noche |
| 3 | ✅ (cambió) | La subasta del puerto (cada línea paga ±12 % según el día) y el surtidor como más capacidad del camión (D-288). La cámara fría es la investigación de frío del laboratorio |
| 4 | ✅ (cambió) | La planta con muelle: salmón (fileteadora) y fletán (sierra); un pedido por día y el restaurante con estrella (D-289); la inspección con su sello de calidad y la marca. Sin el contrato de lo que sobra (el último camión ya se lleva todo) ni un túnel de congelado aparte |
| 5 | ✅ | Grados de primera (×2) y ejemplar trofeo (×5) desde la nave; la libreta de 32 casillas con premio (D-293) |
| 6 | ✅ | El complejo: gamba y cangrejo real, el jefe de planta (operarios ×1,5), el laboratorio (D-294), días delegados desde el resumen (D-290) |
| 7 | ✅ | Velocidad del juego en la oficina (D-291), vista desde arriba sin techos (D-287), "Ir a la línea"; la finca llena dentro del límite de dibujo (D-285) y en la Prueba de rendimiento (D-286) |
| 8 | ✅ | Misiones 48 a 59 (con "Ojo de pescador") y logros 21 a 24; el simulador y el robot con las etapas; números medidos (D-284) |
| 9 | ✅ | Capturas, documentos y revisión independiente (abajo) |

### Números medidos (simulador, `docs/balance/TYCOON.md`)
- Etapas: la nave $20.000, la planta con muelle $120.000 y el complejo $600.000. Puertas desde la línea 3: 800 cajas
  de su línea la primera de cada etapa (bacalao $19.200, salmón $76.800, gamba $307.200) y 1.500 la segunda (trucha
  $72.000, fletán $288.000, cangrejo $1.152.000).
- Con cualquier llegada y jugador: la nave el día 11 o 12 de la finca, la planta el 29 o 30, el complejo del 48 al
  50 y la línea 8 el 55 o 56 (unas 9 horas y media). La espera más larga ahorrando para una puerta o una etapa es de
  1,9 a 2 días (unos 20 minutos; siempre hay una mejora para comprar si el jugador prefiere no ahorrar).
- Ganancia de un día (llegada típica): $13.600 el día 10, $36.400 el 20, $85.400 el 30, $251.000 el 40, $849.000 el 50
  y $3,6 millones el 60; el mejor día de los 80 ronda los $5,3 millones (millones, como dice la meta, solo con las
  ocho líneas).
- Antes de medir (los números del plan) la línea 8 llegaba el día 21 con $6 millones por día.

### Rendimiento (la finca llena: 8 líneas, 32 operarios, un minuto andando; `tests/medir_finca.tscn`)
| Vista | Llamadas de dibujo antes de optimizar | Después (medido de nuevo en la ronda 2) |
|---|---|---|
| Galpón | 405 | 239 |
| Nave | 243 | 163 |
| Planta con muelle | 701 | 419 |
| Complejo | 476 | 267 |
| Patio de carga | 713 | 428 |
| Desde afuera | 660 | 430 |
| Vista desde arriba (B) | — | 385 |

Todas dentro del límite de 450 (D-094, D-120). La segunda columna ya trae las marcas de grado de la ronda 1 (unas
pocas llamadas más) y la vista desde arriba, que antes no se medía. Los FPS se miden en el PC de cada uno con la Prueba de rendimiento,
que ahora tiene la finca llena como sexto recorrido (en el servidor no hay tarjeta de video).

### Pruebas
- `tests/fase14_tests.gd` (batería `fase14`): las líneas y las etapas, los grados y la subasta, los subproductos, los
  pedidos y la inspección, el surtidor, el jefe, la marca y el laboratorio, el día delegado, la libreta, la partida
  versión 3 (con migración desde la 2 y datos dañados), la escena con los edificios, los menús en la Steam Deck al
  120 y 140 % en los dos idiomas, la finca llena (MultiMesh, sin sombras bajo techo, letreros que se apagan lejos) y
  lo que mostraron las capturas (techos en la vista desde arriba, nombres de las etapas, el jefe contratado, "1 cajas").
- Robot (`docs/balance/TYCOON_ROBOT.md`), sin errores en los tres casos: desde el final del primer acto (la primera
  caja a los 6 s, la línea 2 a los 22 min), desde la nave (la compra a los 15 min y abre la línea 3) y desde el
  complejo (las ocho líneas, el jefe, un día delegado, cuatro pedidos y la libreta completa), con la partida guardada,
  cargada y comparada cada noche.
- Baterías en verde, 0 fallos (después de la ronda 3): `fase14` 1.525 OK, `fase13` 1.591 OK, `fase12` 1.886 OK y
  `graficos` 1.637 OK (con el sexto recorrido de la Prueba de rendimiento); todas juntas, antes de la revisión,
  3.502 OK.

### Capturas (`docs/fases/fase14/`)
1. Los lotes de las etapas desde afuera. 2. El portón de la nave. 3. La ventana de comprar la nave. 4. La nave por
dentro (bacalao y trucha). 5. La planta con muelle (salmón y fletán). 6. El complejo (gamba y cangrejo). 7. El patio
con todo. 8. La vista desde arriba sin techos. 9 y 10. La oficina con la empresa grande. 11. La libreta. 12. El
resumen de la noche con subproductos, pedido, libreta y el botón para el jefe de planta.

### Pruebas para el dueño
- **Todo de una vez**: modo moderador → La finca → con todo desbloqueado. Están las cuatro etapas y las ocho líneas.
  B muestra la planta desde arriba; Tab abre la oficina (las líneas con "Ir a la línea", la subasta y el pedido de
  hoy, la empresa grande, la velocidad ×1 a ×3 y la libreta). Contratando al jefe de planta en la oficina, al terminar
  el día el resumen tiene el botón "Que el jefe de planta lleve mañana".
- **Desde el principio**: modo moderador → La finca sin desbloquear, o una partida que llegue a la finca: comprar la
  nave en su portón (detrás del galpón) cuando estén abiertas las dos primeras líneas.

### Revisión independiente
**Ronda 1: no pasó** (seis medios y nueve bajos; sin cierres; las baterías en verde, el robot sin errores y las
llamadas de dibujo iguales a las del informe; la vista desde arriba, 381). Todo se corrigió (D-295):
- *Medios*: los grados de las bandejas y las cajas se perdían al cargar (ahora vuelven); una partida de la Fase 13
  con el arenque abierto dejaba la libreta en 31 de 32 (ahora la máquina de cada línea abierta queda anotada); el
  resumen de la noche con 8 líneas no cabía en la Steam Deck (ahora una fila por línea, letra chica y se desplaza con
  la rueda o el stick derecho); ×2 y ×3 aceleraban todo el motor (ahora solo la planta y el reloj, y se guarda); el
  portón no mostraba su precio hasta acercarse (ahora siempre, también al cambiar el idioma); nada decía que existe la
  vista desde arriba (ahora está en la ayuda de teclado y de mando, y al entrar un aviso dice cómo volver).
- *Bajos*: "%%" en el aviso del pedido; "1 cajas" y "1 días" en los grados y el sello; el día delegado gastaba
  casillas de la libreta sin pagar (ahora al 60 %); la oficina al máximo decía el nivel siguiente; el camión con
  surtidor perdía cajas al cargar; "Ir a la línea" deja al jugador frente al tablero, mirándolo; las pruebas que
  probaban poco (grados y máquinas al cargar, la velocidad, el resumen grande en la Steam Deck); y la sugerencia: las
  bandejas de primera y trofeo llevan una marca azul o dorada encima.

**Ronda 2: no pasó** (dos medios y cinco bajos; sin cierres; las baterías en verde y el robot sin errores). Todo se
corrigió (D-304):
- *Medios*: después de dejarle el día al jefe, el resumen de la noche no cabía en la Steam Deck al 140 % en español
  (el aviso del día delegado iba en un solo renglón y ensanchaba la ventana: ahora parte renglones, en la finca la
  columna de planear mañana es más angosta y el resumen se vuelve a acomodar con el aviso puesto); con teclado no se
  podían bajar los resultados largos (ahora Av Pág, Re Pág, Inicio y Fin; con el ratón, la rueda; con el mando, el
  stick derecho).
- *Bajos*: el aviso de la vista desde arriba esperaba detrás de otros avisos (ahora sale enseguida y se quita al
  volver); las pruebas probaban poco (ahora comparan ×1 con ×2, guardan y cargan con ×3, prueban el resumen después de
  delegar al 120 y 140 % en los dos idiomas, Av Pág y que la libreta del día delegado pague justo el 60 %); la tabla de
  rendimiento estaba vieja (medida de nuevo y con la vista desde arriba); "1 cajas" en el aviso del camión; nada
  explicaba las marcas azul y dorada de las bandejas (ahora lo dice la ventana de comprar la nave).
- *Observación y sospecha*: la oficina dice que la velocidad apura el reloj y la planta, no lo que uno hace a mano; y
  era cierto que al cargar el cuarto frío con la investigación de frío podía perder cajas (la investigación se lee
  después de las líneas): ahora el tope al cargar es el más alto posible, con su prueba.

**Ronda 3 (la última): pasó** (sin altos ni medios; cuatro bajos, corregidos después; D-305). Comprobó las
correcciones de la ronda 2 con capturas siguiendo el juego de verdad (el resumen después de delegar cabe en la Steam
Deck al 120 y 140 % en los dos idiomas; Av Pág, Re Pág, Inicio y Fin, la rueda y el stick desplazan; esas teclas no
chocan con nada; el resumen del primer acto no cambió; el cuarto frío no pierde cajas; las llamadas de dibujo
coinciden con la tabla). Los bajos:
- Al volver de la vista desde arriba se borraban todos los avisos que esperaban, y con un aviso importante en
  pantalla el de cómo volver no salía: ahora al volver se quita solo ese aviso (los demás siguen en su fila) y, si hay
  uno importante, el de cómo volver sale justo después.
- La prueba del día delegado no calculaba el 60 % esperado (ahora compara con $12 por casilla, el mínimo al 60 %).
- La prueba del resumen "en los dos idiomas" delegaba solo en español: ahora delega un día por cada idioma y tamaño de
  letra. La de ×2 contra ×1 mide también el trabajo de la planta, y la del aviso mira que los demás sigan en la fila.
- Un comentario fuera de lugar en `tests/medir_finca.gd`.

### Pendiente
- Medir los FPS de la finca llena en el PC mínimo y en la Steam Deck con la Prueba de rendimiento (D-279).
- El arte final de las máquinas, el surtidor caminando con su montacargas y los sonidos propios de cada máquina
  (Fase 15).
- La marca hoy sube el precio; "más camiones" del plan quedó en el surtidor. Un túnel de congelado como máquina
  aparte no se hizo (el frío lo dan el cuarto frío y la investigación de frío).
