"""Pasa los colores del proyecto al más cercano de la paleta de arte (art/palette.tres).

Qué NO toca (y por qué, ver docs/arte/informe_colores.md):
- colores de juego: especies de pescado, frescura, tipos de cliente, empleados, estados
  (bien o alerta, sucio o limpio, encendido o apagado) y resaltados;
- luz, cielo, neblina y fondo (se ajustan en el Paso 4);
- la interfaz de ui/ (se rehace con el tema en el Paso 7);
- símbolos: la bandera de Colombia y los colores de las fiestas;
- tonos de piel y de pelo de las personas;
- el texto en 3D (sus colores salen de los tamaños de texto 3D).

Uso (desde la carpeta del proyecto):
    python3 tools/arte/paleta_colores.py            # solo cuenta (no cambia ni escribe nada)
    python3 tools/arte/paleta_colores.py --informe  # escribe el informe sin cambiar archivos
    python3 tools/arte/paleta_colores.py --aplicar  # cambia los archivos y escribe el informe
El informe de la Fase 11 (docs/arte/informe_colores.md) es el de la vez que se aplicó: no
volver a escribirlo, porque después de aplicar todos los colores ya están en la paleta.
"""
import math
import os
import re
import sys
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PALETTE_PATH = os.path.join(ROOT, "art", "palette.tres")
REPORT_PATH = os.path.join(ROOT, "docs", "arte", "informe_colores.md")
SWATCH_PATH = os.path.join(ROOT, "docs", "arte", "informe_colores.png")
SCAN_DIRS = ["world", "props", "data", "fish", "npc", "player", "ui", "autoload", "systems"]
NUM = r"-?\d+(?:\.\d+)?(?:e-?\d+)?"
COLOR_RE = re.compile(r"Color\(\s*(%s)\s*,\s*(%s)\s*,\s*(%s)\s*(?:,\s*(%s)\s*)?\)" % (NUM, NUM, NUM, NUM))
# Grupos de la paleta que pueden usar los objetos del mundo. Los de la interfaz se reservan:
# azul noche, azul panel y blanco hueso son de los paneles; verde bien y rojo alerta, de los estados.
WORLD_GROUPS = {"fachadas", "carpinteria", "suelos", "noruega"}
WORLD_ACCENTS = {"turquesa", "naranja_pez", "dorado_moneda"}
# Colores nórdicos que solo se usan en Noruega (mar y roca sirven en cualquier lugar).
NORDIC_ONLY = {"rojo_falu", "ocre_nordico", "blanco_nordico"}
BIG_CHANGE = 12.0  # distancia OKLab x100 a partir de la cual se marca como "cambio grande"
# Colores que no van al más cercano sino a otro de la paleta, y por qué.
OVERRIDES = {
    "#8C4C99": ("lila", "lonas moradas de la plaza: el más cercano es gris (roca) y la plaza perdería color"),
    "#2E3859": ("azul_anil", "pantalón azul de las personas: el más cercano es hierro, igual que el pantalón gris"),
}

# --- Reglas de lo que se deja igual -------------------------------------------------------

