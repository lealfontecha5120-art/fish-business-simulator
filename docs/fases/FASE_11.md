# Fase 11: arte "barrio alegre low-poly"

**Estado**: ✅ terminada (Pasos 0 a 9). Falta que el equipo la pruebe y la apruebe.
**Rama**: `fase-11` (sale de `fase-10`). No se une a `main` ni a `fase-10`: eso lo decide el equipo.
**Dirección de arte**: `docs/ESTILO.md`, aprobada con ajustes del equipo (paleta de 36 colores, tabla de escala, Baloo 2 + Nunito y referencias).
**Decisiones**: `docs/DECISIONES.md`, desde D-093, con las alternativas de cada una.

## Reglas de la fase
- **No cambia la jugabilidad**: reglas, balance, textos de juego, puntos de interacción y el espacio de los muebles en la rejilla quedan igual.
- **Cada paso cierra con**:
  - capturas de antes y después en `docs/arte/antes_despues/`;
  - todas las pruebas automáticas en verde;
  - la plaza llena con **450 llamadas de dibujo como máximo** (antes 380) y la calidad Baja liviana;
  - un commit por paso y este archivo al día.
- **Revisión de cada paso**: Claude mira las capturas y luego un subagente que no hizo el trabajo las compara con `docs/ESTILO.md`. Se corrige y se repite (hasta 3 rondas); si algo sigue peor, se vuelve atrás con git y se prueba otro camino.
- **Licencias**: solo CC0, CC-BY u OFL, anotadas en `docs/CREDITOS.md` antes de usarlas.

## Cómo se mide
- **Capturas**: `tools/arte/capturas_estilo.sh <carpeta> [lugares]` corre `tests/capture_estilo.tscn`.
  - Zonas (barrio, plaza, Girón, Floridablanca, Noruega): 4 vistas (puesto, mayorista, calle y tercera persona) en 4 condiciones (día 10:00, amanecer 6:15, lluvia y noche 20:00).
  - Interiores (local abandonado, pescadería, casa y local de la plaza): 1 o 2 vistas, de día y de noche.
  - El juego no tiene noche jugable (la jornada va de 6:00 a 14:00): "noche" muestra cómo se vería la escena fuera de la jornada, para el menú y los tráileres (D-095).
- **Rendimiento**: `tools/arte/medir.sh` corre `tests/benchmark.tscn` en Forward+ y en el respaldo OpenGL, con calidad Media y Baja (D-106):
  - **plaza "calle"**: 30 personas y la carretilla llena, con el tiempo a 8x como la medición de la Fase 9 (la del "380"): parte de la gente camina y se va. Aquí se revisa el límite de **450**;
  - **plaza "llena"**: las 30 personas a la vista (el peor caso). No puede subir más de 18 % sobre su referencia (lo mismo que de 380 a 450);
  - **barrio "calle"**.
  - Siempre igual: `--fixed-fps 60` y la misma gente (semilla). La cifra de llamadas de dibujo **incluye las de las sombras** (que también se muestran aparte).
- **Renderizador del servidor**: Vulkan por software (lavapipe), el mismo Forward+ que usa el jugador (D-093). Los FPS de este servidor no dicen nada del juego real (no tiene tarjeta de video): sirven las **llamadas de dibujo**, que no dependen del PC. Los FPS de verdad se miden con F3 en el PC del jugador (ver el Paso 8).

---

## Paso 0: preparar ✅

### Qué se hizo
- **Vulkan en el servidor**: se instaló el controlador de Vulkan por software para ver la luz como la ve el jugador (oclusión ambiental, brillo, sombras suaves). Antes las capturas salían con el respaldo OpenGL.
- **Herramienta de capturas** `tests/capture_estilo.gd` y el atajo `tools/arte/capturas_estilo.sh`: siempre las mismas vistas, hora y clima, para comparar antes y después.
- **94 capturas de "antes"** en `docs/arte/antes_despues/antes/` (1280×720, JPG): las 5 zonas en 4 condiciones (80) y los 4 interiores de día y de noche (14).
- **Medición** `tests/benchmark.gd`: ahora dice también los FPS, la calidad y el renderizador; acepta la calidad (`bajo`, `medio`, `alto`, `ultra`).

### Referencia de rendimiento (antes)
Promedio de 120 cuadros después de 300 de calentamiento, medido sobre el código del Paso 0.

| Escena | Renderizador | Calidad | Llamadas de dibujo (de ellas, sombras) | Objetos | Triángulos | FPS en el servidor (sin tarjeta de video) |
|---|---|---|---|---|---|---|
| Plaza "calle" | Forward+ | Media | **342** (158) | 1.223 | 138.000 | 4,1 |
| Plaza "calle" | Forward+ | Baja | 306 (122) | 1.186 | 121.000 | 5,0 |
| Plaza "llena" | Forward+ | Media | 589 (320) | 1.469 | 273.000 | 3,7 |
| Barrio "calle" | Forward+ | Media | 175 (67) | 1.063 | 55.000 | 1,8 |
| Plaza "calle" | OpenGL | Media | **345** | 1.223 | 138.000 | 5,3 |
| Plaza "calle" | OpenGL | Baja | 308 | 1.186 | 121.000 | 7,9 |
| Plaza "llena" | OpenGL | Media | 591 | 1.469 | 273.000 | 4,7 |

- El límite de la fase es **450** en la plaza "calle", en los dos renderizadores (D-094).
- El "380 de hoy" del pedido se midió en la Fase 9 en tiempo real. Al principio de esta fase, en tiempo real, salieron entre 339 y 423 según la corrida: cuánta gente alcanzaba a irse de la calle dependía de la velocidad del PC. Por eso la medición pasó a ser determinista (D-106); con ella la plaza da 342.

### Cómo se ve hoy (resumen de las capturas)
- **Zonas**: colores lisos y alegres, pero planos; fachadas sin relieve; el cielo y la luz son iguales en las 5 zonas (Noruega se ve como Bucaramanga).
- **Amanecer y "noche"** casi no cambian: el sol baja un poco y se pone más cálido.
- **Lluvia**: cielo gris y gotas; el suelo no se moja.
- **El piso de la plaza** y las aceras se ven casi blancos de día.
- **Interiores**: no cambian con la hora; luz plana y fondo oscuro detrás de las ventanas.
- **Interfaz** a 1280×720: el texto del HUD se lee con esfuerzo (tamaños de 13 a 21).

### Pendiente
- Nada del Paso 0.

### Problemas
- **Mediciones que cambiaban** entre corridas (±40 llamadas): la gente camina según el tiempo real y en un PC lento alcanza a irse de la calle. Se arregló con la medición determinista (D-106).
- **kenney.nl, itch.io, Quaternius, Poly Haven, ambientCG y Google Fonts** están bloqueados desde el servidor. Sí funcionan GitHub y sus archivos: las fuentes se bajaron del repositorio de Google Fonts y los modelos de Kenney de sus "Starter Kits" oficiales (D-097). Lo que falte se hace en el proyecto y se anota en la lista de descargas pendientes (al final de este archivo).

---

## Paso 1: base de arte ✅

### Qué se hizo
- **Paleta como datos**: `art/palette.tres` (36 colores con id, nombre y grupo) y `Palette.color("ocre")` para el código.
- **Herramienta de colores** `tools/arte/paleta_colores.py`: pasó **1.037 colores** (216 distintos) al más cercano de la paleta, medido en OKLab.
  - No tocó los **481 colores de juego** y otros que se quedan a propósito: especies, frescura, tipos de cliente, empleados, estados (bien o alerta, sucio o limpio, cabe o no cabe), resaltados, la luz y el cielo (Paso 4), la interfaz (Paso 7), la bandera, los colores de las fiestas y la piel.
  - Las **fachadas** solo usan el grupo de fachadas (saturación de 25 a 55 %), y en Noruega su propio grupo.
  - Dos cambios a mano: las lonas moradas de la plaza (a lila, no a gris) y el pantalón azul (a azul añil, no a hierro).
  - Informe: `docs/arte/informe_colores.md` y `docs/arte/informe_colores.png`.
- **Materiales base compartidos** en `art/materials/`: mate (0,85), barniz (0,45), vidrio (0,1) y acero (0,35, metal 0,6), más **hielo** (cama de hielo de la carretilla y bloque de hielo) y **agua** (el mar de Noruega).
  - Las mallas unidas hacen una parte por material usado: lo que es todo mate sigue costando una llamada de dibujo.
  - Muebles, bloques, carretilla, caneca, tabla, teléfono y escritorio de domicilios usan estos materiales.
- **Tabla de escala en el código** (`art/art_scale.gd`):
  - techos de los interiores a **3,0 m** (antes 3,5 y 3,2), paredes a 3,0 m y lámparas debajo;
  - puertas de **2,1 m**: dobles de 1,6 m en los locales, sencilla de 0,9 m en la casa, 0,9 m en el barrio y Noruega, portones de 1,6 m en Girón;
  - la puerta que se compra es un hueco de 2,1 x 0,9 m con marco y muro encima (antes, hueco de 0,7 m y 2,25 m).
  - La cámara de tercera persona ya no se pega al techo (esfera de 20 cm).
- **Texto en 3D** (`art/art_text.gd`), letras rasterizadas con mipmaps y contorno grueso (D-117, D-123):
  - letreros de 30 cm en Baloo 2;
  - indicaciones de 14 cm en Nunito;
  - globos de **7 cm** (también los nombres de objetos, como la caneca) (D-099);
  - "de cerca" de 4 cm para la pizarra de precios y el avance en la tabla (D-100).
  - El letrero del mayorista pone "Pescados del Magdalena" debajo, en tamaño de indicación.
