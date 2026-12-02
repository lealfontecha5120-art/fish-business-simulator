# Estilo visual: estado actual y propuesta de dirección de arte

**Estado**: ✅ aprobada por el equipo (2026-12-02) con ajustes: nada por debajo de 20 en la interfaz. Se aplica en la Fase 11 (`docs/fases/FASE_11.md`). Los cambios que salieron al aplicarla están marcados con su decisión (D-0xx en `docs/DECISIONES.md`).
**Objetivo**: mejorar los gráficos **sin cambiar la jugabilidad**.

Imágenes de apoyo:
- [`docs/arte/estado_actual.jpg`](arte/estado_actual.jpg): 9 capturas de cómo se ve hoy.
- [`docs/arte/paleta_y_fuentes.png`](arte/paleta_y_fuentes.png): paleta y fuentes propuestas.

---

## 1. Cómo se ve hoy

Todo se dibuja con figuras hechas en el código. El proyecto tiene **0 modelos 3D, 0 texturas y 1 imagen** (el ícono).
- **Personas**: 5 piezas (cuerpo, brazos y piernas) y ojos de puntos.
- **Pescados**: cápsulas con aletas.
- **Muebles**: cajas y cilindros.
- **Edificios**: una caja por fachada.
- **Color y luz**: colores lisos, sol con sombras y una luz ambiente plana.
- **Interfaz**: paneles azul oscuro, botones turquesa, borde naranja en el botón elegido y la fuente por defecto de Godot.

**Lo que hay que conservar**:
- Se lee rápido qué es cada cosa.
- Los colores son alegres.
- Corre bien en PC modestos: 380 llamadas de dibujo en la plaza llena.
- El **ícono** ya tiene un estilo plano y claro (pez naranja, moneda dorada, mar azul). Es la base de la paleta propuesta.

## 2. Inventario de lo visual

| Qué | Cómo está hecho hoy | Dónde |
|---|---|---|
| Personas (clientes, empleados, inspector) | 5 piezas unidas, 1,7 m todas, sombreros como figuras; brazos y piernas se balancean al caminar | `npc/npc_visuals.gd`, `npc/npc_animator.gd` |
| Jugador | Pescadero de figuras, ojos a 1,6 m; cámara de 1.ª y 3.ª persona | `player/` |
| Pescados (9 especies) | Cuerpo, cola, aletas y ojos; tamaño real (0,32–0,70 m); postas y filetes con figuras | `fish/fish_item.gd` |
| Muebles (40) | 20 formas armadas con cajas y cilindros | `world/build/furniture_visual.gd`, `data/furniture/` |
| Calles (5 zonas) | 86 a 248 bloques de color por zona, unidos en trozos de 24 m | `world/zones/*.tscn`, `props/greybox_block.gd` |
| Interiores (local, local de la plaza, casa) | Paredes, piso y techo de bloques; basura, manchas y grietas como cajas y planos | `world/renovation/*.tscn` |
| Carretilla, mayorista, ferretería | Bloques de color, toldo plano | `world/fish_cart.tscn`, `world/wholesaler.tscn` |
| Cielo y luz | El mismo cielo en las 5 zonas; tono "Filmic"; sol con sombras; ambiente de un solo color. Interiores con fondo casi negro y 2 luces | escenas de zona e interiores, `world/day_cycle.gd` |
| Efectos | Escamas (cajitas), lluvia, dinero flotante, fundidos, banderines y secaderos de temporada | varios |
| Texto en 3D | Letreros, globos de clientes e indicaciones con `Label3D` | varios |
| Interfaz | 25 menús y paneles; tema en código; sin íconos | `ui/` |
| Ícono, cápsulas de Steam, íconos de logros | Ícono plano propio; cápsulas con la fuente Inter Display; logros con figuras simples | `icon.png`, `marketing/` |

## 3. Inconsistencias encontradas

**3.1 Paleta**
- Hay **370 colores distintos**: 177 en escenas, 146 en el código y 92 en datos.
- En una misma escena la saturación va de 0 a 84 %: pasteles al lado de colores puros.
- Hay colores copiados con variaciones mínimas.

