Esta es una revisión de jurado SIMULADA (un agente, no una persona) de accesibilidad para la Fase 21 de "Fish Business Simulator".

# Jurado de accesibilidad · Fase 21 · ronda 1

**Qué se miró**: 35 capturas a 1280×800 con el texto al 120 % (8 de `menus_en`, 5 de `menus_es`, 9 de `barrio_en`,
3 de `cap/despues_1.2_*`, 5 de `empresa_es`, 7 de `final`), `FASE_21.md`, D-350 a D-358, las filas de `PROBLEMAS.md`
pedidas, las medidas `texto_*.md` y el código de `world_text.gd`, `art_text.gd`, `ui_style.gd`, `settings.gd`
(`_input`), `pause_menu.gd`, `goals_page.gd`, `game_state.gd` y `customer.gd`. Los contrastes de `ui_style.gd` se
calcularon otra vez con la fórmula de WCAG.

**Lo que está bien** (comprobado):
- Todos los menús (principal, opciones, accesibilidad, teclas, gráficos, partidas, cuentas, créditos) caben enteros a
  1280×800 al 120 % en los dos idiomas. No hay nada cortado ni encimado en ellos.
- El foco se ve bien: borde dorado de 3 px en todos los menús. En el resumen, "✓ Selected" ya no usa el borde dorado
  (P-42 arreglado, se ve en `barrio_resumen.png`).
- Contrastes: el texto apagado da **7,2 a 1** y el riel del deslizador **3,4 a 1**, como dice D-358. Cuando Accesibilidad
  se abre sobre Opciones, la ventana de atrás se oscurece (P-54).
- La plata con separador de miles en los dos idiomas ($29,993,180 / $243.180).
- "Menos movimiento" también frena la aurora (`plant_site.gd`, `motion_scale()`). Hay subtítulos, colores para
  daltonismo (verde→azul y rojo→naranja), "mantener o un toque" y duración de los avisos.
- En la Deck, el texto empieza al 120 % y en pantalla completa (`apply_first_run_defaults`). Mover el panel táctil ya no
  cambia las ayudas a teclado (P-55, `settings.gd` línea con `not on_steam_deck`).
- Los 10 últimos avisos salen en "Misiones y logros" (`goals_page.gd`), y la página se desplaza con el mando.

## Problemas

### A1 · alta · Los globos y letreros de la carretilla se montan unos sobre otros y se salen del borde
- **Dónde**: `barrio_carretilla.png`, `barrio_carretilla_3p.png`, `barrio_clientes.png`, `barrio_vehiculo_mejorado.png`,
  `despues_1.2_carretilla.png`, `despues_1.2_carretilla_3p.png`, `despues_1.2_clientes.png`.
- **Qué pasa**: "2 × Bocachico · in steaks" queda encima de "Red tilapia · cleaned". "Trash bin" / "Caneca de basura"
  tapa "Order: Red tilapia · cleaned / Scaling 60%" (justo el avance del trabajo). La pizarra "PRICES PER KILO" tapa
  "Order: … cleane" y "Red snapper $13.00/". En `barrio_carretilla.png` y `despues_1.2_carretilla.png` se lee
  "chama · filleted" / "hama · en filete", cortado en el borde izquierdo. En `barrio_carretilla_3p.png` se lee
  "ke $2.10?". Ahora que el texto es más grande (D-355), se encima más. Esto rompe la meta del aspecto 7, "nada cortado
  ni superpuesto". P-41 sigue abierto (lo pasaron a la Fase 23).
- **Arreglo**: que los textos del mundo se acomoden en pantalla. Cada cuadro, proyectar el rectángulo de cada globo y,
  si choca con otro, subirlo o esconder el de más lejos o el de menos prioridad. Prioridad: pedido del que se atiende
  > oferta de regateo > progreso de la tabla > los demás globos > nombres de objetos. Que el nombre de un objeto
  ("Trash bin") salga solo cuando se mira y nunca tape el progreso de la tabla. Que un globo que se sale del borde se
  pegue a 16 px del borde (o tenga una flechita) en vez de cortarse. No dejar esto para la Fase 23 si la meta de esta
  fase es "nada encimado".

