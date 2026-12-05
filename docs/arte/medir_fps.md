# Cómo medir los FPS en su PC

El servidor donde se hace el juego no tiene tarjeta de video: allí solo se pueden contar las
**llamadas de dibujo**, las **compilaciones de sombreadores** (los tirones de la primera vez) y la
**CPU del juego**, que no dependen del PC. Los **FPS** (cuadros por segundo) de verdad solo se ven en su
computador. Desde la Fase 12 (G1) el juego trae una **Prueba de rendimiento**: basta con correrla y
pegar el resultado en el chat.

## Correr la prueba
1. Cierre otros programas pesados (navegador con videos, juegos, grabadores).
2. Abra el juego y vaya a **Opciones** desde el menú principal. Para medir el PC mínimo deje:
   - **Modo de ventana**: Pantalla completa (a 1080p si su pantalla es más grande, para comparar con la meta).
   - **Calidad gráfica**: Media y **Escala de resolución 3D**: 100 % (la prueba quita sola el límite de FPS y la
     sincronización vertical mientras mide, y las vuelve a poner al terminar).
3. Pulse **Prueba de rendimiento**. Tarda unos 3 minutos y medio: recorre seis lugares, 30 segundos cada uno,
   siempre con la misma cámara: el barrio, la plaza de mercado llena, Girón, Noruega con lluvia, la
   pescadería con clientes y la finca de Noruega llena, con las ocho líneas andando (en la demo, los cinco primeros,
   porque la demo no tiene el segundo acto). **Esc** (o **B** en el mando) la cancela; mientras mide, nada más de lo que se toque
   cambia lo que se ve.
4. Al final sale el resultado: pulse **Copiar resultado** y péguelo en el chat. También queda guardado en
   un archivo de texto (la ruta sale debajo del resultado, en la carpeta `rendimiento` del juego).

También se puede abrir directo, sin pasar por el menú: en Steam, clic derecho en el juego → Propiedades →
Opciones de lanzamiento: `-- --benchmark` (sin Steam: un acceso directo con ` -- --benchmark` al final de
Destino). El `--` va antes porque Godot usa `--benchmark` para otra cosa; también sirve `--prueba-rendimiento`.

## Qué dice el resultado
- Por cada lugar: los **FPS de promedio**, el **1 % más lento** (los FPS de los cuadros más lentos), el
  **peor cuadro** en milisegundos, los **tirones** (cuadros de más de 50 ms) y cuánto tardó en **cargar**.
- La tarjeta de video, el controlador, el procesador, el sistema, la resolución (y la de la imagen 3D), la
  escala 3D, el método de escalado, la calidad, la sincronización vertical y el límite de FPS.
- Si cumple la meta de esas opciones:
  - **PC mínimo** (GTX 1050, calidad Media a 1080p): 60 FPS de promedio, el 1 % más lento por encima de 45 y
    ningún tirón (hasta un 2 % por debajo todavía cumple: es el ruido de la medición).
  - **Steam Deck** (su propio nivel): 40 FPS estables.
  - **Calidad Baja** (720p con gráficos integrados, como Intel UHD 620 o Radeon Vega 8): jugable.

## La primera vez
- En un PC, el juego mide unos segundos el fondo del menú principal y elige solo la calidad (Baja, Media o
  Alta) según la tarjeta de video y esa medición; avisa cuál eligió y se puede cambiar en Opciones.
- En la Steam Deck elige el nivel **Steam Deck**: calidad Media dibujada al 75 % y agrandada con AMD FSR 1
  hasta los 1280×800 de la pantalla, con tope de 40 FPS. Para que vaya parejo, ponga la pantalla de la Deck
  a 40 Hz (botón ··· → Rendimiento → Frecuencia de actualización); el juego lo avisa la primera vez.
- En pausa y en los menús el juego no pasa de 30 FPS (salvo el minijuego de precisión y el modo construir, que se
  juegan con el juego en pausa), y con la ventana minimizada casi no dibuja (10 FPS).

## Si no llega a la meta
Pegue el resultado en el chat tal cual: con él se ajusta el juego (se baja primero lo que menos se nota) y la
calidad que elige solo la primera vez. Si quiere probar algo mientras tanto, corra la prueba otra vez con
cada cambio:
1. **Escala de resolución 3D: 75 %** y, en **Al bajar la escala, usar**, **AMD FSR 1 (rápido)** o **AMD FSR 2
   (mejor calidad)**.
2. **Calidad gráfica: Baja**.
3. Si el juego se ve con errores o se cierra, ábralo con el renderizador de respaldo: en las Opciones de
   lanzamiento de Steam, `--rendering-driver opengl3` (sin Steam, en un acceso directo al final de Destino).

## Qué enviarnos
- El texto de **Copiar resultado** (una vez con las opciones del PC mínimo y, si cambió algo, otra con eso).
- Si algo se vio mal o hubo tirones en un lugar, dígalo junto al resultado.
