Esta es una revisión de jurado SIMULADA (un agente, no una persona) de accesibilidad para la Fase 21 de "Fish Business Simulator", ronda 2.

# Jurado de accesibilidad · Fase 21 · ronda 2

**Qué se miró**: 38 capturas con la herramienta Read (1280×800, texto al 120 %):
- `f21/capturas2/barrio_en`: carretilla, carretilla_3p, clientes, vehiculo_mejorado, vista_larga, resumen,
  menu_ferreteria, menu_mayorista (8).
- `f21/capturas2/barrio_es`: carretilla, carretilla_3p, clientes, vehiculo_mejorado, ferreteria, menu_ferreteria,
  mayorista, local_en_venta, resumen (9).
- `f21/capturas2/finca_en`: las 12 (01 a 12).
- `f21/cap2`: r5_carretilla, r5_carretilla_3p, r5_clientes (3).
- `f21/capturas/pad_en`: mando, resumen (2, son nuevas).
- `f21/final`: 03_la_exportadora, 04_oficina_flota_y_exportadora, 05_noche_polar_aurora (3, tomadas **antes** de los
  cambios, a las 02:25).
- `f21/capturas/menus_es/accesibilidad.png` (1).

También se leyó: D-359, los commits `d95493a` y `d1aed91` (diff completo), `autoload/world_text.gd`,
`world/tycoon/plant_line_view.gd`, `ui/plant_office_menu.gd`, `ui/plant_board_menu.gd`, `world/trash_can.tscn`,
`translations/textos.csv`, `docs/fases/FASE_21.md` y `texto_despues_120.md` (y su diff contra la ronda 1).

Nota: las capturas "Quick test (F6)" usan plata de prueba; no se cuentan diferencias de números por eso.

**Lo que mejoró de verdad** (comprobado):
- En la vista de cerca (`barrio_carretilla.png`, en/es) la pizarra, el pedido y el avance se leen limpios y grandes.
- Los nombres de las estaciones de la planta ahora son tamaño "indicación": "Gutting", "Filleting machine", "Canning
  machine", "Crab cooker" se leen de cerca (`04`, `05`, `06`, `07` de `finca_en`).
- En la Deck, un toque en la pantalla ya no pasa las ayudas a teclado (`settings.gd`, `not on_steam_deck`).
- Hay 2 capturas con mando (`pad_en/mando.png`, `pad_en/resumen.png`): la ayuda de mando de 3 renglones cabe y el
  resumen cabe entero.
- Los avisos para releer se borran al empezar una partida nueva.
- Los botones Foto / Reporte / FPS de la pausa tienen ahora 170×48 (en el código).

## Estado de los problemas de la ronda 1

