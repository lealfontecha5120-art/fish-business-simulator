#!/usr/bin/env python3
"""Mide el sonido del juego sin oírlo (Fase 21, aspecto 6).

Para cada pista de música, cada ambiente y cada efecto de `audio/`:
- sonoridad integrada (LUFS, EBU R128) y pico verdadero (dBTP), con el filtro ebur128 de ffmpeg;
- recortes: muestras a 0 dBFS o más (|x| >= 0,999);
- la vuelta del bucle (ambientes; la música no da la vuelta en seco desde la Fase 21, siempre pasa a la siguiente
  pieza o a sí misma con un fundido de 2 s): el salto entre la última y la primera muestra, comparado con el paso
  normal entre muestras (la mediana de |x[n+1] - x[n]|) y con los saltos más grandes dentro de la misma pista (el
  percentil 99,9: un golpe o una nota que empieza). Se nota como un clic si es más grande que los dos.

Uso: python3 tools/audio/medir_audio.py [carpeta_del_proyecto] > informe.md
Necesita ffmpeg y numpy. La sonoridad de la música se da como la oye el jugador: la del archivo más la ganancia de
cada pista en `autoload/audio.gd` (MUSIC_GAIN_DB), si la tiene.
"""
import json
import os
import re
import subprocess
import sys

import numpy as np

SR = 44100
LOOP_JUMP_MAX = 3.0  # veces el paso normal

MUSIC_SPREAD_MAX = 2.0  # ±1 LU: la más fuerte y la más baja a 2 LU o menos


def ebur128(path):
    out = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", path, "-af", "ebur128=peak=true",
                          "-f", "null", "-"], capture_output=True, text=True).stderr
    summary = out[out.rfind("Summary:"):]
    lufs = re.search(r"I:\s+(-?[\d.]+|-inf) LUFS", summary)
    peak = re.search(r"Peak:\s+(-?[\d.]+|-inf) dBFS", summary)
    to_f = lambda m: float(m.group(1)) if m and m.group(1) != "-inf" else float("-inf")
    return to_f(lufs), to_f(peak)


def samples(path):
    raw = subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-i", path, "-f", "f32le", "-ac", "1",
                          "-ar", str(SR), "-"], capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32)


def native(path):
    """Muestras con sus canales y frecuencia (para los recortes y la vuelta, sin remuestrear)."""
    info = json.loads(subprocess.run(["ffprobe", "-v", "error", "-show_streams", "-of", "json", path],
                                     capture_output=True, text=True).stdout)["streams"][0]
    ch = int(info["channels"])
    raw = subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-i", path, "-f", "f32le", "-"],
                         capture_output=True).stdout
    x = np.frombuffer(raw, dtype=np.float32)
    return x.reshape(-1, ch), int(info["sample_rate"])


def rms_db(x):
    v = float(np.sqrt(np.mean(np.square(x)))) if len(x) else 0.0
    return 20 * np.log10(max(v, 1e-9))


def loop_seam(x, sr):
    mono = x.mean(axis=1)
    step = float(np.median(np.abs(np.diff(mono)))) or 1e-9
    wrap = abs(float(mono[0]) - float(mono[-1]))
    p999 = float(np.percentile(np.abs(np.diff(mono)), 99.9))
    return wrap / step, wrap > p999


def music_gains(root):
    path = os.path.join(root, "autoload", "audio.gd")
    text = open(path, encoding="utf-8").read()
    m = re.search(r"const MUSIC_GAIN_DB := \{(.*?)\}", text, re.S)
    if not m:
        return {}
    return {k: float(v) for k, v in re.findall(r'"(\w+)":\s*(-?[\d.]+)', m.group(1))}


def measure(root):
    rows = {"music": [], "ambience": [], "sfx": []}
    gains = music_gains(root)
    for kind in rows:
        folder = os.path.join(root, "audio", kind)
        for name in sorted(f for f in os.listdir(folder) if f.endswith(".ogg")):
            path = os.path.join(folder, name)
            lufs, peak = ebur128(path)
            x, sr = native(path)
            clips = int(np.sum(np.abs(x) >= 0.999))
            row = {"name": name[:-4], "lufs": lufs, "peak": peak, "clips": clips, "seconds": len(x) / sr}
            if kind != "sfx":
                row["jump"], row["click"] = loop_seam(x, sr)
            if kind == "music":
                row["gain"] = gains.get(row["name"], 0.0)
                row["heard"] = lufs + row["gain"]
            rows[kind].append(row)
    return rows


