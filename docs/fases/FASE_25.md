# Fase 25: el texto en la Steam Deck y la comodidad (aspectos 7b y la mitad del 12)

> Rama `fase-25`. Empieza a la par de la Fase 24 (D-410: la 24 espera robots largos y toca el balance; esta toca la
> interfaz). Sigue `docs/PROMPT_FASES_24_A_28.md`. Las reglas de siempre: pruebas en verde con pruebas nuevas para lo
> nuevo, todas las vistas bajo 450 llamadas de dibujo, las partidas de las Fases 10 a 23 cargan, textos en español e
> inglés. Todo lo medido con "jugadores" o "jurado" es **simulado**.

## Resumen para el dueño

**Estado: cerrada.** La meta del texto en la Steam Deck **se cumple** según el jurado (simulado): con la pantalla de
1280×800 y el texto al 120 %, en español e inglés, se lee siempre lo que hay que leer para atender, aunque el letrero
3D quede tapado o el jugador esté de espaldas (experto en accesibilidad, ronda 2: 4 de 5, "sí, con reparos").

Qué cambió para el jugador:
- **La tarjeta "Fila de clientes"** abajo a la derecha: quién regatea, por cuál pescado y cuánto ofrece; y el pedido de
  los tres primeros de la fila. En la calle y en la pescadería; se apaga en Accesibilidad.
- **En la finca, mirar una estación dice si no da abasto y qué hacer** (contratar otro operario o mejorarla).
- **"Cerrar el día ahora (se guarda lo de hoy)"** en la pausa: para salir a mitad del día sin perder lo hecho (pide una
  segunda pulsada).
- **Hasta la primera caja en la finca, la flecha dorada señala enseguida la estación** que hay que trabajar.

**Qué tiene que hacer usted ahora**: nada.

## La meta
| # | Aspecto | Meta |
|---|---|---|
| 7b | Texto en la Deck | A 1280×800 con el texto al 120 %, en los dos idiomas: el pedido del cliente, la oferta del regateo y el estado de la máquina que se mira se leen siempre, aunque un poste o la cabeza del jugador tapen el letrero; el jurado de accesibilidad dice "sí" a "nada cortado ni encimado" |
| 12 (mitad) | Comodidad | Guardar a mitad del día desde la pausa (P-50); resaltar la estación que se trabaja hasta la primera caja (P-80) |

## Pasos
| Paso | Qué | Cómo se sabe |
|---|---|---|
| 1 | **La fila en la interfaz** (P-41, P-74): una tarjeta "Fila de clientes" con el pedido de los tres primeros y la oferta de quien regatea | Prueba `fase25`; capturas a 1280×800 al 120 % en los dos idiomas |
| 2 | **La máquina o estación que se mira**: su estado en la interfaz, no solo en el letrero 3D | Prueba; capturas de la finca |
| 3 | **Guardar a mitad del día** (P-50) | Prueba de guardar y abrir a mitad del día; las partidas viejas cargan |
| 4 | **Resaltar la estación hasta la primera caja** (P-80) | Prueba |
| 5 | **Medir y jurado** (accesibilidad y jugador nuevo, hasta 3 rondas) | La meta o por qué no |

## Lo hecho

### Paso 1: la fila en la interfaz (D-411)
- Abajo a la derecha, encima de la carretilla, la tarjeta **"Fila de clientes"**: quien regatea con su oferta y el
  precio de la pizarra ("Vecina habitual regatea: ofrece $7,60 (su precio, $9,50)"), y los tres primeros de la fila con
  su pedido; si hay más, cuántos. Sale en la calle y en la pescadería, no en la finca. Se apaga en Accesibilidad
  ("Pedidos de la fila en pantalla"; viene encendida).
- Así el pedido y la oferta se leen aunque el globo 3D quede detrás de un poste, del toldo o de la cabeza del jugador,
  o de espaldas a la fila (capturas en `docs/beta/medidas/fase25/`).
- Prueba nueva: batería `fase25`; herramienta `tests/capturar_fase25.tscn`.

### Paso 2: la estación que se mira
- En la finca, el aviso de la interfaz al mirar una estación ya decía si espera, si está llena, si trabaja un operario
  y cuánto lleva; ahora también dice **"No da abasto"** si es la que frena la línea (antes solo lo decía el letrero 3D
  y el tablero). Prueba en `fase25`.

### Paso 3: salir a mitad del día sin perder lo hecho (P-50, D-412)
- En la pausa, **"Cerrar el día ahora (se guarda lo de hoy)"**: el día termina ahí mismo, como al llegar la hora de
  cierre; sale el resumen y la partida queda guardada con el día terminado (lo de la Fase 12, Paso 7). Después se
  puede salir sin perder nada; al volver se sigue con el día siguiente. Solo se ofrece con el día andando.
- El formato de la partida no cambia (no hace falta migrar). Prueba en `fase25`; la pausa sigue cabiendo a 1280×800
  con el texto al 120 % (`fase12` y `fase21`).

### Paso 4: la estación hasta la primera caja (P-80)
- En la finca, hasta la primera caja, la flecha dorada señala **enseguida** la estación que hay que trabajar a mano
  (antes salía solo si el jugador parecía perdido; la máquina ya tenía su borde y la estación nada). Se quita al
  llegar. En los demás lugares la flecha espera como siempre. Prueba en `fase25`.

### Paso 5: el jurado (simulado)
**Ronda 1** (`docs/beta/jurado/fase25/accesibilidad_ronda1.md`): 3,5 / 5; a la meta, "todavía no, pero cerca": el pedido
y la oferta se leen en los dos idiomas aunque el jugador esté de espaldas, pero la captura de la finca no mostraba "No
da abasto" (A1), el renglón del regateo confundía quién regateaba y por cuál pescado (A2), "(su precio, …)" se leía como
el precio de ella (A3), "Cerrar el día ahora" no pedía confirmación (A4) y faltaban capturas (A5). Arreglos:
- A2 y A3: quien regatea va aparte, en dorado, con el pescado: "Regateando: Regateador, por el Bocachico. Ofrece $7,60;
  usted pide $9,50".
- A4: "Cerrar el día ahora" pide una segunda pulsada ("¿Seguro? Pulse otra vez: el día termina ya"), como el modo
  construir con la plata del pescado (D-391).
- A1 y A5: capturas nuevas: la estación con trabajo acumulado ("Can't keep up"), la flecha sobre la estación antes de la
  primera caja, la fila en la pescadería, pedidos de dos pescados y la página de Accesibilidad con la opción.
- Bajos: la tarjeta más ancha (430) para que los pedidos no se partan; "Show customer orders on screen".

**Ronda 2** (`docs/beta/jurado/fase25/accesibilidad_ronda2.md`, otro agente): **4 / 5; la meta: sí, con reparos**; sin
problemas altos. Los medios se arreglaron: el aviso de la estación dice qué hacer ("No da abasto: contrate otro operario
o mejore esta estación en el tablero"; con la máquina, "mejore la máquina en el tablero o ayúdela con E"); el regateo en
inglés suena natural ("Haggler is haggling (Bocachico): offers $7.60, your price is $9.50"); la segunda pulsada de
"Cerrar el día ahora" cuenta solo entre medio segundo y 6 segundos después de la primera (dos pulsadas seguidas del
mando no cierran el día). Queda (bajos y uno medio sin captura): capturas con el mando, con dos que regatean a la vez y
la pausa en el momento de confirmar; nombres largos en inglés que se parten en dos renglones.

## Pendiente
- Lo que queda de la ronda 2 (arriba) va a `docs/beta/PROBLEMAS.md` como P-81 (bajos).

