#!/usr/bin/env python3
"""Resume los registros de sesión de una prueba con personas (Fase 26), sin internet.

Lee los archivos `sesion_*.txt` (la carpeta `registro` del juego, ver docs/PRUEBAS_JUGADORES.md, sección 5) que el
dueño deja en una carpeta por jugador, por ejemplo:

    docs/beta/personas/2027-04-10/ana/sesion_2027-04-10_15-02.txt
    docs/beta/personas/2027-04-10/luis/sesion_2027-04-10_16-10.txt

y escribe una tabla en Markdown con, por jugador: cuánto jugó, el minuto de la primera venta, los días que jugó y
cuánto duró cada uno, cada vez que se atascó (3 minutos o más con el mismo objetivo) y dónde, cuántas veces salió la
flecha dorada, las misiones y los logros, los reportes F8 y en qué momento cerró el juego. Al final, los atascos
que se repiten entre jugadores, ordenados por cuántos los tuvieron.

Uso: python3 tools/prueba_personas/resumir_sesiones.py <carpeta> [salida.md]
(sin salida, escribe <carpeta>/RESUMEN.md). Solo usa la biblioteca estándar de Python.
"""
import os
import re
import sys
from collections import defaultdict

TIME = r"(\d\d):(\d\d):(\d\d)"
LINE = re.compile(r"^" + TIME + r"\s+(.*)$")


def seconds(h, m, s):
    return int(h) * 3600 + int(m) * 60 + int(s)


def fmt_min(sec):
    return f"{sec / 60:.1f}".replace(".", ",")


def read_session(path):
    """Una sesión: lista de (segundos, texto)."""
    out = []
    with open(path, encoding="utf-8", errors="replace") as f:
        for raw in f:
            m = LINE.match(raw.rstrip("\n"))
            if m:
                out.append((seconds(m.group(1), m.group(2), m.group(3)), m.group(4)))
    return out


def summarize_player(files):
    info = {"played": 0, "first_sale": None, "days": [], "stuck": [], "arrows": 0, "goals": [], "reports": 0,
            "closing": "", "sessions": len(files), "crashed": 0}
    offset = 0
    for path in sorted(files):
        lines = read_session(path)
        if not lines:
            continue
        closed = False
        for sec, text in lines:
            t = offset + sec
            if text.startswith(("Misión cumplida:", "Logro:")):
                info["goals"].append((t, text.split(":", 1)[1].strip()))
                if info["first_sale"] is None and ("Primera venta" in text or "First sale" in text):
                    info["first_sale"] = t
            elif text.startswith("Termina el día"):
                m = re.search(r"Termina el día (\d+): duró (\d+) min (\d+) s", text)
                if m:
                    info["days"].append((int(m.group(1)), int(m.group(2)) * 60 + int(m.group(3))))
            elif text.startswith("Atascado:"):
                m = re.search(r"«(.*)»", text)
                info["stuck"].append((t, m.group(1) if m else text))
            elif text.startswith("Sale la flecha dorada"):
                info["arrows"] += 1
            elif text.startswith("F8:"):
                info["reports"] += 1
            elif text.startswith(("Cierra la ventana", "Sale del juego", "Sale al menú principal")):
                info["closing"] = text
                closed = True
        if not closed:
            info["crashed"] += 1
            info["closing"] = "Sin línea de cierre (¿se cerró solo?): última línea «%s»" % lines[-1][1]
        offset += lines[-1][0]
    info["played"] = offset
    return info


def collect(folder):
    """{jugador: [archivos]}: cada subcarpeta con sesiones es un jugador; las sesiones sueltas, uno cada una."""
    players = defaultdict(list)
    for root, _dirs, files in os.walk(folder):
        for name in files:
            if name.startswith("sesion_") and name.endswith(".txt"):
                rel = os.path.relpath(root, folder)
                key = rel if rel != "." else name[:-4]
                players[key].append(os.path.join(root, name))
    return players


def report(folder):
    players = collect(folder)
    out = ["# Resumen de la prueba con personas", "",
           "> Hecho con `tools/prueba_personas/resumir_sesiones.py` a partir de los registros de sesión (solo lo que el",
           "> juego anota; lo que dijeron los jugadores va en sus formularios). **Son personas de verdad**, no robots.", ""]
    if not players:
        out.append("No se encontraron archivos `sesion_*.txt` en `%s`." % folder)
        return "\n".join(out) + "\n"
    out += ["| Jugador | Sesiones | Jugó (min) | Primera venta (min) | Días | Atascos (≥ 3 min) | Flechas | Metas | F8 | Se cerró solo |",
            "|---|---|---|---|---|---|---|---|---|---|"]
    stuck_by_objective = defaultdict(set)
    details = []
    for player in sorted(players):
        i = summarize_player(players[player])
        first = fmt_min(i["first_sale"]) if i["first_sale"] is not None else "no vendió"
        out.append(f"| {player} | {i['sessions']} | {fmt_min(i['played'])} | {first} | {len(i['days'])} | "
                   f"{len(i['stuck'])} | {i['arrows']} | {len(i['goals'])} | {i['reports']} | {i['crashed']} |")
        for _t, obj in i["stuck"]:
            stuck_by_objective[obj].add(player)
        d = [f"### {player}", ""]
        if i["days"]:
            d.append("- Días: " + ", ".join(f"día {n} en {fmt_min(s)} min" for n, s in i["days"]) + ".")
        for t, obj in i["stuck"]:
            d.append(f"- Atascado a los {fmt_min(t)} min con «{obj}».")
        if i["goals"]:
            d.append("- Metas: " + ", ".join(f"{g} ({fmt_min(t)} min)" for t, g in i["goals"][:12])
                     + (" y %d más" % (len(i["goals"]) - 12) if len(i["goals"]) > 12 else "") + ".")
        d.append(f"- Cierre: {i['closing'] or '—'}")
        details += d + [""]
    out += ["", "## Dónde se atascan (más de un jugador primero)", ""]
    if stuck_by_objective:
        out += ["| Objetivo | Jugadores |", "|---|---|"]
        for obj, who in sorted(stuck_by_objective.items(), key=lambda kv: (-len(kv[1]), kv[0])):
            out.append(f"| {obj} | {len(who)} ({', '.join(sorted(who))}) |")
    else:
        out.append("Nadie se atascó 3 minutos o más con el mismo objetivo.")
    out += ["", "## Por jugador", ""] + details
    return "\n".join(out) + "\n"


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    folder = sys.argv[1]
    dest = sys.argv[2] if len(sys.argv) > 2 else os.path.join(folder, "RESUMEN.md")
    text = report(folder)
    with open(dest, "w", encoding="utf-8") as f:
        f.write(text)
    print(dest)
