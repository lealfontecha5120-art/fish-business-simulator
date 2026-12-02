# Fase 11: arte "barrio alegre low-poly"

**Estado**: 🚧 en curso.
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