- **Interfaz**: Baloo 2 en títulos y botones, Nunito en el resto (también el HUD). Escala de 5 tamaños (48, 34, 26, 22, 20): **nada por debajo de 20**. Antes había 16 tamaños, de 13 a 48.
- **Sombras sin escalones** en Media: atlas de 4096, 4 cortes, 45 m, bordes suaves y cortes mezclados. Baja no cambia.
- **Bordes**: FXAA en Baja; MSAA 2x en Media y 4x en Alta y Ultra.
- **Créditos**: `CREDITOS.md` pasó a `docs/CREDITOS.md`, con las fuentes registradas antes de usarlas. El juego muestra Baloo 2, Nunito y el texto completo de su licencia OFL en Créditos; el juego exportado incluye los archivos de licencia.
- **Medición determinista** (D-106): `--fixed-fps 60`, la misma gente y el tiempo a 8x en la escena "calle" (igual que la medición del "380"); escena "llena" con las 30 personas a la vista.

### Pruebas nuevas (`tests/fase11_tests.gd`)
- La paleta tiene 36 colores en 5 grupos; los bloques de las escenas usan colores de la paleta.
- Especies, tipos de cliente y empleados siguen teniendo cada uno su color; dañado y fresco se distinguen.
- Los 4 materiales tienen sus valores; hielo y agua tienen material propio; las mallas hacen una parte por material.
- En los 3 interiores: techo a 3,0 m, puertas de 2,1 m y 0,9 o 1,6 de ancho, nada atraviesa el techo, la cámara de tercera persona queda bajo el techo en cualquier ángulo, y los clientes entran por el hueco de la puerta.
- El jugador pasa por la puerta que se compra y el marco choca.
- Todos los textos 3D de las 5 zonas y los 3 interiores usan uno de los tamaños.
- Ningún texto de la interfaz (menú principal, HUD, menús de la calle, pausa, créditos, cómo jugar, metas, cuentas, teclas y opciones) mide menos de 20, y todos usan Baloo 2 o Nunito.
- Sombras y bordes de cada calidad; créditos con la licencia de las fuentes.

### Rendimiento (después del Paso 1, versión final)
| Escena | Renderizador | Calidad | Llamadas de dibujo (sombras) | Antes | Cambio |
|---|---|---|---|---|---|
| Plaza "calle" | Forward+ | Media | **279** (110) | 342 (158) | −18 % |
| Plaza "calle" | Forward+ | Baja | 209 (39) | 306 (122) | −32 % |
| Plaza "llena" | Forward+ | Media | **425** (170) | 589 (320) | −28 % |
| Barrio "calle" | Forward+ | Media | 158 (65) | 175 (67) | −10 % |
| Plaza "calle" | OpenGL | Media | **283** | 345 | −18 % |
| Plaza "calle" | OpenGL | Baja | 211 | 308 | −31 % |
| Plaza "llena" | OpenGL | Media | **429** | 591 | −27 % |

- Con los 4 cortes de sombra en Media, al principio la plaza subió a **529** (las sombras se duplicaron). La sombra simple por persona (D-109) la bajó.
- El límite de 450 se cumple en la escena "calle" (la de la Fase 9) y también en la "llena" (D-120).
- Baja quedó más liviana que antes.

### Revisión independiente (3 rondas)
Un revisor que no hizo el trabajo comparó las capturas de antes y después con ESTILO.md.
- **Ronda 1: no pasa** (16 hallazgos). Se corrigió:
  - los letreros del mayorista y la ferretería quedaban tapados por el toldo: ahora van al borde del toldo (D-111);
  - 6 torres de Floridablanca quedaron azul cielo (sin ventanas): pasaron a cal blanca;
  - el mar de Noruega se veía casi blanco: agua con rugosidad 0,35 (D-115);
  - los interiores se quemaban: lámparas a 1,0, techos en acera, el local de la plaza con piso de adoquín y paredes crema (D-114);
  - "SE VENDE · $450.00" era más ancho que la fachada: ahora en dos líneas;
  - manchas negras en la B, el 8 y el $ de las letras MSDF: letras rasterizadas (D-117);
  - marco gris alrededor de la puerta del local: el dintel y las jambas llevan el material de la pared; excepción escrita a "no cambian las colisiones" (D-112);
  - los equipos de la pescadería se perdían en cal blanca: zinc, bandejas de hielo y pizarra verde (D-119);
  - botones con letra pequeña y títulos en Nunito: botones en Nunito 800, títulos en Baloo 2 (D-118);
  - la paleta aprobada pasa un poco la regla de saturación: excepción escrita (D-116);
  - suelos sin contraste en Noruega, Floridablanca y Girón; puntos negros en las esquinas del local; el paral atravesaba el aviso; el letrero se veía a través del menú.
- **Ronda 2: no pasa**. Se corrigió:
  - el globo de tres líneas se salía por arriba en el barrio y chocaba con la guía del primer día: los globos van anclados justo sobre la cabeza (D-122) y la guía bajó a la esquina inferior izquierda, compacta (D-121);
  - las letras rasterizadas habían perdido el contorno: contorno 2,5 veces más grueso y globos a 96 px (D-123);
  - el piso de Girón y el muelle de Noruega quedaban casi blancos: adoquín y roca;
  - las esquinas del local mostraban puntos claros: los postes llevan el material de la pared;
  - todo se volvió a capturar con la versión final, en las 4 condiciones.
- **Ronda 3: **pasa**, con dos arreglos hechos antes de guardar el paso: en la fila de la tienda el globo de los puestos impares empieza encima del globo del vecino de adelante, y los nombres de objetos (lista de tareas, teléfono) llevan un contorno más fino, que de lejos no se come la letra. Quedan anotados para pasos siguientes: la guía naranja contrasta poco sobre pisos claros (Paso 7) y los globos de clientes muy cercanos se cortan en el borde de la pantalla.**

### Pendiente
- La guía del HUD y el resto de la interfaz se rediseñan en el Paso 7.
- La luz de cada zona (mañana, mediodía, tarde, noche) y los interiores sin fondo negro son del Paso 4.
- FISKEHALLEN, el nombre de la lonja de Noruega, usa el tamaño normal de letrero: se ve pequeño en una bodega tan grande (Paso 3).

- La calle empedrada de Girón usa Roca, del grupo de Noruega: D-110 solo deja exclusivos de Noruega los colores nórdicos (rojo falu, ocre nórdico y blanco nórdico).
- En la ronda 3 las tres escenas de la medición bajaron 16 llamadas de dibujo y 162 objetos. Vino con los cambios del texto 3D de esa ronda (globos a 96 px y anclados sobre la cabeza); no se encontró la causa exacta. Las mediciones siguientes se comparan con estos valores.
- Capturas finales del paso: `docs/arte/antes_despues/paso1/` (hojas de antes y después de día de cada lugar y algunas pantallas de la interfaz).

### Problemas
- **No se pudo instalar** la herramienta para quitar los contornos cruzados de las fuentes variables (para volver a las letras MSDF): se usan letras rasterizadas (D-117).
- Las capturas de la ronda 2 se tomaron con versiones mezcladas del código; en la ronda 3 todo se volvió a capturar al final.

---

## Paso 2: corte vertical, el barrio terminado ✅

### Qué se hizo
- **Kit de fachadas propio** (`world/art/facade_kit.gd`) sobre las 24 casas del barrio, en la cara que da a la calle (D-124):
  - zócalo de color, cornisa o **alero de teja** con canecillos;
  - **ventanas con reja** de hierro (o postigos de madera), con marco y alféizar, en cada piso (3 m por piso);
  - **puertas de madera** con tableros y marco (las de las tiendas, con cortina metálica);
  - **balcones** con baranda y puerta-ventana en los pisos de arriba (en las tiendas, nunca sobre el letrero); los pisos se cuentan con el alto de cada casa;
  - **tanques de agua** y **varillas** en las terrazas;
  - **letreros pintados a mano** con el oficio y, debajo, el nombre propio de la tienda (PANADERÍA La Espiga, DROGUERÍA San Francisco, TIENDA Don Pacho…), en letras azul noche sobre tableros claros (D-137), y **toldos de lona** a rayas;
  - nada detrás del local en venta ni de la ferretería; lo que sale de la fachada a la altura de la gente tiene choque;
  - las medidas se toman desde la acera (puertas de 2,1 m, antepecho de 0,9 m) y todo va en una malla por trozo de 24 m, con sombra y en material mate (D-136).
- **Objetos de la calle** (`world/art/street_props.gd`): postes de concreto con cruceta, transformadores y cables de luz (los cables no proyectan sombra, D-129), **motos estacionadas** (Kenney, convertidas a la paleta, D-125), materas con matas junto a las puertas, cajas de fruta y dos guayacanes amarillos de copa ancha. Nada en el carril por donde caminan los clientes.
- **Carretilla nueva** (`world/art/cart_visual.gd`) en todas las zonas: bandeja de acero con borde de madera, **ruedas redondas con radios**, patas y manijas de tubo, sombrilla de gajos naranja y blanco con el palo derecho al frente, fuera de la bandeja; la lona no da sombra sobre el pescado (D-133). El triciclo y el puesto fijo también se rehicieron. La bandeja no cambia de tamaño ni de altura (D-130).
- **Camión nuevo del mayorista** (`world/art/truck_visual.gd`, D-126): cabina con capó, parabrisas, farolas y espejos; furgón con franja y puertas traseras; seis ruedas redondas; guacales de madera con hielo y pescados. Mismo choque.
- **Pescados nuevos de las 9 especies** (`fish/fish_visual.gd`), hechos en el proyecto:
  - silueta propia por especie: la cachama alta y redonda con aletas negras, el bagre largo con bigotes y puntos, la caballa con rayas onduladas y pínulas, el salmón con manchas y aleta adiposa, el bacalao con su bigote y tres dorsales, la mojarra y el pargo con aleta de espinas en serrucho, el bocachico con las puntas de la cola oscuras;
  - piel mojada que brilla sin parecer metal (D-133); la carne cortada es mate; las aletas de los lados van pegadas al cuerpo, y las manchas, las rayas y la línea lateral, pegadas a la piel;
  - **acostados de lado**, como en el hielo de una pesquería: desde arriba se ve la silueta de cada especie. Se apoyan en el hielo de la carretilla y de las vitrinas, o sobre su forma de choque en la tabla y en el piso; en la carretilla cada columna mira a un lado (D-131);
  - **postas acostadas con el corte hacia arriba** (piel, carne, espina en cruz, vetas en anillos y la carne oscura junto a la piel) y **filetes** que se afinan de la cabeza a la cola, con una franja de piel del color de la especie y vetas (el de salmón, coral con líneas blancas) (D-132).
