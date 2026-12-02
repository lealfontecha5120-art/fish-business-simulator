# Fase 9: pulido y preparación para el lanzamiento

**Estado**: ✅ aprobada por el equipo (2026-12-02). Está en `main`.
**Rama**: `fase-9`
**Versión de Godot**: 4.7.2 (la misma)

## Qué se hizo
- **Sonido y música**: todo es **original** del proyecto, generado con `tools/audio/generar_sonidos.py`. No hay problemas de licencia.
  - **23 efectos**:
    - Preparar: cuchillo, escamar, eviscerar, empacar.
    - Ventas y compras: caja registradora, monedas, hielo.
    - Clientes: contentos y molestos.
    - En el local: limpiar, martillo, teléfono, colocar muebles.
    - Eventos: silbato del ladrón, multa, campana al empezar el día, fin del día, fanfarria de misión o logro.
    - Al jugar: clic de los botones, agarrar, lanzar.
  - **Ambientes**: la calle (tráfico y pájaros), la plaza (murmullo de gente), el puerto de Noruega (olas y gaviotas) y la pescadería (zumbido de neveras).
  - **Música**: una **cumbia** suave para Colombia y el menú, y un tema **nórdico** tranquilo para Noruega. Cambian solas según el lugar.
  - **Volumen** en Opciones: general, música, y efectos y ambiente.
- **Arte mejorado** (sin descargar nada; todo hecho dentro del proyecto):
  - **Personas** con piernas, brazos, cabeza, ojos y pelo. Cada una sale con piel, pelo y ropa al azar. **Mueven brazos y piernas al caminar**, miran hacia donde caminan y, en la fila, miran la carretilla o la caja.
  - **El jugador es un pescadero**: camisa blanca, delantal azul, botas amarillas y gorra. Se ve en tercera persona (V).
  - **Pescados** con forma de pez: cuerpo, vientre más claro, cola, aleta y ojos. Las **postas** son rodajas con piel por fuera y carne por dentro; los **filetes**, óvalos de carne.
  - Los vendedores de fondo de la plaza ahora son personas.
  - **Listo para packs CC0**: muebles, clientes y pescados aceptan un modelo 3D (`.glb`) desde el Inspector, sin programar. Ver [MODELOS_3D.md](../MODELOS_3D.md).
- **Accesibilidad** (Esc → Opciones):
  - **Tamaño del texto y los menús** (de 85 % a 140 %).
  - **"Mantener clic para trabajar"**: si se apaga, un clic empieza a escamar, limpiar o reparar, y otro clic lo detiene.
  - **Cambiar teclas**: 13 acciones (moverse, saltar, correr, interactuar, ñapa, mapa…), con teclado o botones del ratón. Avisa si una tecla ya está en uso y tiene un botón de "Teclas de fábrica". El mando no cambia.
- **Steam** (listo en el código; falta su cuenta):
  - Los logros se envían a Steam cuando ustedes tengan el **App ID** y el complemento **GodotSteam**. Sin Steam, el juego funciona igual.
  - Guía paso a paso en [STEAM.md](../STEAM.md): Steamworks, nombres de los logros, nube, demo y Next Fest.
- **Versión demo**: dura **7 días** e incluye solo el barrio, la plaza y el local de La Esperanza. Al final invita a agregar el juego a la lista de deseos y vuelve al menú.
- **Exportar a Windows**:
  - Configuración lista para el juego completo y la demo (`export_presets.cfg`).
  - **Ícono nuevo** (pez con moneda) para la ventana y el `.exe`, y pantalla de carga con el ícono.
  - Si la tarjeta de video no soporta Vulkan ni DirectX 12, el juego **cambia solo a OpenGL**.
  - Guía en [EXPORTAR.md](../EXPORTAR.md).
- **Créditos** en el menú principal: el equipo, el sonido original y la **licencia de Godot y sus componentes**, que la ley pide incluir en el juego publicado.

