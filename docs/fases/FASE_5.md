# Fase 5: renovación y limpieza (estilo House Flipper)

**Estado**: entregada. El equipo debe probarla.
**Rama**: `fase-5`
**Versión de Godot**: 4.7.2 (la misma)

## Qué se hizo
- **Local abandonado en venta** en el barrio: fachada gris con ventanas tapadas y el letrero **"SE VENDE · $450"**, en la acera de enfrente, hacia la izquierda del inicio. Con **E** se abre su ficha: precio, materiales aproximados, valor después de renovar y requisito (reputación 3.0).
- Al comprarlo, en el resumen del día aparece la opción **"Renovar"**. Ese día no se vende pescado: se trabaja dentro del local (el reloj corre igual, de 6:00 a 14:00).
- **Dentro del local** hay un salón con 85 cosas por arreglar:
  - **20 basuras**: E las recoge.
  - **30 manchas** en el piso y las paredes: mantener clic; se van borrando mientras limpia.
  - **12 baldosas rotas**: mantener clic ($3 cada una).
  - **8 grietas** en las paredes: mantener clic ($2 cada una).
  - **4 vidrios rotos**: mantener clic ($8 cada uno).
  - **Fuga de la tubería** ($15) y **tablero eléctrico** ($20): **minijuego de precisión**. Una aguja va y viene; se pulsa E cuando está en la zona verde. Se necesitan 3 aciertos y cada error resta uno.
  - **9 paredes para pintar** ($4 cada una): **R o clic derecho** elige el color (blanco hueso, azul cielo, verde menta, amarillo, terracota o rosado) y se mantiene clic para pintar. Primero hay que limpiar y resanar esa pared. Se puede volver a pintar.
- **Tablero de tareas** (junto a la puerta):
  - Muestra la lista con el avance, el costo de materiales y el **pago por cada tarea terminada**, como en House Flipper.
  - Tiene **fotos de antes y después**, tomadas solas.
  - Tiene el botón **"Terminar el día"**.
  - Al llegar al 100 % se elige entre **quedarse el local** (para la pescadería de las próximas fases) o **venderlo por $950**.
- **El avance se guarda**: cada objeto arreglado y el color de cada pared quedan guardados entre días y en la partida.
- **Ferretería**: dos líneas nuevas.
  - **Limpieza**: trapero y cepillo, luego hidrolavadora.
  - **Construcción**: taladro y espátula, luego kit profesional. Reparan y pintan más rápido y hacen más ancha la zona verde del minijuego.

## Cuentas del local
| Concepto | Valor |
|---|---|
| Precio | $450 |
| Materiales (todo) | $155 |
| Pagos por tareas | +$100 |
| Valor renovado (si se vende) | $950 |
| **Ganancia si se vende** | **≈ $445** por 1 o 2 días de trabajo |

## Qué NO se hizo (a propósito)
- Amoblar el local y abrir la pescadería allí: Fases 6 y 7.
- Más locales y el mapa del barrio para elegir terrenos: Fase 6.

## Qué verificó Claude
| Verificado | Cómo |
|---|---|
| ✅ 693 pruebas automáticas (50 nuevas): datos del local, compra, elegir "Renovar", la escena coincide con los datos, cada tipo de trabajo, costos, pintar (bloqueo, color, repintar), minijuego (aciertos y errores), renovar todo, recompensas, vender, avance guardado entre días y en la partida, letrero y ficha en el barrio | `tests/test_runner.tscn` |
| ✅ Las pruebas encontraron un error real: **ninguna pared se podía pintar** hasta terminar todo el local. Ya está corregido | Prueba de pintura |
| ✅ El local se ve bien antes, a medias y después; las fotos de antes y después funcionan; se ven bien el minijuego, el tablero, el resumen y la fachada | Capturas por software |
| ❌ **No verificado**: si limpiar y pintar **se siente satisfactorio** y cuánto tarda una persona real (la meta es de 15 a 30 minutos) | Eso lo dicen ustedes |

## Cómo llegar rápido al local (para probar)
El local pide **reputación 3.0 y $450**. Si quieren probarlo sin jugar varios días, abran en Godot la escena `world/renovation/local_esperanza.tscn` y pulsen **F6** ("Ejecutar escena actual"): el local se abre ya comprado.

## Lista de pruebas (marque ✅ o ❌)

```
COMPRAR
1.  [ ] En el barrio encuentro el local "SE VENDE" y con E veo su ficha
2.  [ ] Con reputación 3.0 y $450 lo compro
3.  [ ] En el resumen del día aparece "Renovar" y al dormir aparezco dentro del local

RENOVAR
4.  [ ] Recojo basura con E
5.  [ ] Manteniendo clic, las manchas se van borrando
6.  [ ] Cambio baldosas, resano grietas y cambio vidrios (me cobra los materiales)
7.  [ ] El minijuego de la tubería y el de la electricidad se entienden y funcionan
8.  [ ] Con R cambio el color y pinto una pared (antes debo limpiarla y resanarla)
9.  [ ] El tablero de tareas muestra mi avance y me paga al terminar cada tarea
10. [ ] "Terminar el día" me lleva al resumen
11. [ ] Al día siguiente, lo que arreglé sigue arreglado
12. [ ] Al 100 %: veo las fotos de antes y después y puedo quedarme o vender el local
```

## Preguntas para el equipo
1. ¿Limpiar y pintar **se siente satisfactorio**? ¿Qué le falta?
2. ¿Cuánto tiempo (o cuántos días de juego) les tomó renovar el local?
3. ¿El minijuego es muy fácil, bien o muy difícil?
4. ¿Prefieren quedarse el local o venderlo? ¿Por qué?

## Siguiente fase propuesta: Fase 6, compra de terreno y construcción (estilo Los Sims 4)
Mapa del barrio con lotes en venta (vista aérea, ficha y precio) y **modo construir y decorar**, con rejilla, catálogo de muebles de pescadería (vitrinas, cámara fría, mostrador, caja) y decoración, para amoblar el local renovado.
