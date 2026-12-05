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
| Banda (`conveyor-long-stripe-sides`), cubiertas de máquina (`cover-window`, `cover-stripe-window`, `cover-hopper`, `cover-stripe-top`), escáneres (`scanner-high`, `scanner-low`), el brazo (`robot-arm-a`) y la caja (`box-small`, también en las tarimas del montacargas), convertidos a la paleta en `assets/kenney/` | Conveyor Kit | Kenney | https://kenney.nl/assets/conveyor-kit (copia en https://github.com/BloggingWithJan/3D-Task-Factory; los archivos son idénticos, por md5, a los de otra copia con el `License.txt` de Kenney: ver `assets/descargas/kenney/conveyor/LEEME.md`) | CC0 | 2026-12-04 | 1 unidad = 1 m; la banda a 0,7 m de ancho y la planta los escala al ponerlos | La banda, las máquinas y las cajas de la planta de la finca (Fase 16) |
| Tolva (`hopper-round`), máquina con ventana (`machine-window`), tubo (`pipe-large-long`) y palanca (`lever-double`), convertidos a la paleta en `assets/kenney/` | Factory Kit | Kenney | https://kenney.nl/assets/factory-kit (copia en https://github.com/Joaovitor12j/factory-station-3d, con su `LICENSE-Kenney.txt`) | CC0 | 2026-12-04 | 1 unidad = 1 m | Las máquinas de la planta de la finca (Fase 16) |


Los modelos de Kenney se agregan a esta tabla al usarlos (Fase 11). Se bajan de los "Starter Kits" oficiales de Kenney en GitHub, porque kenney.nl está bloqueado desde el servidor de trabajo:

| Starter Kit (origen) | Autor | Enlace | Licencia de los modelos | Fecha de descarga |
|---|---|---|---|---|
| Starter Kit Racing | Kenney | https://github.com/KenneyNL/Starter-Kit-Racing | CC0 (lo dice su README; el código del kit es MIT y no se usa) | 2026-12-02 |
| Starter Kit City Builder | Kenney | https://github.com/KenneyNL/Starter-Kit-City-Builder | CC0 (lo dice su README) | 2026-12-02 |
| Starter Kit 3D Platformer | Kenney | https://github.com/KenneyNL/Starter-Kit-3D-Platformer | CC0 (lo dice su README) | 2026-12-02 |
| Starter Kit Basic Scene (trae el pack Mini Arena) | Kenney | https://github.com/KenneyNL/Starter-Kit-Basic-Scene | CC0 (lo dice su README) | 2026-12-02 |
| Starter Kit FPS | Kenney | https://github.com/KenneyNL/Starter-Kit-FPS | CC0 (lo dice su README) | 2026-12-02 |

