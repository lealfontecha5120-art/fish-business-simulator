# Jurado de sensación de juego, ronda 2 (Fase 19, aspecto 3)

**Esta es una revisión simulada, hecha por un agente (Claude) que hace de jurado independiente. No hubo jugadores humanos.**
No ejecuté el juego. Leí el código de la copia `jurado19b_wt`, el diff `cambios_ronda2.diff`, la prueba `tests/fase19_tests.gd` y la herramienta de capturas `tests/capturar_fase19.gd`, y miré las 40 capturas y las dos hojas de contacto.

Cómo leer la evidencia:
- **[captura]**: lo vi en una imagen.
- **[código]**: lo deduje leyendo el código. No lo vi pasar en el juego.

Antes de empezar, dos límites de las capturas:
- Las capturas llaman directo a `board.work()` y `station.work()` (`tests/capturar_fase19.gd:85` y `:140`). Así el `Interactor` nunca marca `work_target` y **la mano en primera persona no sale en ninguna captura**. La mano que aparece en `2_paso_terminado_04/10` (abajo a la derecha, con algo naranja) es la de una clienta que pasa delante de la cámara, no la del jugador. Por eso no pude ver si la mano y el sonido van juntos. Eso lo juzgo solo por el código.
- El HUD está escondido en las capturas (`capturar_fase19.gd:73` y `:134`). El saltito de la plata no se puede ver.

---

## 1. Lo que pidió la ronda 1

| # | Pedido (gravedad en la ronda 1) | Estado | Evidencia |
|---|---|---|---|
| 1 | (Alta) "¿Venía trabajando?" se contaba en `_process` y el trabajo llega por `_physics_process`: a más de 60 FPS sonaba en cada paso. | **Arreglado** | [código] `world/cutting_board.gd:134-144` y `world/tycoon/plant_station.gd:20-28`: el contador ahora va por paso de física. Revisé las dos posiciones posibles de la tabla o la estación frente al `Interactor` dentro del mismo paso, y en ninguna se vuelve a contar como un clic nuevo. Las chispas de la tabla siguen saliendo en los cuadros sin paso de física (`_worked_this_frame or _was_working`). La prueba lo comprueba en `fase19_tests.gd:439-447` y `:510-518`. |
| 2 | (Media) En la finca, terminar una bandeja sonaba igual que trabajarla. | **Arreglado en el sonido, a medias en la imagen** | [código] `world/tycoon/plant_site.gd:542-552`: al terminar suena el "step" de la tabla, más agudo en cada estación, y la caja suena a "pack" y "done". Trabajar suena "place", "scrub" o "chop". El sonido ya se distingue bien. [captura] `6_finca_bandeja_terminada_00…10`: la tanda de "terminado" es una nube blanca muy parecida a la de trabajar (en recepción el color base ya es casi blanco). Además, la tabla anterior (`5_…_10`) deja una nube encima, así que el final no se nota por la imagen. |
| 3 | (Media) El golpe de la tabla sonaba 2,9 veces por segundo y la mano cortaba a 1,2–1,6. | **A medias** | [código] `cutting_board.gd:296` y `plant_station.gd:96` usan el ritmo de la mano (`FpHands.strokes_per_second`), y la mano empieza en el golpe (`fp_hands.gd:75-78`). Pero el contador se **reasigna** (`_sound_timer = intervalo`) en vez de sumarse, y se pierde lo que sobra de cada paso de física. A 60 pasos por segundo eso da: escamar suena cada 21 pasos (0,35 s, **2,86 por segundo, casi lo mismo que en la ronda 1**) mientras la mano va a 3,0; la esponja 1,94 contra 2,0; la macheta 1,58 contra 1,6. La diferencia se acumula: al final de escamar (4 s), sonido y mano están unos 200 ms desfasados, más de medio golpe. La prueba solo mira el primer valor del contador (`fase19_tests.gd:596-598`) y no ve este desfase. Ver también los problemas nuevos N1 y N2. |
| 4 | (Media) En la finca la mano llevaba la esponja en todas las estaciones. | **Arreglado en el código, sin ver en capturas** | [código] `player/fp_hands.gd:54-55` y `:130-140`: cada estación lleva su herramienta (escamador, esponja, cuchillo, macheta o papel). No sale en ninguna captura (ver los límites de arriba). Hay un choque nuevo entre el sonido y la herramienta (N4). |
| 5 | (Media) "Menos movimiento" no calmaba la tapa de la caneca, la de la máquina, el salto de la bandeja ni el letrero del cuarto frío. | **Arreglado** | [código] `ui/ui_style.gd` `motion_scale()` (0,35 con "menos movimiento"), usado en `world/trash_can.gd:51` y `:54-55`, `plant_line_view.gd:223` (tapa), `:248` (letrero) y `:776` (bandeja), y en `ui/hud.gd` (plata). El saltito del pescado al terminar un paso (`fish_item.gd:256-261`) sigue sin calmarse, pero eso no se pidió. |
| 6 | (Media) Al cobrar, la cifra salía chica y muy alta, y la plata del HUD no se movía. | **A medias** | [captura] `3_cobrar_01/04/10`: "+$2.75" ahora sale justo encima del nombre de la clienta y se lee. Sube y se apaga bien, con monedas doradas en el pecho. [código] `customer_spawner.gd:405-409`: la cifra está a 2,15 m y es 1,5 veces más grande. La plata del HUD salta y se pone dorada (`hud.gd:894-907`), pero solo se revisa en `_update_status`, que corre **cada 0,2 s** (`hud.gd:780-783` y `:734`). El saltito llega entre 0 y 200 ms después de la caja registradora, no en el mismo cuadro. En la finca, la cifra del camión no se agrandó (N6). |
| 7 | (Media) El golpe de tapa de la máquina se medía por cuadros. | **Arreglado** | [código] `plant_line_view.gd:861`: `1 - exp(-delta·21,4)`, que a 60 FPS es lo mismo que 0,3 por cuadro y ya no depende de los FPS. [captura] `8_finca_maquina_termina_01`: la tapa arriba; `_04/_10`: vapor y chispas. |
| 8 | Las capturas de "botar" y "empacar" no mostraban nada. | **Arreglado** (empacar, con reparos) | [captura] `4_botar_01`: la tapa saltó; `_04`: tapa abajo y polvo; `_10`: el polvo sube. [captura] `7_finca_empacar_caja_01`: el letrero "Cuarto frío" se agranda; `_04/_10`: chispas doradas en la estación de empaque, pero muy chicas a esa distancia. En la secuencia de empacar se mueve todo el cuadro entre `_00`, `_01` y `_04`. No hay sacudida de cámara en el código, así que creo que el jugador se estaba cayendo después de `_look_from` (un defecto de la herramienta de capturas, no del juego). Eso hace la secuencia difícil de leer. |

