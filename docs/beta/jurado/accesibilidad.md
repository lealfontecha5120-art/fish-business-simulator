# Jurado (simulado): experto en accesibilidad

> **Simulado.** Lo escribió un agente (Claude) en el papel de experto en accesibilidad de videojuegos. No es una persona
> y no se probó en una Steam Deck ni con Proton: se basa en las capturas a 1280×800 (inglés y español, texto al 100 % y
> al 120 %), en el código de la copia `jurado_wt` y en las notas de `docs/`. Las medidas en píxeles salen de las
> capturas (alto de las letras contado píxel por píxel) y los contrastes, de los colores de las capturas y del código.

## 1. Notas

| | Nota | Por qué |
|---|---|---|
| **Accesibilidad general** | **3 / 5** | La base es mejor que la de muchos juegos chicos (página propia de Accesibilidad, texto del 85 al 140 %, tocar en vez de mantener, colores para daltonismo, subtítulos de sonidos, mando completo, teclas reasignables), pero el texto que flota en el mundo no crece, los avisos pasan demasiado rápido para leerlos y el minijuego de reparaciones, que es obligatorio, pide reflejos sin ninguna ayuda. |
| **Listo para "Steam Deck Verified"** | **3 / 5** | Lo de fondo está (todo con el mando, nombres de los botones de la Deck, 1280×800 en pantalla completa con el texto al 120 %, sin campos para escribir ni lanzador), pero los pedidos, la pizarra y los letreros del mundo miden de 4 a 8 píxeles (Valve pide 9 o más), los signos ↑ ↓ ✓ no están en las letras del juego y nadie vio cómo salen con Proton, y el rendimiento nunca se midió en una Deck: hoy lo más probable es "Jugable", no "Verificado". |

### Lo que revisa Valve, punto por punto

| Qué revisa Valve | Cómo está | Riesgo |
|---|---|---|
| Todo se puede hacer con los controles de fábrica | Sí: menús, tabla, modo construir, mapa, teléfono, fin de la demo. Solo el modo foto (F10) y el informe de errores (F8) piden teclado | Bajo |
| Los botones que se ven son los de la Deck o los de Xbox | Sí, escritos (A, B, X, Y, L1, R1, L2, Vista, Menú; en un mando de Xbox, LB, RB, Start…). Pero la cruceta se escribe con ↑ ↓ ← →, que las letras del juego no traen (ver problema 4) | Medio, sin probar con Proton |
| No hace falta teclado, panel táctil ni pantalla táctil; si hay que escribir, teclado en pantalla | No hay campos para escribir (una prueba lo vigila) | Bajo |
| Resolución de la Deck por defecto | 1280×800 en pantalla completa la primera vez | Bajo |
| Texto legible (lo más chico, 9 px o más a 1280×800) | Interfaz: sí (≈ 11 px las mayúsculas al 120 %). Texto del mundo 3D: no (4 a 8 px) | **Alto** |
| Rendimiento con la configuración de fábrica | Nivel Deck (calidad Media al 75 % con FSR 1, tope de 40 FPS) sin medir nunca en una Deck | Medio |
| Sin lanzador ni avisos de compatibilidad | Sí | Bajo |

### Lo que medí

**Alto de las letras a 1280×800** (Valve recomienda que el carácter más chico mida 9 px o más):

| Texto | Mayúsculas | Minúsculas | ¿Llega a 9 px? |
|---|---|---|---|
| Lo más chico de la interfaz (ayuda de teclas, "Primer día · paso 2 de 5", gráficas) al **120 %**, como empieza la Deck (letra de 16 px) | ≈ 11 px | ≈ 8 px | Sí |
| Lo mismo al **100 %** (letra de 13 px) | ≈ 9–10 px | ≈ 6,5 px | Justo |
| Lo mismo al **85 %** (el mínimo del deslizador) | ≈ 8 px | ≈ 5,5 px | No (lo elige el jugador) |
| Aviso de lo que se mira (abajo al centro) al 120 % | ≈ 15 px | ≈ 11 px | Sí |
| Letrero de la carretilla en el mundo ("Fish: 4/12 · Ice 49%") | ≈ 12 px | — | Sí |
| Globo del cliente ("Bocachico · whole / Regular neighbor") desde detrás de la carretilla | ≈ 8 px | ≈ 6 px | **No** |
| "Order: … / Scaling 60%" escrito sobre la tabla de cortar | ≈ 7 px | ≈ 5 px | **No** |
| Pizarra de precios junto a la carretilla | ≈ 8 px | ≈ 6 px | **No** |
| "+$3.25" que sube al vender | ≈ 8 px (y tenue) | — | **No** |
| Globos vistos desde la calle (barrio_clientes) o en tercera persona | 4–6 px | — | **No** |
| Barrita de paciencia del cliente | ≈ 4 px de alto | — | (dibujo) |

