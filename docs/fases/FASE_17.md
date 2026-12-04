# Fase 17: beta congelada y auditoría

> Primera fase del modo autónomo (fases 17 a 23, de "construido" a "excelente"). Rama `fase-17`, que sale de
> `fase-16`. Las reglas de siempre siguen: pruebas en verde, todas las vistas bajo 450 llamadas de dibujo, las
> partidas de las Fases 10 a 16 cargan, textos en español e inglés, solo licencias CC0, CC-BY u OFL, nada se publica
> ni se envía a internet, y no se une nada a `main`. Contenido congelado: no se agregan funciones grandes; las ideas
> nuevas van a `docs/IDEAS_DESPUES.md`.

## Resumen para el dueño

**Qué hace esta fase.** El juego queda como **beta**: no se le agrega nada grande, solo se busca lo que está mal. Como
no hay probadores, se usan sustitutos, y cada documento dice que son simulados:

- **Seis jugadores sintéticos** (robots con estilos distintos: una novata casual, un jugador de simuladores, un
  impaciente, uno que solo usa el mando, uno en una Steam Deck y un completista) juegan los dos actos en las escenas
  de verdad y anotan dónde se atascan, cuándo pasan más de 20 minutos sin nada nuevo, la plata, los errores y el
  rendimiento.
- **Una revisión visual completa**: una captura de cada pantalla y menú en dos tamaños (el de un PC y el de la Steam
  Deck), en español e inglés y con el texto al 100 % y al 120 %. Cada captura se mira y se anota lo que se ve mal.
- **Las 140 decisiones "por aprobar"** (D-171 a D-310) se revisan una por una: cada una queda "Revisada por Claude"
  con su prueba, o se revierte.
- **Un jurado** de revisores independientes (un jugador nuevo, un reseñador exigente de Steam, un experto en
  accesibilidad, un traductor nativo de inglés y un diseñador de economía).
- Todo termina en **`docs/beta/PROBLEMAS.md`**: la lista de problemas ordenada por gravedad × frecuencia, que las
  Fases 18 a 23 van a ir arreglando.

**Estado: cerrada** ✅. Lo que encontró está en `docs/beta/PROBLEMAS.md` y lo van arreglando las Fases 18 a 23.

**Qué tiene que hacer usted ahora**: nada.

**Cómo va**: ver "Lo hecho" abajo y `docs/ESTADO_AUTONOMO.md`.

## Pasos

| Paso | Qué | Cómo se sabe que está hecho | Tamaño |
|---|---|---|---|
| 0 | Preparar: leer los documentos del proyecto, crear `docs/ESTADO_AUTONOMO.md` y este plan; la hoja de ruta con las Fases 17 a 23 | Los documentos existen y están subidos | Pequeño |
| 1 | **Estilo caricatura en los pescados** (hecho en otra sesión, commit `c09d6b3`, antes de congelar el contenido): piel en bandas, coleteo según la frescura y estirar y aplastar | 26 pruebas en la batería `fase17` | Hecho |
| 2 | **Beta congelada**: la versión pasa a `1.0.0-beta.1` (se ve en el menú, en el registro de la sesión y en el informe de errores, y en las exportaciones); partidas guardadas de las Fases 15 y 16 para las pruebas, y una prueba que carga las de las Fases 10 a 16 | Pruebas en verde; prueba de humo del juego y la demo | Pequeño |
| 3 | **Los seis perfiles** de jugador sintético sobre los robots que ya existen (`tests/bot_primera_hora`, `bot_campaign`, `bot_tycoon`), cada uno con su registro: minuto de la primera venta, cada atasco de más de 2 minutos y dónde, cada tramo de más de 20 minutos sin algo nuevo, curva de plata, errores, avisos, FPS del servidor y llamadas de dibujo | Una corrida corta de cada perfil escribe su registro | Grande |
| 4 | **Los dos actos con los seis perfiles** (las corridas largas en segundo plano) | Un registro completo por perfil en `docs/beta/perfiles/` | Grande (en segundo plano) |
| 5 | **Revisión visual completa**: cada pantalla, menú y momento clave a 1920×1080 y a 1280×800, en español e inglés, con el texto al 100 % y al 120 % | Hojas de capturas revisadas; lo ilegible, cortado, superpuesto, confuso o feo, anotado | Grande |
| 6 | **Las 140 decisiones "por aprobar"** (D-171 a D-310) | Cada una "Revisada por Claude" con su evidencia, o revertida con su motivo | Mediano |
| 7 | **Jurado independiente** (cinco papeles) sobre las capturas y los registros | Problemas con su gravedad, de cada jurado | Mediano |
| 8 | **`docs/beta/PROBLEMAS.md`** ordenado por gravedad × frecuencia, `docs/IDEAS_DESPUES.md`, las mediciones de línea base para las Fases 18 a 23 y el cierre | Los documentos y la línea base | Mediano |

