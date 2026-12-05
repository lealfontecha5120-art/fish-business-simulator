# Fase 24: el ritmo de los finales (aspecto 4b)

> Rama `fase-24`, que sale de `fase-23` (D-410). Sigue `docs/PROMPT_FASES_24_A_28.md`. Todo lo medido con
> "jugadores" es **simulado** (robots en las escenas de verdad).

## Resumen para el dueño

**Estado: en curso.**

**Qué tiene que hacer usted ahora**: nada.

## La meta
| # | Aspecto | Meta |
|---|---|---|
| 4b | Ritmo de los finales | La Novata casual y el Jugador de simuladores, en los dos actos completos: ningún tramo de más de 30 minutos sin algo nuevo, tampoco antes del permiso de Noruega ni antes de la exportadora; el final del segundo acto en menos de 20 horas de juego para el Jugador de simuladores |

## Mediciones (simuladas)

### Antes: la novata en el primer acto (detenida en el día 50)
`docs/beta/perfiles/fase24/novata_acto1_antes_hasta_dia50.md` (la candidata de la Fase 23). Primera mejora el día 23 y
permiso de la plaza el día 36 (en la Fase 19, D-340: días 12 y 14); 8 tramos de más de 20 minutos en 9,5 horas, el más
largo de **123 minutos** (de la hora 4:39 a la 6:42, hasta Semana Santa). La plata se queda entre $40 y $130 durante 35
días: pierde plata la mitad de los días (atiende unos 10 clientes al día). **Por qué**: el robot botaba el pescado entero
en el 20 % de los cortes, cosa que en el juego no pasa (D-414). Se detuvo en el día 50 para medir con el modelo
corregido.

## Lo hecho
- **D-414**: el error de corte de los jugadores sintéticos cuesta el tiempo de rehacerlo, no el pescado
  (`tests/bot_day.gd`, `tests/perfiles.gd`).
