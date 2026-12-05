# Medición del sonido (sin oídos)

> Hecho con `tools/audio/medir_audio.py` (ffmpeg ebur128 y numpy) sobre los archivos del juego.

## Música

| Pista | Dura (s) | LUFS del archivo | Ganancia en el juego (dB) | LUFS que se oyen | Pico verdadero con la ganancia (dBTP) | Recortes |
|---|---|---|---|---|---|---|
| ciudad | 39 | −20,9 | 0,9 | −20,0 | −3,2 | 0 |
| colonial | 30 | −19,7 | −0,3 | −20,0 | −5,4 | 0 |
| cumbia | 40 | −20,0 | 0,0 | −20,0 | −4,4 | 0 |
| cumbia_b | 38 | −20,2 | 0,2 | −20,0 | −4,2 | 0 |
| feria | 34 | −20,1 | 0,1 | −20,0 | −4,3 | 0 |
| feria_b | 33 | −20,0 | 0,0 | −20,0 | −4,4 | 0 |
| nordic | 42 | −18,1 | −1,9 | −20,0 | −7,0 | 0 |
| nordic_b | 39 | −18,3 | −1,7 | −20,0 | −6,9 | 0 |
| plaza | 37 | −19,2 | −0,8 | −20,0 | −4,7 | 0 |
| resumen | 23 | −23,1 | 3,1 | −20,0 | −2,8 | 0 |
| semana_santa | 44 | −20,6 | 0,6 | −20,0 | −4,5 | 0 |
| semana_santa_b | 48 | −23,5 | 3,6 | −19,9 | −1,6 | 0 |

De la más baja a la más fuerte: **0,1 LU** (meta: 2 o menos, ±1 LU).

## Ambientes

| Ambiente | Dura (s) | LUFS | Pico verdadero (dBTP) | Recortes | Salto al dar la vuelta (veces el paso normal) | ¿Clic? |
|---|---|---|---|---|---|---|
| city | 58 | −26,5 | −7,8 | 0 | 1,1 | no |
| colonial | 58 | −27,7 | −10,6 | 0 | 1,0 | no |
| harbor | 38 | −24,4 | −6,6 | 0 | 2,5 | no |
| market | 38 | −23,1 | −8,2 | 0 | 1,2 | no |
| plant_belt | 4 | −17,9 | −4,3 | 0 | 1,0 | no |
| rain | 38 | −22,2 | −6,6 | 0 | 0,9 | no |
| shop | 38 | −28,2 | −17,9 | 0 | 1,7 | no |
| street | 73 | −27,1 | −3,8 | 0 | 1,4 | no |

## Efectos

(Los de menos de 0,4 s no tienen sonoridad integrada: la medida necesita al menos una ventana de 400 ms; sale "—".)

| Efecto | Dura (s) | LUFS | Pico verdadero (dBTP) | Recortes |
|---|---|---|---|---|
| angry | 0,34 | — | −9,8 | 0 |
| can_seal | 0,45 | −21,8 | −2,7 | 0 |
| chop | 0,21 | — | −1,0 | 0 |
| chop_2 | 0,35 | — | −2,0 | 0 |
| chop_3 | 0,42 | −13,4 | −0,9 | 0 |
| click | 0,03 | — | −3,1 | 0 |
| click_2 | 0,01 | — | −7,2 | 0 |
| coins | 0,70 | −22,6 | −0,3 | 0 |
| coins_2 | 0,28 | — | −4,7 | 0 |
| day_end | 1,37 | −17,0 | −3,5 | 0 |
| day_start | 0,78 | −20,6 | −4,4 | 0 |
| done | 0,30 | — | −3,1 | 0 |
| done_2 | 0,50 | −15,8 | −3,1 | 0 |
| done_3 | 0,28 | — | −7,3 | 0 |
| done_4 | 0,47 | −16,0 | −6,6 | 0 |
| fanfare | 1,29 | −16,9 | −2,8 | 0 |
| fanfare_2 | 0,92 | −16,4 | −3,7 | 0 |
| fine | 0,20 | — | −3,3 | 0 |
| grab | 0,19 | — | −1,3 | 0 |
| grab_2 | 0,25 | — | −2,5 | 0 |
| gut | 0,26 | — | −4,0 | 0 |
| gut_2 | 0,24 | — | −5,6 | 0 |
| gut_3 | 0,23 | — | −3,9 | 0 |
| gut_4 | 0,26 | — | −4,8 | 0 |
| gut_5 | 0,26 | — | −3,8 | 0 |
| hammer | 0,24 | — | −3,5 | 0 |
| hammer_2 | 0,24 | — | −4,0 | 0 |
| hammer_3 | 0,24 | — | −3,6 | 0 |
| happy | 0,41 | −17,9 | −5,8 | 0 |
| happy_2 | 0,41 | −17,5 | −6,2 | 0 |
| happy_3 | 0,44 | −18,1 | −5,6 | 0 |
| ice | 0,50 | −19,6 | −3,7 | 0 |
| ice_2 | 0,50 | −19,2 | −3,6 | 0 |
| ice_3 | 0,49 | −19,4 | −2,4 | 0 |
| pack | 0,62 | −27,8 | −1,3 | 0 |
| pack_2 | 0,38 | — | −1,2 | 0 |
| pack_3 | 0,19 | — | −2,2 | 0 |
| phone | 0,90 | −20,1 | −7,7 | 0 |
| place | 0,10 | — | −0,8 | 0 |
| place_2 | 0,10 | — | −2,2 | 0 |
| place_3 | 0,10 | — | −1,0 | 0 |
| place_4 | 0,12 | — | −3,5 | 0 |
| register | 0,75 | −14,2 | −3,1 | 0 |
| register_2 | 0,75 | −13,7 | −4,0 | 0 |
| rotate | 0,03 | — | −11,7 | 0 |
| saw | 1,10 | −14,6 | −4,6 | 0 |
| scale | 0,33 | — | −5,0 | 0 |
| scale_2 | 0,35 | — | −5,1 | 0 |
| scale_3 | 0,30 | — | −4,8 | 0 |
| scale_4 | 0,34 | — | −4,2 | 0 |
| scale_5 | 0,32 | — | −3,9 | 0 |
| scrub | 0,30 | — | −4,0 | 0 |
| scrub_2 | 0,30 | — | −2,0 | 0 |
| scrub_3 | 0,30 | — | −4,1 | 0 |
| ship_horn | 2,20 | −11,6 | −2,9 | 0 |
| slap | 0,28 | — | −0,9 | 0 |
| slap_2 | 0,18 | — | −2,5 | 0 |
| slap_3 | 0,22 | — | −1,8 | 0 |
| steam | 1,30 | −16,6 | −2,8 | 0 |
| step | 0,05 | — | −9,5 | 0 |
| step_2 | 0,08 | — | −10,5 | 0 |
| step_3 | 0,08 | — | −9,3 | 0 |
| whistle | 0,49 | −10,3 | −5,7 | 0 |
| whoosh | 0,31 | — | −2,0 | 0 |

## Resumen

- Recortes en todos los archivos: **0** (meta: 0).
- Música, de la más baja a la más fuerte: **0,1 LU** (meta: 2 o menos).
- Música que con su ganancia pasa de −1 dBTP: **0**.
- Ambientes con clic al dar la vuelta (salto de más de 3,0 veces el paso normal y más grande que los golpes de la misma pista): **0** (meta: 0).
- La música no da la vuelta en seco: pasa a la otra pieza del día, o a sí misma, con un fundido cruzado de 2 s (`autoload/audio.gd`).
