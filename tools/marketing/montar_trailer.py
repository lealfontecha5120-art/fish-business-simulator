#!/usr/bin/env python3
"""Arma el tráiler (guion en docs/TRAILER.md) con las tomas que graba
tools/marketing/trailer_tomas.tscn en el modo Movie Maker de Godot.

Uso:
    python3 tools/marketing/montar_trailer.py <carpeta de tomas> <salida.mp4> <es|en>

- Las tomas con interfaz se graban en cada idioma (<carpeta>/<idioma>/<toma>.avi); las de cine, una vez
  (<carpeta>/<toma>.avi).
- Corta el arranque de cada toma (los cuadros en que el lugar se arma) y las une con fundidos cortos.
- Pone los textos del guion arriba a la izquierda (donde el HUD no tiene nada), en Baloo 2 (la fuente
  del juego, licencia OFL).
- Al final, el logo sobre la aurora desenfocada y la invitación a la lista de deseados.
- Sonido: los sonidos del juego de cada toma (el Movie Maker los graba en el .avi) bajo la cumbia del
  juego (audio/music/cumbia.ogg, hecha por el generador del proyecto), y todo llevado a -16 LUFS con
  el pico real por debajo de -1 dBTP (loudnorm de ffmpeg en dos pasadas y un limitador al final: con un golpe fuerte
  de la caja registradora, loudnorm solo dejaba el pico en +2 dBTP).
Necesita ffmpeg con libx264 y drawtext. Escribe una tira de cuadros (<salida>_cuadros.jpg, uno cada
2 s) para revisar el montaje sin ver el video.
"""
import json
import os
import re
import subprocess
import sys
import tempfile

FPS = 30
# Cuadros de arranque de cada toma (WARMUP_FRAMES o "warmup" en trailer_tomas.gd).
WARMUP = {"venta": 150}
DEFAULT_WARMUP = 60
FADE = 0.4
END_CARD = 4.5
# Calidad del video final: con este tope de tasa, 52 s quedan por debajo de 30 MB (lo que pide el paquete).
CRF = 21
MAXRATE = "4000k"
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FONT = os.path.join(ROOT, "assets", "fonts", "Baloo2[wght].ttf")
LOGO = os.path.join(ROOT, "marketing", "steam", "logo_ancho.png")
MUSIC = os.path.join(ROOT, "audio", "music", "cumbia.ogg")
# Volumen de cada parte antes de igualar la sonoridad: los golpes del juego (la caja, el cuchillo, los muebles) se oyen
# sobre la cumbia; el ambiente queda debajo. (Las tomas grabadas antes de apagar la música del lugar en
# trailer_tomas.gd la traen bajita: queda tapada por la cumbia.)
MUSIC_DB = -6.0
GAME_DB = -2.0

# (toma, segundos que se ven, desde qué segundo de la toma (después del arranque), textos). Cada texto es
# (español, inglés); si una toma tiene dos, se reparten su tiempo. Sin texto: [].
# Ronda 1 del jurado (Fase 20): abre jugando (las manos en la tabla desde el primer cuadro, después el regateo) y la
# toma de la calle desde lejos va tercera y corta (en Steam el tráiler arranca sin sonido y se juzga en esos segundos).
SHOTS = [
    ("tabla", 4.0, 0.4, [("Escame y corte cada pedido", "Scale and cut every order")]),
    # 3,6 s (Fase 23): con 4,6 el aviso de la misión cumplida salía encima del texto mientras se iba.
    ("venta", 3.6, 0.1, [("Venda, regatee… o dé la ñapa", "Sell, haggle… or throw in a ñapa")]),
    ("barrio", 2.0, 2.6, [("Su carretilla en Bucaramanga, Colombia", "Your cart in Bucaramanga, Colombia")]),
    ("plaza", 3.0, 0.5, [("Gane fama en la plaza de mercado", "Make a name at the market hall")]),
    ("renovacion", 2.6, 0.5, [("Arregle un local abandonado", "Fix up an abandoned shop")]),
    ("reformado", 2.6, 0.5, [("…y ábralo como pescadería", "…and open your own fish shop")]),
    ("construir", 3.6, 0.3, [("Amóblelo a su gusto", "Furnish it your way")]),
    ("pescaderia", 3.0, 0.5, [("Contrate empleados y crezca", "Hire staff and grow")]),
    ("feria", 2.6, 0.6, [("Temporadas y fiestas", "Seasons and festivals")]),
    ("noruega", 2.6, 0.4, [("Después, cruce el océano", "Then cross the ocean")]),
    ("banda", 3.6, 0.6, [("Trabaje la banda con sus manos", "Work the line by hand")]),
    ("lineas", 3.2, 0.8, [("Crezca hasta ocho líneas", "Grow to eight processing lines")]),
    ("exportadora", 2.8, 0.6, [("Exporte a Japón, España y EE. UU.", "Export to Japan, Spain and the US")]),
    ("muelle", 2.8, 0.6, [("Muelle propio, flota y jaulas de salmón", "Your own dock, fleet and salmon pens")]),
    ("aurora", 2.6, 0.6, [("Bajo la aurora boreal", "Under the northern lights")]),
]
# Dónde va el texto si arriba a la izquierda tapa la interfaz (en el modo construir, su panel de ayuda va arriba).
TEXT_POS = {"construir": ("40", "h*0.40")}
END_TEXT = {
    "es": ("Próximamente en Steam", "Agréguelo a su lista de deseados"),
    "en": ("Coming soon to Steam", "Wishlist it now"),
}


