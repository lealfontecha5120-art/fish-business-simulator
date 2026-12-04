# Jurado de sensación de juego, ronda 3 (Fase 19, aspecto 3)

**Esta es una revisión simulada, hecha por un agente (Claude) que hace de jurado independiente. No hubo jugadores humanos.**
No ejecuté el juego. Leí el código de la copia `jurado19c_wt`, el diff `cambios_ronda3.diff`, las pruebas de
`tests/fase19_tests.gd` (`_test_feel_act1`, `_test_feel_act2`, `_test_feel_jury`) y la herramienta
`tests/capturar_fase19.gd`. Miré las 40 capturas de `cap19c/es/` y las dos hojas de contacto. Además hice una
simulación pequeña del contador de sonido (60 pasos de física por segundo, 4 s de trabajo) para comparar el código
de la ronda 2 con el de ahora.

Cómo leer la evidencia:
- **[captura]**: lo vi en una imagen.
- **[código]**: lo deduje leyendo el código. No lo vi pasar en el juego.

Límites de las capturas (los mismos de la ronda 2, más uno nuevo):
- La herramienta llama directo a `board.work()` y `station.work()` (`tests/capturar_fase19.gd:85` y `:140`). La mano en
  primera persona **no sale en ninguna captura** y el HUD está escondido (`:73` y `:134`). La mano y el saltito de la
  plata los juzgo solo por el código. La mano que se ve abajo a la derecha en `2_paso_terminado_04/10` es otra vez la de
  una clienta que pasa.
- **Nuevo:** `_seq_hold` llama a `work()` una vez por cuadro dibujado, a 30 FPS fijos. El proyecto usa 60 pasos de
  física por segundo, así que entre dos llamadas hay dos pasos de física y la estación cree que se soltó el clic
  (`plant_station.gd:26-28` y `:90-91`). [código + captura] Por eso en la captura la estación suelta una tanda en
  **cada cuadro**: `5_finca_trabajar_a_mano_01` tiene 3 chispitas, `_04` unas 12 y `_10` unas 30, justo 3 por cuadro.
  En el juego, con el clic sostenido, deberían ser 3 por golpe, unas 3 veces por segundo. La nube de `5_…_10` exagera
  unas diez veces lo que vería el jugador. Es probable que la ronda 2 también viera esta exageración en su N5.

---

## 1. Lo que pidió la ronda 2

| # | Pedido | Estado | Evidencia |
|---|---|---|---|
| 1 | Sumar el intervalo del sonido de trabajo en vez de reasignarlo, y reiniciarlo al cambiar de herramienta o paso. | **Arreglado** (con un hueco pequeño, ver N1) | [código] `world/cutting_board.gd:300` y `world/tycoon/plant_station.gd:96` ahora hacen `timer = max(timer + intervalo, 0)`. Mi simulación de 4 s a 60 pasos por segundo: escamar da 13 golpes con un desfase máximo de 0 ms (antes 12 golpes y 183 ms); escamar con una mejora de 1,25 veces da 0 ms (antes 233 ms); la macheta y el cuchillo quedan a 1 paso de física como mucho (17 ms). `cutting_board.gd:282-287` pone el contador en 0 al cambiar de paso, y `player/fp_hands.gd:75-78` pone la mano en el golpe (`_phase = PI`) al cambiar de herramienta. En escamar → eviscerar y eviscerar o cortar → empacar cambian los dos a la vez. La macheta cae justo en `_phase = PI + k·2π` (`fp_hands.gd:206-210`: abajo en π, sube y vuelve a caer en 3π), así que el golpe suena con la hoja abajo. El hueco es eviscerar → filetear, donde el paso cambia y la herramienta no (N1). |
| 2 | Usar el mismo factor de velocidad para la mano y el sonido en la finca. | **Arreglado** | [código] `fp_hands.gd:83-87`: en una `PlantStation`, la mano usa `clampf(site.manual_multiplier(station_key), 0.6, 3.0)`, que es el mismo número que usa el sonido (`plant_station.gd:88` y `:96`) y el trabajo de verdad (`:99`). Con un cuchillo mejor y la esponja básica, la mano de lavado ya va al ritmo del sonido. |
| 3 | Sonido "scale" en recepción y clasificación. | **Arreglado** | [código] `world/tycoon/plant_site.gd:515-516`: `ST_RECEPTION` y `ST_GRADING` suenan "scale", y la mano lleva el escamador (`fp_hands.gd:137-138`). |
| 4 | Menos chispas de trabajo en la finca, y un "terminado" que se vea distinto. | **Arreglado** | [código] `plant_site.gd:533`: cada golpe suelta 3 chispitas a tamaño 1,2 (antes 7 a 2,0). El final suelta 18 a tamaño 2,2, más arriba (1,3 m), y 8 doradas encima (`:555-557`). [captura] `5_finca_trabajar_a_mano_01`: un golpe son 3 puntitos detrás de la bandeja, y el pescado se ve entero. `6_finca_bandeja_terminada_04` y `_10`: cuadros grandes blancos y dorados que suben por encima de la estación. Ya no se confunde con las chispitas del trabajo. (La nube de `5_…_10` viene de la herramienta, ver los límites de arriba.) |
| 5 | Que la plata del HUD salte en el mismo cuadro del cobro. | **Arreglado** | [código] `ui/hud.gd:111` conecta `GameState.money_changed` a `_on_money_changed` (`:896-899`), que pone la cifra nueva y llama a `_pulse_money()`. `GameState.earn` emite la señal (`autoload/game_state.gd:869-871`) en la misma llamada que suena la caja registradora: en el primer acto en `customer_spawner.gd:394-395` y en el segundo con `plant.sold` (`game_state.gd:1859-1865`) a la vez que `plant_site._on_sold`. La prueba lo comprueba sin esperar un cuadro (`fase19_tests.gd`, "al cobrar, la plata del HUD salta en el mismo cuadro"). No lo pude ver porque el HUD está escondido en las capturas. |
| 6 | Agrandar la cifra del cobro del camión. | **Arreglado** (con un reparo de posición, N3) | [código] `plant_site.gd:597-603`: letra 3 veces más grande, borde 2,5 veces más grueso y la cifra a 4,6 m (antes 3,4 m). Las monedas van debajo, en el techo (`:605`). [captura] `10_finca_camion_paga_01/04/10`: "+$1876.95" mide unos 220 px de ancho (antes unos 75), verde con borde oscuro, y se lee bien sobre el cielo gris. Las monedas son un montón dorado claro sobre el techo y salen en el primer cuadro. |