## Agregado después de la primera entrega
- **Rendimiento para el PC mínimo**:
  - Los bloques fijos de cada zona (edificios, pisos, puestos) se unen al cargar en pocas mallas grandes, por trozos de 24 m.
  - Cada persona se dibuja con 5 piezas en vez de unas 16, y cada pescado con una sola pieza.
  - En la plaza llena (30 personas), las **llamadas de dibujo bajaron de unas 1.070 a 356 (−67 %)**. Es la cifra que más pesa en un procesador como el i5-3550.
  - Herramienta para medirlo: `tests/benchmark.tscn`.
  - Los scripts tardan menos de 2 ms por cuadro (medido sin pantalla).
- **Dinero flotante** ("+$4.96") al vender y al entregar domicilios.
- **Fundido** al empezar cada día.
- **La ayuda en pantalla (F1) muestra las teclas que cada jugador eligió**. Con "trabajar con un clic", los textos dicen "Haga clic" en vez de "Mantenga clic".
- Los nombres de las teclas salen en español ("Espacio", "Supr", "Flecha arriba").
- **Textos para la página de Steam** en español e inglés: descripciones, características, etiquetas, requisitos, capturas sugeridas y guion del tráiler. Están en [TIENDA_STEAM.md](../TIENDA_STEAM.md).
- **Revisión del inglés**: no quedan textos sin traducir; se mejoraron dos frases.

## Robustez (tercera entrega)
- **Error corregido**: "Continuar" desde el menú principal siempre abría la calle. Si la partida se había guardado para trabajar en el local, abrir la pescadería o ir a la casa, ese plan se perdía. Ahora abre el lugar elegido al dormir.
- **Copia de respaldo de la partida**: cada vez que se guarda, la partida anterior queda como `partida.json.bak`. Si el archivo principal se daña (por ejemplo, si se apaga el computador mientras guarda), el juego carga la copia sola.
- **Prueba larga**: el robot jugó 7 días seguidos en la pescadería con empleados, en Noruega y en el barrio, **sin ningún error**.
- **Duración de la partida completa**: nueva herramienta `tools/campaign_report.tscn` que simula partidas enteras y escribe [PARTIDA_COMPLETA.md](../balance/PARTIDA_COMPLETA.md) con el día y las horas en que se llega a cada meta.
  - Un jugador normal tarda unas 2 h en llegar a la plaza, 6 h en comprar el local, 9 h en abrir la pescadería, 16 h en comprar la casa y **23 h en llegar a Noruega** (con las temporadas).
  - La partida completa queda un poco por debajo de la meta (25–30 h). La casa llega algo tarde; ver la hoja de balance.

## Modo foto y mando (cuarta entrega)
- **Modo foto**: **F10** oculta toda la interfaz (también los globos de texto de las personas) y **F12** guarda una captura en PNG, en la carpeta `capturas` del juego (el aviso muestra dónde). Sirve para las capturas y el tráiler de Steam.
- **Mando** (Xbox, PlayStation, Steam Deck):
  - **Para jugar**: stick izquierdo para moverse, derecho para mirar; X interactúa, A salta, B da la ñapa, Y cambia la cámara, Back abre el mapa, Start pausa y la cruceta hacia arriba entra al modo construir.
  - **En el modo construir**: la cruceta elige el mueble (←/→) y la categoría (↑/↓); A coloca, o levanta el mueble del centro; B cancela, Y rota, X vende, LB/RB giran la cámara y Start sale.
  - Con el mando, el mueble se coloca en el centro de la pantalla y la ayuda de arriba explica los botones. La tarjeta del mueble elegido se resalta.
  - Los pisos se eligen con el ratón, porque se cobran al elegirlos.
- **Error corregido (venía de la Fase 3)**: el bus de turistas traía 5 personas, pero 4 aparecían por fuera del borde de la calle y desaparecían al instante. Llegaba un solo turista. Ahora llegan los cinco en fila. Esto se nota sobre todo en Girón, donde el bus llega uno de cada dos días.

