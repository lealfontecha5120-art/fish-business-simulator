"""Genera los sonidos y la música del juego.

Uso (desde la carpeta del proyecto):
    pip install numpy soundfile scipy
    python3 tools/audio/generar_sonidos.py

(scipy es opcional: con él los filtros van mucho más rápido.)
Los sonidos que se repiten salen en 2 a 4 variaciones (chop.ogg, chop_2.ogg, chop_3.ogg...): el juego
elige una al azar y además varía un poco el tono (Fase 12, Paso 4).

Escribe archivos .ogg en audio/sfx, audio/ambience y audio/music. Casi todo es original del proyecto,
hecho con matemáticas. Desde la Fase 12 también usa grabaciones reales con licencia CC0:
- assets/descargas/kenney/: sonidos de Kenney (ver KENNEY_SOUNDS): los de los kits oficiales en GitHub
  (colocar y rotar muebles, el fondo de pájaros e insectos de Floridablanca y Girón, las motos del
  barrio) y los packs RPG Audio, Interface Sounds y Music Jingles (monedas, cortar, agarrar, empacar, el
  pescado al apoyarlo, botones, listo, multa y las fanfarrias). Se guardan con su frecuencia, todas las
  tomas de un sonido con el mismo volumen (con un limitador para los golpes muy fuertes) y lo que les falte
  para el volumen del sintetizado queda en audio/volumen_grabaciones.gd (el juego lo suma al tocarlas).
- assets/descargas/sonidos/: los sonidos reales que el equipo baje después (ver docs/SONIDOS.md). La
  música lleva el prefijo "musica_" (musica_cumbia.ogg) y se guarda en estéreo y con su frecuencia.
  Un archivo "chop.ogg" (o .wav/.flac) ahí reemplaza al chop de Kenney o sintetizado, con el mismo
  volumen; "chop_2.ogg"... son sus variaciones. Cada uno se anota antes en docs/CREDITOS.md.
Si esas carpetas no están, el script usa los sonidos sintetizados de siempre.
Para cambiar un sonido sintetizado, ajuste su función y vuelva a ejecutar el script.
"""
import math
import os
import re
import numpy as np
import soundfile as sf
try:
    from scipy.signal import lfilter, resample_poly
except ImportError:  # sin scipy funciona igual, más lento
    lfilter = None
    resample_poly = None

SR = 22050
ROOT = os.path.join(os.path.dirname(__file__), "..", "..", "audio")
DOWNLOADS = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "descargas")
KENNEY = os.path.join(DOWNLOADS, "kenney")
REPLACEMENTS = os.path.join(DOWNLOADS, "sonidos")
rng = np.random.default_rng(2026)
## Efectos que sfx_variants() vuelve a hacer con sus variaciones: sfx() los calcula (para que el azar de
## los demás no cambie) pero no los guarda. Guardar dos veces el mismo archivo lo cambiaría en cada corrida.
REDONE = {"click", "grab", "slap", "chop", "scale", "gut", "pack", "register", "coins", "happy", "ice", "scrub", "hammer", "place"}
_skip = set()
## Volumen (dB) de cada sonido hecho aquí, para igualar a él los reemplazos aunque no se guarde.
LEVELS = {}
## Mientras kenney() y replacements() escriben las grabaciones reales.
_writing_real = False

## Grabaciones de los packs de Kenney (CC0, en assets/descargas/kenney/) que toman el lugar de los
## sintetizados (Fase 12, Paso 4). Cada toma se iguala al volumen del sintetizado.
KENNEY_SOUNDS = {
    "place": ["city/sonidos/placement-a.ogg", "city/sonidos/placement-b.ogg", "city/sonidos/placement-c.ogg",
              "city/sonidos/placement-d.ogg"],
    "rotate": ["city/sonidos/rotate.ogg"],
    "coins": ["rpg_audio/handleCoins.ogg", "rpg_audio/handleCoins2.ogg"],
    "chop": ["rpg_audio/chop.ogg", "rpg_audio/knifeSlice.ogg", "rpg_audio/knifeSlice2.ogg"],
    "grab": ["rpg_audio/handleSmallLeather.ogg", "rpg_audio/handleSmallLeather2.ogg"],
    "pack": ["rpg_audio/bookFlip1.ogg", "rpg_audio/bookFlip2.ogg", "rpg_audio/bookFlip3.ogg"],
    "slap": ["rpg_audio/dropLeather.ogg", "rpg_audio/bookPlace1.ogg", "rpg_audio/bookPlace2.ogg"],
    # Botones (revisión 3): dos tics cortos parecidos (antes un tic, un pitido y un golpe grave, muy distintos).
    "click": ["interface_sounds/click_001.wav", "interface_sounds/click_002.wav"],
    # Fase 21: cuatro tomas (antes dos): en la finca el "listo" sonaba hasta 9 veces por minuto cada una.
    "done": ["interface_sounds/confirmation_003.wav", "interface_sounds/confirmation_002.wav",
             "interface_sounds/confirmation_001.wav", "interface_sounds/confirmation_004.wav"],
    "fine": ["interface_sounds/error_006.wav"],
    # Fase 21: el acierto en la máquina de la finca (antes sonaba el "listo" de la tabla: con ocho líneas, cada toma
    # del "listo" sonaba 12 veces por minuto). Siete tomas del interruptor, un golpe mecánico, como de palanca.
    "machine": ["interface_sounds/switch_00%d.wav" % i for i in range(1, 8)],
    # Fanfarrias de tambor metálico (Music Jingles, revisión 3): misión, logro o zona nueva (una escalera que
    # sube y un do-re-sol-fa), empieza el día (dos notas que suben) y termina el día (la escalera que baja).
    "fanfare": ["music_jingles/jingles_steel_2.ogg", "music_jingles/jingles_steel_15.ogg"],
    "day_start": ["music_jingles/jingles_steel_8.ogg"],
    "day_end": ["music_jingles/jingles_steel_1.ogg"],
}
## Tope de pico de las grabaciones reales (revisión 3): con 0,95 el formato comprimido podía pasar de 1,0.
REAL_MAX_PEAK = 0.89
## Cuánto puede bajar el limitador el golpe de una grabación (dB) para que llegue al volumen sin pasar del tope.
MAX_LIMIT_DB = 6.0
## Cuánto más bajo que el sintetizado quedó cada grabación por el tope de pico (dB), para la documentación.
SHORTFALL = {}
## Volumen de los que no tienen sintetizado (rotar) o cuyo sintetizado no se hace (colocar).
KENNEY_LEVELS = {"place": -17.0, "rotate": -19.0, "machine": -17.3}  # machine: como el "listo"


