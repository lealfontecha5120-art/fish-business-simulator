#!/usr/bin/env python3
"""Cápsulas de Steam (borradores) a partir de las capturas sin interfaz y del logo del juego.

Uso: python3 tools/marketing/capsulas.py
Necesita:
- marketing/capturas/*.png (godot --path . res://tools/marketing/capture_marketing.tscn -- marketing/capturas)
- marketing/steam/logo.png (godot --path . res://tools/marketing/render_logo.tscn -- marketing/steam/logo.png 3)
Escribe en marketing/steam/ las cápsulas con los tamaños de Steam (ver marketing/README.md)."""
import os
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
CAPS = os.path.join(ROOT, 'marketing', 'capturas')
OUT = os.path.join(ROOT, 'marketing', 'steam')
NIGHT = (18, 33, 47)  # azul noche de la paleta


def cover(img, w, h, focus=(0.5, 0.5)):
    """Recorta y escala la imagen para llenar w x h (sin deformar)."""
    s = max(w / img.width, h / img.height)
    im = img.resize((round(img.width * s), round(img.height * s)), Image.LANCZOS)
    x = round((im.width - w) * focus[0])
    y = round((im.height - h) * focus[1])
    return im.crop((x, y, x + w, y + h))


def shade(img, side='bottom', strength=0.75, size=0.55):
    """Oscurece un lado con un degradado azul noche para que el logo se lea."""
    w, h = img.size
    grad = Image.new('L', (w, h), 0)
    d = ImageDraw.Draw(grad)
    if side == 'bottom':
        start = int(h * (1.0 - size))
        for y in range(start, h):
            d.line([(0, y), (w, y)], fill=int(255 * strength * (y - start) / max(1, h - start)))
    elif side == 'top':
        end = int(h * size)
        for y in range(0, end):
            d.line([(0, y), (w, y)], fill=int(255 * strength * (end - y) / max(1, end)))
    elif side == 'left':
        end = int(w * size)
        for x in range(0, end):
            d.line([(x, 0), (x, h)], fill=int(255 * strength * (end - x) / max(1, end)))
    layer = Image.new('RGB', (w, h), NIGHT)
    return Image.composite(layer, img.convert('RGB'), grad)


def paste_logo(img, logo, width_frac, anchor):
    """Pega el logo con su ancho relativo y un punto de anclaje (fracciones de la imagen)."""
    w = int(img.width * width_frac)
    lg = logo.resize((w, round(logo.height * w / logo.width)), Image.LANCZOS)
    x = int(img.width * anchor[0] - lg.width * anchor[0])
    y = int(img.height * anchor[1] - lg.height * anchor[1])
    base = img.convert('RGBA')
    base.alpha_composite(lg, (max(0, x), max(0, y)))
    return base.convert('RGB')


def main():
    logo = Image.open(os.path.join(OUT, 'logo.png')).convert('RGBA')
    bbox = logo.getbbox()
    if bbox:
        logo = logo.crop(bbox)
    street = Image.open(os.path.join(CAPS, 'steam_carretilla.png')).convert('RGB')
    plaza = Image.open(os.path.join(CAPS, 'steam_plaza.png')).convert('RGB')
    giron = Image.open(os.path.join(CAPS, 'steam_giron.png')).convert('RGB')
    os.makedirs(OUT, exist_ok=True)
    jobs = [
        ('cabecera_920x430.png', street, (920, 430), (0.5, 0.55), 'bottom', 0.62, (0.5, 0.94)),
        ('pequena_462x174.png', street, (462, 174), (0.5, 0.5), 'bottom', 0.8, (0.5, 0.92)),
        ('principal_1232x706.png', plaza, (1232, 706), (0.5, 0.5), 'bottom', 0.55, (0.5, 0.93)),
        ('vertical_748x896.png', giron, (748, 896), (0.45, 0.5), 'top', 0.85, (0.5, 0.05)),
        ('biblioteca_600x900.png', street, (600, 900), (0.42, 0.5), 'top', 0.88, (0.5, 0.05)),
    ]
    for name, src, size, focus, side, frac, anchor in jobs:
        img = cover(src, size[0], size[1], focus)
        img = shade(img, side, 0.72, 0.5)
        img = paste_logo(img, logo, frac, anchor)
        img.save(os.path.join(OUT, name), optimize=True)
        print(name, img.size)
    # Fondo de la biblioteca (sin texto) y logo de la biblioteca (fondo transparente).
    bg = cover(street, 3840, 1240, (0.5, 0.45)).filter(ImageFilter.GaussianBlur(1.2))
    bg.save(os.path.join(OUT, 'biblioteca_fondo_3840x1240.png'), optimize=True)
    canvas = Image.new('RGBA', (1280, 720), (0, 0, 0, 0))
    w = 1100
    lg = logo.resize((w, round(logo.height * w / logo.width)), Image.LANCZOS)
    canvas.alpha_composite(lg, ((1280 - lg.width) // 2, (720 - lg.height) // 2))
    canvas.save(os.path.join(OUT, 'biblioteca_logo_1280x720.png'), optimize=True)
    print('biblioteca ok')


if __name__ == '__main__':
    main()
