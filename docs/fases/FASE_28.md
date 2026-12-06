# Fase 28: la segunda candidata

> Última fase de `docs/PROMPT_FASES_24_A_28.md`. Rama `fase-28`, que sale de `fase-27` y une las Fases 23 (cerrada con
> su jurado), 24 (el ritmo) y 27 (caras y Girón); las 25 y 26 ya venían en la 27. Las reglas de siempre: pruebas en
> verde con pruebas nuevas para lo nuevo, todas las vistas bajo 450 llamadas de dibujo, las partidas de las Fases 10 a
> 27 cargan, textos en español e inglés, solo licencias CC0, CC-BY u OFL, contenido congelado. Todo lo que se mide con
> "jugadores" o "jurado" es **simulado** (robots y agentes que no hicieron el trabajo).

## Resumen para el dueño

**Estado: en curso.**

## Pasos

| Paso | Qué | Cómo se sabe que está hecho |
|---|---|---|
| 0 | Rama, uniones (23, 24 y 27) y plan | Este documento; la batería completa sobre la unión |
| 1 | **Partidas de las Fases 17 a 27**: un robot juega 8 días del primer acto y 4 de la finca con el código de cada fase, y se guardan en `tests/datos/partidas_faseN/`; la prueba de carga pasa de "10 a 16" a "10 a 27" | `tests/fase28_tests.gd` |
| 2 | **Regresión completa**: todas las pruebas, las llamadas de dibujo de todas las vistas, los seis perfiles en los dos actos | Los números en "Mediciones" |
| 3 | **El material de la tienda una sola vez con el código final** (P-83: la toma "Then cross the ocean", las capturas 04, 05 y 07, menos carretilla, las caras y Girón) | `docs/beta/medidas/fase28/material_tienda.md`; rama `fase-28-tienda` unida |
| 4 | **Notas de la versión** y el número de archivo 1.0.0.3 | `docs/NOTAS_VERSION.md`, `export_presets.cfg` |
| 5 | **Exportaciones y zip** del juego y la demo en el repositorio (D-415), con su prueba de humo | `marketing/paquete_steam/builds/` |
| 6 | **El paquete de Steam al día** y **la lista final del dueño** (6 tareas, menos de 3 horas sin la prueba con personas, que es obligatoria antes del 10 de mayo de 2027) | `docs/TAREAS_DEL_DUENO.md` |

## Lo hecho

### Paso 0
- `fase-28` sale de `fase-27` (f6b6c20) y une `fase-23` (5dcce60: el cierre con el jurado; conflicto en
  `PROBLEMAS.md`, se quedan todas las filas) y `fase-24` (conflictos en `DECISIONES.md` y `tests/test_runner.gd`: las
  dos listas juntas).
- La batería completa sobre la unión: **4.607 OK y 1 fallo**: una prueba de la Fase 13 pedía que la finca fuera la
  última misión del primer acto, y D-431 pone metas chicas después (a propósito, para que nunca la tapen). La prueba
  ahora pide lo que importa: la finca es la última que guía y después solo hay metas chicas de contar.

### Paso 1
- Con el código de la cabeza de cada rama, de la `fase-17` a la `fase-27`, un robot jugó 8 días del primer acto (guarda
  cada noche en modo `estres`; queda en la plaza, día 8) y otro, 4 días de la finca (día 60, en Noruega). Las 22
  partidas están en `tests/datos/partidas_fase17/` a `partidas_fase27/` (32 KB por fase).
- `tests/fase28_tests.gd`: **las 43 partidas de las Fases 10 a 27 (18 fases) cargan** con su día y su plata, tienen su
  lugar, se vuelven a guardar en la versión 4 y vuelven a cargar iguales; las dos de la Fase 27 abren su escena (la
  plaza y la finca). La prueba de la Fase 17 (10 a 16) sigue igual.

### Paso 4
- Las notas de la versión dicen lo nuevo para el jugador (se les nota en la cara, Girón, la tarjeta de la fila, cerrar
  el día a mitad) y, para el equipo, qué cambió en las Fases 24 a 28. La versión sigue siendo 1.0.0; el archivo de
  Windows pasa a 1.0.0.3 (D-432).

## Mediciones (simuladas)

### Llamadas de dibujo (Paso 2)

Con el código de `3ce2815`, 1280×720, calidad media, cada zona llena (`tests/benchmark.tscn`) y la finca con 8 líneas
y 32 operarios (`tests/medir_finca.tscn`). El límite es 450 y **todas quedan por debajo**; la más alta es 405.

| Vista | Llamadas de dibujo | Objetos |
|---|---|---|
| Barrio (calle y local) | 260 | 1.145 |
| Plaza de mercado | 272 | 1.461 |
| Girón | 246 | 1.456 |
| Floridablanca | 238 | 1.456 |
| Noruega (el pueblo) | 223 | 1.102 |
| Finca: galpón / nave / planta | 246 / 172 / 388 | 977 / 899 / 1.024 |
| Finca: complejo / patio / patio al galpón | 252 / 389 / 405 | 892 / 1.041 / 975 |
| Finca: desde afuera / muelle / exportadora / desde arriba | 391 / 84 / 97 / 359 | 961 / 657 / 675 / 1.038 |

### Los seis perfiles en los dos actos (Paso 2)

Los cuatro perfiles que no mide la Fase 24 jugaron con el código de `3ce2815` (ya con las metas chicas de D-431; sin
las de D-434 a D-437, que solo agregan metas de contar). La novata y el jugador de simuladores son las partidas de
comprobación de la Fase 24 (el mismo juego, con todas las metas). Registros en `docs/beta/perfiles/fase28/` y
`docs/beta/perfiles/fase24/`. **Cero errores del motor y cero avisos en las doce partidas**; los seis llegan al final
del segundo acto.

| Perfil | Primer acto: termina | Tramos de más de 30 min (primer acto) | Segundo acto: el final | Tramos de más de 30 min antes del final |
|---|---|---|---|---|
| Novata casual | 15:51 horas, día 84 | 57, 38, 58 y 31 (ahorrando; P-89) | 9:23 | ninguno |
| Jugador de simuladores | 9:33 horas, día 57 | ninguno | 8:29 | ninguno |
| Completista | 10:16 horas, día 59 | 32 y 33 | 8:57 | 37 (hasta la temporada del cangrejo real) |
| Solo mando | 10:48 horas, día 62 | 54 (hasta el puerto de Bergvik) | 8:57 | 35 y 34 |
| Steam Deck | 11:12 horas, día 63 | 34 y 37 | 9:15 | 30 y 35 |
| Impaciente | 16:25 horas, día 98 | 30, 78, 43, 80, 56 y 31 | 8:29 | 34 y 32 |

- El impaciente deja ir uno de cada cuatro clientes a propósito: es el más lento del primer acto y tiene 44 atascos de
  más de 2 minutos (en la Fase 17 eran 85 y no terminaba el acto en 20 horas). La meta de ritmo de la Fase 24 era
  solo para la novata y el jugador de simuladores; los tramos de los otros cuatro quedan anotados, no se arreglan
  (contenido congelado; D-438).
- En el segundo acto el robot de la finca juega casi igual con cualquier perfil (las mismas decisiones de compra), por
  eso el completista y el solo mando llegan al final a la misma hora.
