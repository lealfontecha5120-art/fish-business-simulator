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

### Ronda 2: los dos perfiles con D-416, D-418, D-419 y D-430 (códigos bc07b58 y 6d09574)
- **La novata, primer acto** (`novata_acto1_ronda2.md`): pescadería abierta el **día 29** (antes 39), casa el 45;
  termina las misiones el día 82 a las **15:35** horas (antes 17:07 el día 90). Los tramos de 73 y 50 minutos de los
  días 19 a 39 desaparecieron; quedan cinco de más de 30 minutos, todos al final: **34** (días 42 a 45), **57** (45 a
  50), **67** (52 a 58), **47** (66 a 70) y **99** minutos (73 a 82, esperando los 2.100 clientes).
- **El jugador de simuladores, primer acto** (`simuladores_acto1_ronda1.md`, código 576cdb7, sin D-416 ni D-418):
  **9:52** horas (día 59); tramos de **46** (días 36 a 40), **49** (44 a 49) y **49** minutos (54 a 59).
- **El jugador de simuladores, segundo acto** (`simuladores_acto2_ronda2.md`): el final ("La mayor empresa de
  Noruega") a las **8:59** horas (antes 12:13), día 110. Con el primer acto, **18:51 horas**: la meta de menos de 20
  horas se cumple. Antes del final, un solo tramo de más de 30 minutos (31, entre 11.500 y 13.500 cajas).
- **La novata, segundo acto** (`novata_acto2_ronda2.md`): llega al final a las **9:57** horas (en la ronda 1 no llegaba
  en 19:45). Antes del final, cuatro tramos de 31 a 35 minutos (entre 7.000 y 8.500, 11.500 y 13.500 y 13.500 y 18.500
  cajas); después del final (el modo infinito), de 32 a 49.
- De aquí sale **D-431**: once metas chicas al final del primer acto, puestas con la tabla de pescados, kilos y clientes
  de la novata y la curva de clientes del jugador de simuladores, y cinco de cajas en el segundo.

### Ronda 1: la novata en el primer acto con D-414 (código 576cdb7)
Permiso de la plaza el **día 9** (antes 36), local el 25, pescadería abierta el **39** (antes nunca, en la Fase 19),
casa el 55. Los tramos de más de 30 minutos sin algo nuevo: **73 min** (días 19 a 25, ahorrando para el local),
**50, 44 y 36 min** (días 27 a 39, ahorrando para los muebles), **46 min** (días 55 a 59), **51 y 41 min** (días 61 a
69), y **96 min** (días 81 a 90, después del puerto de Bergvik, esperando la última misión: 2.100 clientes). Termina
las misiones del primer acto el día 90 a las **17:07** horas de juego con $1.894 (la finca cuesta $2.000: la compraría
el día 91). Mientras amuebla, la plata se queda entre $50 y $200. Registro:
`docs/beta/perfiles/fase24/novata_acto1_ronda1.md`. De ahí salen D-416 y D-418.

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
- **D-416**: la lista "Para abrir la pescadería" del modo construir dice, para cada cosa que falta, desde cuánto se
  consigue ("✗ Exhibición (vitrina) · desde $80,00") y el total ("Faltan cosas (✗): desde $480,00 en total"). El
  tramo más largo de la novata (días 27 a 39) era ahorrar para la vitrina y la mesa de acero ($290) cuando la mesa con
  hielo y la tabla de corte cumplen lo mismo por $140. Los jugadores sintéticos amueblan con lo que dice la lista.
- **D-417** (por el jurado de la Fase 23): vender un local pide una segunda pulsada; la zona de Noruega del primer acto
  ya no dice "Fin del juego".
- **D-418**: tres metas chicas para los días en que se ahorra para el local: 200 kilos, 250 clientes y 300 pescados.
- **D-419**: nueve metas chicas de cajas en el segundo acto (13.500 a 75.000).
- **D-430**: el final del segundo acto más cerca (flota $2,5 M, exportadora $5 M, rutas desde $1,5 M, día final de
  $4 M); `docs/balance/TYCOON.md` generado otra vez.
- **D-431**: once metas chicas al final del primer acto (de 1.000 a 2.800 pescados, 800 a 2.000 kilos y 1.000 a 2.000
  clientes), después de la finca en la lista para que nunca la tapen, y cinco de cajas (7.800 a 61.000).
- El registro de los jugadores sintéticos anota cada 10 minutos los pescados, kilos y clientes acumulados (para poner
  las metas donde falten).
- Pruebas: batería nueva `fase24` (el mueble más barato, lo que falta para abrir, la lista del modo construir, las
  metas nuevas); `fase5` prueba la segunda pulsada de "Vender"; `graficos` comprueba que la lista más larga sigue
  cabiendo a 1280×800 y 1920×1080 con el texto al 100, 120 y 140 %.
