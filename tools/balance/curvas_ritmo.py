"""Curvas del ritmo de la partida (Fase 12, Paso 5): antes y después de ajustar el balance.

Lee los datos que escribe el robot de la partida completa (tests/bot_campaign.tscn) junto a su informe
(docs/balance/ritmo_antes.json y ritmo_despues.json) y dibuja en docs/balance/:
- dinero.png: el dinero a lo largo de las horas de juego;
- novedades.png: cada novedad (misión, herramienta, zona, evento, temporada...) en el tiempo, con los
  tramos de más de 45 minutos sin nada nuevo marcados (con la cuenta estricta, ver strict_times);
y escribe en la pantalla una tabla con lo principal de cada corrida (para docs/balance/RITMO.md), con el
después repetido con otras semillas si están (ritmo_despues_semilla7.json, ritmo_despues_semilla3.json).

Dos cuentas: la de todas las novedades y la estricta (solo cosas nuevas o compras: sin las metas de contar
del Paso 5, sin logros ni temporadas que vuelven, y el lugar nuevo al llegar). Lo que pasa en el mismo
minuto (comprar la casa suma la misión, un logro y la cama) cuenta como un solo momento.

Uso (desde la carpeta del proyecto):
    pip install matplotlib
    python3 tools/balance/curvas_ritmo.py
"""
import json
import os

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = os.path.join(os.path.dirname(__file__), "..", "..", "docs", "balance")
RUNS = [("Antes", "ritmo_antes.json", "#257de0"), ("Después", "ritmo_despues.json", "#f47230")]
# El después con otras semillas: solo van a la tabla (las curvas comparan el antes y el después con la misma).
EXTRA_RUNS = [("Después (semilla 7)", "ritmo_despues_semilla7.json"), ("Después (semilla 3)", "ritmo_despues_semilla3.json")]
TEXT = "#1f1f1f"
MUTED = "#6b6b6b"
GRID = "#e6e6e6"
GAP_MINUTES = 45.0
# Misiones que solo cuentan algo que se hace todos los días (las del Paso 5): la cuenta estricta no las toma
# como novedad. El robot juega en español, así que son los títulos en español.
COUNTING_MISSIONS = ["Clientela fija", "Cara conocida", "Buena atención", "Domicilios a toda hora", "Clientela grande",
                     "Pescadería con historia", "Conocido en toda la ciudad"]


def load(name):
    path = os.path.join(ROOT, name)
    if not os.path.exists(path):
        return None
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def style(ax):
    ax.set_facecolor("white")
    for side in ("top", "right"):
        ax.spines[side].set_visible(False)
    for side in ("left", "bottom"):
        ax.spines[side].set_color(GRID)
    ax.tick_params(colors=MUTED, labelsize=9)
    ax.grid(axis="y", color=GRID, linewidth=0.8)
    ax.set_axisbelow(True)


def is_new(novelty, seen):
    """Si la novedad cuenta en la cuenta estricta (y anota las temporadas ya vistas en seen)."""
    text = novelty["text"]
    if text.startswith("Logro:") or any(text == "Misión: " + m for m in COUNTING_MISSIONS):
        return False
    if text.startswith("Temporada:"):
        if text in seen:
            return False
        seen.add(text)
    return True


def strict_times(data):
    """Horas en que pasa algo de verdad nuevo. El robot anota el lugar nuevo al terminar ese día: aquí cuenta
    al llegar."""
    start = {}
    prev = 0.0
    for row in data["days"]:
        start[row["day"]] = prev
        prev = row["seconds"]
    seen = set()
    times = []
    for n in data["novelties"]:
        if not is_new(n, seen):
            continue
        seconds = n["seconds"]
        if n["text"].startswith("Lugar nuevo") and n["day"] in start:
            seconds = start[n["day"]] + 1.0
        times.append(seconds / 3600.0)
    return sorted(times)


def moments(times):
    """Junta lo que pasa en el mismo minuto en un solo momento."""
    out = []
    for t in sorted(times):
        if not out or (t - out[-1]) * 60.0 > 1.0:
            out.append(t)
    return out


def gaps_of(times, total):
    return [(b - a) * 60.0 for a, b in zip([0.0] + times, times + [total])]


def money_chart(runs):
    fig, ax = plt.subplots(figsize=(9, 4.2), dpi=120)
    style(ax)
    for label, data, color in runs:
        hours = [d["seconds"] / 3600.0 for d in data["days"]]
        money = [d["money"] for d in data["days"]]
        ax.plot(hours, money, color=color, linewidth=2, label=label, solid_capstyle="round")
        ax.annotate("%s: $%.0f" % (label, money[-1]), (hours[-1], money[-1]), xytext=(6, 0), textcoords="offset points",
                    color=TEXT, fontsize=9, va="center")
    ax.set_xlabel("Horas de juego", color=MUTED, fontsize=9)
    ax.set_ylabel("Dinero al final del día ($)", color=MUTED, fontsize=9)
    ax.set_title("Dinero a lo largo de la partida", color=TEXT, fontsize=12, loc="left", pad=12)
    ax.legend(frameon=False, fontsize=9, loc="upper left", labelcolor=TEXT)
    fig.tight_layout()
    fig.savefig(os.path.join(ROOT, "dinero.png"), facecolor="white")
    plt.close(fig)