| # | Tema | Estado | Por qué |
|---|---|---|---|
| A1 | Globos de la carretilla encimados y cortados | **mejor** | De cerca y en `vehiculo_mejorado` la pizarra ya no tapa el pedido. Pero en la vista de 3.ª persona sigue igual: en `barrio_en/barrio_carretilla_3p.png` y `barrio_es/barrio_carretilla_3p.png` "2 × Bocachico · in steaks / en postas" choca con "Red tilapia · cleaned / Mojarra roja · limpio"; la pizarra sigue encima de "Order: Red tilapia · cleane" / "Pedido: Mojarra roja · limpi"; "Red snapper $13.00/" y "Pargo rojo $13,00/k" se cortan; "ke $2.10?" / "n $2,10?" sigue cortado en el borde izquierdo. Lo atenuado no desaparece: se sigue viendo encima (ver B1). |
| A2 | Planta: nombres y estado ilegibles | **mejor** | Los nombres crecieron. Pero la línea de estado naranja ("Can't keep up") sigue en tamaño globo: unos 5–6 px, naranja sobre la pared salmón (`05`, `06`, `07`). En `08_vista_desde_arriba.png` no se lee nada. Se cortan en el borde: "eceiving and weighing" (`04`), "ing / ing" (`05`), "Live ta…" (`06`), "Packing and loadi" (`07`). La planta sigue sin medir en `texto_*.md` y no hay lista de cuellos de botella en el HUD. |
| A3 | Mínimo de 9 px | **peor** | En `texto_despues_120.md` el globo más chico bajó de **9,0 a 7,8 px** ("Cachama · en filete", vista clientes); "Bocachico" bajó de 10,6 a 9,3 y "Mojarra roja · limpio" de 10,8 a 9,8 (en 3p). La pizarra sigue en 8,7 y el pedido en 8,9. `FASE_21.md` (línea 21) sigue diciendo "no baja de 9 píxeles". No hay una prueba que falle por debajo de 9 px. |
| A4 | Oferta del regateo chica y tapada | **igual** | "Would you take $2.10?" / "¿Me la deja en $2,10?" sigue de unos 6–7 px, amarilla, pegada a "Cachama · filleted" (`barrio_clientes`, `r5_clientes`, `barrio_vehiculo_mejorado` en/es). En `vehiculo_mejorado` la pizarra atenuada queda encima de ella. En 3p sigue cortada en el borde. No hay copia de la oferta en la interfaz 2D. En el acomodo nuevo tiene la misma prioridad que cualquier globo de cliente. |
| A5 | Sin pruebas con mando | **mejor** | Ya hay `pad_en/mando.png` y `pad_en/resumen.png` (inglés). Faltan: la pausa (con Foto/Reporte/FPS), "Misiones y logros" con 10 avisos, el regateo con mando, el acto 2 con mando, el español, y el perfil Steam Deck (las ayudas dicen "Start / Back / RB / L3", no los nombres de la Deck). |
| A6 | Ayuda de 4 renglones en el acto 2 | **igual** | No hay captura nueva que lo pruebe en una partida real del acto 2. Todas las de `finca_en` (prueba rápida, día 1) muestran la ayuda completa, y la regla usa `fish_sold` del acto 1, no las cajas vendidas. |
| A7 | Avisos de arriba tapan textos del mundo | **mejor** | Los globos y las indicaciones que caen bajo el aviso ahora se atenúan. Pero el aviso sigue semitransparente y lo atenuado se ve detrás ("Mojarra roja · limpio / Vecina habitual" en `barrio_es/barrio_carretilla.png` y `r5_carretilla.png`). El marcador amarillo flotante sigue encima del aviso ("…la mejor propina", `r5_clientes.png`). Los letreros grandes no entran en el acomodo: "processing hall" pasa por debajo del HUD y del objetivo (`02_porton_de_la_nave.png`, `03_comprar_la_nave.png`). |
| A8 | Avisos para releer | **mejor** | Se vacían en `new_game()`. Pero no se vacían al cargar otra partida, no se guardan, se guarda el texto ya traducido y no incluyen los subtítulos. (El comentario del código dice "jurado A13", pero es A8.) |
| A9 | Botones de la pausa chicos | **mejor** | `custom_minimum_size = Vector2(170, 48)`. No hay captura de la pausa para ver que la fila cabe a 1280×800 al 120 %. |
| A10 | Toque en la Deck cambia a ayudas de teclado | **arreglado** | En `settings.gd`, con `on_steam_deck` un clic de ratón ya no cambia las ayudas. Solo una tecla lo hace. |
| A11 | Interruptores apagados casi invisibles | **igual** | `menus_es/accesibilidad.png`: la perilla apagada sigue gris oscura sobre fondo oscuro, sin "Sí/No". |
| A12 | "Duración de los avisos 100 %" con la perilla al mínimo | **igual** | Misma captura. |
| A13 | Botón apagado sin razón | **igual** | En la ferretería, "Buy"/"Comprar" del triciclo ($180) se ve igual que los demás con $150,20 / $147,60 (`barrio_en/barrio_menu_ferreteria.png`, `barrio_es/barrio_menu_ferreteria.png`). En la oficina de la planta sí dice "… $1,756,820 short", pero eso ya existía. |
| A14 | Día con pérdida = raya de 2 px | **igual** | Sin cambios en el código ni en las capturas. |
| A15 | Lo elegido solo por color, ✓ en compras, listas que cortan un renglón | **igual** | ×1 sigue marcado solo por color (`10_oficina_abajo.png`). "✓ Buy" sigue cuando alcanza la plata (`plant_office_menu.gd` línea 323, `plant_board_menu.gd` línea 167; se ve en `final/04`). Siguen las listas cortadas: "Girón (old town) / Girón (centro histórico)" en `barrio_resumen` (en/es) y `pad_en/resumen.png`, y "Northern shrimp -5 %, King crab -10 %" cortado abajo en `09_oficina_empresa.png`. |
| A16 | Letreros del mundo detrás de los menús | **igual** | D-359 dice que se arregló, pero en las capturas de después sigue: "Packing and loading" se ve detrás o al lado del panel en `09_oficina_empresa`, `10_oficina_abajo`, `11_libreta` y detrás del resumen en `12_resumen_empresa`. En el acto 1, "HARDWARE STORE" / "FERRETERÍA" y "E: herramientas y mejoras" se ven detrás de las filas de la ferretería (en/es). |
| A17 | Mando sin cambiar botones | **igual** | Sin cambios. |
| A18 | Texto blanco sobre pared clara | **igual** | "The processing hall · $20,000" blanco sobre lámina gris clara (`02_porton_de_la_nave.png`). |
| A19 | Bandejas de primera y trofeo solo por color | **igual** | `03_comprar_la_nave.png` sigue diciendo "marca azul / dorada". No hay otra forma. |