## Sonidos y música
| Asset | Pack | Autor | Enlace | Licencia | Fecha | Cambios | Dónde se usa |
|---|---|---|---|---|---|---|---|
| Efectos sintetizados (escamar, eviscerar, hielo, fregar, martillo, caja registradora, cliente feliz y bravo, teléfono, silbato, lanzar, fanfarria, inicio y fin del día; los que se repiten, con 2 a 4 variaciones), 7 ambientes (calle, mercado, puerto, pescadería, lluvia, ciudad y plaza colonial) y 10 temas (2 cumbias, la de la plaza, la de Floridablanca, la de Girón, Feria, Semana Santa, 2 nórdicos y la del resumen del día) en `audio/` | Propio | Equipo del proyecto, generados con `tools/audio/generar_sonidos.py` | — | Propios (originales) | — | — | Todo el juego |
| Dos temas más (Fase 21, P-33): la segunda de la Feria (`audio/music/feria_b.ogg`) y la segunda de Semana Santa (`semana_santa_b.ogg`) | Propio | Equipo del proyecto, generados con `tools/audio/generar_sonidos.py` (`music_seasons_b`) | — | Propios (originales), CC0 | 2026-12-05 | — | En la Feria y en Semana Santa se turnan con la primera |
| Sonidos de la planta (Fase 15): el zumbido de la banda con sus rodillos (`audio/ambience/plant_belt.ogg`), el vapor, la sierra, la enlatadora y la bocina del barco de carga (`audio/sfx/steam.ogg`, `saw.ogg`, `can_seal.ogg`, `ship_horn.ogg`) | Propio | Equipo del proyecto, generados con `tools/audio/sintetizar_planta.py` (numpy y ffmpeg) | — | Propios (originales), CC0 | — | — | La finca |
| `placement-a.ogg` a `placement-d.ogg` → `audio/sfx/place.ogg`, `place_2.ogg`, `place_3.ogg`, `place_4.ogg` | Starter Kit City Builder | Kenney | https://github.com/KenneyNL/Starter-Kit-City-Builder | CC0 | 2026-12-02 | Con su frecuencia, volumen parejo (-17 dB) | Colocar un mueble en el modo construir (Fase 12, Paso 4) |
| `rotate.ogg` → `audio/sfx/rotate.ogg` | Starter Kit City Builder | Kenney | https://github.com/KenneyNL/Starter-Kit-City-Builder | CC0 | 2026-12-02 | Con su frecuencia, volumen parejo (-19 dB) | Rotar un mueble en el modo construir (Fase 12, Paso 4) |
| `ambience.ogg` (pájaros e insectos) → fondo de `audio/ambience/city.ogg` y `colonial.ogg` (la grabación completa cerrada en bucle; cada zona empieza en otro punto: 0 y 31 s) | Starter Kit City Builder | Kenney | https://github.com/KenneyNL/Starter-Kit-City-Builder | CC0 | 2026-12-02 | Mono, 22 050 Hz, mezclado bajo los carros y pitos (ciudad) y bajo la campana (Girón) | Ambiente de Floridablanca y de Girón (Fase 12, Paso 4) |
| `handleCoins.ogg`, `handleCoins2.ogg` → `audio/sfx/coins.ogg`, `coins_2.ogg` | RPG Audio | Kenney | https://kenney.nl/assets/rpg-audio (bajado de la copia de https://github.com/godotengine/godot-benchmarks, `supplemental/audio`) | CC0 | 2026-12-02 | Con su frecuencia, sin silencios y con el volumen del sintetizado que reemplaza | Propinas, compras en la ferretería, vender muebles, mejor venta del día (Fase 12, Paso 4) |
| `chop.ogg`, `knifeSlice.ogg`, `knifeSlice2.ogg` → `audio/sfx/chop.ogg`, `chop_2.ogg`, `chop_3.ogg` | RPG Audio | Kenney | https://kenney.nl/assets/rpg-audio (bajado de la copia de https://github.com/godotengine/godot-benchmarks, `supplemental/audio`) | CC0 | 2026-12-02 | Con su frecuencia, sin silencios y con el volumen del sintetizado que reemplaza | Cortar en postas y filetear en la tabla (Fase 12, Paso 4) |
| `handleSmallLeather.ogg`, `handleSmallLeather2.ogg` → `audio/sfx/grab.ogg`, `grab_2.ogg` | RPG Audio | Kenney | https://kenney.nl/assets/rpg-audio (bajado de la copia de https://github.com/godotengine/godot-benchmarks, `supplemental/audio`) | CC0 | 2026-12-02 | Con su frecuencia, sin silencios y con el volumen del sintetizado que reemplaza | Agarrar un pescado, levantar un mueble (Fase 12, Paso 4) |
| `bookFlip1.ogg` a `bookFlip3.ogg` → `audio/sfx/pack.ogg`, `pack_2.ogg`, `pack_3.ogg` | RPG Audio | Kenney | https://kenney.nl/assets/rpg-audio (bajado de la copia de https://github.com/godotengine/godot-benchmarks, `supplemental/audio`) | CC0 | 2026-12-02 | Con su frecuencia, sin silencios y con el volumen del sintetizado que reemplaza | Empacar en papel (Fase 12, Paso 4) |
| `dropLeather.ogg`, `bookPlace1.ogg`, `bookPlace2.ogg` → `audio/sfx/slap.ogg`, `slap_2.ogg`, `slap_3.ogg` | RPG Audio | Kenney | https://kenney.nl/assets/rpg-audio (bajado de la copia de https://github.com/godotengine/godot-benchmarks, `supplemental/audio`) | CC0 | 2026-12-02 | Con su frecuencia, sin silencios y con el volumen del sintetizado que reemplaza | Poner el pescado en la carretilla o la tabla; error del minijuego (más grave) (Fase 12, Paso 4) |
| `click_001.wav`, `click_002.wav` → `audio/sfx/click.ogg`, `click_2.ogg` | Interface Sounds | Kenney | https://kenney.nl/assets/interface-sounds (bajado de https://github.com/Calinou/kenney-interface-sounds) | CC0 | 2026-12-02 | Con su frecuencia (44 100 Hz), sin silencios y con el volumen del sintetizado que reemplaza (revisión 3: antes `click_003` y `click_005`, muy distintos entre sí) | Botones (Fase 12, Paso 4) |
| `confirmation_003.wav`, `confirmation_002.wav` → `audio/sfx/done.ogg`, `done_2.ogg` | Interface Sounds | Kenney | https://kenney.nl/assets/interface-sounds (bajado de https://github.com/Calinou/kenney-interface-sounds) | CC0 | 2026-12-02 | Con su frecuencia, sin silencios y con el volumen del sintetizado que reemplaza | Pescado listo, arreglo terminado, mancha limpia, minijuego completo (Fase 12, Paso 4) |
| `error_006.wav` → `audio/sfx/fine.ogg` | Interface Sounds | Kenney | https://kenney.nl/assets/interface-sounds (bajado de https://github.com/Calinou/kenney-interface-sounds) | CC0 | 2026-12-02 | Con su frecuencia, sin silencios y con el volumen del sintetizado que reemplaza | Multa del inspector (Fase 12, Paso 4) |
| `jingles_steel_2.ogg`, `jingles_steel_15.ogg` → `audio/sfx/fanfare.ogg`, `fanfare_2.ogg` | Music Jingles | Kenney | https://kenney.nl/assets/music-jingles (bajado de https://github.com/Boyquotes/kenney-music-jingles-for-godot) | CC0 | 2026-12-02 | Con su frecuencia, sin silencios y con el volumen del sintetizado que reemplaza | Misiones, logros, zonas nuevas y primera venta (Fase 12, Paso 4, revisión 3) |
| `jingles_steel_8.ogg` → `audio/sfx/day_start.ogg` | Music Jingles | Kenney | https://kenney.nl/assets/music-jingles (bajado de https://github.com/Boyquotes/kenney-music-jingles-for-godot) | CC0 | 2026-12-02 | Con su frecuencia, sin silencios y con el volumen del sintetizado que reemplaza | Empieza el día (Fase 12, Paso 4, revisión 3) |
| `jingles_steel_1.ogg` → `audio/sfx/day_end.ogg` | Music Jingles | Kenney | https://kenney.nl/assets/music-jingles (bajado de https://github.com/Boyquotes/kenney-music-jingles-for-godot) | CC0 | 2026-12-02 | Con su frecuencia, sin silencios y con el volumen del sintetizado que reemplaza | Termina el día (Fase 12, Paso 4, revisión 3) |
| `engine-motorcycle.ogg` → 3 motos que pasan en `audio/ambience/street.ogg` | Starter Kit Racing | Kenney | https://github.com/KenneyNL/Starter-Kit-Racing | CC0 | 2026-12-02 | Mono, 22 050 Hz, con acercamiento, efecto Doppler y alejamiento | Ambiente de la calle del barrio (Fase 12, Paso 4) |

