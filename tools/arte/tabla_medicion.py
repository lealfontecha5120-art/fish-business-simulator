#!/usr/bin/env python3
"""Arma las tablas de la medición (tools/arte/medir.sh) en Markdown (Fase 12, bloque G).

Uso:
  tools/arte/tabla_medicion.py medicion.txt                 # tablas de una medición
  tools/arte/tabla_medicion.py antes.txt despues.txt        # antes → después, con la diferencia

Lee las líneas "RENDIMIENTO ..." (tests/benchmark.tscn) y "CARGA ..." (tests/medir_carga.tscn).
"""
import re
import sys

NUM = r"([\d.]+)"


def _f(pattern, text, default=None, cast=float):
    m = re.search(pattern, text)
    return cast(m.group(1)) if m else default


def parse(path):
    bench, load_win, load_cpu = {}, {}, {}
    for line in open(path, encoding="utf-8"):
        line = line.strip()
        if line.startswith("RENDIMIENTO "):
            m = re.match(r"RENDIMIENTO (.+?) \((\w+), (\w+),", line)
            if not m:
                continue
            key = (m.group(1), m.group(3), m.group(2))  # escena, renderizador, calidad
            bench[key] = {
                "draw": _f(r"llamadas de dibujo " + NUM, line, cast=int),
                "shadow": _f(r"de sombras " + NUM, line, cast=int),
                "objects": _f(r"· objetos " + NUM, line, cast=int),
                "tris": _f(r"triángulos " + NUM, line, cast=int),
                "fps": _f(r"FPS " + NUM, line),
                "nodes": _f(r"· nodos " + NUM, line, cast=int),
                "vram": _f(r"memoria de video " + NUM, line),
                "engine_objects": _f(r"objetos del motor " + NUM, line, cast=int),
                "draw_compiles": _f(r"compilaciones al dibujar " + NUM, line, cast=int),
            }
        elif line.startswith("CARGA "):
            m = re.match(r"CARGA (\S+)( sin dibujo)? \(", line)
            if not m:
                continue
            place = m.group(1)
            if m.group(2):
                load_cpu[place] = {
                    "load": _f(r"carga " + NUM + " s", line),
                    "frozen": _f(r"congelado más largo " + NUM, line),
                    "avg": _f(r"CPU " + NUM + " ms por cuadro", line),
                    "p99": _f(r"1 % más lento " + NUM, line),
                    "max": _f(r"máx " + NUM + r"\)", line),
                    "slow": _f(r"60 s:.*?cuadros de más de 50 ms " + NUM, line, cast=int),
                    "entry_slow": _f(r"al entrar:.*?cuadros de más de 50 ms " + NUM, line, cast=int),
                    "nodes": _f(r"nodos " + NUM, line, cast=int),
                    "objects": _f(r"objetos " + NUM, line, cast=int),
                }
            else:
                def comp(section):
                    s = re.search(section + r" \(al dibujar (\d+), al preparar la escena (\d+), al cargar mallas (\d+), de la interfaz (\d+)\)", line)
                    return tuple(int(x) for x in s.groups()) if s else None
                load_win[place] = {
                    "load": _f(r"carga " + NUM + " s", line),
                    "frozen": _f(r"congelado más largo " + NUM, line),
                    "at_load": comp("compilaciones al cargar"),
                    "entry": comp("al entrar"),
                    "window": comp("en los 60 s"),
                    "vram": _f(r"memoria de video " + NUM, line),
                    "tex": _f(r"texturas " + NUM, line),
                    "nodes": _f(r"nodos " + NUM, line, cast=int),
                    "objects": _f(r"objetos " + NUM, line, cast=int),
                }
    return bench, load_win, load_cpu


def fmt(v, nd=0):
    if v is None:
        return "—"
    if isinstance(v, float) and nd > 0:
        return f"{v:.{nd}f}".replace(".", ",")
    return f"{int(round(v)):,}".replace(",", ".") if isinstance(v, (int, float)) else str(v)


def delta(a, b, nd=0, pct=False):
    if a is None or b is None:
        return fmt(b, nd)
    text = f"{fmt(a, nd)} → **{fmt(b, nd)}**"
    if pct and a:
        text += f" ({(b - a) / a * 100:+.0f} %)".replace(".", ",")
    return text