## Revisión completa del código (quinta entrega)
Dos revisores leyeron todo el código buscando errores de juego. Los errores confirmados se corrigieron, cada uno con su prueba automática:
- **Pescado perdido al cambiar de vehículo**: al salir de la plaza con el puesto fijo (30 espacios) hacia otra zona (triciclo de 20), se borraba el pescado que no cabía. Ahora se conserva todo.
- **Viajar desde Noruega a la pescadería de Colombia** no vendía el pescado noruego (quedaba salmón que nadie pide). Ahora se vende a mitad de precio, como al viajar por la calle.
- **El pescado de un regateo al cerrar el día** quedaba tirado en el piso y se perdía. Ahora vuelve a la carretilla.
- **Un cliente regateando seguía perdiendo paciencia** mientras esperaba la respuesta del jugador, y se iba sin pagar aunque ya tenía su pescado. Ahora espera.
- **Los avisos de la noche** (préstamo de un vecino, venta del pescado al viajar) no se veían. Ahora salen en el aviso de la mañana.
- **El avance de la tabla pasaba de un paso a otro**: si el pedido cambiaba a medio filete, el siguiente paso arrancaba casi terminado. Ahora empieza de cero.
- **Partidas de antes de la Fase 8**: las mejoras ya compradas no contaban para la misión "Mejores herramientas". Ahora sí.
- **Clientes exigentes** hacían fila por pescado que después rechazaban, y bajaba la reputación. Ahora solo piden si hay pescado de la calidad que aceptan.
- En el último día de la demo, el resumen ya no dice que la partida se guarda.

En el local y la pescadería:
- **La pescadería seguía funcionando un día de "Amoblar"**: si después de un día abierta se elegía "Amoblar" en el mismo local, seguían llegando clientes y domicilios, y el ayudante seguía atendiendo, pero sin cobrar sueldos ni servicios. Ahora la escena se recarga y la pescadería queda cerrada.
- **Un pescado sacado de la nevera no se podía devolver**: al mirar la nevera con el pescado en la mano no pasaba nada, y E lo tiraba al piso. Ahora se guarda en la nevera o la vitrina.
- **Entrar y salir del modo construir movía el pescado de la tabla**: con las neveras llenas se perdía, o la capacidad crecía sola y el pescado quedaba en el piso. Ahora se queda en la tabla.
- **Vender una nevera llena**: el pescado que no cabía quedaba en el piso del centro o se perdía al otro día. Ahora no deja venderla si su pescado no cabe en las demás.
- **Un día en la casa decía "Renovación: 0 % → 100 %"**. Ya no.
- **Comprar y vender de inmediato** la casa o el local de la plaza daba $300 o $200 de ganancia sin hacer nada. Ahora un local que se compró listo se vende al 90 % de su precio. Los que se renuevan siguen valiendo su valor de renovado.
- **El pescado de las neveras nunca perdía frescura** de un día a otro, aunque pasaran semanas. Ahora pierde lo mismo que en la carretilla con hielo.
- **Domicilios a medio entregar al cerrar**: el pescado entregado nunca se pagaba. Ahora se paga.
- El resumen ya no cuenta como entrega del ayudante un pescado que el jugador terminó rechazando en el regateo.

**Material para Steam**: en la carpeta `marketing/` hay borradores de las cápsulas y del fondo y logo de la biblioteca, y 4 capturas sin interfaz a 1920×1080. Ver `marketing/README.md`.

## Temporadas y fiestas (sexta entrega)
Para que no todos los días sean iguales, hay temporadas que se repiten cada 6 semanas de juego:
- **Semana Santa** (7 días, desde el día 36): la época en que más pescado se vende en Colombia.
  - Llega **60 % más gente**; piden más bocachico y bagre y pagan un poco más (+10 %).
  - El mayorista sube los precios un 15 %.
  - Nueva misión: vender 40 pescados en Semana Santa ($150).
- **Feria de Bucaramanga** (3 días, desde el día 15): un 25 % más de gente y muchos más buses de turistas.
- **Temporada del bacalao en Noruega** (*skrei*, 7 días): el bacalao cuesta un 30 % menos y lo piden mucho más.
- **Avisos**:
  - El resumen del día avisa **unos días antes**, para comprar y ahorrar.
  - Al empezar el día sale un aviso y la temporada aparece arriba, junto al clima.
- Todo está en `data/seasons/` y se puede ajustar desde el Inspector.

