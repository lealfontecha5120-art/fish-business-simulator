# Factory Kit (Kenney, CC0)

Modelos del **Factory Kit** de Kenney (https://kenney.nl/assets/factory-kit), licencia **CC0** (dominio público: se
pueden usar en juegos comerciales sin pedir permiso; dar crédito a Kenney es opcional y lo damos en
`docs/CREDITOS.md`). Se bajaron de una copia pública en GitHub (Fase 16, D-309) porque kenney.nl no responde desde el
servidor. Solo están los cuatro modelos que usa la planta de la finca y la textura de color.

**La licencia** (Fase 17, revisión de D-309): el `License.txt` de esta carpeta es el de Kenney ("Factory Kit (3.0) ·
Created/distributed by Kenney (www.kenney.nl) · License: (Creative Commons Zero, CC0)"). El 2026-12-04 se compararon
los modelos con otras dos copias públicas que traen la misma licencia: los cuatro son idénticos byte a byte (mismo
md5) a los de https://github.com/DH4410/Overrun (`assets/models/`), y `machine-window.glb` también a los de
https://github.com/AetherRadar/operation-steel-tide (`assets/models/kenney_factory_kit/`). La textura `colormap.png`
de esta carpeta tiene otros bytes que la de esas dos copias (probablemente se volvió a guardar); no cambia nada: el
juego no la usa tal cual (`tools/arte/convertir_kenney.gd` pasa cada color al más cercano de la paleta) y es CC0.

| Archivo | md5 |
|---|---|
| `hopper-round.glb` | 40ca0174fcb52016f7e8eaeba6432429 |
| `lever-double.glb` | 6ad8b2d9e09d38ba543403e6d6a6cd2b |
| `machine-window.glb` | 1b3d006b4a792763a1d819e9cf24c316 |
| `pipe-large-long.glb` | e4664974525fa98ecb69e4881763cc46 |
