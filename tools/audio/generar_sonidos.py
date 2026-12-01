"""Genera los sonidos y la música del juego (originales, hechos con matemáticas).

Uso (desde la carpeta del proyecto):
    pip install numpy soundfile
    python3 tools/audio/generar_sonidos.py

Escribe archivos .ogg en audio/sfx, audio/ambience y audio/music. Todo es original
del proyecto (no usa grabaciones de terceros), así que no tiene problemas de licencia.
Para cambiar un sonido, ajuste su función y vuelva a ejecutar el script.
"""
import os
import numpy as np
import soundfile as sf

SR = 22050
ROOT = os.path.join(os.path.dirname(__file__), "..", "..", "audio")
rng = np.random.default_rng(2026)


def t(seconds):
    return np.arange(int(SR * seconds)) / SR


def env(n, attack=0.005, release=0.1, total=None):
    """Envolvente ataque-decaimiento exponencial."""
    x = np.arange(n) / SR
    a = np.clip(x / max(attack, 1e-4), 0, 1)
    return a * np.exp(-x / max(release, 1e-4))


def noise(seconds):
    return rng.uniform(-1, 1, int(SR * seconds))


def lowpass(x, cutoff):
    """Filtro pasa bajos de un polo (suave)."""
    alpha = 1 - np.exp(-2 * np.pi * cutoff / SR)
    y = np.zeros_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += alpha * (v - acc)
        y[i] = acc
    return y


def highpass(x, cutoff):
    return x - lowpass(x, cutoff)


def bandpass(x, low, high):
    return lowpass(highpass(x, low), high)


def sine(freq, seconds, phase=0.0):
    f = np.broadcast_to(np.asarray(freq, dtype=float), t(seconds).shape)
    return np.sin(2 * np.pi * np.cumsum(f) / SR + phase)


def pluck(freq, seconds, damping=0.996):
    """Cuerda pulsada (Karplus-Strong): guitarra o tiple."""
    n = int(SR * seconds)
    period = max(int(SR / freq), 2)
    buf = rng.uniform(-1, 1, period)
    out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % period]
        buf[i % period] = damping * 0.5 * (buf[i % period] + buf[(i + 1) % period])
    return out


def normalize(x, peak=0.8):
    m = np.max(np.abs(x))
    return x if m == 0 else x / m * peak


def fade(x, fin=0.005, fout=0.02):
    n = len(x)
    a, b = int(SR * fin), int(SR * fout)
    if a > 0:
        x[:a] *= np.linspace(0, 1, a)
    if b > 0:
        x[n - b:] *= np.linspace(1, 0, b)
    return x


def mix(*parts):
    n = max(len(p) for p in parts)
    out = np.zeros(n)
    for p in parts:
        out[:len(p)] += p
    return out


def at(x, seconds, total):
    out = np.zeros(int(SR * total))
    i = int(SR * seconds)
    end = min(len(out), i + len(x))
    out[i:end] += x[:end - i]
    return out


def save(folder, name, x, peak=0.8, loop_seconds=0.0):
    os.makedirs(os.path.join(ROOT, folder), exist_ok=True)
    x = normalize(np.asarray(x, dtype=float), peak)
    if loop_seconds > 0:
        # Cierre en bucle: el final se mezcla con el principio para que no se note el corte.
        k = int(SR * loop_seconds)
        head = x[:k].copy()
        x = x[k:]
        x[-k:] = x[-k:] * np.linspace(1, 0, k) + head * np.linspace(0, 1, k)
    else:
        x = fade(x)
    sf.write(os.path.join(ROOT, folder, name + ".ogg"), x.astype(np.float32), SR, format="OGG", subtype="VORBIS")
    print("  ", folder, name, "%.1f s" % (len(x) / SR))


# ----------------------------- Efectos -----------------------------------

