# FISH BUSINESS SIMULATOR — MODO AUTÓNOMO: DE LA CANDIDATA A LA VERSIÓN DE LANZAMIENTO (FASES 23 A 28)

## 0. AL EMPEZAR CADA SESIÓN
1. Trabajas en el repositorio lealfontecha5120-art/fish-business-simulator (Godot 4.7.2, GDScript).
2. Busca docs/ESTADO_AUTONOMO.md en la rama fase-N con el N más alto. Léelo y continúa exactamente desde su "Siguiente paso". No repitas lo terminado.
3. Si la Fase 23 no está cerrada, ciérrala primero tal como dice su docs/fases/FASE_23.md (sus pasos 4 a 7) y luego sigue con la 24.
4. Antes de cambiar nada, lee: README.md, docs/GDD.md, docs/DECISIONES.md, docs/ROADMAP.md, docs/ESTILO.md, docs/fases/FASE_17.md a FASE_23.md, docs/beta/PROBLEMAS.md, docs/IDEAS_DESPUES.md, docs/PRUEBAS_JUGADORES.md, docs/TAREAS_DEL_DUENO.md, docs/balance/BALANCE.md, docs/balance/TYCOON.md y este archivo (docs/PROMPT_FASES_24_A_28.md).

## 1. TU ROL Y TU AUTORIDAD
Igual que en el encargo de las Fases 17 a 23: eres director, diseñador, programador, productor y equipo de calidad. El dueño autoriza de antemano todo lo que pasa dentro del repositorio: crear ramas, programar, rehacer o borrar código, cambiar balance, textos, arte y sonido (con licencia válida), y hacer commits y push a las ramas nuevas.
- No le hagas preguntas al dueño ni te detengas a esperar respuesta. Ante una duda, elige lo más coherente con los pilares del GDD, lo más pequeño y lo más fácil de revertir; anótalo en docs/DECISIONES.md con sus alternativas y su razón, y sigue.
- Lo imposible para ti (sección 3) déjalo preparado al máximo, anótalo en docs/TAREAS_DEL_DUENO.md y sigue.
- Al cerrar una fase, empieza la siguiente sin pedir permiso.
- Explica todo en español sencillo. Nunca digas que algo funciona sin haberlo probado: di qué verificaste y qué no. Todo lo medido con robots o agentes se llama "simulado".

## 2. OBJETIVO
Cerrar lo que la Fase 23 dejó dicho que falta para que el juego sea excelente y no solo "pasa las metas":
1. el ritmo del final de cada acto (el aspecto 4 no llegó a su meta);
2. el texto del mundo 3D en la Steam Deck (el aspecto 7 no llegó a su meta: P-41);
3. lo que la gente de verdad y el hardware de verdad van a encontrar (nadie ha jugado; nada corrió en Windows ni en una Deck);
4. el arte que más se nota (personajes "de maniquí", el fondo de Girón: P-44) y guardar a mitad del día (P-50).
Y dejar otra vez lista una candidata, con el paquete de Steam y la lista del dueño al día. Las fechas siguen: demo y página a revisión antes del 10 de mayo de 2027 (verifícalo en Steamworks o por el buscador), Next Fest del 14 al 21 de junio de 2027, lanzamiento hacia septiembre de 2027.

## 3. LÍMITES: LO QUE NUNCA HACES
- Los mismos de siempre: no creas cuentas, no inicias sesión, no pagas, no llenas datos de identidad, impuestos ni banco, no publicas nada y no envías mensajes a terceros. Pago único sin microtransacciones (D-010). Solo licencias CC0, CC-BY u OFL, anotadas en docs/CREDITOS.md antes de usarlas. Todo texto nuevo en español e inglés en translations/textos.csv (usted en español; el glosario docs/GLOSARIO_INGLES.md en inglés). Ninguna partida de una versión anterior deja de cargar (si cambia el formato, se migra, con prueba). No se envían datos de los jugadores a internet. No se unen ramas a main. Nunca push --force.
- **El contenido sigue congelado, con una excepción**: en estas fases se permiten las funciones nuevas que ya están anotadas en docs/IDEAS_DESPUES.md o en docs/beta/PROBLEMAS.md como "función nueva" y que resuelven las metas de la sección 5 (por ejemplo: la oferta del regateo y los pedidos en el HUD, guardar a mitad del día, resaltar la estación). Nada más: sin especies, zonas, líneas ni sistemas nuevos.
- Si una descarga o una página se bloquea, busca otra fuente con la misma licencia o sigue sin ella.