- **Luz y cielo del Paso 4, solo en el barrio** (`art/zone_look.gd`, `art/looks/barrio.tres`):
  - sol dorado en la mañana, neutro al mediodía y cálido en la tarde; el cielo y la luz ambiente también cambian con la hora; con lluvia el sol casi no da sombra (D-135);
  - tono AgX con más saturación (D-128); neblina de distancia suave (más espesa con lluvia);
  - oclusión ambiental desde Media; brillo solo en lo que brilla;
  - **nubes** de cúmulos (propias, D-127);
  - fuera de la jornada (la "noche" de las capturas), cielo de noche y luz de luna.

### Pruebas nuevas (`tests/fase11_tests.gd`)
- El barrio tiene el kit de fachadas (ventanas, puertas, letreros y toldos) y los objetos de la calle (postes, motos, matas); nada de la calle queda en el carril de los clientes; las puertas viejas ya no se dibujan pero siguen chocando.
- Cada piso de arriba tiene su fila de ventanas, hay balcones y cada letrero lleva el nombre propio de la tienda.
- La carretilla y el camión nuevos conservan su choque y la bandeja sigue a la misma altura.
- El barrio tiene su ambiente y nubes; la mañana es más dorada que el mediodía; a las 20:00 es de noche; hay neblina y el tono AgX.
- Cada especie mide su largo real; la cachama es alta y el bagre bajo y con bigotes; el pescado brilla y no proyecta sombra; el entero va acostado y se apoya en su choque; las postas van con el corte hacia arriba y no brillan como metal; en la carretilla los pescados se acuestan sobre el hielo y al sacarlos vuelven a apoyarse en su choque.

### Rendimiento (después del Paso 2, versión final)
| Escena | Renderizador | Calidad | Llamadas de dibujo (sombras) | Paso 1 | Cambio |
|---|---|---|---|---|---|
| Plaza "calle" | Forward+ | Media | **272** (105) | 279 (110) | −3 % |
| Plaza "calle" | Forward+ | Baja | 204 (36) | 209 (39) | −2 % |
| Plaza "llena" | Forward+ | Media | **418** (165) | 425 (170) | −2 % |
| Barrio "calle" | Forward+ | Media | 224 (109) | 158 (65) | +42 % |
| Barrio "calle" | Forward+ | Baja | 151 (36) | — | — |
| Plaza "calle" | OpenGL | Media | **276** | 283 | −2 % |
| Plaza "calle" | OpenGL | Baja | 206 | 211 | −2 % |
| Plaza "llena" | OpenGL | Media | **422** | 429 | −2 % |
| Barrio "calle" | OpenGL | Media | 229 | — | — |

- El barrio sube por el kit de fachadas y los objetos de la calle. La primera versión llegó a 262 llamadas (141 de sombras); con el kit en un solo material y una malla por trozo con sombra (D-136) quedó en 224 llamadas (109 de sombras), con los triángulos de 33 mil a 186 mil (los detalles del kit también dan sombra).
- La plaza sigue dentro del límite de 450 (272 en "calle" y 418 en "llena"). Le quedan 32 llamadas de margen en la escena "llena": el kit de cada zona se mide (llamadas y triángulos) antes de guardarlo.
- Baja sigue más liviana que antes (barrio 151, plaza 204).
- El servidor no tiene tarjeta de video: los FPS que da la medición (de 2 a 20, según cuántas cosas corrían a la vez) no dicen nada del PC del jugador. Los FPS de verdad se miden en el PC (Paso 8).

### Revisión independiente (3 rondas)
Un revisor que no hizo el trabajo comparó las capturas de antes y después con ESTILO.md. Como es la muestra del estilo para las otras zonas, la revisión fue más estricta.
- **Ronda 1: no pasa** (17 hallazgos). Se corrigió:
  - el pescado de la carretilla no se contaba (un montón gris azulado): la lona de la sombrilla ya no da sombra, el hielo es más blanco y menos transparente (D-133), y la capa de arriba se apoya en el grueso real del pescado de abajo, corrida 7 cm para que se vea el de abajo (D-134); en las vitrinas igual;
  - el pescado de la tabla de picar se veía de punta: ahora queda atravesado frente al jugador (solo gira el dibujo);
  - el palo de la sombrilla atravesaba la lona: ahora va inclinado hasta el remate;
  - el balcón tapaba el letrero de la PANADERÍA: las tiendas ya no llevan balcón en el segundo piso;
  - DROGUERÍA casi no se leía (letras blancas sobre azul cielo): los tableros claros llevan letras oscuras, con contraste de 4,5 a 1 o más, y el naranja, el dorado y el turquesa de la interfaz ya no van en toldos, tableros, flores ni placas (D-137);
  - las motos eran 1,5 veces más grandes que una real y dos se atravesaban: ahora miden 0,82 × 1,09 × 2,0 m y están separadas; la medida se corrigió en CREDITOS.md (D-138);
  - la luz nueva oscurecía y enfriaba el barrio: sol más fuerte, ambiente casi neutro y exposición 1,2; las fachadas al sol pasan de 63–66 % a 74–76 % de brillo (D-135);
  - el amanecer se veía como "hora azul": el cielo y el ambiente cambian con la hora (horizonte dorado hasta las 8:30, cálido desde las 12:30); el asfalto del amanecer pasa de 67 % a 22 % de saturación. Se capturan también las 8:30 y las 14:00 (D-135);
  - con lluvia había sombras duras de sol: el sol baja a 0,12 y la luz ambiente sube (D-135);
  - las llamadas de dibujo del barrio subieron 66 %: el kit va en dos mallas por trozo (D-136), de 262 a 222;
  - el guayacán parecía un hongo: copa de varias esferas ocre con poco verde;
  - las nubes parecían pastillas: más altas, más redondas y con un poco del color del horizonte;
  - cajas de fruta: la de arriba se apoya en las dos de abajo y la fruta gira con su caja;
  - medidas del kit desde el nivel de la acera (puertas de 2,1 m, antepecho de 0,9 m); las casas angostas solo llevan zócalo y cornisa; cada balcón tiene su puerta-ventana;
  - la comparación de AgX y ACES quedó en `docs/arte/antes_despues/paso2/agx_vs_aces.jpg`, y el barrio se mide también en Baja y en OpenGL.
- **Ronda 2: no pasa** (9 hallazgos). Lo de la ronda 1 quedó resuelto (pescado sobre hielo blanco, tabla, luz y horas del día, lluvia, letreros, motos). Se corrigió:
  - al medir las fachadas desde la acera, 11 casas perdieron el piso de arriba y quedó 1 balcón: los pisos se cuentan con el alto de la casa, y una prueba pide una fila de ventanas en cada piso de arriba y balcones (76 ventanas y 8 balcones);
  - las ventanas sin sombra parecían calcomanías: el kit va en una malla por trozo, con sombra; cuesta lo mismo que dos mallas (224 llamadas contra 225) (D-136);
  - el pescado parecía de cromo y las aletas de arriba quedaban paradas: menos metal (0,1), aletas pegadas al cuerpo, y manchas, rayas y línea lateral sobre la piel (D-133);
  - letreros: letras azul noche en todos los tableros y, debajo, el nombre propio de la tienda (D-137);
  - el palo de la sombrilla parecía clavado en el pescado: va derecho al frente de la carretilla, fuera de la bandeja (D-133);
  - el guayacán parecía un racimo de panes: copa baja y ancha de muchas esferas pequeñas;
  - en las casas angostas quedaba la puerta vieja: ya no se dibuja (si cabe, va la de madera);
  - además: filetes que se afinan de la cabeza a la cola, con su franja de piel; pescados en los guacales del mayorista; hojas de pescados capturadas de nuevo (las de la ronda 2 eran viejas).
- **Ronda 3: pasa**, con dos cosas que se hicieron antes de guardar el paso: los nombres de las tiendas se repetían y solo salían 4 de los 8 (ahora cada tienda toma un nombre distinto de la lista, barajada con semilla fija, y una prueba lo revisa), y todo se volvió a capturar con el código final. También se arregló: en las vitrinas la capa de arriba se corre 6 cm hacia el fondo (asoma el lomo del pescado de abajo, D-134), los aisladores de los postes dejan el turquesa de la interfaz y el disco de hojas del guayacán ya no asoma como un plato. Quedan anotados: los triángulos del barrio pasaron de 136 mil a 186 mil con las sombras de los detalles (no es un límite de la fase, pero hay que medirlos en cada zona), y desde la vista del puesto el palo de la sombrilla parece entrar en el montón de pescado (es la perspectiva: está fuera de la bandeja).

### Pendiente
- La ferretería y el local en venta siguen siendo bloques: el local abandonado y los adornos se rehacen en el Paso 3.
- Ventanas encendidas de noche (Paso 4) y el fondo de la calle (cerros, Paso 5).
- El farol negro viejo junto a los postes nuevos de concreto: los faroles se rehacen con los adornos del Paso 3.
- Para copiar el kit a otras zonas: nombres de tienda propios de cada zona y sin repetir, pisos por zona (Floridablanca tiene de 5 a 7), una malla por trozo con sombra, letras azul noche y colores de la interfaz fuera de la decoración, y medir llamadas de dibujo y triángulos antes de guardar.
- Capturas finales del paso: `docs/arte/antes_despues/paso2/` (antes y después del barrio en las 4 condiciones y por hora, las otras zonas con la carretilla y los pescados nuevos, la pescadería, las hojas de pescados y la comparación de AgX con ACES).