## Especies nuevas (séptima entrega)
- **Pargo rojo** y **corvina**: pescados de Colombia más caros. En el barrio casi no se piden, así que el comienzo no cambia. Se piden mucho en Girón y en **Floridablanca**, que ahora rinde más (unos $56 por día para un jugador normal, antes $44).

## Evento nuevo: la influenciadora gastronómica (octava entrega)
- Desde reputación 3, algunos días (15 %) llega a la calle una **influenciadora gastronómica**: blusa rosada y sombrero blanco. Un aviso avisa que viene.
- Solo acepta pescado **fresco**.
- **Bien atendida**: publica una reseña excelente; la reputación sube (+0,3) y **llega un 30 % más de gente el resto del día**.
- **Si se cansa de esperar o le dan pescado que no le sirve**: mala reseña (−0,3).
- El resumen del día cuenta cómo le fue. Los números están en el grupo "Influenciadora gastronómica" de `data/balance.tres`.

## Revisión de menús, mando y opciones (novena entrega)
Una tercera revisión del código probó los menús con teclado y mando, y las opciones. Se corrigió:
- **Mando en los menús**: antes, con solo un mando no se podía pulsar ningún botón (ni empezar una partida). Ahora **A acepta** y **B vuelve** en todos los menús, y en la pausa B sigue el juego.
- **El foco ya no se pierde**: al elegir zona en el resumen del día, al cerrar el mapa o los créditos, un botón queda marcado. Si alguna vez nada está marcado, la primera flecha o la cruceta lo arregla.
- **Interfaz grande (Opciones → Tamaño del texto)**: los menús que no caben se pueden desplazar (rueda, barra o mando) y siguen solos al botón marcado. Opciones pasa a una sola columna, así el deslizador del tamaño nunca queda fuera de la pantalla. Ese deslizador se aplica al soltarlo.
- **Las opciones cambiadas desde la pausa se guardan**, también si cierran el juego con "Salir del juego".
- **Minijuego de reparar**: el clic ahora sí cuenta, como dice la ayuda.
- **Menú principal**: la pregunta de "Nueva partida" marca "No" y se responde con Esc o B.
- **Teclas reasignadas**:
  - Si cambian la E, el **clic izquierdo sigue sirviendo** para usar y trabajar.
  - Los textos de ayuda ("E: soltar", el regateo, el modo construir, el minijuego, "Cómo jugar") muestran la tecla que hayan puesto.
  - No se pueden usar las teclas fijas (Esc, F3, F4, F10, F12).
  - Los nombres de las teclas siguen la distribución del teclado (por ejemplo, la Ñ).
- **Modo foto y modo construir**: salir de construir ya no vuelve a mostrar la interfaz si el modo foto sigue encendido. Tampoco aparece el aviso "Cámara: …". En el modo foto se ocultan también el dinero flotante y los letreros del mostrador.
- **Colores**: en el renderizador principal (Forward+), la calle, las personas y los pescados se veían más claros que en las capturas. Ahora se ven del color elegido.
- **Exportar**: `export_presets.cfg` no estaba en GitHub (solo existía en esta máquina). Ya está subido, con las dos versiones (juego completo y demo).
- Otros: la ventana maximizada ya no se restaura al mover una opción, y los créditos cambian de idioma sin reiniciar.

## Empleado nuevo: el aseador (décima entrega)
- En **Empleados** (tablero de la pescadería) aparece el **aseador**: $25 al contratar, $8 por día abierto, desde reputación 3.
- Mantiene limpio el piso: camina hasta la mancha de escamas más cercana, se para al lado y la limpia. Luego sigue con la siguiente.
- Es más lento que usted (2,5 s por mancha más lo que camina). Si usted limpia la mancha primero, vuelve a esperar cerca de la puerta.
- Su letrero dice qué hace ("todo limpio", "limpiando 45 %"). El resumen del día cuenta cuántas manchas limpió.
- Sirve para no dejar a los clientes cuando el local está lleno y el inspector puede llegar.

## Libro de cuentas (undécima entrega)
- En la pausa (Esc) hay un botón nuevo: **Cuentas**.
- Muestra una **gráfica de los últimos 14 días**: verde si ganó, rojo si perdió.
- Arriba: la ganancia de los últimos 7 días y su promedio, el mejor día y el total.
- Abajo: la lista día por día, con dónde trabajó, ingresos, gastos, ganancia y clientes atendidos.
- Se guarda con la partida (los últimos 60 días). Las partidas viejas empiezan con el libro vacío.