def sfx():
    print("Efectos:")
    n = int(SR * 0.06)
    save("sfx", "click", sine(1300, 0.06) * env(n, 0.001, 0.015) + noise(0.06) * env(n, 0.0005, 0.003) * 0.3, 0.5)
    n = int(SR * 0.12)
    save("sfx", "grab", lowpass(noise(0.12), 900) * env(n, 0.002, 0.04) + sine(140, 0.12) * env(n, 0.002, 0.05) * 0.6, 0.6)
    n = int(SR * 0.3)
    sweep = bandpass(noise(0.3), 400, 2500) * np.sin(np.linspace(0, np.pi, n)) ** 2
    save("sfx", "whoosh", sweep, 0.6)
    n = int(SR * 0.14)
    save("sfx", "slap", lowpass(noise(0.14), 1400) * env(n, 0.001, 0.035) + sine(95, 0.14) * env(n, 0.001, 0.06), 0.7)
    # Cuchillo contra la tabla: golpe seco + madera
    n = int(SR * 0.16)
    chop = highpass(noise(0.16), 2500) * env(n, 0.0005, 0.008) + sine(185, 0.16) * env(n, 0.001, 0.045) \
        + lowpass(noise(0.16), 600) * env(n, 0.001, 0.03) * 0.8
    save("sfx", "chop", chop, 0.8)
    # Escamar: raspado rápido (varios trazos)
    n = int(SR * 0.32)
    strokes = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 16 * t(0.32)))
    save("sfx", "scale", highpass(noise(0.32), 3000) * strokes * env(n, 0.01, 0.25), 0.5)
    # Eviscerar: algo húmedo
    n = int(SR * 0.22)
    squish = lowpass(noise(0.22), 700) * env(n, 0.01, 0.08) + sine(np.linspace(320, 120, n), 0.22) * env(n, 0.005, 0.06) * 0.5
    save("sfx", "gut", squish, 0.6)
    # Empacar: papel
    n = int(SR * 0.4)
    crackle = np.where(rng.random(n) > 0.985, rng.uniform(-1, 1, n), 0.0)
    save("sfx", "pack", bandpass(crackle * 3 + noise(0.4) * 0.15, 1500, 7000) * np.sin(np.linspace(0, np.pi, n)), 0.55)
    # Caja registradora: "cha-ching"
    total = 0.75
    bell = mix(*[sine(f, 0.7) * env(int(SR * 0.7), 0.002, d) * a
                 for f, d, a in ((2093, 0.35, 1.0), (2794, 0.25, 0.6), (3520, 0.18, 0.4), (4186, 0.12, 0.3))])
    drawer = bandpass(noise(0.12), 800, 3000) * env(int(SR * 0.12), 0.01, 0.05) * 0.5
    save("sfx", "register", at(drawer, 0.0, total) + at(bell * 0.8, 0.07, total) + at(bell, 0.16, total), 0.7)
    n = int(SR * 0.05)
    coin = sine(3300, 0.05) * env(n, 0.001, 0.02) + sine(5000, 0.05) * env(n, 0.001, 0.01) * 0.5
    save("sfx", "coins", at(coin, 0, 0.35) + at(coin * 0.8, 0.09, 0.35) + at(coin * 0.6, 0.17, 0.35), 0.5)
    # Cliente contento / molesto
    n = int(SR * 0.18)
    note = lambda f: sine(f, 0.18) * env(n, 0.004, 0.08) + sine(f * 2, 0.18) * env(n, 0.004, 0.04) * 0.3
    save("sfx", "happy", at(note(1047), 0, 0.4) + at(note(1319), 0.11, 0.4), 0.5)
    n = int(SR * 0.35)
    buzz = np.sign(sine(np.linspace(220, 150, n), 0.35)) * env(n, 0.01, 0.2)
    save("sfx", "angry", lowpass(buzz, 1200), 0.45)
    # Hielo: cubos que suenan
    total = 0.5
    ice = np.zeros(int(SR * total))
    for i in range(14):
        k = int(SR * 0.08)
        click = bandpass(noise(0.08), 2000, 6000) * env(k, 0.0005, 0.01)
        ice += at(click * rng.uniform(0.3, 1.0), rng.uniform(0, 0.42), total)
    save("sfx", "ice", ice, 0.6)
    # Limpiar: cepillo
    n = int(SR * 0.3)
    save("sfx", "scrub", bandpass(noise(0.3), 1200, 5000) * (0.6 + 0.4 * np.sin(2 * np.pi * 9 * t(0.3))) * np.sin(np.linspace(0, np.pi, n)), 0.45)
    # Reparar: martillo
    n = int(SR * 0.2)
    save("sfx", "hammer", sine(420, 0.2) * env(n, 0.0005, 0.03) + highpass(noise(0.2), 1500) * env(n, 0.0005, 0.01), 0.7)
    # Tarea terminada
    n = int(SR * 0.3)
    save("sfx", "done", at(sine(1568, 0.3) * env(n, 0.003, 0.12), 0, 0.5) + at(sine(2093, 0.3) * env(n, 0.003, 0.15), 0.09, 0.5), 0.5)
    # Misión o logro: arpegio
    total = 1.1
    fan = np.zeros(int(SR * total))
    for i, f in enumerate((523, 659, 784, 1047)):
        n = int(SR * 0.5)
        tone = (sine(f, 0.5) + 0.35 * sine(f * 2, 0.5) + 0.15 * sine(f * 3, 0.5)) * env(n, 0.005, 0.22)
        fan += at(tone, i * 0.11, total)
    save("sfx", "fanfare", fan, 0.6)
    # Empieza el día: campana "din-don"
    total = 1.6
    n = int(SR * 1.2)
    ding = lambda f: (sine(f, 1.2) + 0.5 * sine(f * 2.76, 1.2) + 0.25 * sine(f * 5.4, 1.2)) * env(n, 0.002, 0.45)
    save("sfx", "day_start", at(ding(880), 0, total) + at(ding(698), 0.45, total), 0.5)
    # Fin del día
    total = 1.3
    tones = sum(at(sine(f, 0.8) * env(int(SR * 0.8), 0.01, 0.35), i * 0.18, total) for i, f in enumerate((784, 659, 523)))
    save("sfx", "day_end", tones, 0.5)
    # Silbato (ladrón)
    n = int(SR * 0.5)
    trill = sine(2900 + 120 * np.sign(np.sin(2 * np.pi * 28 * t(0.5))), 0.5) * env(n, 0.01, 0.35)
    save("sfx", "whistle", trill + bandpass(noise(0.5), 2000, 4000) * env(n, 0.01, 0.3) * 0.2, 0.5)
    # Teléfono / pedido nuevo
    total = 0.9
    ring = (sine(1400, 0.35) + sine(1750, 0.35)) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 20 * t(0.35)))) * env(int(SR * 0.35), 0.005, 0.3)
    save("sfx", "phone", at(ring, 0, total) + at(ring, 0.45, total), 0.4)
    # Multa
    n = int(SR * 0.45)
    save("sfx", "fine", lowpass(np.sign(sine(np.linspace(300, 180, n), 0.45)), 900) * env(n, 0.01, 0.3), 0.4)
    # Construir: colocar mueble
    n = int(SR * 0.18)
    save("sfx", "place", lowpass(noise(0.18), 500) * env(n, 0.002, 0.05) + sine(110, 0.18) * env(n, 0.002, 0.08), 0.7)


