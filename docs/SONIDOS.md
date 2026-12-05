# Sonidos: qué hay y qué bajar

Fase 12, Paso 4. El objetivo es cambiar los efectos sintetizados por grabaciones reales con licencia
**CC0** (o **CC-BY**, con crédito). Desde el servidor de trabajo solo se pudo bajar de GitHub:
kenney.nl respondió 403 y freesound.org, opengameart.org, itch.io, sonniss.com, pixabay.com y
archive.org no respondieron. Por eso:

- ya suenan grabaciones reales de Kenney (CC0) bajadas de GitHub: 13 sonidos del juego (ver abajo);
- el resto sigue saliendo del generador (`tools/audio/generar_sonidos.py`), mejorado en este paso;
- esta lista dice qué bajar desde un PC con internet normal y cómo ponerlo sin tocar el código.

## Cómo cambiar un sonido sintetizado por uno real

1. Bajar el sonido. Solo **CC0** o **CC-BY** (nada "NC" ni "NoDerivatives"). En Freesound, filtrar por
   licencia "Creative Commons 0".
2. Anotarlo en `docs/CREDITOS.md` (tabla "Sonidos y música") **antes** de usarlo: archivo, pack o
   página, autor, enlace, licencia y fecha. Si es CC-BY, agregar el nombre del autor al texto
   `CREDITS_SOUND` de `translations/textos.csv` (español e inglés), que se ve en el menú Créditos.
3. Guardarlo en `assets/descargas/sonidos/` con el **nombre del sonido del juego** (tabla de abajo):
   `chop.ogg` para el primero y `chop_2.ogg`, `chop_3.ogg`, `chop_4.ogg` para las variaciones.
   Sirven .ogg, .wav o .flac. Lo mejor son 2 a 4 tomas distintas del mismo sonido.
4. Correr el generador: `python3 tools/audio/generar_sonidos.py`. Recorta los silencios, lo deja con
   **el mismo volumen** que tenía el sintetizado (todas las tomas iguales; si alguna tiene un golpe muy
   fuerte, un limitador baja solo ese golpe) y borra las variaciones sintetizadas que sobren (no se
   mezclan sonidos reales con sintetizados). Si aun así queda más bajo, lo anota en
   `audio/volumen_grabaciones.gd` y el juego lo sube al tocarlo (sin pasar de 0 dB). Con un ambiente
   (por ejemplo `market.ogg`), además lo cierra en bucle. La música lleva el prefijo `musica_`
   (`musica_cumbia.ogg`; así no se confunde con el ambiente `colonial`): solo se iguala el volumen y
   tiene que venir hecha para repetirse sin corte. Todo lo real queda con su frecuencia (a 22 050 Hz se
   perdía el brillo de las monedas y del papel); en estéreo si la grabación lo es.
   Un sonido puede tener de 1 a 4 tomas; las pruebas piden que casi todos los que se repiten tengan
   al menos 2 (con una sola toma se nota la repetición).
   El generador solo reescribe un archivo si su sonido cambió (así git no muestra cambios de más).
5. Abrir el proyecto en Godot (importa los archivos nuevos), jugar un rato y correr las pruebas
   (`godot --headless --path . res://tests/test_runner.tscn`).

Para volver al sintetizado basta con quitar el archivo de `assets/descargas/sonidos/` y correr el
generador otra vez.

## Lo que ya es real (Kenney, CC0, bajado de GitHub)

| Sonido del juego | Grabación | Dónde suena |
|---|---|---|
| `place` (4 tomas) | `placement-a` a `placement-d` (Starter Kit City Builder) | Colocar un mueble en el modo construir |
| `rotate` | `rotate` (Starter Kit City Builder) | Rotar un mueble en el modo construir |
| `coins` (2) | `handleCoins`, `handleCoins2` (RPG Audio) | Propinas, compras, vender muebles, mejor venta |
| `chop` (3) | `chop`, `knifeSlice`, `knifeSlice2` (RPG Audio) | Cortar en postas y filetear |
| `grab` (2) | `handleSmallLeather`, `handleSmallLeather2` (RPG Audio) | Agarrar un pescado, levantar un mueble |
| `pack` (3) | `bookFlip1` a `bookFlip3` (RPG Audio): papel | Empacar |
| `slap` (3) | `dropLeather`, `bookPlace1`, `bookPlace2` (RPG Audio) | Poner el pescado en la carretilla o la tabla |
| `click` (2) | `click_001`, `click_002` (Interface Sounds): dos tics cortos parecidos | Botones |
| `done` (4) | `confirmation_001` a `confirmation_004` (Interface Sounds) | Listo (pescado, arreglo, limpieza, minijuego, caja empacada) |
| `machine` (7) | `switch_001` a `switch_007` (Interface Sounds) | Acierto en la máquina de la finca (Fase 21) |
| `fine` | `error_006` (Interface Sounds) | Multa |
| `fanfare` (2) | `jingles_steel_2` (escalera que sube) y `jingles_steel_15` (Music Jingles, tambor metálico) | Misiones, logros, zonas nuevas, primera venta |
| `day_start` | `jingles_steel_8` (dos notas que suben) | Empieza el día |
| `day_end` | `jingles_steel_1` (la escalera que baja) | Termina el día |
| Fondo de `city` y `colonial` | `ambience` (Starter Kit City Builder): pájaros e insectos | Floridablanca y Girón, debajo de los carros y de la campana |
| Motos de `street` | `engine-motorcycle` (Starter Kit Racing) | 3 motos que pasan por la calle del barrio (con efecto Doppler) |

