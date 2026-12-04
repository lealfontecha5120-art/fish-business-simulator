# Revisión visual (Fase 17, Paso 5): lo que vi en cada hoja

## Menús, 1280×800, inglés, texto al 120 % (capture_menus)
- Se ve la versión "v1.0.0-beta.1" abajo a la derecha en todos. Nada cortado ni superpuesto; todo se lee.
- [Baja, inglés] Opciones: "When lowering the scale, use" + "AMD FSR 2 (best quality)" suena raro; mejor "Upscaler when below 100 %".
- [Baja, inglés] Cambiar teclas: "The gamepad does not change." → "Gamepad buttons can't be remapped."
- [Baja] Créditos: el texto de las fuentes (la licencia OFL entera) ocupa casi todo; lo demás queda arriba en letra chica. Se lee, pero es denso.
- [Baja] Opciones con la accesibilidad abierta encima: la ventana chica tapa la grande sin oscurecerla del todo (se ven las dos capas).

## La calle y la pescadería, 1280×800, inglés, 120 % (capture_screenshots barrio, capture_shop)
- El HUD, la ayuda de controles, los menús de la ferretería y del mayorista y el resumen del día caben y se leen.
- [Baja] Carretilla de cerca: los letreros flotantes de los pedidos ("2 × Bocachico · in steaks", "cachama · filleted")
  se salen por el borde izquierdo de la pantalla.
- [Baja] Pescadería: los letreros sobre las personas ("Cleaner: going to a stain", el del cajero, "Phone") se montan
  unos sobre otros cuando están cerca del mostrador.
- [Baja] La ayuda de controles abajo a la izquierda, al 120 %, son cuatro renglones densos que tapan la calle; con el
  mando o después del primer día podría achicarse (ya hay F1 para mostrarla u ocultarla).
- [Media, a confirmar con los perfiles] El primer día, el aviso del ladrón ("A thief is running off with your
  fish!") salió como "paso 2 de 5" de la guía: en la herramienta de capturas coincidieron; hay que ver si en una
  partida de verdad el ladrón puede aparecer durante la guía del primer día.

## La finca y el final, 1280×800, inglés, 120 % (capturar_empresa, capturar_final)
- [Media, siempre en el segundo acto] La plata sale sin separador de miles en el HUD y en los menús: "$243180.00",
  "$29993180.00", "$90000000.00". Con millones no se lee de un vistazo. (Confirma lo de la tanda D-255 a D-282.)
- [Media] La exportadora por dentro se ve vacía: un galpón grande con un solo objeto chico en el medio.
- [Baja] El letrero de la etapa del muelle ("The Fleet and Fish Farm") flota grande en el aire y tapa el cielo en
  la noche polar.
- [Baja, inglés] El final: "1 days of work" (falta el singular; con un día no pasa en una partida real, pero el
  plural está mal armado).
- [Baja] La oficina (empresa) y el resumen de la noche son listas largas de renglones de texto chico con muchos
  números; se leen, pero cuesta encontrar lo importante (la meta, lo que conviene comprar).
- Todo cabe a 1280×800 con el texto al 120 %; nada cortado ni superpuesto.

## Mando, demo y primera hora, 1280×800, inglés, 120 % (capture_pad, capture_demo, capture_primera_hora)
- [Media, siempre en la demo] El final de la demo (inglés y español) dice "earn 16 achievements" y vende "Sell in
  Girón, Floridablanca and, at the end, in Norway": no menciona la finca ni la empresa (el segundo acto, la mitad
  del juego). Es lo último que ve quien juega la demo en el Next Fest. (Confirma lo de la tanda D-199 a D-226.)
- [Baja] Con el resumen o el final de la demo abiertos, el letrero flotante de la carretilla ("Fish: 0/12 · Ice 0%")
  se ve arriba, detrás del panel.
- [Baja] El último día de la demo, el cartel de arriba a la izquierda ("Day 7 · Sunday · Rain… / Today is the last
  day of the demo.") queda montado sobre ese mismo letrero de la carretilla.
- Las ayudas del mando, la flecha al mayorista, los avisos de la primera venta y de "muy caro", y "Cómo jugar" caben
  y se leen.

## Todo lo de más texto, 1280×800, español, 120 % (menús, calle, pescadería y casa, finca, final, mando, demo, primera hora)
- El español (más largo que el inglés) también cabe al 120 %: nada cortado ni superpuesto en ninguna pantalla.
- Se repite lo que ya estaba en inglés: el aviso del ladrón salió como "paso 2 de 5" de la guía del primer día; los
  letreros flotantes de los pedidos se cortan en el borde izquierdo; la plata sin separador de miles ("$1240.50" en
  "Elija una partida", "$29993180.00" en la finca); el fin de la demo dice "gane 16 logros" y no habla de la finca; el
  cartel del último día de la demo queda montado sobre el letrero de la carretilla; la oficina y el resumen de la
  noche son listas largas de letra chica.
- [Baja] La exportadora: su letrero en el aire ("La exportadora") queda detrás de la franja de arriba de la pantalla.
- [Baja, español] El final también dice "1 días de trabajo" (como en inglés).
- [Herramienta, arreglado] `capturar_empresa`, `capturar_final`, `capturar_finca` y `capturar_moderador` ponían la
  escala de la interfaz en 100 % si no se les pasaba otra, sin mirar la opción: sus capturas "al 120 %" salieron al
  100 %. Ahora usan la opción (y la variable `captura_interfaz`); se repitieron al 120 %. No era un error del juego: en
  la finca, el texto sí crece con la opción (lo prueba `tests/fase15_tests.gd`, que cambia la escala y mide la
  oficina).

## 1920×1080 (las cuatro combinaciones: español e inglés, al 100 y al 120 %)
- Todo cabe con espacio de sobra (los paneles quedan proporcionalmente más chicos que a 1280×800). No aparece nada que
  no estuviera ya a 1280×800: la plata sin separador de miles, el fin de la demo con "16 logros", las listas largas de
  la oficina y el resumen, y los letreros flotantes que se cortan en el borde.
- Español al 100 % (menús, pescadería, casa, finca, oficina, libreta y resumen de la empresa): igual. En la finca, la
  franja de "Prueba rápida (F6)" sale porque la herramienta usa ese modo; en el juego normal no está.

## Las herramientas de pocas capturas (1280×800 en inglés al 120 % y 1920×1080 en español al 100 %)
Obra del local, modo construir, finca, modo moderador, comodidad, variedad, eventos, temporadas, trabajo y
accesibilidad.
- Todo cabe: la obra con su tablero y su minijuego, el modo construir (también "no cabe" y el teclado), el mapa, los
  empleados con sus órdenes, el mayorista con "repetir el último pedido", la pausa y el panel del moderador.
- Los subtítulos de los sonidos ("[Whistle: a thief!]", "[Phone ringing]") y los colores para daltonismo se ven.
- Nuevo, menor: en `capture_events`, el letrero "CHEAP FISH!" del vendedor rival queda tapado en parte por un poste
  (depende de dónde se pare el jugador). En `capture_seasons`, la Feria y la Semana Santa encuadran la esquina de una
  pared y casi no se ve la decoración: es de la herramienta de capturas, no del juego (la Fase 20 la vuelve a encuadrar
  si esas capturas van a la tienda).
