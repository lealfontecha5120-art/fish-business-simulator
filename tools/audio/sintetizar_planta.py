"""Sonidos de la planta (Fase 15), hechos aquí con numpy: obra propia del proyecto, CC0.

Genera en audio/sfx/ (y audio/ambience/) archivos OGG con ffmpeg:
- ambience/plant_belt.ogg: el zumbido de la banda con el traqueteo de los rodillos (lazo sin corte, 4 s).
- sfx/steam.ogg: un soplo de vapor (cocedores, ahumadero, secadero).
- sfx/saw.ogg: la sierra de rodajas del fletán.
- sfx/can_seal.ogg: el golpe metálico de la enlatadora al cerrar una lata.
- sfx/ship_horn.ogg: la bocina del barco de carga de la exportadora.

Uso: python3 tools/audio/sintetizar_planta.py   (desde la raíz del proyecto; necesita numpy y ffmpeg)
Siempre da lo mismo (semilla fija).
"""
import os
import subprocess
import tempfile
import wave

import numpy as np

RATE = 44100
rng = np.random.default_rng(15)


def t_axis(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def lowpass(x, cutoff):
    # Un filtro de un polo, suficiente para dar color al ruido.
    a = np.exp(-2.0 * np.pi * cutoff / RATE)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = (1.0 - a) * v + a * acc
        y[i] = acc
    return y


def bandpass(x, low, high):
    return lowpass(x, high) - lowpass(x, low)


def envelope(n, attack, release):
    env = np.ones(n)
    a = max(int(attack * RATE), 1)
    r = max(int(release * RATE), 1)
    env[:a] = np.linspace(0.0, 1.0, a)
    env[-r:] *= np.linspace(1.0, 0.0, r)
    return env


def normalize(x, peak=0.85):
    m = np.max(np.abs(x))
    return x * (peak / m) if m > 0 else x


def write_ogg(path, x):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    data = (np.clip(x, -1.0, 1.0) * 32767).astype(np.int16)
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tmp:
        wav_path = tmp.name
    with wave.open(wav_path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data.tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav_path, "-c:a", "libvorbis", "-q:a", "4", path], check=True)
    os.remove(wav_path)
    print(path, os.path.getsize(path))


def belt():
    # 4 s exactos para que el lazo no corte: frecuencias enteras por ciclo y rodillos cada 0,25 s.
    t = t_axis(4.0)
    hum = 0.5 * np.sin(2 * np.pi * 60 * t) + 0.25 * np.sin(2 * np.pi * 120 * t) + 0.1 * np.sin(2 * np.pi * 180 * t)
    # Fase 21 (P-32): el ruido se filtra dos vueltas seguidas y se queda la segunda, para que el filtro llegue al
    # final con el mismo estado que al principio (antes saltaba al dar la vuelta: 7 veces el paso normal); y los
    # rodillos suenan entre los cortes (0,125 s después), no justo en el empalme.
    raw = rng.standard_normal(t.size)
    noise = lowpass(np.concatenate([raw, raw]), 400.0)[t.size:] * 3.0
    clicks = np.zeros(t.size)
    for k in range(16):
        start = int((k * 0.25 + 0.125) * RATE)
        n = int(0.03 * RATE)
        clicks[start:start + n] += bandpass(rng.standard_normal(n), 900.0, 3000.0) * np.linspace(1.0, 0.0, n) * 1.6
    x = hum * 0.6 + noise * 0.5 + clicks * 0.35
    return normalize(x, 0.6)


def steam():
    t = t_axis(1.3)
    x = bandpass(rng.standard_normal(t.size), 1500.0, 7000.0)
    x *= envelope(t.size, 0.05, 0.9) * (0.7 + 0.3 * np.sin(2 * np.pi * 7 * t))
    return normalize(x, 0.7)


def saw():
    t = t_axis(1.1)
    f = 720.0 + 60.0 * np.sin(2 * np.pi * 3 * t)
    phase = np.cumsum(f) / RATE
    tooth = 2.0 * (phase % 1.0) - 1.0
    grind = bandpass(rng.standard_normal(t.size), 2000.0, 8000.0) * 0.6
    x = (tooth * 0.5 + grind) * envelope(t.size, 0.08, 0.35)
    return normalize(lowpass(x, 6000.0), 0.6)


def can_seal():
    t = t_axis(0.45)
    x = np.zeros(t.size)
    for freq, decay, amp in [(310.0, 18.0, 1.0), (845.0, 26.0, 0.6), (1530.0, 35.0, 0.4), (2650.0, 50.0, 0.25)]:
        x += amp * np.sin(2 * np.pi * freq * t) * np.exp(-decay * t)
    hit = bandpass(rng.standard_normal(t.size), 1000.0, 6000.0) * np.exp(-60.0 * t) * 0.8
    return normalize(x + hit, 0.75)


def ship_horn():
    t = t_axis(2.2)
    x = np.zeros(t.size)
    for harmonic, amp in [(1, 1.0), (2, 0.55), (3, 0.35), (4, 0.2), (5, 0.12)]:
        x += amp * np.sin(2 * np.pi * 98.0 * harmonic * t + 0.3 * np.sin(2 * np.pi * 5 * t))
    x *= envelope(t.size, 0.15, 0.6)
    return normalize(lowpass(x, 1500.0), 0.7)


if __name__ == "__main__":
    write_ogg("audio/ambience/plant_belt.ogg", belt())
    write_ogg("audio/sfx/steam.ogg", steam())
    write_ogg("audio/sfx/saw.ogg", saw())
    write_ogg("audio/sfx/can_seal.ogg", can_seal())
    write_ogg("audio/sfx/ship_horn.ogg", ship_horn())
