# Lo que dejaron las tandas de decisiones para la lista de problemas

## Tanda D-199 a D-226 (28 revisadas, 0 a revertir)
- [Media, siempre en la demo] La página del fin de la demo (`DEMO_END_FULL`, translations/textos.csv) dice "gane 16 logros" (hoy son 26) y no menciona la finca de Noruega (el segundo acto). Es lo último que ve quien juega la demo en el Next Fest. → Fase 20.
- [Baja, documento] D-201 dice que el último día de la demo no se guarda; desde la revisión de D-216 sí se guarda. Corregir el texto de la decisión.
- [Media, sin medir] D-222 a D-225 (rendimiento, calidad automática, Steam Deck a 40 FPS en Media al 75 %) nunca se midieron en una GTX 1050, en gráficos integrados ni en una Deck. → Fase 20 (`tools/medir_mi_pc.bat`) y la lista del dueño (opcional).
- [Nota] D-219, la nube de Steam: guarda las partidas del jugador en su propia cuenta de Steam; no le manda nada al equipo ni a terceros, así que no choca con la regla de "ningún dato del jugador a internet" (que es sobre mandar datos del jugador a otros, como las clasificaciones de D-301). Queda.
- [Nota] D-210, los letreros del mundo solo en español: excepción a propósito (son parte de la calle colombiana). Queda.

## Tanda D-227 a D-254 (28 revisadas, 0 a revertir)
- [Baja, a mirar en movimiento] D-232: el sol avanza a saltos de un minuto de juego; hacia las 6:30 la sombra de un puesto de 3 m salta unos 55 cm por paso. → Fase 19 (sensación) o 21.
- [Baja] D-242: con el HUD escondido (modo foto), el mapa de la ciudad y la ventana "SE VENDE" venden locales sin mostrar la plata del jugador. → Fase 21 (interfaz).
- [Nota] D-238 (piel de los pescados) la cambió en parte D-312 (estilo caricatura); D-254 (Opciones a lo ancho) la cambió en parte D-257.
- [Media, sin medir] Ninguna mejora gráfica se midió en un equipo real (GTX 1050, Steam Deck). → Fase 20 (`tools/medir_mi_pc.bat`).

## Tanda D-255 a D-282 (25 revisadas, 2 reemplazadas, 0 a revertir, 1 sin medición)
- [Media, siempre en la finca] El escamador no hace nada en la banda: D-263 y D-270 dicen que el cuchillo y el escamador aceleran el trabajo a mano, pero `manual_multiplier()` (world/tycoon/plant_site.gd) solo usa el cuchillo. → Fase 19 (economía y sensación).
- [Media, a confirmar en el juego] Los millones del segundo acto se leen mal sin separador de miles ("$7688696.88" en los informes). Revisar `GameState.format_money` en la interfaz. → Fase 21/22.
- [Baja] Ninguna prueba revisa el reloj de "No da abasto" (la señal que sirve con daltonismo). → Fase 22.
- [Baja, documentos] El plan de la Fase 13 describe el contrato del supermercado (no se hizo, D-289) y dice que el mapa ofrece la finca (solo la ofrece el resumen de la noche). `docs/arte/medir_fps.md` habla de "cinco lugares" y no de la finca. → Fase 20/23.
- [Media, sin medir] D-279 (60 FPS en el PC mínimo y 40 en la Deck con la finca llena): lo técnico está hecho (llamadas de dibujo de 83 a 403, bajo 450) pero los FPS nunca se midieron en equipos reales. → Fase 20 (`tools/medir_mi_pc.bat`) y la lista del dueño (opcional).
- [Nota] La prueba de diversión de 10 minutos de la finca nunca la hicieron personas; D-281 le dejó decidir si unas 75 compras en la primera hora son demasiadas. Lo mide el jurado (Paso 7) y la Fase 22 (aspecto 8).

## Tanda D-283 a D-310 (24 revisadas, 4 reemplazadas, 0 a revertir)
- [Media, siempre] Ritmo del final del segundo acto: el robot en las escenas llega a la línea 8 el día 47 (la meta era del 55 al 60) y después pasan 14 días hasta la flota y 18 hasta la exportadora (unas 5 horas sin etapa nueva). Ya gana más de $7,5 millones por día antes de la exportadora, así que el final llega al comprarla (la alternativa que D-299 había descartado). La "mayor espera" del simulador subió a 2,7–2,8 días (la meta de D-284 es 2 como máximo). → Fase 19 (aspecto 4).
- [Baja] La Prueba de rendimiento muestra la finca también en la demo. → Fase 20.
- [Baja] "Menos movimiento" no calma la aurora ni el vapor. → Fase 22.
- [Hecho en la Fase 17] D-309: los cuatro modelos del Factory Kit son idénticos (md5) a los de otra copia pública con la licencia de Kenney (DH4410/Overrun); queda escrito en `assets/descargas/kenney/factory/LEEME.md`.
- [Nota] D-301: los logros se mandan a Steam (función de la cuenta del jugador, como la nube); la regla es no mandar datos del jugador al equipo ni a terceros. Queda.

## Tanda D-171 a D-198 (27 revisadas, 1 reemplazada, 0 a revertir)
- [Media, siempre la primera vez] D-183/D-185: las explicaciones de la primera vez duran 6 s fijos pero miden hasta 146 letras (159 en inglés): hay que leer unas 25 letras por segundo y solo salen una vez. → Fase 18 (primera hora).
- [Media] D-196/D-197: el ritmo del primer acto solo se midió con un robot rápido que no se equivoca; la Novata casual de la Fase 17 va mucho más lenta (ver su registro). → Fase 19.
- [Media, sin oír] D-191/D-194/D-195: nadie oyó el sonido en un PC; en la Feria y en Semana Santa una sola pieza de música da la vuelta todo el día. → Fase 21.
- [Baja] Desde el autoguardado (D-201), la copia `.bak` casi siempre es de la misma noche (sirve menos como punto seguro). → Fase 18.
- [Baja] La prueba de estrés (D-179) no se repite desde la Fase 12. → Fase 18 (aspecto 2: 60 días guardando y cargando cada noche).
- [Baja, a confirmar] Los signos ✓, ✗ y → no están en las fuentes del juego (Baloo 2 y Nunito): en Windows pueden salir con otra letra o como cuadritos. → Fase 21.
- [Baja, documentos] Algunos documentos todavía dicen "v0.12.0" (D-180 la reemplazó D-313). → Fase 23.
