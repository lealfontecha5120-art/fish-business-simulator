# Fase 12: calidad para el Acceso Anticipado

**Estado**: 🚧 en curso.
**Rama**: `fase-12` (sale de `fase-11`, aprobada por el equipo). No se une a `main`, `fase-10` ni `fase-11`.
**Objetivo**: subir la calidad del juego hasta dejarlo listo para salir en **Acceso Anticipado** en Steam (sin publicar nada).
**Decisiones**: `docs/DECISIONES.md`, desde D-171, con las alternativas de cada una.

## Reglas de la fase
- Prioridades al decidir: 1) cero cierres inesperados y cero partidas perdidas o dañadas; 2) que un jugador nuevo entienda y se divierta en la primera hora; 3) coherencia con `docs/GDD.md` y `docs/ESTILO.md`; 4) 60 FPS en calidad Media a 1080p en una GTX 1050; 5) la solución más pequeña.
- Cada paso cierra con: pruebas automáticas en verde (y pruebas nuevas para lo nuevo), la plaza llena dentro del límite de la Fase 11 (450 llamadas de dibujo) con los FPS medidos, un commit por paso y este archivo al día.
- Revisión de cada paso: jugar con el robot, capturas y registros; luego un subagente que no hizo el trabajo busca errores, regresiones, textos sin traducir o ilegibles, partidas viejas que no cargan y caídas de rendimiento. Se corrige y se repite (hasta 3 rondas); si algo queda peor, se vuelve atrás con git.
- Cambios de jugabilidad solo si mejoran claridad, comodidad o diversión, anotados en `docs/DECISIONES.md`. Números de balance solo en el Paso 5 y en `data/`.
- Todo texto nuevo en `translations/textos.csv`, en español y en inglés. Licencias solo CC0, CC-BY u OFL, en `docs/CREDITOS.md` antes de usarlas.
- No se hace: unir ramas, publicar o subir algo a Steam, usar assets de pago o con otras licencias, romper partidas de versiones anteriores (si cambia el formato, se migra), enviar datos de los jugadores a internet.

## Cómo se mide
- **Pruebas**: `godot --headless --path . res://tests/test_runner.tscn` (una batería a la vez: dos baterías en paralelo en copias del proyecto comparten la carpeta del usuario y se pisan los archivos de prueba).
- **Rendimiento**: `tools/arte/medir.sh` (la misma medición de la Fase 11: plaza "calle" y "llena", barrio; Forward+ y OpenGL; Media y Baja). Los FPS de verdad se miden en el PC del jugador con F3 (`docs/arte/medir_fps.md`).
- **Partida completa con el robot** (nuevo, `tests/bot_campaign.tscn`): juega desde la carretilla hasta la casa en las escenas de verdad, día por día, como un jugador normal (4 s por pescado), y escribe `docs/balance/PARTIDA_ROBOT.md` con el día y el dinero de cada etapa y dónde se atasca. Corre con el tiempo del juego acelerado ×4 (el robot y los clientes hacen lo mismo; solo termina antes).

PASO_0