### A2 · alta · En la planta (acto 2), los nombres y el estado de las estaciones no se pueden leer
- **Dónde**: `04_la_nave.png`, `05_la_planta_con_muelle.png`, `06_el_complejo.png`, `plant_line_view.gd`
  (líneas 404 a 420).
- **Qué pasa**: los letreros de las estaciones ("Eviscerado", "Lavado", "Sierra de cortes"…) y la línea naranja de
  estado ("No da abasto"), que es la que avisa qué máquina frena la línea, miden unos 3 a 7 px de alto. Las de atrás no
  se leen nada. Además, "ón y pesaje" / "ecepción y pes" se cortan en el borde izquierdo. Son tamaño BUBBLE, así que
  `WorldText` sí los agranda, pero el tope (×1,4 × 1,2 = ×1,68) no alcanza a 10–25 m. Tampoco se midieron: `texto_*.md`
  solo mide 4 vistas del acto 1.
- **Arreglo**: medir también la planta con `tests/medir_texto.tscn` (vista de entrada, mitad de la línea, vista desde
  arriba). Para el estado, poner una lista de estaciones con su estado en el HUD o en la oficina: "Línea 1 · Enlatadora:
  no da abasto". Así la información no depende de un texto 3D lejano. O dar a los letreros de estación un tope más alto
  y que la etiqueta de estado salga solo en la estación más cercana o en la que se mira.

### A3 · media · El mínimo de 9 px no se cumple siempre, y el resumen de la fase dice que sí
- **Dónde**: `texto_despues_120.md`, `texto_despues_100.md`, `FASE_21.md` ("no baja de 9 píxeles"), `world_text.gd`
  (`MAX_GROW`).
- **Qué pasa**: al 120 %, la pizarra (tamaño "near") mide **8,7 px** en `clientes` y el pedido mide **8,9 px** en
  `carretilla_3p`. Al 100 %, lo más chico mide **7,2 px** y los globos **7,5 px**. El 100 % es el valor de fábrica en un
  monitor normal. En una ventana de 1280×800 en un monitor grande, el 120 % automático no se activa. La causa es el
  tope de `MAX_GROW`, no la regla.
- **Arreglo**: subir el tope de "near" lo justo para que llegue a 9,0 px al 100 % desde las 4 vistas, o apartar un poco
  la pizarra para que no quede de canto. Corregir la frase de `FASE_21.md`: "no baja de 9 px con el texto al 120 %,
  salvo la pizarra de lejos, que mide 8,7". Agregar una prueba que falle si algo mide menos de 9 px en las vistas
  medidas.

### A4 · media · La oferta del regateo ("Would you take $2.10?") es chica, amarilla y queda tapada
- **Dónde**: `barrio_clientes.png`, `barrio_vehiculo_mejorado.png`, `barrio_carretilla_3p.png`, `customer.gd` línea 317.
- **Qué pasa**: el paso del tutorial pide responder al regateo ("E accepts, right click keeps the price"), pero el globo
  con el precio ofrecido se ve de unos 6–7 px. La pizarra lo tapa (`barrio_vehiculo_mejorado.png`) o se corta en el
  borde (`barrio_carretilla_3p.png`). Este texto no está en las medidas.
- **Arreglo**: mostrar también la oferta en la interfaz 2D, junto al paso del tutorial o en la ayuda del objetivo
  ("Haggler offers $2.10 · E accept · RMB keep"). Darle la prioridad más alta en el acomodo de A1 y medirlo en
  `medir_texto`.