De dónde salieron: los "Starter Kits" oficiales de Kenney en GitHub; RPG Audio de la copia que trae
el repositorio oficial de Godot (`godotengine/godot-benchmarks`), comparada archivo por archivo con
otra copia que trae el texto CC0; Interface Sounds de `Calinou/kenney-interface-sounds`, que trae el
`License.txt` original; Music Jingles de `Boyquotes/kenney-music-jingles-for-godot` (con el texto CC0),
comparada con otra copia (`ismetcabbar9-oss/kenney-audio-assets`): los 85 archivos son idénticos. Los
datos están en `docs/CREDITOS.md` y en `assets/descargas/kenney/*/LEEME.md`.
Se eligieron por lo que dice cada archivo y por sus medidas (largo, volumen, tono): **hay que
escucharlos en el PC** y, si alguno no encaja, cambiarlo con la carpeta de reemplazos (abajo).
El tono que sube con cada paso de la tabla y cada acierto del minijuego es `step`, sintetizado: una nota
pura (los clics de los botones casi no tienen tono y no se oían subir).

**Impact Sounds** sí tiene una copia en GitHub (`Boyquotes/kenney-impact-sounds-for-godot`, 130 archivos,
con el texto CC0), pero no se encontró una segunda copia para comparar archivo por archivo, como se hizo
con RPG Audio y Music Jingles; por eso no se usó todavía. Desde un PC con internet, bajarlo de
kenney.nl y ponerlo con la carpeta de reemplazos (abajo).

## Qué bajar (por orden de importancia)

Los packs de Kenney son CC0 y se bajan gratis de https://kenney.nl/assets (categoría "Audio").
Los nombres de archivo de los packs pueden variar un poco entre versiones.

| Sonido del juego | Dónde suena | Qué buscar | Dónde |
|---|---|---|---|
| `register` (2) | Cobrar en la caja | Caja registradora "ka-ching", cajón que se abre | Freesound CC0: "cash register" |
| `scale` (3) | Escamar | Raspado corto y áspero | Freesound CC0: "fish scaling", "scraping scales" |
| `gut` (3) | Quitar las vísceras | Sonido húmedo y blando | Freesound CC0: "squish wet", "squelch" |
| `ice` (3) | Poner hielo en la carretilla | Cubos de hielo con pala o en un balde | Freesound CC0: "ice cubes scoop", "ice bucket" |
| `hammer` (3) | Arreglar el local | Martillo sobre clavo y madera | Kenney **Impact Sounds** (`impactPlank_medium_*`); Freesound CC0: "hammer nail wood" |
| `scrub` (3) | Limpiar el puesto, pintar | Cepillo o trapo sobre una superficie | Freesound CC0: "scrub brush", "wipe table" |
| `whoosh` | Lanzar o botar | Movimiento rápido en el aire | Freesound CC0: "whoosh swing short" |
| `happy` (3) | Cliente contento | Dos notas alegres o un "¡mmm!" | Freesound CC0: "happy customer" |
| `angry` | Cliente que se va molesto | Quejido o resoplido | Freesound CC0: "annoyed sigh", "grumble" |
| `phone` | Pedidos a domicilio, eventos | Timbre de teléfono fijo, corto | Freesound CC0: "telephone ring short" |
| `whistle` | El ladrón huye | Silbato de policía | Freesound CC0: "police whistle" |
| `slap`, `chop` | (ya son reales) | Si al escucharlos no convencen: golpe húmedo de pescado y cuchillo contra tabla | Kenney **Impact Sounds** (`impactSoft_*`, `impactWood_light_*`); Freesound CC0: "fish slap", "knife chop cutting board" |