### Problemas
- Medir las fachadas desde la acera le quitó el piso de arriba a 11 casas (ronda 2): faltaba una prueba de pisos; ahora la hay.
- Algunas capturas de las rondas 2 y 3 eran anteriores al último cambio del código; al final se volvió a capturar todo.
- El servidor no tiene tarjeta de video: los FPS se miden en el PC del jugador (Paso 8).

---

## Paso 3: reemplazo de assets ✅

### Qué se hizo
- **Personas nuevas** (`npc/npc_visuals.gd`, D-139), hechas en el proyecto:
  - cada persona es **una sola malla con esqueleto** (cadera, pecho, cabeza, piernas, brazos y antebrazos): una llamada de dibujo por persona en vez de cinco, y los huesos sirven para las animaciones del Paso 6;
  - estatura al azar de **1,58 a 1,82 m** (dentro de la tabla de escala, 1,55 a 1,85; se escala el modelo y la cápsula de choque no cambia), con piel, pelo, peinado, falda, pantalón o bermuda y colores al azar; el aspecto sale de un azar propio con semilla fija, así que la gente del juego aparece donde y cuando aparecía antes (D-150);
  - **ropa y cosas por tipo**: la vecina o el vecino habitual con bolsa de mercado, el restaurantero con chaqueta de chef y delantal blanco, el turista con bermuda, morral, cámara y gafas de sol, el regateador con bigote y barriga, el exigente con gafas y manga larga, la organizadora de bodas con falda, carpeta y ramo de flores, la influenciadora con celular y gafas de sol, el ayudante con delantal verde y botas oscuras, el aseador con delantal, botas y balde, el inspector con chaleco, tabla y gafas, el domiciliario con casco y caja, y el ladrón con capucha; el pescadero del jugador con delantal y botas (el sombrero de cada tipo sigue igual);
  - la sombra la proyecta una cápsula sencilla (la malla con huesos no proyecta: costaba demasiados triángulos en la plaza llena);
  - las personas quietas no mueven sus huesos, y las que están a más de 30 m se animan 5 veces por segundo (D-147);
  - el globo de texto sigue anclado encima de lo más alto de cada persona.
- **Kit propio por zona** (D-140), sobre los bloques de cada escena (el choque y el lugar de todo se quedan iguales; mallas por trozos de 24 m; solo techos, aleros y balcones proyectan sombra):
  - **Plaza** (`world/art/plaza_kit.gd`): techo de láminas de zinc con cerchas de hierro y canales, columnas con capitel que terminan bajo la cercha, **puestos de madera con lona a rayas** y flecos, cajas con **montones de frutas y verduras** de pocas caras que sobresalen del borde (D-147), zócalo de baldosa azul cielo, ventanas altas y el letrero de la plaza;
  - **Girón** (`world/art/giron_kit.gd`): casas blancas de cal con **tejas de barro** de media caña, aleros con canecillos, ventanas de madera con barrotes torneados, balcones, portones con tableros, la **iglesia** con campanarios, arcos, cruces y un remate de fachada entre las torres con el nombre en una placa pintada, y la **calle empedrada**: piedras planas de dos tonos en hiladas trabadas que se apagan a 40 m (D-148);
  - **Floridablanca** (`world/art/floridablanca_kit.gd`): torres con **ventanas en cada piso** (marcos de aluminio), placas de entrepiso, balcones con baranda, avisos de los locales del primer piso, remates en las terrazas y el centro comercial con fachada de vidrio;
  - **Noruega** (`world/art/noruega_kit.gd`): **casas de tablas** rojo falu, ocre y blanco con esquineros y base de piedra, techos a dos aguas con frontón, ventanas blancas con cruz, puertas de madera, el **muelle de tablas** de dos tonos casi iguales, en trozos de 6 m que se apagan a 18 m (D-144, D-148) y la lonja, con FISKEHALLEN en letrero grande (D-149).
- **Puesto del mayorista y de la ferretería** (`world/art/stall_visual.gd`, D-146) en la plaza, Girón, Floridablanca y Noruega: mostrador de tablas con borde de zinc, cajas de icopor con hielo y pescados (en la ferretería, tabla de cuchillos y nevera de icopor), báscula con reloj, toldo de rayas con faldón y flecos sobre sus parales, y el nombre en un tablero (antes flotaba). El choque y el punto de uso no cambian.
- **Adornos** (`world/art/decor_kit.gd`, D-141): árboles con copa de esferas (la copa se corre si choca con un toldo o un letrero), bancas con tablas y espaldar, faroles con brazo, **botes** con proa, borda y cabina, bolardos y montones de nieve.
- **Local abandonado** (D-142): bolsas de basura amarradas, cajas de cartón rotas, manchas de un solo polígono irregular (también en la pescadería), grietas en zigzag, **baldosas partidas** con grietas, **vidrios rotos** con grietas en estrella y **telarañas** en las esquinas mientras quede suciedad (se van al terminar la limpieza). La baldosa nueva queda como el resto del piso.
- **Muebles con detalle** (`world/build/furniture_visual.gd`, D-143), dentro de su espacio en la rejilla; con rotación 0 el frente mira hacia el cuarto, y los de más de 16 piezas se unen en una malla por material (D-145): vitrinas con perfiles, nevera de exhibición con repisas y productos que se ven por el vidrio, cuarto frío con el motor encima, congelador, mesa de acero con entrepaño, caja registradora con teclado, lavaplatos con grifo; en la casa, cama con almohadas, sofá con cojines, comedor con cuatro sillas, estufa con fogones y horno, nevera de dos puertas y biblioteca con libros.
- **Herramienta de captura de personas** (`tests/capture_gente.tscn`): un cliente de cada tipo, los empleados, el inspector, el domiciliario, el ladrón y el pescadero.

### Pruebas nuevas (`tests/fase11_tests.gd`)
- Cada persona es una malla con esqueleto, la cápsula de choque no cambia y el globo va encima; las estaturas quedan entre 1,55 y 1,85 m; cada tipo lleva sus cosas (morral del turista, chaqueta del chef, casco del domiciliario); el aspecto no gasta el azar del juego.
- Cada zona tiene su kit; los bloques que se dibujan de nuevo conservan su choque.
- En el local abandonado la suciedad tiene forma propia (baldosas partidas, vidrios rotos, manchas de un polígono) y hay telarañas hasta que se limpia todo.
- Los muebles tienen su detalle (biblioteca con libros, comedor con sillas, nevera con productos, estufa con fogones), el frente mira hacia el cuarto y los grandes se unen en pocas mallas.
- El puesto del mayorista de las 4 zonas tiene su dibujo, se apoya en parales y conserva el choque; la ferretería tiene su puesto.
- Los pedazos de las baldosas rotas se ven desde arriba (ninguna cara al revés).

### Rendimiento (después del Paso 3, versión final)
| Escena | Renderizador | Calidad | Llamadas de dibujo (sombras) | Paso 2 | Cambio | Triángulos |
|---|---|---|---|---|---|---|
| Plaza "calle" | Forward+ | Media | **226** (116) | 272 (105) | −17 % | 205 mil |
| Plaza "calle" | Forward+ | Baja | 152 (41) | 204 (36) | −25 % | 172 mil |
| Plaza "llena" | Forward+ | Media | **283** (163) | 418 (165) | −32 % | 265 mil |
| Barrio "calle" | Forward+ | Media | 207 (107) | 224 (109) | −8 % | 188 mil |
| Barrio "calle" | Forward+ | Baja | 135 (35) | 151 (36) | −11 % | 120 mil |
| Plaza "calle" | OpenGL | Media | **236** | 276 | −14 % | 205 mil |
| Plaza "calle" | OpenGL | Baja | 154 | 206 | −25 % | 172 mil |
| Plaza "llena" | OpenGL | Media | **293** | 422 | −31 % | 265 mil |
| Barrio "calle" | OpenGL | Media | 212 | 229 | −7 % | 188 mil |

- Las llamadas de dibujo bajan en todas las escenas: cada persona es una sola malla (antes cinco piezas, D-139) y los kits unen los bloques de cada zona en trozos de 24 m. La plaza "llena" queda en 283, muy por debajo del límite de 450.
- Los triángulos de la plaza suben por el techo de zinc, las cerchas, los puestos y la fruta (en la ronda 1 la fruta sola sumaba unos 200 mil; con montones de pocas caras, D-147, quedan 265 mil en la escena "llena").
- Interiores (llamadas de dibujo de cada vista, con la herramienta de capturas): casa amoblada, sala 81 y cocina 88; pescadería con muebles, clientes y pescado, 95; local abandonado, 66 y 81.
- Baja sigue más liviana que antes (plaza 152, barrio 135).
- Las dos líneas de la plaza en Media con Forward+ son la medición final (con los arreglos de la ronda 2); las de Baja, OpenGL y el barrio son de la ronda 2 (los arreglos solo tocan la plaza y cambian poco).

### Revisión independiente (3 rondas)
Un revisor que no hizo el trabajo comparó las capturas de antes y después con ESTILO.md.
- **Ronda 1: no pasa** (12 hallazgos, uno alto). Se corrigió:
  - los muebles nuevos quedaban de espaldas contra la pared (estufa, neveras, biblioteca, lavaplatos, TV): con rotación 0 el frente mira hacia el cuarto, y una prueba lo revisa (D-145);
  - el mayorista de la plaza, Girón, Floridablanca y Noruega seguía hecho de bloques y su nombre flotaba: puesto propio, con el nombre en un tablero (D-146);
  - la fruta de la plaza sumaba unos 200 mil triángulos y los 59 esqueletos movían sus huesos en cada cuadro: montones de pocas caras, y las personas quietas o lejanas se animan menos (D-147);
  - las baldosas y los vidrios rotos eran cajas y las manchas parecían monedas: baldosas partidas, vidrios con grietas en estrella y manchas de un solo polígono, también en la pescadería;
  - cada pieza de un mueble era un objeto (la biblioteca costaba unas 127 llamadas de dibujo): los de más de 16 piezas se unen en una malla por material (D-145), y la casa y la pescadería amobladas se miden;
  - Girón no tenía empedrado y la iglesia no salía en las capturas: empedrado de dos tonos (D-148), la copa del árbol se corre del toldo y del letrero, y hay una vista nueva de la iglesia;
  - la columna de la plaza asomaba por el techo con una cruz negra: termina bajo la cercha, con capitel;
  - la fruta casi no se veía y el zócalo era muy fuerte: montones que sobresalen de la caja, colores de la paleta y zócalo azul cielo;
  - personas: ramo para la organizadora de bodas, delantal verde para el ayudante, botas oscuras, cinturón delgado, pelo bajo los gorros y el calvo sin la mancha;
  - Noruega: las tablas del muelle se apagan a 30 m (D-148) y FISKEHALLEN tiene su decisión de letrero grande (D-149);
  - la gente usaba el azar del juego (cambiaba dónde salía cada persona): azar propio con semilla fija (D-150);
  - documentación: la lista de descargas pendientes quedó al final de este archivo, la moto del domiciliario quedó anotada y se corrigió el comentario de las sombras de las personas.