KEEP_FILES = {
    "fish/fish_item.gd": "juego: especies y frescura del pescado",
    "fish/fish_visual.gd": "juego: piel de cada especie; la carne y las vetas ya son de la paleta",
    "world/day_cycle.gd": "luz y cielo (Paso 4)",
    "world/money_popup.gd": "estado: dinero ganado",
    "world/stress_test.gd": "herramienta de prueba",
    "autoload/screen_fade.gd": "interfaz: fundido de pantalla",
    "props/light_switch.gd": "estado: luz encendida o apagada",
    "world/shop/shop_mess.gd": "estado: mancha por limpiar",
    "world/shop/shop_phone.gd": "resaltado: teléfono que se puede usar",
    "world/build/build_mode.gd": "estado: mueble que cabe o no cabe",
    "npc/customer.gd": "estado: paciencia y globo del cliente",
    "npc/thief.gd": "juego: el ladrón se reconoce por su ropa oscura",
    "npc/inspector.gd": "juego: el inspector se reconoce por su uniforme",
    "world/shop/shop_inspector_npc.gd": "juego: el inspector se reconoce por su uniforme",
    "world/shop/shop_assistant.gd": "juego: color del empleado",
    "world/shop/shop_cleaner.gd": "juego: color del empleado",
    "props/ice_block.tscn": "hielo: tiene material propio",
    "props/fish_placeholder.tscn": "juego: pescado de prueba",
    "props/greybox_block.gd": "valor por defecto (cada bloque tiene el suyo)",
    "world/renovation/reno_object.gd": "estado: suciedad por limpiar (valores por defecto)",
    "world/renovation/reno_paint_panel.gd": "estado: pintura a medias",
    "data/fish_species.gd": "juego: color de cada especie (valor por defecto)",
    "data/customer_type.gd": "juego: tipo de cliente (valor por defecto)",
    "data/employee_data.gd": "juego: color de cada empleado (valor por defecto)",
}
KEEP_DIRS = {
    "data/species/": "juego: color de cada especie",
    "data/customers/": "juego: tipo de cliente (ropa y sombrero)",
    "data/employees/": "juego: color de cada empleado",
    "data/seasons/": "símbolo: colores de la fiesta",
    "ui/": "interfaz: se rehace con el tema final en el Paso 7",
}
KEEP_PROPS = {
    "light_color": "luz (Paso 4)", "ambient_light_color": "luz (Paso 4)", "background_color": "fondo (Paso 4)",
    "sky_top_color": "cielo (Paso 4)", "sky_horizon_color": "cielo (Paso 4)", "ground_horizon_color": "cielo (Paso 4)",
    "ground_bottom_color": "cielo (Paso 4)", "fog_light_color": "neblina (Paso 4)", "emission": "brillo propio (Paso 4)",
    "modulate": "texto 3D: color de los tamaños de texto", "outline_modulate": "texto 3D: color de los tamaños de texto",
    "font_color": "texto 3D", "hat_color": "juego: tipo de cliente",
}
# Líneas de código con colores de juego o símbolos dentro de archivos que sí se cambian.
KEEP_CODE_LINES = [
    (re.compile(r"stripes|FLAG|bandera", re.I), "símbolo: bandera de Colombia"),
    (re.compile(r"STEP_COLORS|FishOrder\.Step\."), "juego: color de cada paso de la preparación"),
    (re.compile(r"SKIN_TONES|HAIR_COLORS|^\s*Color\(0\.(56|42), 0\.(39|29)"), "personas: tonos de piel y pelo"),
    (re.compile(r"0\.08, 0\.08, 0\.1\)"), "personas: ojos"),
    (re.compile(r"_label\.modulate|sign_label\.modulate|\.modulate ="), "texto 3D: color de los tamaños de texto"),
    (re.compile(r"courier_label"), "juego: color del domiciliario"),
    (re.compile(r"Color\(c\.r, c\.g, c\.b"), "estado: vista previa transparente"),
    (re.compile(r"mat\.albedo_color = Color\(1, 1, 1, 0\.35\)"), "estado: vista previa transparente"),
]


# --- Color -------------------------------------------------------------------------------

def srgb_to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def oklab(rgb):
    r, g, b = (srgb_to_linear(max(0.0, min(1.0, x))) for x in rgb)
    l_ = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b
    m_ = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b
    s_ = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b
    l_, m_, s_ = (math.copysign(abs(v) ** (1 / 3), v) for v in (l_, m_, s_))
    return (0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_,
            1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_,
            0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_)


def dist(a, b, light_weight=1.0):
    """Distancia OKLab x100. Con light_weight < 1 pesa más el tono que la luz."""
    la, lb = oklab(a), oklab(b)
    return math.sqrt((light_weight * (la[0] - lb[0])) ** 2 + (la[1] - lb[1]) ** 2 + (la[2] - lb[2]) ** 2) * 100.0


def hexc(rgb):
    return "#%02X%02X%02X" % tuple(int(round(max(0.0, min(1.0, x)) * 255)) for x in rgb)


def load_palette():
    text = open(PALETTE_PATH, encoding="utf-8").read()

    def strings(key):
        m = re.search(r'^%s = PackedStringArray\((.*)\)$' % key, text, re.M)
        return re.findall(r'"([^"]*)"', m.group(1))

    ids, names, groups = strings("ids"), strings("names"), strings("groups")
    nums = [float(x) for x in re.search(r"^colors = PackedColorArray\((.*)\)$", text, re.M).group(1).split(",")]
    colors = [tuple(nums[i * 4:i * 4 + 3]) for i in range(len(ids))]
    return [dict(id=i, name=n, group=g, rgb=c) for i, n, g, c in zip(ids, names, groups, colors)]