## Mediciones de antes (línea base)
Son las que las Fases 18 a 23 comparan para decir si mejoraron. Todo lo que dice "perfil" o "robot" es **simulado**.

| # | Aspecto | Meta | Línea base (Fase 17) |
|---|---|---|---|
| 1 | Primera hora | Los 6 perfiles venden antes de 5 min; ninguno atascado más de 2 min en la primera hora | Primera venta: de 0,5 a 1,3 min (corridas largas) y de 0,8 a 2,2 min (corridas del día 1) ✅. Atascos en la primera hora: novata 1, impaciente 3, completista 1, los demás 0 (y en las corridas del día 1: novata 2, impaciente 1, simuladores 1) ❌ |
| 2 | Estabilidad y rendimiento | Cero errores y partidas dañadas en 60 días de estrés; todo bajo 450 llamadas de dibujo; memoria estable | Estrés del primer acto, 60 días guardando, abriendo y comparando cada noche: igual las 60 veces, 0 errores, 0 nodos huérfanos; memoria de la plaza 174,7 → 187,2 MB en 54 días. Dibujo: calles 213 a 258, finca hasta 402 ✅. Seis corridas de 120 días del primer acto sin un error del motor |
| 3 | Sensación al trabajar | Todo responde en el mismo cuadro con sonido, partícula y animación; jurado 4/5 o más | Sin medir (la Fase 19 llama al jurado) |
| 4 | Ritmo y economía | Con la novata, ningún tramo de más de 30 min sin algo nuevo; ningún bloqueo por dinero | Novata: tramos de 92 a 400 min sin novedad; el pozo de la reputación la deja en 0; el de simuladores quedó sin plata y sin salida (−$2.459) ❌ |
| 5 | Tienda | Tráiler de unos 50 s, cápsulas, capturas y textos aprobados por el jurado | El reseñador vota "No recomendado" por ahora; tráiler sin la finca; cápsulas = logo sobre captura ❌ |
| 6 | Audio | Sonoridad pareja (±1 LU), cero recortes, bucles sin cortes, ningún efecto igual más de 6 veces por minuto | Cero recortes en los 56 efectos y en la música ✅. Música de juego de −20,9 a −18,1 LUFS (2,8 LU) ❌; la pieza de Semana Santa salta al dar la vuelta (5,4 veces el paso normal) y el ruido de la banda de la finca también (2,4 veces, cada 4 s) ❌; repeticiones por minuto sin medir |
| 7 | Interfaz, mando y Deck | Solo mando termina los dos actos; nada cortado ni superpuesto a 1280×800 con texto al 120 % | Nada cortado a 1280×800 al 120 % en español e inglés ✅; el perfil de mando no termina el primer acto (el pozo de la reputación) ❌; el texto del mundo mide de 4 a 8 px ❌ |
| 8 | Paso al segundo acto | La novata entiende la finca y saca su primera caja antes de 5 min | Primera caja a los 6 o 7 s (robot) ✅; que la entienda lo juzga el jurado en la Fase 22 |
| 9 | Variedad | Ningún día repite eventos y clientes del anterior; cada semana algo distinto | Sin medir (la Fase 22) |
| 10 | Idiomas y accesibilidad | El traductor no encuentra errores graves; daltonismo, texto y subtítulos completos y probados | Inglés 3,5/5 con 6 errores altos ❌; accesibilidad 3/5 ❌ |