Los originales de Kenney están en `assets/descargas/kenney/city/sonidos/`, `racing/sonidos/`, `rpg_audio/`, `interface_sounds/` y `music_jingles/` (Godot no los importa). Los README de los dos kits dicen: *"Assets included in this package (2D sprites, 3D models and sound effects) are CC0 licensed"*. RPG Audio e Interface Sounds son packs CC0 de Kenney: kenney.nl no responde desde el servidor y se bajaron de copias en GitHub. La de RPG Audio es la del repositorio oficial de Godot y sus 50 archivos son idénticos (md5) a los de otra copia que trae el texto CC0 (https://github.com/Boyquotes/kenney-rpg-audio-for-godot); la de Interface Sounds trae el `License.txt` original del pack; la de Music Jingles (https://github.com/Boyquotes/kenney-music-jingles-for-godot) trae el texto CC0 y sus 85 archivos son idénticos (md5) a los de otra copia (https://github.com/ismetcabbar9-oss/kenney-audio-assets, también CC0). Los textos de las licencias están junto a los archivos.
Los sonidos reales que el equipo baje después van en `assets/descargas/sonidos/` y se anotan en esta tabla **antes** de usarlos (ver `docs/SONIDOS.md`).

## Ícono
| Asset | Autor | Licencia |
|---|---|---|
| `icon.png` / `icon.ico` (pez con moneda) | Equipo del proyecto | Propio |