## Las temporadas se ven en la calle (duodécima entrega)
- **Feria de Bucaramanga**: banderines de colores cruzan la calle de fachada a fachada.
- **Semana Santa**: banderines morados y blancos.
- **Temporada del bacalao (skrei) en Noruega**: secaderos de madera con bacalao colgando, junto al muelle.
- La decoración se pone el primer día de la temporada y se quita cuando termina. Todo es una sola malla, así que casi no cuesta FPS.
- Para verla rápido: `tests/capture_seasons.tscn` toma una captura de cada una.
- En el modo foto ahora también se ocultan los letreros de la carretilla, la caneca y las indicaciones del mayorista y la ferretería (los letreros pintados se quedan).

## Cuarta revisión del código (decimotercera entrega)
Una cuarta revisión probó lo agregado después de las primeras (temporadas, influenciadora, aseador, menús). Se corrigió:
- **Minijuego de reparar con mando**: A o Espacio cancelaban el minijuego después del primer acierto. Ahora cuentan como intento y solo B o Esc cancelan.
- **Pausa → Opciones → Cambiar teclas → Start**: el panel de teclas quedaba abierto escondido y se tragaba el siguiente Esc del juego. Ahora se cierra con las opciones.
- **Opciones**: al volver del panel de teclas, "Cambiar teclas" queda marcado (antes el mando no podía seguir).
- **Teclas del modo construir**: ya no se puede poner en "Modo construir" o en moverse una tecla que en el modo construir hace otra cosa (por ejemplo, la X vendía un mueble).
- **Rueda del ratón**: al cambiar teclas ya no se asigna la rueda, y en Opciones la rueda desplaza la página en vez de cambiar volúmenes.
- **El aseador ya no tapa la tabla**: la mirada del jugador lo atraviesa.
- **Temporadas**: en la casa o el local de Bucaramanga ya no sale la temporada de Noruega (y al revés). El resumen avisa de la temporada del lugar que se elige para mañana.
- **Unos 40 textos más** muestran la tecla que tenga el jugador (avisos "E: …", "Pulse B", el mapa con Tab, letreros del mayorista y la ferretería).
- **Resumen del día**: el botón "Siguiente día" se marca medio segundo después de aparecer, así un salto con A o Espacio no pasa el día sin querer.
- **Modo construir**: las tarjetas y pestañas ya no toman el foco, así la cruceta y A siguen funcionando después de usar el ratón.
- **Influenciadora**: si se va sin probar (fila llena o sin pescado fresco), un aviso dice por qué. Con precios muy altos publica una mala reseña.
- **Pruebas automáticas**: ya no tocan la partida guardada ni las opciones del jugador.
- Detalles menores:
  - Una mancha a medio limpiar sigue igual al día siguiente.
  - Una tecla extra de fábrica (por ejemplo, la flecha arriba de "Avanzar") se puede usar en otra acción; se le quita a la primera.
  - La estimación de la duración de la partida cuenta los precios del mayorista en cada temporada (casa a las 15,2 h, Noruega a las 22 h).

## Tres partidas guardadas (decimocuarta entrega)
- El menú principal tiene **Cargar partida**: muestra las tres ranuras con el día, el dinero y el lugar de cada partida.
- **Continuar** abre la partida que se jugó por última vez.
- **Nueva partida**: si ya hay partidas, se elige dónde empezar. Reemplazar una partida pide confirmación ("No" está marcado).
- Desde **Cargar partida** también se puede **borrar** una partida, con confirmación.
- La partida que ya tenían pasa sola a la ranura 1 la primera vez que abren el juego.
- Para la nube de Steam: los archivos ahora son `partida_1.json`, `partida_2.json` y `partida_3.json` (ver [STEAM.md](../STEAM.md)).