Ambientes (cada uno de 20 a 60 s, sin cortes bruscos; el generador los cierra en bucle):

| Ambiente | Dónde suena | Qué buscar | Dónde |
|---|---|---|---|
| `market` | Plaza de mercado | Gente conversando en un mercado latino, pregones | Freesound CC0: "market crowd", "mercado" |
| `street` | Calle del barrio | Calle de barrio con motos, perros, radio lejana | Freesound CC0: "street ambience latin america" |
| `rain` | Lluvia en la calle | Lluvia sobre un toldo o una sombrilla | Freesound CC0: "rain on tarp", "rain umbrella" |
| `harbor` | Puerto de Noruega | Olas contra el muelle, gaviotas, botes | Freesound CC0: "harbor seagulls waves" |
| `shop` | Dentro de la pescadería | Zumbido de nevera, local tranquilo | Freesound CC0: "fridge hum", "room tone shop" |

Música: no se encontró cumbia libre (CC0 o CC-BY sin "NC") desde el servidor. Se mejoró la del
generador: 10 piezas que dan la vuelta sin cortes (cada una dura justo sus compases).

| Pieza | Dónde suena |
|---|---|
| `cumbia`, `cumbia_b` | Barrio, local, pescadería y casa (se turnan por día) |
| `plaza` (con tambora) y `cumbia` | Plaza de mercado |
| `colonial` (guitarra) y `cumbia_b` | Girón |
| `ciudad` (con "metales") y `cumbia` | Floridablanca |
| `nordic`, `nordic_b` | Noruega |
| `feria`, `semana_santa` | En Colombia, durante la Feria de Bucaramanga y la Semana Santa |
| `resumen` | El resumen al terminar el día |

Dentro del día se turnan las dos piezas de la zona: 2 s antes de que termine una, empieza la otra; una
sube mientras la otra baja (fundido cruzado; sin él, la pieza se cortaba en seco).

Si el equipo encuentra música CC-BY de buena calidad (por ejemplo en Free Music Archive, mirando
que no diga "NC"), se pone en `assets/descargas/sonidos/` con el prefijo `musica_` y el nombre de la
pieza que reemplaza (`musica_cumbia.ogg`...), se anota en `docs/CREDITOS.md` y se corre el generador.

## Lo que no se puede usar

- **Sonniss GDC Game Audio Bundle**: es gratis y se puede usar en juegos comerciales, pero su
  licencia no es CC0 ni CC-BY, y la regla del proyecto solo permite CC0, CC-BY y OFL.
- Nada con "NC" (no comercial) ni "ND" (sin cambios), ni sonidos sacados de otros juegos.

## Mezcla (para quien cambie sonidos)

- Buses: **Music**, **SFX** (efectos), **Ambience** (ambiente y lluvia) y **UI** (botones), todos al
  general. "Efectos y ambiente" en Opciones mueve SFX, Ambience y UI.
- Volúmenes de referencia de los archivos (parte que suena; medidos en la revisión 3 del Paso 4): efectos
  -14,2 a -27,9 dB, ambientes -25,2 a -26,9 dB, música -17,1 a -20,0 dB. El generador iguala las
  grabaciones reales al volumen del sintetizado y deja los picos por debajo de 0,89 (al comprimir, un
  pico de 0,95 podía pasar de 1,0).
- Dentro del juego cada llamada baja su propio volumen. Así quedan (archivo más llamada, y entre
  paréntesis con la ponderación K, más parecida a lo que se oye): avisos y momentos importantes de
  -18,2 a -24,5 dB (silbato del ladrón, multa, caja, fanfarria, colocar un mueble, teléfono, inicio y
  cierre del día); sonidos de trabajo que se repiten de -22,7 a -28,5 dB (-19,2 a -25,8 dB: cortar,
  escamar, eviscerar, empacar, fregar, martillo, hielo, monedas, agarrar). Empacar (-27,8 dB) y poner
  hielo (-28,5 dB) son agudos: con la ponderación K quedan en -24,4 y -24,8 dB, como los demás.
- Las tomas de un mismo sonido quedan con el mismo volumen (cortar: -23,0 a -22,7 dB dentro del juego).
- En las celebraciones (primera venta, misiones y logros, zonas nuevas, el pedido de la boda y la
  buena reseña de la influenciadora) la música baja 10 dB por 2,5 s (`Audio.duck()`).
