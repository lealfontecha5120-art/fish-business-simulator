#!/usr/bin/env python3
"""Letras de reserva para los signos que Nunito y Baloo 2 no traen (Fase 21, P-22).

- assets/fonts/Baloo2-flechas.ttf: las flechas ← ↑ → ↓ de Baloo 2 (OFL), en peso 600.
- assets/fonts/NotoSansSymbols2-simbolos.ttf: ✓ ✔ ✗ ✘ ○ ● ☰ ★ ☆ de Noto Sans Symbols 2 (OFL).

Las dos llevan las medidas verticales de Nunito: Godot usa el alto de la letra más alta de la cadena para cada
renglón, y con las medidas propias de Baloo 2 o de Noto los renglones crecían y las ventanas ya no cabían en 1280×800.

Uso: python3 tools/arte/letras_reserva.py <NotoSansSymbols2-Regular.ttf>
(el original de Noto se baja de https://github.com/notofonts/notofonts.github.io, fonts/NotoSansSymbols2/hinted/ttf/).
Necesita fontTools (pyftsubset).
"""
import subprocess
import sys

from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

NUNITO = "assets/fonts/Nunito[wght].ttf"
BALOO = "assets/fonts/Baloo2[wght].ttf"
ARROWS = "U+2190-2193"
SYMBOLS = "U+2713,U+2714,U+2717,U+2718,U+25CB,U+25CF,U+2630,U+2605,U+2606"


def subset(src, unicodes, out):
    subprocess.run(["pyftsubset", src, "--unicodes=" + unicodes, "--output-file=" + out, "--layout-features=",
                    "--name-IDs=*", "--name-legacy"], check=True)


def copy_metrics(path, ref):
    font, base = TTFont(path), TTFont(ref)
    k = font["head"].unitsPerEm / base["head"].unitsPerEm
    for table, fields in (("hhea", ("ascent", "descent", "lineGap")),
                          ("OS/2", ("sTypoAscender", "sTypoDescender", "sTypoLineGap", "usWinAscent", "usWinDescent"))):
        for f in fields:
            setattr(font[table], f, int(round(getattr(base[table], f) * k)))
    font.save(path)


if __name__ == "__main__":
    tmp = "assets/fonts/_baloo600.ttf"
    instancer.instantiateVariableFont(TTFont(BALOO), {"wght": 600}).save(tmp)
    subset(tmp, ARROWS, "assets/fonts/Baloo2-flechas.ttf")
    subprocess.run(["rm", "-f", tmp], check=True)
    subset(sys.argv[1], SYMBOLS, "assets/fonts/NotoSansSymbols2-simbolos.ttf")
    for out in ("assets/fonts/Baloo2-flechas.ttf", "assets/fonts/NotoSansSymbols2-simbolos.ttf"):
        copy_metrics(out, NUNITO)
        print(out)
