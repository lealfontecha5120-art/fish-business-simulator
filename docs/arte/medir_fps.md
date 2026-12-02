# Cómo medir los FPS en su PC

El servidor donde se hace el juego no tiene tarjeta de video: allí solo se pueden contar las
**llamadas de dibujo** (lo que el juego le pide dibujar a la tarjeta), que son iguales en cualquier
PC. Los **FPS** (cuadros por segundo) de verdad solo se ven en su computador. La meta es **60 FPS
en calidad Media a 1080p (1920×1080)** en un PC como el mínimo (tarjeta GTX 1050).

## Antes de medir
1. Cierre otros programas pesados (navegador con videos, juegos, grabadores).
2. Abra el juego y vaya a **Opciones**:
   - **Modo de ventana**: Pantalla completa (usa la resolución de su pantalla).
   - **Calidad gráfica**: Media.
   - **Escala de resolución 3D**: 100 %.
   - **Sincronización vertical (VSync)**: apagada, y **Límite de FPS**: Sin límite (si no, el
     contador se queda en 60 aunque el PC dé para más).
3. Pulse **F3** para ver el contador (arriba a la izquierda): FPS, milisegundos por cuadro, la
   tarjeta de video, la calidad, la **resolución** y la escala 3D. F3 otra vez lo esconde.
4. Anote la resolución que muestra F3. Si su pantalla es más grande que 1080p (por ejemplo 1440p o
   4K), los FPS saldrán más bajos que en una de 1080p: no se comparan directo con la meta.

## Dónde medir
Quédese unos 30 segundos en cada lugar, mirando hacia donde hay más cosas, y anote el número que
más se ve y el más bajo que aparezca. Los primeros dos lugares están desde el primer día; los demás,
solo si ya llegó a ellos en su partida.

| Lugar | Cómo llegar | FPS normal | FPS más bajo |
|---|---|---|---|
| Barrio, a media mañana | Partida nueva, primer día, junto a la carretilla mirando la calle | | |
| Barrio lleno de gente | En el barrio pulse **F4** (prueba con peatones: llena la calle de gente; F4 otra vez la apaga) | | |
| Un día de lluvia | En cualquier zona cuando llueva | | |
| Plaza de mercado | Si ya la tiene: hacia las 10:00, mirando el pasillo con gente | | |
| Noruega | Si ya la tiene: en el muelle, mirando el agua y las montañas | | |
| Pescadería | Si ya la tiene: dentro del local, con varios muebles puestos | | |

## Si no llega a 60
Pruebe en este orden y anote los FPS con cada cambio:
1. **Escala de resolución 3D: 75 %** y, en **Al bajar la escala, usar**, primero **AMD FSR 1
   (rápido)** y luego **AMD FSR 2 (mejor calidad, más pesado)**. Anote cuál da más FPS y si nota
   la imagen borrosa o con estelas (sobre todo en los letreros, los globos de los clientes y la
   lluvia). Todavía no sabemos cuánto ganan en una tarjeta como la GTX 1050: eso es lo que hay que
   medir.
2. **Calidad gráfica: Baja** (sin oclusión ni brillo y con sombras simples).
3. Si el juego se ve con errores o se cierra, ábralo con el renderizador de respaldo:
   - En Steam: clic derecho en el juego → Propiedades → Opciones de lanzamiento:
     `--rendering-driver opengl3`.
   - Sin Steam: haga un acceso directo al ejecutable y, en Destino, agregue al final
     ` --rendering-driver opengl3`.

## Qué enviarnos
Por el canal donde reportan las pruebas del juego (o en la carpeta compartida del equipo):
- La tabla de arriba con sus números y la resolución que mostraba F3.
- Su tarjeta de video, procesador y memoria (en Windows: tecla Windows → "Información del sistema").
- Con qué opciones llegó a 60, si tuvo que cambiar algo, y qué método de escalado rindió más.
