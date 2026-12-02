"""Hojas de comparación antes | después de la fase de arte.

Uso (desde la carpeta del proyecto):
    python3 tools/arte/comparar.py <carpeta_antes> <carpeta_despues>[,<otra>...] <carpeta_salida> [condición] [lugares...]
Por cada lugar hace una imagen con sus vistas en filas: a la izquierda el antes y a la derecha
el después (la condición por defecto es "dia"; "todas" pone las cuatro). Con varias carpetas de
después separadas por comas (rondas de revisión) pone una columna por carpeta: ANTES, RONDA 1,
RONDA 2... Guarda <lugar>_<condición>.jpg en la carpeta de salida.
"""
import glob
import os
import sys

from PIL import Image, ImageDraw, ImageFont

PLACES = ["barrio", "plaza", "giron", "floridablanca", "noruega", "local", "pescaderia", "casa", "local_plaza"]
CELL_W, CELL_H = 640, 360
LABEL_H = 26


def font(px):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]:
        if os.path.exists(p):
            return ImageFont.truetype(p, px)
    return ImageFont.load_default()


def main():
    before, out = sys.argv[1], sys.argv[3]
    afters = sys.argv[2].split(",")
    after = afters[-1]
    folders = [before] + afters
    labels = ["ANTES  "] + (["DESPUÉS  "] if len(afters) == 1 else ["RONDA %d  " % (i + 1) for i in range(len(afters))])
    condition = sys.argv[4] if len(sys.argv) > 4 else "dia"
    places = sys.argv[5:] or PLACES
    os.makedirs(out, exist_ok=True)
    f = font(16)
    for place in places:
        pattern = "%s_*_%s.jpg" % (place, "*" if condition == "todas" else condition)
        names = sorted(os.path.basename(p) for p in glob.glob(os.path.join(after, pattern)))
        names = [n for n in names if n.split("_")[0] == place or n.startswith(place + "_")]
        if place == "local":
            names = [n for n in names if not n.startswith("local_plaza")]
        if not names:
            continue
        img = Image.new("RGB", (CELL_W * len(folders), len(names) * (CELL_H + LABEL_H)), (18, 22, 28))
        d = ImageDraw.Draw(img)
        for row, name in enumerate(names):
            y = row * (CELL_H + LABEL_H)
            for col, folder in enumerate(folders):
                path = os.path.join(folder, name)
                x = col * CELL_W
                d.text((x + 8, y + 4), labels[col] + name, fill=(235, 235, 235), font=f)
                if os.path.exists(path):
                    img.paste(Image.open(path).convert("RGB").resize((CELL_W, CELL_H)), (x, y + LABEL_H))
        dest = os.path.join(out, "%s_%s.jpg" % (place, condition))
        img.save(dest, quality=82)
        print(dest)


if __name__ == "__main__":
    main()
