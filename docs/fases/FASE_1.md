# Fase 1: base técnica (greybox)

**Estado**: entregada. El equipo debe probarla.
**Rama**: `fase-1`
**Versión de Godot**: **4.7.2** (estándar, **no** la versión .NET)

## Qué se hizo
- Proyecto de Godot configurado: renderizador Forward+, español e inglés, icono, capas de física.
- **Jugador** en primera y tercera persona (tecla **V**), con movimiento, carrera, salto y soporte de mando.
- **Interacción**: mirar un objeto muestra un mensaje. Se puede agarrar, soltar y lanzar (pescado de prueba, cajas, hielo) y usar objetos (interruptor de la farola).
- **Calle de pruebas** con bloques de colores ("greybox"): casas, calle, aceras, una carretilla provisional y una zona de pruebas con rampa, escalera, caja para saltar y una pared para probar la cámara.
- **Menú principal**, **menú de pausa** (Esc) y **menú de opciones**: calidad gráfica, modo de ventana, VSync, límite de FPS, escala de resolución, campo de visión, sensibilidad, invertir eje, idioma y mostrar FPS. Todo se guarda solo.
- **Contador de FPS** (F3), con la tarjeta gráfica y la calidad en pantalla.
- **Prueba de rendimiento** (F4): 150 peatones simples en las aceras.
- **99 pruebas automáticas**, todas aprobadas.

## Qué NO se hizo (a propósito)
- Ningún modelo, sonido ni arte definitivo. Todo son bloques de prueba.
- Nada de pescadería todavía: comprar, vender, clientes y dinero llegan en la Fase 2.
- Reasignar teclas desde el menú (Fase 9).

## Qué verificó Claude
| Verificado | Cómo |
|---|---|
| ✅ El proyecto abre sin errores ni advertencias en Godot 4.7.2 | Importación sin ventana (headless) |
| ✅ 99 pruebas automáticas: controles, traducciones, opciones, movimiento, cámara, agarrar/soltar/lanzar, interruptor, prueba de rendimiento, pausa y calidad gráfica | `tests/test_runner.tscn` |
| ✅ La calle se ve correctamente desde 5 puntos de vista | Capturas con renderizado por software |
| ❌ **No verificado**: los FPS reales, la sensación del ratón y del mando, y el aspecto con el renderizador Forward+ en una tarjeta gráfica real | Eso solo se puede probar en sus PC |

## Cómo abrirlo (primera vez)
1. Instale **Godot 4.7.2** (estándar, no .NET): https://godotengine.org/download/archive/4.7.2-stable/ → *Windows 64-bit* (o el enlace directo: https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_win64.exe.zip). Descomprima el .zip; no requiere instalación.
2. En **GitHub Desktop**: *File → Clone repository* → `lealfontecha5120-art/fish-business-simulator`.
3. Arriba, en **Current branch**, elija **`fase-1`**.
4. Abra Godot → **Importar** → elija `project.godot` en la carpeta clonada → **Importar y editar**. La primera vez tarda 1–2 minutos.
5. Pulse **F5** (o ▶ arriba a la derecha).

## Lista de pruebas (copie y marque ✅ o ❌)

```
MENÚ
1.  [ ] Aparece el menú con "Fish Business Simulator", Jugar, Opciones y Salir del juego
2.  [ ] Opciones abre; cambio el idioma a English y los textos cambian a inglés; lo devuelvo a Español
3.  [ ] Cierro el juego, lo abro de nuevo y las opciones que cambié siguen guardadas

MOVIMIENTO (pulse Jugar)
4.  [ ] Me muevo con WASD, corro con Shift y salto con Espacio
5.  [ ] Miro con el ratón suavemente; la sensibilidad se siente bien (si no: ¿alta o baja?)
6.  [ ] Subo la rampa y la escalera al fondo de la calle (lado derecho al inicio)
7.  [ ] Me subo a la caja naranja saltando
8.  [ ] V cambia a tercera persona y veo mi personaje (cápsula naranja)
9.  [ ] En tercera persona, al pegarme a una pared, la cámara no la atraviesa
10. [ ] Con mando (si tiene uno): me muevo, miro, salto y cambio de cámara

INTERACCIÓN
11. [ ] Al mirar un pescado de la carretilla aparece "E: agarrar pescado (prueba)"
12. [ ] E lo agarra, E lo suelta y clic derecho lo lanza
13. [ ] Puedo agarrar las cajas y el bloque de hielo
14. [ ] En la farola, E apaga y enciende la luz (se nota más si miro hacia la farola)

MENÚS EN JUEGO
15. [ ] Esc abre la pausa y el juego se detiene; Continuar vuelve al juego
16. [ ] Menú principal me lleva al inicio
17. [ ] F1 oculta/muestra la ayuda y F3 oculta/muestra los FPS

RENDIMIENTO (anote los números del contador de arriba a la izquierda)
18. FPS en calidad Media, caminando por la calle: _____
19. FPS en calidad Baja: _____   Alta: _____   Ultra: _____
20. FPS con F4 activado (150 peatones), calidad Media: _____
21. Nombre de la tarjeta gráfica que aparece: ____________
22. [ ] En Pantalla completa funciona bien y Alt+Tab no rompe nada
```

## Preguntas para el equipo
1. ¿La velocidad al caminar y correr se siente bien, lenta o rápida?
2. ¿Prefieren jugar en primera o en tercera persona? ¿Cuál debería ser la cámara por defecto?
3. ¿Agarrar y lanzar objetos se siente natural? ¿Ven el objeto muy cerca o muy lejos de la cara?

## Siguiente fase propuesta: Fase 2, la carretilla
Ir al mayorista, comprar pescado, mantenerlo fresco con hielo, prepararlo (pesar, escamar, cortar y empacar), venderlo a los primeros clientes y cobrar en dólares. Es la primera **prueba de diversión**.
