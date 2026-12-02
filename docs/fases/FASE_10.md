# Fase 10: Acceso Anticipado

**Estado**: 🧪 entregada. El equipo debe probarla.
**Rama**: `fase-10`
**Versión de Godot**: 4.7.2 (la misma)

La hoja de ruta original terminaba en la Fase 9 (aprobada). Esta fase prepara el juego para salir en **Acceso Anticipado** en Steam: que se juegue cómodo con mando y en Steam Deck, con algo más de contenido, y corrigiendo lo que salga de las pruebas.

## Plan
1. **Botones del mando en pantalla**: si se juega con mando, las ayudas muestran los botones (A, B, X, Y…) en vez de las teclas. Al tocar el teclado o el ratón, vuelven las teclas.
2. **Steam Deck**: que todo se lea bien en su pantalla (1280×800) y que la partida completa se pueda jugar solo con los controles del Deck.
3. **Contenido nuevo**: eventos de la calle y de la pescadería, más variedad de clientes y muebles.
4. **Calidad**: más pruebas largas con el robot, rendimiento y los errores que encuentren ustedes o los jugadores.

## Qué se hizo

### 1. Botones del mando en pantalla
- El juego detecta solo con qué se está jugando: al tocar el mando, las ayudas muestran sus botones; al tocar el teclado o el ratón, vuelven las teclas.
- Cambian los avisos al mirar algo ("X: agarrar", "Mantenga X: limpiar", "RB: retirar"), los objetivos de arriba, los letreros del mayorista y la ferretería, el botón del mapa y la ayuda F1 (que con mando explica todos los botones).
- Con "Mantener para trabajar" apagado, el aviso dice "Pulse X".
- La página "Cómo jugar" sigue mostrando las teclas, porque explica el teclado y el mando a la vez. El panel "Cambiar teclas" siempre muestra el teclado.
- Los botones tienen los nombres del mando de Xbox y de la Steam Deck (A, B, X, Y, LB, RB, Start, Back, cruceta). Steam traduce solo los de otros mandos.

### 2. Steam Deck y la primera vez que se abre el juego
- En pantallas pequeñas como la de la **Steam Deck** (1280×800), el juego empieza en **pantalla completa** con el **texto al 120 %**. Probado en capturas de ese tamaño: el juego, las opciones y el resumen del día caben y se leen bien.
- El **idioma** de la primera vez sale del sistema: español si el sistema está en español; inglés si no.
- El **contador de FPS** empieza apagado (F3 lo muestra). Para medir en el PC mínimo, pulsen F3.
- Todo se puede cambiar después en Opciones.

### 3. Eventos nuevos en la calle
- **Pedido para un matrimonio** (desde reputación 2,5; más los viernes y sábados):
  - Llega la organizadora de una boda y encarga de 4 a 6 pescados iguales, limpios o en postas.
  - Hace la fila aunque esté llena y aunque no haya pescado: tiene mucha paciencia, así que da tiempo de ir al mayorista.
  - Paga bien. Al entregarlo todo, sube la reputación (+0,2); si se cansa de esperar, baja (−0,15).
- **La competencia** (desde el día 5):
  - Otro vendedor pone un puesto rojo con el letrero "¡PESCADO BARATO!" en la misma cuadra.
  - El resto del día los clientes aceptan pagar un 12 % menos: conviene bajar un poco los precios en la pizarra.
  - Al día siguiente todo vuelve a lo normal.
- El resumen del día cuenta cómo le fue con cada uno. Los números están en `data/balance.tres` (grupos "Pedido para un matrimonio" y "La competencia").

### 4. Muebles nuevos
- **Bandera de Colombia** ($25, decoración): en la pescadería o en la casa.
- **Hamaca** de rayas ($70, sala de la casa): da comodidad.
- **Sillón** ($90, sala) y **matera grande** ($30, decoración).
- Formas nuevas del modelo provisional: bandera en asta (amarillo, azul y rojo) y hamaca colgada entre dos postes.