def _replacement_targets():
    """{(carpeta, nombre): [archivos]} de los reemplazos reales en assets/descargas/sonidos/. La música
    lleva el prefijo "musica_" (por ejemplo musica_colonial.ogg: "colonial" también es un ambiente) y un
    ambiente puede llevar "ambiente_"; sin prefijo, un efecto o, si no lo hay, un ambiente."""
    found = {}
    if os.path.isdir(REPLACEMENTS):
        for f in sorted(os.listdir(REPLACEMENTS)):
            stem, ext = os.path.splitext(f)
            if ext.lower() not in (".ogg", ".wav", ".flac"):
                continue
            base = re.sub(r"_[2-4]$", "", stem)
            if base.startswith("musica_"):
                key = ("music", base[len("musica_"):])
            elif base.startswith("ambiente_"):
                key = ("ambience", base[len("ambiente_"):])
            elif os.path.exists(os.path.join(ROOT, "sfx", base + ".ogg")) or base in KENNEY_SOUNDS:
                key = ("sfx", base)
            else:
                key = ("ambience", base)
            found.setdefault(key, []).append(f)
    return found


REPLACED = _replacement_targets()
KENNEY_ACTIVE = {name for name, files in KENNEY_SOUNDS.items()
                 if os.path.exists(os.path.join(KENNEY, files[0])) and ("sfx", name) not in REPLACED}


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
    x = np.asarray(x, dtype=float)
    if lfilter is not None:
        return lfilter([alpha], [1.0, alpha - 1.0], x)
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


def loop_crossfade(x, seconds, sr=SR):
    """Cierra un sonido en bucle: el final se mezcla con el principio (curvas de igual potencia, para ruido
    y sonidos que no coinciden consigo mismos; un zumbido parejo sube 3 dB con ellas: ver la pescadería)."""
    k = int(sr * seconds)
    head = x[:k].copy()
    x = np.array(x[k:], dtype=float)
    x[-k:] = x[-k:] * np.cos(np.linspace(0, np.pi / 2, k)) + head * np.sin(np.linspace(0, np.pi / 2, k))
    return x


def save(folder, name, x, peak=0.8, loop_seconds=0.0, fin=0.005, fout=0.02):
    os.makedirs(os.path.join(ROOT, folder), exist_ok=True)
    x = normalize(np.asarray(x, dtype=float), peak)
    if loop_seconds > 0:
        # Cierre en bucle: el final se mezcla con el principio para que no se note el corte.
        # Con curvas de igual potencia (revisión 2): con rectas el volumen bajaba 3 dB a mitad del empalme.
        x = loop_crossfade(x, loop_seconds)
    else:
        x = fade(x, fin, fout)
    base = re.sub(r"_[2-4]$", "", name)
    if name == base and not _writing_real:
        LEVELS[(folder, name)] = rms_db(x)
    if not _writing_real and ((folder == "sfx" and name in _skip) or (folder, base) in REPLACED
                              or (folder == "sfx" and base in KENNEY_ACTIVE)):
        return  # lo guarda otro paso (las variaciones, Kenney o el sonido real)
    changed = _write_ogg(os.path.join(ROOT, folder, name + ".ogg"), x.astype(np.float32))
    print("  ", folder, name, "%.1f s" % (len(x) / SR), "" if changed else "(igual)")


def _write_ogg(path, x, sr=SR):
    """Escribe el .ogg solo si el sonido cambió. El formato guarda un número de serie al azar: reescribir
    un sonido igual cambiaría el archivo y git lo mostraría como cambiado (revisión 1 del Paso 4)."""
    tmp = path + ".nuevo.ogg"
    sf.write(tmp, x, sr, format="OGG", subtype="VORBIS")
    if os.path.exists(path):
        try:
            old, _ = sf.read(path)
            new, _ = sf.read(tmp)
            if len(old) == len(new) and np.array_equal(old, new):
                os.remove(tmp)
                return False
        except RuntimeError:
            pass
    os.replace(tmp, path)
    return True


# ------------------- Grabaciones reales CC0 (Fase 12, Paso 4) -------------------

def rms_db(x, sr=SR):
    """Volumen de la parte que suena (ventanas de 50 ms por encima de -40 dB del pico), en dB."""
    x = np.asarray(x, dtype=float)
    peak = np.max(np.abs(x)) + 1e-12
    w = max(1, int(sr * 0.05))
    n = len(x) // w
    if n == 0:
        return 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-12)
    r = np.sqrt(np.mean(x[:n * w].reshape(n, w) ** 2, axis=1))
    active = r[r > peak * 0.01]
    return 20 * np.log10((np.sqrt(np.mean(active ** 2)) if len(active) else np.sqrt(np.mean(x ** 2))) + 1e-12)


def save_level(folder, name, x, target_db, loop_seconds=0.0, max_peak=0.95, real=False, seamless=False):
    """Guarda con un volumen parejo: el de `target_db` (sin pasar de `max_peak`). Las grabaciones
    reales (`real`) tienen el golpe en los primeros milisegundos: el fundido es mucho más corto.
    `seamless`: sin fundidos (música que ya viene hecha para repetirse)."""
    x = normalize(np.asarray(x, dtype=float), 0.5)
    peak = 0.5 * 10 ** ((target_db - rms_db(x)) / 20)
    if seamless:
        save(folder, name, x, min(peak, max_peak), 0.0, fin=0.0, fout=0.0)
    elif real:
        save(folder, name, x, min(peak, max_peak), loop_seconds, fin=0.0005, fout=min(0.005, len(x) / SR / 4))
    else:
        save(folder, name, x, min(peak, max_peak), loop_seconds)