El texto de la interfaz crece con "Tamaño del texto"; el texto 3D del mundo (`art/art_text.gd`: globos de 7 cm, letras
de cerca de 4 cm) no, y a 1280×800 hay un 26 % menos de píxeles para el mismo tamaño que a 1920×1080.
`docs/STEAM.md` dice que "la letra más chica queda de unos 16 píxeles": 16 px es el tamaño de la letra; las mayúsculas
miden unos 11 y las minúsculas unos 8. Igual pasa, pero conviene decirlo así.

**Contraste** (WCAG pide 4,5 a 1 para letra chica): texto claro sobre el azul noche de los paneles, 15,2 a 1; dorado,
8,6 a 1; los colores de estado sobre el panel, de 6,7 a 13,3 a 1 (bien). Texto de botones apagados con precio
("Buy permit $80.00"), 4,1 a 1 (poco). Entre sí, el amarillo de "algo caro" y el naranja de "muy caro" del modo para
daltonismo se diferencian solo 1,66 a 1 en luz.

**Tiempo de lectura de los avisos**: los comunes duran 2,5 s fijos y las explicaciones de la primera vez, 6 s. El juego
calcula con 25 letras por segundo; un adulto lee subtítulos cómodo a 15–17 letras por segundo y alguien lento, a unas
10. De los 50 avisos comunes, 15 pasan de 62 letras (lo que cabe en 2,5 s aun a 25 por segundo).

**Sobre el material**: las primeras capturas de la finca y del final (`capturar_empresa`, `capturar_final`) de las
carpetas "_120" salieron en realidad al 100 % (la herramienta fijaba la escala; el coordinador las repitió). Volví a
mirar las de la empresa ya al 120 % (de la 1 a la 11; la 12, el resumen de la noche, y las del final todavía no
estaban): la oficina y la libreta caben (la oficina, desplazándose) y su letra más chica mide ≈ 11 px de mayúscula, como
el resto de la interfaz. Lo del final (vender la empresa, el final) lo vi solo al 100 %. Para los subtítulos y los colores para daltonismo usé las capturas del Paso 8
de la Fase 12 (`capturas_p8/`); en ellas la paciencia todavía era el texto "Patience 14%", que hoy es una barrita.

## 2. Problemas

