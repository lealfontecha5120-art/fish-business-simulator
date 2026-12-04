"""Íconos de los logros para Steam (borradores): uno por logro, a color (desbloqueado) y en
gris (bloqueado), de 256x256 px. Se dibujan con figuras simples, con los colores de la paleta del
juego (cada color se lleva al más cercano de art/palette.tres), letras Baloo 2 con borde azul
noche y un marco crema redondeado, como el logo (docs/ESTILO.md).
Desde el cierre del bloque de gráficos (Fase 12) el fondo de cada ícono es un recorte de una captura
del juego (marketing/capturas/), suavizado y teñido con el color del logro, para que se vean los
gráficos nuevos; el dibujo va encima, igual que antes. Si falta la captura, el fondo es el degradado.

Uso (desde la carpeta del proyecto):
    python3 tools/marketing/iconos_logros.py            (todos)
    python3 tools/marketing/iconos_logros.py finca ...  (solo esos logros, por su id)
Salida: marketing/logros/<NOMBRE_DE_STEAM>.png y <NOMBRE_DE_STEAM>_bloqueado.png
"""
import math
import os
import re
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

SIZE = 256
S = 4  # se dibuja 4 veces más grande y se reduce (bordes suaves)
W = SIZE * S
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "marketing", "logros")
FONT_PATHS = [os.path.join(ROOT, "assets", "fonts", "Baloo2[wght].ttf"),
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]


def read_palette():
    """Colores de la paleta del juego (art/palette.tres) en 0-255."""
    txt = open(os.path.join(ROOT, "art", "palette.tres"), encoding="utf-8").read()
    nums = [float(v) for v in re.search(r"colors = PackedColorArray\(([^)]*)\)", txt).group(1).split(",")]
    return [tuple(int(round(nums[i + k] * 255)) for k in range(3)) for i in range(0, len(nums), 4)]


PALETTE = read_palette()
WHITE = (244, 239, 230)  # cal blanca
DARK = (18, 33, 47)  # azul noche
CREAM = (241, 221, 178)


def snap(color):
    """El color de la paleta más cercano (los dibujos usan colores sueltos)."""
    if color is None:
        return None
    c = color[:3]
    best = min(PALETTE, key=lambda p: (p[0] - c[0]) ** 2 + (p[1] - c[1]) ** 2 + (p[2] - c[2]) ** 2)
    return best + tuple(color[3:])


def font(px):
    for p in FONT_PATHS:
        if os.path.exists(p):
            f = ImageFont.truetype(p, px * S)
            try:
                f.set_variation_by_axes([800])
            except (OSError, AttributeError):
                pass
            return f
    return ImageFont.load_default()


def P(x, y):
    """Punto en coordenadas de 0 a 256."""
    return (x * S, y * S)


def poly(d, pts, fill, outline=None, width=0):
    d.polygon([P(x, y) for x, y in pts], fill=snap(fill), outline=snap(outline), width=width * S)


def ellipse(d, x0, y0, x1, y1, fill, outline=None, width=0):
    d.ellipse([P(x0, y0), P(x1, y1)], fill=snap(fill), outline=snap(outline), width=width * S)


def rect(d, x0, y0, x1, y1, fill, radius=0):
    d.rounded_rectangle([P(x0, y0), P(x1, y1)], radius=radius * S, fill=snap(fill))


def text(d, cx, cy, s, px, fill=WHITE):
    f = font(px)
    d.text(P(cx, cy), s, font=f, fill=snap(fill), anchor="mm", stroke_width=4 * S, stroke_fill=DARK)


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


def draw_finca(d):
    # La finca en Noruega (Fase 13): un galpón rojo con nieve en el techo y un pescado en la puerta.
    poly(d, [(46, 120), (128, 64), (210, 120)], (245, 245, 250))
    poly(d, [(58, 122), (128, 76), (198, 122)], (190, 60, 50))
    rect(d, 62, 120, 194, 200, (190, 60, 50))
    rect(d, 104, 146, 152, 200, (245, 240, 220))
    fish(d, 128, 172, 40, (60, 110, 160))


def draw_plant_crew(d):
    # Una banda con cuatro operarios con su gorra.
    rect(d, 40, 160, 216, 178, (70, 80, 90), radius=6)
    for i, x in enumerate((64, 104, 152, 192)):
        ellipse(d, x - 16, 98, x + 16, 130, (240, 200, 160))
        rect(d, x - 18, 92, x + 18, 104, (40, 110, 200), radius=6)
        rect(d, x - 20, 130, x + 20, 162, (40, 110, 200), radius=8)


