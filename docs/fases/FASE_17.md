# Fase 17: estilo caricatura (pescados)

**Objetivo**: que los pescados se vean y se muevan como dibujos animados (blanditos, con rebote y vida) **sin cambiar la jugabilidad**: no cambian colisiones, puntos de interacción, reglas ni números.

## Paso 1: piel de caricatura, coleteo y rebote

### Piel de caricatura (`art/materials/pez_caricatura.gdshader`)
- Luz en **tres bandas suaves**: sol de frente, media luz y sombra. La sombra nunca llega a negro y es un poco fría, como pintada a mano (`shade_floor`, `mid_light`, `shade_tint`).
- **Gota de brillo mojado** con borde definido, en lugar del reflejo realista (`gloss`, `gloss_size`). Escamado, la gota es más grande; la carne cortada brilla menos.
- **Línea clara en la silueta**, solo del lado iluminado (`rim`).
- Sigue tomando el color de los vértices: es una sola malla y un solo material por pescado (las mismas llamadas de dibujo que antes).

### Coleteo (en el mismo shader y en `fish/fish_item.gd`)
- **En la mano**, el pescado fresco colea seguido.
- **Sobre el hielo** da un saltito cada 6 a 16 segundos (al azar), y otro al caer o al ponerlo en la carretilla, la vitrina o la tabla.
- **Cuanto más fresco, más se mueve**: por debajo de 45 % de frescura ya no colea. Se ve de lejos cuál está fresco.
- Las postas, los filetes y lo empacado no colean.

### Estirar y aplastar (`art/rebote.gd`)
- Un resorte entre el pescado y su dibujo: **se estira al agarrarlo** y **se aplasta al caer** (más fuerte cuanto más rápido cae) o al ponerlo en su lugar, y vuelve con un par de rebotes.
- Conserva el volumen (lo que se aplasta se ensancha) y siempre es hacia abajo en el mundo, aunque el pescado esté girado. El punto de apoyo no se hunde en el hielo.
- Quieto no gasta nada: el proceso se apaga solo.
- Solo es dibujo: la forma de choque y la física no cambian.

### Accesibilidad
Con **"Menos movimiento"** (Opciones) los pescados no colean y los rebotes son un 30 % de lo normal.

### Ajustes rápidos
Los números están arriba de cada archivo: `HELD_WIGGLE`, `FLOP_WIGGLE`, `FLOP_EVERY`, `LIVELY_FROM`, `GRAB_STRETCH`, `LAND_SQUASH_PER_MS` y `PLACE_SQUASH` en `fish/fish_item.gd`; `STIFFNESS` y `DAMPING` (qué tan rápido y cuántas veces rebota) en `art/rebote.gd`.

### Capturas
`docs/arte/antes_despues/fase17/`: arriba antes y abajo después. En la de cerca se ven el pargo en la mano (estirado y coleando) y la mojarra recién caída (aplastada). Se toman con:
```bash
godot --path . --resolution 1600x900 res://tests/capturar_pescados.tscn -- <carpeta>
```

### Pruebas
`tests/fase17_tests.gd` (26 pruebas: shader, resorte, volumen, punto de apoyo, coleteo por frescura, cortes y "Menos movimiento"). Todas las baterías juntas: **3.757 OK, 0 fallos**.

## Cómo probarlo
1. Abra la rama `fase-17` en Godot 4.7.2 y pulse **F5**.
2. Agarre un pescado fresco de la carretilla: se estira y colea en la mano.
3. Suéltelo o lánzelo al piso: se aplasta al caer y rebota.
4. Póngalo en la tabla o en la carretilla: se aplasta un poquito y da un coletazo.
5. Espere frente a la carretilla: cada tanto algún pescado fresco da un saltito.
6. Active **Opciones → Menos movimiento**: los pescados quedan quietos.
