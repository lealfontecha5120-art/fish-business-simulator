Revisión de jurado SIMULADA (la hizo un agente de IA, no una persona). Juzgo como experto en accesibilidad y como jugador nuevo, solo con lo que se ve.

# Jurado 21 · Ronda 3 (final) · Accesibilidad e "interfaz clara y legible"

## Qué miré

- Las **34 capturas** de `f21/capturas3/` (1280×800, texto al 120 %), todas con la herramienta Read:
  - `barrio_en/` (11): carretilla, carretilla_3p, clientes, vehiculo_mejorado, ferreteria, menu_ferreteria, mayorista,
    menu_mayorista, local_en_venta, vista_larga, resumen.
  - `barrio_es/` (11): las mismas en español.
  - `finca_en/` (12): de 01 a 12.
- Recortes ampliados (3×) de las zonas con texto del mundo, para ver bien los textos atenuados
  (`jurado21/crops/*.png`).
- Los dos informes de la ronda 2 y, solo para confirmar dos cosas, el commit `bb5c65a`,
  `autoload/world_text.gd` y `ui/plant_board_menu.gd`.

Las capturas de la finca dicen "Quick test (F6)": no cuento diferencias de plata por eso.
En la calle no sale ese aviso, pero tampoco cuento cifras raras ("Total money $1,900", "0.0 kg vendidos" con premio de
$80): no hay forma de saber si las puso la herramienta.

## Lo que mejoró de verdad (con captura)

1. **Los letreros del mundo ya no se ven detrás de los menús.** Antes se veían "HARDWARE STORE / FERRETERÍA",
   "E: tools and upgrades" y "Packing and loading" detrás de los paneles. Ahora no: `barrio_en/barrio_menu_ferreteria.png`,
   `barrio_es/barrio_menu_ferreteria.png`, `finca_en/09_oficina_empresa.png`, `10_oficina_abajo.png`, `11_libreta.png`,
   `12_resumen_empresa.png`. La libreta (`11`) quedó limpia del todo.
2. **Signo menos en los gastos de la finca**: "Worker wages: −$6,820" (`12_resumen_empresa.png`). Ahora es igual que en
   la calle ("Fish bought: −$45.36").
3. **Lo atenuado se nota menos en la calle**: "2 × Bocachico · in steaks" casi no se ve en `barrio_en/barrio_clientes.png`,
   y lo que queda detrás del aviso de arriba en `barrio_*/barrio_carretilla.png` se ve muy tenue.
4. **El texto traducido se mide mejor**: "Caneca de basura" en `barrio_es/barrio_carretilla_3p.png` y
   `barrio_es/barrio_vehiculo_mejorado.png` sale entero y sin chocar.
5. **Sin "✓" en los botones de la oficina** (`ui/plant_office_menu.gd` línea 323). En `10_oficina_abajo.png` los
   botones sin plata dicen "Buy · $2,000,000 · $1,756,820 short", que se entiende.

## Estado de los problemas altos y medios de la ronda 2

Comparo contra la ronda 2 (no contra la 1).

### Informe de accesibilidad