---

## 2. Problemas nuevos o que siguen

### Vistos en capturas

**N2. (Baja) El letrero de la tabla tapa parte del pescado.** [captura] `1_escamar_10` y `2_paso_terminado_04`:
"Pedido: Bocachico · limpio / Escamar 8 %" queda encima de la mitad de abajo del pescado, que ya se ve chico a esa
distancia. Las escamas que saltan y el aplastón del pescado se leen peor. Ya pasaba en la ronda 2. No lo pidió nadie,
pero afecta lo claro que se ve el trabajo más repetido del juego.

**N3. (Baja) La cifra del camión sale pegada al borde de arriba.** [captura] `10_finca_camion_paga_04`: la cifra
está a unos 60 px del borde, y en `_10` a unos 40. [código] `world/money_popup.gd:5-6`: sube 0,9 m en 1,3 s, así que
lo más probable es que se salga del cuadro antes de apagarse, si se mira desde ahí. Desde el piso, a unos 5 m del
camión, 4,6 m de altura ya queda cerca del borde. Pesa poco: casi siempre el camión sale mientras uno trabaja adentro,
y ahí lo que se ve es el aviso del HUD y la plata que salta (ya en el mismo cuadro).

**N4. (Baja, sigue de la ronda 2) Al botar, el polvo sale un instante tarde.** [captura] `4_botar_01`: la tapa
arriba y todavía sin polvo; el polvo se ve desde `_04`. El sonido y la tapa sí van en el mismo cuadro.

**N5. (Baja) La chispita de cada golpe en la finca casi no se ve.** [captura] `5_finca_trabajar_a_mano_01`: los 3
puntitos son azul muy claro sobre el gris de la estación y quedan detrás de la bandeja. No es grave, porque en el juego
la mano y el sonido (y el saltito de la bandeja, `plant_site.gd:535`) cargan el golpe. Pero si se quiere que la
partícula sume, conviene un color con más contraste o salir delante de la bandeja.

### Deducidos del código

**N1. (Baja) Al pasar de eviscerar a filetear, el sonido se reinicia y la mano no.** [código] Eviscerar y filetear
usan los dos el cuchillo (`fp_hands.gd:121-129`). Al cambiar de paso, la tabla pone el contador en 0
(`cutting_board.gd:287`) y el golpe suena de una vez. La mano solo vuelve al golpe si cambia la herramienta
(`fp_hands.gd:75`), así que sigue donde iba. Todo el paso de filetear queda corrido entre 0 y un golpe entero (hasta
0,83 s). Pasa en todos los pedidos de filete. Lo dejo en Baja porque el cuchillo hace un vaivén suave, sin un golpe
marcado como el de la macheta. Lo mismo pasa en la finca si se pasa sin soltar de una estación a otra con la misma
herramienta (por ejemplo, de corte a partido, las dos con la macheta). La estación nueva arranca su contador en 0
(`plant_station.gd:90-91`) y la mano no. Ahí sí se notaría, pero es un caso raro. Arreglo sencillo: en `FpHands`,
volver a `_phase = PI` también cuando cambia el objeto de trabajo o el paso de la tabla.

