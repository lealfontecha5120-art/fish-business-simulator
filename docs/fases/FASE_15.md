# Fase 15: la mayor empresa de pescado de Noruega (plan)

> Sigue a la [Fase 14](FASE_14.md). El diseño completo está en la [Fase 13](FASE_13.md) (secciones 3.1 a 3.12).
> Todos los números son provisionales hasta medirlos con el robot y el simulador. Rama `fase-15`, que sale de
> `fase-14`.

## Qué trae
- **Flota y acuicultura** (etapa 5): barcos propios y jaulas de salmón en el fiordo, para depender menos del
  mayorista y la subasta. **Cuotas blandas** solo para los barcos: lo que pasa de la cuota se compra en la subasta.
- **Exportadora** (etapa 6): barcos a otros mercados; Japón paga más por el salmón de calidad sushi.
- **Eventos con fecha**: el skrei (existe), la temporada de la gamba y la del cangrejo real, el **sol de medianoche**
  (días largos, más camiones) y la **noche polar** (auroras, menos luz, más demanda de ahumados).
- **El final**: "La mayor empresa de pescado de Noruega", con una escena de cierre y el **modo infinito** (se sigue
  jugando con todo).
- **Vender la empresa (socios)**: se abre con el complejo; al vender se vuelve a empezar **desde la finca** con
  socios que suben las ganancias (+2 % cada uno). Fórmula fijada con el robot (D-274). Un logro da socios extra la
  primera vez.
- **El robot juega el tycoon completo** y una **segunda partida después de vender la empresa**.
- **Clasificaciones de Steam** opcionales ("mayor ganancia en un día"), si hay App ID; no cambian el juego.
- **Arte y sonido finales** de la planta: máquinas, banda, bandejas, cajas, galpón, nave, muelle, barcos, jaulas,
  cabaña y fiordo con nieve y aurora; animaciones (rodillos, tapas, sierra, vapor y humo) y sonidos (motor de banda,
  enlatadora, sierra, vapor, montacargas, camión y gaviotas), solo con licencias CC0, CC-BY u OFL.
- **Medición en el PC** del dueño y en la Steam Deck.
- **Guardado**: socios, flota, jaulas y la partida nueva después de vender (con migración desde la Fase 14).

## Pasos
| Paso | Qué | Depende de | Tamaño |
|---|---|---|---|
| 0 | Línea base y lo que dejó pendiente la Fase 14 | — | Pequeño |
| 1 | Flota y acuicultura con cuotas blandas | 0 | Grande |
| 2 | Exportadora | 1 | Mediano |
| 3 | Eventos con fecha | 0 | Mediano |
| 4 | El final, la escena de cierre y el modo infinito | 2 | Mediano |
| 5 | Socios: vender la empresa y volver a la finca; la segunda partida del robot | 4 | Grande |
| 6 | Clasificaciones opcionales | 4 | Pequeño |
| 7 | Arte y sonido finales; medición en el PC y en la Steam Deck | 4 | Muy grande |
| 8 | Cierre: capturas, revisión independiente y documentos | 7 | Mediano |

## Pruebas (resumen)
- Los barcos y las jaulas traen pescado; pasar la cuota nunca deja la planta sin suministro.
- La exportadora vende con su precio y su mercado.
- Cada evento con fecha cae en su día y cambia lo que dice.
- El final se ve una sola vez y después se sigue jugando.
- Vender la empresa da los socios de la fórmula y deja una partida nueva desde la finca sin perder logros, récords
  ni la libreta; el robot juega esa segunda partida y la mide.
- Una partida de la Fase 14 carga en la 15 sin perder nada.
