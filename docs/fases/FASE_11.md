# Fase 11: arte "barrio alegre low-poly"

**Estado**: 🚧 en curso.
**Rama**: `fase-11` (sale de `fase-10`). No se une a `main` ni a `fase-10`: eso lo decide el equipo.
**Dirección de arte**: `docs/ESTILO.md`, aprobada con ajustes del equipo (paleta de 36 colores, tabla de escala, Baloo 2 + Nunito y referencias).
**Decisiones**: `docs/DECISIONES.md`, desde D-093, con las alternativas de cada una.

## Reglas de la fase
- **No cambia la jugabilidad**: reglas, balance, textos de juego, puntos de interacción y el espacio de los muebles en la rejilla quedan igual.
- **Cada paso cierra con**:
  - capturas de antes y después en `docs/arte/antes_despues/`;
  - todas las pruebas automáticas en verde;
  - la plaza llena con **450 llamadas de dibujo como máximo** (antes 380) y la calidad Baja liviana;
  - un commit por paso y este archivo al día.
- **Revisión de cada paso**: Claude mira las capturas y luego un subagente que no hizo el trabajo las compara con `docs/ESTILO.md`. Se corrige y se repite (hasta 3 rondas); si algo sigue peor, se vuelve atrás con git y se prueba otro camino.
- **Licencias**: solo CC0, CC-BY u OFL, anotadas en `docs/CREDITOS.md` antes de usarlas.

## Cómo se mide
- **Capturas**: `tools/arte/capturas_estilo.sh <carpeta> [lugares]` corre `tests/capture_estilo.tscn`.
  - Zonas (barrio, plaza, Girón, Floridablanca, Noruega): 4 vistas (puesto, mayorista, calle y tercera persona) en 4 condiciones (día 10:00, amanecer 6:15, lluvia y noche 20:00).
  - Interiores (local abandonado, pescadería, casa y local de la plaza): 1 o 2 vistas, de día y de noche.
  - El juego no tiene noche jugable (la jornada va de 6:00 a 14:00): "noche" muestra cómo se vería la escena fuera de la jornada, para el menú y los tráileres (D-095).
- **Rendimiento**: `tools/arte/medir.sh` corre `tests/benchmark.tscn` (la plaza con 30 personas y la carretilla llena; también el barrio) en Forward+ y en el respaldo OpenGL, con calidad Media y Baja.
- **Renderizador del servidor**: Vulkan por software (lavapipe), el mismo Forward+ que usa el jugador (D-093). Los FPS de este servidor no dicen nada del juego real (no tiene tarjeta de video): sirven las **llamadas de dibujo**, que no dependen del PC. Los FPS de verdad se miden con F3 en el PC del jugador (ver el Paso 8).

---

## Paso 0: preparar ✅

### Qué se hizo
- **Vulkan en el servidor**: se instaló el controlador de Vulkan por software para ver la luz como la ve el jugador (oclusión ambiental, brillo, sombras suaves). Antes las capturas salían con el respaldo OpenGL.
- **Herramienta de capturas** `tests/capture_estilo.gd` y el atajo `tools/arte/capturas_estilo.sh`: siempre las mismas vistas, hora y clima, para comparar antes y después.
- **94 capturas de "antes"** en `docs/arte/antes_despues/antes/` (1280×720, JPG): las 5 zonas en 4 condiciones (80) y los 4 interiores de día y de noche (14).
- **Medición** `tests/benchmark.gd`: ahora dice también los FPS, la calidad y el renderizador; acepta la calidad (`bajo`, `medio`, `alto`, `ultra`).

### Referencia de rendimiento (antes)
Plaza llena = 30 personas y la carretilla llena. Promedio de 120 cuadros después de 300 de calentamiento.

| Escena | Renderizador | Calidad | Llamadas de dibujo | Objetos | Triángulos | FPS en el servidor (sin tarjeta de video) |
|---|---|---|---|---|---|---|
| Plaza llena | Forward+ | Media | **339** | 1.220 | 136.000 | 4,1 |
| Plaza llena | Forward+ | Baja | 314 | 1.194 | 125.000 | 4,8 |
| Barrio lleno | Forward+ | Media | 177 | 1.064 | 55.000 | 4,0 |
| Plaza llena | OpenGL | Media | **371** | 1.249 | 152.000 | 12,0 |
| Plaza llena | OpenGL | Baja | 415 | 1.293 | 180.000 | 16,8 |

- El límite de la fase es **450** en la plaza llena, en los dos renderizadores (D-094).
- El "380 de hoy" del pedido se midió en OpenGL en la Fase 9; hoy da 371.
- En OpenGL con calidad Baja salen más llamadas que en Media; se revisó repitiendo la medida (ver "Problemas").

### Cómo se ve hoy (resumen de las capturas)
- **Zonas**: colores lisos y alegres, pero planos; fachadas sin relieve; el cielo y la luz son iguales en las 5 zonas (Noruega se ve como Bucaramanga).
- **Amanecer y "noche"** casi no cambian: el sol baja un poco y se pone más cálido.
- **Lluvia**: cielo gris y gotas; el suelo no se moja.
- **El piso de la plaza** y las aceras se ven casi blancos de día.
- **Interiores**: no cambian con la hora; luz plana y fondo oscuro detrás de las ventanas.
- **Interfaz** a 1280×720: el texto del HUD se lee con esfuerzo (tamaños de 13 a 21).

### Pendiente
- Nada del Paso 0.

### Problemas
- **kenney.nl, itch.io, Quaternius, Poly Haven, ambientCG y Google Fonts** están bloqueados desde el servidor. Sí funcionan GitHub y sus archivos: las fuentes se bajaron del repositorio de Google Fonts y los modelos de Kenney de sus "Starter Kits" oficiales (D-097). Lo que falte se hace en el proyecto y se anota en la lista de descargas pendientes (al final de este archivo).
