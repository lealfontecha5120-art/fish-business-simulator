# Cómo medir los FPS en su PC

El servidor donde se hace el juego no tiene tarjeta de video: allí solo se pueden contar las
**llamadas de dibujo** (lo que el juego le pide dibujar a la tarjeta), que son iguales en cualquier
PC. Los **FPS** (cuadros por segundo) de verdad solo se ven en su computador. La meta es **60 FPS
en calidad Media a 1080p** en un PC como el mínimo (tarjeta GTX 1050).

## Antes de medir
1. Cierre otros programas pesados (navegador con videos, juegos, grabadores).
2. Abra el juego y vaya a **Opciones**:
   - **Modo de ventana**: Pantalla completa.
   - **Calidad gráfica**: Media.
   - **Escala de resolución 3D**: 100 %.
   - **Sincronización vertical (VSync)**: apagada, y **Límite de FPS**: Sin límite (si no, el
     contador se queda en 60 aunque el PC dé para más).
3. Pulse **F3** para ver el contador de FPS (arriba). F3 otra vez lo esconde.

## Dónde medir
Quédese unos 30 segundos en cada lugar, mirando hacia donde hay más cosas, y anote el número que
más se ve y el más bajo que aparezca.

| Lugar | Cómo llegar | FPS normal | FPS más bajo |
|---|---|---|---|
| Barrio, a media mañana | Partida nueva, primer día, junto a la carretilla mirando la calle | | |
| Plaza de mercado llena | Con la plaza desbloqueada, hacia las 10:00, mirando el pasillo con gente | | |
| Noruega | En el muelle, mirando hacia el agua y las montañas | | |
| Pescadería | Dentro del local, con varios muebles puestos | | |
| Un día de lluvia | En cualquier zona cuando llueva | | |

## Si no llega a 60
Pruebe en este orden, y anote con cuál llega:
1. **Escala de resolución 3D: 75 %** y **Agrandar la imagen con: AMD FSR 2 (más nítido)**. Se ve
   casi igual y suele dar un 30–50 % más de FPS.
2. **Calidad gráfica: Baja** (sin oclusión, sin brillo y con sombras simples).
3. Si el juego se ve con errores o se cierra, ábralo con el renderizador de respaldo: en Steam,
   clic derecho en el juego → Propiedades → Opciones de lanzamiento: `--rendering-driver opengl3`.

## Qué enviarnos
- La tabla de arriba con sus números.
- Su tarjeta de video, procesador y memoria (en Windows: tecla Windows → "Información del sistema").
- Con qué opciones llegó a 60, si tuvo que cambiar algo.
