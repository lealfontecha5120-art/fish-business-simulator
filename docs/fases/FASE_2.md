# Fase 2: la carretilla (corte vertical)

**Estado**: entregada. El equipo debe hacer la **prueba de diversión**.
**Rama**: `fase-2`
**Versión de Godot**: 4.7.2 (la misma)

## Qué se hizo
- **Un día de trabajo completo** de 6:00 a 14:00, que dura unos **10 minutos reales**, con resumen al final y paso al día siguiente.
- **Dinero en dólares (US$)**: empieza con $35 y se cobra un permiso municipal de $2 cada día.
- **Mayorista**: un camión al otro lado de la calle con precios que cambian cada día (±15 %). Se compra pescado (cada uno con su peso) y bolsas de hielo, y todo llega directo a la carretilla.
- **4 especies**: mojarra roja, bocachico, cachama y bagre, con precio, peso, demanda y velocidad de daño propios.
- **Frescura**: el pescado se daña con el tiempo, mucho más lento con hielo. El hielo se derrite. De noche, el pescado que sobra pierde frescura.
- **Carretilla** con capacidad para 12 pescados, hielo y sombrilla.
- **Tabla de cortar**: se pone el pescado y se **mantiene clic** para cada paso: escamar, eviscerar, cortar en postas o filetear, y empacar. Salen partículas mientras se trabaja. Sin clientes, se puede adelantar la limpieza.
- **Pizarra de precios**: usted decide el precio por kilo. Los colores indican si es justo (verde), algo caro (amarillo) o muy caro (rojo).
- **Clientes**: pasan por la acera según la hora y su reputación. Si les interesa, revisan el precio, hacen fila (máximo 3), piden algo concreto (especie y preparación) y esperan con una barra de paciencia. Pagan precio × peso y dejan propina si quedan contentos.
- **Reputación** (0 a 5): sube con clientes contentos y baja si alguien se cansa de esperar, si vende pescado dañado o si los precios son muy altos. Con más reputación llega más gente.
- **Pistas en pantalla** (arriba a la derecha) que dicen qué hacer en cada momento.
- **Si se queda sin dinero ni pescado**, un vecino le presta $20 para no quedar atascado.

## Qué NO se hizo (a propósito)
- Guardar partida (Fase 4). Por ahora, cada vez que pulsa Jugar empieza una partida nueva.
- Mejorar herramientas (Fase 4) y zonas nuevas (Fase 3).
- Modelos, sonidos y animaciones reales: todo sigue siendo provisional.

## Cómo se juega
1. Al empezar, mire las **pistas de arriba a la derecha**.
2. **Dese la vuelta**: el **camión blanco del MAYORISTA** está cruzando la calle, a unos 12 pasos. Mírelo y pulse **E**.
3. Compre pescado (empiece con mojarra y bocachico, que son los que más piden) y **una bolsa de hielo**.
4. Vuelva a la carretilla. Mire la **pizarra** (a la derecha de la carretilla) y pulse **E** para revisar precios.
5. Cuando llegue un cliente, su globo dice qué quiere, por ejemplo "Bocachico · en postas".
6. **Tome ese pescado** de la carretilla (E), mire la **tabla blanca** y pulse **E** para ponerlo.
7. **Mantenga clic izquierdo** mirando la tabla hasta completar todos los pasos.
8. Cuando diga "¡Listo!", tómelo (**E**), **mire al cliente** y pulse **E** para entregarlo.

## Qué verificó Claude
| Verificado | Cómo |
|---|---|
| ✅ 280 pruebas automáticas (101 nuevas en esta fase): compras, dinero, reloj, frescura, hielo, preparación, clientes, ventas, reputación, fin de día, noche y menús | `tests/test_runner.tscn` |
| ✅ Un robot jugó varios días completos sin errores, con clientes reales llegando solos. Rápido: unos $35–55 de ganancia al día. Lento: unos $12 al día, con clientes perdidos | `tests/bot_day.tscn` |
| ✅ La carretilla, el camión, los clientes y los menús se ven correctamente | Capturas por software |
| ❌ **No verificado**: si es **divertido**, si la dificultad es justa para una persona y cómo se siente mantener clic para preparar | Eso solo lo pueden decir ustedes |

## Cómo actualizar el proyecto
- **Con GitHub Desktop**: arriba elija la rama **`fase-2`** y pulse **Fetch origin** y luego **Pull origin**.
- **Con el ZIP**: en GitHub elija la rama `fase-2`, pulse **Code → Download ZIP**, extráigalo en una carpeta nueva e impórtelo en Godot.

Luego pulse **F5** en Godot.

## Lista de pruebas (marque ✅ o ❌)

```
COMPRAR
1.  [ ] Las pistas de arriba a la derecha me dicen qué hacer
2.  [ ] Encuentro el camión del MAYORISTA y con E se abre el menú
3.  [ ] Compro pescado y hielo, y el dinero baja
4.  [ ] El pescado aparece en la carretilla y abajo a la derecha dice "Carretilla: X/12 · Hielo X%"

PRECIOS
5.  [ ] La pizarra junto a la carretilla muestra los precios y con E puedo cambiarlos
6.  [ ] Si pongo un precio muy alto (rojo), los clientes dicen "¡Uy, qué caro!"

ATENDER
7.  [ ] Llegan clientes y su globo dice qué quieren y cuánta paciencia les queda
8.  [ ] Pongo el pescado en la tabla y, manteniendo clic, avanzan los pasos (salen partículas)
9.  [ ] Entrego el pedido y recibo dinero (aparece "Venta: +$X")
10. [ ] Si un cliente espera demasiado, se va molesto
11. [ ] Sin clientes, puedo adelantar la limpieza de un pescado y devolverlo a la carretilla

FIN DEL DÍA
12. [ ] A las 14:00 aparece el resumen con ventas, gastos y ganancia
13. [ ] "Dormir y empezar el día siguiente" inicia el día 2
14. [ ] El pescado que sobró amanece menos fresco
```

## PRUEBA DE DIVERSIÓN (lo más importante)
Jueguen **2 días completos cada uno** (unos 20 minutos) y respondan sinceramente:

1. Del 1 al 5, ¿qué tan entretenido fue? ¿En qué momento se aburrieron, si es que se aburrieron?
2. ¿Fue **muy fácil, justo o muy difícil**? ¿Se les fueron muchos clientes?
3. ¿Mantener clic para escamar o cortar se siente bien? ¿Es **muy lento o muy rápido**?
4. ¿El día de 10 minutos es **corto, bien o largo**?
5. ¿Entendieron qué hacer sin leer instrucciones?
6. ¿Cuánto dinero tenían al final del día 1 y del día 2?
7. ¿Qué es lo que **más** les gustaría que tuviera el juego después de probar esto?

## Siguiente fase propuesta: Fase 3, economía, zonas y clientes
Balance fino con una hoja de cálculo y un simulador automático, tipos de cliente (regateador, restaurantero, turista...), ciclo de día y noche con clima, eventos de calle y la plaza de mercado como segunda zona.