Detalle del sonido (medido con ffmpeg sobre los archivos, sin cambiar su frecuencia ni sus canales):

| Pista | LUFS | Pico (dBFS) | Al dar la vuelta |
|---|---|---|---|
| cumbia, cumbia_b, plaza, colonial, ciudad (se turnan con fundido) | −20,0 · −20,2 · −19,2 · −19,7 · −20,9 | −4,4 a −3,9 | con fundido, no importa |
| nordic, nordic_b (se turnan con fundido) | −18,1 · −18,3 | −5,1 · −5,2 | con fundido |
| feria (sola todo el día) | −20,1 | −4,4 | limpio |
| semana_santa (sola todo el día) | −20,6 | −5,1 | salta (de casi silencio a fuerte cada 44 s) |
| resumen (la noche) | −23,1 | −5,9 | vuelve a empezar cada 23 s |
| Ambientes | de −28,2 (pescadería) a −18,0 (banda de la finca) | | la banda de la finca salta cada 4 s; los demás, limpios |

## Lo hecho

### Paso 0: preparar
- Leídos enteros al empezar: `README.md`, `docs/ROADMAP.md`, `docs/PROMPT_MAESTRO.md`, `docs/STEAM.md`,
  `docs/TRAILER.md`, `docs/balance/TYCOON.md` y `docs/fases/FASE_16.md`; de `docs/DECISIONES.md`, el encabezado, las
  últimas y la lista de las 140 "por aprobar" (se leen una por una en el Paso 6). `docs/GDD.md` (los pilares),
  `docs/ESTILO.md`, `docs/fases/FASE_12.md` a `FASE_15.md`, `docs/PRUEBAS_JUGADORES.md`, `docs/TIENDA_STEAM.md` y
  `docs/balance/BALANCE.md` se escribieron en las fases anteriores de esta misma sesión: se repasaron por sus
  secciones y se leen enteros en el paso que los usa (los perfiles, la revisión visual y la tienda).
- Lo que ya se ve para la lista de problemas (se confirma y ordena en el Paso 8):
  - `README.md` sigue en la Fase 10 ("Entregada, en pruebas", el `.zip` de la Fase 10) y dice que el sonido es
    generado, cuando desde la Fase 12 la mayoría es de Kenney.
  - El guion del tráiler (`docs/TRAILER.md`) termina en el puerto de Noruega y dice "Acceso anticipado": no muestra el
    segundo acto (la finca) ni la opción de salir como 1.0.
  - La medición de la Steam Deck y del PC mínimo sigue pendiente (necesita el equipo del dueño; la Fase 20 deja
    `tools/medir_mi_pc.bat`).
- Creados `docs/ESTADO_AUTONOMO.md` (dónde va el trabajo y el siguiente paso exacto) y este plan; la hoja de ruta
  tiene las Fases 17 a 23.

### Paso 1: estilo caricatura en los pescados (otra sesión)
Lo hizo otra sesión de Claude en esta misma rama (commit `c09d6b3`, sobre la Fase 16 de antes de su revisión) y se unió
con este trabajo sin cambiarlo. Queda en la beta: como cambia cómo se ve y se siente el trabajo con el pescado, entra en
la revisión visual (Paso 5), en el jurado (Paso 7) y en el aspecto 3 de la Fase 19 ("sensación al trabajar"). Decisión:
D-312.

**Objetivo**: que los pescados se vean y se muevan como dibujos animados (blanditos, con rebote y vida) **sin cambiar la jugabilidad**: no cambian colisiones, puntos de interacción, reglas ni números.