def fmt(v, d=1):
    return "−inf" if v == float("-inf") else f"{v:.{d}f}".replace("-", "−").replace(".", ",")


def report(rows):
    out = ["# Medición del sonido (sin oídos)", "",
           "> Hecho con `tools/audio/medir_audio.py` (ffmpeg ebur128 y numpy) sobre los archivos del juego.", ""]
    music = rows["music"]
    heard = [r["heard"] for r in music]
    spread = max(heard) - min(heard)
    out += ["## Música", "",
            "| Pista | Dura (s) | LUFS del archivo | Ganancia en el juego (dB) | LUFS que se oyen | Pico verdadero con la ganancia (dBTP) | Recortes |",
            "|---|---|---|---|---|---|---|"]
    for r in music:
        out.append(f"| {r['name']} | {fmt(r['seconds'], 0)} | {fmt(r['lufs'])} | {fmt(r['gain'])} | {fmt(r['heard'])} | "
                   f"{fmt(r['peak'] + r['gain'])} | {r['clips']} |")
    out += ["", f"De la más baja a la más fuerte: **{fmt(spread)} LU** (meta: 2 o menos, ±1 LU).", ""]
    out += ["## Ambientes", "", "| Ambiente | Dura (s) | LUFS | Pico verdadero (dBTP) | Recortes | Salto al dar la vuelta (veces el paso normal) | ¿Clic? |",
            "|---|---|---|---|---|---|---|"]
    for r in rows["ambience"]:
        out.append(f"| {r['name']} | {fmt(r['seconds'], 0)} | {fmt(r['lufs'])} | {fmt(r['peak'])} | {r['clips']} | "
                   f"{fmt(r['jump'])} | {'sí' if r['click'] else 'no'} |")
    out += ["", "## Efectos", "", "(Los de menos de 0,4 s no tienen sonoridad integrada: la medida necesita al menos una ventana "
            "de 400 ms; sale \"—\".)", "", "| Efecto | Dura (s) | LUFS | Pico verdadero (dBTP) | Recortes |", "|---|---|---|---|---|"]
    for r in rows["sfx"]:
        lufs = "—" if r["lufs"] <= -69.9 else fmt(r["lufs"])
        out.append(f"| {r['name']} | {fmt(r['seconds'], 2)} | {lufs} | {fmt(r['peak'])} | {r['clips']} |")
    clips = sum(r["clips"] for k in rows for r in rows[k])
    loops = [r for r in rows["ambience"] if r["jump"] > LOOP_JUMP_MAX and r["click"]]
    hot = [r for r in music if r["peak"] + r["gain"] > -1.0]
    out += ["", "## Resumen", "",
            f"- Recortes en todos los archivos: **{clips}** (meta: 0).",
            f"- Música, de la más baja a la más fuerte: **{fmt(spread)} LU** (meta: 2 o menos).",
            f"- Música que con su ganancia pasa de −1 dBTP: **{len(hot)}**" + (" (" + ", ".join(r["name"] for r in hot) + ")" if hot else "") + ".",
            f"- Ambientes con clic al dar la vuelta (salto de más de {fmt(LOOP_JUMP_MAX)} veces el paso normal y más grande que "
            f"los golpes de la misma pista): **{len(loops)}**"
            + (" (" + ", ".join(r["name"] for r in loops) + ")" if loops else "") + " (meta: 0).",
            "- La música no da la vuelta en seco: pasa a la otra pieza del día, o a sí misma, con un fundido cruzado de 2 s "
            "(`autoload/audio.gd`)."]
    return "\n".join(out) + "\n", {"clips": clips, "spread": spread, "loops": [r["name"] for r in loops],
                                    "hot": [r["name"] for r in hot]}


if __name__ == "__main__":
    root = sys.argv[1] if len(sys.argv) > 1 else "."
    text, summary = report(measure(root))
    sys.stdout.write(text)
    sys.stderr.write(json.dumps(summary) + "\n")
