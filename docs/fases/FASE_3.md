# Fase 3: economía, zonas y clientes

**Estado**: entregada. El equipo debe probarla.
**Rama**: `fase-3`
**Versión de Godot**: 4.7.2 (la misma)

## Qué se hizo
- **5 tipos de cliente**, cada uno con su sombrero y comportamiento:
  - **Vecina habitual** (pañoleta amarilla): paciente.
  - **Regateador** (gorra azul): pide **15 % de descuento**. Usted decide con **E** (aceptar) o **clic derecho** (mantener el precio); a veces paga igual y a veces se va.
  - **Turista** (sombrero de paja): paga más, deja buena propina y le gusta el filete.
  - **Restaurantero** (gorro de chef): pide **2 o 3 pescados** y recupera paciencia con cada entrega.
  - **Cliente exigente** (gorra negra): solo acepta pescado **fresco**.
- **2 zonas**:
  - **Barrio La Esperanza**: desde el inicio, con un permiso de $2 al día.
  - **Plaza de mercado**: un pasillo con puestos de frutas y verduras y una bodega mayorista. Tiene más gente, regateo, restauranteros, turistas y más demanda de bagre. Se desbloquea con **reputación 3.5 y $80 de permiso**, y cuesta $5 al día.
- **Calendario**: lunes a domingo. El **viernes** se vende mucho más pescado y el fin de semana la plaza se llena.
- **Clima**: soleado, nublado o lluvia, con pronóstico para mañana.
  - **Soleado**: el pescado se daña y el hielo se derrite más rápido.
  - **Lluvia**: se ven las gotas, hay neblina y sale menos gente.
- **El sol se mueve** durante la jornada: sale por el este y baja hacia el oeste.
- **Eventos**:
  - **Oferta** o **escasez** de una especie en el mayorista, que se anuncian el día anterior.
  - **Inspector sanitario**: multa si hay pescado dañado y felicita si todo está bien.
  - **Ladrón**: roba un pescado y huye. Alcáncelo, mírelo y pulse **E** para recuperarlo.
  - **Bus de turistas**: llega a la plaza.
- **Caneca de basura** (verde, junto a la carretilla): para botar el pescado dañado.
- **La carretilla se guarda entre días**: el pescado que sobra sigue ahí al día siguiente, aunque se cambie de zona.
- **Resumen del día renovado**: a la izquierda los resultados del día y a la derecha **"Planear mañana"** con el día, el clima, las noticias del mayorista y **dónde trabajar** (incluye comprar el permiso de la plaza).
- **Simulador de economía** y **hoja de balance**: `docs/balance/BALANCE.md` y `docs/balance/SIMULACION.md`.

## Qué NO se hizo (a propósito)
- Guardar la partida en disco y mejoras de herramientas: quedan para la Fase 4.
- Más zonas (Girón, Floridablanca y Noruega): los datos ya están preparados para agregarlas.
- Arte, sonido y animaciones definitivos.

## Qué verificó Claude
| Verificado | Cómo |
|---|---|
| ✅ 423 pruebas automáticas (69 nuevas en esta fase): tipos de cliente, regateo, pedidos múltiples, clientes exigentes, zonas y permisos, calendario, clima, sol, noticias, inspector, ladrón, bus, caneca, carretilla entre días y la plaza | `tests/test_runner.tscn` |
| ✅ El robot jugó 4 días seguidos en el barrio y 4 en la plaza en la escena real, con eventos al azar (le robaron un pescado y hubo regateos, lluvia y sol), sin errores | `tests/bot_day.tscn` |
| ✅ El cambio real de escena del barrio a la plaza conserva el día, el dinero y el pescado | Prueba de humo |
| ✅ El simulador coincide con el robot: un jugador rápido gana unos $34 al día en el barrio y unos $44 en la plaza | `tools/economy_report.tscn` |
| ✅ Barrio, plaza, lluvia, menús y resumen se ven correctamente | Capturas por software |
| ❌ **No verificado**: si los tipos de cliente se distinguen y se sienten distintos al jugar, y si la dificultad de la plaza es justa | Eso lo dicen ustedes |

## Lista de pruebas (marque ✅ o ❌)

```
CLIENTES
1.  [ ] Distingo los tipos de cliente por su sombrero y por su globo (dice el tipo)
2.  [ ] Un REGATEADOR pide descuento: con E acepto y con clic derecho mantengo mi precio
3.  [ ] Un RESTAURANTERO pide "2 × ..." y debo entregarle los dos pescados
4.  [ ] Un cliente EXIGENTE no acepta pescado que no esté fresco
5.  [ ] Llegan turistas (en la plaza, a veces en bus)

CLIMA Y CALENDARIO
6.  [ ] Arriba a la derecha veo el día de la semana, la zona y el clima
7.  [ ] Algún día llueve: se ven gotas, el cielo está gris y llega menos gente
8.  [ ] El sol se mueve durante el día (las sombras cambian)
9.  [ ] El viernes llega más gente

EVENTOS
10. [ ] Aparece el inspector sanitario y me felicita o me multa
11. [ ] Aparece un ladrón: lo alcanzo, lo miro, pulso E y recupero el pescado
12. [ ] Boto pescado dañado en la caneca verde
13. [ ] El mayorista muestra OFERTA o ESCASEZ algún día

ZONAS Y DÍAS
14. [ ] Al final del día veo "Planear mañana" con el pronóstico
15. [ ] Con reputación 3.5 y $80 compro el permiso de la plaza
16. [ ] Al día siguiente aparezco en la plaza de mercado
17. [ ] El pescado que sobró sigue en la carretilla al día siguiente
```

## Preguntas para el equipo
1. ¿Se notan y se sienten distintos los 5 tipos de cliente? ¿Cuál es el más divertido y cuál el más molesto?
2. Regatear (aceptar o no el descuento), ¿es interesante o fastidioso?
3. ¿La plaza se siente mejor que el barrio? ¿Llegaron a desbloquearla? ¿En qué día?
4. ¿Los eventos (inspector, ladrón, bus) aparecen muy seguido, bien o muy poco?
5. ¿Cuánto dinero tenían al final del día 5?

## Consejo para la plaza
En la plaza la gente regatea más y el precio de referencia es un poco más bajo. **Baje un poco los precios en la pizarra** o muchos dirán "¡Uy, qué caro!".

## Siguiente fase propuesta: Fase 4, progresión y herramientas
Tienda de mejoras (cuchillos, escamadores, balanzas, neveras), triciclo y puesto fijo en la plaza, con los precios de la hoja de balance. También **guardar y cargar la partida**.
