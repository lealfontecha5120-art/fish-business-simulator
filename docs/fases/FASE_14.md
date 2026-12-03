# Fase 14: la empresa crece (plan)

> Sigue a la [Fase 13](FASE_13.md), donde está el diseño completo del tycoon (secciones 3.1 a 3.12). Todos los
> números son provisionales hasta medirlos con el robot y el simulador. Rama `fase-14`, que sale de `fase-13`.

## Qué trae
- **Etapas 2 a 4**: la **nave** (bacalao y trucha), la **planta con muelle** (salmón y fletán, camiones de
  supermercados y restaurantes, contratos y túnel de congelado) y el **complejo industrial** (gamba nórdica y
  cangrejo real, jefe de planta, laboratorio de calidad e I+D). Cada una con su lote y su precio a la vista desde la
  finca.
- **Las otras seis líneas** con su máquina (tabla 3.3 de la Fase 13): secadero y saladero del bacalao (y el aceite de
  hígado), ahumadero y huevas de la trucha, fileteadora con rayos X y ahumadora del salmón, sierra del fletán, cocedor
  y peladora de la gamba, y tanques, cocedor y congelado del cangrejo real.
- **Especies nuevas** en `data/species/`: trucha, fletán, gamba nórdica y cangrejo real (el arenque llega en la 13),
  con modelo en gris, ícono y textos.
- **Personal**: el **surtidor** (montacargas) y el **jefe de planta** (empleados ×1,5 y días delegados).
- **Suministro**: la **subasta** del puerto con precios que cambian cada día (además del mayorista).
- **Ventas**: supermercados y restaurantes con precios por producto y temporada; **contratos opcionales** (fallar uno
  solo lo termina); el **restaurante con estrella** (×3, solo filete fresco); el **contrato con supermercado** que
  compra lo que sobra cada noche (al 70 %, con tope).
- **Grados de calidad**: normal, de primera (×2) y ejemplar trofeo (×5), que vienen en el suministro; el control de
  calidad los separa y la bandeja conserva su grado hasta la caja.
- **Subproductos**: harina de pescado, aceite de hígado y piel, en un tanque que se vende solo.
- **La libreta**: 8 especies × 3 grados, más productos y máquinas descubiertas.
- **Marca e I+D**: la marca de la empresa (más camiones y mejor precio) y un árbol chico (frío, empaque y marca, tres
  niveles cada uno). **Sello de calidad** (+10 % al precio, por inspecciones) y la misión **"Ojo de pescador"**.
- **Días delegados**: con el jefe de planta, un día se puede dejar en sus manos (60 % de la ganancia, sin eventos).
- **Velocidad del juego** (×1, ×2 y ×3) en la planta, como opción de accesibilidad.
- **Cámara**: pasarela elevada en la nave y la planta, vista desde arriba e "ir a la línea".
- **Rendimiento**: bandejas y cajas con MultiMesh y menos detalle en las máquinas lejanas; la Prueba de rendimiento
  recorre la planta llena (meta: 60 FPS en el PC mínimo y 40 en la Steam Deck, D-279).
- **Guardado**: grados, roles nuevos, etapas, contratos y la libreta (con migración desde la Fase 13).

## Pasos
| Paso | Qué | Depende de | Tamaño |
|---|---|---|---|
| 0 | Línea base y lo que dejó pendiente la Fase 13 | — | Pequeño |
| 1 | La nave: el lote, la compra, la escena y la cámara de la pasarela | 0 | Grande |
| 2 | Bacalao (secadero, saladero, aceite de hígado) y trucha (ahumadero, huevas); subproductos | 1 | Grande |
| 3 | Surtidor y cámara fría; subasta | 1 | Mediano |
| 4 | La planta con muelle: salmón, fletán, túnel de congelado, supermercados, restaurantes y contratos | 2, 3 | Muy grande |
| 5 | Grados, control de calidad, restaurante con estrella y la libreta | 4 | Grande |
| 6 | El complejo: gamba y cangrejo real, jefe de planta, laboratorio, I+D, marca, sello y días delegados | 5 | Muy grande |
| 7 | Velocidad del juego, vista desde arriba e "ir a la línea"; MultiMesh y medición | 6 | Mediano |
| 8 | Misiones, logros, robot y simulador; números medidos | 7 | Mediano |
| 9 | Cierre: capturas, revisión independiente y documentos | 8 | Mediano |

## Pruebas (resumen; el detalle se escribe al empezar cada paso)
- Cada etapa se compra solo con su precio y su requisito, y abre sus líneas.
- Cada máquina hace su producto con sus estaciones extra; su minijuego solo suma.
- El surtidor mueve cajas y repone; sin él la planta sigue funcionando más despacio.
- Los contratos se cumplen o terminan sin multa; el del supermercado respeta el tope (frescura 50 o más, hasta la
  mitad del cuarto frío, al 70 %).
- Los grados pasan de la bandeja a la caja y pagan ×2 y ×5; el restaurante con estrella solo acepta filete fresco.
- La libreta se llena y se guarda.
- Un día delegado paga el 60 % y no tiene eventos.
- Con la planta llena se cumple la meta de FPS en la medición.
- Una partida de la Fase 13 carga en la 14 sin perder nada.