def draw_two_lines(d):
    # Dos bandas paralelas con sus bandejas.
    for y, c in ((90, (250, 205, 70)), (160, (80, 200, 170))):
        rect(d, 36, y, 220, y + 22, (70, 80, 90), radius=6)
        for x in (60, 112, 164):
            rect(d, x, y - 14, x + 36, y + 2, c, radius=4)
    text(d, 128, 210, "2", 48)


def draw_thousand_boxes(d):
    # Una pila de cajas con "1000".
    for x, y in ((56, 132), (128, 132), (92, 76)):
        rect(d, x, y, x + 72, y + 60, (200, 150, 90), radius=6)
        rect(d, x + 4, y + 26, x + 68, y + 32, (150, 100, 50))
    text(d, 128, 214, "1000", 44)


def draw_trophy(d):
    # Un pescado grande dorado sobre un pedestal.
    rect(d, 92, 176, 164, 200, (150, 100, 40), radius=6)
    fish(d, 128, 120, 150, (250, 205, 70))


def draw_star(d):
    # Un plato con una estrella encima.
    ellipse(d, 50, 150, 206, 200, (245, 240, 230))
    ellipse(d, 70, 158, 186, 192, (220, 215, 205))
    poly(d, star_points(128, 100, 54, 24), (250, 205, 70), outline=(190, 140, 30), width=3)


def draw_eight_lines(d):
    for i in range(4):
        y = 64 + i * 36
        rect(d, 40, y, 216, y + 14, (70, 80, 90), radius=4)
        for x in (60, 130):
            rect(d, x, y - 10, x + 30, y + 2, (80, 200, 170) if i % 2 else (250, 205, 70), radius=3)
    text(d, 180, 200, "8", 56)


def draw_notebook(d):
    rect(d, 62, 56, 194, 206, (130, 90, 50), radius=10)
    rect(d, 74, 66, 186, 196, (245, 240, 220), radius=6)
    for i in range(4):
        y = 92 + i * 26
        d.line([P(90, y), P(170, y)], fill=DARK, width=3 * S)
    fish(d, 128, 172, 56, (60, 110, 160))


def draw_final(d):
    # Fase 15: un barco de carga con contenedores y una corona encima: la mayor empresa de Noruega.
    poly(d, [(40, 150), (216, 150), (196, 196), (60, 196)], (40, 60, 100))
    for i, col in enumerate([(200, 70, 60), (250, 205, 70), (80, 160, 120), (200, 70, 60)]):
        rect(d, 62 + i * 34, 118, 92 + i * 34, 148, col, radius=3)
    poly(d, [(84, 100), (92, 60), (112, 84), (128, 52), (144, 84), (164, 60), (172, 100)], (250, 205, 70), outline=(190, 140, 30), width=3)


def draw_partners(d):
    # Fase 15: dos manos que se dan la mano sobre una moneda: los socios.
    ellipse(d, 64, 60, 192, 188, (250, 205, 70))
    ellipse(d, 80, 76, 176, 172, (230, 180, 50))
    rect(d, 70, 112, 132, 140, (240, 200, 160), radius=12)
    rect(d, 124, 112, 186, 140, (200, 150, 110), radius=12)
    text(d, 128, 214, "+2%", 40)