def comp_text(c):
    if c is None:
        return "—"
    return f"{c[0]} / {c[1]}"


def tables(paths):
    data = [parse(p) for p in paths]
    two = len(data) == 2
    out = []
    bench_keys = list(data[-1][0].keys())
    out.append("| Escena | Renderizador | Calidad | Llamadas de dibujo (sombras) | Objetos | Triángulos | Memoria de video (MB) | Objetos del motor | FPS en el servidor |")
    out.append("|---|---|---|---|---|---|---|---|---|")
    for key in bench_keys:
        b = data[-1][0][key]
        a = data[0][0].get(key) if two else None
        r = "Forward+" if key[1] == "forward_plus" else "OpenGL"
        if two and a:
            draw = f"{a['draw']} ({a['shadow']}) → **{b['draw']}** ({b['shadow']}) ({(b['draw'] - a['draw']) / a['draw'] * 100:+.0f} %)".replace(".", ",")
            row = [key[0], r, key[2], draw, delta(a["objects"], b["objects"]), delta(a["tris"], b["tris"]),
                   delta(a["vram"], b["vram"], pct=True), delta(a["engine_objects"], b["engine_objects"]), delta(a["fps"], b["fps"], 1)]
        else:
            row = [key[0], r, key[2], f"{b['draw']} ({b['shadow']})", fmt(b["objects"]), fmt(b["tris"]), fmt(b["vram"]),
                   fmt(b["engine_objects"]), fmt(b["fps"], 1)]
        out.append("| " + " | ".join(str(x) for x in row) + " |")
    out.append("")
    out.append("Carga y tirones (con ventana, en el servidor; compilaciones \"al dibujar / al preparar la escena\": las de al dibujar son los tirones de la primera vez):")
    out.append("")
    out.append("| Lugar | Carga (s) | Congelado más largo (ms) | Compilaciones al cargar | Al entrar (2 s) | En 60 s de juego | Memoria de video (MB) | Nodos |")
    out.append("|---|---|---|---|---|---|---|---|")
    for place, b in data[-1][1].items():
        a = data[0][1].get(place) if two else None
        if two and a:
            row = [place, delta(a["load"], b["load"], 2), delta(a["frozen"], b["frozen"]),
                   f"{comp_text(a['at_load'])} → **{comp_text(b['at_load'])}**", f"{comp_text(a['entry'])} → **{comp_text(b['entry'])}**",
                   f"{comp_text(a['window'])} → **{comp_text(b['window'])}**", delta(a["vram"], b["vram"], pct=True), delta(a["nodes"], b["nodes"])]
        else:
            row = [place, fmt(b["load"], 2), fmt(b["frozen"]), comp_text(b["at_load"]), comp_text(b["entry"]),
                   comp_text(b["window"]), fmt(b["vram"]), fmt(b["nodes"])]
        out.append("| " + " | ".join(str(x) for x in row) + " |")
    out.append("")
    out.append("CPU del juego por cuadro, sin dibujar (`--headless`, 60 s a velocidad normal):")
    out.append("")
    out.append("| Lugar | Carga (s) | Congelado más largo (ms) | Promedio (ms) | 1 % más lento (ms) | Peor cuadro (ms) | Cuadros de más de 50 ms (al entrar / en 60 s) |")
    out.append("|---|---|---|---|---|---|---|")
    for place, b in data[-1][2].items():
        a = data[0][2].get(place) if two else None
        if two and a:
            row = [place, delta(a["load"], b["load"], 2), delta(a["frozen"], b["frozen"]), delta(a["avg"], b["avg"], 2, pct=True),
                   delta(a["p99"], b["p99"], 1), delta(a["max"], b["max"], 1),
                   f"{a['entry_slow']} / {a['slow']} → **{b['entry_slow']} / {b['slow']}**"]
        else:
            row = [place, fmt(b["load"], 2), fmt(b["frozen"]), fmt(b["avg"], 2), fmt(b["p99"], 1), fmt(b["max"], 1),
                   f"{b['entry_slow']} / {b['slow']}"]
        out.append("| " + " | ".join(str(x) for x in row) + " |")
    return "\n".join(out)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    print(tables(sys.argv[1:3]))