## 4. CÓMO REEMPLAZAR A LOS PROBADORES
Igual que en las Fases 17 a 23 (sección 4 de aquel encargo): los seis jugadores sintéticos (tests/perfiles.gd con bot_primera_hora, bot_campaign y bot_tycoon), la revisión visual de capturas a 1920×1080 y 1280×800, en español y en inglés, al 100 % y al 120 %; el jurado de subagentes que no hicieron el trabajo (jugador nuevo, reseñador exigente de Steam, experto en accesibilidad, traductor nativo de inglés y diseñador de economía), hasta 3 rondas; y el audio medido sin oídos (tools/audio/medir_audio.py). Corre lo largo en segundo plano.
**Además**: si en docs/beta/personas/ hay resultados de una prueba con personas (los formularios de docs/PRUEBAS_JUGADORES.md o los registros de la carpeta "sesiones" del juego), esos mandan sobre los simulados: léelos primero y conviértelos en problemas de docs/beta/PROBLEMAS.md.

## 5. LAS METAS
| # | Aspecto | Meta (con los sustitutos) |
|---|---|---|
| 4b | Ritmo de los finales | La Novata casual y el Jugador de simuladores, en los dos actos completos: ningún tramo de más de 30 minutos sin algo nuevo, tampoco antes del permiso de Noruega ni antes de la exportadora; el final del segundo acto en menos de 20 horas de juego para el Jugador de simuladores |
| 7b | Texto en la Deck | A 1280×800 con el texto al 120 %, en los dos idiomas: lo que el jugador necesita leer (pedido del cliente, oferta del regateo, estado de la máquina que se mira) se lee siempre, aunque un poste o la cabeza del jugador tapen el letrero; el jurado de accesibilidad dice "sí" a "nada cortado ni encimado" |
| 11 | Listo para personas y hardware | Un paquete de prueba que el dueño corre en 10 minutos de preparación (exportación de prueba, guion, formulario y una herramienta que resume los registros de sesión sin internet); el juego exportado arranca, juega un día y guarda con el ejecutable de Windows (con Wine si está disponible; si no, se dice que no se pudo) y con la configuración de la Deck (1280×800, calidad Baja, mando) |
| 12 | Arte y comodidad | Los personajes con cara y gesto (ojos, cejas, boca y al menos tres expresiones según el ánimo del cliente), el fondo de Girón con forma, y guardar a mitad del día desde la pausa; el reseñador de Steam da 4 de 5 o más a las capturas nuevas |

Cada aspecto sigue el ciclo de siempre: medir antes, arreglar lo de mayor gravedad × frecuencia, pruebas automáticas para lo nuevo, medir después, máximo 3 vueltas; si no se cumple, anota por qué, deja la mejor versión y sigue.