# ----------------------------- Ambientes ----------------------------------

def ambience():
    print("Ambientes:")
    length = 20.0
    n = int(SR * length)
    # Calle del barrio: rumor de la ciudad, carros que pasan a lo lejos
    base = lowpass(noise(length), 350) * 0.6
    cars = np.zeros(n)
    for _ in range(5):
        dur = rng.uniform(2.5, 4.0)
        k = int(SR * dur)
        car = lowpass(noise(dur), 500) * np.sin(np.linspace(0, np.pi, k)) ** 2
        car += sine(np.linspace(90, 70, k), dur) * np.sin(np.linspace(0, np.pi, k)) ** 2 * 0.3
        cars += at(car, rng.uniform(0, length - dur - 2), length)
    birds = np.zeros(n)
    for _ in range(6):
        k = int(SR * 0.12)
        chirp = sine(np.linspace(3000, 4200, k), 0.12) * env(k, 0.005, 0.04)
        birds += at(chirp * 0.25, rng.uniform(0, length - 1), length)
    save("ambience", "street", base + cars * 0.8 + birds, 0.35, loop_seconds=2.0)
    # Plaza de mercado: murmullo de gente (ruido con forma de voces)
    chatter = np.zeros(n)
    for _ in range(40):
        dur = rng.uniform(0.6, 1.6)
        k = int(SR * dur)
        f0 = rng.uniform(140, 260)
        syll = 0.5 + 0.5 * np.sin(2 * np.pi * rng.uniform(3, 6) * t(dur))
        voice = bandpass(noise(dur), f0 * 2, f0 * 8) * syll * np.sin(np.linspace(0, np.pi, k))
        chatter += at(voice, rng.uniform(0, length - dur - 2), length)
    save("ambience", "market", chatter + lowpass(noise(length), 300) * 0.4, 0.35, loop_seconds=2.0)
    # Puerto de Noruega: olas y gaviotas
    swell = 0.55 + 0.45 * np.sin(2 * np.pi * t(length) / 5.0)
    waves = lowpass(noise(length), 450) * swell
    gulls = np.zeros(n)
    for _ in range(4):
        k = int(SR * 0.35)
        call = sine(np.linspace(1800, 1100, k), 0.35) * env(k, 0.02, 0.15) + sine(np.linspace(3600, 2200, k), 0.35) * env(k, 0.02, 0.1) * 0.3
        start = rng.uniform(0, length - 3)
        gulls += at(call * 0.5, start, length) + at(call * 0.4, start + 0.45, length)
    save("ambience", "harbor", waves + gulls, 0.35, loop_seconds=2.0)
    # Pescadería: zumbido de las neveras y ambiente de local
    hum = sine(60, length) * 0.4 + sine(120, length) * 0.25 + sine(180, length) * 0.1
    room = lowpass(noise(length), 250) * 0.5
    save("ambience", "shop", hum + room, 0.25, loop_seconds=2.0)