def run(cmd, capture=False):
    print(" ".join(str(c) for c in cmd[:6]), "...")
    r = subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    return r.stderr.decode("utf-8", "replace") if capture else ""


def take_path(takes_dir, name, lang):
    for p in (os.path.join(takes_dir, lang, name + ".avi"), os.path.join(takes_dir, name + ".avi")):
        if os.path.exists(p):
            return p
    raise SystemExit(f"Falta la toma {name} ({lang}) en {takes_dir}")


def text_filter(tmp, name, text, start, end, size=58, x="70", y="64"):
    path = os.path.join(tmp, name + ".txt")
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    fade_in = f"min(1,(t-{start:.2f})/0.25)"
    fade_out = f"min(1,({end:.2f}-t)/0.25)"
    return (f"drawtext=fontfile='{FONT}':textfile='{path}':fontsize={size}:fontcolor=white:"
            f"borderw=3:bordercolor=black@0.6:box=1:boxcolor=0x12212f@0.72:boxborderw=26:"
            f"alpha='min({fade_in},{fade_out})':"
            f"x={x}:y={y}:enable='between(t,{start:.2f},{end:.2f})'")


def main():
    if len(sys.argv) < 4 or sys.argv[3] not in ("es", "en"):
        print(__doc__)
        sys.exit(1)
    takes_dir, out, lang = sys.argv[1], sys.argv[2], sys.argv[3]
    with tempfile.TemporaryDirectory() as tmp:
        # 1. Cada toma, sin el arranque y con lo justo para el fundido; su sonido aparte.
        clips = []
        for i, (name, seconds, skip, _texts) in enumerate(SHOTS):
            src = take_path(takes_dir, name, lang)
            start = WARMUP.get(name, DEFAULT_WARMUP) / FPS + skip
            clip = os.path.join(tmp, f"{i:02d}.mp4")
            wav = os.path.join(tmp, f"{i:02d}.wav")
            run(["ffmpeg", "-y", "-ss", f"{start:.3f}", "-i", src, "-t", f"{seconds + FADE:.3f}", "-an",
                 "-vf", f"fps={FPS},scale=1920:1080:flags=lanczos,format=yuv420p", "-c:v", "libx264", "-crf", "12",
                 "-preset", "fast", clip])
            run(["ffmpeg", "-y", "-ss", f"{start:.3f}", "-i", src, "-t", f"{seconds + FADE:.3f}", "-vn",
                 "-af", f"aresample=48000,afade=t=in:d=0.15,afade=t=out:st={seconds:.3f}:d={FADE:.2f}",
                 "-ac", "2", wav])
            clips.append((clip, seconds + FADE, wav))
        # 2. La tarjeta final: el logo sobre el último cuadro de la aurora, desenfocado.
        aurora = clips[[s[0] for s in SHOTS].index("aurora")][0]
        still = os.path.join(tmp, "fondo.png")
        run(["ffmpeg", "-y", "-sseof", "-0.2", "-i", aurora, "-frames:v", "1", still])
        card = os.path.join(tmp, "final.mp4")
        top, bottom = END_TEXT[lang]
        card_text = ",".join([
            text_filter(tmp, "fin1", top, 0.3, END_CARD + 1, 64, "(w-text_w)/2", "h*0.64"),
            text_filter(tmp, "fin2", bottom, 0.8, END_CARD + 1, 76, "(w-text_w)/2", "h*0.64+130"),
        ])
        run(["ffmpeg", "-y", "-loop", "1", "-t", f"{END_CARD:.2f}", "-i", still, "-i", LOGO,
             "-filter_complex",
             f"[0:v]gblur=sigma=16,eq=brightness=-0.10[bg];[1:v]scale=1300:-1[logo];"
             f"[bg][logo]overlay=(W-w)/2:H*0.13,{card_text},fps={FPS},format=yuv420p[v]",
             "-map", "[v]", "-c:v", "libx264", "-crf", "12", "-preset", "fast", card])
        clips.append((card, END_CARD, None))
        # 3. Fundidos entre tomas y los textos de cada una.
        inputs = []
        for clip, _d, _w in clips:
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
        for i, (name, seconds, _skip, shot_texts) in enumerate(SHOTS):
            part = seconds / max(len(shot_texts), 1)
            for j, (es, en) in enumerate(shot_texts):
                start = starts[i] + j * part
                x, y = TEXT_POS.get(name, ("70", "64"))
                texts.append(text_filter(tmp, f"t{i:02d}_{j}", es if lang == "es" else en,
                                         start + 0.3, start + part - 0.05, x=x, y=y))
        chain.append(f"{last}{','.join(texts)}[v]")
        silent = os.path.join(tmp, "video.mp4")
        run(["ffmpeg", "-y"] + inputs + ["-filter_complex", ";".join(chain), "-map", "[v]",
             "-c:v", "libx264", "-crf", "10", "-preset", "fast", "-pix_fmt", "yuv420p", "-r", str(FPS), silent])
        # 4. El sonido: los del juego, cada uno en su sitio, bajo la música; después, a -16 LUFS.
        a_inputs, parts = [], []
        k = 0
        for i, (_c, _d, wav) in enumerate(clips):
            if wav is None:
                continue
            a_inputs += ["-i", wav]
            ms = int(starts[i] * 1000)
            parts.append(f"[{k}:a]adelay={ms}|{ms},volume={GAME_DB}dB[g{k}]")
            k += 1
        music_idx = k
        mix = "".join(f"[g{j}]" for j in range(k))
        graph = ";".join(parts + [
            f"{mix}amix=inputs={k}:normalize=0:dropout_transition=0[game]",
            f"[{music_idx}:a]atrim=0:{total:.3f},afade=t=in:d=0.6,afade=t=out:st={total - 3.0:.3f}:d=3,"
            f"volume={MUSIC_DB}dB[music]",
            f"[game][music]amix=inputs=2:normalize=0:duration=longest,atrim=0:{total:.3f}[a]",
        ])
        premix = os.path.join(tmp, "mezcla.wav")
        run(["ffmpeg", "-y"] + a_inputs + ["-stream_loop", "2", "-i", MUSIC, "-filter_complex", graph,
             "-map", "[a]", "-ar", "48000", premix])
        target = "I=-16:TP=-1.5:LRA=11"
        log = run(["ffmpeg", "-i", premix, "-af", f"loudnorm={target}:print_format=json", "-f", "null", "-"],
                  capture=True)
        m = json.loads(re.findall(r"\{[^{}]*\"input_i\"[^{}]*\}", log)[-1])
        norm = (f"loudnorm={target}:measured_I={m['input_i']}:measured_TP={m['input_tp']}:"
                f"measured_LRA={m['input_lra']}:measured_thresh={m['input_thresh']}:offset={m['target_offset']}:"
                f"linear=true,alimiter=limit=0.75:level=false:attack=2:release=60,aresample=48000")
        # 5. Todo junto: H.264 1920×1080 a 30 cuadros y AAC.
        run(["ffmpeg", "-y", "-i", silent, "-i", premix, "-map", "0:v", "-map", "1:a", "-af", norm,
             "-c:v", "libx264", "-crf", str(CRF), "-maxrate", MAXRATE, "-bufsize", "8000k", "-preset", "slow",
             "-profile:v", "high", "-pix_fmt", "yuv420p",
             "-r", str(FPS), "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-movflags", "+faststart",
             "-shortest", out])
        # 6. Una tira de cuadros para revisar el montaje (uno cada 2 s).
        sheet = os.path.splitext(out)[0] + "_cuadros.jpg"
        rows = int(total / 2 / 5) + 1
        run(["ffmpeg", "-y", "-i", out, "-vf", f"fps=0.5,scale=384:216,tile=5x{rows}", "-frames:v", "1", "-q:v", "4",
             sheet])
        print(f"Tráiler: {out} ({total:.1f} s) · cuadros: {sheet}")


if __name__ == "__main__":
    main()