#### Piel de caricatura (`art/materials/pez_caricatura.gdshader`)
- Luz en **tres bandas suaves**: sol de frente, media luz y sombra. La sombra nunca llega a negro y es un poco fría, como pintada a mano (`shade_floor`, `mid_light`, `shade_tint`).
- **Gota de brillo mojado** con borde definido, en lugar del reflejo realista (`gloss`, `gloss_size`). Escamado, la gota es más grande; la carne cortada brilla menos.
- **Línea clara en la silueta**, solo del lado iluminado (`rim`).
- Sigue tomando el color de los vértices: es una sola malla y un solo material por pescado (las mismas llamadas de dibujo que antes).

#### Coleteo (en el mismo shader y en `fish/fish_item.gd`)
- **En la mano**, el pescado fresco colea seguido.
- **Sobre el hielo** da un saltito cada 6 a 16 segundos (al azar), y otro al caer o al ponerlo en la carretilla, la vitrina o la tabla.
- **Cuanto más fresco, más se mueve**: por debajo de 45 % de frescura ya no colea. Se ve de lejos cuál está fresco.
- Las postas, los filetes y lo empacado no colean.

#### Estirar y aplastar (`art/rebote.gd`)
- Un resorte entre el pescado y su dibujo: **se estira al agarrarlo** y **se aplasta al caer** (más fuerte cuanto más rápido cae) o al ponerlo en su lugar, y vuelve con un par de rebotes.
- Conserva el volumen (lo que se aplasta se ensancha) y siempre es hacia abajo en el mundo, aunque el pescado esté girado. El punto de apoyo no se hunde en el hielo.
- Quieto no gasta nada: el proceso se apaga solo.
- Solo es dibujo: la forma de choque y la física no cambian.

#### Accesibilidad
Con **"Menos movimiento"** (Opciones) los pescados no colean y los rebotes son un 30 % de lo normal.

#### Ajustes rápidos
Los números están arriba de cada archivo: `HELD_WIGGLE`, `FLOP_WIGGLE`, `FLOP_EVERY`, `LIVELY_FROM`, `GRAB_STRETCH`, `LAND_SQUASH_PER_MS` y `PLACE_SQUASH` en `fish/fish_item.gd`; `STIFFNESS` y `DAMPING` (qué tan rápido y cuántas veces rebota) en `art/rebote.gd`.

#### Capturas
`docs/arte/antes_despues/fase17/`: arriba antes y abajo después. En la de cerca se ven el pargo en la mano (estirado y coleando) y la mojarra recién caída (aplastada). Se toman con:
```bash
godot --path . --resolution 1600x900 res://tests/capturar_pescados.tscn -- <carpeta>
```

#### Pruebas
`tests/fase17_tests.gd` (26 pruebas: shader, resorte, volumen, punto de apoyo, coleteo por frescura, cortes y "Menos movimiento"). Todas las baterías juntas: **3.757 OK, 0 fallos**.

#### Cómo probarlo
1. Abra la rama `fase-17` en Godot 4.7.2 y pulse **F5**.
2. Agarre un pescado fresco de la carretilla: se estira y colea en la mano.
3. Suéltelo o lánzelo al piso: se aplasta al caer y rebota.
4. Póngalo en la tabla o en la carretilla: se aplasta un poquito y da un coletazo.
5. Espere frente a la carretilla: cada tanto algún pescado fresco da un saltito.
6. Active **Opciones → Menos movimiento**: los pescados quedan quietos.

### Paso 2: beta congelada (D-313)
- La versión pasa a **`1.0.0-beta.1`** (`project.godot`): se ve en el menú principal, en el registro de la sesión y en
  el `version.txt` del informe de errores (F8). Las dos exportaciones de Windows llevan `1.0.0.1`.
