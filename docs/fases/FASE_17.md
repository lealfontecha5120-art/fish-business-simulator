# Fase 17: beta congelada y auditoría

> Primera fase del modo autónomo (fases 17 a 23, de "construido" a "excelente"). Rama `fase-17`, que sale de
> `fase-16`. Las reglas de siempre siguen: pruebas en verde, todas las vistas bajo 450 llamadas de dibujo, las
> partidas de las Fases 10 a 16 cargan, textos en español e inglés, solo licencias CC0, CC-BY u OFL, nada se publica
> ni se envía a internet, y no se une nada a `main`. Contenido congelado: no se agregan funciones grandes; las ideas
> nuevas van a `docs/IDEAS_DESPUES.md`.

## Resumen para el dueño

**Qué hace esta fase.** El juego queda como **beta**: no se le agrega nada grande, solo se busca lo que está mal. Como
no hay probadores, se usan sustitutos, y cada documento dice que son simulados:

- **Seis jugadores sintéticos** (robots con estilos distintos: una novata casual, un jugador de simuladores, un
  impaciente, uno que solo usa el mando, uno en una Steam Deck y un completista) juegan los dos actos en las escenas
  de verdad y anotan dónde se atascan, cuándo pasan más de 20 minutos sin nada nuevo, la plata, los errores y el
  rendimiento.
- **Una revisión visual completa**: una captura de cada pantalla y menú en dos tamaños (el de un PC y el de la Steam
  Deck), en español e inglés y con el texto al 100 % y al 120 %. Cada captura se mira y se anota lo que se ve mal.
- **Las 140 decisiones "por aprobar"** (D-171 a D-310) se revisan una por una: cada una queda "Revisada por Claude"
  con su prueba, o se revierte.
- **Un jurado** de revisores independientes (un jugador nuevo, un reseñador exigente de Steam, un experto en
  accesibilidad, un traductor nativo de inglés y un diseñador de economía).
- Todo termina en **`docs/beta/PROBLEMAS.md`**: la lista de problemas ordenada por gravedad × frecuencia, que las
  Fases 18 a 23 van a ir arreglando.

**Qué tiene que hacer usted ahora**: nada.

**Cómo va**: ver "Lo hecho" abajo y `docs/ESTADO_AUTONOMO.md`.

## Pasos

| Paso | Qué | Cómo se sabe que está hecho | Tamaño |
|---|---|---|---|
| 0 | Preparar: leer los documentos del proyecto, crear `docs/ESTADO_AUTONOMO.md` y este plan; la hoja de ruta con las Fases 17 a 23 | Los documentos existen y están subidos | Pequeño |
| 1 | **Beta congelada**: la versión pasa a `1.0.0-beta.1` (se ve en el menú, en el registro de la sesión y en el informe de errores, y en las exportaciones); partidas guardadas de las Fases 15 y 16 para las pruebas, y una prueba que carga las de las Fases 10 a 16 | Pruebas en verde; prueba de humo del juego y la demo | Pequeño |
| 2 | **Los seis perfiles** de jugador sintético sobre los robots que ya existen (`tests/bot_primera_hora`, `bot_campaign`, `bot_tycoon`), cada uno con su registro: minuto de la primera venta, cada atasco de más de 2 minutos y dónde, cada tramo de más de 20 minutos sin algo nuevo, curva de plata, errores, avisos, FPS del servidor y llamadas de dibujo | Una corrida corta de cada perfil escribe su registro | Grande |
| 3 | **Los dos actos con los seis perfiles** (las corridas largas en segundo plano) | Un registro completo por perfil en `docs/beta/perfiles/` | Grande (en segundo plano) |
| 4 | **Revisión visual completa**: cada pantalla, menú y momento clave a 1920×1080 y a 1280×800, en español e inglés, con el texto al 100 % y al 120 % | Hojas de capturas revisadas; lo ilegible, cortado, superpuesto, confuso o feo, anotado | Grande |
| 5 | **Las 140 decisiones "por aprobar"** (D-171 a D-310) | Cada una "Revisada por Claude" con su evidencia, o revertida con su motivo | Mediano |
| 6 | **Jurado independiente** (cinco papeles) sobre las capturas y los registros | Problemas con su gravedad, de cada jurado | Mediano |
| 7 | **`docs/beta/PROBLEMAS.md`** ordenado por gravedad × frecuencia, `docs/IDEAS_DESPUES.md`, las mediciones de línea base para las Fases 18 a 23 y el cierre | Los documentos y la línea base | Mediano |

## Mediciones de antes (línea base)
Se llenan en los Pasos 3, 4 y 7. Son las que las Fases 18 a 23 comparan para decir si mejoraron.

## Lo hecho

### Paso 0: preparar
- Leídos enteros al empezar: `README.md`, `docs/ROADMAP.md`, `docs/PROMPT_MAESTRO.md`, `docs/STEAM.md`,
  `docs/TRAILER.md`, `docs/balance/TYCOON.md` y `docs/fases/FASE_16.md`; de `docs/DECISIONES.md`, el encabezado, las
  últimas y la lista de las 140 "por aprobar" (se leen una por una en el Paso 5). `docs/GDD.md` (los pilares),
  `docs/ESTILO.md`, `docs/fases/FASE_12.md` a `FASE_15.md`, `docs/PRUEBAS_JUGADORES.md`, `docs/TIENDA_STEAM.md` y
  `docs/balance/BALANCE.md` se escribieron en las fases anteriores de esta misma sesión: se repasaron por sus
  secciones y se leen enteros en el paso que los usa (los perfiles, la revisión visual y la tienda).
- Lo que ya se ve para la lista de problemas (se confirma y ordena en el Paso 7):
  - `README.md` sigue en la Fase 10 ("Entregada, en pruebas", el `.zip` de la Fase 10) y dice que el sonido es
    generado, cuando desde la Fase 12 la mayoría es de Kenney.
  - El guion del tráiler (`docs/TRAILER.md`) termina en el puerto de Noruega y dice "Acceso anticipado": no muestra el
    segundo acto (la finca) ni la opción de salir como 1.0.
  - La medición de la Steam Deck y del PC mínimo sigue pendiente (necesita el equipo del dueño; la Fase 20 deja
    `tools/medir_mi_pc.bat`).
- Creados `docs/ESTADO_AUTONOMO.md` (dónde va el trabajo y el siguiente paso exacto) y este plan; la hoja de ruta
  tiene las Fases 17 a 23.

## Pendiente
- Pasos 1 a 7.