---

## 2. Problemas nuevos

**N1. (Media) El sonido de trabajo se va desfasando de la mano.** [código] `cutting_board.gd:292-296` y `plant_station.gd:93-96` hacen `timer = intervalo` cuando el contador llega a 0 o menos, y pierden lo que sobra. Con pasos de 1/60 s: escamar, 0,35 s por golpe contra 0,333 de la mano; esponja, 0,517 contra 0,5; macheta, 0,633 contra 0,625. En la finca se trabaja bandeja tras bandeja sin soltar (el contador nunca se reinicia), así que el desfase crece sin límite. Arreglo sencillo: `_sound_timer += intervalo`, o mejor, que el sonido salga cuando la fase de la mano pasa por el golpe.

**N2. (Media) En la tabla, al cambiar de paso sin soltar, la mano se reinicia y el sonido no.** [código] Cuando cambia la herramienta (escamar → eviscerar → postas → empacar), `fp_hands.gd:75-78` pone la mano en el golpe (`_phase = PI`). En cambio `cutting_board.gd:282-288` solo reinicia el contador si el jugador no venía trabajando, y aquí sí venía. El primer golpe del paso nuevo suena con lo que le quedaba al paso anterior (hasta 0,83 s después de eviscerar) y todo el paso queda corrido. En postas, que es el golpe más marcado (la macheta), el sonido puede caer en cualquier punto de la bajada.

**N3. (Media) En la finca, la mano y el sonido usan mejoras distintas.** [código] El sonido de la estación usa `manual_multiplier()` (el cuchillo, y el escamador en las de limpiar; `plant_site.gd:504-509` y `plant_station.gd:88` y `:96`). La mano usa `FpHands.speed_factor(tool)`: la esponja va con `clean_speed` y el papel con `pack_speed` (`fp_hands.gd:149-163`). Con un cuchillo mejor y la esponja básica, en lavado y empaque el sonido va hasta 1,5 veces más rápido que la mano. Con las herramientas básicas coinciden.

**N4. (Media) En recepción y clasificación la mano escama y el sonido es "place".** [código] `fp_hands.gd:132-133` pone el escamador, pero `plant_site.gd:515-516` suena "place" (un golpe de dejar algo) tres veces por segundo. El juego ya tiene el sonido "scale". Es la primera estación que toca el jugador en el segundo acto.

**N5. (Media) En la finca, las chispas de trabajo tapan la bandeja.** [captura] `5_finca_trabajar_a_mano_04/10` y `6_finca_bandeja_terminada_00…04`: a 3 tandas por segundo, con partículas al doble de tamaño (`plant_site.gd:529-538`, 7 piezas con `size 2.0`), la bandeja y el pescado quedan dentro de una nube blanca casi todo el tiempo. Por eso el "terminado" (N2 de la ronda 1) no se distingue por la imagen y tampoco se ve el saltito de la bandeja.