| # | Gravedad | Frecuencia | Problema | Dónde | Qué lo arreglaría |
|---|---|---|---|---|---|
| 1 | **Alta** | siempre | **El texto que flota en el mundo es muy chico y no crece con "Tamaño del texto"**: el pedido y el tipo de cada cliente, "Pedido / Escamar 60 %" en la tabla, la pizarra de precios, el "+$3.25" de cada venta, los letreros "E: comprar" y la barrita de paciencia. A 1280×800, desde detrás de la carretilla, las mayúsculas miden 7–8 px (minúsculas de 5–6); desde la calle o en tercera persona, 4–6 px; la barrita, unos 4 px de alto. Valve pide 9 px o más, y quien ve poco no tiene cómo agrandarlo. (Ayuda a medias: al mirar a un cliente o la tabla, lo mismo sale en grande abajo, pero hay que apuntar a cada uno.) | Calle y pescadería, todo el primer acto (capturas `barrio_clientes`, `barrio_carretilla_3p`, `3_primera_venta`, `4_explicacion_caro`, `tienda_clientes`); `art/art_text.gd`, `npc/npc_visuals.gd`, `npc/patience_bar.gd` | Que "Tamaño del texto" también agrande el texto 3D (multiplicar su `pixel_size` por la escala) y ponerle un mínimo en pantalla (si a esa distancia queda bajo ~10 px, crece); en la Deck, empezar con el texto 3D más grande. Además, una tarjeta "Fila" en el HUD con los pedidos en orden y su paciencia (1. Bocachico entero ▮▮▮▯ · 2. …). |
| 2 | **Alta** | siempre (2 veces por partida, obligatorias) | **El minijuego de las reparaciones pide reflejos y castiga, sin ninguna ayuda.** Una aguja va y viene sin parar y hay que pulsar 3 veces cuando está en la zona verde; cada fallo resta un acierto; la ventana es de 0,15 a 0,2 s por pasada (hasta 0,3 s con el taladro). No se puede ir más lento, hacerlo manteniendo pulsado ni saltarlo, y la tubería y la electricidad son obligatorias para terminar la obra y abrir la pescadería. Quien no puede pulsar a tiempo (temblor, reacción lenta, mando adaptado) se queda en la calle para siempre. | Obra del local de La Esperanza (`data/locals/local_esperanza.tres`: una tubería y una electricidad); `ui/timing_minigame.gd` | Opción "Ayuda en los minijuegos" en Accesibilidad: aguja a la mitad de velocidad, zona más ancha y que fallar no reste (como la máquina de la finca, D-270); o poder hacer esas dos tareas manteniendo pulsado, como las demás de la obra. |
| 3 | Media | siempre | **Los avisos de arriba no alcanzan a leerse.** Los comunes duran 2,5 s fijos aunque sean largos: "Another fish seller set up on your street…" tiene 132 letras (53 por segundo), la influenciadora 102, el matrimonio 98, la buena reseña 93, la inspección fallida 83. Las explicaciones de la primera vez duran 6 s con hasta 159 letras (27 por segundo) y salen una sola vez. No hay dónde volver a leerlos: el truco de pausar justo a tiempo (el aviso se congela detrás de la pausa) nadie lo sabe. Afecta a quien lee lento, con dislexia o en su segundo idioma. | `ui/hud.gd` (`show_toast` 2,5 s, `IMPORTANT_SECONDS` 6, `READ_CHARS_PER_SECOND` 25); `world/event_director.gd`; `GameState.hint_once` | Que la duración salga del largo (por ejemplo, 2 s más 1 s por cada 12 letras, nunca menos de lo pedido); opción "Tiempo de los avisos" (normal, ×1,5, ×2, hasta cerrarlo con un botón); "Últimos avisos" en la pausa; y las explicaciones de la primera vez también en "Cómo jugar". |
| 4 | Media | siempre en la Deck (a confirmar) | **Las letras del juego no traen ↑ ↓ ← → ✓ ✗** (Nunito no tiene ninguno; Baloo 2, solo las flechas). En las capturas salen bien porque Linux pone otra letra, pero el juego se exporta solo para Windows y en la Deck corre con Proton, donde nadie lo probó. Si salen como cuadritos, en la ayuda del mando "Cruceta ↑: construir" y "Cruceta ↓: ayuda" quedan iguales (y en el modo construir "←/→ mueble, ↑/↓ categoría"), y se pierde la ✓ de la zona verde de la máquina de la finca, que es justo la señal para daltonismo (también la usan la libreta, "✓ Selected" y los "✓ Buy" de la oficina). | `assets/fonts/`; textos `PAD_DPAD_*`, `HELP_PAD`, `HELP_PAD_PLANT`, `BUILD_HELP_PAD`, `ZONE_SELECTED`, `BUILD_NOT_READY`; `ui/machine_gauge.gd`, la libreta y la oficina de la finca | Agregar al tema una letra de reserva con esos signos (con licencia OFL, por ejemplo un recorte de DejaVu Sans o Noto Sans Symbols 2) o dibujarlos como íconos, como ya se hizo con ● y ○ en el minijuego; probarlo una vez con Proton. |
| 5 | Media | siempre | **En la pizarra de precios, "justo", "algo caro" y "muy caro" se dicen solo con el color del número** (verde, amarillo, rojo; con la opción, azul, amarillo, naranja). Con daltonismo rojo-verde, el verde y el amarillo se confunden; con la opción, el amarillo y el naranja casi no se diferencian en luz (1,66 a 1). El precio de referencia está al lado, pero el límite de "algo caro" (+15 %) no se dice. La página de Accesibilidad promete que "los estados también llevan ícono, número o texto". | `ui/price_menu.gd` (`_update_row`) | Una palabra o un ícono en cada fila ("justo", "algo caro", "muy caro", o ✓ ! ✗ dibujados) y decir en la ayuda que "algo caro" es hasta un 15 % sobre la referencia. |
| 6 | Media | siempre (para quien no usa ratón) | **No se puede mirar con el teclado**: girar la cámara solo se hace con el ratón o el stick derecho, y "mirar" no está en Cambiar teclas. Quien juega solo con teclado (con una mano o con un teclado adaptado) no puede apuntar a nada. | `autoload/settings.gd` (`look_up/down/left/right` sin teclas; `REBINDABLE_ACTIONS`) | Cuatro acciones "Mirar" con teclas de fábrica (por ejemplo I, J, K, L) que se puedan cambiar; mejor aún, una mira que se pegue sola a lo que se puede usar. |
| 7 | Media | siempre en el segundo acto | **La plata sale sin separador de miles**: "$29993180.00", "$243180.00". Con baja visión, dislexia o discalculia no se lee de un vistazo cuántos millones son (ya lo anotó la revisión visual). | `GameState.format_money`: HUD, oficina, resumen de la noche, vender la empresa | Separadores según el idioma ("$29.993.180" en español, "$29,993,180" en inglés) y sin centavos desde los miles. |
| 8 | Media | siempre (riesgo, sin medir) | **El rendimiento en la Deck nunca se midió.** Valve exige que el juego ande fluido con la configuración de fábrica para darle el sello; el nivel Deck (Media al 75 % con FSR 1 y 40 FPS) es una suposición. | `docs/STEAM.md` ("Pendiente: medir con F3 en una Deck"); D-222 a D-225, D-279 | Medirlo en una Deck (o en un equipo parecido) con la plaza llena y la finca llena antes de pedir la revisión. |
| 9 | Media | a veces | **No hay forma de bajar la presión del tiempo.** El día dura unos 10 minutos, los clientes se cansan, los domicilios vencen y todo eso baja la reputación. Quien es lento por motricidad o por cómo procesa la información pierde clientes y puede caer en el pozo que mostró el perfil simulado "novata" (reputación 0 y más de 5 horas sin avanzar). En la finca hay velocidad ×1 a ×3, pero solo para apurar. | `npc/customer.gd` (paciencia), `world/shop/delivery_desk.gd` (plazos), `docs/beta/notas/perfiles.md` | Opción "Ritmo tranquilo" (paciencia ×1,5 o ×2, plazos y día más largos) sin castigo en logros, y un aviso que diga qué hacer cuando la reputación está muy baja. |
| 10 | Baja | siempre (cada noche) | **Foco confuso en el resumen del día**: "✓ Selected" lleva el mismo borde dorado que marca el foco; con el mando o el teclado se ven dos botones con borde dorado y no se sabe cuál está seleccionado. | `ui/day_summary.gd` (`_mark_chosen`); captura `capture_pad/resumen` | Marcar lo elegido sin borde dorado (relleno y ✓ dibujado), o un foco más grueso o con otra forma. |
| 11 | Baja | siempre | **La mira es un punto blanco de unos 5 px** que se pierde sobre fondos claros (la tabla, el hielo); se vuelve anillo al apuntar a algo, pero no se puede agrandar ni cambiar de color. | `ui/hud.gd` (`Crosshair`) | Opción de tamaño (×1 a ×3) y de color o contorno de la mira. |
| 12 | Baja | siempre | **Correr es solo manteniendo** (Shift, o hundir el stick izquierdo mientras se mueve): con el mando cansa y cuesta con poca fuerza en las manos. | `player/player.gd` | Opción "Correr: alternar" (un toque empieza, otro para). |
| 13 | Baja | siempre en el modo construir | **Si un mueble cabe se ve solo por el color de la vista previa** (verde o rojo; con la opción, azul o naranja); el texto de que no se puede poner sale solo después de intentarlo. | `world/build/build_mode.gd` | Un ícono o una palabra junto a la vista previa ("No cabe"), o un rayado en la que no cabe. |
| 14 | Baja | siempre | **Botones apagados que dicen un precio con contraste 4,1 a 1** ("Buy permit $80.00" en el resumen; en la oficina de la finca, "Buy · $2000000.00 · $1756820.00 short"): el jugador necesita leer ese precio y cuánto le falta. | Resumen del día (`capture_pad/resumen`), oficina de la finca (`capturar_empresa/10_oficina_abajo`) | Gris más claro para el texto apagado (4,5 a 1 o más) o el precio fuera del botón. |
| 15 | Baja | a veces | **"Menos movimiento" no calma todo.** Sí calma los pescados (no colean y el rebote baja al 30 %), la flecha dorada, el rebote de los menús y el destello del minijuego. No calma la aurora (una cortina grande que ondula en el cielo toda la noche polar), el vapor de las máquinas, el confeti y los destellos, la plata que sube al vender ni la lluvia. No hay destellos peligrosos: nada parpadea 3 veces por segundo o más, y no hay temblor de cámara. | `world/tycoon/aurora.gdshader`, `world/art/ambient_fx.gd`, `world/tycoon/plant_line_view.gd`, `world/money_popup.gd` | Con la opción: aurora quieta y más tenue, sin confeti ni destellos, la plata aparece fija en vez de subir, y vapor y lluvia con menos partículas. |
| 16 | Baja | a veces | **Subtítulos justos**: cubren lo esencial (teléfono, ladrón, cliente molesto, multa, fanfarria), pero vienen apagados y el juego no los ofrece al empezar; no se puede cambiar su tamaño ni su fondo, duran 3,5 s y no dicen qué hacer ("[Phone ringing]" en vez de "[Teléfono: pedido nuevo]"). No hay voces, así que no faltan subtítulos de diálogo. | `autoload/audio.gd` (`CAPTIONS`), `ui/hud.gd` (`show_caption`) | Preguntar al empezar la primera partida (subtítulos y tamaño del texto juntos), opción de tamaño y fondo, y subtítulos que digan qué pasa. |
| 17 | Baja | a veces (a confirmar en la Deck) | **Mover el ratón cambia las ayudas a teclado** (más de 14 px). En la Deck, si Steam usa el panel táctil derecho como ratón, al tocarlo salen teclas (E, Tab…) en vez de botones, y Valve pide no mostrar teclas mientras se juega con los controles de la Deck. | `autoload/settings.gd` (`_input`, `MOUSE_SWITCH_PIXELS`) | Con `SteamDeck=1`, pasar a teclado solo al pulsar una tecla, nunca por mover el ratón. |
| 18 | Baja | a veces | **No hay brillo ni gamma**: las noches y la noche polar quedan oscuras para quien ve poco. | Opciones | Un deslizador de brillo en Opciones. |
| 19 | Baja | a veces | **Salir a mitad del día pierde lo hecho ese día** (se guarda solo al terminarlo; el botón lo avisa). Quien tiene que parar de golpe (cansancio, dolor, cuidar a alguien) pierde hasta 10 minutos. | Pausa: "Menú principal (pierde el día)" | Guardar al salir desde la pausa, o un punto guardado al empezar cada día. |
| 20 | Baja | rara | **Modo foto (F10), informe de errores (F8) y FPS (F3) solo tienen tecla**: con el mando no se alcanzan, y Valve pide que todo se pueda con los controles de fábrica. | `autoload/settings.gd`; `ui/pause_menu.gd` | Botones "Modo foto" e "Informar un error" en la pausa. |
| 21 | Baja | rara | **El mando no se reasigna dentro del juego** (en Steam sí, con Steam Input, y Valve lo acepta) y las teclas del modo construir (R, X, Z, Q/E, coma, punto, Re Pág/Av Pág, Enter, Retroceso) son fijas. | Cambiar teclas | Decir en Cambiar teclas que el mando se cambia desde Steam ("The gamepad does not change" suena a que no se puede) y agregar las del modo construir. |