def novelty_chart(runs):
    fig, ax = plt.subplots(figsize=(9, 2.2 + 0.9 * len(runs)), dpi=120)
    style(ax)
    ax.grid(axis="y", visible=False)
    ax.grid(axis="x", color=GRID, linewidth=0.8)
    end = 0.0
    for row, (label, data, color) in enumerate(reversed(runs)):
        total = data["days"][-1]["seconds"] / 3600.0 if data["days"] else 0.0
        end = max(end, total)
        # Tramos de más de 45 minutos sin nada nuevo, con la cuenta estricta (gris, con su duración).
        last = 0.0
        for t in strict_times(data) + [total]:
            if (t - last) * 60.0 > GAP_MINUTES:
                ax.barh(row, t - last, left=last, height=0.5, color="#d9d9d9", edgecolor="white", linewidth=2)
                ax.text((last + t) / 2, row + 0.36, "%.0f min" % ((t - last) * 60.0), ha="center", va="bottom", fontsize=7.5, color=MUTED)
            last = t
        # Punto lleno: algo nuevo. Punto hueco: una meta de contar, un logro o una temporada que vuelve.
        new = strict_times(data)
        seen = set()
        other = [n["seconds"] / 3600.0 for n in data["novelties"] if not is_new(n, seen)]
        ax.scatter(other, [row] * len(other), s=22, color="white", edgecolors=color, linewidths=1.4, zorder=3)
        ax.scatter(new, [row] * len(new), s=22, color=color, edgecolors="white", linewidths=1.2, zorder=4)
        ax.text(-0.02, row, label, transform=ax.get_yaxis_transform(), ha="right", va="center", fontsize=10, color=TEXT)
    ax.set_yticks([])
    ax.set_ylim(-0.7, len(runs) - 0.2)
    ax.set_xlim(0, end * 1.01)
    ax.set_xlabel("Horas de juego (punto lleno: algo nuevo; hueco: una meta de contar, un logro o una temporada que vuelve;\n"
                  "en gris, más de 45 min sin nada nuevo)", color=MUTED, fontsize=9)
    ax.set_title("Novedades a lo largo de la partida", color=TEXT, fontsize=12, loc="left", pad=12)
    fig.tight_layout()
    fig.savefig(os.path.join(ROOT, "novedades.png"), facecolor="white")
    plt.close(fig)


## Novedades que marcan las etapas (la primera vez que aparecen).
STAGES = [("Permiso de la plaza", "Zona nueva: Plaza de mercado"), ("Compra del local", "Misión: Su propio local"),
          ("Pescadería abierta", "Pescadería abierta"), ("Casa propia", "Misión: Hogar, dulce hogar"),
          ("Noruega", "Zona nueva: Noruega")]


def clock(hours):
    return "%d:%02d" % (int(hours), int(round((hours - int(hours)) * 60)) % 60)


def summary(runs):
    """Tabla en markdown con lo principal de cada corrida (para docs/balance/RITMO.md)."""
    rows = {}
    for label, data, _ in runs:
        times = sorted(n["seconds"] / 3600.0 for n in data["novelties"])
        total = data["days"][-1]["seconds"] / 3600.0
        gaps = gaps_of(times, total)
        gaps_sorted = sorted(g for g in gaps if g > 0.5)
        strict = strict_times(data)
        strict_gaps = gaps_of(strict, total)
        stage = {}
        for name, text in STAGES:
            hit = next((n for n in data["novelties"] if n["text"].startswith(text)), None)
            stage[name] = clock(hit["seconds"] / 3600.0) + " (día %d)" % hit["day"] if hit else "—"
        money = [d["money"] for d in data["days"]]
        short = sum(1 for m in money if m < 20.0)
        rows[label] = {
            "Días jugados": "%d" % len(data["days"]),
            "Horas de juego": clock(total),
            "Novedades": "%d" % len(times),
            "Momentos con novedad (uno cada)": "%d (%.0f min)" % (len(moments(times)), total * 60.0 / max(len(moments(times)), 1)),
            "La mitad de las veces, en menos de": "%.0f min" % gaps_sorted[len(gaps_sorted) // 2] if gaps_sorted else "—",
            "Tramo más largo sin novedad": "%.0f min" % max(gaps),
            "Tramos de más de 45 min": "%d (%s)" % (sum(1 for g in gaps if g > GAP_MINUTES),
                                               ", ".join("%.0f" % g for g in gaps if g > GAP_MINUTES) or "ninguno"),
            "Solo lo nuevo: momentos (uno cada)": "%d (%.0f min)" % (len(moments(strict)), total * 60.0 / max(len(moments(strict)), 1)),
            "Solo lo nuevo: tramo más largo": "%.0f min" % max(strict_gaps),
            "Solo lo nuevo: tramos de más de 45 min": "%d (%s)" % (
                sum(1 for g in strict_gaps if g > GAP_MINUTES),
                ", ".join("%.0f" % g for g in strict_gaps if g > GAP_MINUTES) or "ninguno"),
            "Días con menos de $20 al cerrar": "%d" % short,
            "Plata más alta guardada": "$%.0f" % max(money),
        }
        for name, _ in STAGES:
            rows[label][name] = stage[name]
    labels = [label for label, _, _ in runs]
    lines = ["| | " + " | ".join(labels) + " |", "|---|" + "---|" * len(labels)]
    for key in rows[labels[0]]:
        lines.append("| %s | %s |" % (key, " | ".join(rows[l][key] for l in labels)))
    return "\n".join(lines)


def main():
    runs = [(label, data, color) for label, name, color in RUNS if (data := load(name))]
    if not runs:
        print("No hay datos: corra antes el robot (ver docs/balance/RITMO.md).")
        return
    money_chart(runs)
    novelty_chart(runs)
    extra = [(label, data, None) for label, name in EXTRA_RUNS if (data := load(name))]
    print(summary(runs + extra))
    print("Listo: docs/balance/dinero.png y docs/balance/novedades.png")


if __name__ == "__main__":
    main()