**N6. (Baja) El "listo" del paso y el primer golpe del paso nuevo suenan casi juntos.** [código] El paso termina dentro
de `work()` y suena "step" (`cutting_board.gd:247`). En el paso de física siguiente (17 ms después), el contador está
en 0 por el cambio de paso y suena el primer golpe de la herramienta nueva (`:287` y `:301`). Es lo correcto para que
el golpe vaya con la mano, pero el golpe puede tapar un poco la nota que sube en cada paso. Se arregla si el primer
golpe del paso nuevo espera unos 0,1 s, y la mano también.

**N7. (Baja, sigue de la ronda 2) El salto de "bandeja terminada" cae en otra bandeja.** [código]
`plant_site.gd:559` sigue haciendo `bump_station(index, 1.6)` después de que la bandeja terminada ya pasó a la
estación siguiente. Salta la que viene, o nada si la fila está vacía. La captura no lo muestra, porque llama a
`on_manual_tray_done` sin terminar una bandeja de verdad.

**N8. (Baja, sigue de la ronda 2) El primer golpe suena con la mano todavía subiendo.** [código] La mano tarda 1/6 de
segundo en entrar (`fp_hands.gd:18` y `:189`). Las chispas y el aplastón sí salen en ese mismo instante.

**N9. (Baja, pruebas) La prueba del ritmo no habría visto el error de la ronda 2.** [código] `fase19_tests.gd`, en
`_test_feel_jury`, cuenta los golpes de 3 s con un margen de ±1. Con el código viejo (reasignar) también salían 9
golpes, así que la prueba pasaba igual. Tampoco hay prueba de que el contador vuelva a 0 al cambiar de paso, ni de que
la mano y la estación usen el mismo factor en la finca. Lo que se pidió está bien en el código. Lo que falta es que la
prueba lo cuide: medir 4 s (13 golpes, desfase menor de 1 paso de física), probar el cambio de paso y comparar
`FpHands` con `manual_multiplier`.

**N10. (Baja, herramienta) Las capturas siguen sin mostrar la mano y el HUD**, y la de "trabajar a mano" exagera las
chispas (ver los límites de arriba). En "empacar", la cámara todavía se mueve entre `_00`, `_01` y `_04`, y el contador
del cuarto frío no sube porque la herramienta llama a `on_manual_tray_done` a mano. Nada de esto le pasa al jugador,
pero el próximo jurado tendría que volver a juzgar a ciegas la mano, que es la mitad de la sensación.

---

## 3. Notas

| | Nota | Por qué |
|---|---|---|
| Primer acto | **4 / 5** | El golpe ya va amarrado a la mano: el intervalo se suma, no se desfasa en 4 s y vuelve a empezar con la herramienta. La plata del HUD salta en el mismo cuadro de la caja registradora. Sonido, partícula y saltito llegan juntos en escamar, terminar el paso, cobrar y botar. Quedan detalles: el cambio de eviscerar a filetear, el letrero que tapa el pescado y el polvo de la caneca, que sale un instante tarde. |
| Segundo acto | **4 / 5** | Recepción ya suena a escamar, la mano y el sonido usan el mismo número, cada golpe es un detalle y el "terminado" se ve claramente distinto (grande, alto y dorado). El camión paga con una cifra que se lee. Quedan cosas menores: la cifra del camión pegada al borde, la chispita de cada golpe casi invisible y el salto que cae en la bandeja equivocada. |
| **General** | **4 / 5** | Se cumplieron los seis pedidos mínimos de la ronda 2 y no apareció ningún problema Alto ni Medio. Las acciones responden en el mismo cuadro con sonido, partícula y animación, al ritmo de la mano. No llega a 4,5 porque la mano no se ha visto nunca en una captura y las pruebas no cuidan bien el ritmo. |

La general queda en **4 de 5**, así que se cumple la meta del aspecto 3. No hace falta una lista de lo mínimo. Si se
quiere seguir puliendo, lo que más rinde es: N1 (que la mano vuelva al golpe cuando cambia el paso o la estación),
N9 (pruebas que habrían visto el error de la ronda 2) y N10 (capturas que pasen por el `Interactor`, para ver la mano).
