# Fish Business Simulator

Simulador de pescadería en primera y tercera persona para PC (Steam), hecho con **Godot 4.7.2**. Empiezas con una carretilla en las calles del Área Metropolitana de Bucaramanga y terminas con tu propia pescadería, tu casa y una empresa que llega hasta Noruega.

## Estado
**Versión 1.0.0, candidata a lanzamiento** (Fase 23). El juego está completo: el primer acto en las calles de
Bucaramanga (de la carretilla a la pescadería) y el segundo en Noruega (de una banda en una finca a la mayor empresa
del país), en español e inglés, con mando, Steam Deck y opciones de accesibilidad. El lanzamiento está pensado para
septiembre de 2027 y la demo para el Steam Next Fest de junio de 2027.

| Fases | Qué | Estado |
|---|---|---|
| 0 a 9 | Diseño, la carretilla, la economía, el local, la pescadería, la expansión y el pulido | ✅ |
| 10 a 12 | Acceso Anticipado: mando, Steam Deck, arte "barrio alegre" y calidad | ✅ |
| 13 a 16 | El segundo acto en Noruega y la versión 1.0 | ✅ |
| 17 a 23 | De la beta a la candidata (modo autónomo, con jugadores y jurado simulados) | Ver [docs/ROADMAP.md](docs/ROADMAP.md) |

**Lo que falta para publicar** es del dueño y cabe en una página: [docs/TAREAS_DEL_DUENO.md](docs/TAREAS_DEL_DUENO.md).

## Cómo jugar la versión actual
**Sin Godot:** abra `FishBusinessSimulator.exe` de `marketing/paquete_steam/builds/FishBusinessSimulator.zip`
(la demo: `FishBusinessSimulatorDemo.zip`).

**Con Godot (para revisar el proyecto):**
1. Instale **Godot 4.7.2** estándar (no .NET).
2. Clone este repositorio con GitHub Desktop y elija la rama de la fase más alta.
3. En Godot: **Importar** → `project.godot` → **F5**.
4. Para probar una parte suelta, abra su escena y pulse **F6**. Es una "prueba rápida": da $5.000 y reputación 4.5 de prueba, y no guarda.

Instrucciones detalladas en [docs/COMO_REVISAR.md](docs/COMO_REVISAR.md).

## Estructura del proyecto
| Carpeta | Contenido |
|---|---|
| `autoload/` | Sistemas globales: opciones y controles (`Settings`), partida, dinero y reloj (`GameState`), sonido (`Audio`) y Steam (`SteamService`) |
| `audio/` | Efectos, ambientes y música (originales, generados con `tools/audio/generar_sonidos.py`) |
| `data/` | Balance, especies, zonas, tipos de cliente, herramientas, locales, muebles, empleados, misiones y logros (`.tres`, editables en Godot) |
| `fish/` | Pescado (frescura, preparación) y pedidos |
| `npc/` | Clientes, inspector sanitario y ladrón |
| `systems/` | Reglas de venta (`economy.gd`) y partida guardada (`save_game.gd`) |
| `player/` | Jugador, cámaras e interacción |
| `props/` | Objetos: bloques de prueba, objetos agarrables, interruptor |
| `ui/` | Menú principal, pausa, opciones, libro de cuentas, HUD y estilo visual |
| `world/` | Ciclo del día (`day_site.gd`), zonas (`zones/`), carretilla, tabla, pizarra, mayorista, ferretería, caneca, clientes, eventos, sol y clima |
| `world/renovation/` | Locales: escenas, objetos de renovación, paredes para pintar y tablero |
| `world/build/` | Modo construir: cámara, rejilla, vista previa, muebles colocados |
| `world/shop/` | Pescadería abierta: inventario, clientes que caminan por el local, teléfono, ayudante, aseador, canasta de domicilios, manchas e inspector |
| `world/tycoon/` | El segundo acto: la finca y la planta en Noruega, las líneas, las máquinas, la flota y la exportadora |
| `tools/` | Simulador de economía (`economy_report.tscn` → `docs/balance/SIMULACION.md`), duración de la partida (`campaign_report.tscn`), capturas para Steam (`tools/marketing/`) y generador de sonidos (`tools/audio/`) |
| `translations/` | Textos en español e inglés (`textos.csv`) |
| `tests/` | Pruebas automáticas, herramientas de capturas y los robots que juegan (`bot_primera_hora`, `bot_campaign`, `bot_tycoon`, con los seis perfiles de `tests/perfiles.gd`) |
| `docs/` | Diseño, decisiones, hoja de ruta, guías y fases |
| `marketing/` | Todo lo de Steam: `marketing/paquete_steam/` (guía paso a paso, imágenes, tráiler, capturas, exportaciones, SteamPipe, Next Fest y borradores). Godot no lo importa ni lo exporta |