**Cuenta**: 1 arreglado (A10), 6 mejor (A1, A2, A5, A7, A8, A9), 11 igual (A4, A6, A11–A19), 1 peor (A3).

## Problemas nuevos

### B1 · alta · "Atenuar" no es "no encimar": el texto atenuado se sigue viendo encima y se pierde información
- **Capturas**: `barrio_en/barrio_clientes.png`, `barrio_es/barrio_clientes.png`, `cap2/r5_clientes.png` (el "Trash bin" /
  "Caneca de basura" atenuado cruza justo por encima de "Scaling 60%" / "Escamar 60%"); `barrio_en/barrio_vehiculo_mejorado.png`
  y `barrio_es/barrio_vehiculo_mejorado.png` (la pizarra atenuada queda debajo de la oferta del regateo y de
  "Cachama · filleted"); `barrio_*/barrio_carretilla.png` ("chama · filleted" atenuado y cortado en el borde).
- **Qué pasa**: `WorldText._declutter` deja el texto que pierde con `transparency = 0.8`. Al 20 % de opacidad se sigue
  leyendo a medias y ensucia el texto que ganó (dos capas de letras). Además, el globo de un cliente puede quedar
  atenuado porque otro cliente está más cerca: es un pedido que el jugador ya no puede leer. El regateo no tiene más
  prioridad que otros globos. Un texto cortado por el borde solo se atenúa: sigue cortado.
- **Arreglo**: esconder del todo (`transparency = 1.0`) lo que pierde, o mejor, subirlo hasta que no choque (apilar los
  globos de los clientes en vez de borrarlos). Dar al regateo la prioridad más alta (rango −1). Pegar a 16 px del borde
  lo que se sale, en vez de cortarlo. Bajar el umbral de `overlaps` (hoy deja pasar choques de hasta 20 % del área).

### B2 · media · El acomodo mide la clave de traducción, no el texto que se ve
- **Capturas**: `finca_en/04_la_nave.png` ("eceiving and weighing" cortado y sin atenuar), `finca_en/07_patio_con_todo.png`
  ("Packing and loadi" cortado en el borde derecho, sin atenuar).
- **Qué pasa**: `WorldText.screen_rect` usa `label.text`. En algunos textos eso es la clave: `world/trash_can.tscn`
  tiene `text = "TRASH_NAME"` y `plant_line_view.gd` pone `name_label.text = data.station_keys[si]` ("ST_RECEPTION",
  "ST_PACKING"). Godot traduce al dibujar, pero la medida usa la clave: "ST_RECEPTION" (12 letras) contra "Receiving and
  weighing" (22) o "Recepción y pesaje"; "TRASH_NAME" (10) contra "Caneca de basura" (16). El rectángulo sale de la
  mitad o dos tercios del ancho real. Por eso no se detecta el corte en el borde ni algunos choques. La medida
  `texto_despues_120.md` también escribe "TRASH_NAME".