**3.2 Escala y tamaños**
- **Puertas**: las de la calle miden 2,2 × 1,2 m (muy anchas); en otra escena, 2,1 × 1,0 m. La puerta que se compra como mueble mide 3,0 m de alto.
- **Techo**: las paredes que se compran miden 3,0 m, pero las salas tienen el techo a 3,5 m.
- **Personas**: todas miden lo mismo (1,7 m); solo cambian los sombreros (hasta 1,95 m).
- **Edificios**: las casas del barrio miden de 4 a 9 m y los edificios de Floridablanca hasta 20 m. No tienen ventanas por piso, así que no se nota la escala.

**3.3 Texto**
- La interfaz usa **16 tamaños de letra distintos** (de 13 a 48).
- En 3D hay **10 tamaños de fuente y 12 tamaños de píxel**, así que los textos miden entre ~6 cm y ~86 cm.
- Ejemplos: "Caneca de basura" se ve más grande que el pedido de un cliente, y "E: herramientas y mejoras" más grande que el letrero FERRETERÍA.

**3.4 Fuentes mezcladas**
- El juego usa la fuente por defecto de Godot.
- Las imágenes de Steam y los íconos de logros usan Inter.
- No hay una fuente para letreros.

**3.5 Materiales**
- **13 archivos** crean materiales, cada uno con su propia rugosidad (de 0,05 a 1,0) y brillo metálico.
- Lo unido usa color de vértice; los vidrios tienen tonos distintos.

**3.6 Luz**
- El mismo cielo está copiado en las 5 zonas: Noruega casi igual que Bucaramanga.
- Sin oclusión ambiental en la calidad por defecto (Media).
- Interiores con fondo negro y luz plana.
- No hay neblina de distancia.
- El piso de la plaza y las aceras se ven "quemados" (casi blancos).

**3.7 Profundidad**
- El mundo termina en un plano contra el cielo: no hay cerros de Bucaramanga ni montañas en Noruega.
- Las fachadas no tienen relieve: sin techos, aleros, ventanas, rejas ni balcones (salvo en Girón).
- Las calles están vacías de objetos: sin postes, cables, matas ni motos.

**3.8 Partes provisionales**
- **27 archivos** dicen ser "provisionales": personas, pescados, muebles, carretilla, mayorista, edificios, suciedad del local y letreros.
- El agua es un plano azul y los árboles son cubos.

**3.9 Interfaz**
- **44 colores** escritos a mano en `ui/`.
- **HUD con texto en cuatro esquinas** y sin íconos:
  - arriba a la derecha, el dinero y el estado;
  - a la izquierda, la guía;
  - abajo, la ayuda;
  - además, el objetivo en naranja.
- **Avisos de interacción** como texto flotante.
- **El menú principal** es un fondo azul liso, sin logo ni escena.

**3.10 Animación**
- Solo se mueven brazos y piernas al caminar.
- En primera persona no se ven manos ni cuchillo.
- En la calle nada más se mueve: banderines, árboles, agua y toldos están quietos.

---

## 4. Propuesta de dirección de arte: "barrio alegre low-poly"

**Principios**
1. **Legible primero**: el pescado, el cliente y lo que se puede usar se reconocen al instante. Los colores fuertes se reservan para lo importante. Lo que tapa el producto cede: la lona de la sombrilla no da sombra sobre el pescado y la piel del pescado casi no es metálica (D-133).
2. **Colombia reconocible**:
   - Fachadas pintadas, rejas, aleros de teja, letreros pintados a mano, toldos de lona y banderines.
   - Girón de cal blanca y madera.
   - Noruega de madera roja y ocre.
3. **Pocas piezas, bien hechas**: low-poly con bordes redondeados y sin texturas fotográficas. Una sola "textura-paleta" por kit, como hace Kenney (rápido de dibujar).
4. **Luz amable**: sol cálido, sombras azuladas, oclusión ambiental suave y neblina ligera a la distancia.
5. **Coherencia**: todo color sale de la paleta, toda medida de la tabla de escala y todo texto de la escala tipográfica.

### 4.1 Paleta (36 colores en 5 grupos)
Ver [`docs/arte/paleta_y_fuentes.png`](arte/paleta_y_fuentes.png). Es un archivo de datos: `art/palette.tres` (en el código, `Palette.color("ocre")`). La herramienta `tools/arte/paleta_colores.py` pasó los colores del proyecto a la paleta; qué cambió y qué se dejó a propósito está en [`docs/arte/informe_colores.md`](arte/informe_colores.md).

