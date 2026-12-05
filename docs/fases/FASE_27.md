# Fase 27: caras con gesto y el fondo de Girón (la otra mitad del aspecto 12)

> Rama `fase-27`. Sigue `docs/PROMPT_FASES_24_A_28.md`. Las reglas de siempre: pruebas en verde con pruebas nuevas para
> lo nuevo, todas las vistas bajo 450 llamadas de dibujo, las partidas viejas cargan (el formato no cambia), contenido
> congelado (solo arte). Todo lo medido con "jurado" es **simulado**.

## Resumen para el dueño

**Estado: cerrada sin llegar a la meta del jurado.** Las caras y el fondo de Girón están hechos y probados, pero el
reseñador de Steam (simulado) les dio **3,5 de 5** a las dos cosas en la tercera y última ronda (la meta era 4). De
cerca las expresiones se leen; a la distancia de juego (2 a 4 m) la cara mide unos 30 píxeles y el gesto lo siguen
llevando el cuerpo y el globo. Lo que falta quedó en `docs/beta/PROBLEMAS.md` (P-85 a P-88).

Qué cambió para el jugador:
- **Las personas tienen cara**: ojos con blanco, iris, pupila y brillo; párpados que **parpadean** cada pocos segundos;
  cejas más gruesas; boca más ancha con labio, dientes que se ven al hablar y cachetes que salen al sonreír. Antes los
  ojos eran dos puntos oscuros.
- **Seis caras según el ánimo**: tranquila (sonrisa leve), contenta al pagar (sonrisa con dientes y ojos en media luna),
  brava (ceño en V, ojos muy abiertos y, quieta, las manos en la cintura), impaciente (una ceja arriba, la boca torcida
  y la mirada a un lado), regateando (habla con las cejas arriba) y **triste** (nueva: el cliente que pasa de largo
  porque no hay lo que busca, con las cejas en techito y la cabeza gacha). De lejos el gesto se exagera un poco para que
  se lea.
- **Las gafas de ver son un marco** (antes, dos cajas celestes que tapaban los ojos): al exigente y al inspector se les
  ve el gesto.
- **El fondo de Girón es un pueblo colonial** (P-44): casas blancas con techo de teja, aleros, balcones de madera,
  puertas y ventanas, árboles, dos torres de iglesia y casas subiendo por la loma y el cerro. Antes eran cajas lisas.
- Nada de esto cuesta llamadas de dibujo: las cinco zonas quedan casi igual (258, 268, 245, 237 y 222; todas bajo 450).

**Qué tiene que hacer usted ahora**: decidir si se acepta el 3,5 de 5 o si se sigue con P-85 (que la cara se lea de
lejos) antes del lanzamiento. Cuando se rehaga el material de la tienda (una sola vez, con el código
final), ver "Material de la tienda que cambia" abajo.

## La meta
| # | Aspecto | Meta |
|---|---|---|
| 12 (mitad) | Arte | Los personajes con cara y gesto (ojos, cejas, boca y al menos tres expresiones según el ánimo del cliente), el fondo de Girón con forma; el reseñador de Steam da 4 de 5 o más a las capturas nuevas |

## Pasos
| Paso | Qué | Cómo se sabe |
|---|---|---|
| 1 | **Medir antes**: herramienta de capturas (retratos con cada expresión, la fila a la distancia de juego, Girón) y llamadas de dibujo de las cinco zonas | `docs/beta/medidas/fase27/antes/`; `tests/benchmark.tscn` |
| 2 | **Las caras**: ojos, párpados con parpadeo, cejas, boca y dientes; los ojos acompañan cada expresión; una expresión más (triste) | Prueba `fase27`; capturas |
| 3 | **El fondo de Girón** (P-44) | Prueba `fase27`; capturas |
| 4 | **Pruebas** (`tests/fase27_tests.gd`) | 0 fallos en todas |
| 5 | **Medir después** | `docs/beta/medidas/fase27/despues/`; llamadas de dibujo bajo 450 |
| 6 | **El reseñador de Steam (simulado)**, hasta 3 rondas | 4 de 5 o más |