def resample(x, sr):
    """Pasa una grabación a la frecuencia del juego (22 050 Hz)."""
    if sr == SR:
        return x
    if resample_poly is not None:
        g = math.gcd(SR, sr)
        return resample_poly(x, SR // g, sr // g)
    # Sin scipy: suaviza (para que no aparezcan agudos falsos) y toma muestras.
    alpha = 1 - np.exp(-2 * np.pi * 0.45 * SR / sr)
    y = np.zeros_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += alpha * (v - acc)
        y[i] = acc
    idx = np.arange(int(len(x) * SR / sr)) * (sr / SR)
    return np.interp(idx, np.arange(len(x)), y)


def load_real(path, offset=0.0, seconds=0.0):
    """Lee una grabación (ogg, wav o flac), la pasa a mono y a 22 050 Hz."""
    x, sr = sf.read(path, always_2d=True)
    x = x.mean(axis=1)
    start = int(sr * offset)
    x = x[start:start + int(sr * seconds)] if seconds > 0 else x[start:]
    return resample(x, sr)


def trim(x, threshold=0.01, keep=0.005):
    """Quita el silencio del principio y del final (deja 5 ms antes del golpe)."""
    loud = np.nonzero(np.abs(x) > np.max(np.abs(x)) * threshold)[0]
    if len(loud) == 0:
        return x
    return x[max(0, loud[0] - int(SR * keep)):loud[-1] + 1]


def kenney_file(name):
    path = os.path.join(KENNEY, name)
    return path if os.path.exists(path) else None


def moto_pass(engine, r, seconds=8.0):
    """Una moto que pasa por la calle: se acerca, pasa cerca y se aleja (con el efecto Doppler)."""
    n = int(SR * seconds)
    tt = np.arange(n) / SR - seconds / 2  # 0 = cuando pasa más cerca
    speed = r.uniform(7.0, 11.0)          # m/s (25 a 40 km/h)
    closest = r.uniform(5.0, 9.0)         # m
    dist = np.sqrt(closest ** 2 + (speed * tt) ** 2)
    gain = closest / dist
    away = speed * (speed * tt) / dist    # velocidad con la que se aleja (negativa al acercarse)
    rate = 343.0 / (343.0 + away) * r.uniform(0.92, 1.08)
    pos = r.uniform(0, len(engine)) + np.cumsum(rate)
    y = np.interp(pos % (len(engine) - 1), np.arange(len(engine)), engine)
    far = lowpass(y, 700)                  # de lejos se oye más apagada
    out = (y * gain + far * (1 - gain)) * gain
    return out * np.sin(np.linspace(0, np.pi, n)) ** 2


def _remove_extra_variants(folder, name, count):
    """Borra las variaciones que sobran (name_3, name_4...) cuando ahora hay `count` tomas: no se mezclan
    tomas reales con sintetizadas. Las que se vuelven a escribir conservan su .import (si no, Godot les
    daría otro identificador y git las mostraría cambiadas)."""
    for i in range(count + 1, 9):
        for old in ("%s_%d.ogg" % (name, i), "%s_%d.ogg.import" % (name, i)):
            if os.path.exists(os.path.join(ROOT, folder, old)):
                os.remove(os.path.join(ROOT, folder, old))


def load_native(path):
    """Lee una grabación con su frecuencia y sus canales (en estéreo solo si los dos canales son distintos),
    sin el silencio del principio y del final."""
    x, sr = sf.read(path, always_2d=True)
    if x.shape[1] > 1 and np.allclose(x[:, 0], x[:, 1], atol=1e-4):
        x = x[:, :1]
    mono = np.abs(x).max(axis=1)
    loud = np.nonzero(mono > mono.max() * 0.01)[0]
    if len(loud):
        x = x[max(0, loud[0] - int(sr * 0.005)):loud[-1] + 1]
    return x, sr


def limit(x, sr, cap, release=0.03, lookahead=0.0015):
    """Limitador de picos: baja solo los golpes que pasan del tope (empieza 1,5 ms antes y suelta en 30 ms),
    para que una grabación con un golpe muy fuerte llegue al volumen de las demás sin recortarse."""
    level = np.abs(x).max(axis=1)
    need = np.minimum(1.0, cap / np.maximum(level, 1e-12))
    k = max(1, int(sr * lookahead))
    padded = np.concatenate([need, np.ones(k)])
    ahead = np.min(np.lib.stride_tricks.sliding_window_view(padded, k + 1), axis=1)[:len(need)]
    coeff = np.exp(-1.0 / (sr * release))
    gain = np.empty_like(ahead)
    cur = 1.0
    for i, v in enumerate(ahead):
        cur = v if v < cur else v + (cur - v) * coeff
        gain[i] = cur
    return x * gain[:, None]


def fit_level(x, sr, level_db):
    """La grabación con el volumen `level_db`, bajando con el limitador lo que pase del tope de pico. Devuelve
    (sonido, volumen logrado): si ni con el limitador al máximo alcanza, el volumen que sí logra."""
    want = 10 ** ((level_db - rms_db(x.mean(axis=1), sr)) / 20)
    peak = np.max(np.abs(x)) + 1e-12
    if want * peak <= REAL_MAX_PEAK:
        return x * want, level_db
    lo, hi = REAL_MAX_PEAK / peak, min(want, REAL_MAX_PEAK / peak * 10 ** (MAX_LIMIT_DB / 20))
    best = limit(x * hi, sr, REAL_MAX_PEAK)
    if rms_db(best.mean(axis=1), sr) <= level_db:
        return best, rms_db(best.mean(axis=1), sr)
    for _ in range(30):
        mid = (lo + hi) / 2
        y = limit(x * mid, sr, REAL_MAX_PEAK)
        if rms_db(y.mean(axis=1), sr) < level_db:
            lo = mid
        else:
            hi, best = mid, y
    return best, rms_db(best.mean(axis=1), sr)


def kenney():
    """Grabaciones reales de los packs de Kenney (CC0) en lugar de los sintetizados (ver KENNEY_SOUNDS).
    Revisión 3: se guardan con su frecuencia (a 22 050 Hz se perdía el brillo de las monedas y del papel) y
    todas las tomas de un sonido quedan con el mismo volumen, el del sintetizado: un limitador baja solo el
    golpe de las que pasarían del tope de pico (antes esas quedaban más bajas, hasta 3 dB distintas)."""
    global _writing_real
    if not KENNEY_ACTIVE:
        print("(Sin los sonidos de Kenney en assets/descargas/kenney: se quedan los sintetizados.)")
        return
    print("Sonidos reales (Kenney, CC0):")
    _writing_real = True
    for name in sorted(KENNEY_ACTIVE):
        paths = [p for p in (kenney_file(f) for f in KENNEY_SOUNDS[name]) if p][:7]
        save_real_takes(name, paths, KENNEY_LEVELS.get(name, LEVELS.get(("sfx", name), -19.0)))
    _writing_real = False
    write_gains()


def save_real_takes(name, paths, target_db):
    """Guarda las tomas reales de un efecto (name, name_2...) con su frecuencia y todas con el mismo volumen: el
    del sintetizado si alcanza sin pasar del tope de pico (con el limitador); si no, el que alcancen todas."""
    takes = [load_native(p) for p in paths]
    level = min([target_db] + [fit_level(x, sr, target_db)[1] for x, sr in takes])
    SHORTFALL[name] = target_db - level
    _remove_extra_variants("sfx", name, len(paths))
    for i, (x, sr) in enumerate(takes):
        y = fit_level(x, sr, level)[0]
        a, b = int(sr * 0.0005), int(min(sr * 0.005, len(y) / 4))
        y[:a] *= np.linspace(0, 1, a)[:, None]
        y[len(y) - b:] *= np.linspace(1, 0, b)[:, None]
        out = name if i == 0 else "%s_%d" % (name, i + 1)
        changed = _write_ogg(os.path.join(ROOT, "sfx", out + ".ogg"), (y[:, 0] if y.shape[1] == 1 else y).astype(np.float32), sr)
        note = "(%.1f dB por debajo del sintetizado: tope de pico)" % SHORTFALL[name] if i == 0 and SHORTFALL[name] > 0.05 else ""
        print("  ", "sfx", out, "%.2f s, %d Hz" % (len(y) / sr, sr), "" if changed else "(igual)", note)


def write_gains():
    """Escribe audio/volumen_grabaciones.gd: cuánto más bajo que su sintetizado quedó cada grabación por el tope
    de pico. El juego se lo suma al tocarla (sin pasar de 0 dB), así suena tan fuerte como el sintetizado."""
    lines = ["## Generado por tools/audio/generar_sonidos.py (Fase 12, Paso 4, revisión 3): no se edita a mano.",
             "## Cuánto más bajo que su sintetizado quedó cada grabación real por el tope de pico (dB). autoload/audio.gd",
             "## se lo suma al tocarla, sin pasar de 0 dB.", "", "const GAIN_DB := {"]
    for name in sorted(SHORTFALL):
        if SHORTFALL[name] > 0.05:
            lines.append('\t"%s": %.1f,' % (name, SHORTFALL[name]))
    lines.append("}")
    text = "\n".join(lines) + "\n"
    path = os.path.join(ROOT, "volumen_grabaciones.gd")
    old = open(path, encoding="utf-8").read() if os.path.exists(path) else ""
    if old != text:
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
    print("   audio/volumen_grabaciones.gd", "" if old != text else "(igual)")


def save_wide(folder, name, path, target_db, loop_seconds=0.0):
    """Música o ambiente real (revisión 2): se guarda con sus canales y su frecuencia (en mono a 22 050 Hz
    sonaba como radio vieja) y con el volumen igualado. Los ambientes se cierran en bucle; la música no
    (ya viene hecha para repetirse)."""
    x, sr = sf.read(path, always_2d=True)
    gain = 10 ** ((target_db - rms_db(x.mean(axis=1), sr)) / 20)
    peak = np.max(np.abs(x)) * gain
    if peak > 0.95:
        gain *= 0.95 / peak
    x = x * gain
    if loop_seconds > 0:
        k = int(sr * loop_seconds)
        head = x[:k].copy()
        x = x[k:].copy()
        x[-k:] = x[-k:] * np.cos(np.linspace(0, np.pi / 2, k))[:, None] + head * np.sin(np.linspace(0, np.pi / 2, k))[:, None]
    changed = _write_ogg(os.path.join(ROOT, folder, name + ".ogg"), x.astype(np.float32), sr)
    print("  ", folder, name, "%.1f s" % (len(x) / sr), "" if changed else "(igual)")


def replacements():
    """Sonidos reales que el equipo deja en assets/descargas/sonidos/ (ver docs/SONIDOS.md).
    Cada uno toma el lugar del sintetizado del mismo nombre, con el mismo volumen."""
    global _writing_real
    if not REPLACED:
        return
    print("Reemplazos con sonidos reales:")
    for (folder, base), files in REPLACED.items():
        if not os.path.exists(os.path.join(ROOT, folder, base + ".ogg")) and (folder, base) not in LEVELS:
            print("   (se ignora %s: el juego no tiene un sonido con ese nombre)" % files[0])
            continue
        target_db = LEVELS.get((folder, base))
        if target_db is None:
            target_db = rms_db(load_real(os.path.join(ROOT, folder, base + ".ogg")))
        files = sorted(files)[:4]
        _writing_real = True
        if folder == "sfx":
            # Revisión 3: como las grabaciones de Kenney (con su frecuencia, tomas parejas y limitador).
            save_real_takes(base, [os.path.join(REPLACEMENTS, f) for f in files], target_db)
        else:
            _remove_extra_variants(folder, base, len(files))
            for i, f in enumerate(files):
                name = base if i == 0 else "%s_%d" % (base, i + 1)
                save_wide(folder, name, os.path.join(REPLACEMENTS, f), target_db, 2.0 if folder == "ambience" else 0.0)
        _writing_real = False
    write_gains()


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
    save("sfx", "angry", lowpass(buzz, 1200), 0.3)  # Paso 4: sobresalía (-13 dB)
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
    save("sfx", "fine", lowpass(np.sign(sine(np.linspace(300, 180, n), 0.45)), 900) * env(n, 0.01, 0.3), 0.3)
    # Construir: colocar mueble
    n = int(SR * 0.18)
    save("sfx", "place", lowpass(noise(0.18), 500) * env(n, 0.002, 0.05) + sine(110, 0.18) * env(n, 0.002, 0.08), 0.7)


# ----------------------------- Ambientes ----------------------------------

def ambience():
    print("Ambientes:")
    length = 40.0  # revisión 1: 40 s para que no se note la vuelta (antes 20)
    n = int(SR * length)
    # Calle del barrio (Fase 12, Paso 4): 75 s para que no se note la vuelta (y las motos no pasen
    # siempre en el mismo segundo). Rumor de la ciudad, carros a lo lejos, pájaros y tres motos de verdad
    # (grabación de Kenney, CC0) que pasan por la calle.
    r = np.random.default_rng(2031)
    slen = 75.0
    sn = int(SR * slen)
    base = lowpass(rnoise(r, slen), 350) * 0.6
    cars = np.zeros(sn)
    for _ in range(17):
        dur = r.uniform(2.5, 4.0)
        k = int(SR * dur)
        car = lowpass(rnoise(r, dur), 500) * np.sin(np.linspace(0, np.pi, k)) ** 2
        car += sine(np.linspace(90, 70, k), dur) * np.sin(np.linspace(0, np.pi, k)) ** 2 * 0.3
        cars += at(car, r.uniform(0, slen - dur), slen)
    birds = np.zeros(sn)
    for _ in range(22):
        k = int(SR * 0.12)
        chirp = sine(np.linspace(3000, 4200, k), 0.12) * env(k, 0.005, 0.04)
        birds += at(chirp * 0.25, r.uniform(0, slen - 1), slen)
    street = base + cars * 0.8 + birds
    engine = kenney_file("racing/sonidos/engine-motorcycle.ogg")
    if engine:
        motor = load_real(engine)
        bed = np.sqrt(np.mean(street ** 2))
        for start in (8.0, 31.0, 57.5):
            m = moto_pass(motor, r)
            middle = m[len(m) // 2 - SR:len(m) // 2 + SR]
            street += at(m / (np.sqrt(np.mean(middle ** 2)) + 1e-12) * bed * 2.8, start, slen)  # +9 dB al pasar
    save_level("ambience", "street", street, -26.0, loop_seconds=2.0)
    # Plaza de mercado: murmullo de gente (ruido con forma de voces)
    chatter = np.zeros(n)
    for _ in range(110):
        dur = rng.uniform(0.6, 1.8)
        k = int(SR * dur)
        # Voces de hombres, mujeres y niños, unas cerca y otras lejos (más apagadas).
        f0 = rng.choice([rng.uniform(110, 150), rng.uniform(180, 260), rng.uniform(260, 340)])
        near = rng.uniform(0.35, 1.0)
        syll = 0.5 + 0.5 * np.sin(2 * np.pi * rng.uniform(3, 6) * t(dur))
        voice = bandpass(noise(dur), f0 * 2, f0 * (4 + 5 * near)) * syll * np.sin(np.linspace(0, np.pi, k)) * near
        chatter += at(voice, rng.uniform(0, length - dur), length)
    save_level("ambience", "market", chatter + lowpass(noise(length), 300) * 0.4, -26.0, loop_seconds=2.0)
    # Puerto de Noruega: olas y gaviotas
    swell = 0.55 + 0.45 * np.sin(2 * np.pi * t(length) / 5.0)
    waves = lowpass(noise(length), 450) * swell
    gulls = np.zeros(n)
    for _ in range(8):
        k = int(SR * 0.35)
        call = sine(np.linspace(1800, 1100, k), 0.35) * env(k, 0.02, 0.15) + sine(np.linspace(3600, 2200, k), 0.35) * env(k, 0.02, 0.1) * 0.3
        start = rng.uniform(0, length - 3)
        gulls += at(call * 0.5, start, length) + at(call * 0.4, start + 0.45, length)
    save_level("ambience", "harbor", waves + gulls, -26.0, loop_seconds=2.0)
    # Pescadería: zumbido de las neveras y ambiente de local. Revisión 3: el zumbido da vueltas exactas en el
    # bucle (38 s: 2280 a 60 Hz), así que no se mezcla el final con el principio (al mezclarlo subía 3 dB en
    # cada vuelta); solo el rumor del local se empalma.
    loop = length - 2.0
    hum = sine(60, loop) * 0.4 + sine(120, loop) * 0.25 + sine(180, loop) * 0.1
    room = loop_crossfade(lowpass(noise(length), 250) * 0.5, 2.0)
    save_level("ambience", "shop", hum + room, -25.5, seamless=True)  # Paso 4: antes 6 dB por encima de los otros


# ----------------------------- Música -------------------------------------

## Lo que siguen sonando las últimas notas después del final de la pieza (se suma al comienzo).
MUSIC_TAIL = 4.0


def save_music(name, x, peak, loop_total):
    """Música en bucle exacto (Fase 12, Paso 4, revisión 1): el archivo dura justo sus compases y lo que
    suenan las últimas notas después del final se suma al comienzo, como cuando la pieza se repite. Antes
    se cortaba un trozo del comienzo para empalmar y el último compás quedaba corto: el pulso tropezaba."""
    n = int(round(SR * loop_total))
    x = np.asarray(x, dtype=float)
    tail = x[n:]
    x = x[:n].copy()
    x[:len(tail)] += tail[:n]
    save("music", name, x, peak, fin=0.0, fout=0.0)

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
    out = np.zeros(int(SR * (total + MUSIC_TAIL)))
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
            out += at(g * (0.35 if e % 2 else 0.22), t0 + e * beat / 2, total + MUSIC_TAIL)
        # Bajo: tumbao (1, 2+, 3)
        for pos, off in ((0, 0), (1.5, 7), (2, 0), (3.5, 7)):
            dur = beat * 0.9
            k = int(SR * dur)
            f = note_freq(root - 12 + off)
            b = (sine(f, dur) + 0.3 * sine(2 * f, dur)) * env(k, 0.005, 0.35)
            out += at(b * 0.55, t0 + pos * beat, total + MUSIC_TAIL)
        # Guitarra: acordes a contratiempo
        for pos in (0.5, 1.5, 2.5, 3.5):
            for i, m in enumerate(chord):
                p = pluck(note_freq(m + 12), beat * 0.45, 0.993)
                out += at(p * 0.16, t0 + pos * beat + i * 0.008, total + MUSIC_TAIL)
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
            out += at(accordion(note_freq(m), dur) * 0.14, t0 + pos * beat, total + MUSIC_TAIL)
    save_music("cumbia", out, 0.6, total)


def nordic():
    """Música tranquila para Noruega: colchón de cuerdas y notas pulsadas (68 bpm)."""
    bpm = 68
    beat = 60 / bpm
    bars = 12
    total = bars * 4 * beat
    out = np.zeros(int(SR * (total + MUSIC_TAIL)))
    chords = [(50, 57, 62, 65), (46, 53, 58, 62), (48, 55, 60, 64), (45, 52, 57, 61)]  # Dm Bb C A
    for bar in range(bars):
        chord = chords[bar % 4]
        t0 = bar * 4 * beat
        dur = 4 * beat
        k = int(SR * dur)
        shape = np.sin(np.linspace(0, np.pi, k)) ** 0.7
        pad = sum(sine(note_freq(m) * (1 + 0.002 * np.sin(2 * np.pi * 0.3 * t(dur))), dur) for m in chord) * shape
        out += at(lowpass(pad, 1200) * 0.18, t0, total + MUSIC_TAIL)
        for i, pos in enumerate((0, 1, 2, 3)):
            m = chord[(i + bar) % 4] + 12
            out += at(pluck(note_freq(m), beat * 1.5, 0.997) * 0.22, t0 + pos * beat, total + MUSIC_TAIL)
    save_music("nordic", out, 0.55, total)


# ------------------------ Variaciones (Fase 12, Paso 4) ------------------------

JITTER = (0.0, 0.6, -0.6, 0.3, -0.3)


def rnoise(r, seconds):
    return r.uniform(-1, 1, int(SR * seconds))


def variants(name, make, count, peak):
    """Guarda `name` (la primera) y name_2, name_3... Cada una con su azar y sus números un poco movidos.
    Las demás tomas se igualan al volumen de la primera (revisión 2: igualadas por el pico, una toma
    podía sonar 4 dB más fuerte que otra)."""
    first_db = None
    for i in range(count):
        r = np.random.default_rng(sum(map(ord, name)) * 101 + i * 7919)
        out = make(r, JITTER[i % len(JITTER)])
        if i == 0:
            save("sfx", name, out, peak)
            first_db = LEVELS.get(("sfx", name))
        else:
            save_level("sfx", "%s_%d" % (name, i + 1), out, first_db)


def sfx_variants():
    print("Variaciones de los efectos que se repiten:")

    def chop(r, j):
        # Revisión 1: cada toma con otro cuerpo (más grave o más seca) y en una el cuchillo rebota.
        n = int(SR * 0.18)
        hit = highpass(rnoise(r, 0.18), 2500 * (1 + 0.3 * j)) * env(n, 0.0005, 0.008 * (1 + 0.5 * j)) \
            + sine(185 * (1 + 0.25 * j), 0.18) * env(n, 0.001, 0.045 * (1 + 0.4 * j)) \
            + lowpass(rnoise(r, 0.18), 600 * (1 + 0.4 * j)) * env(n, 0.001, 0.03 * (1 + 0.3 * j)) * 0.8
        if j > 0.5:
            hit = hit + at(hit[:int(SR * 0.05)] * 0.35, 0.05, 0.18)
        return hit
    variants("chop", chop, 4, 0.8)

    def scale(r, j):
        d = 0.32 * (1 + 0.1 * j)
        n = int(SR * d)
        strokes = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 16 * (1 + 0.2 * j) * t(d)))
        # Revisión 3: cada toma con otro timbre (antes cambiaba sobre todo el ritmo).
        return bandpass(rnoise(r, d), 3000 * (1 + 0.35 * j), 9000 * (1 - 0.2 * j)) * strokes * env(n, 0.01, 0.25)
    variants("scale", scale, 5, 0.5)  # Fase 21: 5 tomas (con 3, una sonaba 7 veces por minuto)

    def gut(r, j):
        n = int(SR * 0.24)
        k = 1 + 0.3 * j
        wet = lowpass(rnoise(r, 0.24), 700 * (1 + 0.5 * j)) * env(n, 0.01, 0.08 * (1 + 0.4 * j)) \
            + sine(np.linspace(320 * k, 120 * k, n), 0.24) * env(n, 0.005, 0.06) * 0.5
        if j > 0:
            # Burbujas: dos "gluc" cortos.
            for when, f in ((0.08, 520), (0.14, 380)):
                m = int(SR * 0.05)
                wet = wet + at(sine(np.linspace(f, f * 0.6, m), 0.05) * env(m, 0.002, 0.02) * 0.4, when, 0.24)
        return wet
    variants("gut", gut, 5, 0.6)  # Fase 21: 5 tomas (con 3, una sonaba hasta 10 veces por minuto en la finca)

    def pack(r, j):
        n = int(SR * 0.4)
        crackle = np.where(r.random(n) > 0.985 + 0.005 * j, r.uniform(-1, 1, n), 0.0)
        return bandpass(crackle * 3 + rnoise(r, 0.4) * 0.15, 1500 * (1 + 0.15 * j), 7000) * np.sin(np.linspace(0, np.pi, n))
    variants("pack", pack, 3, 0.9)  # Paso 4: se perdía (-25 dB)

    def scrub(r, j):
        n = int(SR * 0.3)
        return bandpass(rnoise(r, 0.3), 1200 * (1 + 0.4 * j), 5000 * (1 + 0.25 * j)) \
            * (0.6 + 0.4 * np.sin(2 * np.pi * 9 * (1 + 0.2 * j) * t(0.3))) * np.sin(np.linspace(0, np.pi, n))
    variants("scrub", scrub, 3, 0.45)

    def slap(r, j):
        n = int(SR * 0.16)
        wet = lowpass(rnoise(r, 0.16), 1400 * (1 + 0.4 * j)) * env(n, 0.001, 0.035 * (1 + 0.5 * j)) \
            + sine(95 * (1 + 0.25 * j), 0.16) * env(n, 0.001, 0.06 * (1 + 0.3 * j))
        if j < 0:
            # Una toma más mojada: un chasquido de agua después del golpe.
            k = int(SR * 0.08)
            wet = wet + at(bandpass(rnoise(r, 0.08), 1500, 5000) * env(k, 0.002, 0.03) * 0.5, 0.03, 0.16)
        return wet
    variants("slap", slap, 3, 0.7)

    def grab(r, j):
        d = 0.12 * (1 + 0.4 * j)
        n = int(SR * d)
        return lowpass(rnoise(r, d), 900 * (1 + 0.6 * j)) * env(n, 0.002, 0.04 * (1 + 0.5 * j)) \
            + sine(140 * (1 + 0.3 * j), d) * env(n, 0.002, 0.05) * 0.6
    variants("grab", grab, 3, 0.6)

    def click(r, j):
        n = int(SR * 0.06)
        # La primera toma es la base del tono que sube (tabla y minijuego); las otras, para los botones.
        body = sine(1300 * (1 + 0.1 * j), 0.06) * env(n, 0.001, 0.015 * (1 + 0.6 * j))
        if j < 0:
            body = body + sine(2600 * (1 + 0.1 * j), 0.06) * env(n, 0.001, 0.006) * 0.4
        return body + rnoise(r, 0.06) * env(n, 0.0005, 0.003 * (1 + j)) * 0.3
    variants("click", click, 3, 0.5)

    def coins(r, j):
        n = int(SR * 0.05)
        coin = lambda f: sine(f, 0.05) * env(n, 0.001, 0.02) + sine(f * 1.52, 0.05) * env(n, 0.001, 0.01) * 0.5
        base = 3300 * (1 + 0.08 * j)
        gaps = np.cumsum(r.uniform(0.06, 0.11, 3))
        return at(coin(base), 0, 0.4) + at(coin(base * 1.06) * 0.8, gaps[0], 0.4) + at(coin(base * 0.97) * 0.6, gaps[1], 0.4)
    variants("coins", coins, 3, 0.5)

    def ice(r, j):
        total = 0.5
        out = np.zeros(int(SR * total))
        for _ in range(int(14 * (1 + 0.2 * j))):
            k = int(SR * 0.08)
            c = bandpass(rnoise(r, 0.08), 2000 * (1 + 0.4 * j), 6000 * (1 + 0.2 * j)) * env(k, 0.0005, 0.01)
            out += at(c * r.uniform(0.3, 1.0), r.uniform(0, 0.42), total)
        return out
    variants("ice", ice, 3, 0.6)

    def place(r, j):
        n = int(SR * 0.18)
        return lowpass(rnoise(r, 0.18), 500 * (1 + 0.2 * j)) * env(n, 0.002, 0.05) + sine(110 * (1 + 0.15 * j), 0.18) * env(n, 0.002, 0.08)
    if "place" not in KENNEY_ACTIVE:
        variants("place", place, 2, 0.5)  # sin las grabaciones de Kenney

    def hammer(r, j):
        n = int(SR * 0.22)
        hit = sine(420 * (1 + 0.25 * j), 0.22) * env(n, 0.0005, 0.03 * (1 + 0.5 * j)) \
            + highpass(rnoise(r, 0.22), 1500 * (1 + 0.3 * j)) * env(n, 0.0005, 0.01)
        if j < 0:
            # Una toma sobre madera: más grave y con cuerpo.
            hit = hit + lowpass(rnoise(r, 0.22), 400) * env(n, 0.001, 0.05) * 0.8
        return hit
    variants("hammer", hammer, 3, 0.7)

    def happy(r, j):
        # Revisión 1: tres "gracias" distintos (tercera, cuarta y quinta, con otro timbre).
        n = int(SR * 0.2)
        ratio = {0.0: 1.26, 0.6: 1.335, -0.6: 1.5, 0.3: 1.26}[j]
        base = 1047 * (1 + 0.04 * j)
        note = lambda f: sine(f, 0.2) * env(n, 0.004, 0.08 * (1 + 0.3 * j)) + sine(f * 2, 0.2) * env(n, 0.004, 0.04) * (0.3 + 0.3 * abs(j))
        return at(note(base), 0, 0.42) + at(note(base * ratio), 0.11 + 0.03 * j, 0.42)
    variants("happy", happy, 3, 0.5)

    def register(r, j):
        total = 0.75
        k = 1 + 0.03 * j
        bell = mix(*[sine(f * k, 0.7) * env(int(SR * 0.7), 0.002, d) * a
                     for f, d, a in ((2093, 0.35, 1.0), (2794, 0.25, 0.6), (3520, 0.18, 0.4), (4186, 0.12, 0.3))])
        drawer = bandpass(rnoise(r, 0.12), 800, 3000) * env(int(SR * 0.12), 0.01, 0.05) * 0.5
        return at(drawer, 0.0, total) + at(bell * 0.8, 0.07, total) + at(bell, 0.16 + 0.02 * j, total)
    variants("register", register, 2, 0.7)


