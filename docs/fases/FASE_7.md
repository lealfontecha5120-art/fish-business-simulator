# Fase 7: la pescadería funcionando, la casa y la guía

**Estado**: entregada. El equipo debe probarla.
**Rama**: `fase-7`
**Versión de Godot**: 4.7.2 (la misma)

## Qué se hizo
- **Abrir la pescadería**: cuando su local tiene todo lo necesario (nevera, vitrina, mesa de preparación, caja y lavaplatos), al dormir aparece la opción **"Abrir"** en el resumen del día. Ese día trabaja en su local en vez de la calle.
  - **Teléfono rojo** junto al tablero:
    - **E** llama al mayorista. El pescado llega solo: primero a las **vitrinas** (6 por vitrina) y lo que sobre a las **neveras** (8 por nevera). Cuesta un **10 % menos** que en el camión (precio de distribuidor).
    - **Clic derecho** cambia los **precios**. Una **pizarra de precios** comprada en modo construir también sirve.
  - **No necesita hielo**: todo el pescado de la pescadería está refrigerado y no pierde frescura por calor.
  - **Neveras**: con **E** se saca un pescado. Si hay un cliente en la caja, saca primero la especie que él pidió.
  - **La tabla de cortar** aparece sola sobre su mesa de preparación.
  - **Clientes que caminan por el local**:
    - Entran por la puerta, **esquivan los muebles**, se paran a **mirar una vitrina**, deciden si compran y hacen **fila en la caja**.
    - Al recibir su pedido, salen por la puerta.
    - Si un mueble tapa el camino a la caja, la pista lo avisa: "Los clientes no pueden llegar a la caja".
  - **Más decoración = más clientes**. En el local, además, los clientes **toleran precios un poco más altos** y **tienen más paciencia** que en la calle.
  - En la fila, solo el cliente de la caja muestra su pedido. Los demás muestran su paciencia **solo cuando se está acabando**, para que los textos no se encimen.
  - **Costo diario**: $4 de servicios (luz y agua) los días que abre.
  - El pescado que sobra **se queda guardado en el local** para el día siguiente.
- **La casa** ("Casa en La Esperanza", $2.000, reputación 4.0, lote en el mapa con Tab):
  - Con **B** se amuebla con un catálogo nuevo: **Dormitorio** (cama sencilla y cama doble), **Sala** (sofá, televisor, biblioteca), **Cocina** (estufa, nevera, mesón, comedor), más decoración, paredes y pisos.
  - **E sobre la cama** termina el día y se va a dormir.
  - En el resumen del día aparece **"Ir a casa"** para pasar el día en ella amoblando.
- **Energía y ánimo** (en la esquina superior derecha):
  - Trabajar gasta **energía**. Por debajo de 30 % está **cansado**: prepara, limpia y repara un 15 % más lento y camina un poco más despacio.
  - Sin casa duerme en un **cuarto alquilado** y despierta al **75 %**. Con casa y **cama propia** despierta al **100 %**.
  - El **ánimo** sube con la **comodidad** de su casa (muebles y decoración). Con buen ánimo le dan **más propinas** (hasta +15 %).
- **Guía del primer día** (arriba a la izquierda, solo al empezar una partida nueva). Tiene 5 pasos que se marcan solos: comprar pescado, revisar precios, preparar un pescado, venderle a un cliente y terminar el día.
- **"Cómo jugar"** en el menú de pausa (Esc): explica los controles, la calle, los clientes, cómo crecer, el local, el modo construir, la pescadería y la casa.
- **Prueba rápida con F6** (para el equipo): al abrir una escena con F6 desde Godot, el juego da $5.000 de prueba y **no guarda**, así su partida real no se daña.
- **Correcciones de pantalla** (las mostraron las capturas):
  - Arriba a la derecha, el estado ya no se corta en el borde y la pista ya no se monta sobre la línea de energía.
  - En el modo construir, el texto de ayuda y el panel de la derecha ya no se salen de la pantalla, y el HUD del día se oculta.
- **Error corregido de la Fase 6**: al abrir con F6 un local que ya viene listo (la plaza o la casa), la tecla B no dejaba construir. Ya funciona.

## Qué NO se hizo (a propósito)
- **Inspecciones sanitarias del local** (que evalúen la distribución): pasan a la Fase 8 junto con los empleados.
- **Arte definitivo de la zona 1**: todo sigue en greybox (bloques). Se hará en la fase de pulido, cuando el equipo elija los packs CC0.
- **Empleados, delivery y más zonas**: Fase 8.