- **Las partidas de todas las fases cargan**: a las de las Fases 10 a 14 que ya estaban en `tests/datos/` se suman dos
  hechas con el código de su fase: `partidas_fase15/empresa_vendida_con_socios.json` (el robot de la Fase 15 vendió la
  empresa al final: día 138, 24 socios) y `partidas_fase16/exportadora_y_final.json` (el robot largo de la Fase 16:
  día 157, la exportadora, ocho líneas y el final). Una prueba nueva (`tests/fase17_tests.gd`) carga las 21, revisa
  su día, su plata y su lugar, las vuelve a guardar en el formato de hoy (versión 4) y abre la finca con las dos
  nuevas.

### Paso 3: los seis jugadores sintéticos (simulados)
- `tests/perfiles.gd` tiene los seis perfiles con sus números y `tests/registro_perfil.gd` el registro común. Los tres
  robots de siempre aceptan dos argumentos más: `perfil=<id>` y `registro=<archivo.md>`.

| Perfil | Por pescado | Lectura | Cortes mal | Precios mal | Deja ir | Reserva | Otro |
|---|---|---|---|---|---|---|---|
| Novata casual (`novata`) | 12 s | ×2 | 20 % | 20 % | — | ×2 | — |
| Jugador de simuladores (`simuladores`) | 6 s | no lee | 3 % | 3 % | — | compra apenas puede | — |
| Impaciente (`impaciente`) | 5 s | no lee | 10 % | 10 % | 25 % | ×0,5 | salta guías y diálogos |
| Solo mando (`mando`) | 8 s | ×1 | 5 % | 5 % | — | ×1 | mando (ver abajo) |
| Steam Deck (`deck`) | 8 s | ×1,2 | 5 % | 5 % | — | ×1 | 1280×800, texto 120 %, calidad Baja |
| Completista (`completista`) | 7 s | ×1 | 3 % | — | — | ×1 | sigue hasta la libreta y los logros |

- Qué hace cada número: un **corte mal hecho** va a la basura y hay que sacar otro pescado; un **precio mal puesto**
  queda un 60 % más caro o más barato ese día; **deja ir** es la parte de los clientes que no atiende; en la finca, el
  error es pulsar la máquina fuera del verde. La **lectura** estira o acorta las esperas de leer (la guía del primer
  día, los menús, cada noche en el resumen) y lo que tarda en ir a comprar.
- **El registro** (`docs/beta/perfiles/`): minuto de la primera venta, cada atasco de más de 2 minutos (ni una venta,
  ni una compra, ni una caja, ni una novedad) con el lugar, la hora y qué estaba haciendo, cada tramo de más de 20
  minutos sin algo nuevo, la plata cada 10 minutos de juego, los avisos importantes del juego, los errores y avisos
  del motor, los FPS del servidor y las llamadas de dibujo (sin pantalla no hay dibujo: se dice así).
- **Lo que no simulan**: los robots usan las funciones del juego, no el teclado ni el mando. El perfil "Solo mando"
  juega con los tiempos de alguien con mando; que todo se pueda hacer con el mando se revisa aparte, recorriendo cada
  menú con eventos del mando (Paso 5). El de la Steam Deck mide el dibujo en una ventana de 1280×800 (Paso 5); sin
  pantalla juega como los demás.
- **Primera hora** (corrida corta, `docs/beta/perfiles/primera_hora/`): todos venden antes de 5 minutos (la novata a
  los 2,2; los demás en 1 o menos). La novata se atasca dos veces (con dos clientes en la fila y, después, sin
  clientes) y pierde 7 clientes en el día por los precios que pone mal; el impaciente se atasca una vez.

### Paso 6: las 140 decisiones "por aprobar"
- Cinco revisores (subagentes que no tomaron esas decisiones) leyeron las D-171 a D-310 y buscaron la evidencia de
  cada una en el código, las pruebas y los informes de robots y simuladores, y la juzgaron con los pilares del GDD y
  las reglas fijas. Sus tablas (una fila por decisión, con la evidencia) están en `docs/beta/decisiones/`.