# ------------------------ Ambientes nuevos (Fase 12, Paso 4) ------------------------

def ambience_more():
    print("Ambientes nuevos:")
    length = 40.0  # revisión 1: 40 s (antes 20)
    n = int(SR * length)
    r = np.random.default_rng(2027)
    # Lluvia: siseo, gotas finas por montones y goterones sobre el toldo.
    hiss = bandpass(rnoise(r, length), 800, 6000) * 0.45
    drops = np.where(r.random(n) > 0.996, r.uniform(-1, 1, n), 0.0)
    drops = bandpass(drops, 2000, 8000) * 2.5
    tarp = np.zeros(n)
    for _ in range(52):
        k = int(SR * 0.09)
        thump = lowpass(rnoise(r, 0.09), 400) * env(k, 0.001, 0.03) + sine(210 * r.uniform(0.8, 1.2), 0.09) * env(k, 0.001, 0.025) * 0.4
        tarp += at(thump * r.uniform(0.3, 0.8), r.uniform(0, length - 1), length)
    save_level("ambience", "rain", hiss + drops + tarp, -26.0, loop_seconds=2.0)
    # Fondo real de pájaros e insectos (Kenney, CC0) para Floridablanca y Girón: un trozo distinto
    # para cada una. Sin la grabación, un rumor sintetizado como antes.
    outdoor = kenney_file("city/sonidos/ambience.ogg")
    # Revisión 3: vueltas de 60 s (antes 30: la campana sonaba dos veces por vuelta, unas 43 veces al día).
    # La grabación (63 s) se cierra en bucle y cada zona la empieza en otro punto.
    plen = 60.0
    pn = int(SR * plen)
    circle = loop_crossfade(load_real(outdoor), 3.0) if outdoor else None

    def outdoor_bed(offset, fallback):
        if circle is None:
            return fallback
        return np.resize(np.roll(circle, -int(SR * offset)), pn)

    # Ciudad (Floridablanca): más carros, un bus y pitos de vez en cuando, encima del fondo real.
    base = lowpass(rnoise(r, plen), 380) * 0.7
    cars = np.zeros(pn)
    for _ in range(30):
        dur = r.uniform(2.0, 3.5)
        k = int(SR * dur)
        car = lowpass(rnoise(r, dur), 550) * np.sin(np.linspace(0, np.pi, k)) ** 2
        car += sine(np.linspace(95, 70, k), dur) * np.sin(np.linspace(0, np.pi, k)) ** 2 * 0.3
        cars += at(car, r.uniform(0, plen - dur), plen)
    horns = np.zeros(pn)
    for _ in range(6):
        dur = r.uniform(0.18, 0.35)
        k = int(SR * dur)
        f = r.uniform(380, 460)
        horn = lowpass(np.sign(sine(f, dur)) + 0.6 * np.sign(sine(f * 1.26, dur)), 1500) * env(k, 0.01, dur)
        horns += at(horn * 0.25, r.uniform(0, plen - dur), plen)
    traffic = base + cars + horns
    bed = outdoor_bed(0.0, np.zeros(pn))
    bed = bed / (np.sqrt(np.mean(bed ** 2)) + 1e-12) * np.sqrt(np.mean(traffic ** 2)) * 0.8 if outdoor else bed
    save_level("ambience", "city", traffic + bed, -25.5, loop_seconds=2.0)
    # Plaza colonial (Girón): más calmada, pájaros y la campana de la iglesia a lo lejos.
    base = lowpass(rnoise(r, plen), 300) * 0.45
    birds = np.zeros(pn)
    for _ in range(20 if outdoor else 40):
        k = int(SR * 0.12)
        f0 = r.uniform(2600, 3600)
        chirp = sine(np.linspace(f0, f0 * 1.35, k), 0.12) * env(k, 0.005, 0.04)
        birds += at(chirp * 0.3, r.uniform(0, plen - 1), plen)
    k = int(SR * 3.0)
    bell = (sine(440, 3.0) + 0.5 * sine(440 * 2.76, 3.0) + 0.25 * sine(440 * 5.4, 3.0)) * env(k, 0.003, 1.1)
    bells = at(bell * 0.25, r.uniform(4.0, plen - 8.0), plen)  # una vez por vuelta
    calm = base + birds + lowpass(bells, 2500)
    bed = outdoor_bed(31.0, np.zeros(pn))  # otro punto de la grabación
    bed = bed / (np.sqrt(np.mean(bed ** 2)) + 1e-12) * np.sqrt(np.mean(calm ** 2)) if outdoor else bed
    save_level("ambience", "colonial", calm + bed, -27.0, loop_seconds=2.0)