- **Ronda 2: no pasa** (10 hallazgos, ninguno alto). Se corrigió:
  - las baldosas rotas no se dibujaban (las caras estaban al revés y solo se veía el fondo oscuro): ahora se ven los pedazos, y una prueba revisa las caras;
  - el puesto del mayorista de la plaza flotaba (la escena no tiene parales): salen de las esquinas del mostrador, y una prueba revisa que los 4 puestos se apoyen y conserven su choque;
  - la nevera de la tienda no mostraba repisas ni productos: ahora es hueca por delante y se ven por el vidrio;
  - "Catedral de San Juan" flotaba encima de la iglesia y lo cortaban las torres: la iglesia tiene un remate de fachada entre los campanarios y el nombre va en una placa pintada sobre él, en dos líneas, por encima de los techos de las casas;
  - 15 lonas de la plaza usaban el turquesa y el dorado de la interfaz: pasan a azul cielo y ocre (D-137);
  - el muelle de Noruega seguía haciendo ondas: las tablas van en trozos de 6 m que se apagan a 18 m, con dos tonos casi iguales;
  - colores nórdicos en la plaza y en la báscula: terracota, coral y ocre (D-110);
  - faltaban dos pruebas anunciadas: el aspecto de las personas no gasta el azar del juego, y el puesto del mayorista conserva su choque;
  - el portón de la iglesia asomaba por una rendija entre dos casas: una puerta que queda dentro de otra casa ya no se dibuja;
  - además: las baldosas ya cambiadas quedan como el resto del piso, y la ferretería de las 4 zonas tiene el mismo puesto (mostrador, toldo con parales, tablero, tabla de cuchillos y nevera de icopor, D-146).
- **Ronda 3: pasa**, con tres detalles que se arreglaron al cerrar el paso: los soportes del tablero del puesto colgaban bajo el faldón del toldo (se quitaron: el tablero se apoya en el borde del toldo), las capturas guardadas eran de la ronda 2 (se cambiaron por las finales) y unas líneas de la documentación no coincidían con lo hecho (muelle, rendimiento final y D-146).

### Pendiente
- **Moto del domiciliario**: no hay modelo (el Car Kit de Kenney no se pudo bajar); el domiciliario sale a pie, con casco y caja.
- Los balcones de Girón a 2,6 m y el alféizar de las ventanas de Noruega a 1,6 m vienen de los bloques de las escenas (son el choque: no se tocan).
- Personas encimadas en la fila de la tienda y en Floridablanca: viene de antes de la fase (lógica de la fila, no del arte).
- Los globos de las personas muy cerca de la cámara se cortan en el borde de la pantalla (Paso 7).
- Lo que lleva el pescadero flota a su lado, sin manos (Paso 6).
- La ferretería del barrio (un frente de tienda, no un puesto) y el local en venta siguen como bloques; en el local abandonado, la fuga de la tubería y el tablero eléctrico siguen siendo cajas (no estaban en el plan del paso).
- La "noche" de las zonas se ve como el día y los interiores tienen fondo oscuro (Paso 4).

### Problemas
- No se pudo bajar ningún pack (kenney.nl responde 403): las personas, los muebles, los botes y las frutas se hicieron en el proyecto con la paleta (ver "Descargas pendientes", al final).
- Capturas finales del paso: `docs/arte/antes_despues/paso3/` (antes y después de las 4 zonas de día y de los interiores, la gente y la iglesia de Girón).

---

## Paso 4: luz y postproceso en todas las zonas ✅

### Qué se hizo
- **Ambiente propio por zona** (`art/looks/<zona>.tres`, D-151), todas a partir de la luz aprobada del barrio (D-135: sol fuerte, luz ambiente casi neutra, 35 % del cielo, exposición 1,2):
  - el sol cambia de color y de fuerza con la hora (mañana dorada, mediodía neutro, tarde cálida), y el cielo y la luz ambiente también (horizonte dorado al amanecer, cálido al final de la jornada);
  - plaza y Girón cálidas como el barrio (Girón con el sol más dorado); Floridablanca algo más neutra, con un poco de neblina de ciudad;
  - **Noruega más fría**: cielo pálido, sol blanco azulado y un poco más débil, luz ambiente azul, más neblina de mar y menos saturación;
  - neblina de distancia suave (más espesa con lluvia); con lluvia el sol casi no da sombra y sube la luz ambiente;
  - nubes de cúmulos altas y redondas en todas las zonas;
  - tono AgX; brillo (glow) solo en lo que brilla.
- **Calidades** (D-152): oclusión ambiental (SSAO) desde Media; luz rebotada (SSIL) solo en Alta y Ultra; en Baja nada de esto.
- **Interiores** (`world/renovation/renovation_site.gd`, D-153): detrás de las ventanas hay luz de día (no fondo negro), el vidrio limpio o cambiado brilla un poco con la luz del día (el roto del local abandonado sigue oscuro con sus grietas) un poco con el color del cielo, tono AgX con exposición 1,1, una luz de día suave junto a cada ventana y otra bajo el techo, lámparas con cable, pantalla y bombillo que brilla (cuelgan del techo) y una sonda de reflejos para el vidrio (desde Media).

### Pruebas nuevas (`tests/fase11_tests.gd`)
- Cada zona tiene su ambiente; la luz de Noruega es más fría que la de Bucaramanga.
- Girón tiene ambiente, nubes y tono AgX; oclusión desde Media, SSIL en Alta y Ultra, y nada caro en Baja.
- En los interiores hay luz de día detrás de las ventanas, el vidrio limpio brilla y el roto no, hay lámparas con bombillo que se esconden con el techo, luz que entra por las ventanas y la sonda de reflejos solo desde Media; al abrir un interior en Alta ya tiene oclusión y luz rebotada.

### Rendimiento (después del Paso 4, versión de la ronda 2)
| Escena | Renderizador | Calidad | Llamadas de dibujo (sombras) | Paso 3 | Cambio | Triángulos |
|---|---|---|---|---|---|---|
| Plaza "calle" | Forward+ | Media | **227** (116) | 226 (116) | 0 % | 220 mil |
| Plaza "calle" | Forward+ | Baja | 150 (39) | — | — | 185 mil |
| Plaza "llena" | Forward+ | Media | **284** (163) | 283 (163) | 0 % | 280 mil |
| Barrio "calle" | Forward+ | Media | 207 (107) | — | — | 188 mil |
| Barrio "calle" | Forward+ | Baja | 135 (35) | — | — | 120 mil |
| Plaza "calle" | OpenGL | Media | **231** | — | — | 220 mil |
| Plaza "calle" | OpenGL | Baja | 152 | — | — | 185 mil |
| Plaza "llena" | OpenGL | Media | **288** | — | — | 280 mil |
| Barrio "calle" | OpenGL | Media | 212 | — | — | 188 mil |

- Una llamada de dibujo más que al cierre del Paso 3 (las nubes de cada zona). Todo lejos del límite de 450; la calidad Baja sigue liviana.

### Revisión independiente (3 rondas)
Un revisor que no hizo el trabajo comparó cada captura con la del final del Paso 3 (mismos assets) y midió brillo y saturación.
- **Ronda 1: no pasa** (12 hallazgos, ninguno alto). Se corrigió:
  - las lámparas de los interiores flotaban en el modo construir: cuelgan del techo y se esconden con él;
  - al abrir un interior no había oclusión (Media) ni luz rebotada (Alta) hasta cambiar una opción: la calidad se vuelve a aplicar al armar su ambiente, con una prueba;
  - bajo el techo de la plaza todo quedaba gris: más luz ambiente (0,78), un poco más cálida;
  - en Girón la cal en sombra se veía gris lila: ambiente casi neutro y exposición 1,25;
  - Noruega quedaba lavada: menos neblina (0,006) y saturación 1,1;
  - en los interiores no se leía la luz de día: el vidrio de las ventanas brilla un poco con el color del cielo, exposición 1,1 y una luz suave bajo el techo;
  - el piso terracota de la plaza se quemaba por la tarde: es de adoquín, como el pasillo;
  - Noruega tiene su propio amanecer y atardecer (horizonte rosado pálido, ambiente frío);
  - al amanecer las sombras quedaban café: ambiente de amanecer más neutro en la plaza, Girón y Floridablanca;
  - las mismas nubes salían en el mismo sitio en todas las zonas: semilla propia por zona; con lluvia son grises; en Noruega, más altas y lejanas;
  - quedan como decisión (D-151, D-153): no hay ventanas encendidas de noche (no hay noche jugable) y las vitrinas siguen en barniz.
- **Ronda 2: no pasa** por una regresión nueva: el brillo de luz de día del vidrio también se ponía en los vidrios rotos del local abandonado (dejaba de verse el vidrio oscuro con grietas de D-142). Los 12 hallazgos de la ronda 1 quedaron resueltos o cerrados con decisión. Se corrigió: el vidrio brilla solo cuando está limpio o se cambia (al cargar, si la tarea ya estaba hecha, y al terminarla), con prueba; y esta tabla de rendimiento quedó con la medición de la ronda 2.
- **Ronda 3: pasa.** Los vidrios rotos vuelven a ser oscuros con su grieta (contraste 4,6:1, como al final del Paso 3), los limpios conservan su luz y no hay regresiones. Nota menor que se corrigió en el texto: el vidrio que brilla es el limpio o cambiado.
- Antes y después: `docs/arte/antes_despues/paso4/` (cada zona a las 4 horas y en las condiciones del paso, y el local abandonado).