## 3. Lo que ya está bien

- **Una página de Accesibilidad propia y clara** (Opciones → Accesibilidad): tamaño del texto, mantener o tocar para
  trabajar, colores para daltonismo, menos movimiento y destellos, subtítulos, con una explicación corta. Cabe en la
  Deck en los dos idiomas.
- **Tamaño del texto del 85 al 140 %**, y en pantallas chicas como la de la Deck el juego empieza solo en pantalla
  completa y al 120 %: la letra más chica de la interfaz queda en unos 11 px de mayúscula, por encima de lo que pide
  Valve. A 1280×800, al 120 %, todo cabe en español y en inglés (menús, mayorista, ferretería, resumen, construir); lo
  que no cabe al 130–140 % se desplaza solo hasta el botón con foco.
- **Contraste alto en menús y HUD**: texto claro sobre azul noche (15 a 1), dorado (8,6 a 1), letras del HUD con
  contorno y tarjetas oscuras detrás. Las letras (Nunito y Baloo 2) son redondas y fáciles de leer.
- **"Mantener pulsado para trabajar" se puede apagar**: un toque empieza a escamar, limpiar o pintar y otro lo para.
  Los textos de ayuda cambian solos ("Haga clic" en vez de "Mantenga clic").
- **Colores para daltonismo bien pensados** (azul y naranja de la paleta de Okabe e Ito) en la paciencia, el modo
  construir, la gráfica y el libro de cuentas, el mapa, el mayorista y el tablero de obras, y las ayudas que nombran
  colores cambian de palabra. La paciencia es una barrita que se acorta (no solo color), la máquina de la finca lleva
  una ✓ y fallarle no castiga, y el pescado dice su frescura en texto al mirarlo.