## Pruebas automáticas (para desarrolladores)
```bash
godot --headless --path . --import
godot --headless --path . res://tests/test_runner.tscn
# Simular días completos con un jugador robot (balance): <días> <segundos por pedido>
godot --headless --fixed-fps 60 --path . res://tests/bot_day.tscn -- 3 5 barrio
# Rendimiento (con pantalla): llamadas de dibujo y tiempo de scripts en una escena llena
godot --path . res://tests/benchmark.tscn -- plaza 30
# Duración de la partida completa (escribe docs/balance/PARTIDA_COMPLETA.md)
godot --headless --path . res://tools/campaign_report.tscn -- 20
# Solo una batería de pruebas (más rápido)
godot --headless --path . res://tests/test_runner.tscn -- fase23_
# Simulador rápido de economía (escribe docs/balance/SIMULACION.md)
godot --headless --path . res://tools/economy_report.tscn -- 150
```

## Documentos
| Archivo | Para qué |
|---|---|
| [docs/GDD.md](docs/GDD.md) | Diseño completo del juego |
| [docs/DECISIONES.md](docs/DECISIONES.md) | Decisiones tomadas |
| [docs/ROADMAP.md](docs/ROADMAP.md) | Fases y estimaciones |
| [docs/COMO_REVISAR.md](docs/COMO_REVISAR.md) | Cómo probar y reportar (**empiece aquí**) |
| [docs/fases/](docs/fases/) | Entregas y listas de pruebas de cada fase |
| [docs/balance/BALANCE.md](docs/balance/BALANCE.md) | Hoja de balance: números, zonas, clientes y ritmo de progreso |
| [docs/ASSETS.md](docs/ASSETS.md) | Dónde conseguir modelos y sonidos gratuitos |
| [docs/MODELOS_3D.md](docs/MODELOS_3D.md) | Cómo agregar modelos 3D gratuitos (CC0) al juego |
| [docs/EXPORTAR.md](docs/EXPORTAR.md) | Cómo crear el .exe de Windows (juego completo y demo) |
| [docs/STEAM.md](docs/STEAM.md) | Qué está listo para Steam y qué pasos faltan |
| [marketing/paquete_steam/GUIA_PASO_A_PASO.md](marketing/paquete_steam/GUIA_PASO_A_PASO.md) | Cada pantalla de Steamworks, con lo que se copia y lo que se sube |
| [docs/TAREAS_DEL_DUENO.md](docs/TAREAS_DEL_DUENO.md) | Lo que le queda al dueño para publicar (una página) |
| [docs/NOTAS_VERSION.md](docs/NOTAS_VERSION.md) | Notas de la versión |
| [docs/PRUEBAS_JUGADORES.md](docs/PRUEBAS_JUGADORES.md) | Cómo hacer una prueba de una hora con personas |
| [docs/TIENDA_STEAM.md](docs/TIENDA_STEAM.md) | Textos de la página de Steam (español e inglés), capturas y guion del tráiler |
| [docs/PROMPT_MAESTRO.md](docs/PROMPT_MAESTRO.md) | Prompt para continuar el proyecto con una IA |
| [docs/CREDITOS.md](docs/CREDITOS.md) | Créditos y licencias |