---

## Paso 5: profundidad ✅

### Qué se hizo
- **Cerros de Bucaramanga en crestas continuas** (`world/art/backdrop_kit.gd`, D-154) a los cuatro lados de cada zona, en tres capas de lomas suaves, y **siluetas bajas de ciudad** al fondo de cada calle.
- **Material de bruma** (`art/materials/cerros.gdshader`): lo lejano no usa la luz ni la neblina de la escena; se aclara con la distancia hacia el color de la neblina, y el ciclo del día lo tiñe (`DayCycle.tint_backdrop`): con lluvia casi se pierde, al amanecer va tibio y de noche oscuro.
- **Noruega**: montañas de roca con nieve a los dos lados del fiordo, y el agua del fiordo sigue hasta el pie de las montañas de la otra orilla.
- **Marcas del piso** (D-155): pasos de cebra (en el barrio, en los huecos del eje) y tapas de alcantarilla, baldosas de 1 m encima del pasillo de la plaza, el bordillo del empedrado de Girón (las piedras ya las pone el kit, D-158) y las losas del muelle de Noruega, con juntas anchas y suaves.
- **Variedad en la calle**: palmas entre los árboles de Floridablanca y de Girón, en el mismo lugar y con el mismo choque del árbol (D-157).
- **Sin niveles de detalle generales** (D-156): se probaron y no ahorraban nada medible; desvanecían piezas grandes desde los extremos de las zonas.

### Pruebas nuevas (`tests/fase11_tests.gd`)
- Cada zona tiene cerros o montañas (en una malla sin sombra), siluetas de ciudad (menos Noruega) y marcas en el piso.
- Los cerros usan el material de bruma con el color de la neblina de la zona.
- Nada se desvanece con la distancia salvo el empedrado de Girón y las tablas del muelle; las montañas del muelle de Noruega no se desvanecen y el agua llega a la otra orilla.
- Floridablanca y Girón tienen palmas.

### Rendimiento
Se mide otra vez con los cerros nuevos en la ronda 2 de la revisión (la primera versión sumaba 2 llamadas de dibujo: plaza llena 292 de 450).

### Revisión independiente (4 rondas)
Un revisor que no hizo el trabajo comparó las capturas con las del Paso 4 y midió brillo, saturación y llamadas de dibujo.
- **Ronda 1: no pasa** (2 hallazgos altos y 10 más). Se corrigió:
  - los cerros iban al revés de la perspectiva aérea (más oscuros y nítidos que lo cercano, con caras en sombra) y no cambiaban con la lluvia ni la hora: ahora son crestas continuas con un material de bruma por distancia que tiñe el ciclo del día;
  - el nivel de detalle hacía desaparecer las montañas de Noruega y no ahorraba nada medible: se quitó (D-156);
  - las baldosas de la plaza quedaban debajo del pasillo: van encima, cada 1 m, en su color;
  - los pasos de cebra se cruzaban con el eje, las motos y el pasto: en el barrio van en los huecos del eje, lejos del camión y las motos; en Floridablanca no van;
  - las montañas de Noruega flotaban sobre una franja gris: el agua del fiordo sigue hasta la otra orilla;
  - las juntas del muelle se deshacían a media distancia: más anchas y suaves;
  - las siluetas de ciudad no se veían: van bajas al fondo de cada calle;
  - el choque de la copa encima de las palmas queda anotado en D-157 y los comentarios del kit corregidos.
  - Queda pendiente (anterior a este paso): los bloques de la zona de pruebas del barrio tapan el pie de los cerros al fondo de la calle.
- **Ronda 2: no pasa.** De día el fondo ya funcionaba (cerros en capas más claros con la distancia, agua hasta la otra orilla, nada se desvanece), pero salieron dos fallos altos nuevos. Se corrigió:
  - de noche el fondo brillaba más que la escena (el material no recibe la luz de la luna): de noche su color queda al 10 %, como siluetas un poco más oscuras que el horizonte, con prueba;
  - la nieve de las montañas cercanas de Noruega parpadeaba (coincidía con la punta de roca): un poco más ancha y alta;
  - con lluvia los cerros quedaban más claros que el cielo: la bruma va hacia el color del horizonte del cielo;
  - las juntas de la plaza y del muelle (cajas de 3 mm) salían oscuras según el ángulo: ahora son rectángulos planos, igual que las rayas de las cebras;
  - costura entre el agua cercana (con olas, Paso 6) y la lejana: el agua lejana usa el mismo material de olas;
  - de día los cerros quedaban grises: la primera capa es más verde y la bruma llega un poco más lejos;
  - la cebra de x=24 quedaba bajo la rampa de pruebas: pasa a x=32 (otro hueco del eje).
- **Ronda 3: no pasa, por poco.** La noche, la nieve, las juntas y el agua quedaron resueltas; de día los cerros seguían grises y más claros que el cielo (la bruma iba hacia el color de la neblina, más claro que el cielo detrás de las crestas). Se corrigió: la bruma va hacia el color del cielo a la altura de las crestas (horizonte mezclado a la mitad con el cenit), la primera capa es más verde (verde colonial al 85 %) y la bruma máxima baja a 0,78. Medido en Girón: cerro 172 de luminancia y 27 % de saturación contra 180 y 27 % del cielo; con lluvia 154 contra 151 (casi se pierde); de noche, siluetas oscuras. La cebra pasa a x=8 (frente a la ferretería, lejos de la zona de pruebas).
- **Ronda 4: pasa.** De día los cerros son lomas en capas más oscuras que el cielo y más claras lejos, con menos contraste que lo último de la calle; con lluvia se funden con el cielo; de noche son siluetas oscuras. La cebra queda en un sitio libre.
- Antes y después: `docs/arte/antes_despues/paso5/`.

### Pendiente
- De noche las siluetas de ciudad al fondo de las calles quedan algo más claras que el cielo (se pueden oscurecer o darles ventanas encendidas).
- La primera capa de cerros es azul verdosa; si se quiere un verde más evidente, bajar la mezcla con el cielo solo en esa capa.
- Los bloques de la zona de pruebas del barrio siguen al fondo de la calle.
- El viento mueve las copas enteras (no se doblan desde el tronco).

---

## Paso 6: animación y partículas ✅

### Qué se hizo
- **Personas** (`npc/npc_animator.gd`, D-161): al caminar se mueven la cadera, el pecho y la cabeza; quietas respiran, cambian el peso de pierna y a ratos miran a un lado. Gestos por su ánimo (solo dibujo, leen lo que el juego ya sabe): impaciente cruza los brazos y mira el reloj, al regatear explica con la mano, al pagar estira la mano y se va con su **bolsa**; contenta se despide y enojada niega con la cabeza. El ayudante corta, el aseador trapea y el inspector anota. Lejos de la cámara (más de 30 m) se animan 5 veces por segundo.
- **Manos de primera persona** (`player/fp_hands.gd`, D-160): aparecen mientras se trabaja, con la herramienta de ese trabajo (escamador, cuchillo, macheta, papel, esponja, rodillo, llana, llave), al ritmo del trabajo.
- **Contorno de lo que se mira** (`art/focus_outline.gd`, D-159): borde claro alrededor de lo que se puede usar mientras se mira.
- **Viento, olas y botes** (`art/materials/viento.gdshader`, `agua_olas.gdshader`, `bote.gdshader`, D-162): se mecen las copas, las palmas, los toldos, la sombrilla de la carretilla y los banderines (más con lluvia); el agua de Noruega tiene olas y los botes suben y bajan.
- **Partículas** (`world/art/ambient_fx.gd`, D-163): escamas que brillan al escamar, vapor frío y gotas del hielo de la carretilla, salpicaduras de lluvia alrededor del jugador, pétalos que caen de los guayacanes, humo en las chimeneas de Noruega, moscas y polvo en el local sucio, y polvo o espuma al limpiar.
- **Aves** (`world/art/birds.gd`, D-164): palomas en el andén del barrio y en la plaza, gaviotas en el muelle; salen volando cuando el jugador se acerca.

### Pruebas nuevas (`tests/fase11_tests.gd`)
- El contorno sale en lo que se mira y no en el pescado de adentro ni en el vidrio; vuelve el material de siempre al mirar otra cosa.
- Las manos solo se ven al trabajar y con la herramienta del trabajo.
- El ánimo de los clientes sale de su estado (tranquilo, impaciente, regateando, contento, enojado) y los gestos cambian la pose; al pagar se van con la bolsa.
- El barrio tiene palomas que huyen, viento en copas, toldos y sombrilla, pétalos, vapor y gotas del hielo, y salpicaduras con lluvia; Noruega tiene olas, botes que se mecen, gaviotas y humo; el local sucio tiene moscas y polvo, y al limpiar sale polvo.

### Rendimiento (después del Paso 6, copia de integración)
| Escena | Renderizador | Calidad | Llamadas de dibujo (sombras) | Paso 5 | Cambio | Triángulos |
|---|---|---|---|---|---|---|
| Plaza "calle" | Forward+ | Media | **237** (121) | 235 (121) | +1 % | 220 mil |
| Plaza "calle" | Forward+ | Baja | 158 (41) | 155 (41) | +2 % | 187 mil |
| Plaza "llena" | Forward+ | Media | **325** (190) | 292 (168) | +11 % | 310 mil |
| Barrio "calle" | Forward+ | Media | 224 (116) | 209 (107) | +7 % | 228 mil |
| Barrio "calle" | Forward+ | Baja | 146 (37) | 137 (35) | +7 % | 136 mil |
| Plaza "calle" | OpenGL | Media | **241** | 239 | +1 % | 220 mil |
| Plaza "calle" | OpenGL | Baja | 160 | 157 | +2 % | 187 mil |