## Lo hecho

### Paso 1: medir antes
- Herramienta nueva `tests/capturar_fase27.tscn` (uso: `captura_idioma=es xvfb-run -a -s "-screen 0 1280x800x24" godot
  --path . --resolution 1280x800 res://tests/capturar_fase27.tscn -- <carpeta> [retratos|fila|giron]`):
  - `1_retrato_<expresión>.png`: cinco clientes distintos (vecina, exigente con gafas, regateador, organizadora de
    bodas y turista con gafas de sol y sombrero) de cerca, con la misma expresión: neutra, contenta, brava,
    impaciente, regateando y triste;
  - `2_fila_barrio.png` y `2b_fila_cerca.png`: la fila del barrio desde la vista del jugador (uno regatea, dos están
    impacientes), a unos 2 a 4 m;
  - `3_giron_calle.png` (la toma de la tienda, `steam_giron`) y `3b_giron_fondo.png` (el otro extremo de la calle).
- Antes: ojos de dos puntos oscuros que no se movían, tres expresiones (sonrisa, enojo, boca abierta) que de lejos casi
  no se notaban; las gafas de ver tapaban los ojos; el fondo de Girón, cajas lisas azuladas.

### Paso 2: las caras (D-420 a D-424)
- `npc/npc_visuals.gd`, `_add_face`: cada ojo es un blanco aplastado sobre la cara (girado como la cara en ese punto),
  con iris café, pupila y un brillo; encima, el párpado de arriba (tres filas que siguen la curva del ojo) con la raya
  de las pestañas, y abajo el párpado de abajo. Cejas de 14 mm de alto pegadas a la frente; boca de 6 cm, más gruesa en
  el medio; dientes de arriba escondidos detrás de los labios que salen al abrir la boca.
- Siete formas de mezcla (`NpcVisuals.EXPRESSIONS`): sonrisa, enojo, boca abierta, **parpadeo**, **tristeza**, **ojos
  muy abiertos** y **de lado** (una ceja arriba, la boca torcida y la mirada a un lado; se sumó en la ronda 1 del
  jurado). Cada una dice dónde van la boca, el labio, los dientes, las cejas, los párpados, los cachetes y la mirada
  (`_face_shape`); lo que se mueve se vuelve a pegar a la cara.
- `npc/npc_animator.gd`: `face_targets` da los siete pesos de cada ánimo; el parpadeo (`_blink_amount`, `blink_weight`)
  cada 2 a 6 s, a veces doble, solo cerca de la cámara (9 m) y si la persona se anima en cada cuadro (D-422). De 3 a
  7 m de la cámara la expresión se exagera hasta 1,35 veces (`face_boost`, D-426). Quieta, la brava pone las manos en la
  cintura y la contenta ladea la cabeza.
- `npc/customer.gd`: ánimo "sad" para quien pasa de largo con "No hay lo que busco" (D-423); camina con la cabeza gacha.
- Gafas de ver: marco oscuro sin vidrio y patas; de sol: vidrios oscuros. Las dos 2 mm delante de lo más adelantado
  del ojo (D-424).
- Cuesta unos 1.000 vértices más por persona (6.550 en total) y ninguna llamada de dibujo.

### Paso 3: el fondo de Girón (P-44, D-425)
- `world/art/backdrop_kit.gd`, `_colonial_town`: en vez de las cajas de `_city`, en cada extremo de la calle dos filas de
  casas blancas de uno y dos pisos con techo de teja a dos aguas (unas con el hastial hacia la calle, otras con el
  faldón), alero, sombra bajo el alero, zócalo verde u ocre, puerta, ventanas (de noche se encienden, como antes) y
  balcones de madera en el segundo piso; la fila de atrás sobre una loma; árboles como los de la calle (tronco y copa de
  tres bolas), una torre de iglesia a cada lado cerca del eje de la calle (cornisas, campanario y cruz) y casitas en la
  ladera del primer cerro. El material de bruma no usa la luz: el sol y la sombra van pintados en los colores. En
  Girón la bruma llega a 0,62 en vez de 0,78 (el pueblo no queda lavado).
