# Registros de los jugadores sintéticos (SIMULADOS)

> Todo lo de esta carpeta lo jugaron **robots con perfiles** (`tests/perfiles.gd`) en las escenas de verdad. No son
> personas. Sirven para comparar antes y después de cada arreglo, no para saber qué sentiría un jugador.

## Qué hay
- `primera_hora/`: la primera hora de cada perfil (`tests/bot_primera_hora.tscn`).
- `<perfil>_acto1.md`: el registro del perfil en el primer acto (120 días con `tests/bot_campaign.tscn`; el
  completista se detiene al llegar a Noruega). `<perfil>_acto1_robot.md`: el informe de siempre del robot (etapas,
  día por día, clientes atendidos y perdidos, reputación y plata).
- `<perfil>_acto2.md` y `<perfil>_acto2_robot.md`: lo mismo en la finca (`tests/bot_tycoon.tscn`, 90 días; 100 el
  completista). Desde la Fase 17 el robot del segundo acto los reescribe cada noche, así que una corrida cortada deja
  lo jugado hasta ahí.

## Cómo leer los registros del primer acto
- Se hicieron con el registro de antes de un arreglo de la Fase 17: el número de "Tramos de más de 20 minutos sin algo
  nuevo" del encabezado y su lista repiten el tramo abierto de cada noche. **Los números buenos** se recuentan desde la
  lista de "Novedades" de cada registro y están abajo (y en `docs/beta/notas/perfiles.md`).
- **Qué cuenta como "algo nuevo"**: el registro cuenta las misiones, los logros, las herramientas, las zonas y, en la
  finca, las etapas, las líneas y la libreta. El informe del robot cuenta además el primer día de cada evento, cada
  temporada que empieza (también las que se repiten, como cada Quincena) y cada mueble o empleado nuevo. Por eso los
  tramos del robot son más cortos. La Fase 19 elige uno para su meta (lo razonable: lo del registro más la primera vez
  de cada evento, temporada y tipo de cliente, sin contar las repeticiones).

| Perfil | Jugado | Novedades del registro | Tramos de más de 20 min (recontados) | El más largo (registro) | El más largo (robot) | Atascos vendiendo |
|---|---|---|---|---|---|---|
| Novata casual | 22:59 (día 120) | 12 | 6 | 400 min | 183 min | 40 |
| Jugador de simuladores | 20:13 (día 120) | 46 | 9 | 598 min | 161 min | 39 |
| Impaciente | 20:22 (día 120) | 19 | 8 | 673 min | 183 min | 40 |
| Solo mando | 21:29 (día 120) | 24 | 6 | 788 min | 183 min | 5 |
| Steam Deck | 21:47 (día 120) | 24 | 8 | 841 min | 183 min | 6 |
| Completista | 13:47 (día 77) | 64 | 12 | 97 min | 75 min | 1 |

"Atascos vendiendo": más de 2 minutos sin vender, comprar ni avanzar mientras atiende (sin contar la obra, la casa ni
los menús). Muchos de la novata, el de simuladores y el impaciente son días sin clientes (reputación en 0) o sin plata
para comprar pescado: ver `docs/beta/PROBLEMAS.md`.