- La plaza llena sube 33 llamadas (las sombras de la gente que se mueve y las manos), lejos del límite de 450. Se vuelve a medir en el proyecto al cerrar el paso.

### Revisión independiente
- **Ronda 1: no pasa** (1 hallazgo alto y 11 medios). Se corrigió:
  - el agua de Noruega salía oscura y sin brillo: la normal de las olas quedaba hacia abajo (ahora hacia arriba, con más contraste en las crestas);
  - las manos sacaban la herramienta equivocada en la renovación (nombres de tareas distintos): ahora con los de verdad y una prueba; la llave se quitó (tubos y cables son minijuegos);
  - la bolsa de la compra se montaba sobre la de fique: va en la mano libre, o la compra entra en la bolsa de fique;
  - mirar el reloj, la brava y el pago no se leían: reloj delante del pecho con la cabeza hacia la muñeca, manotazo al aire y un billete en la mano;
  - el aseador y el ayudante trabajaban sin herramienta: trapero con el balde en el piso y cuchillo; la tabla del inspector queda delante para anotar;
  - el contorno casi no se veía y no era de la paleta: dorado moneda; ahora crece desde el centro (cerrado en las esquinas de las cajas) y la copia del material se hace al mirar;
  - faltaban capturas: manos en la tabla, contorno en la carretilla y el pescado, regateo y palomas volando (`tests/capture_juego_p6.tscn`);
  - las palomas atravesaban las fachadas: suben en vertical y se van a lo largo de la calle, con alas plegadas y sombrita;
  - las manos eran de cajas y la macheta tapaba el centro: brazos redondos, mano izquierda abierta, macheta de canto y más abajo; con una pared cerca se acercan;
  - los vendedores quietos se animaban en cada cuadro: quietas y cerca, 10 veces por segundo; lejos, 5;
  - partículas: moscas sin parpadeo, salpicaduras al nivel de la calle (y más), pétalos que se desvanecen antes del piso, gotas del hielo más visibles y espuma al fregar;
  - copas y toldos vuelven a ir en trozos de 24 m (lo que no se ve no se dibuja) y la medición fija la semilla antes de crear la gente.
  - Queda pendiente (baja): el viento mueve cada copa entera (no se dobla desde el tronco) y las lonas de los puestos de la plaza no se mecen; las partículas lejanas se dejan de dibujar pero se siguen simulando.
- **Ronda 2: no pasa** (2 hallazgos medios). Casi todo lo de la ronda 1 quedó resuelto. Se corrigió:
  - la cabeza y el pecho se inclinaban al revés (al mirar el reloj la persona miraba al cielo; el inspector, el ayudante y el aseador se echaban atrás; el ladrón huía inclinado hacia atrás): en esos huesos un ángulo X negativo mira abajo; quedó anotado en el código y hay prueba;
  - los clientes quietos giraban a saltos (el ahorro de animarlos 10 veces por segundo también frenaba su giro): el cuerpo gira en cada cuadro y a menos de 6 m de la cámara se anima en cada cuadro;
  - salpicaduras también sobre el andén y las tablas (unas pocas alrededor del jugador, a la altura del piso donde está);
  - se paga y se despide con la mano libre (la bolsa ya no sube por encima de la cabeza) y el billete queda mirando al frente;
  - la sombrita de las palomas de la plaza queda encima de las baldosas;
  - el palo del trapero ya no se mete bajo el piso y la captura del juego muestra las escamas al escamar.
  - Quedan pendientes (bajos): el contorno de piezas lejos del centro de su malla (el palo de la sombrilla) sale de un lado; el viento mueve copas y toldos enteros; las partículas lejanas se siguen simulando; el pescado del regateo flota a la altura de la cadera; los botes casi no se mueven.
- **Ronda 3: no pasa** por el trapero: iba fijo al antebrazo, que subía y bajaba, así que la cabeza se clavaba en el piso y después flotaba. Se corrigió: los brazos del aseador quedan casi fijos, el vaivén va de lado y el palo se orienta en cada cuadro desde la mano hacia un punto del piso que va y viene (la cabeza se desliza por el piso). También: salpicaduras delante del jugador sobre el andén y las tablas del muelle; escamas plateadas con un poco de luz propia; quien tiene las dos manos ocupadas (la organizadora de bodas) paga sin billete. Pruebas completas: 2082 OK, 0 fallos.
- **Ronda 4 (confirmación): pasa.** El trapero queda siempre apoyado en el piso (medido con 6 aseadores de distinta estatura mirando a distintos lados: la cabeza a 5 mm del piso y el palo nunca atraviesa piernas ni barriga); las salpicaduras se ven en el andén junto a la carretilla y en el muelle de Noruega; las escamas salen plateadas; la organizadora de bodas paga sin billete. Plaza llena: 294 llamadas de dibujo.
  - Quedan pendientes (bajos), para la Fase 12: algunos anillos de lluvia pueden quedar en el aire si el jugador está en la calzada a 1–2 m del andén (la caja de las salpicaduras también llega hacia atrás); falta una captura donde se vea al aseador trapeando (en la de la tienda lo tapan los clientes); la mano izquierda no va en el palo del trapero; y los de la ronda 2.
- Capturas del paso: `docs/arte/antes_despues/paso6/` (gestos de la gente, manos con herramienta, contorno, palomas, regateo, salpicaduras de lluvia y la pescadería con clientes).

---

## Paso 7: interfaz final ✅

### Qué se hizo
- **Íconos propios** (`ui/hud_icon.gd`, D-165): dinero, día, reloj, lugar, clima, reputación, energía, ánimo, pescado, hielo, temporada, objetivo y renovación, dibujados con la paleta y borde azul noche.
- **HUD en tarjetas** (`ui/hud.gd`, D-166): arriba a la derecha la tarjeta de estado con íconos y debajo la del objetivo; abajo al centro el aviso de lo que se mira, con las teclas dibujadas como teclas (o botones redondos con mando); abajo a la derecha la carretilla o el avance de la renovación; abajo a la izquierda la guía del primer día y la ayuda de teclas; la mira se vuelve un anillo cuando hay algo que usar. Los textos son los mismos (mismas claves de traducción).
- **Menú principal** (`ui/main_menu.gd`, `ui/menu_backdrop.gd`, `ui/game_logo.gd`, D-167): de fondo, la calle del barrio de verdad a media mañana, con gente caminando, palomas y la cámara avanzando despacio; el logo dibujado (pescado dorado sobre azul y el nombre en Baloo 2 con la cinta naranja de "SIMULATOR"); los menús entran con un fundido suave.

### Pruebas nuevas (`tests/fase11_tests.gd`)
- El HUD lleva sus íconos dibujados (al menos 8).
- El aviso de lo que se mira va abajo al centro y el estado, en una tarjeta arriba a la derecha.
- El fondo del menú principal es la calle del barrio, con gente caminando, y el menú tiene el logo dibujado.

### Rendimiento
La interfaz suma llamadas de dibujo propias (2D), que cuentan en el límite de 450: desde la revisión 1 la medición las anota aparte. Se mide junto con el Paso 8.

### Revisión independiente (3 rondas)
- **Ronda 1** (junto con el Paso 8): **no pasa** (2 hallazgos altos). Se corrigió:
  - el aviso dibujaba como tecla cosas que no son teclas ("Vecina habitual", "Tabla de cortar"): ahora solo las teclas y botones de verdad; el clic, con el dibujo del ratón; "Mantenga clic" y "Pulse X" con la palabra como texto; hay prueba;
  - las tarjetas se montaban (la guía del primer día tapaba la tecla del aviso y, al 120 %, los avisos de arriba quedaban bajo el estado): el aviso sube si se cruza con la guía y los avisos de arriba usan el espacio libre, con salto de línea;
  - los íconos costaban unas 7 llamadas de dibujo cada uno: ahora se dibujan una vez en una textura; la medición anota aparte las llamadas de la interfaz;
  - rayo de la energía más ancho y el hielo con su ícono en la tarjeta de la carretilla;
  - menú principal: panel a la izquierda (la carretilla se ve a la derecha), lema "De la carretilla al imperio" en vez de la nota de la Fase 10 y pez del logo con borde suavizado;
  - entrada suave también en la pausa, las opciones y los créditos; el fondo del menú ya no deja avisos de "owner" en el registro; ESTILO.md al día.
- **Ronda 2: no pasa.** Los 8 hallazgos de la ronda 1 quedaron corregidos, pero salieron dos nuevos. Se corrigió:
  - los íconos dibujados en textura salían cortados o chicos en todas las pantallas menos 1920×1080 al 100 %: la copia que se dibuja en la textura ahora recibe sus píxeles de destino (probado a 1280×720, en la Steam Deck al 120 % y a 2560×1440); el ratón del aviso, un poco más grande;
  - los avisos de arriba quedaban corridos a la izquierda aunque cupieran al centro: van centrados en la pantalla cuando caben y dejan libre el contador de FPS (F3);
  - el logo quedaba pegado al borde del panel: el panel del menú es un poco más ancho;
  - detalles: F3 muestra el escalado que de verdad se usa, ESTILO.md tiene la fila del Paso 8 y los comentarios de `ui_style.gd` quedaron en su sitio.
- **Ronda 3: pasa** (junto con el Paso 8). Los íconos salen completos a 720p, en la Steam Deck al 120 % y a 1440p; Opciones cabe; los avisos de arriba van centrados cuando caben. Se corrigieron también dos detalles bajos: en la Deck al 120 % las filas de Opciones van un poco más juntas para que quepa todo, y hay prueba de la escala con que se dibujan los íconos en su textura.
- Antes y después: `docs/arte/antes_despues/paso7/` (HUD, menús, opciones y los avisos en la Steam Deck al 120 %).

---

## Paso 8: rendimiento y opciones ✅

