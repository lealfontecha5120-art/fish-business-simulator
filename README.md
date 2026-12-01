# Fish Business Simulator

Simulador de pescadería en primera y tercera persona para PC (Steam), hecho con **Godot 4.7.2**. Empiezas con una carretilla en las calles del Área Metropolitana de Bucaramanga y terminas con tu propia pescadería, tu casa y una empresa que llega hasta Noruega.

## Estado
| Fase | Estado |
|---|---|
| 0. Diseño | ✅ Aprobada |
| 1. Base técnica (greybox) | ✅ Aprobada |
| 2. La carretilla | 🧪 Entregada, prueba de diversión ([lista de pruebas](docs/fases/FASE_2.md)) |
| 3. Economía, zonas y clientes | Siguiente |

## Cómo jugar la versión actual
1. Instale **Godot 4.7.2** estándar (no .NET).
2. Clone este repositorio con GitHub Desktop y elija la rama de la fase.
3. En Godot: **Importar** → `project.godot` → **F5**.

Instrucciones detalladas en [docs/COMO_REVISAR.md](docs/COMO_REVISAR.md).

## Estructura del proyecto
| Carpeta | Contenido |
|---|---|
| `autoload/` | Sistemas globales: opciones y controles (`Settings`), partida, dinero y reloj (`GameState`) |
| `data/` | Números de balance y especies de pescado (`.tres`, editables en Godot) |
| `fish/` | Pescado (frescura, preparación) y pedidos |
| `npc/` | Clientes |
| `systems/` | Reglas de venta (`economy.gd`) |
| `player/` | Jugador, cámaras e interacción |
| `props/` | Objetos: bloques de prueba, objetos agarrables, interruptor |
| `ui/` | Menú principal, pausa, opciones, HUD y estilo visual |
| `world/` | Calle, carretilla, tabla de cortar, pizarra, mayorista, llegada de clientes y prueba de rendimiento |
| `translations/` | Textos en español e inglés (`textos.csv`) |
| `tests/` | Pruebas automáticas y herramienta de capturas |
| `docs/` | Diseño, decisiones, hoja de ruta, guías y fases |

## Pruebas automáticas (para desarrolladores)
```bash
godot --headless --path . --import
godot --headless --path . res://tests/test_runner.tscn
# Simular días completos con un jugador robot (balance): <días> <segundos por pedido>
godot --headless --fixed-fps 60 --path . res://tests/bot_day.tscn -- 3 5
```

## Documentos
| Archivo | Para qué |
|---|---|
| [docs/GDD.md](docs/GDD.md) | Diseño completo del juego |
| [docs/DECISIONES.md](docs/DECISIONES.md) | Decisiones tomadas |
| [docs/ROADMAP.md](docs/ROADMAP.md) | Fases y estimaciones |
| [docs/COMO_REVISAR.md](docs/COMO_REVISAR.md) | Cómo probar y reportar (**empiece aquí**) |
| [docs/fases/](docs/fases/) | Entregas y listas de pruebas de cada fase |
| [docs/ASSETS.md](docs/ASSETS.md) | Dónde conseguir modelos y sonidos gratuitos |
| [docs/PROMPT_MAESTRO.md](docs/PROMPT_MAESTRO.md) | Prompt para continuar el proyecto con una IA |
| [CREDITOS.md](CREDITOS.md) | Créditos y licencias |