- **Arreglo**: medir con `label.atr(label.text)` (o `tr()`), o poner el texto ya traducido en esos Label3D y
  actualizarlo al cambiar el idioma. Agregar una prueba con un Label3D que tenga una clave.

### B3 · media · Lo que hay en el mundo tapa el avance del trabajo
- **Capturas**: `barrio_en/barrio_vehiculo_mejorado.png` ("Scaling 6", "Order: Red▮tilapia"),
  `barrio_es/barrio_vehiculo_mejorado.png` ("Escamar (", "Pedido: Mo▮jarra roja"), `cap2/r5_carretilla_3p.png` y
  `barrio_es/barrio_carretilla_3p.png` ("Pedido: Mojarra roja · limpi", tapado por la cabeza del jugador).
- **Qué pasa**: con el triciclo, el toldo y los postes cortan el pedido y el % de avance de la tabla. En 3.ª persona la
  cabeza del personaje tapa el pedido. Es el texto que más importa mientras se trabaja.
- **Arreglo**: `no_depth_test = true` (y `render_priority` alto) para el pedido y el avance de la tabla, o subirlos por
  encima del toldo cuando el vehículo es el triciclo.

### B4 · media · El acomodo no tiene en cuenta los letreros ni las cajas del HUD
- **Capturas**: `barrio_es/barrio_carretilla_3p.png` y `cap2/r5_carretilla_3p.png` ("Pescado: 10/12 · Hielo 48%" pegado
  al letrero PELUQUERÍA), `barrio_en/barrio_clientes.png` ("Fish: 10/12 · Ice 48%" pegado al letrero),
  `finca_en/02_porton_de_la_nave.png` ("processing hall" debajo del HUD y del objetivo), `cap2/r5_clientes.png`
  (el marcador amarillo cruza el aviso).
- **Qué pasa**: en `_declutter` solo se agrega como ocupado el rectángulo del aviso (`_toast_card`). No se agregan el
  panel del objetivo, la ayuda de controles, el HUD de arriba ni el de abajo. Tampoco los letreros (tamaño "sign"), que
  no están en el grupo.
- **Arreglo**: agregar a `taken` los rectángulos de todas las cajas visibles del HUD, y los letreros como obstáculos de
  baja prioridad. Dibujar el marcador por debajo de la capa de los avisos.

