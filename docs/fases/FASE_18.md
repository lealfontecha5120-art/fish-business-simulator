# Fase 18: la primera hora y la estabilidad (aspectos 1 y 2)

> Segunda fase del modo autónomo. Rama `fase-18`, que sale de `fase-17`. Toma de `docs/beta/PROBLEMAS.md` los
> problemas de la primera hora y de la estabilidad, de más puntos a menos. Las reglas de siempre: pruebas en verde con
> pruebas nuevas para lo nuevo, todas las vistas bajo 450 llamadas de dibujo, las partidas de las Fases 10 a 16 cargan,
> textos en español e inglés, contenido congelado (lo nuevo va a `docs/IDEAS_DESPUES.md`). Todo lo que se mide con
> "jugadores" es **simulado** (robots con perfiles y un jurado de agentes).

## Resumen para el dueño

**Qué hace esta fase.** Arregla lo que hace que un jugador nuevo se trabe en su primera hora y lo que podría romper una
partida:
- que la plata nunca quede negativa sin salida (hoy una partida puede morir: sin plata no hay pescado y los sueldos
  siguen);
- que el ladrón y el inspector no lleguen en plena guía del primer día;
- que el juego explique por qué baja la reputación y qué hacer;
- que los avisos duren lo que hace falta para leerlos;
- que se vea cuál pescado pide el cliente;
- en inglés, que la guía del primer día no llame "board" a dos cosas distintas;
- y una prueba de estrés de 60 días guardando y cargando cada noche, con la memoria y las llamadas de dibujo.

**Qué tiene que hacer usted ahora**: nada.

## Las metas (de la sección 5 del encargo)

| # | Aspecto | Meta | Cómo se mide |
|---|---|---|---|
| 1 | Primera hora | Los 6 perfiles venden su primer pescado sin ayuda antes de 5 minutos; ninguno queda atascado más de 2 minutos en la primera hora | Los seis perfiles en `tests/bot_campaign.tscn` durante la primera hora de juego (unos 6 días), con su registro |
| 2 | Estabilidad y rendimiento | Cero errores y cero partidas dañadas en 60 días de prueba de estrés guardando y cargando cada noche; todas las vistas bajo 450 llamadas de dibujo; memoria estable | `tests/bot_campaign.tscn` en modo `estres` (60 días; guarda, abre y compara cada noche) y `tests/bot_tycoon.tscn` (60 días en la finca; también guarda, abre y compara); la Prueba de rendimiento y `tests/medir_finca.tscn` |

## Los problemas que toma (de `docs/beta/PROBLEMAS.md`)

| ID | Pts | Problema | Paso |
|---|---|---|---|
| P-05 | 9 | En inglés, "board" nombra la pizarra de precios y la tabla de cortar en la guía del primer día | 3 |
| P-07 | 6 | La plata queda negativa y sin salida | 1 |
| P-08 | 6 | El juego no dice por qué baja la reputación ni qué hacer | 4 |
| P-09 | 6 | Atascos de más de 2 minutos en la primera hora | 0 y 8 (medir), con los demás arreglos |
| P-10 | 6 | Los avisos no alcanzan a leerse | 5 |
| P-11 | 6 | No se sabe cuál pescado de la carretilla pide el cliente | 6 |
| P-28 | 4 | El ladrón o el inspector llegan el primer día, en plena guía | 2 |
| P-37 | 3 | "Paso 5 de 5" no dice cuál es | 7 |
| P-38 | 3 | Reputación, energía y ánimo sin explicación al empezar | 7 |
| P-39 | 3 | El primer día el mayorista no sugiere qué comprar | 7 |
| P-49 | 2 | La copia `.bak` casi siempre es de la misma noche | 1 |

## Pasos

| Paso | Qué | Cómo se sabe que está hecho |
|---|---|---|
| 0 | **Medir antes**: los seis perfiles en su primera hora (primera venta, atascos y dónde); la prueba de estrés de 60 días (errores, partidas, memoria por día); las llamadas de dibujo de todas las vistas | Los números en "Mediciones de antes" |
| 1 | **La plata nunca queda negativa sin salida** (P-07) y **la copia de respaldo es de la noche anterior** (P-49) | Pruebas: con $0 y sin pescado siempre hay cómo seguir; los cobros del día no dejan la plata bajo cero; la `.bak` es del día anterior |
| 2 | **Sin ladrón ni inspector el primer día** (P-28) | Prueba: el día 1 no trae eventos de la calle |
| 3 | **Inglés de la guía**: "price board" y "cutting board" (P-05) | Prueba: ningún texto en inglés dice "board" solo |
| 4 | **Por qué cambia la reputación** (P-08): el resumen dice cuánto bajó por los clientes cansados y por "muy caro", con un consejo; cuando la reputación frena una compra, dice cómo subirla | Pruebas del resumen |
| 5 | **Avisos que se alcanzan a leer** (P-10): la duración sale del largo del texto | Prueba: ningún aviso pide más de unas 14 letras por segundo |
| 6 | **Cuál pescado pide el cliente** (P-11): en la carretilla se marca el pescado que sirve para el pedido de quien está primero | Prueba con un pedido y la carretilla |
| 7 | **Detalles de la primera hora** (P-37, P-38, P-39) | Textos en los dos idiomas y pruebas |
| 8 | **Medir después** con los mismos perfiles, la prueba de estrés y el dibujo; el jurado (jugador nuevo, accesibilidad, traductor de inglés y economía) revisa los arreglos; hasta 3 rondas | Las metas cumplidas o, si no, por qué |
| 9 | **Cierre**: este documento, `docs/beta/PROBLEMAS.md` (estado de cada problema), `docs/DECISIONES.md`, la hoja de ruta y `docs/ESTADO_AUTONOMO.md` | Subido a `fase-18` |

## Mediciones de antes
(Se llenan en el Paso 0.)

## Lo hecho
(Se llena en cada paso.)

## Pendiente
- Todo.