def is_facade(parent, name, size):
    """Bloque grande de un edificio de la calle: su color sale solo de las fachadas (o de Noruega)."""
    if size is None:
        return False
    big = size[1] >= 2.5 and max(size[0], size[2]) >= 2.5 and min(size[0], size[2]) >= 0.3
    # El local en venta del barrio no cuenta: su gris sucio dice que está abandonado.
    return big and parent == "Buildings"


def candidates(palette, rel, facade=False):
    norway = rel.endswith("noruega.tscn")
    if facade:
        # Fachadas con saturación de 25 a 55 % (docs/ESTILO.md 4.1); en Noruega, su propio grupo.
        group = "noruega" if norway else "fachadas"
        return [p for p in palette if p["group"] == group]
    out = []
    for p in palette:
        if p["group"] in WORLD_GROUPS or p["id"] in WORLD_ACCENTS:
            # Cada lugar usa su grupo: Noruega sin las fachadas colombianas y Colombia sin los
            # colores nórdicos.
            if norway and p["group"] == "fachadas":
                continue
            if not norway and p["id"] in NORDIC_ONLY:
                continue
            out.append(p)
    return out


def nearest(rgb, cands, light_weight=1.0):
    best = min(cands, key=lambda p: dist(rgb, p["rgb"], light_weight))
    return best, dist(rgb, best["rgb"])


# Pesa más el tono que la luz: así un amarillo claro no se vuelve verde limón ni un sofá azul
# apagado se vuelve gris.
LIGHT_WEIGHT = 0.5


# --- Recorrer los archivos ------------------------------------------------------------------

def scene_policy(rel, section, node_script, prop):
    """Devuelve None si el color se cambia, o el motivo por el que se deja igual."""
    if prop in KEEP_PROPS:
        return KEEP_PROPS[prop]
    if node_script.endswith("reno_object.gd") or node_script.endswith("reno_paint_panel.gd"):
        if prop in ("color", "particles_color"):
            return "estado: suciedad o daño por arreglar"
    if section.startswith("[sub_resource") and 'type="Environment"' in section:
        return "luz (Paso 4)"
    if "Sky" in section and section.startswith("[sub_resource"):
        return "cielo (Paso 4)"
    if "flag" in rel or "bandera" in rel:
        return "símbolo: bandera de Colombia"
    if "noruega.tscn" in rel and prop == "albedo_color" and "Water" in section:
        return "agua: tiene material propio"
    return None


def scan():
    palette = load_palette()
    items = []  # cada color encontrado
    for d in SCAN_DIRS:
        for base, _dirs, files in os.walk(os.path.join(ROOT, d)):
            for f in sorted(files):
                if not f.endswith((".gd", ".tscn", ".tres")):
                    continue
                path = os.path.join(base, f)
                rel = os.path.relpath(path, ROOT).replace(os.sep, "/")
                lines = open(path, encoding="utf-8").read().split("\n")
                file_keep = KEEP_FILES.get(rel) or next((v for k, v in KEEP_DIRS.items() if rel.startswith(k)), None)
                ext = {}
                section = ""
                node_script = ""
                node_size = None
                for n, line in enumerate(lines):
                    if f.endswith((".tscn", ".tres")):
                        m = re.match(r'\[ext_resource .*path="([^"]+)".* id="([^"]+)"', line)
                        if m:
                            ext[m.group(2)] = m.group(1)
                        if line.startswith("["):
                            section = line
                            node_script = ""
                            node_size = None
                            m = re.search(r'instance=ExtResource\("([^"]+)"\)', line)
                            if m:
                                node_script = ext.get(m.group(1), "")
                        m = re.match(r'script = ExtResource\("([^"]+)"\)', line)
                        if m:
                            node_script = ext.get(m.group(1), "")
                        m = re.match(r"size = Vector3\(([^)]*)\)", line)
                        if m:
                            node_size = [float(x) for x in m.group(1).split(",")]
                    prop_m = re.match(r"^([a-z_/0-9]+) = ", line)
                    prop = prop_m.group(1) if prop_m else ""
                    for cm in COLOR_RE.finditer(line):
                        rgb = tuple(float(cm.group(i)) for i in (1, 2, 3))
                        alpha = cm.group(4)
                        reason = file_keep
                        if reason is None and f.endswith((".tscn", ".tres")):
                            reason = scene_policy(rel, section, node_script, prop)
                        if reason is None and f.endswith(".gd"):
                            reason = next((why for rx, why in KEEP_CODE_LINES if rx.search(line)), None)
                        if reason is None and alpha is not None and float(alpha) < 0.999 and float(alpha) > 0.0:
                            reason = "transparente (vidrio, hielo o vista previa: material propio)"
                        if reason is None and alpha is not None and float(alpha) == 0.0:
                            reason = "sin color (valor vacío)"
                        item = dict(rel=rel, line=n, span=cm.span(), rgb=rgb, alpha=alpha, keep=reason, text=cm.group(0))
                        if reason is None:
                            nm = re.search(r'name="([^"]*)"', section)
                            pm = re.search(r'parent="([^"]*)"', section)
                            facade = f.endswith(".tscn") and is_facade(pm.group(1) if pm else "", nm.group(1) if nm else "", node_size)
                            item["facade"] = facade
                            best, d_ = nearest(rgb, candidates(palette, rel, facade), LIGHT_WEIGHT)
                            forced = OVERRIDES.get(hexc(rgb))
                            if forced:
                                best = next(p for p in palette if p["id"] == forced[0])
                                d_ = dist(rgb, best["rgb"])
                                item["override"] = forced[1]
                            item["new"] = best
                            item["dist"] = d_
                        items.append(item)
    return palette, items


