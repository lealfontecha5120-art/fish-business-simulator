#!/usr/bin/env python3
"""Cápsulas e imágenes de la tienda de Steam (Fase 20, P-18), armadas a propósito: no son capturas con el logo pegado.

Uso: python3 tools/marketing/capsulas.py
Necesita:
- marketing/steam/escenas/calle.jpg, finca.jpg (2560×1440) y heroe.jpg (3840×1240): las escenas que arma
  tools/marketing/capture_capsula.tscn (la carretilla en primer plano llena de pescado sobre hielo, con la fila y la
  plata que sube; la noche polar con la aurora, el muelle, la flota y las jaulas; la calle a lo ancho). Se toman con
  godot --path . --resolution 2560x1440 res://tools/marketing/capture_capsula.tscn -- calle <archivo.png>
  (y finca; heroe a 3840x1240) y se guardan como JPG de calidad 95 (ver marketing/README.md).
- marketing/steam/logo_ancho.png y logo_alto.png (tools/marketing/render_logo.tscn -- <archivo> 4 ancho|alto).
- icon.png (el ícono del juego) para el ícono de la comunidad.
Escribe en marketing/paquete_steam/imagenes/ los archivos con los nombres y tamaños de la guía
(marketing/paquete_steam/GUIA_PASO_A_PASO.md, paso 4) y las dos imágenes del anuncio, y una hoja para revisarlas
(con la cápsula principal también a un tercio de su tamaño) en marketing/paquete_steam/imagenes/revision/ si se pasa
--revision <carpeta>.

La composición: la calle de Bucaramanga (el primer acto) y, en un panel cortado en diagonal, la finca de Noruega en la
noche polar (el segundo acto), con una franja crema entre los dos; el logo va sobre la calle, donde un degradado azul
noche deja el espacio limpio. Sin el cuadro azul del ícono (parecía de juego de celular) y con el nombre grande, que se
lee a un tercio del tamaño.
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
SCENES = os.path.join(ROOT, 'marketing', 'steam', 'escenas')
LOGOS = os.path.join(ROOT, 'marketing', 'steam')
OUT = os.path.join(ROOT, 'marketing', 'paquete_steam', 'imagenes')
NIGHT = (18, 33, 47)  # azul noche de la paleta
CREAM = (241, 221, 178)
SS = 2  # se dibuja al doble y se reduce (bordes suaves en la diagonal)


def load(name):
    return Image.open(os.path.join(SCENES, name)).convert('RGB')


def logo(name):
    lg = Image.open(os.path.join(LOGOS, name)).convert('RGBA')
    return lg.crop(lg.getbbox())


def cover(img, w, h, focus=(0.5, 0.5), zoom=1.0):
    """Recorta y escala la imagen para llenar w×h sin deformar; `focus` es el punto que queda al centro (0 a 1)."""
    s = max(w / img.width, h / img.height) * zoom
    im = img.resize((max(w, round(img.width * s)), max(h, round(img.height * s))), Image.LANCZOS)
    x = min(max(0, round(im.width * focus[0] - w / 2)), im.width - w)
    y = min(max(0, round(im.height * focus[1] - h / 2)), im.height - h)
    return im.crop((x, y, x + w, y + h))


def gradient(img, box, strength=0.75, direction='down', color=NIGHT):
    """Oscurece con un degradado azul noche dentro de `box` (x0, y0, x1, y1): más oscuro en el borde de donde viene."""
    w, h = img.size
    x0, y0, x1, y1 = box
    mask = Image.new('L', (w, h), 0)
    d = ImageDraw.Draw(mask)
    if direction in ('down', 'up'):
        n = max(1, y1 - y0)
        for i in range(n):
            t = i / n
            a = (1 - t) if direction == 'down' else t
            d.line([(x0, y0 + i), (x1, y0 + i)], fill=int(255 * strength * a ** 1.4))
    else:
        n = max(1, x1 - x0)
        for i in range(n):
            t = i / n
            a = (1 - t) if direction == 'right' else t
            d.line([(x0 + i, y0), (x0 + i, y1)], fill=int(255 * strength * a ** 1.4))
    mask = mask.filter(ImageFilter.GaussianBlur(max(2, (y1 - y0 + x1 - x0) // 60)))
    return Image.composite(Image.new('RGB', (w, h), color), img, mask)


def split(left, right, size, line, vertical=True, lf=((0.5, 0.5), 1.0), rf=((0.5, 0.5), 1.0), stripe=0.012):
    """La escena `left` de un lado de la diagonal `line` y `right` del otro, cada una recortada para su lado (`lf` y
    `rf`: (foco, acercamiento) de cover).
    vertical=True: line = (x arriba, x abajo) en fracciones del ancho, `right` queda a la derecha.
    vertical=False: line = (y a la izquierda, y a la derecha) en fracciones del alto, `right` queda abajo."""
    w, h = size
    W, H = w * SS, h * SS
    base = Image.new('RGB', (W, H), NIGHT)
    other = Image.new('RGB', (W, H), NIGHT)
    if vertical:
        lw, rx = round(max(line) * W), round(min(line) * W)
        base.paste(cover(left, lw, H, *lf), (0, 0))
        other.paste(cover(right, W - rx, H, *rf), (rx, 0))
    else:
        lh, ry = round(max(line) * H), round(min(line) * H)
        base.paste(cover(left, W, lh, *lf), (0, 0))
        other.paste(cover(right, W, H - ry, *rf), (0, ry))
    mask = Image.new('L', (W, H), 0)
    d = ImageDraw.Draw(mask)
    if vertical:
        a, b = line[0] * W, line[1] * W
        band = stripe * W
        poly = [(a, 0), (W, 0), (W, H), (b, H)]
        def strip(k0, k1):
            return [(a + band * k0, 0), (a + band * k1, 0), (b + band * k1, H), (b + band * k0, H)]
    else:
        a, b = line[0] * H, line[1] * H
        band = stripe * H
        poly = [(0, a), (W, b), (W, H), (0, H)]
        def strip(k0, k1):
            return [(0, a + band * k0), (W, b + band * k0), (W, b + band * k1), (0, a + band * k1)]
    d.polygon(poly, fill=255)
    img = Image.composite(other, base, mask)
    # Una sombra suave del lado del panel y la franja crema con su borde azul noche.
    sh = Image.new('L', (W, H), 0)
    ImageDraw.Draw(sh).polygon(strip(1.0, 3.5), fill=110)
    sh = sh.filter(ImageFilter.GaussianBlur(band * 1.2))
    img = Image.composite(Image.new('RGB', (W, H), (0, 0, 0)), img, sh)
    d2 = ImageDraw.Draw(img)
    d2.polygon(strip(-1.0, 1.0), fill=NIGHT)
    d2.polygon(strip(-0.55, 0.55), fill=CREAM)
    return img.resize((w, h), Image.LANCZOS)


def put_logo(img, lg, width, center):
    """Pega el logo con su ancho en píxeles y su centro (fracciones de la imagen)."""
    w = int(width)
    l2 = lg.resize((w, round(lg.height * w / lg.width)), Image.LANCZOS)
    x = round(img.width * center[0] - l2.width / 2)
    y = round(img.height * center[1] - l2.height / 2)
    base = img.convert('RGBA')
    base.alpha_composite(l2, (x, y))
    return base.convert('RGB')


def save(img, name):
    path = os.path.join(OUT, name)
    if name.endswith('.jpg'):
        img.convert('RGB').save(path, quality=92, optimize=True)
    else:
        img.save(path, optimize=True)
    print(f'{name}: {img.size[0]}×{img.size[1]}, {os.path.getsize(path) // 1024} KB')
    return img


def main():
    os.makedirs(OUT, exist_ok=True)
    calle, finca, heroe = load('calle.jpg'), load('finca.jpg'), load('heroe.jpg')
    # Del héroe se quita el borde de abajo (alguien que pasaba pegado a la cámara asomaba la cabeza).
    heroe = cover(heroe, 3840, 1240, (0.5, 0.42), 1.12)
    wide, tall = logo('logo_ancho.png'), logo('logo_alto.png')
    made = {}

    # Cápsula principal 1232×706: la calle (dos tercios) y la finca en la noche polar; el logo en la franja de arriba
    # de la calle (fachadas lejanas, sin nada importante), sobre un degradado azul noche.
    w, h = 1232, 706
    img = split(calle, finca, (w, h), (0.70, 0.62), lf=((0.52, 0.62), 1.0), rf=((0.52, 0.45), 1.0))
    img = gradient(img, (0, 0, int(w * 0.72), int(h * 0.36)), 0.9)
    made['principal'] = save(put_logo(img, wide, w * 0.60, (0.34, 0.14)), 'principal_1232x706.png')

    # Cabecera 920×430 (también la cabecera de la biblioteca): igual, con el logo un poco más grande.
    w, h = 920, 430
    img = split(calle, finca, (w, h), (0.72, 0.64), lf=((0.52, 0.64), 1.0), rf=((0.52, 0.45), 1.0))
    img = gradient(img, (0, 0, int(w * 0.74), int(h * 0.38)), 0.9)
    made['cabecera'] = save(put_logo(img, wide, w * 0.64, (0.355, 0.15)), 'cabecera_920x430.png')

    # Cápsula pequeña 462×174: casi solo el logo (a ese tamaño la escena no se lee), sobre la calle oscurecida.
    w, h = 462, 174
    img = split(calle, finca, (w, h), (0.86, 0.80), lf=((0.5, 0.62), 1.1), rf=((0.55, 0.4), 1.0))
    img = ImageEnhance.Brightness(img.filter(ImageFilter.GaussianBlur(1.2))).enhance(0.55)
    made['pequena'] = save(put_logo(img, wide, w * 0.90, (0.47, 0.52)), 'pequena_462x174.png')

    # Vertical 748×896 y biblioteca 600×900: la calle arriba, la finca abajo, el logo alto arriba.
    # Salen de la calle ancha (sin las cifras de las ventas, que en un recorte tan angosto quedaban cortadas en el borde).
    for name, (w, h), fx in (('vertical_748x896.png', (748, 896), 0.49), ('biblioteca_600x900.png', (600, 900), 0.465)):
        img = split(heroe, finca, (w, h), (0.70, 0.78), vertical=False, lf=((fx, 0.55), 1.0),
                    rf=((0.45, 0.62), 1.0))
        img = gradient(img, (0, 0, w, int(h * 0.34)), 0.92)
        made[name] = save(put_logo(img, tall, w * 0.64, (0.5, 0.155)), name)

    # Fondo de la página 1438×810 (opcional): la noche polar, oscura y suave (va detrás de los textos de la página).
    w, h = 1438, 810
    bg = cover(finca, w, h, (0.5, 0.4)).filter(ImageFilter.GaussianBlur(2.0))
    bg = ImageEnhance.Brightness(ImageEnhance.Color(bg).enhance(0.8)).enhance(0.55)
    bg = gradient(bg, (0, int(h * 0.45), w, h), 0.85, 'up')
    save(bg, 'fondo_pagina_1438x810.png')

    # Héroe de la biblioteca 3840×1240, sin texto.
    save(cover(heroe, 3840, 1240), 'biblioteca_fondo_3840x1240.png')

    # Logo de la biblioteca 1280×720, fondo transparente (Steam lo pone sobre el héroe).
    canvas = Image.new('RGBA', (1280, 720), (0, 0, 0, 0))
    lw = 1180
    l2 = tall.resize((lw, round(tall.height * lw / tall.width)), Image.LANCZOS)
    if l2.height > 680:
        l2 = tall.resize((round(tall.width * 680 / tall.height), 680), Image.LANCZOS)
    canvas.alpha_composite(l2, ((1280 - l2.width) // 2, (720 - l2.height) // 2))
    save(canvas, 'biblioteca_logo_1280x720.png')

    # Ícono de la comunidad 184×184 (JPG): el ícono del juego, con las esquinas del mismo azul.
    icon = Image.open(os.path.join(ROOT, 'icon.png')).convert('RGBA').resize((184, 184), Image.LANCZOS)
    corner = (31, 81, 128)
    back = Image.new('RGBA', (184, 184), corner + (255,))
    back.alpha_composite(icon)
    save(back.convert('RGB'), 'icono_comunidad_184x184.jpg')

    # El anuncio: portada 800×450 (como la principal) y cabecera 1920×622 (la calle ancha y la finca).
    w, h = 800, 450
    img = split(calle, finca, (w, h), (0.70, 0.62), lf=((0.52, 0.62), 1.0), rf=((0.52, 0.45), 1.0))
    img = gradient(img, (0, 0, int(w * 0.72), int(h * 0.36)), 0.9)
    save(put_logo(img, wide, w * 0.60, (0.34, 0.14)), 'anuncio_portada_800x450.png')
    w, h = 1920, 622
    img = split(heroe, finca, (w, h), (0.70, 0.62), lf=((0.52, 0.55), 1.0), rf=((0.52, 0.42), 1.0))
    img = gradient(img, (0, 0, int(w * 0.40), h), 0.85, 'right')
    save(put_logo(img, tall, w * 0.24, (0.15, 0.5)), 'anuncio_cabecera_1920x622.png')

    if '--revision' in sys.argv:
        rev = sys.argv[sys.argv.index('--revision') + 1]
        os.makedirs(rev, exist_ok=True)
        p = made['principal']
        p.resize((p.width // 3, p.height // 3), Image.LANCZOS).save(os.path.join(rev, 'principal_un_tercio.png'))
        c = made['cabecera']
        c.resize((c.width // 2, c.height // 2), Image.LANCZOS).save(os.path.join(rev, 'cabecera_mitad.png'))
        print('revisión en', rev)


if __name__ == '__main__':
    main()