| Grupo | Colores |
|---|---|
| Fachadas colombianas (pastel cálido) | Cal blanca `#F4EFE6`, Crema `#F1DDB2`, Ocre `#E8B65A`, Terracota `#E08A5E`, Coral `#EE8E86`, Rosa colonial `#E7A5B8`, Lila `#B9A3D6`, Azul cielo `#8EC5E6`, Menta `#9ED5B8`, Verde limón `#C6DC7A` |
| Carpintería, rejas y detalles | Madera oscura `#6B4429`, Madera clara `#A8743F`, Verde colonial `#2F6B4F`, Azul añil `#2E4E8F`, Hierro `#33383F` |
| Techos, suelos y naturaleza | Teja `#B5543A`, Zinc `#8C949C`, Asfalto `#4A5058`, Acera `#B9B3A8`, Adoquín `#A08C74`, Follaje `#4F9A4A`, Follaje claro `#84C062`, Tierra `#7B5A3C` |
| Noruega | Rojo falu `#8E2F22`, Ocre nórdico `#D9A441`, Blanco nórdico `#EDEFEA`, Mar `#2F6F8F`, Roca `#6E7378` |
| Interfaz (sale del ícono) | Azul noche `#12212F`, Azul panel `#1D3447`, Turquesa `#1E9DB5`, Naranja pez `#F28C28`, Dorado moneda `#F5C542`, Blanco hueso `#F5F7FA`, Verde bien `#5BBF6A`, Rojo alerta `#E05A4F` |

**Reglas**
- Fachadas con saturación de 25 a 55 % y brillo de 85 a 97 %. Excepción: la paleta aprobada trae Ocre (61 %) y Terracota (58 %) un poco más saturados, y Lila y Menta un poco por debajo del brillo mínimo; se dejan así porque la paleta se aprobó tal cual (D-116).
- Colores fuertes (saturación de 60 % o más) solo en letreros, toldos, productos, la interfaz y lo que se puede usar. El naranja pez, el dorado moneda y el turquesa de la interfaz solo van en lo que se puede usar (no en toldos, tableros, flores ni placas; D-137).
- Letreros pintados: letras azul noche sobre tablero claro, con contraste de 4,5 a 1 o más, y debajo el nombre propio del negocio (D-137).
- Nada negro puro ni blanco puro: brillo entre 12 y 96 %.
- Sol cálido y sombras apenas frías: la luz ambiente es casi neutra (con un ambiente muy azul el barrio se veía oscuro y frío; fachadas al sol en 74–76 % de brillo, D-135).
- Noruega usa su propio grupo, con la misma luz pero más fría.
- Los estados (bien o alerta) siempre llevan ícono además del color, por el daltonismo.

### 4.2 Escala (1 unidad = 1 metro)
| Elemento | Medida |
|---|---|
| Ojos del jugador | 1,6 m (como hoy) |
| Personas | 1,55 a 1,85 m (varían ±8 %); la cápsula de choque no cambia |
| Puerta | 2,1 × 0,9 m (doble: 1,6 m de ancho) |
| Ventana | 1,2 × 1,0 m, a 0,9 m del piso |
| Piso de una casa o edificio | 3,0 m por planta: casas de 1 a 3 plantas; Floridablanca de 5 a 7 |
| Techo de interiores | 3,0 m (las salas y las paredes que se compran, iguales) |
| Mostrador / mesa de preparación | 0,95 m |
| Vitrina | 1,1 a 1,2 m |
| Nevera | 1,9 a 2,0 m |
| Carretilla | Superficie de 1,0 × 0,8 m a 0,95 m de alto (la del juego conserva su bandeja de 1,6 × 0,9 m a 0,88 m: ahí están los puntos de interacción, D-130) |
| Pescados | Tamaño real (0,30 a 0,70 m), sin agrandar |
| Rejilla de construcción | 0,5 m (no cambia) |

Cada pack de modelos se calibra a esta tabla, y su factor de escala se anota en `docs/CREDITOS.md`. La tabla está en el código: `art/art_scale.gd`. Los locales usan puerta doble de 1,6 m y Girón portones dobles; la iglesia y el centro comercial conservan sus puertas grandes (D-103).