- Sigue en la misma malla "Far" (una llamada de dibujo). Las otras zonas no cambian.

### Paso 4: pruebas
- Batería nueva `fase27` (`tests/fase27_tests.gd`, 28 comprobaciones): las siete formas en una malla con un material;
  el parpadeo baja el párpado unos 3 cm de la malla y nada se va lejos; sonriendo el párpado de abajo sube, salen los
  cachetes, y bravo los ojos se abren; "de lado" mueve la mirada de los dos ojos al mismo lado y sube una ceja; lo que
  se mueve queda sobre la cara (sin flotar ni hundirse) y 2 mm detrás de las gafas; cada ánimo da su cara y las seis de
  las capturas son distintas; de lejos el gesto se exagera; el cliente sin lo que busca va triste y con la cabeza
  gacha; parpadea solo, el ojo vuelve a abrirse y lejos no parpadea; Girón tiene más de 30 techos, dos torres y árboles
  en una sola malla; el barrio sigue igual.
- De paso: la prueba del inglés de la Fase 18 fallaba desde la Fase 25 ("at the board" en dos avisos de la finca); ahora
  dicen "at the task board", como pide el glosario (D-374).
- `graficos` ya no pide exactamente tres expresiones (pide las de `NpcVisuals.EXPRESSIONS`).
- Todas las pruebas (sin elegir batería), con el código final: **4.529 bien y 0 fallos**.

### Paso 5: medir después
Prueba de rendimiento, 30 personas a la vista, calidad Media (`tests/benchmark.tscn -- <zona> 30 medio llena`, en el
servidor sin tarjeta de video y cargado con otras pruebas: los FPS solo sirven para comparar, y varían de una corrida
a otra):

| Zona | Llamadas de dibujo antes | Después | Triángulos antes | Después | FPS antes | Después | Memoria de video antes | Después |
|---|---|---|---|---|---|---|---|---|
| Barrio | 258 | 258 | 286.027 | 300.300 | 2,1 | 1,9 | 335 MB | 354 MB |
| Plaza | 268 | 268 | 404.432 | 431.292 | 2,1 | 2,0 | 356 MB | 392 MB |
| Girón | 245 | 245 | 849.352 | 883.044 | 1,5 | 1,6 | 344 MB | 363 MB |
| Floridablanca | 236 | 237 | 258.862 | 273.940 | 1,3 | 1,8 | 334 MB | 353 MB |
| Noruega | 222 | 222 | 257.310 | 271.989 | 2,3 | 1,9 | 335 MB | 355 MB |

- Medido con el código final (después de la ronda 2 del jurado). Las llamadas de dibujo quedan igual (Floridablanca,
  una más en el promedio de 120 cuadros) y todas bajo 450. Unos 14.000 a 34.000 triángulos más (las caras de 30
  personas y, en Girón, el pueblo del fondo). Los FPS del servidor quedan parecidos (promedio 1,86 antes y 1,84
  después; la máquina estaba cargada con otras pruebas y la diferencia es ruido). La memoria de video sube unos 20 MB
  (36 en la plaza): las cuatro formas de mezcla nuevas de 30 personas, unos 6.500 a 7.000 vértices cada una.
- Antes de la ronda 1 (seis formas) la misma medida dio 258, 268, 245, 236 y 222 llamadas y 1,9 FPS de promedio.
- Capturas en `docs/beta/medidas/fase27/despues/`.

### Paso 6: el reseñador de Steam (simulado)
Cada ronda la hizo un agente distinto (D-427), en una sesión aparte que no hizo el trabajo, mirando solo las capturas de antes
y después (la herramienta Agent no estaba en esta sesión: se usó una sesión remota por ronda, sobre la rama
`fase-27`). Están en `docs/beta/jurado/fase27/`.

