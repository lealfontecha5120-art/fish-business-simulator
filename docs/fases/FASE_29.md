# Fase 29: lo que quedó abierto después de la segunda candidata

> Rama `fase-29`, que sale de `fase-28` (D-439). El dueño pidió seguir ("Continúa, acepto todo") con la segunda
> candidata ya lista. Se arreglan, de lo más grave a lo menos, los problemas que habían quedado abiertos (P-85 a P-89,
> P-81 y lo que quedaba de P-83); al final, una sola regresión y una sola exportación nueva. Todo lo medido con
> "jugadores" es **simulado** (robots en las escenas de verdad). La lista del dueño (`docs/TAREAS_DEL_DUENO.md`) no
> cambia.

## Resumen para el dueño

**Estado: cerrada.** El juego y la demo están exportados otra vez con todo esto, en `marketing/paquete_steam/builds/`.

Qué cambió para el jugador:
- **Las caras se leen de lejos** (P-85): a la distancia de la fila (2 a 5 m) las cejas, la boca y las pestañas salen
  más gruesas y el iris más grande; de cerca la cara es la de siempre. El impaciente ya se ve impaciente desde el
  puesto.
- **Regatear tiene su cara** (P-86): "¿cuánto?", con una ceja arriba y la boca ladeada mientras habla (antes era una
  sonrisa leve que se confundía con "contenta"). Las cejas ya no quedan debajo del flequillo, los cachetes tienen el
  tono de la piel y, con los brazos cruzados, las manos llegan al codo contrario.
- **El fondo de Girón se ve de lejos** (P-87): ventanas, marcos y balcones más grandes y una bruma más cálida (la teja
  queda naranja, no malva).
- **La novata tiene menos tramos largos sin algo nuevo** (P-89): seis metas chicas más (300 y 800 clientes, 350
  pescados, 1.300 clientes, 2.000 pescados y 2.250 kilos). El tramo más largo baja de 58 a 45 minutos.
- **La pausa oscurece más el fondo** y el pedido de la tarjeta de la fila va en un solo renglón (P-81).
- **Las 20 capturas de la tienda**, otra vez, con las caras y el Girón nuevos; la 05 en inglés ya no corta el letrero
  de arriba. El tráiler es el de la Fase 28.

**Qué tiene que hacer usted ahora**: lo mismo de antes, `docs/TAREAS_DEL_DUENO.md`, en orden. En la prueba con
personas (tarea 2), mire si alguien dice que se aburrió esperando en el primer acto (P-89) y si se entiende el ánimo de
los clientes de la fila sin leer el globo (P-85).

## Lo hecho
- **P-85 (D-440)**: `npc/npc_visuals.gd`, forma de mezcla `FAR_SHAPE` ("far", `_far_shape`): cejas, boca, labio y
  dientes 1,9 veces más gruesos y la boca un 15 % más ancha (alrededor de su centro, pegados a la cara), la raya de las
  pestañas el doble de gruesa y el iris un 25 % más grande. `npc/npc_animator.gd`: `far_weight` de 0 a 2 m a 1 a 5 m,
  solo cuando cambia más de 0,02. Comparación en `docs/beta/medidas/fase29/caras_fila_*.png` y `caras_cerca_*.png`.
- **P-86 (D-441)**: regatear = sonrisa 0,3, boca abierta que habla, ojos abiertos 0,35 y "de lado" 0,75. El casquete
  del pelo 6 mm más arriba (en la frente bajaba a 1,623 m y las cejas están a 1,631), los cachetes un poco más oscuros
  que la piel, y los antebrazos de los brazos cruzados más cruzados (`retrato_*_despues.jpg`). Se probó girar el
  antebrazo para esconder la mano y se deshacía la pose: se dejó así.
- **P-87 (D-442)**: `world/art/backdrop_kit.gd`, las ventanas del pueblo de Girón de 1,6 × 1,15 m y oscuras, marcos y
  balcones del doble de grueso; `art/materials/cerros.gdshader` con `haze_tint`, que en Girón va hacia el crema
  (`giron_fondo_*.png`). Girón sigue en 203 llamadas de dibujo y 754.239 triángulos (752.403 en la Fase 28).
- **P-89 (D-443)**: `data/missions/126_served_300` a `131_kg_2250`, después de la finca en la lista, con sus textos.
- **P-81**: la pausa al 65 % (`ui/pause_menu.gd`); el pedido de la tarjeta de la fila con espacios duros (`ui/hud.gd`).
- **P-88**: la cámara de los retratos de `tests/capturar_fase27.gd` más atrás y más abierta.
- **P-83**: la toma `foto_plaza` mira un poco más arriba; las 20 capturas otra vez (`tools/marketing/capturas_tienda.sh`;
  hojas de contacto en `docs/beta/medidas/fase29/hoja_capturas_*.jpg`).
- Pruebas: batería nueva `fase29` (la forma "de lejos": cejas, boca e iris más grandes, nada se va de la cara, el peso
  según la distancia; la bruma de Girón y la del barrio); `fase24` revisa las seis metas nuevas; `fase27` pide la forma
  nueva y la cara de regatear; `fase25` y `graficos` al día.

## Mediciones (simuladas)

### Todas las pruebas
**4.659 OK y 0 fallos** (código de `a34fd12`). Llamadas de dibujo, 30 personas, calidad media: Girón 203, barrio 222,
plaza 229 (más las de sombras: 56, 72 y 68); todas bajo 450.

### El primer acto con las metas nuevas (código `35fa1d2`)
| Perfil | Termina | Tramos de más de 30 minutos | Antes (Fase 24) |
|---|---|---|---|
| Jugador de simuladores | **9:01 horas**, día 54 | **ninguno** (el más largo, 24) | 9:33, ninguno (el más largo, 28) |
| Novata casual | **15:47 horas**, día 84 | 31, 31, **45** (amueblando la pescadería, días 28 a 31), 32 y 33 | 15:51; 57, 38, **58** y 31 |

- El tramo más largo de la novata baja de 58 a 45 minutos y los minutos por encima de 30 se suman de 64 a 22; pero
  los tramos se corren de lugar en cada partida (la suerte de cada día), como en las rondas de la Fase 24. Cada meta
  chica más los movería otra vez: queda para la prueba con personas (P-89, "mejorado").
- Registros: `docs/beta/perfiles/fase29/`. Cero errores del motor en las dos.

### La exportación
`tools/exportar/empaquetar.sh` con el código de `a34fd12` (todo lo de esta fase): `FishBusinessSimulator.zip` y
`FishBusinessSimulatorDemo.zip`, 44 MB cada uno. La prueba de humo pasa con los dos: el menú, los 10 lugares y la finca
abren sin errores, y un día entero se juega, se guarda y se vuelve a abrir, también con la configuración de la Steam
Deck.