| # | Tema | Estado | Evidencia |
|---|---|---|---|
| A1 | Globos de la carretilla encimados y cortados (3.ª persona) | **igual** | `barrio_en/barrio_carretilla_3p.png`: "2 × Bocachico · in steaks" sigue pegado y encima de "Red tilapia · cleaned", los dos a plena fuerza. "Red snapper $13.00/l" cortado por la carretilla. "Order: Red tilapia · cleane" tapado por la gorra del jugador. "$2.10?" fantasma cortado en el borde izquierdo. Lo mismo en `barrio_es/barrio_carretilla_3p.png` ("2 × Bocachico · en postas" sobre "Mojarra roja · limpio", "Pedido: Mojarra roja · limpi", "n $2,10?"). |
| A2 | Planta: estado ilegible, nombres cortados | **igual** | "Can't keep up" sigue de unos 5 px en naranja sobre la pared (`05`, `06`, `07`). Cortados en el borde y **a plena fuerza**: "eceiving and weighing" (`04`), "Packing and loadi" (`07`). "Live ta" cortado por una columna (`06`). La vista de arriba sigue ilegible (`08`). |
| A3 | Mínimo de 9 px | **igual** (sin medida nueva) | No hay `texto_*.md` nuevo. A ojo, la oferta del regateo sigue en unos 6–7 px (`barrio_*/barrio_clientes.png`). |
| A4 | Oferta del regateo chica y tapada | **igual** | "Would you take $2.10?" / "¿Me lo deja en $2,10?" sigue diminuta y amarilla (`barrio_*/barrio_clientes.png`, `barrio_*/barrio_vehiculo_mejorado.png`). En 3.ª persona sigue cortada y atenuada en el borde. Sigue sin copia en el HUD. |
| A5 | Pruebas con mando | **sin evidencia nueva** | No hay capturas con mando en esta ronda. |
| A7 | Avisos y HUD tapan textos del mundo | **un poco mejor** | Lo que queda bajo el aviso ahora casi no se ve (`barrio_*/barrio_carretilla.png`). Pero los letreros grandes siguen pasando por debajo del HUD y del objetivo: "processing hall" (`02`, `04`), "…omplex" (`06`). |
| A13 | Botón "Comprar" sin plata se ve igual | **igual** | Triciclo $180 con $153,14 (`barrio_en/barrio_menu_ferreteria.png`) y con $141,08 (`barrio_es/barrio_menu_ferreteria.png`): el botón se ve igual a los demás. |
| A15 | Solo color, ✓ en compras, listas cortadas | **un poco mejor** | Se quitó el "✓" en la oficina. **Pero** `ui/plant_board_menu.gd` línea 167 todavía pone `"✓ " + text` en el tablero de cada línea (ver R8). "×1" sigue marcado solo con color (`10`). Siguen las listas cortadas: "Girón (old town)" / "Girón (centro histórico)" (`barrio_*/barrio_resumen.png`) y la subasta "Northern shrimp -5 %, King crab -10 %" cortada abajo (`09`). |
| A16 | Letreros detrás de los menús | **arreglado** | Ver "Lo que mejoró", punto 1. |
| A18 | Blanco sobre pared clara | **igual** | "The processing hall · $20,000" blanco sobre lámina gris clara (`02`). |
| A19 | Bandejas de primera / trofeo solo por color | **igual** | `03_comprar_la_nave.png` sigue diciendo "blue mark / gold one". |
| B1 (alta) | Lo atenuado se sigue viendo y se pierde información | **mejor, pero no resuelto** | Ver R1 y R2. Más tenue en la calle. Pero "Trash bin" / "Caneca de basura" todavía se lee encima de "Scaling 60%" / "Escamar 60%" (`barrio_*/barrio_clientes.png`). La pizarra de precios atenuada se lee debajo de la oferta del regateo (`barrio_en/barrio_vehiculo_mejorado.png`). "Pickling machine" se lee debajo de "Packing and loading" y su icono naranja sale a plena fuerza (`07`). El pedido del restaurantero queda escondido detrás del aviso (`barrio_*/barrio_carretilla.png`). |
| B2 (media) | El acomodo mide la clave y no el texto | **mejor** | En español "Caneca de basura" ya se acomoda bien. Pero en la planta los nombres cortados en el borde siguen sin atenuarse (`04`, `07`), así que la medida de esos letreros todavía falla. |
| B3 (media) | El toldo y la cabeza tapan el pedido y el avance | **igual** | `barrio_en/barrio_vehiculo_mejorado.png`: "Order: Red▮tilapia · ▮cleaned", "Sca▮ing 6". `barrio_es/barrio_vehiculo_mejorado.png`: "Pedido: Mo▮jarra roja", "Escamar (". En 3.ª persona la gorra tapa el pedido (`barrio_*/barrio_carretilla_3p.png`). |
| B4 (media) | El acomodo no cuenta el HUD ni los letreros | **igual** | "Fish: 10/12 · Ice 48%" / "Pescado: 10/12 · Hielo 48%" sigue flotando sobre el letrero PELUQUERÍA (`barrio_*/barrio_carretilla_3p.png`, `barrio_*/barrio_clientes.png`, `barrio_*/barrio_vehiculo_mejorado.png`). Los letreros grandes siguen bajo el HUD (`02`, `04`, `06`). |

Bajos de la ronda 2: **B5** igual ("Gutting" pegado a "Steak saw" y a su estado en `05`; "Packing and loading" de unos
30 px tapa "Pickling machine" en `07`). **B7** igual ("0.0 kg vendidos", "2.5 → 3.6 de 5" en
`barrio_es/barrio_resumen.png`; "0.35–0.65 kg" junto a "$2,70/kg" en `barrio_es/barrio_menu_mayorista.png`).
**B6**: no se puede ver en capturas quietas.

### Informe de jugador nuevo