| Ronda | Caras | Fondo de Girón | Lo más grave | Qué se arregló después |
|---|---|---|---|---|
| 1 (`caras_ronda1.md`) | 3 / 5 | 3 / 5 | De lejos las expresiones no se leen; impaciente y triste se parecen; cuerpos sin pose; el fondo sin balcones, con teja malva y lavado por la bruma | La forma "de lado" para la impaciencia; tristeza con ojos abiertos; de lejos la expresión se exagera; labio y cachetes; manos en la cintura (brava) y cabeza ladeada (contenta); Girón con balcones, torre al eje de la calle, loma, árboles como los de la calle y menos bruma; la herramienta arma las personas de nuevo para cada expresión (la bolsa de la compra se quedaba en la mano) y las capturas de antes se rehicieron con el código de antes |
| 2 (`caras_ronda2.md`) | 3,5 / 5 | 3 / 5 | De lejos la cara aporta poco; teja malva y bruma; la carpeta de la organizadora atravesaba a la vecina; cachetes como pegatinas; sin pose en triste y contenta | El gesto se exagera hasta 1,6 veces de 2,5 a 6 m; manos juntas en triste y brazos sueltos que se mecen en contenta; las manos ocupadas no van a la cintura; cachetes encogidos dentro de la cara en reposo; dientes en una franja; teja más naranja, alero y marcos de madera, menos bruma (0,5); encuadre más abierto |
| 3 (`caras_ronda3.md`) | **3,5 / 5** | **3,5 / 5** | De lejos (1:1) la cara casi no comunica; "regateando" parece "neutra" o "contenta"; las manos de los brazos cruzados flotan; el flequillo tapa cejas; en Girón los balcones y aleros no se ven a esa distancia | Nada (era la última ronda): va a P-85 a P-88 |

No vio en ninguna ronda caras que floten, ojos que atraviesen las gafas, el pelo o el sombrero, ni párpados fuera de la
cara (lo revisa también la prueba `fase27`).

## Material de la tienda que cambia
No se volvió a sacar (se hará una sola vez con el código final). Con las caras nuevas y el fondo de Girón cambian:
- **Las 10 capturas con la interfaz** (`tools/marketing/capturas_tienda.sh`): todas las que tienen clientes de cerca.
- **Las capturas sin interfaz** (`marketing/capturas/`, `tools/marketing/capture_marketing.gd`): sobre todo
  `steam_clientes`, `steam_carretilla`, `steam_giron` (el fondo nuevo) y `steam_feria`; también sirven de fondo a los
  íconos de los logros (`python3 tools/marketing/iconos_logros.py`).
- **Las escenas de las cápsulas** (`capture_capsula.tscn` calle y héroe, con la fila) y las imágenes que salen de ellas
  (`python3 tools/marketing/capsulas.py`).
- **El tráiler, los GIF y los clips** (`grabar_trailer.sh`, `gifs_tienda.sh`, `clips_redes.sh`): las tomas con gente
  cerca (la fila, el regateo, la venta) y la de Girón.
- La finca y la noche polar casi no cambian (la gente se ve de lejos).

## Pendiente
- **La meta del jurado (4 de 5) no se cumplió**: 3,5 en las caras y 3,5 en el fondo. Lo que falta, en
  `docs/beta/PROBLEMAS.md`:
  - P-85 (6 puntos): que la cara se lea a la distancia de juego (cejas y boca más grandes de lejos, una boca propia para
    regatear).
  - P-86 (4): detalles de cerca (regateo parecido a neutra, manos de los brazos cruzados, flequillo sobre las cejas, gafas
    de sol, cachetes).
  - P-87 (3): en Girón, balcones, aleros y ventanas que se vean de lejos; bruma más cálida.
  - P-88 (1): el encuadre de los retratos de la herramienta.
- Rehacer el material de la tienda con el código final (ver arriba).
- Los FPS en un PC de verdad (en el servidor solo se comparan: ver la tabla).