DRAWINGS = {
    "final": ((40, 60, 100), draw_final),
    "partners": ((190, 140, 30), draw_partners),
    "trophy": ((190, 140, 30), draw_trophy),
    "star": ((170, 50, 60), draw_star),
    "eight_lines": ((40, 150, 140), draw_eight_lines),
    "notebook": ((130, 90, 50), draw_notebook),
    "finca": ((190, 60, 50), draw_finca),
    "line_owner": ((40, 110, 200), draw_plant_crew),
    "two_lines": ((40, 150, 140), draw_two_lines),
    "thousand_boxes": ((150, 100, 50), draw_thousand_boxes),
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


## Captura de fondo de cada logro y el centro del recorte (de 0 a 1 en x e y de la captura).
PHOTOS = {
    "first_sale": ("steam_carretilla.png", 0.5, 0.55), "hundred_fish": ("steam_tabla.png", 0.5, 0.6),
    "napa": ("steam_clientes.png", 0.5, 0.5), "five_stars": ("steam_plaza.png", 0.5, 0.45),
    "renovated": ("steam_reformado.png", 0.5, 0.5), "shop_open": ("steam_pescaderia.png", 0.5, 0.5),
    "boss": ("steam_pescaderia.png", 0.35, 0.5), "delivery": ("steam_carretilla.png", 0.3, 0.5),
    "spotless": ("steam_reformado.png", 0.65, 0.55), "home": ("steam_giron.png", 0.4, 0.4),
    "all_colombia": ("steam_giron.png", 0.6, 0.45), "viking": ("steam_noruega.png", 0.5, 0.45),
    "tycoon": ("steam_plaza.png", 0.6, 0.5), "profit_streak": ("steam_clientes.png", 0.35, 0.5),
    "record_day": ("steam_tabla.png", 0.4, 0.5), "feria": ("steam_feria.png", 0.5, 0.45),
    # Fase 13: hasta que haya capturas de la finca, los del segundo acto usan la de Noruega.
    "finca": ("steam_noruega.png", 0.35, 0.45), "line_owner": ("steam_noruega.png", 0.55, 0.5),
    "two_lines": ("steam_noruega.png", 0.65, 0.45), "thousand_boxes": ("steam_noruega.png", 0.45, 0.55),
    "final": ("steam_noruega.png", 0.5, 0.5), "partners": ("steam_noruega.png", 0.4, 0.6),
    "trophy": ("steam_noruega.png", 0.3, 0.5), "star": ("steam_noruega.png", 0.7, 0.5),
    "eight_lines": ("steam_noruega.png", 0.5, 0.4), "notebook": ("steam_noruega.png", 0.5, 0.6),
}


def photo_fill(gid, color):
    """El recorte cuadrado de la captura del logro, suavizado, más oscuro y teñido con su color (o None)."""
    name, cx, cy = PHOTOS.get(gid, ("", 0.5, 0.5))
    path = os.path.join(ROOT, "marketing", "capturas", name)
    if not name or not os.path.exists(path):
        return None
    src = Image.open(path).convert("RGB")
    side = int(min(src.size) * 0.62)
    x0 = int(min(max(cx * src.size[0] - side / 2, 0), src.size[0] - side))
    y0 = int(min(max(cy * src.size[1] - side / 2, 0), src.size[1] - side))
    crop = src.crop((x0, y0, x0 + side, y0 + side)).resize((W, W), Image.LANCZOS)
    crop = crop.filter(ImageFilter.GaussianBlur(3 * S))
    tint = Image.new("RGB", (W, W), color)
    return Image.blend(crop, tint, 0.5).convert("RGBA")


def background(color, gid=""):
    """Cuadro del color del logro (de la paleta), más claro arriba, con marco crema redondeado y
    borde azul noche, como el emblema del logo. Con captura, el fondo es el recorte teñido."""
    color = snap(color)
    img = Image.new("RGBA", (W, W), DARK + (255,))
    d = ImageDraw.Draw(img)
    # Degradado suave: arriba un poco más claro (sin pasar por snap: es la luz del fondo).
    for i in range(48):
        t = i / 47
        c = tuple(int(color[k] + (255 - color[k]) * 0.22 * (1 - t)) for k in range(3))
        y0 = 12 + (SIZE - 24) * i / 48
        d.rounded_rectangle([P(12, 12), P(SIZE - 12, SIZE - 12)], radius=34 * S, fill=None)
        d.rectangle([P(12, y0), P(SIZE - 12, y0 + (SIZE - 24) / 48 + 1)], fill=c)
    photo = photo_fill(gid, color)
    if photo is not None:
        img = photo
    # Esquinas redondeadas: se recorta con una máscara.
    mask = Image.new("L", (W, W), 0)
    ImageDraw.Draw(mask).rounded_rectangle([P(10, 10), P(SIZE - 10, SIZE - 10)], radius=36 * S, fill=255)
    tile = Image.new("RGBA", (W, W), DARK + (255,))
    tile.paste(img, mask=mask)
    d = ImageDraw.Draw(tile)
    d.rounded_rectangle([P(18, 18), P(SIZE - 18, SIZE - 18)], radius=28 * S, outline=CREAM, width=5 * S)
    return tile, d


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
    only = set(sys.argv[1:])
    for gid, api in read_achievements():
        if only and gid not in only:
            continue
        if gid not in DRAWINGS:
            print("Falta el dibujo de", gid)
            continue
        color, draw = DRAWINGS[gid]
        img, d = background(color, gid)
        draw(d)
        icon = img.resize((SIZE, SIZE), Image.LANCZOS)
        flat = Image.new("RGB", (SIZE, SIZE), DARK)
        flat.paste(icon, mask=icon.split()[3])
        flat.save(os.path.join(OUT, api + ".png"))
        locked = ImageOps.grayscale(flat).point(lambda v: int(v * 0.55))
        locked.convert("RGB").save(os.path.join(OUT, api + "_bloqueado.png"))
        made += 1
    print("Íconos:", made, "en", OUT)


if __name__ == "__main__":
    main()
