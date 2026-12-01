# Fase 6: mapa de la ciudad y modo construir (estilo Los Sims 4)

**Estado**: entregada. El equipo debe probarla.
**Rama**: `fase-6`
**Versión de Godot**: 4.7.2 (la misma)

## Qué se hizo
- **Mapa de la ciudad** (tecla **Tab** en cualquier momento, o el botón "Ver mapa de la ciudad" en el resumen del día):
  - Barrios dibujados, río y calles.
  - Zonas futuras bloqueadas: Girón, Floridablanca y Noruega.
  - **Lotes numerados**. Al elegir uno se ve su **ficha**: zona, estado (en venta / suyo / vendido; abandonado o listo), tamaño en m², precio, valor, clientes estimados por hora, requisitos y si su pescadería está lista. Tiene el botón **Comprar**.
- **Segundo local: "Local en la plaza de mercado"**. Está **listo para amoblar** (no hay que renovarlo) y es más caro: $1.100. Pide el permiso de la plaza y reputación 3.5.
- **Modo construir** (tecla **B** dentro de un local propio ya renovado o listo):
  - **Cámara aérea**: WASD la mueve, Q/E la giran y la rueda acerca o aleja. El **techo se oculta** y el **reloj del día se detiene** mientras construye.
  - **Rejilla** de 0.5 m. **Vista previa** en verde si el mueble cabe y en rojo si no cabe (fuera del local, sobre otro mueble o tapando la puerta).
  - **Catálogo con 8 categorías y 23 artículos**:
    - **Refrigeración**: nevera vertical, congelador y cámara fría.
    - **Exhibición**: mesa con hielo y vitrinas refrigeradas.
    - **Preparación**: mesa de acero, tabla profesional y lavaplatos.
    - **Caja**: caja registradora y mostrador.
    - **Decoración**: planta, banca, lámpara y acuario.
    - **Letreros**: letrero "Pescadería" y pizarra.
    - **Paredes y puertas**.
    - **Pisos**: blanco, azul, terracota y epóxico; cambian todo el piso del local.
  - **Clic** coloca (y se puede seguir poniendo el mismo mueble), **R** rota, **clic derecho** cancela, **clic sobre un mueble** lo mueve gratis y **X** lo vende (devuelve el 80 %).
  - **Lista "Para abrir la pescadería"**: nevera, vitrina, mesa de preparación, caja y lavaplatos. Muestra también el **atractivo** (puntos de decoración). El local de La Esperanza ya trae lavaplatos.
- En el resumen del día, un local terminado tiene la opción **"Amoblar"** para ir a trabajar en él.
- **Todo se guarda**: los muebles (posición y rotación) y el piso de cada local.
- Mejora general: abrir un menú encima de otro (por ejemplo, el mapa sobre el resumen) ya no quita la pausa al cerrarlo.

## Qué NO se hizo (a propósito)
- **Abrir la pescadería a los clientes**: Fase 7 (los muebles ya cuentan para eso).
- Lotes vacíos para construir desde cero y las otras zonas: más adelante.

## Qué verificó Claude
| Verificado | Cómo |
|---|---|
| ✅ 842 pruebas automáticas (65 nuevas): catálogo, lista para abrir, compra de un local listo, rejilla, colocar y cobrar, no se superponen ni tapan la puerta ni se salen, rotar, cancelar, mover sin cobrar, vender al 80 %, pisos, guardar y cargar muebles y piso, techo oculto, mapa y compra desde el mapa, mapa sobre el resumen | `tests/test_runner.tscn` |
| ✅ Las capturas mostraron dos problemas que ya están corregidos: la cámara aérea veía el techo, y las baldosas cambiadas no tomaban el color del piso nuevo | Capturas por software |
| ❌ **No verificado**: si construir **se siente cómodo** con ratón y teclado reales, y si los precios son justos | Eso lo dicen ustedes |

## Cómo probarlo rápido
En Godot, abran `world/renovation/local_plaza.tscn` y pulsen **F6**. Es el local listo, que se abre ya comprado. Pulsen **B** para construir. Si no les alcanza el dinero, pueden probar el mapa con **Tab** desde cualquier escena.

## Lista de pruebas (marque ✅ o ❌)

```
MAPA
1.  [ ] Con Tab se abre el mapa de la ciudad; veo los barrios y los lotes numerados
2.  [ ] Al elegir un lote veo su ficha (precio, tamaño, clientes estimados, requisitos)
3.  [ ] Puedo comprar un local desde el mapa (si cumplo los requisitos)

MODO CONSTRUIR (en un local suyo, ya renovado o listo)
4.  [ ] Con B entro: vista desde arriba, sin techo, con rejilla
5.  [ ] Elijo una categoría y un mueble; la vista previa sigue al ratón (verde o rojo)
6.  [ ] Clic lo coloca y me cobra; R lo rota; clic derecho cancela
7.  [ ] Clic sobre un mueble ya puesto lo levanta para moverlo
8.  [ ] X vende el mueble (me devuelve el 80 %)
9.  [ ] Cambio el piso de todo el local
10. [ ] La lista de la derecha marca ✓ al poner nevera, vitrina, mesa, caja y lavaplatos
11. [ ] Con B salgo y puedo caminar entre mis muebles
12. [ ] Al dormir y volver, los muebles siguen donde los dejé
```

## Preguntas para el equipo
1. ¿Construir se siente cómodo? ¿Qué cambiarían de la cámara o de los controles?
2. ¿Los precios de los muebles son justos?
3. ¿Qué muebles o decoraciones les gustaría agregar?

## Siguiente fase propuesta: Fase 7, la pescadería funcionando y la casa
Abrir la pescadería a los clientes: entran, miran las vitrinas, piden en el mostrador y pagan en la caja. Las inspecciones evalúan la distribución. Además: comprar una **casa**, necesidades simples (energía y ánimo), **tutorial** y arte definitivo de la primera zona. Con eso el juego completo de la carretilla a la casa (unas 10 horas) se puede jugar de principio a fin, y se podría pensar en una **demo para Steam**.
