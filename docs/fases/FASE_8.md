# Fase 8: expansión — empleados, domicilios, nuevas zonas y Noruega

**Estado**: entregada. El equipo debe probarla.
**Rama**: `fase-8`
**Versión de Godot**: 4.7.2 (la misma)

## Qué se hizo
- **Tres zonas nuevas** para vender con la carretilla (se compran en el resumen del día):
  - **Girón (centro histórico)**: casas coloniales blancas con techos de teja, catedral y parque. Muchos turistas, sobre todo el fin de semana, y les encanta el bocachico. Pide reputación 4.0 y $250.
  - **Floridablanca (sector comercial)**: edificios modernos y un centro comercial. Mucha gente que paga más, pero es exigente. Pide reputación 4.5 y $600.
  - **Noruega: puerto de Bergvik** (ficticio, el final del juego):
    - Escenario: casas de madera de colores, muelle, botes, montañas nevadas y una lonja de pescado.
    - Se venden **salmón, bacalao y caballa**.
    - Por el frío, el pescado **dura más**, y todo vale más.
    - Pide reputación 4.8 y $3.000.
  - **Cada región tiene sus especies**: el mayorista, la pizarra, los precios y los clientes solo usan las de la zona.
    - Al viajar entre Colombia y Noruega, el pescado de la carretilla se le vende al mayorista a mitad de precio.
- **El mapa (Tab)** muestra cada zona en color si ya tiene el permiso, o en gris con lo que pide.
- **Empleados** (en el tablero de su pescadería, botón **"Empleados"**):
  - **Ayudante de mostrador** ($14 por día y $30 al contratarlo, reputación 3.5):
    - Atiende **solo** a los clientes de la fila con el pescado de las vitrinas y neveras.
    - Es más lento que usted y no le quita el cliente que usted ya está preparando.
    - Los regateos los sigue decidiendo usted.
  - **Domiciliario con moto** ($10 por día y $120 al contratarlo, reputación 4.0): habilita los domicilios.
  - Solo trabajan y cobran los días que abre la pescadería.
- **Domicilios y pedidos de restaurantes**:
  - Con el domiciliario contratado, durante el día **llegan pedidos por teléfono**. Aparecen en la **canasta naranja** debajo del tablero, con el tiempo que queda.
  - Se prepara el pescado en la tabla y se deja en la canasta (E). Al completar el pedido, el domiciliario sale y **se cobra el pescado más $2,50 del envío**.
  - Desde reputación 4 llegan **pedidos de restaurantes**: 3 a 5 pescados, pagan un 15 % más y dan más tiempo.
  - Si un pedido no se completa a tiempo, se cancela y baja un poco la reputación.
- **Higiene e inspección sanitaria del local**:
  - Escamar y eviscerar en el local a veces deja **manchas de escamas y sangre** en el piso.
    - Se limpian **manteniendo clic**, como en la renovación.
    - Si no se limpian, siguen ahí al día siguiente.
  - Algunos días llega el **inspector sanitario**: entra caminando, revisa las manchas y el pescado dañado, y se va.
    - Si **aprueba**, sube la reputación.
    - Si **reprueba**, cobra una multa de $30 y baja la reputación.
- **Misiones y logros** (Esc → **"Misiones y logros"**):
  - **16 misiones** con premio en dinero que guían la partida: de "Venda 20 pescados" a "Venda 50 kg en Noruega". La próxima misión aparece en el resumen del día.
  - **13 logros** que se guardan en la computadora aunque empiece otra partida. Ya tienen su nombre para Steam: se conectan en la Fase 9.
- **"Cómo jugar"** tiene 3 secciones nuevas: empleados y domicilios, zonas, y misiones y logros.
- **Error importante corregido**: la tabla de cortar solo preparaba pescado para el cliente de la caja. Ahora prepara para **cualquier pedido abierto**: toda la fila y los domicilios, empezando por el de la caja.
- **Prueba rápida (F6)**: ahora también da reputación 4.5 para poder probar lo avanzado.
- **Otros arreglos**:
  - El resumen del día muestra los premios de las misiones, los domicilios, los sueldos y la inspección.
  - La lista de zonas del resumen se puede desplazar.
  - El local renovado se llama "Pescadería de La Esperanza".

## Qué NO se hizo (a propósito)
- **Abrir una pescadería en Noruega** u otras zonas: por ahora, en las zonas nuevas se vende con la carretilla.
- **Integración con Steam** (logros reales, nube): Fase 9.
- **Arte definitivo, sonido y música**: Fase 9.