### B5 · baja · En la planta, los nombres más grandes ahora se montan entre líneas vecinas
- **Capturas**: `finca_en/04_la_nave.png` (dos "Gutting" y dos "Receiving and weighing", uno encima del otro, el de atrás
  atenuado), `finca_en/06_el_complejo.png` ("and w…" sobre "Live ta…"), `finca_en/07_patio_con_todo.png` ("Packing and
  loading" de unos 30 px tapa "Pickling machine" y su estado).
- **Qué pasa**: al pasar a tamaño "indicación", los nombres de dos líneas paralelas caen en el mismo lugar de la
  pantalla. El de cerca crece mucho y tapa el de la estación de al lado.
- **Arreglo**: mostrar el nombre solo de la línea en la que está el jugador (o de la estación que mira), y ponerle un
  tope al tamaño en pantalla del texto cercano (por ejemplo, 24 px).

### B6 · baja · Riesgo de parpadeo: el acomodo no tiene margen
- **Dónde**: `world_text.gd` `_declutter` (cada cuadro decide de nuevo, sin memoria; entre iguales gana el más cercano).
- **Qué pasa**: cuando dos clientes se mueven o la cámara se mueve un poco, un globo puede pasar de visible a atenuado
  cuadro a cuadro. En capturas quietas no se ve, pero con "Menos movimiento y destellos" esto es justo lo que se quiere
  evitar.
- **Arreglo**: que un texto cambie de estado solo si la condición dura unos 0,3 s, con un margen de unos 8 px. Grabar un
  video corto de la fila para comprobarlo.

### B7 · baja · En español se mezclan punto y coma decimal, y sale "−$0.00"
- **Capturas**: `barrio_es/barrio_resumen.png` ("Reputación: 2.5 → 3.6 de 5", "0.0 kg vendidos", junto a
  "$25,60"); `pad_en/resumen.png` ("Fish bought: −$0.00", "Ice: −$0.00").
- **Qué pasa**: la plata usa coma decimal en español, pero la reputación y los kilos usan punto. Un "−$0.00" confunde.
- **Arreglo**: usar el mismo formato de número del idioma para todo, y no poner el signo menos cuando es cero.

## Nota

**Accesibilidad: 3 de 5** (igual que en la ronda 1).

Hubo trabajo real: la Deck ya no cambia las ayudas con un toque, los nombres de la planta se leen de cerca, la vista de
cerca de la carretilla quedó limpia y ya hay capturas con mando. Pero, para Deck Verified, lo importante sigue roto: en
la vista de 3.ª persona los globos siguen montados y cortados; la solución "atenuar al 80 %" deja letras fantasma
encima del avance; el acomodo mide claves de traducción (y falla en la planta); el mínimo medido empeoró a 7,8 px; el
regateo sigue chico; los letreros siguen detrás de los menús de la planta aunque D-359 dice que no; y el estado de las
máquinas sigue ilegible.

## ¿"Nada cortado ni superpuesto a 1280×800 con texto al 120 %"?

**No.**

Capturas que lo rompen:
- Globos o textos del mundo encimados, fantasmas o cortados: `barrio_en/barrio_carretilla.png`,
  `barrio_en/barrio_carretilla_3p.png`, `barrio_en/barrio_clientes.png`, `barrio_en/barrio_vehiculo_mejorado.png`,
  `barrio_es/barrio_carretilla.png`, `barrio_es/barrio_carretilla_3p.png`, `barrio_es/barrio_clientes.png`,
  `barrio_es/barrio_vehiculo_mejorado.png`, `cap2/r5_carretilla.png`, `cap2/r5_carretilla_3p.png`,
  `cap2/r5_clientes.png`.
- Planta: `finca_en/04_la_nave.png`, `finca_en/05_la_planta_con_muelle.png`, `finca_en/06_el_complejo.png`,
  `finca_en/07_patio_con_todo.png`, `finca_en/08_vista_desde_arriba.png` (ilegible).
- Letreros del mundo detrás o al lado de los menús: `finca_en/09_oficina_empresa.png`, `finca_en/10_oficina_abajo.png`,
  `finca_en/11_libreta.png`, `finca_en/12_resumen_empresa.png`, `barrio_en/barrio_menu_ferreteria.png`,
  `barrio_es/barrio_menu_ferreteria.png`.
- Letrero bajo el HUD: `finca_en/02_porton_de_la_nave.png`.
- Listas que cortan un renglón (leve): `barrio_en/barrio_resumen.png`, `barrio_es/barrio_resumen.png`,
  `pad_en/resumen.png`, `finca_en/09_oficina_empresa.png`.
- Tomada antes de los cambios: `pad_en/mando.png` (la pizarra cortada en el borde izquierdo, "er $13.00/kg").

Pasan sin problema: `barrio_en/barrio_vista_larga.png`, `barrio_en/barrio_menu_mayorista.png`,
`barrio_es/barrio_ferreteria.png`, `barrio_es/barrio_mayorista.png`, `barrio_es/barrio_local_en_venta.png` (el
"SE VENDE" cortado en `mayorista` es un letrero lejano en el borde, normal en 3D), `finca_en/01_lotes_de_las_etapas.png`,
`finca_en/03_comprar_la_nave.png`, y los menús (`menus_en`, `menus_es`).

**Cuenta de problemas nuevos**: 1 alta (B1), 3 medias (B2, B3, B4), 3 bajas (B5, B6, B7).