### A5 · media · No hay pruebas con mando, ni de la pausa, ni de "Misiones y logros"
- **Dónde**: la carpeta `f21/capturas/pad_en/` está **vacía**. No hay captura de la pausa ni de la lista de avisos.
- **Qué pasa**: no se pueden ver los íconos y nombres de botones del mando ni los de la Deck (L1, ☰), ni que la pausa
  con sus botones nuevos (Foto, Reporte, FPS) quepa a 1280×800 al 120 %. Tampoco cómo se lee la lista de los 10 avisos.
  Todas las capturas del juego muestran la ayuda de teclado ("press E", "Mantenga clic"). Un revisor de Deck Verified
  lo pide primero.
- **Arreglo**: capturar con el perfil "mando" y `SteamDeck=1`: la calle con el tutorial, la tabla, el regateo, la
  pausa, "Misiones y logros" con 10 avisos, el resumen y la oficina del acto 2. En español y en inglés, al 120 %.

### A6 · media · La ayuda de controles de 4 renglones sigue en el acto 2
- **Dónde**: `05_noche_polar_aurora.png` (día 89), `01_muelle_flota_y_jaulas.png`, `03_la_exportadora.png`,
  `04_la_nave.png`.
- **Qué pasa**: según P-40, la ayuda completa solo sale hasta la primera venta. En la finca sigue entera el día 89 y tapa
  unos 450×110 px abajo a la izquierda (sobre el muelle y la banda).
- **Arreglo**: aplicar la misma regla en el acto 2: recogerla después de la primera caja vendida o del primer día, o
  dejar un renglón ("F1 / ☰: ayuda") y que vuelva entera con F1.

### A7 · media · Los avisos de arriba tapan los globos y los letreros
- **Dónde**: `barrio_carretilla.png`, `despues_1.2_carretilla.png` ("Bocachico…", "Mojarra roja · limpio / Vecina
  habitual" se ven debajo del aviso semitransparente), `03_la_exportadora.png` (el letrero "The export house" queda
  detrás del aviso y del HUD), `despues_1.2_clientes.png` (el marcador amarillo flotante se monta sobre el aviso).
- **Qué pasa**: el texto naranja del aviso queda encima de letras blancas del mundo. Se pierde el contraste y se leen
  dos textos a la vez. P-74 y P-53 siguen abiertos.
- **Arreglo**: fondo del aviso opaco (alfa ≥ 0,95), o esconder los textos del mundo que caen bajo su rectángulo
  mientras está en pantalla. Dibujar el marcador amarillo por debajo de la capa de los avisos.

### A8 · baja · Los avisos para releer no se borran ni se guardan, y no incluyen los subtítulos
- **Dónde**: `game_state.gd` (`recent_notices`: no se vacía en `new_game()` ni al cargar, y no está en el guardado).
- **Qué pasa**: si en una misma sesión se carga otra partida o se empieza una nueva, "Misiones y logros" muestra los
  avisos de la partida anterior. Al cerrar el juego se pierden. Los subtítulos de sonidos (`Audio.captioned`) no
  quedan. Además se guarda el texto ya traducido, así que no cambia si se cambia el idioma.
- **Arreglo**: vaciar `recent_notices` en `new_game()` y al cargar, guardarla con la partida (guardar la clave y los
  argumentos, no el texto traducido) y agregar los subtítulos marcados como "sonido".

### A9 · baja · Los botones nuevos de la pausa (Foto, Reporte, FPS) son chicos
- **Dónde**: `pause_menu.gd` (fila `ToolsRow`: `Button.new()` con `SIZE_DETAIL` y sin `custom_minimum_size`).
- **Qué pasa**: son más bajos y angostos que los demás botones de la pausa. En la pantalla táctil de la Deck son un
  blanco chico. No hay captura para ver su tamaño real.
- **Arreglo**: alto mínimo de 48 px (en la escala de la interfaz) y ancho mínimo de 140. Si no cabe, mover la fila a
  una segunda columna o a "Opciones" > "Herramientas".