def fmt(v):
    s = ("%.4f" % v).rstrip("0").rstrip(".")
    return s if s not in ("", "-0") else "0"


def apply(items):
    by_file = defaultdict(list)
    for it in items:
        if it["keep"] is None and hexc(it["rgb"]) != hexc(it["new"]["rgb"]):
            by_file[it["rel"]].append(it)
    for rel, its in by_file.items():
        path = os.path.join(ROOT, rel)
        lines = open(path, encoding="utf-8").read().split("\n")
        # De derecha a izquierda para que las posiciones sigan valiendo.
        for it in sorted(its, key=lambda x: (x["line"], x["span"][0]), reverse=True):
            line = lines[it["line"]]
            a, b = it["span"]
            r, g, bb = it["new"]["rgb"]
            args = [fmt(r), fmt(g), fmt(bb)] + ([fmt(float(it["alpha"]))] if it["alpha"] is not None else [])
            lines[it["line"]] = line[:a] + "Color(%s)" % ", ".join(args) + line[b:]
        open(path, "w", encoding="utf-8").write("\n".join(lines))
    return sum(len(v) for v in by_file.values()), len(by_file)


def report(palette, items, applied):
    changed = [it for it in items if it["keep"] is None]
    kept = [it for it in items if it["keep"] is not None]
    uniq = {hexc(it["rgb"]) for it in items}
    uniq_changed = defaultdict(list)
    for it in changed:
        uniq_changed[(hexc(it["rgb"]), it["new"]["id"])].append(it)
    out = ["# Informe de colores: paso a la paleta de arte", "",
           "Generado por `tools/arte/paleta_colores.py` (Fase 11, Paso 1). La paleta está en "
           "`art/palette.tres` (36 colores, ver `docs/ESTILO.md`, sección 4.1).", "",
           "## Resumen", "",
           "| | Cantidad |", "|---|---|",
           "| Colores escritos en escenas, datos y código | %d (%d distintos) |" % (len(items), len(uniq)),
           "| Pasaron al color más cercano de la paleta | %d (%d distintos → %d colores de la paleta) |" % (
               len(changed), len({hexc(it["rgb"]) for it in changed}), len({it["new"]["id"] for it in changed})),
           "| Se dejaron igual a propósito | %d (%d distintos) |" % (len(kept), len({hexc(it["rgb"]) for it in kept})),
           "", "Cómo se elige: el color de la paleta más parecido para el ojo (distancia en el espacio de color "
           "OKLab), pesando más el tono que la luz: así un amarillo claro no se vuelve verde limón ni un sofá "
           "azul apagado se vuelve gris. Las fachadas de los edificios solo usan el grupo de fachadas "
           "(saturación de 25 a 55 %), y en Noruega el grupo de Noruega. Los demás objetos usan la carpintería, "
           "los techos y suelos, tres acentos de la interfaz (turquesa, naranja pez y dorado moneda) y el grupo "
           "del lugar: las fachadas en Colombia y los colores nórdicos (rojo falu, ocre nórdico y blanco nórdico) "
           "solo en Noruega; mar y roca sirven en cualquier lugar. Verde bien y rojo alerta "
           "quedan solo para los estados. Las formas no cambian.", ""]
    if applied is not None:
        out += ["**Aplicado**: %d colores cambiados en %d archivos." % applied, ""]
    out += ["## Qué se dejó igual y por qué", "", "| Motivo | Colores | Archivos |", "|---|---|---|"]
    by_reason = defaultdict(list)
    for it in kept:
        by_reason[it["keep"]].append(it)
    for reason, its in sorted(by_reason.items(), key=lambda kv: -len(kv[1])):
        files = sorted({it["rel"] for it in its})
        shown = ", ".join("`%s`" % f for f in files[:4]) + (" y %d más" % (len(files) - 4) if len(files) > 4 else "")
        out.append("| %s | %d | %s |" % (reason, len(its), shown))
    big = sorted({(hexc(it["rgb"]), it["new"]["name"], hexc(it["new"]["rgb"]), round(it["dist"], 1))
                  for it in changed if it["dist"] >= BIG_CHANGE}, key=lambda x: -x[3])
    out += ["", "## Cambios grandes (para revisar en las capturas)", "",
            "Distancia de %d o más (el color se nota distinto)." % BIG_CHANGE, ""]
    if big:
        out += ["| Antes | Ahora | Distancia |", "|---|---|---|"]
        out += ["| `%s` | %s `%s` | %.1f |" % b for b in big]
    else:
        out.append("Ninguno.")
    forced = sorted({(hexc(it["rgb"]), it["new"]["name"], it["override"]) for it in changed if it.get("override")})
    if forced:
        out += ["", "## Cambios elegidos a mano", "", "| Antes | Ahora | Por qué |", "|---|---|---|"]
        out += ["| `%s` | %s | %s |" % f for f in forced]
    out += ["", "## Qué cambió a qué", "",
            "| Antes | Ahora (paleta) | Distancia | Veces | Dónde |", "|---|---|---|---|---|"]
    for (old, new_id), its in sorted(uniq_changed.items(), key=lambda kv: (kv[1][0]["new"]["group"], kv[0][1], -len(kv[1]))):
        p = its[0]["new"]
        files = sorted({it["rel"] for it in its})
        shown = ", ".join("`%s`" % f for f in files[:3]) + (" y %d más" % (len(files) - 3) if len(files) > 3 else "")
        out.append("| `%s` | %s `%s` | %.1f | %d | %s |" % (old, p["name"], hexc(p["rgb"]), its[0]["dist"], len(its), shown))
    out += ["", "## Uso de la paleta", "", "| Color de la paleta | Veces |", "|---|---|"]
    use = defaultdict(int)
    for it in changed:
        use[it["new"]["id"]] += 1
    for p in palette:
        out.append("| %s `%s` | %d |" % (p["name"], hexc(p["rgb"]), use.get(p["id"], 0)))
    os.makedirs(os.path.dirname(REPORT_PATH), exist_ok=True)
    open(REPORT_PATH, "w", encoding="utf-8").write("\n".join(out) + "\n")
    _swatches(uniq_changed)


