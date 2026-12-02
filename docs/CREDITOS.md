# Créditos y licencias

**Regla**: todo asset de terceros se anota aquí **antes** de usarlo, con nombre, pack, autor, enlace, licencia, fecha, escala aplicada y dónde se usa (ver `docs/ASSETS.md`).
- Licencias permitidas: **CC0**, **CC-BY** (con crédito) y **SIL OFL** (fuentes). Nada "NC" (no comercial) ni sacado de otros juegos.
- El juego muestra estos créditos en **Menú principal → Créditos**, con el texto completo de las licencias que lo piden (Godot y las fuentes).

## Motor
- **Godot Engine** 4.7.2: https://godotengine.org. Licencia MIT.
  Aviso obligatorio: el juego incluye el texto de la licencia de Godot y de sus componentes de terceros en **Menú principal → Créditos** (desde la Fase 9). Ver https://godotengine.org/license.

## Fuentes
| Asset | Pack | Autor | Enlace | Licencia | Fecha | Escala | Dónde se usa |
|---|---|---|---|---|---|---|---|
| Baloo 2, variable (peso 400 a 800): `assets/fonts/Baloo2[wght].ttf` | Google Fonts | Ek Type | https://github.com/google/fonts/tree/main/ofl/baloo2 | SIL OFL 1.1 (texto en `assets/fonts/OFL_Baloo2.txt` y en Créditos) | 2026-12-02 | — | Títulos, botones grandes, letreros en 3D, logo |
| Nunito, variable (peso 200 a 1000): `assets/fonts/Nunito[wght].ttf` | Google Fonts | Vernon Adams, Cyreal, Jacques Le Bailly | https://github.com/google/fonts/tree/main/ofl/nunito | SIL OFL 1.1 (texto en `assets/fonts/OFL_Nunito.txt` y en Créditos) | 2026-12-02 | — | Texto de la interfaz, números, HUD, indicaciones y globos en 3D |

## Modelos 3D
| Asset | Pack | Autor | Enlace | Licencia | Fecha | Escala | Dónde se usa |
|---|---|---|---|---|---|---|---|
| Personas, pescados, muebles, edificios, carretilla y mayorista hechos con figuras dentro del proyecto | Propio | Equipo del proyecto | — | Propio | — | 1 unidad = 1 m | Todo el juego |
| Moto (`vehicle-motorcycle.glb`), convertida a la paleta: `assets/kenney/vehicle-motorcycle.res` | Starter Kit Racing | Kenney | https://github.com/KenneyNL/Starter-Kit-Racing | CC0 | 2026-12-02 | x0,75 · 0,86 · 0,82 (0,82 × 1,09 × 2,0 m con ruedas y manubrio, como una moto de barrio) | Motos estacionadas en el barrio (Paso 2) |


Los modelos de Kenney se agregan a esta tabla al usarlos (Fase 11). Se bajan de los "Starter Kits" oficiales de Kenney en GitHub, porque kenney.nl está bloqueado desde el servidor de trabajo:

| Starter Kit (origen) | Autor | Enlace | Licencia de los modelos | Fecha de descarga |
|---|---|---|---|---|
| Starter Kit Racing | Kenney | https://github.com/KenneyNL/Starter-Kit-Racing | CC0 (lo dice su README; el código del kit es MIT y no se usa) | 2026-12-02 |
| Starter Kit City Builder | Kenney | https://github.com/KenneyNL/Starter-Kit-City-Builder | CC0 (lo dice su README) | 2026-12-02 |
| Starter Kit 3D Platformer | Kenney | https://github.com/KenneyNL/Starter-Kit-3D-Platformer | CC0 (lo dice su README) | 2026-12-02 |
| Starter Kit Basic Scene (trae el pack Mini Arena) | Kenney | https://github.com/KenneyNL/Starter-Kit-Basic-Scene | CC0 (lo dice su README) | 2026-12-02 |
| Starter Kit FPS | Kenney | https://github.com/KenneyNL/Starter-Kit-FPS | CC0 (lo dice su README) | 2026-12-02 |

## Sonidos y música
| Asset | Autor | Enlace | Licencia |
|---|---|---|---|
| 23 efectos, 4 ambientes y 2 temas (cumbia y nórdico) en `audio/` | Equipo del proyecto, generados con `tools/audio/generar_sonidos.py` | — | Propios (originales) |

## Ícono
| Asset | Autor | Licencia |
|---|---|---|
| `icon.png` / `icon.ico` (pez con moneda) | Equipo del proyecto | Propio |