## Récords y logros nuevos (decimoquinta entrega)
- El resumen del día muestra la ganancia de **ayer** al lado de la de hoy, y avisa **"¡Nuevo récord!"** cuando es su mejor día (desde el tercer día).
- Tres logros nuevos (ahora son 16):
  - **Semana redonda**: ganar dinero siete días seguidos. Los días en casa no cuentan ni cortan la racha.
  - **Día de récord**: ganar $300 o más en un solo día.
  - **Fiestero**: vender 30 pescados durante la Feria de Bucaramanga.
- En Steamworks hay que crear también estos tres (nombres en [STEAM.md](../STEAM.md)).

## Quinta revisión del código (decimosexta entrega)
Una quinta revisión probó lo último (partidas, libro de cuentas, decoración y los arreglos anteriores). Se corrigió:
- **Teclas guardadas**: si intercambiaban dos teclas (por ejemplo, la E y la R entre "usar" y "ñapa"), al volver a abrir el juego "usar" perdía el clic izquierdo. Ahora las teclas quedan iguales siempre.
- **Libro de cuentas con domicilios**: los domicilios a medio entregar se cobran antes del resumen, así el libro y los récords anotan lo mismo que el resumen.
- **Resumen del día**: tocar Espacio o A varias veces al aparecer ya no pasa el día. Si abren el mapa encima, el resumen no le quita el foco.
- **Partidas**:
  - Al reemplazar una partida no queda ni su copia de respaldo.
  - La partida vieja pasa a una ranura libre aunque la 1 esté ocupada, o aunque solo quede su copia.
  - "Continuar" salta las partidas dañadas.
  - Con solo partidas dañadas, "Cargar partida" sigue a mano para borrarlas.
- **El ayudante ya no tapa la tabla** (igual que el aseador).

## El juego para Windows (entrega final)
- Claude exportó el **juego completo** y la **demo** para Windows y se los mandó en dos `.zip` (37 MB cada uno). Cada uno trae el `.exe` y un `LEEME.txt` con las instrucciones.
- Se abren con doble clic, sin instalar nada. Como el `.exe` no está firmado, Windows puede decir "Windows protegió su PC": **Más información → Ejecutar de todas formas**.
- Antes de mandarlos, se probó que el juego exportado abre la calle y la pescadería sin errores, y que el `.exe` lleva el ícono del pez.
- Para exportarlos ustedes mismos más adelante: [EXPORTAR.md](../EXPORTAR.md).

## Qué NO se pudo hacer desde aquí
- **Descargar packs CC0** (Kenney y otros): el sistema de permisos de este entorno bloqueó la descarga, porque había que simular un navegador. Ustedes los pueden bajar en un minuto desde su navegador y agregarlos siguiendo [MODELOS_3D.md](../MODELOS_3D.md). Si los suben a GitHub, yo los conecto.
- **Probar en el PC mínimo y medir los FPS**: solo lo pueden hacer ustedes.
- **Cuenta de Steamworks, App ID, página de la tienda y tráiler**: son trámites suyos (ver [STEAM.md](../STEAM.md)).

## Qué verificó Claude
| Verificado | Cómo |
|---|---|
| ✅ 1.412 pruebas automáticas (133 nuevas): <ul><li>Sonido: archivos, volumen y silencio, música y ambiente según el lugar, sonidos de comprar, agarrar, escamar, vender, multas, botones y fin del día.</li><li>Accesibilidad: tamaño del texto, cambiar teclas (guardar, cargar, choques, ratón, teclas de fábrica, panel) y trabajar con un clic.</li><li>Steam: los logros se envían y el juego funciona sin Steam.</li><li>Demo: zonas y casa bloqueadas, fin en el día 7.</li><li>Exportación, ícono y OpenGL.</li><li>Arte: personas que caminan, pescadero, vendedores, pescado, modelos 3D opcionales.</li><li>Créditos con la licencia de Godot.</li></ul> | `tests/test_runner.tscn` |
| ✅ Capturas del menú, opciones, cambiar teclas, créditos, la pescadería con el ayudante, Noruega y la plaza con el arte nuevo | Capturas por software |
| ❌ **No verificado**: cómo **suenan** (no puedo escuchar), los FPS reales en sus PC y el `.exe` en Windows | Eso lo dicen ustedes |

