#!/usr/bin/env python3
"""Arma el borrador del tráiler (guion en docs/TRAILER.md) con las tomas que graba
tools/marketing/trailer_tomas.tscn en el modo Movie Maker de Godot.

Uso:
    python3 tools/marketing/montar_trailer.py <carpeta de tomas> <salida.mp4> <es|en>

- Corta el arranque de cada toma (los cuadros en que el lugar se arma) y las une con fundidos cortos.
- Pone los textos del guion abajo al centro (fuente Baloo 2 del juego, licencia OFL).
- Al final, el logo sobre la plaza desenfocada y la invitación a la lista de deseados.
- Música: la cumbia del juego (audio/music/cumbia.ogg, hecha por el generador del proyecto), con
  fundido al principio y al final.
Necesita ffmpeg con libx264 y drawtext. Escribe una tira de cuadros (<salida>_cuadros.jpg) para
revisar el montaje sin ver el video.
"""
import os
import subprocess
import sys
import tempfile

FPS = 30
# Cuadros de arranque de cada toma (WARMUP_FRAMES en trailer_tomas.gd).
WARMUP = 60 / FPS
FADE = 0.4
END_CARD = 5.0
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FONT = os.path.join(ROOT, "assets", "fonts", "Baloo2[wght].ttf")
LOGO = os.path.join(ROOT, "marketing", "steam", "logo.png")
MUSIC = os.path.join(ROOT, "audio", "music", "cumbia.ogg")

# (toma, segundos que se ven, textos). Cada texto es (español, inglés); si una toma tiene dos, se reparten
# su tiempo en partes iguales. Sin texto: [].
SHOTS = [
    ("barrio", 5.0, [("Bucaramanga, Colombia", "Bucaramanga, Colombia"),
                     ("Empiece con una carretilla", "Start with a fish cart")]),
    ("mayorista", 3.0, [("Compre al mayorista", "Buy from the wholesaler")]),
    ("tabla", 5.0, [("Prepare cada pedido", "Prepare every order")]),
    ("clientes", 4.0, [("Venda, regatee… o dé la ñapa", "Sell, haggle… or throw in a ñapa")]),
    ("plaza", 4.0, [("Gane fama en la plaza de mercado", "Make a name at the market hall")]),
    ("renovacion", 4.0, [("Arregle un local abandonado", "Fix up an abandoned shop")]),
    ("reformado", 4.0, [("…y ábralo como pescadería", "…and open your own fish shop")]),
    ("pescaderia", 5.0, [("Contrate empleados y crezca", "Hire staff and grow")]),
    ("giron", 2.5, [("De Bucaramanga…", "From Bucaramanga…")]),
    ("floridablanca", 2.5, []),
    ("noruega", 3.0, [("…hasta Noruega", "…all the way to Norway")]),
    ("feria", 3.0, [("Temporadas y fiestas", "Seasons and festivals")]),
]
END_TEXT = {
    "es": ("Acceso anticipado en Steam", "Agréguelo a su lista de deseados"),
    "en": ("Coming to Steam Early Access", "Wishlist it now"),
}


def run(cmd):
    print(" ".join(cmd[:6]), "...")
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)


def text_filter(tmp, name, text, start, end, size=64, y="h-th-110"):
    path = os.path.join(tmp, name + ".txt")
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    return (f"drawtext=fontfile='{FONT}':textfile='{path}':fontsize={size}:fontcolor=white:"
            f"borderw=3:bordercolor=black@0.55:box=1:boxcolor=black@0.35:boxborderw=22:"
            f"x=(w-text_w)/2:y={y}:enable='between(t,{start:.2f},{end:.2f})'")