| # | Tema | Estado | Evidencia |
|---|---|---|---|
| N1 (media) | Lo atenuado es justo lo que necesito leer | **igual** | El pedido del cliente de atrás sigue sin leerse ("2 × Bocachico" casi invisible en `barrio_en/barrio_clientes.png`). La pizarra de precios atenuada detrás de los clientes (`barrio_*/barrio_vehiculo_mejorado.png`). "Pickling machine" atenuado (`07`). |
| J1 | Etiquetas de clientes encimadas | **igual** | Ver A1. |
| J5 | El paso del tutorial cambia de texto sin avanzar | **igual** | "step 2 of 5" pasa de "A thief is running off…" a "A customer wants a discount…" sin pasar a 3 de 5 (`barrio_en/barrio_carretilla.png` y `barrio_en/barrio_ferreteria.png`). |
| J6 / J11 | Objetivo pegado y "Boxes today: N · $0.00" en la finca | **igual** | Con 2, 5, 6 y 8 cajas el objetivo sigue "The box goes to the cold room…" y vuelve "Welcome to your farm…" (`04`–`08`). |
| J9 | Paneles que dejan ver texto detrás | **arreglado** | Ver "Lo que mejoró", punto 1. |
| J7 | Resumen nocturno = muro de texto | **igual** | `12_resumen_empresa.png`: unas 20 líneas del mismo color. "$26.15" al lado de "$2,544" (los centavos desaparecen arriba de $1,000). |
| J12 | En la planta no sé a dónde ir | **igual** | El árbol tapa media pantalla en `01`, sin flecha. |
| J17 | Local en venta sin "E: …" | **igual** | `barrio_*/barrio_local_en_venta.png`. |
| N2 | Lo atenuado cruza el texto que gana | **mejor** | Más tenue, pero todavía se lee (ver R2). |
| N3 | "Can't keep up" diminuto | **igual** | `05`, `06`, `07`. |
| N4 | Panel de la empresa: renglones partidos, subasta cortada | **igual** | `09`: "workers:" y "4" en renglones distintos en 6 de 8 líneas. La subasta sigue cortada abajo. |
| N5 | Gastos sin signo menos | **arreglado** | `12`: "Worker wages: −$6,820". |

**Cuenta (altos y medios de la ronda 2 más los J que se pueden ver)**: 3 arreglados (A16/J9, N5, y el "✓" de la oficina,
que es parcial), 4 mejor (A7, B1, B2, N2), el resto igual. Nada empeoró.

## Problemas que quedan o son nuevos

### R1 · alta · Textos del mundo cortados o encimados que siguen a plena fuerza
- **Capturas**: `finca_en/04_la_nave.png` ("eceiving and weighing" cortado en el borde izquierdo),
  `finca_en/07_patio_con_todo.png` ("Packing and loadi" cortado en el borde derecho),
  `barrio_en/barrio_carretilla_3p.png` y `barrio_es/barrio_carretilla_3p.png` ("2 × Bocachico" encima de
  "Red tilapia · cleaned" / "Mojarra roja · limpio").
- **Qué pasa**: la regla dice "si se sale de la pantalla o choca, se atenúa", pero estos se quedan al 100 %. El
  rectángulo que se calcula sigue siendo más chico que el texto que se dibuja (letreros de estación en tamaño
  "indicación", contorno), y `overlaps` deja pasar choques pequeños.
- **Arreglo**: medir con el AABB real del Label3D (`get_aabb()`, proyectar las 8 esquinas, sumar el contorno). Que
  cualquier choque cuente (umbral 0). Si algo toca el borde, moverlo 16 px hacia adentro en vez de cortarlo. Agregar
  una prueba que reproduzca la cámara de `04` y `07`.