- **Resultado**: 132 quedan **revisadas por Claude** con su evidencia, 7 **reemplazadas** por una decisión posterior
  (D-180 por D-313, D-269 por D-281, D-278 por D-289, D-290 y D-291 por D-295, D-304 por D-305 y D-310 por D-311) y
  **ninguna se revierte**: ninguna va contra un pilar o una regla. Una, D-279 (60 FPS en el PC mínimo y 40 en la Steam
  Deck con la finca llena), tiene lo técnico hecho pero nunca se midió en esos equipos: queda revisada con esa nota.
  En `docs/DECISIONES.md` ya no queda ninguna "por aprobar".
- Lo que encontraron va a la lista de problemas (Paso 8). Lo más importante: la página del fin de la demo dice "16
  logros" (hoy son 26) y no habla de la finca; el escamador no acelera el trabajo a mano en la finca aunque las
  decisiones dicen que sí; las explicaciones de la primera vez duran 6 s fijos con hasta 159 letras; al final del
  segundo acto pasan unas 5 horas entre la línea 8 y la exportadora, y el final llega casi al comprarla; y nada del
  rendimiento ni del sonido se midió en un equipo real.
- Se aprovechó para cerrar una duda de D-309: los cuatro modelos del Factory Kit son idénticos (md5) a los de otra
  copia pública con la licencia de Kenney (`assets/descargas/kenney/factory/LEEME.md`).

### Paso 7: el jurado independiente (simulado)
- Cinco revisores (agentes que no hicieron el trabajo), cada uno con un papel, miraron las capturas de la revisión
  visual, los registros de los perfiles, los textos, la página de la tienda y el código. Sus informes están en
  `docs/beta/jurado/` (con un `LEEME.md`).

| Papel | Notas | Lo más grave |
|---|---|---|
| Jugador nuevo | Entiende qué hacer: 4/5 · Ganas de seguir: 3/5 | El pozo de la reputación; horas sin nada nuevo; la plata sin salida |
| Reseñador exigente de Steam | "No recomendado" por ahora (US$9,99 hoy; US$14,99 con los arreglos) | La plata sin salida; la reputación; el segundo acto se ve de prototipo; la página promete más de lo que se ve |
| Accesibilidad | General 3/5 · Steam Deck Verified 3/5 ("Jugable", no "Verificado") | El texto del mundo mide 4 a 8 px y no crece; el minijuego de reparaciones pide reflejos |
| Traductor nativo de inglés | 3,5/5 (6 altas, 25 medias, 22 bajas) | "Buy the farm" (= morir); "board" para dos cosas en la guía; plurales con 1; la ñapa como "extra" |
| Economía | Ritmo del primer acto 2/5 · del segundo 3/5 · justicia 2/5 | La plata sin salida; el pozo de la reputación; la novata en 0 (con arreglos en números) |

- Ronda única: el jurado de esta fase no revisa arreglos (en la Fase 17 no se arregla nada del juego); sus hallazgos
  van a `docs/beta/PROBLEMAS.md` y cada fase de la 18 a la 23 vuelve a llamar a su jurado para medir sus arreglos.
- Durante la revisión se encontró que cuatro herramientas de capturas de la finca ignoraban la escala del texto (sus
  capturas "al 120 %" salían al 100 %); se arreglaron y se repitieron (no era un error del juego).

## Cierre
- Paso 4 terminado: el segundo acto de los seis perfiles está en `docs/beta/perfiles/` y lo que muestra en
  `docs/beta/notas/perfiles.md` (todos llegan al final el día 137, sin atascos ni errores del motor; los mismos huecos
  largos para todos, entre líneas y entre la línea 8 y la exportadora). No trajo problemas nuevos: es lo que ya decían
  P-12 y P-65, que toma la Fase 19.
- Paso 5 terminado: las capturas de 1920×1080 no mostraron nada nuevo frente a las de 1280×800
  (`docs/beta/notas/revision_visual.md`).
- `docs/beta/PROBLEMAS.md` queda con sus 72 problemas; las fases siguientes le suman lo que encuentren sus jurados.

## Pendiente
- Nada: la fase está cerrada. Se une a `fase-18` y `fase-19`.