### Qué se hizo
- **Escalado de la imagen** (Opciones, D-168): con la escala de resolución 3D por debajo de 100 %, la imagen se agranda con el método elegido: básico, AMD FSR 1 o **AMD FSR 2** (con FSR 2 se apaga el MSAA: él suaviza los bordes). En OpenGL queda el básico.
- **Cómo medir los FPS en el PC** (`docs/arte/medir_fps.md`, D-170): pantalla completa a 1080p, calidad Media, F3, cuatro lugares (barrio, plaza, Noruega y pescadería) y qué probar si no llega a 60.
- Calidades: Baja sin oclusión ambiental, sin luz rebotada, sin brillo, sin reflejos de interiores y con una sola sombra simple; Media con SSAO, brillo, reflejos de interiores y 4 cortes de sombra; Alta y Ultra con SSIL y sombras más lejos.

### Pruebas nuevas (`tests/fase11_tests.gd`)
- El método de escalado se elige bien según la escala, el método y el renderizador (FSR 2 solo en Forward+ y por debajo de 100 %); la opción existe con sus 3 valores.

### Rendimiento
Se mide en el proyecto al cerrar la revisión (en la copia de integración, el Paso 6 dejó la plaza llena en 325 de 450).

### Revisión independiente (3 rondas)
- **Ronda 1** (junto con el Paso 7): **no pasa**. Se corrigió:
  - "Agrandar la imagen con" se podía elegir aunque no hiciera nada: ahora se llama "Al bajar la escala, usar", se apaga con la escala al 100 % o en OpenGL y dice cuál es rápido y cuál pesado; se quitaron las cifras sin medir ("30–50 %");
  - la guía `docs/arte/medir_fps.md` pide anotar la resolución (F3 ahora la muestra, con la escala 3D), usa F4 para llenar la calle de gente, compara FSR 1 y FSR 2, y explica el renderizador de respaldo sin Steam y a dónde enviar los datos.
- **Ronda 2: no pasa** (con el Paso 7). Se corrigió: el texto "AMD FSR 2 (mejor calidad, más pesado)" ensanchaba Opciones hasta salirse de la pantalla; ahora es "AMD FSR 2 (mejor calidad)" (lo de "más pesado" va en la ayuda de la opción) y las listas de Opciones ya no se ensanchan con su texto.
- **Ronda 3: pasa** (junto con el Paso 7). Los íconos salen completos a 720p, en la Steam Deck al 120 % y a 1440p; Opciones cabe; los avisos de arriba van centrados cuando caben. Se corrigieron también dos detalles bajos: en la Deck al 120 % las filas de Opciones van un poco más juntas para que quepa todo, y hay prueba de la escala con que se dibujan los íconos en su textura.
- Antes y después: la pantalla de Opciones está en `docs/arte/antes_despues/paso7/opciones.jpg`.

---

## Paso 9: cierre ✅

### Qué se hizo
- **Capturas finales** de las 5 zonas (4 vistas a las 4 horas del paso), los 4 interiores (de día y de noche) y la interfaz (a 1280×720 y en la Steam Deck), comparadas con las del Paso 0: `docs/arte/antes_despues/final/` (una hoja por zona y condición, y `interfaz_*.jpg`).
- **Material para Steam con el estilo nuevo** (`marketing/`): las capturas sin interfaz (también la calle en la Feria), el logo del juego en PNG (`tools/marketing/render_logo.tscn`), las cápsulas armadas con ese logo (`tools/marketing/capsulas.py`) y los 16 íconos de logros redibujados con la paleta, a color y en gris (`tools/marketing/iconos_logros.py`).
- **Pruebas**: 2083 OK, 0 fallos (la batería completa, sola: correrla dos veces a la vez en copias del proyecto hace fallar la de los logros, porque comparten la carpeta del usuario).

### Rendimiento final (comparado con el Paso 0)
| Escena | Renderizador | Calidad | Paso 0 | Final (de ellas, sombras · interfaz) | Cambio |
|---|---|---|---|---|---|
| Plaza "calle" | Forward+ | Media | 342 | **259** (116 · 57) | −24 % |
| Plaza "calle" | Forward+ | Baja | 306 | 182 (39 · 57) | −41 % |
| Plaza "llena" | Forward+ | Media | 589 | **310** (155 · 57) | −47 % |
| Barrio "calle" | Forward+ | Media | 175 | 253 (116 · 57) | +45 % |
| Barrio "calle" | Forward+ | Baja | — | 175 (38 · 57) | — |
| Plaza "calle" | OpenGL | Media | 345 | 263 | −24 % |
| Plaza "calle" | OpenGL | Baja | 308 | 184 | −40 % |
| Plaza "llena" | OpenGL | Media | 591 | 314 | −47 % |

- Todo queda lejos del límite de **450**. La plaza llena baja a casi la mitad (las personas en una malla con esqueleto y su sombra de cápsula, D-109), aunque la interfaz nueva suma 57 llamadas de dibujo propias. El barrio sube porque antes eran cajas lisas: ahora tiene fachadas, letreros, postes, cables, árboles, cerros y marcas del piso.
- Los FPS de verdad se miden en el PC del jugador con F3 (`docs/arte/medir_fps.md`).

## Resultado de la fase: lista de pruebas (marque ✅ o ❌)
Cómo probar: abra el juego (o una partida guardada) y mire cada punto.
1. ✅ El barrio se ve como un barrio de verdad: fachadas de colores con balcones, rejas y letreros con nombre, postes con cables, guayacanes y motos. (Barrio, de día.)
2. ✅ Cada zona tiene su carácter: la plaza con techo de zinc y puestos de lona, Girón colonial y blanco con su iglesia, Floridablanca con edificios y palmas, Noruega con casas de madera, muelle y fiordo.
3. ✅ La luz cambia con la hora (mañana dorada, mediodía, tarde cálida) y con el clima (lluvia gris con neblina); los interiores tienen luz de día por las ventanas y lámparas.
4. ✅ Al fondo de las calles se ven los cerros (de noche, siluetas) y en Noruega las montañas nevadas con el agua hasta la otra orilla.
5. ✅ La gente camina, espera, mira el reloj, regatea, paga con un billete y se va con su bolsa; el aseador trapea y el ayudante corta.
6. ✅ Al trabajar en la tabla salen las manos con la herramienta del paso; lo que se mira tiene un borde dorado.
7. ✅ Hay palomas que se espantan, partículas discretas (escamas, vapor del hielo, salpicaduras de lluvia, pétalos) y viento en copas y toldos.
8. ✅ La interfaz va en tarjetas con íconos; el aviso de abajo dibuja la tecla o el botón del mando; se lee en la Steam Deck al 120 %.
9. ✅ El menú principal tiene la calle del barrio de fondo y el logo del juego.
10. ✅ Opciones: la escala 3D con FSR 1 o FSR 2 (solo por debajo de 100 %); F3 muestra FPS, resolución y escala.
11. ❌ (pendiente de ustedes) Medir los FPS en el PC mínimo con la guía `docs/arte/medir_fps.md` y anotar los números.
12. ❌ (pendiente de ustedes) Aprobar la fase. No se unió a `main` ni a `fase-10`.

### Pendiente
- Los packs de la lista de abajo (Kenney, Quaternius): no se pudieron bajar desde el servidor.
- Detalles bajos que quedaron anotados en cada paso: el contorno de piezas lejos del centro de su malla; el viento mueve copas y toldos enteros; las partículas lejanas se siguen simulando; el pescado del regateo flota a la altura de la cadera; los botes casi no se mueven; las siluetas de ciudad de noche quedan algo claras; los bloques de la zona de pruebas al fondo de la calle del barrio; el modo construir sigue con su barra de lado a lado.
- Medir los FPS en el PC del equipo y en una Steam Deck.

## Descargas pendientes (packs que mejorarían lo hecho en el proyecto)

Desde el servidor de trabajo no se pudo bajar nada de kenney.nl (responde 403) ni de otros sitios de assets; solo de GitHub (los Starter Kits de Kenney). Lo que hacía falta se hizo en el proyecto con la paleta. Estos packs lo mejorarían. Todos son **CC0** (se pueden usar en un juego comercial sin pedir permiso; se agradecen en los créditos). Para usarlos: bajarlos a `assets/descargas/<autor>/<pack>/` (Godot no los importa: la carpeta tiene `.gdignore`), pasar cada modelo a la paleta con `tools/arte/convertir_kenney.gd` y anotarlo en `docs/CREDITOS.md` antes de usarlo.

| Pack | Autor y enlace | Qué reemplazaría o mejoraría | Paso |
|---|---|---|---|
| Mini Characters | Kenney — https://kenney.nl/assets/mini-characters | Personas con más forma (hoy son figuras hechas en el proyecto, `npc/npc_visuals.gd`) | 3 |
| Ultimate Modular Men / Women | Quaternius — https://quaternius.com | Otra opción para las personas, con más variedad de ropa | 3 |
| Furniture Kit | Kenney — https://kenney.nl/assets/furniture-kit | Muebles de la casa (cama, sofá, comedor, biblioteca) | 3 |
| Car Kit | Kenney — https://kenney.nl/assets/car-kit | La moto del domiciliario y carros parqueados en la calle | 3 |
| Watercraft Kit | Kenney — https://kenney.nl/assets/watercraft-kit | Botes de pesca del muelle de Noruega | 3 |
| Food Kit | Kenney — https://kenney.nl/assets/food-kit | Frutas y verduras de los puestos de la plaza | 3 |
| Nature Kit | Kenney — https://kenney.nl/assets/nature-kit | Árboles, palmas y matas de las zonas | 5 |
| Game Icons | Kenney — https://kenney.nl/assets/game-icons | Íconos del HUD (hoy dibujados en el proyecto, `ui/hud_icon.gd`) | 7 |
| UI Pack | Kenney — https://kenney.nl/assets/ui-pack | Paneles y botones de los menús | 7 |
| Input Prompts | Kenney — https://kenney.nl/assets/input-prompts | Teclas y botones del mando en los avisos (hoy son teclas dibujadas) | 7 |