### R2 · media · "Casi escondido" (92 %) todavía se lee y ensucia
- **Capturas**: `barrio_en/barrio_clientes.png` y `barrio_es/barrio_clientes.png` ("Trash bin" / "Caneca de basura"
  encima de "Scaling 60%" / "Escamar 60%"); `barrio_en/barrio_vehiculo_mejorado.png` (pizarra atenuada debajo de la
  oferta); `finca_en/04_la_nave.png`, `05_la_planta_con_muelle.png`, `06_el_complejo.png` ("and weighing", "ing",
  "ing and w" fantasmas grandes en el borde); `finca_en/07_patio_con_todo.png` ("Pickling machine" debajo de "Packing
  and loading").
- **Qué pasa**: con letras grandes y contorno, el 8 % que queda sigue siendo una segunda capa de letras. Para alguien
  con baja visión eso es ruido encima del avance.
- **Arreglo**: esconder del todo lo que pierde (`visible = false` o `transparency = 1.0`). Dejar el 92 % solo para el
  fundido de entrada y salida (0,2 s).

### R3 · media · El icono de estado de una estación atenuada queda a plena fuerza
- **Captura**: `finca_en/07_patio_con_todo.png` (el reloj naranja de "Pickling machine" sale encima de "Packing and
  loading").
- **Arreglo**: atenuar o esconder el icono y la línea de estado junto con el nombre (el mismo padre).

### R4 · alta · El pedido y la oferta del regateo siguen difíciles de leer o se pierden
- **Capturas**: `barrio_en/barrio_carretilla.png` y `barrio_es/barrio_carretilla.png` (el pedido del restaurantero
  queda escondido detrás del aviso), `barrio_*/barrio_clientes.png` y `barrio_*/barrio_vehiculo_mejorado.png` (oferta
  de unos 6–7 px), `barrio_*/barrio_carretilla_3p.png` (oferta cortada en el borde).
- **Arreglo**: una cola de pedidos en el HUD ("1) Mojarra roja · limpio · 2) 2 × Bocachico · en postas") y la oferta
  del regateo como tarjeta 2D con los botones (E acepta / clic derecho no). La oferta, con la prioridad más alta en
  el acomodo.

### R5 · media · El toldo y la gorra del jugador tapan el pedido y el avance
- **Capturas**: `barrio_*/barrio_vehiculo_mejorado.png`, `barrio_*/barrio_carretilla_3p.png`.
- **Arreglo**: `no_depth_test = true` y `render_priority` alto para el pedido y el avance de la tabla.

### R6 · media · El acomodo no cuenta el HUD ni los letreros
- **Capturas**: `barrio_*/barrio_carretilla_3p.png`, `barrio_*/barrio_clientes.png`, `barrio_*/barrio_vehiculo_mejorado.png`
  ("Fish: 10/12 · Ice 48%" sobre PELUQUERÍA, y repite lo que ya dice el HUD de abajo); `finca_en/02`, `04`, `06`
  (letrero grande bajo el HUD y el objetivo).
- **Arreglo**: sumar a `taken` los rectángulos del HUD de arriba, del objetivo, de la ayuda y del HUD de abajo. Quitar
  la etiqueta flotante "Fish/Ice" (ya está en el HUD) o mostrarla solo de cerca.

### R7 · media · Estado de las máquinas ilegible y vista de arriba sin texto útil
- **Capturas**: `finca_en/05`, `06`, `07` ("Can't keep up" de unos 5 px); `finca_en/08_vista_desde_arriba.png`.
- **Arreglo**: el estado al mismo tamaño que el nombre, o una línea en el HUD ("Línea 1: la enlatadora no da
  abasto"). En la vista de arriba, etiquetas 2D por línea.

### R8 · baja · El "✓" sigue en el tablero de las líneas
- **Dónde**: `ui/plant_board_menu.gd` línea 167: `b.text = ("✓ " + text) if enabled and affordable else text`. No hay
  captura del tablero en esta ronda, así que no lo puedo ver en pantalla.
- **Arreglo**: el mismo cambio que en `plant_office_menu.gd` (sin "✓"; el verde y el texto bastan). Y una captura del
  tablero con plata suficiente.

### R9 · baja · Botón de compra sin plata que parece activo
- **Capturas**: `barrio_en/barrio_menu_ferreteria.png`, `barrio_es/barrio_menu_ferreteria.png` (triciclo $180).
- **Arreglo**: el mismo "· faltan $X" que ya usa la oficina de la planta, y el botón apagado con otro aspecto.

### R10 · baja · Listas que cortan un renglón y renglones partidos
- **Capturas**: `barrio_*/barrio_resumen.png` ("Girón" a medias), `finca_en/09_oficina_empresa.png` (subasta cortada
  abajo; "workers:" y "4" en renglones distintos).
- **Arreglo**: alto de la lista igual a un número entero de filas, o un degradado con flecha que avise "hay más". En
  `09`, tabla con columnas (Línea · Cajas · $/caja · Trabajadores).

### R11 · baja · Formatos de número mezclados
- **Capturas**: `barrio_es/barrio_resumen.png` ("0.0 kg", "2.5 → 3.6" junto a "$57,42"),
  `barrio_es/barrio_menu_mayorista.png` ("0.35–0.65 kg" junto a "$2,70/kg"), `finca_en/12_resumen_empresa.png`
  ("$26.15" junto a "$2,544").
- **Arreglo**: una sola función de formato por idioma para kilos, reputación y plata.

### R12 · baja · Solo color: velocidad elegida y marcas de calidad
- **Capturas**: `finca_en/10_oficina_abajo.png` ("×1" solo en otro color), `finca_en/03_comprar_la_nave.png` ("blue
  mark / gold one").
- **Arreglo**: "✓ ×1" o un borde grueso; para las bandejas, una forma (estrella / corona) además del color.

### R13 · baja · Para un jugador nuevo: guía que no avanza y finca que no se actualiza
- **Capturas**: `barrio_en/barrio_carretilla.png` y `barrio_en/barrio_ferreteria.png` ("step 2 of 5" con dos textos
  distintos); `finca_en/04`–`08` (objetivo pegado, "Welcome…" repetido, "Boxes today: 6 · $0.00").
- **Arreglo**: que el paso avance o que cada texto tenga su número. En la finca, el objetivo que siga a la siguiente
  meta, y las cajas con su valor real.

### R14 · baja · Blanco sobre pared clara
- **Captura**: `finca_en/02_porton_de_la_nave.png`.
- **Arreglo**: el mismo fondo oscuro de las indicaciones, o letra oscura.

**Cuenta**: 2 altas (R1, R4), 5 medias (R2, R3, R5, R6, R7), 7 bajas (R8 a R14).

## Notas

- **Accesibilidad: 3 / 5** (igual que en las rondas 1 y 2).
  Mejoró de verdad: los menús ya están limpios (sin letreros detrás), los gastos llevan signo menos, lo atenuado
  molesta menos en la calle y el texto traducido se mide. Pero lo que más pesa sigue igual: en 3.ª persona y en la
  planta hay textos encimados y cortados **a plena fuerza** (R1), lo "casi escondido" todavía se lee (R2), la oferta
  del regateo sigue de unos 6–7 px y los pedidos se pierden (R4), y el estado de las máquinas no se lee (R7). Para
  subir a 4 hacen falta R1, R2 y R4.

- **Interfaz clara y legible: 3 / 5** (igual).
  Los menús (ferretería, mayorista, oficina, libreta, resúmenes) se leen bien y ordenados en inglés y en español al
  120 %. Esto ya merece un 4. Pero la parte que el jugador mira todo el tiempo, la carretilla y la planta, sigue
  cargada de texto flotante pequeño, encimado o cortado, y la guía de la finca no avanza.

## ¿"Nada cortado ni superpuesto a 1280×800 con texto al 120 %"?

**No.**

Capturas que lo rompen:
- Textos del mundo encimados, cortados o fantasmas que se leen:
  `barrio_en/barrio_carretilla_3p.png`, `barrio_en/barrio_clientes.png`, `barrio_en/barrio_vehiculo_mejorado.png`,
  `barrio_es/barrio_carretilla_3p.png`, `barrio_es/barrio_clientes.png`, `barrio_es/barrio_vehiculo_mejorado.png`.
- Leve (pedido escondido tras el aviso, "chama · filleted" fantasma en el borde): `barrio_en/barrio_carretilla.png`,
  `barrio_es/barrio_carretilla.png`.
- Planta: `finca_en/04_la_nave.png`, `finca_en/05_la_planta_con_muelle.png`, `finca_en/06_el_complejo.png`,
  `finca_en/07_patio_con_todo.png`, `finca_en/08_vista_desde_arriba.png` (ilegible).
- Letrero bajo el HUD: `finca_en/02_porton_de_la_nave.png` (también en `04` y `06`).
- Listas que cortan un renglón (leve): `barrio_en/barrio_resumen.png`, `barrio_es/barrio_resumen.png`,
  `finca_en/09_oficina_empresa.png`.

Pasan sin problema: `barrio_en` y `barrio_es` → `barrio_ferreteria`, `barrio_menu_ferreteria`, `barrio_mayorista`,
`barrio_menu_mayorista`, `barrio_local_en_venta`, `barrio_vista_larga` (el "FOR SALE" / "SE VENDE" cortado en
`mayorista` es un letrero lejano en el borde, normal en 3D); `finca_en/01_lotes_de_las_etapas.png`,
`03_comprar_la_nave.png`, `10_oficina_abajo.png`, `11_libreta.png`, `12_resumen_empresa.png`.

Total: 17 de 34 capturas fallan (12 claras y 5 leves: las 2 de la carretilla de cerca y las 3 de listas) y 17 pasan. En la ronda 2 los menús de la ferretería
y de la oficina fallaban; ahora pasan.
