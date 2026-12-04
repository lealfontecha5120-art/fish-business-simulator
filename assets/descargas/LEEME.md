# Descargas de terceros (originales)

Aquí van los archivos originales de los packs, tal como se bajaron. Godot no los importa
(`.gdignore`): el juego usa las versiones convertidas de `assets/kenney/`, que hace
`tools/arte/convertir_kenney.gd`. Cada modelo usado está en `docs/CREDITOS.md`.

- `kenney/racing/`: Starter Kit Racing (Kenney, CC0) — https://github.com/KenneyNL/Starter-Kit-Racing
- `kenney/platformer/`: Starter Kit 3D Platformer (Kenney, CC0) — https://github.com/KenneyNL/Starter-Kit-3D-Platformer
- `kenney/city/`: Starter Kit City Builder (Kenney, CC0) — https://github.com/KenneyNL/Starter-Kit-City-Builder
- `kenney/city/sonidos/` y `kenney/racing/sonidos/`: sonidos de esos mismos kits (CC0). No los usa Godot
  directamente: `tools/audio/generar_sonidos.py` los pasa a `audio/` con el volumen del juego (Fase 12, Paso 4).
- `kenney/rpg_audio/`, `kenney/interface_sounds/` y `kenney/music_jingles/`: packs de sonidos de Kenney (CC0),
  bajados de copias en GitHub (ver el `LEEME.md` de cada carpeta). También los pasa a `audio/` el generador.
- `kenney/conveyor/` y `kenney/factory/`: modelos del Conveyor Kit y del Factory Kit de Kenney (CC0) para la planta de
  la finca (Fase 16), bajados de copias públicas en GitHub (ver el `LEEME.md` y el `License.txt` de cada carpeta).
  `tools/arte/convertir_kenney.gd` los pasa a `assets/kenney/`.
- `sonidos/`: aquí van los sonidos reales que el equipo baje (CC0), con el nombre del sonido del juego que
  reemplazan (`chop.ogg`, `chop_2.ogg`...). Ver `docs/SONIDOS.md`.

Si el equipo baja más packs de Kenney (kenney.nl) o Quaternius, los pone aquí, en una carpeta
por pack (ver la lista de descargas pendientes en `docs/fases/FASE_11.md`).
