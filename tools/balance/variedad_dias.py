"""Variedad de los días (Fase 12, Paso 6): ¿el día 20 se siente igual al día 5?

Lee los datos que escribe el robot de la partida completa (tests/bot_campaign.tscn) junto a su informe: cada día
anota lo que tuvo de distinto (eventos que pasaron, noticias del mercado, temporada, lluvia y los tipos de cliente
que hicieron la fila). Compara dos corridas (antes y después) y escribe una tabla en markdown.

Uso (desde la carpeta del proyecto):
    python3 tools/balance/variedad_dias.py docs/balance/variedad_antes.json docs/balance/variedad_despues.json
"""
import json
import sys

EVENTS = ("inspection", "thief", "tourist_bus", "influencer", "wedding", "rival")


def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)["days"]


def stats(days, first, last, shop_only=False):
    picked = [d for d in days if first <= d["day"] <= last and (not shop_only or d["place"].endswith("/shop"))]
    if not picked:
        return None
    sets = [set(d.get("variety", [])) for d in picked]
    events = [sum(1 for v in s if v in EVENTS) for s in sets]
    types = [sum(1 for v in s if v.startswith("cliente:")) for s in sets]
    special = [sum(1 for v in s if v.startswith("temporada:") or v in EVENTS) for s in sets]
    # Parecido entre un día y el siguiente (0: nada en común; 1: iguales), sin contar la lluvia.
    same = []
    for a, b in zip(sets, sets[1:]):
        a2, b2 = {v for v in a if v != "lluvia"}, {v for v in b if v != "lluvia"}
        if a2 or b2:
            same.append(len(a2 & b2) / len(a2 | b2))
    kinds = set().union(*sets)
    return {
        "Días": "%d" % len(picked),
        "Cosas distintas por día (promedio)": "%.1f" % (sum(len(s) for s in sets) / len(sets)),
        "Eventos por día (promedio)": "%.2f" % (sum(events) / len(events)),
        "Días con evento o temporada": "%d %%" % round(100 * sum(1 for x in special if x) / len(special)),
        "Tipos de cliente por día (promedio)": "%.1f" % (sum(types) / len(types)),
        "Parecido entre un día y el siguiente": "%.0f %%" % (100 * sum(same) / len(same)) if same else "—",
        "Clases de cosas en todo el tramo": "%d" % len(kinds),
    }


def table(title, before, after):
    lines = ["### " + title, "", "| | Antes | Después |", "|---|---|---|"]
    for key in before:
        lines.append("| %s | %s | %s |" % (key, before[key], after.get(key, "—")))
    return "\n".join(lines)


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        return
    before, after = load(sys.argv[1]), load(sys.argv[2])
    print(table("Días 5 a 20", stats(before, 5, 20), stats(after, 5, 20)))
    print()
    b, a = stats(before, 1, 999, shop_only=True), stats(after, 1, 999, shop_only=True)
    if b and a:
        print(table("Días en la pescadería", b, a))
    for label, days in (("Antes", before), ("Después", after)):
        for n in (5, 20):
            d = next((x for x in days if x["day"] == n), None)
            if d:
                print("\n%s, día %d (%s): %s" % (label, n, d["place"], ", ".join(sorted(d.get("variety", []))) or "nada"))


if __name__ == "__main__":
    main()