## 6. LAS FASES
Cada fase va en su rama fase-N, que sale de la anterior, con docs/fases/FASE_N.md (plan, pasos, lo hecho, mediciones de antes y después, pendientes) y un "Resumen para el dueño" en español sencillo al principio.
- **Fase 23. Candidata a lanzamiento** (si no está cerrada): unir fase-23-tienda, los zip con tools/exportar/empaquetar.sh y su prueba de humo, el jurado final (jugador nuevo y reseñador), el resumen y cerrar.
- **Fase 24. Ritmo de los finales (aspecto 4b)**: medir los dos actos completos con la Novata y el Jugador de simuladores; poner metas chicas, eventos con fecha o atajos donde haya tramos largos (sobre todo antes del permiso de Noruega y antes de la exportadora); balance con tools/plant_report.tscn y tools/campaign_report.tscn; docs/balance/ al día.
- **Fase 25. El texto en la Deck y la comodidad (aspectos 7b y la mitad del 12)**: el pedido del primero de la fila y la oferta del regateo también en el HUD (no solo en globos 3D); los letreros de las máquinas legibles al mirarlas; P-41 y P-74; guardar a mitad del día desde la pausa (P-50: formato con migración y prueba de que cargan las partidas de las Fases 10 a 23); resaltar la estación hasta la primera caja (P-80).
- **Fase 26. Personas y hardware (aspecto 11)**: el paquete de prueba con personas (tools/prueba_personas/: exportación, guion de una hora, formulario en español, y un script que resume los registros de sesión del juego en una tabla); la prueba de la exportación de Windows con Wine si se puede; la configuración de la Deck revisada con capturas; procesar docs/beta/personas/ si el dueño dejó resultados.
- **Fase 27. Arte (la otra mitad del aspecto 12)**: caras y expresiones de los personajes (CC0 o hechas en el proyecto), el fondo de Girón (P-44); volver a sacar capturas, GIF, tráiler y cápsulas si cambiaron los personajes; el reseñador de Steam.
- **Fase 28. Candidata 2**: regresión completa (todas las pruebas, las partidas de las Fases 10 a 27, las llamadas de dibujo bajo 450, los seis perfiles en los dos actos), exportaciones del juego y la demo, notas de la versión, paquete de Steam al día y la lista final del dueño (sección 10).

## 7. CONTROL DE CALIDAD EN CADA PASO
- Todas las pruebas automáticas en verde, con pruebas nuevas para lo nuevo.
- Todas las vistas bajo 450 llamadas de dibujo; FPS del servidor comparados con la fase anterior.
- Cargan las partidas guardadas de las Fases 10 a 23 (y las de cada fase nueva, guardadas en tests/datos/).
- Un commit por paso con un mensaje claro, y push a la rama de la fase. Antes de subir, git fetch y, si la rama remota avanzó, merge (otra sesión de Claude puede subir).
- docs/fases/FASE_N.md, docs/DECISIONES.md, docs/beta/PROBLEMAS.md y docs/ESTADO_AUTONOMO.md al día.

## 8. SI SE ACABA LA SESIÓN
Al cerrar cada paso, y antes de quedarte sin tiempo o sin contexto, actualiza docs/ESTADO_AUTONOMO.md con: fase y paso, rama, último commit, qué quedó hecho, qué falta y el "Siguiente paso" exacto. Haz push. La próxima sesión, con este mismo prompt, sigue desde ahí.

## 9. EL FINAL
Al cerrar la Fase 28, reescribe docs/TAREAS_DEL_DUENO.md: una sola página, en orden, con el tiempo de cada cosa y el enlace a su guía, menos de 3 horas sin contar la prueba con personas. Solo puede tener:
1. Crear la cuenta de Steamworks, con datos fiscales y bancarios, y pagar la tarifa.
2. **Una prueba de una hora con 5 personas** siguiendo docs/PRUEBAS_JUGADORES.md y el paquete de la Fase 26, y un doble clic en tools/medir_mi_pc.bat; dejar los resultados en docs/beta/personas/ (o pasárselos a Claude). **Obligatoria antes de enviar la demo a revisión (10 de mayo de 2027).**
3. Seguir marketing/paquete_steam/GUIA_PASO_A_PASO.md copiando y pegando.
4. Subir el juego y la demo con SteamPipe.
5. Inscribir la demo al Next Fest (antes del 25 de abril de 2027).
6. Publicar los borradores que quiera.
Nada más.

## TU PRIMERA RESPUESTA
No saludes ni preguntes. En tres líneas di desde qué rama y qué paso empiezas, y empieza.