# ------------------------ Música nueva (Fase 12, Paso 4) ------------------------

def cumbia_track(name, bpm, chords, scale, seed, bars=16, brass=False, tambora=False):
    """Una cumbia con otra progresión, otro tempo y otra melodía (para que no canse)."""
    beat = 60 / bpm
    total = bars * 4 * beat
    out = np.zeros(int(SR * (total + MUSIC_TAIL)))
    r = np.random.default_rng(seed)
    for bar in range(bars):
        chord = chords[(bar // 2) % len(chords)]
        root = chord[0]
        t0 = bar * 4 * beat
        for e in range(8):
            dur = beat / 2 * 0.9
            k = int(SR * dur)
            g = highpass(rnoise(r, dur), 3500) * env(k, 0.003, 0.05 if e % 2 else 0.09)
            out += at(g * (0.35 if e % 2 else 0.22), t0 + e * beat / 2, total + MUSIC_TAIL)
        if tambora:
            for pos in (1, 3):
                k = int(SR * 0.25)
                drum = sine(np.linspace(110, 60, k), 0.25) * env(k, 0.002, 0.12)
                out += at(drum * 0.5, t0 + pos * beat, total + MUSIC_TAIL)
        for pos, off in ((0, 0), (1.5, 7), (2, 0), (3.5, 7)):
            dur = beat * 0.9
            k = int(SR * dur)
            f = note_freq(root - 12 + off)
            b = (sine(f, dur) + 0.3 * sine(2 * f, dur)) * env(k, 0.005, 0.35)
            out += at(b * 0.55, t0 + pos * beat, total + MUSIC_TAIL)
        for pos in (0.5, 1.5, 2.5, 3.5):
            for i, m in enumerate(chord):
                p = pluck(note_freq(m + 12), beat * 0.45, 0.993)
                out += at(p * 0.16, t0 + pos * beat + i * 0.008, total + MUSIC_TAIL)
    for bar in range(4, bars):
        t0 = bar * 4 * beat
        positions = [0, 1, 1.5, 2.5, 3] if bar % 2 == 0 else [0, 0.5, 1.5, 2, 3]
        for j, pos in enumerate(positions):
            dur = beat * (0.9 if j < len(positions) - 1 else 0.95)
            m = scale[r.integers(0, len(scale))]
            if bar % 4 == 3 and j == len(positions) - 1:
                m = scale[0]
            lead = accordion(note_freq(m), dur) * 0.14
            if brass:
                # "Metales" de la Feria: la melodía con su octava, más brillante.
                lead = lead + highpass(accordion(note_freq(m + 12), dur), 600) * 0.07
            out += at(lead, t0 + pos * beat, total + MUSIC_TAIL)
    save_music(name, out, 0.6, total)


def guitar_track(name, bpm, chords, bars, arpeggio=True, bass=True, seed=1, peak=0.55):
    """Guitarra tranquila (arpegios o rasgueo suave) con bajo: Semana Santa y el resumen del día."""
    beat = 60 / bpm
    total = bars * 4 * beat
    out = np.zeros(int(SR * (total + MUSIC_TAIL)))
    r = np.random.default_rng(seed)
    for bar in range(bars):
        chord = chords[bar % len(chords)]
        t0 = bar * 4 * beat
        if arpeggio:
            pattern = [0, 1, 2, 3, 2, 1, 2, 3]
            for e, idx in enumerate(pattern):
                m = chord[idx % len(chord)] + 12
                out += at(pluck(note_freq(m), beat * 1.2, 0.996) * 0.2, t0 + e * beat / 2, total + MUSIC_TAIL)
        else:
            for pos in (0, 1.5, 2, 3):
                for i, m in enumerate(chord):
                    out += at(pluck(note_freq(m + 12), beat * 0.9, 0.995) * 0.13, t0 + pos * beat + i * 0.012, total + MUSIC_TAIL)
        if bass:
            for pos in (0, 2):
                dur = beat * 1.8
                k = int(SR * dur)
                f = note_freq(chord[0] - 12)
                out += at((sine(f, dur) + 0.25 * sine(2 * f, dur)) * env(k, 0.01, 0.6) * 0.4, t0 + pos * beat, total + MUSIC_TAIL)
        dur = 4 * beat
        k = int(SR * dur)
        shape = np.sin(np.linspace(0, np.pi, k)) ** 0.8
        pad = sum(sine(note_freq(m), dur) for m in chord) * shape
        out += at(lowpass(pad, 900) * 0.06, t0, total + MUSIC_TAIL)
    save_music(name, out, peak, total)


def music_more():
    print("Música nueva:")
    # Otra cumbia para que los días no suenen iguales (Re menor, 100 bpm).
    cumbia_track("cumbia_b", 100, [(50, 53, 57), (48, 52, 55), (46, 50, 53), (45, 49, 52)],
                 [62, 65, 67, 69, 72, 74], 100)
    # Feria de Bucaramanga: más rápida, con tambora y "metales".
    cumbia_track("feria", 112, [(48, 52, 55), (43, 47, 50), (45, 48, 52), (41, 45, 48)],
                 [72, 74, 76, 79, 81, 84], 112, brass=True, tambora=True)
    # Semana Santa: guitarra lenta en Mi menor.
    guitar_track("semana_santa", 66, [(52, 55, 59, 64), (45, 52, 57, 60), (47, 54, 59, 63), (52, 55, 59, 64)], 12, True, True, 66)
    # Música por zona (revisión 1): la plaza de mercado, más movida y con tambora (Sol mayor, 104 bpm);
    cumbia_track("plaza", 104, [(43, 47, 50), (48, 52, 55), (50, 54, 57), (43, 47, 50)],
                 [67, 69, 71, 74, 76, 79], 104, tambora=True)
    # Floridablanca, la ciudad: con "metales" (La menor, 98 bpm);
    cumbia_track("ciudad", 98, [(45, 48, 52), (41, 45, 48), (43, 47, 50), (40, 44, 47)],
                 [69, 72, 74, 76, 79, 81], 98, brass=True)
    # Girón, el pueblo colonial: guitarra en arpegios, alegre (Re mayor, 96 bpm).
    guitar_track("colonial", 96, [(50, 54, 57, 62), (43, 47, 50, 55), (45, 49, 52, 57), (50, 54, 57, 62)], 12, True, True, 96)
    # Resumen del día: tranquila, en Do mayor.
    guitar_track("resumen", 84, [(48, 52, 55, 60), (45, 48, 52, 57), (41, 45, 48, 53), (43, 47, 50, 55)], 8, False, True, 84, 0.5)
    # Otra nórdica (La menor, un poco más movida).
    beat = 60 / 74
    bars = 12
    total = bars * 4 * beat
    out = np.zeros(int(SR * (total + MUSIC_TAIL)))
    chords = [(45, 52, 57, 60), (41, 48, 53, 57), (48, 55, 60, 64), (43, 50, 55, 59)]
    for bar in range(bars):
        chord = chords[bar % 4]
        t0 = bar * 4 * beat
        dur = 4 * beat
        k = int(SR * dur)
        shape = np.sin(np.linspace(0, np.pi, k)) ** 0.7
        pad = sum(sine(note_freq(m) * (1 + 0.002 * np.sin(2 * np.pi * 0.3 * t(dur))), dur) for m in chord) * shape
        out += at(lowpass(pad, 1200) * 0.16, t0, total + MUSIC_TAIL)
        for i, pos in enumerate((0, 0.5, 1, 2, 2.5, 3)):
            m = chord[(i + bar) % 4] + 24 if i % 2 else chord[(i + bar) % 4] + 12
            out += at(pluck(note_freq(m), beat * 1.2, 0.997) * 0.18, t0 + pos * beat, total + MUSIC_TAIL)
    save_music("nordic_b", out, 0.55, total)
    # Al final, para no mover el azar de las piezas de antes (Fase 21).
    music_seasons_b()


def music_seasons_b():
    """Segunda pieza de cada temporada (Fase 21, P-33): en la Feria y en Semana Santa sonaba una sola todo el día."""
    # Feria, la otra: en Fa mayor, 116 bpm, con tambora y "metales".
    cumbia_track("feria_b", 116, [(41, 45, 48), (46, 50, 53), (48, 52, 55), (41, 45, 48)],
                 [65, 67, 69, 72, 74, 77], 116, brass=True, tambora=True)
    # Semana Santa, la otra: guitarra rasgueada despacio en La menor.
    guitar_track("semana_santa_b", 60, [(45, 52, 57, 60), (41, 48, 53, 57), (43, 50, 55, 59), (40, 47, 52, 56)], 12,
                 False, True, 60)


def step_tone():
    """El tono que sube con cada paso en la tabla y con cada acierto del minijuego (revisión 3 del Paso 4):
    una nota pura de 1300 Hz y 60 ms. El clic de los botones (Kenney) casi no tiene tono y no se oía subir."""
    r = np.random.default_rng(1300)
    n = int(SR * 0.06)
    save("sfx", "step", sine(1300, 0.06) * env(n, 0.001, 0.015) + rnoise(r, 0.06) * env(n, 0.0005, 0.003) * 0.3, 0.5)
    # Fase 21: dos tomas más con la misma nota y otro timbre (con la octava; más corta y con su quinta), para que el
    # tono siga subiendo con cada paso y no suene el mismo archivo 12 veces por minuto en una estación de la finca.
    first_db = LEVELS.get(("sfx", "step"))
    save_level("sfx", "step_2", (sine(1300, 0.06) + 0.35 * sine(2600, 0.06)) * env(n, 0.001, 0.018)
               + rnoise(r, 0.06) * env(n, 0.0005, 0.002) * 0.2, first_db)
    save_level("sfx", "step_3", (sine(1300, 0.06) + 0.25 * sine(1950, 0.06)) * env(n, 0.001, 0.012)
               + rnoise(r, 0.06) * env(n, 0.0005, 0.004) * 0.35, first_db)


if __name__ == "__main__":
    _skip.update(REDONE)
    sfx()
    _skip.clear()
    sfx_variants()
    ambience()
    ambience_more()
    cumbia()
    nordic()
    music_more()
    step_tone()
    kenney()
    replacements()
    print("Listo.")