### 4.3 Fuentes
- **Baloo 2** para títulos, logo, letreros en 3D y botones grandes. Es redonda y amable, y tiene ñ y tildes.
- **Nunito** para el texto, los números y el HUD. Se lee muy bien en tamaño pequeño.
- Las dos son de **Google Fonts, con licencia SIL OFL**: gratis, con uso comercial permitido. Se incluye el texto de la licencia en el juego (Créditos) y en `docs/CREDITOS.md`.
- **Escala tipográfica de 5 tamaños** (a 1920×1080): 48 (título), 34 (subtítulo), 26 (sección), 22 (texto) y 20 (detalle). **Nada por debajo de 20 en toda la interfaz.** Están en `ui/ui_style.gd` (`UIStyle.SIZE_*`).
- **Texto en 3D** (alto de las mayúsculas), en `art/art_text.gd`:
  - letrero 30 cm (Baloo 2);
  - indicación 14 cm (Nunito): qué se puede hacer, para leer de lejos ("E: comprar");
  - globo **7 cm** (Nunito): lo que dicen o hacen las personas, el estado de las cosas y el nombre de los objetos ("Caneca de basura"). Se pensó en 11 cm, pero a esa medida los globos de la fila se salían de la pantalla frente a la carretilla y los de dos clientes vecinos se juntaban (D-099). El globo va anclado por abajo, 7 cm sobre la cabeza o el sombrero, en tres líneas cortas (pedido, tipo de cliente y paciencia) de hasta 1,5 m; "Paciencia 88%" no se parte; se desvanece a menos de 1,6 m de la cámara, y en la fila de la tienda el globo de los puestos impares empieza encima del globo del vecino de adelante (D-113, D-122);
  - **de cerca, 4 cm**: solo lo escrito en objetos pequeños que se leen a un brazo de distancia (la pizarra de precios y el avance en la tabla de picar), porque ahí no caben letras más grandes (D-100).
- Las letras 3D se dibujan rasterizadas con mipmaps, a buen tamaño (128 px los letreros, 96 las indicaciones y los globos, 64 lo "de cerca"), con contorno azul noche grueso (los nombres de objetos, uno más fino: de lejos el grueso se come la letra) (D-123). Las MSDF de estas fuentes variables dejaban manchas negras en la B, el 8 y otras letras (D-117).
- Las mismas fuentes se usan en las imágenes de Steam y en los íconos de logros, en lugar de Inter.
- Si no les gustan, la alternativa es **Fredoka** para títulos e **Inter** para texto (también OFL).

### 4.4 Materiales
- **Cuatro materiales base compartidos** (en `art/materials/`, se reparten con `art/art_materials.gd`):
  - mate (rugosidad 0,85);
  - barniz (0,45);
  - vidrio (transparente, 0,1);
  - acero (0,35, metálico 0,6).
- **Hielo y agua**, con material propio.
- **Una textura-paleta de 256×256 por kit** (para los modelos con coordenadas de textura). Las figuras hechas en el proyecto llevan el color en los vértices, que hace lo mismo sin textura.
- **Opcional**: un detalle sutil de ruido en paredes y pisos (texturas CC0 de ambientCG, de 512 px como máximo).

