# Fase 4: progresión, herramientas y partida guardada

**Estado**: entregada. El equipo debe probarla.
**Rama**: `fase-4`
**Versión de Godot**: 4.7.2 (la misma)

## Qué se hizo
- **Ferretería** en el barrio (cruzando la calle, a la derecha del inicio) y en la plaza (puesto naranja). Tiene 6 líneas de mejoras con 2 o 3 niveles cada una:
  - **Cuchillo**: eviscera, corta postas y filetea hasta 2.4× más rápido.
  - **Escamador**: escama hasta 2.8× más rápido.
  - **Balanza**: los clientes confían más y aceptan precios un poco más altos; también empaca más rápido.
  - **Conservación**: nevera portátil y vitrina refrigerada; el hielo dura mucho más.
  - **Uniforme**: más paciencia de los clientes, más propinas y el inspector lo aprecia.
  - **Vehículo**: carretilla (12) → **triciclo con toldo** (20 pescados, sombra) → **puesto fijo en la plaza** (30 pescados y más clientes; solo en la plaza). El modelo cambia al comprarlo.
- **La ñapa** (idea del equipo): cuando un cliente regatea, la tecla **R** le da una ñapa de limones y cilantro con solo **5 % de descuento** en vez de 15 %. El cliente siempre acepta, se va feliz y la reputación sube más. Los limones se compran al mayorista (10 por $1).
- **Guardar la partida**: se guarda **automáticamente cada noche** al pulsar "Dormir". En el menú principal aparecen **Continuar (día N)** y **Nueva partida**, que pide confirmación antes de borrar.
- **Próxima meta** en el resumen del día (por ejemplo, "Cuchillo de cocina ($30) en la ferretería").
- **Simulador con mejoras**: la partida simulada compra herramientas y muestra el ritmo de progreso (`docs/balance/SIMULACION.md`).

## Importante: cómo funciona el guardado
- Se guarda al **dormir**, es decir, al pasar al día siguiente.
- Si sale a mitad del día, **se pierde lo de ese día** y al continuar empieza de nuevo esa mañana. El botón de la pausa lo avisa.
- El archivo queda en Windows en: `%APPDATA%\Godot\app_userdata\Fish Business Simulator\partida.json`.

## Qué NO se hizo (a propósito)
- Comprar y renovar un local (Fase 5) y construir (Fase 6).
- Varias ranuras de guardado: por ahora hay una sola partida.

## Qué verificó Claude
| Verificado | Cómo |
|---|---|
| ✅ 554 pruebas automáticas (54 nuevas): datos de herramientas, compras y requisitos, efectos (velocidad, capacidad, paciencia, precios), triciclo y puesto, ñapa, guardar, cargar, partida dañada, menú principal y autoguardado | `tests/test_runner.tscn` |
| ✅ El ejecutor de pruebas ahora cuenta como fallo una suite que no compila | `tests/test_runner.gd` |
| ✅ El robot jugó 5 días comprando mejoras y dando ñapas en la escena real, sin errores. Su ganancia diaria subió de $16 a unos $45 | `tests/bot_day.tscn` |
| ✅ El simulador muestra que con mejoras se gana claramente más al final | Prueba automática y `SIMULACION.md` |
| ✅ La ferretería, el menú de mejoras, el triciclo y el puesto fijo se ven correctamente | Capturas por software |
| ❌ **No verificado**: si las mejoras **se sienten** al jugar y si los precios son justos para una persona | Eso lo dicen ustedes |

## Lista de pruebas (marque ✅ o ❌)

```
GUARDAR
1.  [ ] En el menú principal elijo "Nueva partida" y empiezo
2.  [ ] Termino el día 1 y pulso "Dormir"; luego Esc → "Salir del juego"
3.  [ ] Abro el juego otra vez: aparece "Continuar (día 2)" y al pulsarlo sigo con mi dinero y mi pescado
4.  [ ] "Nueva partida" pregunta si quiero borrar la partida guardada

FERRETERÍA Y MEJORAS
5.  [ ] Encuentro la ferretería (barrio: cruzando la calle; plaza: puesto naranja) y con E veo las mejoras
6.  [ ] Compro el cuchillo de cocina ($30) y noto que corto más rápido en la tabla
7.  [ ] Compro el escamador de cepillo y noto que escamo más rápido
8.  [ ] Compro el triciclo: cambia el modelo y caben 20 pescados
9.  [ ] Las mejoras que piden reputación o permiso dicen qué falta

ÑAPA
10. [ ] Compro limones al mayorista
11. [ ] Cuando un cliente regatea, con R le doy la ñapa y se va feliz
12. [ ] Sin limones, el mensaje me avisa que debo comprarlos

RESUMEN
13. [ ] Al final del día aparece "Próxima meta"
```

## Preguntas para el equipo
1. ¿Se **siente** la diferencia al comprar el cuchillo y el escamador?
2. ¿Los precios de la ferretería son justos, caros o baratos?
3. ¿Qué mejora compraron primero y por qué?
4. ¿La ñapa quedó como la imaginaban?
5. ¿Qué día compraron el triciclo?

## Siguiente fase propuesta: Fase 5, renovación y limpieza (estilo House Flipper)
Un local abandonado que se compra barato y se arregla: suciedad visible que se limpia, reparaciones con minijuegos cortos, pintura, lista de tareas con avance y foto de antes y después.