**N6. (Media) El camión que paga se nota poco.** [captura] `10_finca_camion_paga_01/04/10`: "+$1876.95" mide unos 75 px de ancho en una imagen de 1920. Es verde sobre un cielo gris claro y las monedas son puntitos. Es el cobro grande del segundo acto y se ve más chico que la venta de una mojarra del primero. [código] `plant_site.gd:593`: no tiene el aumento de 1,5 veces que se le puso a la venta del primer acto.

**N7. (Baja) El salto de "bandeja terminada" cae en otra bandeja.** [código] `systems/plant.gd:229-260`: al terminar, la bandeja pasa enseguida a la fila de la estación siguiente y la estación toma la próxima. El `bump_station(index, 1.6)` de `plant_site.gd:554-555` hace saltar la bandeja nueva, o nada si la fila está vacía (`plant_line_view.gd:772`: solo salta si `st.busy()`). La bandeja que se va sí se desliza por la banda, y eso ya marca el final. La captura `6_…` no lo muestra porque llama a `on_manual_tray_done` sin terminar la bandeja de verdad.

**N8. (Baja) El primer golpe suena con la mano todavía fuera de la pantalla.** [código] La mano arranca en el golpe, pero tarda 1/6 de segundo en subir (`FADE_SPEED` 6, caída `-0,35·(1-shown)²`). En el primer golpe todavía está debajo del borde. Las chispas y el aplastón del pescado sí salen en ese mismo instante, así que se nota poco.

**N9. (Baja) Al botar, el polvo sale un instante tarde.** [captura] `4_botar_01` muestra la tapa arriba y todavía sin polvo (sale desde dentro de la caneca, a 0,95 m, tapado por la tapa). El polvo se ve desde `_04`. Sonido y tapa sí van en el mismo cuadro.

**N10. (Baja, herramienta) Las capturas no muestran lo que más importa.** No sale la mano (no pasan por el `Interactor`), no sale el HUD, en "empacar" el jugador se cae durante la secuencia y en `2_paso_terminado` una clienta cruza delante de la cámara. Para la próxima ronda conviene activar `auto_work_target` o `work_target` y dejar el HUD visible en al menos una secuencia de cobro.

---

## 3. Notas

| | Nota | Por qué |
|---|---|---|
| Primer acto | **3,5 / 5** | Se arregló lo grave: el golpe ya no se repite por paso de física, botar responde con tapa y polvo, y la cifra de cobro se lee. Pero escamar, la acción que más se repite, todavía suena a 2,86 por segundo contra 3 de la mano y se desfasa medio golpe en 4 s; al cambiar de paso el sonido queda corrido, y la plata del HUD llega hasta 0,2 s tarde. |
| Segundo acto | **3,5 / 5** | Terminar ya suena distinto, cada estación lleva su herramienta y la tapa de la máquina responde bien a cualquier FPS. Pero las chispas de trabajo tapan la bandeja, el final no se distingue por la imagen, recepción escama con sonido de "dejar", la mano y el sonido se separan con herramientas mejoradas y el pago del camión casi no se ve. |
| **General** | **3,5 / 5** | Subió medio punto desde la ronda 1. Las respuestas ya existen y llegan en el mismo instante, pero el ritmo sonido–mano, que fue el centro del pedido, todavía no queda amarrado. |

---

## 4. Lo mínimo que falta para llegar a 4

1. **Amarrar el golpe a la mano** (N1, N2). En `cutting_board.gd` y `plant_station.gd`, sumar el intervalo (`+=`) en vez de reasignarlo, y poner el contador en 0 cuando cambia la herramienta, en el mismo momento en que `FpHands` pone `_phase = PI`. Mejor todavía: que el sonido salga cuando la fase de la mano cruza el golpe. Agregar a la prueba una medición de 4 s seguidos de escamar a 60 pasos por segundo: 12 golpes, con un desfase menor de 1 paso.
2. **Usar el mismo factor de velocidad en la finca** (N3). El intervalo del sonido de la estación debe usar `FpHands.speed_factor(tool_for_station(...))`, o la mano debe usar `manual_multiplier`. Lo importante es que sea el mismo número.
3. **Sonido de recepción y clasificación acorde a la herramienta** (N4): "scale" con el escamador, o cambiar la herramienta.
4. **Chispas de la finca que no tapen** (N5). Menos piezas o más chicas por golpe (por ejemplo, 3 o 4 a tamaño 1,2), y que la tanda de "terminado" se vea distinta: otro color (dorado o verde), un destello o un anillo, no más de lo mismo.
5. **La plata del HUD en el mismo cuadro** (pedido 6): conectar `_pulse_money` a `GameState.money_changed`, o llamarla al vender, en vez de esperar el temporizador de 0,2 s.
6. **Cobro del camión más grande** (N6): el mismo aumento de 1,5 a 2 veces que tiene la venta del primer acto, y la cifra más cerca o con más contraste sobre el cielo.

Para que el próximo jurado pueda comprobarlo (no cuenta para la nota): capturas que pasen por el `Interactor`, para que se vea la mano, y una secuencia de cobro con el HUD visible.