## Cómo probarlo
1. En GitHub Desktop: **Fetch origin** y elijan la rama `fase-9`.
2. **F5**: en el menú principal ya suena la cumbia. Revisen **Opciones** (volumen, texto, cambiar teclas) y **Créditos**.
3. Jueguen un día: escuchen el cuchillo, la caja registradora, los clientes y la calle. Pulsen **V** para ver al pescadero.
4. **F6** en `world/zones/noruega.tscn` para oír el puerto y la música nórdica.
5. Opcional, el `.exe`: sigan [EXPORTAR.md](../EXPORTAR.md).

## Lista de pruebas (marque ✅ o ❌)

```
SONIDO
1.  [ ] En el menú suena música; los botones hacen clic
2.  [ ] En la calle se oye el ambiente; en la plaza, gente; en Noruega, olas y gaviotas
3.  [ ] Escamar, cortar, empacar, vender, comprar hielo y lanzar tienen sonido
4.  [ ] Los volúmenes de Opciones funcionan (música en 0 = sin música)

ARTE
5.  [ ] Los clientes son personas que caminan moviendo brazos y piernas
6.  [ ] En la fila miran la carretilla (o la caja en la pescadería)
7.  [ ] Con V veo a mi pescadero (delantal, botas, gorra)
8.  [ ] Los pescados tienen cola, aleta y ojos; las postas y filetes se ven como carne

ACCESIBILIDAD
9.  [ ] Cambio el tamaño del texto y los menús se agrandan
    [ ] Si cambio una tecla, la ayuda de abajo (F1) muestra la tecla nueva
    [ ] Al vender sale el dinero flotando ("+$") y cada día empieza con un fundido
    [ ] F10 oculta la interfaz y F12 guarda una captura (el aviso dice dónde)
    [ ] (Si tienen mando) Juego y modo construir funcionan con el mando
    [ ] (Si tienen mando) En los menús A acepta y B vuelve; puedo empezar una partida solo con el mando
    [ ] Con el tamaño de la interfaz al 140 %, Opciones y el resumen del día se pueden usar (se desplazan)
    [ ] En la pescadería contrato al aseador: va solo a las manchas del piso y las limpia
    [ ] Después de unos días, Esc → Cuentas muestra la gráfica y la lista de cada día
    [ ] En la Feria (día 15) la calle tiene banderines de colores; en Semana Santa (día 36), morados y blancos
    [ ] Mi partida de antes aparece en "Cargar partida" (ranura 1); empiezo otra en la ranura 2 y Continuar abre la última que jugué
10. [ ] Apago "Mantener clic para trabajar" y con un clic escamo sin mantener
11. [ ] Cambio una tecla (por ejemplo, saltar) y funciona; "Teclas de fábrica" la devuelve

LANZAMIENTO
12. [ ] Menú principal → Créditos muestra el equipo y la licencia de Godot
13. [ ] El ícono del pez aparece en la ventana del juego
14. [ ] (Opcional) Exporto el .exe y lo abro en otra computadora
15. [ ] (Opcional) Mido los FPS con F3 en el PC más débil
```

## Preguntas para el equipo
1. ¿Los sonidos y la música les gustan o les cansan? ¿Cuál cambiarían?
2. ¿Prefieren seguir con el arte hecho con figuras o agregar packs CC0 (Kenney)?
3. ¿Ya empezaron con Steamworks? ¿Necesitan ayuda con los textos de la página de la tienda?
4. **FPS en sus PC**: con el `.exe` es fácil medirlo. Es lo último que falta para saber si cumple los requisitos mínimos.

## Siguiente paso
Con la Fase 9 se completa la hoja de ruta. Lo que sigue depende de ustedes:
- **Si agregan packs CC0**: los conecto y ajusto escalas y colores.
- **Si miden los FPS**: optimizo lo que haga falta para la GTX 1050.
- **Para Steam**: textos de la página de la tienda en español e inglés, la lista de capturas, la descripción del tráiler y la revisión de los logros en Steamworks.
- **Después de las pruebas con jugadores**: corrección de errores y balance fino con sus comentarios. Luego, Acceso Anticipado o 1.0.