### 4.5 Referencias
No se copia nada; las referencias sirven solo para la forma, el color y la luz.
- **Supermarket Simulator**: productos y estantes muy legibles y luz interior brillante. Ya es la referencia del GDD.
- **Kenney** (kenney.nl): el estilo de los kits CC0 que se usarían, con formas redondeadas y una paleta por kit.
- **Townscaper** y **A Short Hike**: solo para el ánimo, por sus pasteles coherentes y su luz suave.
- **Lugares reales**:
  - Centro histórico de [Girón](https://es.wikipedia.org/wiki/Girón_(Santander)): cal, balcones de madera y teja.
  - Plaza de Mercado Central de Bucaramanga: puestos, toldos y cajas.
  - Barrios de Bucaramanga: fachadas pintadas, rejas, avisos pintados a mano y cables de luz.
  - Los cerros que rodean la ciudad.
  - [Bryggen (Bergen)](https://es.wikipedia.org/wiki/Bryggen) y las islas Lofoten: cabañas rojas y secaderos de bacalao.
- **Opcional**: sus propias fotos de fachadas, puestos y letreros de Bucaramanga. Son de ustedes, así que no tienen problema de licencia.

---

## 5. Plan por pasos

**Reglas para todos los pasos**
- **No cambian**: colisiones, el espacio de cada mueble en la rejilla, los puntos de interacción, las reglas, los números del balance ni los textos de juego. Única excepción: las puertas y los techos de los interiores, para cumplir la tabla de escala (puertas de 2,1 m y techos de 3,0 m); hay pruebas de que el jugador pasa y de que la cámara cabe (D-112).
- **Cada paso es una entrega** con capturas antes y después (`docs/arte/antes_despues/`), las pruebas automáticas en verde y una medición de rendimiento: la plaza llena con 450 llamadas de dibujo como máximo (hoy 380), revisada en la escena "calle" (la de la Fase 9) y en la "llena" (las 30 personas a la vista, D-120) y que la calidad Baja siga liviana.
- **Licencias**: todo asset nuevo se anota en `docs/CREDITOS.md` antes de usarlo, con nombre, pack, autor, enlace, licencia, escala y dónde se usa.

| Paso | Qué incluye | Qué prueban ustedes |
|---|---|---|
| **1. Base de arte** | La paleta como archivo de datos y una herramienta que pasa los 370 colores al más cercano de la paleta (sin cambiar formas). Los 4 materiales base. La tabla de escala en el código. Los 3 tamaños de texto en 3D. Baloo 2 y Nunito en la interfaz y los letreros. `CREDITOS.md` pasa a `docs/CREDITOS.md` | Mismo juego, con colores y textos coherentes |
| **2. Corte vertical: el barrio terminado** | Kit de fachadas propio (ventanas con reja, puertas de madera, aleros de teja, balcones, letreros pintados), carretilla y mayorista nuevos, postes, cables, matas y motos estacionadas, y la luz y el cielo del paso 4 solo aquí. **Se aprueba este barrio antes de seguir con el resto** | ¿Este es el estilo? |
| **3. Reemplazo de assets** | Detalle abajo | Cada zona y la casa |
| **4. Luz y postproceso** | Detalle abajo | Que se vea bonito y que no bajen los FPS |
| **5. Profundidad** | Detalle abajo | Que la calle no termine en el vacío |
| **6. Animación y partículas** | Detalle abajo | Que se sienta vivo |
| **7. Interfaz** | Detalle abajo | Que sea más claro y bonito |
| **8. Rendimiento y opciones** | Detalle abajo | Que corra bien en el PC mínimo y se pueda medir |

**Paso 3: reemplazo de assets**
- **Personas**: personajes CC0 animados (Kenney Mini Characters o los modulares de Quaternius), con distintas alturas. El juego ya acepta modelos por tipo de cliente.
- **Pescados**: siguen hechos en el proyecto, porque ningún pack trae mojarra, bocachico ni bagre. Mejoran con:
  - una silueta propia por especie (aletas, bigotes del bagre, rayas);
  - escamas con brillo;
  - postas y filetes con vetas.
  - Hechos en el Paso 2 (`fish/fish_visual.gd`). Se dibujan acostados de lado, como en el hielo de una pesquería, para que desde arriba se vea la silueta (D-131); las postas, con el corte hacia arriba (D-132).
- **Muebles**: Kenney Furniture Kit para la casa. Los equipos de la pescadería (neveras, vitrinas, mesa de acero) se hacen propios, con la paleta.
- **Zonas**:
  - Plaza: techo de estructura metálica y puestos de lona.
  - Girón: adoquín e iglesia al fondo.
  - Floridablanca: ventanas por piso.
  - Noruega: casas de madera, muelle de tablas y botes de Kenney Watercraft.
- **Local abandonado**: basura con forma (bolsas, cajas rotas), manchas y grietas dibujadas y telarañas, en vez de cajas.
- **Vehículos**: Kenney Car Kit (camión del mayorista, moto del domiciliario).

**Paso 4: luz y postproceso**
- **Ambiente por zona y por hora**: mañana dorada, mediodía neutro y tarde cálida; Noruega más fría. Cambian el sol, el cielo (horizonte dorado al amanecer y cálido al final de la jornada) y la luz ambiente; con lluvia el sol casi no da sombra (D-135).
- **Efectos**:
  - oclusión ambiental desde la calidad Media;
  - neblina de distancia suave;
  - resplandor solo en lo que brilla;
  - cielo con nubes (propio o un HDRI CC0 de Poly Haven reducido).
- **Interiores**: ventanas con luz de día, luces de techo y reflejos en vidrio y acero; se acaba el fondo negro.
- **La calidad Baja** sigue sin los efectos caros.
- El ambiente de cada zona es un recurso `ZoneLook` (`art/looks/<zona>.tres`): cielo, sol por hora, luz ambiente, tono (AgX, D-128), neblina, nubes propias (D-127) y noche. El barrio lo tiene desde el Paso 2.

**Paso 5: profundidad**
- **Fondos**: cerros de Bucaramanga en capas; montañas y fiordo en Noruega. Hecho con crestas continuas y un material de bruma por distancia que tiñe el ciclo del día: lo lejano nunca tiene más contraste que lo último de la calle (D-154).
- **Siluetas de ciudad a lo lejos.**
- **Variedad en la calle**: alturas, aleros, balcones, toldos, avisos y vegetación (palmas, guayacanes, matas).
- **Niveles de detalle**, para no pasar del límite de rendimiento. Se probaron y se quitaron: no ahorraban nada medible y desvanecían piezas grandes (D-156); solo el empedrado de Girón y las tablas del muelle se apagan lejos.

**Paso 6: animación y partículas**
- **Personas**: caminar, esperar, mirar el reloj, pagar y cargar la bolsa.
- **Primera persona**: manos con cuchillo o escamador al trabajar.
- **Partículas**: escamas que brillan, gotas, vapor del hielo, salpicaduras de lluvia y polvo al barrer.
- **Viento**: banderines, toldos y palmas se mueven.
- **Ambiente**: olas en Noruega y palomas en la plaza.

**Paso 7: interfaz**
- **Tema nuevo**: Baloo 2 y Nunito, la paleta del ícono y sombras suaves.
- **Íconos** dibujados en el proyecto con la paleta (los packs de Kenney no se pudieron bajar, D-165): dinero, reputación, energía, ánimo, hielo, reloj, clima y los botones del ratón. Cada uno se dibuja una vez en una textura.
- **HUD en tarjetas** (D-166): estado arriba a la derecha y el objetivo debajo; el aviso de interacción abajo al centro, con la tecla o el botón del mando dibujado (solo las teclas de verdad; el ratón con su dibujo). Las tarjetas se acomodan para no montarse.
- **Menú principal** (D-167): la escena del barrio de fondo, con el panel a la izquierda, y el logo.
- **Al final**: rehacer las capturas, las cápsulas y los íconos de logros de Steam con el estilo nuevo.

**Paso 8: rendimiento y opciones**
- **Escalado de la imagen** (D-168): con la escala 3D por debajo de 100 %, agrandar con el método básico, AMD FSR 1 o AMD FSR 2 (la opción se apaga cuando no hace nada).
- **Sin niveles de detalle por calidad** (D-169): no hay niveles de detalle (D-156).
- **Los FPS se miden en el PC del jugador** con F3 (D-170, guía en `docs/arte/medir_fps.md`).

---

## 6. Licencias y descargas
- **Licencias permitidas**: solo CC0, o licencias libres con uso comercial permitido (CC-BY con crédito, OFL para fuentes). Nada "NC" (no comercial) y nada sacado de otros juegos.
- **Fuentes previstas**:
  - Kenney (CC0): Furniture Kit, Car Kit, Watercraft Pack, Nature Kit, Mini Characters, UI Pack, Game Icons, Input Prompts y Particle Pack.
  - Quaternius (CC0): personajes.
  - Poly Haven y ambientCG (CC0): cielos y texturas.
  - Google Fonts (OFL): Baloo 2 y Nunito.
  - El contenido y la licencia de cada pack se confirman al bajarlo.
- **Registro**: `docs/CREDITOS.md` tendrá una tabla con asset, pack, autor, enlace, licencia, fecha, escala aplicada y dónde se usa. Al aprobar, el `CREDITOS.md` de la raíz pasa a `docs/`.
- **Descargas**: Claude intentará bajar los packs directamente. Si el entorno lo bloquea (como pasó en la Fase 9), ustedes los bajan desde su navegador y los suben a `assets/descargas/`.

## 7. Qué necesito de ustedes
1. **Aprobar o cambiar la dirección de arte** (sección 4): paleta, escala, fuentes y referencias.
2. **Confirmar el orden**: Claude propone hacer primero la base (paso 1) y el barrio terminado (paso 2), para decidir con algo visible antes de cambiar todo.
3. **Opcional**: fotos propias de fachadas, puestos y letreros de Bucaramanga.