### 5. Revisión del código de la Fase 10
Se corrigió:
- **Bandera de Colombia**: se salía de su espacio (atravesaba paredes). Ahora ocupa 1 × 0,5 m y todo queda adentro. Una prueba nueva revisa que **ningún mueble** se dibuje fuera de su espacio.
- **Matas altas**: el follaje flotaba sobre la matera; ahora tienen tronco. La matera grande ocupa 1 × 1 m.
- **Matrimonio**:
  - Ya no llega el primer día: llega desde el día 4 y con reputación 3.
  - Si los precios están muy altos, ni encarga, y un aviso dice por qué.
  - Si se va sin su pedido por cualquier motivo, el resumen lo cuenta.
- **El robot de pruebas** ya no se queda atascado detrás de la organizadora: atiende a los demás y compra lo que falta.
- **Mando**:
  - Un roce del ratón o del panel táctil de la Steam Deck ya no cambia las ayudas a teclado.
  - El modo construir empieza con la ayuda del mando si se venía usando el mando.
  - La cruceta abajo muestra u oculta la ayuda (F1).
- **Textos**:
  - Si cambian la tecla de "Lanzar", los textos de "clic derecho" muestran la tecla nueva.
  - Pintar con "un toque" dice "Pulse X".
  - Tab o Back abren el mapa desde el resumen del día, como dice su botón.
  - Se corrigieron varios textos que decían "clic" o "tecla R".
- **Puesto de la competencia**: ya no queda hundido en la acera, y sus pescados no se montan unos sobre otros.
- **Herramientas de capturas y el robot**: usan sus propios archivos y siempre español al 100 %. No tocan las partidas, los logros ni las opciones del jugador.
- Se midió el rendimiento: la Fase 10 dibuja lo mismo que la Fase 9 (plaza llena: 380 llamadas de dibujo contra 378).

## Lista de pruebas (marque ✅ o ❌)
```
MANDO
1. [ ] Juego con mando: los avisos dicen "X: …", "Mantenga X: …" y F1 muestra los botones
2. [ ] Toco el teclado o el ratón: vuelven las teclas (E, clic…)

PRIMERA VEZ
3. [ ] (Si tienen Steam Deck o un portátil pequeño) La primera vez el juego abre en pantalla completa y con el texto más grande
4. [ ] F3 muestra y oculta los FPS (empiezan ocultos)

EVENTOS
5. [ ] Llega la organizadora del matrimonio (vestido lila): encarga varios pescados y espera mucho
6. [ ] Aparece la competencia ("¡PESCADO BARATO!"): ese día los clientes dicen "caro" más fácil

MUEBLES
7. [ ] En el modo construir de la casa están la hamaca y el sillón; en Decoración, la bandera y la matera grande
8. [ ] La bandera no atraviesa las paredes ni otros muebles

MANDO (más)
9. [ ] Con mando, la cruceta abajo muestra u oculta la ayuda
10. [ ] En el resumen del día, Back (o Tab) abre el mapa
```

## Cómo probarlo
- **Sin Godot**: abran el `.exe` de `FishBusinessSimulator_Fase10_Windows.zip` (ver su `LEEME.txt`).
- **Con Godot**: rama `fase-10`, F5.
- Los eventos llegan solos: el matrimonio desde el día 4 (8 % de los días, 16 % viernes y sábado) y la competencia desde el día 5 (7 %). Para verlos sin esperar, las capturas `tests/capture_events.tscn` los muestran.
- Pruebas automáticas: 1858 OK, 0 fallos (`godot --headless --path . res://tests/test_runner.tscn`).

## Siguiente paso
Con esta fase el juego queda listo para el **Acceso Anticipado** desde el código. Lo que falta depende de ustedes:
1. Probar con la lista de arriba y aprobar la Fase 10.
2. Medir los FPS (F3) en el PC más débil.
3. Steamworks: cuenta, App ID, página de la tienda (textos en `docs/TIENDA_STEAM.md`, capturas e íconos en `marketing/`), los 16 logros y la nube.
4. Pruebas con jugadores. Con sus comentarios, Claude corrige y ajusta el balance antes de publicar.