def main():
    if len(sys.argv) < 4 or sys.argv[3] not in ("es", "en"):
        print(__doc__)
        sys.exit(1)
    takes_dir, out, lang = sys.argv[1], sys.argv[2], sys.argv[3]
    with tempfile.TemporaryDirectory() as tmp:
        # 1. Cada toma, sin el arranque y con lo justo para el fundido.
        clips = []
        for i, (name, seconds, _texts) in enumerate(SHOTS):
            src = os.path.join(takes_dir, name + ".avi")
            clip = os.path.join(tmp, f"{i:02d}.mp4")
            run(["ffmpeg", "-y", "-ss", f"{WARMUP:.3f}", "-i", src, "-t", f"{seconds + FADE:.3f}", "-an",
                 "-vf", f"fps={FPS},scale=1920:1080,format=yuv420p", "-c:v", "libx264", "-crf", "14", "-preset", "fast", clip])
            clips.append((clip, seconds + FADE))
        # 2. La tarjeta final: el logo sobre el último cuadro de la plaza, desenfocado.
        plaza = clips[[s[0] for s in SHOTS].index("plaza")][0]
        still = os.path.join(tmp, "fondo.png")
        run(["ffmpeg", "-y", "-sseof", "-0.2", "-i", plaza, "-frames:v", "1", still])
        card = os.path.join(tmp, "final.mp4")
        top, bottom = END_TEXT[lang]
        card_text = ",".join([
            text_filter(tmp, "fin1", top, 0, END_CARD, 54, "h*0.66"),
            text_filter(tmp, "fin2", bottom, 0.4, END_CARD, 66, "h*0.66+100"),
        ])
        run(["ffmpeg", "-y", "-loop", "1", "-t", f"{END_CARD:.2f}", "-i", still, "-i", LOGO,
             "-filter_complex",
             f"[0:v]gblur=sigma=14,eq=brightness=-0.12[bg];[1:v]scale=1150:-1[logo];"
             f"[bg][logo]overlay=(W-w)/2:H*0.12,{card_text},fps={FPS},format=yuv420p[v]",
             "-map", "[v]", "-c:v", "libx264", "-crf", "14", "-preset", "fast", card])
        clips.append((card, END_CARD))
        # 3. Fundidos entre tomas y los textos de cada una.
        inputs = []
        for clip, _d in clips:
            inputs += ["-i", clip]
        chain = []
        offset = 0.0
        last = "[0:v]"
        starts = [0.0]
        for i in range(1, len(clips)):
            offset += clips[i - 1][1] - FADE
            starts.append(offset)
            label = f"[x{i}]"
            chain.append(f"{last}[{i}:v]xfade=transition=fade:duration={FADE}:offset={offset:.3f}{label}")
            last = label
        total = starts[-1] + END_CARD
        texts = []
        for i, (name, seconds, shot_texts) in enumerate(SHOTS):
            part = seconds / max(len(shot_texts), 1)
            for j, (es, en) in enumerate(shot_texts):
                start = starts[i] + j * part
                texts.append(text_filter(tmp, f"t{i:02d}_{j}", es if lang == "es" else en,
                                         start + 0.35, start + part - 0.15))
        chain.append(f"{last}{','.join(texts)}[v]")
        audio = (f"[{len(clips)}:a]atrim=0:{total:.3f},afade=t=in:d=0.6,"
                 f"afade=t=out:st={total - 3.0:.3f}:d=3,volume=0.9[a]")
        chain.append(audio)
        run(["ffmpeg", "-y"] + inputs + ["-stream_loop", "2", "-i", MUSIC, "-filter_complex", ";".join(chain),
             "-map", "[v]", "-map", "[a]", "-c:v", "libx264", "-crf", "18", "-preset", "medium", "-pix_fmt", "yuv420p",
             "-r", str(FPS), "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", out])
        # 4. Una tira de cuadros para revisar el montaje (uno cada 2,5 s).
        sheet = os.path.splitext(out)[0] + "_cuadros.jpg"
        run(["ffmpeg", "-y", "-i", out, "-vf", "fps=0.4,scale=480:270,tile=5x4", "-frames:v", "1", "-q:v", "4", sheet])
        print(f"Tráiler: {out} ({total:.1f} s) · cuadros: {sheet}")


if __name__ == "__main__":
    main()