- **Mirar algo lo explica en grande**: al apuntar a un cliente sale su pedido abajo, en letra grande y con la tecla
  dibujada; la tabla dice el paso y el porcentaje; el objetivo de arriba a la derecha siempre dice qué hacer ahora, y
  la flecha dorada señala dónde.
- **Avisos en fila**: no se tapan unos a otros, los importantes no se acortan, y pausar los congela.
- **Mando completo**: cada menú abre con el foco adentro, B vuelve, el foco se ve (borde dorado de 3 px), las ayudas
  pasan a los botones del mando apenas se toca y en la Deck usan sus nombres (L1, R1, L2, Vista, Menú). No hace falta
  el panel táctil ni la pantalla táctil, no hay campos para escribir y no hay lanzador.
- **Cambiar teclas** para 13 acciones de teclado y ratón, con aviso de choques y de teclas fijas; el modo construir se
  puede usar con el teclado solo.
- **Cámara cómoda**: campo de visión de 60 a 100, sensibilidad del ratón y del mando, invertir el eje vertical, sin
  temblor de cámara y sin destellos rápidos.
- **Sonido por separado** (general, música, efectos y ambiente) y **subtítulos** de los sonidos que avisan de algo;
  todo el diálogo es texto (no hay voces que subtitular).
- **Pausas y castigos razonables**: se puede pausar siempre (Esc o Start); los menús pausan el juego, así que leer el
  mayorista o el resumen no cuesta tiempo; el juego se guarda solo cada noche; el ladrón solo se lleva un pescado y el
  minijuego de la finca no castiga fallar.
- **La lista de Valve ya está escrita** en `docs/STEAM.md`, con lo pendiente dicho con honestidad.

**Si la página de Steam les deja declarar funciones de accesibilidad**: hoy sí pueden decir que tiene tamaño de texto
ajustable, colores para daltonismo, subtítulos de sonidos, volumen por separado y opciones de cámara (campo de visión y
sensibilidad). Hoy no pueden decir que se juega sin pulsar a tiempo (minijuego de reparaciones), solo con teclado (no
se mira con teclas) ni que se guarda en cualquier momento.
