# Fase 10: Acceso Anticipado

**Estado**: 🔨 en curso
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

## Lista de pruebas (marque ✅ o ❌)
```
MANDO
1. [ ] Juego con mando: los avisos dicen "X: …", "Mantenga X: …" y F1 muestra los botones
2. [ ] Toco el teclado o el ratón: vuelven las teclas (E, clic…)
```