## Qué verificó Claude
| Verificado | Cómo |
|---|---|
| ✅ 982 pruebas automáticas (140 nuevas): <ul><li>Energía y ánimo; opciones del resumen ("Abrir", "Amoblar", "Ir a casa").</li><li>Pescadería completa: el teléfono abre el pedido y los precios; el pedido llega a vitrinas y neveras; precio de distribuidor; la nevera da pescado; la pizarra de precios.</li><li>Clientes: el camino no atraviesa muebles; el cliente entra, mira la vitrina, hace fila, recibe su pedido y sale; textos de la fila.</li><li>Sin caja, aviso de camino bloqueado; el pescado se guarda al cerrar.</li><li>Casa: comprarla, poner una cama, dormir en ella (energía al 100 %).</li><li>Guía del primer día y "Cómo jugar"; el HUD se oculta al construir.</li><li>La prueba rápida no guarda la partida real; abrir un local listo con F6 deja construir.</li></ul> | `tests/test_runner.tscn` |
| ✅ El jugador robot abrió la pescadería 2 días seguidos sin errores (21 y 28 clientes atendidos) | `tests/bot_day.tscn -- 2 5 tienda` |
| ✅ Capturas revisadas. Se corrigieron textos cortados o encimados: estado y pista del HUD, ayuda y panel del modo construir, etiquetas de la fila | Capturas por software |
| ❌ **No verificado**: si atender en el local **es más divertido** que la carretilla, si el ritmo de los clientes se siente bien, y los FPS en sus PC | Eso lo dicen ustedes |

## Cómo probarlo rápido
Llegar a la pescadería desde cero toma varias horas de juego. Para probar rápido, en Godot abran una escena y pulsen **F6**.

**Nuevo: "prueba rápida"**. Al abrir una escena con F6 desde el editor:
- El juego les da **$5.000 de prueba**.
- **No guarda nada**, así que su partida real (la de F5 → Continuar) queda intacta.
- Al empezar el día aparece un aviso. Esto nunca pasa en el juego publicado.

Escenas para probar:
- **La pescadería**:
  1. Abran `world/renovation/local_plaza.tscn` y pulsen **F6** (el local se abre ya comprado).
  2. Con **B** pongan nevera, vitrina, mesa de acero, caja y lavaplatos (la lista de la derecha marca ✓).
  3. Salgan con **B** y pulsen **Esc** → terminar el día.
  4. En el resumen, elijan **"Abrir"** y duerman. Al despertar, la pescadería está abierta.
- **La casa**: abran `world/renovation/casa_esperanza.tscn` y pulsen **F6**. Pulsen **B** y pongan una cama y algunos muebles.
- **La guía del primer día**: pulsen **F5** → **Nueva partida**. Ojo: esto sí reemplaza su partida guardada.

## Lista de pruebas (marque ✅ o ❌)

```
GUÍA Y AYUDA
1.  [ ] En una partida nueva veo la "Guía del primer día" arriba a la izquierda
2.  [ ] Los pasos se marcan solos al comprar, revisar precios, preparar, vender y dormir
3.  [ ] Esc → "Cómo jugar" explica todo y se entiende

PESCADERÍA
4.  [ ] Con el local listo, en el resumen del día aparece "Abrir"
5.  [ ] Al abrir veo el teléfono rojo junto al tablero
6.  [ ] E en el teléfono: compro pescado y aparece en las vitrinas y neveras
7.  [ ] Clic derecho en el teléfono: cambio los precios
8.  [ ] Los clientes entran por la puerta, esquivan los muebles y miran las vitrinas
9.  [ ] Hacen fila en la caja; solo el primero muestra su pedido
10. [ ] Saco el pescado (vitrina o E en la nevera), lo preparo en la tabla y se lo entrego
11. [ ] El cliente paga y sale por la puerta
12. [ ] Si muevo un mueble y tapo el camino a la caja, la pista me avisa
13. [ ] Al día siguiente, el pescado que sobró sigue en el local

CASA
14. [ ] Puedo comprar la casa en el mapa (Tab) cuando tengo reputación 4 y $2.000
15. [ ] En la casa, B abre el catálogo de muebles de casa
16. [ ] E sobre la cama termina el día
17. [ ] Con cama propia despierto con 100 % de energía; sin casa, con 75 %
18. [ ] Más muebles en la casa = más ánimo al despertar

ENERGÍA
19. [ ] La energía baja mientras trabajo; con menos de 30 % dice "cansado"
20. [ ] Cansado, preparar pescado tarda un poco más
```

## Preguntas para el equipo
1. ¿Atender en la pescadería es más divertido que en la carretilla? ¿Llegan muy pocos o demasiados clientes?
2. ¿La energía y el ánimo se notan, o pasan desapercibidos? ¿Deberían pesar más?
3. ¿La guía del primer día y "Cómo jugar" se entienden? ¿Qué agregarían?
4. **Pendiente de fases anteriores**: ¿cuántos FPS les da en sus PC (tecla F3) en Baja, Media y Alta?

## Siguiente fase propuesta: Fase 8, expansión y contenido
- **Empleados**: un ayudante que prepara pescado o atiende la caja (con sueldo diario).
- **Delivery** a domicilio y la **distribuidora** (venderles a restaurantes).
- **Inspecciones sanitarias del local**: limpieza, neveras y distribución.
- **Más zonas**: Girón y Floridablanca, con sus propios clientes y locales.
- **Noruega** como zona de fin de juego (salmón, bacalao, clientes y precios en otra escala).
- **Misiones** cortas y los primeros **logros**.
