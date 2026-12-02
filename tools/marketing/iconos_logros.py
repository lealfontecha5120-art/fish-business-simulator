"""Íconos de los logros para Steam (borradores): uno por logro, a color (desbloqueado) y en
gris (bloqueado), de 256x256 px. Se dibujan con figuras simples.

Uso (desde la carpeta del proyecto):
    python3 tools/marketing/iconos_logros.py
Salida: marketing/logros/<NOMBRE_DE_STEAM>.png y <NOMBRE_DE_STEAM>_bloqueado.png
"""
import math
import os
import re

from PIL import Image, ImageDraw, ImageFont, ImageOps

SIZE = 256
S = 4  # se dibuja 4 veces más grande y se reduce (bordes suaves)
W = SIZE * S
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "marketing", "logros")
FONT_PATHS = ["/usr/share/fonts/opentype/inter/InterDisplay-Bold.otf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]

WHITE = (255, 255, 255)
DARK = (28, 38, 52)


def font(px):
    for p in FONT_PATHS:
        if os.path.exists(p):
            return ImageFont.truetype(p, px * S)
    return ImageFont.load_default()


def P(x, y):
    """Punto en coordenadas de 0 a 256."""
    return (x * S, y * S)


def poly(d, pts, fill, outline=None, width=0):
    d.polygon([P(x, y) for x, y in pts], fill=fill, outline=outline, width=width * S)


def ellipse(d, x0, y0, x1, y1, fill, outline=None, width=0):
    d.ellipse([P(x0, y0), P(x1, y1)], fill=fill, outline=outline, width=width * S)


def rect(d, x0, y0, x1, y1, fill, radius=0):
    d.rounded_rectangle([P(x0, y0), P(x1, y1)], radius=radius * S, fill=fill)


def text(d, cx, cy, s, px, fill=WHITE):
    f = font(px)
    d.text(P(cx, cy), s, font=f, fill=fill, anchor="mm", stroke_width=3 * S, stroke_fill=DARK)


def star_points(cx, cy, r_out, r_in, n=5, rot=-90):
    pts = []
    for i in range(n * 2):
        r = r_out if i % 2 == 0 else r_in
        a = math.radians(rot + i * 180 / n)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def fish(d, cx, cy, length, color, facing=1):
    h = length * 0.42
    ellipse(d, cx - length / 2, cy - h / 2, cx + length / 2 - length * 0.1, cy + h / 2, color)
    tail_x = cx - facing * length / 2 + (0 if facing > 0 else -length * 0.1)
    poly(d, [(tail_x + facing * length * 0.08, cy), (tail_x - facing * length * 0.22, cy - h * 0.55),
             (tail_x - facing * length * 0.22, cy + h * 0.55)], color)
    eye_x = cx + facing * length * 0.25
    ellipse(d, eye_x - 7, cy - h * 0.18 - 7, eye_x + 7, cy - h * 0.18 + 7, WHITE)
    ellipse(d, eye_x - 3, cy - h * 0.18 - 3, eye_x + 3, cy - h * 0.18 + 3, DARK)


def house(d, cx, cy, w, color, roof):
    poly(d, [(cx - w * 0.62, cy - w * 0.05), (cx, cy - w * 0.62), (cx + w * 0.62, cy - w * 0.05)], roof)
    rect(d, cx - w * 0.45, cy - w * 0.08, cx + w * 0.45, cy + w * 0.5, color)
    rect(d, cx - w * 0.12, cy + w * 0.12, cx + w * 0.12, cy + w * 0.5, (110, 70, 40))


# --- Un dibujo por logro ------------------------------------------------------

def draw_first_sale(d):
    ellipse(d, 64, 64, 192, 192, (250, 205, 70), outline=(190, 140, 30), width=8)
    text(d, 128, 130, "$", 96, (120, 80, 10))


def draw_hundred_fish(d):
    fish(d, 132, 100, 130, (150, 175, 190))
    text(d, 128, 182, "100", 64)


def draw_napa(d):
    ellipse(d, 70, 78, 186, 186, (170, 215, 60), outline=(90, 140, 30), width=6)
    ellipse(d, 98, 104, 158, 160, (205, 240, 120))
    poly(d, [(128, 82), (165, 50), (178, 72), (140, 92)], (60, 150, 60))


def draw_five_stars(d):
    for i, (x, y, r) in enumerate([(128, 92, 44), (68, 150, 30), (188, 150, 30), (96, 196, 24), (160, 196, 24)]):
        poly(d, star_points(x, y, r, r * 0.45), (255, 215, 60), outline=(200, 150, 20), width=2)


def draw_renovated(d):
    rect(d, 58, 70, 176, 118, (240, 120, 70), radius=10)
    rect(d, 176, 86, 196, 100, (120, 120, 130))
    rect(d, 188, 92, 198, 150, (120, 120, 130))
    rect(d, 120, 144, 198, 156, (120, 120, 130))
    rect(d, 114, 148, 132, 206, (90, 60, 40), radius=6)


def draw_shop_open(d):
    rect(d, 58, 118, 198, 200, (235, 235, 230))
    for i in range(6):
        color = (220, 60, 60) if i % 2 == 0 else WHITE
        poly(d, [(50 + i * 26, 70), (76 + i * 26, 70), (76 + i * 26, 112), (50 + i * 26, 112)], color)
    rect(d, 78, 132, 178, 176, (60, 140, 200), radius=6)
    text(d, 128, 155, "ABIERTO", 21)


def draw_boss(d):
    ellipse(d, 92, 56, 164, 128, (230, 180, 140))
    poly(d, [(84, 76), (172, 76), (164, 54), (92, 54)], (40, 90, 160))
    rect(d, 70, 132, 186, 210, (40, 90, 160), radius=30)
    poly(d, [(120, 136), (136, 136), (142, 190), (128, 204), (114, 190)], (220, 60, 60))


def draw_delivery(d):
    rect(d, 62, 92, 178, 190, (200, 150, 90), radius=8)
    rect(d, 62, 92, 178, 118, (170, 120, 60), radius=8)
    rect(d, 112, 92, 128, 190, (240, 220, 160))
    poly(d, [(170, 60), (214, 92), (170, 124), (170, 104), (138, 104), (138, 80), (170, 80)], (80, 200, 120))


def draw_spotless(d):
    poly(d, star_points(118, 128, 78, 18, n=4, rot=-90), (200, 240, 255))
    poly(d, star_points(184, 74, 30, 8, n=4, rot=-90), WHITE)
    poly(d, star_points(70, 196, 22, 6, n=4, rot=-90), WHITE)


def draw_home(d):
    house(d, 128, 136, 150, (245, 230, 200), (200, 80, 60))


def draw_all_colombia(d):
    ellipse(d, 76, 50, 180, 154, (230, 70, 70))
    poly(d, [(84, 118), (172, 118), (128, 214)], (230, 70, 70))
    ellipse(d, 106, 80, 150, 124, WHITE)


def draw_viking(d):
    ellipse(d, 70, 86, 186, 202, (170, 175, 185))
    rect(d, 60, 140, 196, 160, (130, 90, 50))
    poly(d, [(76, 120), (36, 62), (54, 58), (92, 108)], (245, 240, 220))
    poly(d, [(180, 120), (220, 62), (202, 58), (164, 108)], (245, 240, 220))


def draw_tycoon(d):
    poly(d, [(56, 176), (64, 92), (100, 128), (128, 70), (156, 128), (192, 92), (200, 176)], (250, 205, 70),
         outline=(190, 140, 30), width=4)
    for x in (92, 128, 164):
        ellipse(d, x - 10, 146, x + 10, 166, (60, 170, 230))


def draw_profit_streak(d):
    text(d, 104, 136, "7", 120)
    poly(d, [(168, 64), (206, 112), (182, 112), (182, 196), (154, 196), (154, 112), (130, 112)], (80, 210, 120),
         outline=(30, 120, 60), width=3)


def draw_record_day(d):
    poly(d, [(80, 62), (176, 62), (168, 120), (148, 140), (108, 140), (88, 120)], (250, 205, 70),
         outline=(190, 140, 30), width=4)
    ellipse(d, 54, 70, 92, 112, None, outline=(250, 205, 70), width=8)
    ellipse(d, 164, 70, 202, 112, None, outline=(250, 205, 70), width=8)
    rect(d, 118, 138, 138, 172, (250, 205, 70))
    rect(d, 88, 170, 168, 196, (150, 100, 40), radius=6)
    text(d, 128, 98, "$", 40, (120, 80, 10))


def draw_feria(d):
    d.line([P(36, 76), P(128, 112), P(220, 76)], fill=DARK, width=4 * S)
    colors = [(250, 205, 70), (40, 150, 80), (220, 60, 60), (60, 110, 220), (250, 140, 40), (210, 80, 170)]
    for i in range(6):
        t = (i + 0.5) / 6
        x = 36 + t * 184
        y = 76 + (36 * (1 - abs(2 * t - 1)))
        poly(d, [(x - 15, y), (x + 15, y), (x, y + 40)], colors[i])
    fish(d, 128, 176, 96, (150, 175, 190))


DRAWINGS = {
    "first_sale": ((70, 170, 110), draw_first_sale),
    "hundred_fish": ((40, 120, 170), draw_hundred_fish),
    "napa": ((230, 170, 40), draw_napa),
    "five_stars": ((120, 70, 160), draw_five_stars),
    "renovated": ((90, 110, 130), draw_renovated),
    "shop_open": ((40, 150, 140), draw_shop_open),
    "boss": ((210, 120, 50), draw_boss),
    "delivery": ((60, 90, 170), draw_delivery),
    "spotless": ((50, 160, 210), draw_spotless),
    "home": ((110, 170, 80), draw_home),
    "all_colombia": ((240, 190, 40), draw_all_colombia),
    "viking": ((50, 80, 120), draw_viking),
    "tycoon": ((20, 60, 110), draw_tycoon),
    "profit_streak": ((40, 130, 90), draw_profit_streak),
    "record_day": ((170, 50, 60), draw_record_day),
    "feria": ((230, 110, 60), draw_feria),
}


def background(color):
    img = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Círculo con un degradado simple (más claro arriba) y borde blanco.
    for i in range(40):
        t = i / 39
        c = tuple(int(color[k] + (255 - color[k]) * 0.35 * (1 - t)) for k in range(3))
        inset = 10 + i * 0.5
        ellipse(d, inset, inset + t * 6, SIZE - inset, SIZE - inset, c)
    ellipse(d, 8, 8, SIZE - 8, SIZE - 8, None, outline=WHITE, width=8)
    return img, d


def read_achievements():
    """(id, nombre de Steam) de cada logro en data/achievements/."""
    result = []
    folder = os.path.join(ROOT, "data", "achievements")
    for name in sorted(os.listdir(folder)):
        if not name.endswith(".tres"):
            continue
        txt = open(os.path.join(folder, name), encoding="utf-8").read()
        gid = re.search(r'^id = "([^"]+)"', txt, re.M).group(1)
        api = re.search(r'^steam_api_name = "([^"]+)"', txt, re.M).group(1)
        result.append((gid, api))
    return result


def main():
    os.makedirs(OUT, exist_ok=True)
    made = 0
    for gid, api in read_achievements():
        if gid not in DRAWINGS:
            print("Falta el dibujo de", gid)
            continue
        color, draw = DRAWINGS[gid]
        img, d = background(color)
        draw(d)
        icon = img.resize((SIZE, SIZE), Image.LANCZOS)
        flat = Image.new("RGB", (SIZE, SIZE), (24, 30, 40))
        flat.paste(icon, mask=icon.split()[3])
        flat.save(os.path.join(OUT, api + ".png"))
        locked = ImageOps.grayscale(flat).point(lambda v: int(v * 0.55))
        locked.convert("RGB").save(os.path.join(OUT, api + "_bloqueado.png"))
        made += 1
    print("Íconos:", made, "en", OUT)


if __name__ == "__main__":
    main()
