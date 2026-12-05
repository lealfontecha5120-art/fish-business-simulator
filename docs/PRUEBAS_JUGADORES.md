# Pruebas con jugadores

Para saber si un jugador nuevo entiende qué hacer y se divierte en la primera hora, hay que verlo jugar sin
ayudarle. Esta guía dice cómo preparar la prueba, cómo observar, qué anotar y qué preguntar al final. El juego
trae dos herramientas para eso: el **registro de la sesión** (un archivo de texto que el jugador acepta al
empezar) y la tecla **F8** (guarda un reporte de error).

Nada se envía por internet: los archivos se quedan en la computadora del jugador y ustedes se los piden.

## 1. Preparar

1. Usen el juego ya exportado: `marketing/paquete_steam/builds/FishBusinessSimulator.zip` (o exporten como dice
   `docs/EXPORTAR.md`). Anoten la versión que sale abajo a la derecha del menú principal (por ejemplo `v1.0.0`). Lo
   práctico (preparar en 10 minutos, la hoja de cada jugador y dónde dejar los resultados) está en
   `docs/beta/personas/LEEME.md` y `docs/beta/personas/FORMULARIO.md`.
2. Usen una computadora donde el juego no se haya abierto nunca, o borren la carpeta del juego (ver
   [Dónde quedan los archivos](#5-dónde-quedan-los-archivos)): así sale la primera vez como a un jugador nuevo
   (la pregunta del registro, el tutorial del primer día, sin logros).
3. Tengan a mano: esta guía impresa, la hoja de observación (sección 3), un reloj y, si el jugador lo permite,
   algo para grabar la pantalla y la voz.
4. Elijan jugadores que no conozcan el juego. Cinco personas encuentran la mayoría de los problemas; mejor si
   alguna juega poco en computador y alguna juega con mando.
5. **Prueba de rendimiento de cada PC** (después de la sesión, no antes: la primera vez el juego elige solo la
   calidad y eso también se prueba): en el menú principal, Opciones → **Prueba de rendimiento** (unos 3
   minutos). Al final pulsen **Copiar resultado** y péguenlo en la hoja del jugador (también queda en la
   carpeta `rendimiento` del juego). Con ese resultado se sabe si su PC llega a la meta y qué bajar si no
   (ver `docs/arte/medir_fps.md`). Si el probador juega en su casa, pídanle que la corra y les mande el texto.

## 2. Cómo hacer la prueba

**Antes de empezar** (2 minutos), díganle al jugador:

> "Estamos probando el juego, no a usted: si algo no se entiende, es culpa del juego. Juegue como lo haría en
> su casa, todo el tiempo que quiera, y diga en voz alta lo que piensa: qué está buscando, qué le sorprende,
> qué le molesta. Yo no le voy a ayudar, porque quiero ver dónde se confunde. Si encuentra un error, pulse F8."

**Durante la prueba** (60 a 90 minutos):

- **Observen sin ayudar.** No expliquen, no señalen la pantalla, no digan "bien" ni "casi". Si pregunta algo,
  devuelvan la pregunta: "¿Qué cree que hay que hacer?". El silencio incomoda, pero es lo que muestra los
  problemas.
- Ayuden **solo** si lleva más de 5 minutos atascado sin avanzar o si quiere dejar de jugar por eso. Ayuden lo
  mínimo ("mire el objetivo de arriba a la derecha") y anoten que ayudaron, cuándo y en qué.
- Si se queda callado, recuérdenle con suavidad: "¿Qué está pensando?".
- Dejen que se equivoque: que se le dañe el pescado, que se le vaya un cliente o que gaste mal la plata también
  es información.
- Si quiere parar, que pare: anoten en qué momento y por qué (eso es lo más importante de la prueba).
- La primera vez que va a jugar sale la pregunta **"¿Nos ayuda a mejorar el juego?"**. Que el jugador la
  lea y decida él; no la respondan por él. Si dice que no, la prueba sigue igual (solo no habrá registro).

## 3. Qué anotar

Una hoja por jugador. Anoten el minuto (desde que empezó) en cada línea:

| Minuto | Qué hacía | Qué pasó / qué dijo | Tipo |
|---|---|---|---|
| 03 | Buscaba el mayorista | "¿Dónde compro?", dio dos vueltas | Atasco |
| 12 | Primera venta | Se rió con el confeti | Diversión |
| 25 | Escamando | "Esto es muy lento" | Molestia |

Tipos que conviene marcar:

- **Atasco**: no sabe qué hacer o cómo hacerlo (cuánto tiempo y qué lo destrabó).
- **Error del juego**: algo se ve mal, no funciona o se cierra (¿pulsó F8?).
- **Diversión**: se ríe, dice "¡ah!", sigue jugando por su cuenta, se pone metas.
- **Molestia o aburrimiento**: suspira, se distrae, se queja, mira el celular.
- **Lectura**: no leyó un aviso, no encontró un botón, leyó algo y no lo entendió.
- **Ayuda**: cuándo y qué le dijeron.

Al final de la sesión anoten también: cuántos días jugó, hasta qué misión llegó, cuánta plata tenía, si usó
teclado o mando, en qué momento dejó de jugar y por qué.

## 4. Diez preguntas para el final

Háganlas en este orden, después de que deje de jugar. Dejen que responda largo y no defiendan el juego.

1. En pocas palabras, ¿de qué se trata el juego?
2. ¿Qué fue lo más divertido? ¿Hubo algún momento en que dijo "una partida más"?
3. ¿Qué fue lo más aburrido o lo más repetitivo?
4. ¿Hubo algún momento en que no supo qué hacer? ¿Qué lo ayudó a seguir?
5. ¿Hubo algo que no entendió en las ventanas, los avisos o el objetivo de arriba a la derecha?
6. ¿Qué meta tenía cuando dejó de jugar? ¿Qué quería comprar o lograr después?
7. Del 1 al 5, ¿qué tan fácil fue aprender a jugar? ¿Y qué tan cómodo fue manejarlo (teclado, ratón o mando)?
8. ¿Encontró algún error, algo que se viera mal o que no funcionara?
9. Si tuviera que cambiar una sola cosa, ¿qué cambiaría?
10. Del 1 al 10, ¿qué tan probable es que lo compre o se lo recomiende a un amigo? ¿Por qué ese número?

## 5. Dónde quedan los archivos

En Windows, todo está en esta carpeta (péguenla en la barra del Explorador de archivos):

```
%APPDATA%\Godot\app_userdata\Fish Business Simulator\
```

| Carpeta o archivo | Qué es |
|---|---|
| `registro\sesion_<fecha>_<hora>.txt` | El registro de cada vez que se abrió el juego (solo si el jugador aceptó). Se guardan los últimos 20. |
| `reportes\reporte_<fecha>_<hora>\` | Lo que guardó cada F8: `captura.png`, `registro.txt`, `version.txt`, `godot.log` y `partida.json` (la partida de ese momento). Se guardan los últimos 20. |
| `partida_1.json` (2 y 3) | Las partidas guardadas (con sus copias `.bak`). |
| `capturas\` | Las capturas de F12 (modo foto). |
| `rendimiento\prueba_<fecha>.txt` | El resultado de cada Prueba de rendimiento (Opciones → Prueba de rendimiento). |

Al terminar, pregúntenle al jugador si les deja copiar la carpeta `registro` y las de `reportes`. Si dice que
no, no las copien.

El registro se puede encender o apagar en cualquier momento en **Opciones → Registro de la sesión**. F8 funciona
siempre, porque solo guarda algo cuando el jugador la pulsa: con el registro apagado, el reporte trae la captura, la
versión y la partida, y en `registro.txt` dice que el registro estaba apagado y cómo iba la partida. Si se pulsa
varias veces seguidas, sale un solo reporte (otra F8 cuenta después de 2 segundos).

## 6. Cómo leer el registro de la sesión

Es un archivo de texto en español (es para el equipo; el jugador no lo ve en el juego). Cada línea empieza con
la hora desde que se abrió el juego. Ejemplo:

```
00:00:38  Empieza la sesión · versión 1.0.0 · Godot 4.7.2-stable (official) · Windows · idioma es · ventana (1920, 1080) · texto 100 % · calidad 1
00:00:52  Empieza el día 1 en Barrio La Esperanza (dinero $33.00, reputación 2.5)
00:00:52  Objetivo: «Vaya al camión blanco del MAYORISTA (dese la vuelta: está cruzando la calle) y compre pescado»
00:01:40  Sale la flecha dorada sobre «Wholesaler» (objetivo: «Vaya al camión blanco del MAYORISTA ...»)
00:04:55  Atascado: 3 min jugando con el mismo objetivo: «Prepare el pedido del cliente»
00:11:20  Termina el día 1: duró 10 min 28 s (35 s en pausa o menús) · ganancia $41.20 · atendidos 9
00:31:07  Cierra la ventana del juego: día 3, 11:42, Plaza de mercado (escena plaza), objetivo «...»
```

| Línea | Qué dice |
|---|---|
| `Empieza el día` / `Termina el día` | **Tiempo por día**: cuánto duró (y cuánto de eso en pausa o en menús), lo que ganó y a cuántos atendió. |
| `Objetivo` | Cada objetivo nuevo de arriba a la derecha (si solo cambia un número, no se repite). |
| `Sale la flecha dorada` | El jugador no avanzaba hacia el objetivo y el juego le mostró la flecha. |
| `Atascado` | **Dónde se atasca**: 3 minutos jugando (sin contar la pausa) con el mismo objetivo; si sigue, otra línea a los 6, 12... |
| `Misión cumplida` / `Logro` | Cuándo cumplió cada meta. |
| `Cierra la ventana` / `Sale del juego` / `Sale al menú principal` | **En qué momento cierra el juego**: el día, la hora del juego, el lugar y el objetivo que tenía. |
| `F8: reporte de error guardado` | Cuándo pulsó F8 (la carpeta del reporte). |

Si el juego se cierra solo (se cae), el archivo termina sin línea de cierre: la última línea dice qué estaba
pasando, y el `godot.log` de la carpeta del juego (`logs\`) tiene el error.

## 7. Juntar los resultados

Después de 3 a 5 jugadores, hagan una tabla con una fila por problema y cuántos jugadores lo tuvieron:

| Problema | Jugadores | Gravedad (1 a 3) | Dónde (minuto, objetivo) |
|---|---|---|---|

Junten también los resultados de la Prueba de rendimiento (uno por PC, con la tarjeta de video): si algún PC
no llega a la meta de su calidad, péguenlos en el chat para ajustar los gráficos.

Ordenen por jugadores × gravedad: lo de arriba se arregla primero. Lo que solo le pasó a uno se anota, pero
no se cambia el juego por eso solo. Guarden las hojas y los registros en una carpeta por fecha de prueba. Si
los dejan en `docs/beta/personas/<fecha>/<jugador>/`, `python3 tools/prueba_personas/resumir_sesiones.py
docs/beta/personas/<fecha>` hace la parte de los registros sola (`RESUMEN.md`).

## 8. Probar el segundo acto (la finca de Noruega)

El segundo acto empieza unas 10 horas después del comienzo, así que se prueba aparte, en una sesión de 20 a 40
minutos con jugadores que ya conozcan el primero (o con los mismos, otro día).

1. Abran el juego con `--moderador` (en las opciones de lanzamiento de Steam o en un acceso directo) y, en el menú
   principal, pulsen el botón chico de abajo a la izquierda (**Modo moderador**).
2. Elijan **La finca** y **desmarquen** las dos casillas, "Dinero infinito" y "Todo abierto" (vienen marcadas).
   Así el jugador llega como al final del primer acto: con la banda vieja y la primera línea, unos **$450** (lo que
   suele quedar después de comprar la finca) y la pescadería del barrio a cargo de un encargado, que manda **$80 de
   remesa** cada noche. Si dejan marcada alguna, el jugador llega con todo comprado o con plata que no se acaba, y no
   se puede ver cuánto tarda en abrir la segunda línea. Pulsen **Entrar** y denle el control. (En este modo nada se
   guarda ni cuenta para los logros: sirve solo para la prueba.)
3. Observen igual que en la sección 2, sin ayudar. Lo que más importa en la finca:
   - si entiende que la banda se trabaja **manteniendo** el botón en cada estación, y la máquina pulsando cuando
     la aguja está en verde;
   - si encuentra el **tablero** de la línea (contratar operarios y comprar mejoras) y la **oficina** (Tab);
   - si sabe adónde va la caja (el cuarto frío y el camión) y cuándo se le paga;
   - cuánto tarda en abrir la segunda línea (la puerta) y si se aburre esperando plata.
4. Al final, además de las diez preguntas, pregunten:
   - "¿Qué hacía cada parte de la banda?";
   - "¿Qué le dio ganas de seguir: la plata, abrir otra línea o algo más?";
   - "¿Hubo algo que hacía a mano y le hubiera gustado que alguien hiciera por usted?".

El robot de la finca (`docs/balance/TYCOON_ROBOT.md`) mide el ritmo, pero no si es divertido: eso solo lo dice la
gente.