### A10 · baja · En la Deck, tocar la pantalla o hacer clic con el panel táctil todavía cambia las ayudas a teclado
- **Dónde**: `settings.gd` `_input`: `InputEventMouseButton` cambia a teclado también con `on_steam_deck`.
- **Qué pasa**: Godot convierte un toque de la pantalla en un clic de ratón, y Steam Input hace lo mismo con el clic del
  panel derecho. Un solo toque pasa todas las ayudas a "E / Clic izquierdo" mientras se juega con los botones.
- **Arreglo**: con `on_steam_deck`, cambiar a teclado solo con `InputEventKey`, o volver a las ayudas de mando con el
  siguiente botón del mando, que ya lo hace, y no mostrar ayudas de teclado por un toque (`InputEventScreenTouch` /
  `event.device == -1` emulado).

### A11 · baja · Los interruptores apagados casi no se ven
- **Dónde**: `opciones.png`, `accesibilidad.png` (en y es), `graficos_avanzados.png`.
- **Qué pasa**: encendido y apagado se distinguen sobre todo por el color de fondo (verde azulado o azul oscuro). El
  ícono del interruptor mide unos 20×12 px, y apagado es una perilla gris oscura sobre fondo oscuro. No hay texto que
  diga el estado.
- **Arreglo**: escribir "On/Off" ("Sí/No") junto al interruptor y darle al ícono apagado un borde claro (≥ 3 a 1).

### A12 · baja · "Message duration" sigue diciendo "100 %" con la perilla a la izquierda
- **Dónde**: `menus_en/accesibilidad.png`, `menus_es/accesibilidad.png`.
- **Qué pasa**: P-76 tenía dos partes. El contraste del riel se arregló, pero la etiqueta no. "100 %" con la perilla en
  el mínimo parece "al máximo".
- **Arreglo**: mostrar "×1.0" a "×2.0" (o "Normal / Larga / Muy larga").

### A13 · baja · Un botón apagado se parece mucho a uno encendido, y no dice por qué está apagado
- **Dónde**: `ui_style.gd` (`COLOR_BUTTON_DISABLED`), `partidas.png`, `barrio_menu_ferreteria.png`.
- **Qué pasa**: el fondo apagado contra el normal da solo **1,3 a 1** y el texto apagado contra el normal **1,9 a 1**.
  El texto se lee bien (7,2 a 1), pero cuesta saber si el botón está apagado. En la ferretería, "Buy" del triciclo
  ($180) se ve igual que los demás con $142.79 en el bolsillo: no se sabe que no alcanza.
- **Arreglo**: al botón apagado, agregar un ícono (candado) o un texto corto con la razón ("Need $37.21"). En las
  compras, mostrar lo que falta aunque el botón siga activo.

### A14 · baja · En el libro de cuentas, el día con pérdida es una raya de 2 px
- **Dónde**: `menus_en/cuentas.png`, `menus_es/cuentas.png` (D8).
- **Qué pasa**: la barra de D8 es una línea roja de 2 px. No se sabe si fue pérdida o cero ni cuánto, y el rojo junto
  al verde es una diferencia que con daltonismo cuesta ver (fuera del modo daltonismo).
- **Arreglo**: barras negativas hacia abajo del eje, con su monto escrito encima o debajo de cada barra, y un "−" o un
  ícono para la pérdida.