# ----------------------------- Música -------------------------------------

def note_freq(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def accordion(freq, seconds):
    vib = 1 + 0.004 * np.sin(2 * np.pi * 5.5 * t(seconds))
    f = freq * vib
    saw = sum(np.sin(2 * np.pi * np.cumsum(f * h) / SR) / h for h in range(1, 7))
    saw2 = sum(np.sin(2 * np.pi * np.cumsum(f * 1.004 * h) / SR) / h for h in range(1, 7))
    k = len(saw)
    shape = np.clip(np.arange(k) / (SR * 0.02), 0, 1) * np.clip((k - np.arange(k)) / (SR * 0.05), 0, 1)
    return lowpass((saw + saw2) * 0.5, 2500) * shape


def cumbia():
    """Cumbia suave (95 bpm): guacharaca, bajo, guitarra y acordeón. Para Colombia y el menú."""
    print("Música:")
    bpm = 95
    beat = 60 / bpm
    bars = 16
    total = bars * 4 * beat
    out = np.zeros(int(SR * total))
    # Progresión: Am - G - C - E (2 compases cada uno), dos veces
    chords = [(57, 60, 64), (55, 59, 62), (48, 52, 55), (52, 56, 59)]
    for bar in range(bars):
        chord = chords[(bar // 2) % 4]
        root = chord[0]
        t0 = bar * 4 * beat
        # Guacharaca: corcheas con acento
        for e in range(8):
            dur = beat / 2 * 0.9
            k = int(SR * dur)
            g = highpass(noise(dur), 3500) * env(k, 0.003, 0.05 if e % 2 else 0.09)
            out += at(g * (0.35 if e % 2 else 0.22), t0 + e * beat / 2, total)
        # Bajo: tumbao (1, 2+, 3)
        for pos, off in ((0, 0), (1.5, 7), (2, 0), (3.5, 7)):
            dur = beat * 0.9
            k = int(SR * dur)
            f = note_freq(root - 12 + off)
            b = (sine(f, dur) + 0.3 * sine(2 * f, dur)) * env(k, 0.005, 0.35)
            out += at(b * 0.55, t0 + pos * beat, total)
        # Guitarra: acordes a contratiempo
        for pos in (0.5, 1.5, 2.5, 3.5):
            for i, m in enumerate(chord):
                p = pluck(note_freq(m + 12), beat * 0.45, 0.993)
                out += at(p * 0.16, t0 + pos * beat + i * 0.008, total)
    # Acordeón: melodía pentatónica (La menor)
    scale = [69, 72, 74, 76, 79, 81]
    melody_rng = np.random.default_rng(95)
    for bar in range(4, bars):
        t0 = bar * 4 * beat
        positions = [0, 1, 1.5, 2.5, 3] if bar % 2 == 0 else [0, 0.5, 1.5, 2, 3]
        for j, pos in enumerate(positions):
            dur = beat * (0.9 if j < len(positions) - 1 else 0.95)
            m = scale[melody_rng.integers(0, len(scale))]
            if bar % 4 == 3 and j == len(positions) - 1:
                m = 69
            out += at(accordion(note_freq(m), dur) * 0.14, t0 + pos * beat, total)
    save("music", "cumbia", out, 0.6, loop_seconds=0.6)


def nordic():
    """Música tranquila para Noruega: colchón de cuerdas y notas pulsadas (68 bpm)."""
    bpm = 68
    beat = 60 / bpm
    bars = 12
    total = bars * 4 * beat
    out = np.zeros(int(SR * total))
    chords = [(50, 57, 62, 65), (46, 53, 58, 62), (48, 55, 60, 64), (45, 52, 57, 61)]  # Dm Bb C A
    for bar in range(bars):
        chord = chords[bar % 4]
        t0 = bar * 4 * beat
        dur = 4 * beat
        k = int(SR * dur)
        shape = np.sin(np.linspace(0, np.pi, k)) ** 0.7
        pad = sum(sine(note_freq(m) * (1 + 0.002 * np.sin(2 * np.pi * 0.3 * t(dur))), dur) for m in chord) * shape
        out += at(lowpass(pad, 1200) * 0.18, t0, total)
        for i, pos in enumerate((0, 1, 2, 3)):
            m = chord[(i + bar) % 4] + 12
            out += at(pluck(note_freq(m), beat * 1.5, 0.997) * 0.22, t0 + pos * beat, total)
    save("music", "nordic", out, 0.55, loop_seconds=1.0)


if __name__ == "__main__":
    sfx()
    ambience()
    cumbia()
    nordic()
    print("Listo.")