## Qué verificó Claude
| Verificado | Cómo |
|---|---|
| ✅ 1.279 pruebas automáticas (297 nuevas): <ul><li>Zonas y regiones: especies por región, el frío de Noruega, venta del pescado al viajar, escenas, mayorista y clientes de cada zona, mapa.</li><li>Empleados: requisitos, contratar, despedir, sueldo, el ayudante atiende solo, no le quita el cliente al jugador, devuelve el pescado.</li><li>Domicilios: pedidos, canasta, precio máximo, restaurantes, cancelación y la tabla que prepara domicilios.</li><li>Higiene: manchas, limpieza, inspección aprobada y reprobada, el inspector caminando, manchas guardadas.</li><li>Misiones y logros: avance, premios una sola vez, guardado, la prueba rápida no desbloquea logros, la página de la pausa.</li></ul> | `tests/test_runner.tscn` |
| ✅ Robot jugando días completos en Girón, Noruega y la pescadería con empleados. Corrigió 3 cosas: <ul><li>Noruega dejaba demasiado ($700–1.000 por día).</li><li>Había demasiadas manchas y demasiados domicilios para una persona.</li><li>La tabla no preparaba domicilios.</li></ul> | `tests/bot_day.tscn` |
| ✅ Simulador de economía con las 5 zonas, para un jugador normal con reputación 3. Ganancia por día: barrio $24, plaza $29, Girón $30, Floridablanca $44, Noruega $98 | `docs/balance/SIMULACION.md` |
| ✅ Capturas revisadas. Se corrigieron: <ul><li>Pisos de las zonas nuevas casi blancos.</li><li>Texto de Noruega que se salía del mapa.</li><li>Ganancia del resumen que no cuadraba (faltaban los premios).</li><li>El domiciliario tapaba el tablero.</li></ul> | Capturas por software |
| ❌ **No verificado**: si atender con empleados y domicilios **es divertido** o se vuelve demasiado, y los FPS en sus PC | Eso lo dicen ustedes |

## Cómo probarlo rápido
Use **F6** (prueba rápida). Desde esta fase da **$5.000 y reputación 4.5** de prueba, y no guarda su partida.
- **Zonas nuevas**: abra `world/zones/giron.tscn`, `floridablanca.tscn` o `noruega.tscn` y pulse **F6**.
- **Empleados, domicilios e inspección**:
  1. Abra `world/renovation/local_plaza.tscn` y pulse **F6**.
  2. Con **B** ponga nevera, vitrina, mesa de acero, caja y lavaplatos. Salga con **B**.
  3. **Esc** → terminar el día → **"Abrir"** → dormir.
  4. En el tablero (**"Lista de tareas"**) pulse **"Empleados"** y contrate al ayudante y al domiciliario.
- **Misiones y logros**: **Esc** → "Misiones y logros".

## Lista de pruebas (marque ✅ o ❌)

```
ZONAS NUEVAS
1.  [ ] Girón se ve colonial (casas blancas, techos de teja, catedral); hay turistas
2.  [ ] Floridablanca se ve moderna (edificios, centro comercial)
3.  [ ] Noruega se ve como un puerto (casas de colores, agua, botes, montañas)
4.  [ ] En Noruega el mayorista vende salmón, bacalao y caballa (y no las de Colombia)
5.  [ ] En el mapa (Tab) las zonas sin permiso salen grises con lo que piden
6.  [ ] En el resumen del día puedo comprar el permiso de una zona nueva

EMPLEADOS (en su pescadería abierta)
7.  [ ] En el tablero aparece el botón "Empleados"
8.  [ ] Contrato al ayudante; aparece junto a la mesa de preparación
9.  [ ] El ayudante atiende solo a los clientes (dice qué está preparando)
10. [ ] Si yo estoy preparando el pedido de la caja, el ayudante atiende al siguiente
11. [ ] En el resumen salen los sueldos y cuántos pescados entregó el ayudante

DOMICILIOS
12. [ ] Contrato al domiciliario; aparece la canasta naranja debajo del tablero
13. [ ] Llegan pedidos por teléfono (aviso arriba) y salen en la canasta con su tiempo
14. [ ] Preparo el pescado en la tabla (aunque no haya clientes) y lo dejo en la canasta
15. [ ] Al completar el pedido me pagan y el domiciliario sale a repartir
16. [ ] Con reputación 4 llegan pedidos de restaurante (varios pescados)

HIGIENE E INSPECCIÓN
17. [ ] Al escamar a veces quedan manchas en el piso; se limpian manteniendo clic
18. [ ] Llega el inspector, revisa y me dice el puntaje (aprobado o multa)

MISIONES Y LOGROS
19. [ ] Esc → "Misiones y logros" muestra el avance de cada misión
20. [ ] Al cumplir una misión me avisan y me pagan el premio
21. [ ] Los logros siguen desbloqueados aunque empiece una partida nueva
```

## Preguntas para el equipo
1. ¿El ayudante y los domicilios hacen la pescadería más divertida, o hay demasiadas cosas a la vez?
2. ¿Las zonas nuevas se sienten distintas entre sí? ¿Noruega se siente como un premio del final?
3. ¿Las misiones ayudan a saber qué hacer? ¿Los premios son justos?
4. **Pendiente desde la Fase 1**: ¿cuántos FPS les da en sus PC (tecla **F3**) en Baja, Media y Alta?

## Siguiente fase propuesta: Fase 9, pulido y lanzamiento
- **Arte definitivo** con packs CC0 que elija el equipo: personajes, pescados, muebles y zonas.
- **Sonido y música**: ambiente de calle y de puerto, cuchillo, caja registradora, clientes.
- **Steam**: integración (logros reales, guardado en la nube), página de la tienda y demo para el Next Fest.
- **Rendimiento** en el PC mínimo (GTX 1050) y exportar para Windows.
- **Accesibilidad**: tamaño de texto, daltonismo, cambiar teclas.
- **Revisión completa del inglés**.