### A15 · baja · Oficina del acto 2: la velocidad elegida se marca solo con color y el primer renglón queda cortado
- **Dónde**: `04_oficina_flota_y_exportadora.png`.
- **Qué pasa**: la velocidad elegida (×1) se distingue de ×2 y ×3 solo por un azul verdoso más claro. "✓ Buy ·
  $2,000,000" usa la ✓ (que en el resumen significa "elegida") en un botón de compra. El renglón "Partners: 12 (+24%…"
  queda cortado a la mitad debajo del título. En `barrio_resumen.png`, la tercera opción de "Where to work tomorrow?"
  también se ve cortada abajo.
- **Arreglo**: marcar lo elegido con "✓ ×1" (igual que "✓ Selected"). Quitar la ✓ de los botones de compra (o usar
  "+"). Que la lista empiece pegada arriba sin cortar un renglón y que muestre un degradado o "▼ más" cuando hay más
  abajo.

### A16 · baja · En el acto 2, los letreros del mundo se ven a través de los menús
- **Dónde**: `06_resumen_con_vender.png` ("The fleet and fish farm" detrás de "By-products…"),
  `barrio_menu_ferreteria.png` ("HARDWARE STORE" detrás de las filas), `world_text.gd` `_hide_behind_menus()` (solo
  busca `day_site`).
- **Qué pasa**: el letrero se ve, tenue, detrás del texto del menú y le quita contraste. El arreglo de P-52 solo
  funciona en los lugares del acto 1.
- **Arreglo**: esconder los Label3D también en la planta (grupo común "sitio con menús") o hacer los paneles opacos
  (alfa 1,0) en los menús de pantalla completa.

### A17 · baja · Los botones del mando no se pueden cambiar en el juego
- **Dónde**: `cambiar_teclas.png` ("The gamepad does not change").
- **Qué pasa**: en la Deck lo cubre Steam Input, pero en un PC con mando sin Steam Input, quien no puede usar un botón
  no tiene salida. Las teclas F3, F8 y F10 tampoco están en la lista.
- **Arreglo**: agregar una columna de mando a "Change keys" (como mínimo: trabajar, lanzar, ñapa, cámara, mapa) y
  sumar F3, F8 y F10.

### A18 · baja · Texto blanco del mundo sobre paredes claras
- **Dónde**: `02_porton_de_la_nave.png` ("La nave · $20.000" sobre lámina gris claro), `barrio_carretilla_3p.png`
  (globos sobre la pared rosada).
- **Qué pasa**: el contorno oscuro es fino y sobre fondo claro el contraste cae.
- **Arreglo**: un contorno más grueso o una placa oscura semitransparente detrás de los textos tamaño "hint" y
  "bubble".

### A19 · baja · Las bandejas "de primera" y "trofeo" se distinguen por color
- **Dónde**: `03_comprar_la_nave.png` ("las bandejas de primera llevan una marca azul y los ejemplares trofeo, una
  dorada").
- **Qué pasa**: con tritanopía, el azul y el dorado se confunden. No se vio en ninguna captura si hay otra señal.
- **Arreglo**: una forma distinta para cada marca (★ para trofeo, ● para primera), que también sirva con los colores
  para daltonismo.

## Nota

**Accesibilidad: 3 de 5.**
Los menús están limpios, caben enteros en los dos idiomas, tienen buen foco y buen contraste, y hay opciones de
accesibilidad completas para un indie. Pero en el juego mismo (la carretilla y la planta), los textos del mundo se
encima, se cortan o no se leen. Además, no hay ninguna prueba con mando, que es lo primero que mira Deck Verified.

## ¿"Nada cortado ni superpuesto a 1280×800 con texto al 120 %"?

**No.**

Capturas que lo rompen:
- Encimado o cortado en el mundo (grave): `barrio_carretilla.png`, `barrio_carretilla_3p.png`, `barrio_clientes.png`,
  `barrio_vehiculo_mejorado.png`, `despues_1.2_carretilla.png`, `despues_1.2_carretilla_3p.png`,
  `despues_1.2_clientes.png`, `04_la_nave.png`, `06_el_complejo.png`.
- Aviso o HUD sobre un letrero: `03_la_exportadora.png`.
- Listas que cortan un renglón al desplazarse (leve): `04_oficina_flota_y_exportadora.png`, `barrio_resumen.png`.

Pasan sin problema: los 16 menús (`menus_en`, `menus_es`), `barrio_menu_mayorista.png`,
`barrio_menu_ferreteria.png` (salvo el letrero tenue de A16), `03_comprar_la_nave.png`, `06_resumen_con_vender.png`,
`07_vender_la_empresa.png`, `08_el_final.png`.

**Cuenta**: 2 altas (A1, A2), 5 medias (A3 a A7), 12 bajas (A8 a A19).