def _swatches(uniq_changed):
    """Imagen con cada color de antes al lado de su color de la paleta."""
    try:
        from PIL import Image, ImageDraw
    except ImportError:
        return
    pairs = sorted(uniq_changed.items(), key=lambda kv: (kv[1][0]["new"]["group"], kv[0][1]))
    cols = 6
    cw, ch = 150, 46
    rows = (len(pairs) + cols - 1) // cols
    img = Image.new("RGB", (cols * cw + 20, rows * ch + 20), (245, 247, 250))
    d = ImageDraw.Draw(img)
    for i, ((old, _new), its) in enumerate(pairs):
        x = 10 + (i % cols) * cw
        y = 10 + (i // cols) * ch
        d.rectangle([x, y, x + 60, y + 36], fill=old)
        d.rectangle([x + 66, y, x + 126, y + 36], fill=hexc(its[0]["new"]["rgb"]))
        d.polygon([(x + 61, y + 14), (x + 65, y + 18), (x + 61, y + 22)], fill=(40, 40, 40))
    img.save(SWATCH_PATH)


def main():
    palette, items = scan()
    applied = apply(items) if "--aplicar" in sys.argv else None
    if applied is not None or "--informe" in sys.argv:
        report(palette, items, applied)
    changed = [it for it in items if it["keep"] is None]
    print("Colores: %d (%d distintos). Pasan a la paleta: %d. Se quedan: %d." % (
        len(items), len({hexc(it["rgb"]) for it in items}), len(changed), len(items) - len(changed)))
    if applied:
        print("Aplicado: %d cambios en %d archivos." % applied)
    if applied is not None or "--informe" in sys.argv:
        print("Informe: " + os.path.relpath(REPORT_PATH, ROOT))


if __name__ == "__main__":
    main()
