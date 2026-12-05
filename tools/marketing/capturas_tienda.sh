#!/usr/bin/env bash
# Las 10 capturas de la tienda (P-18), con la interfaz del juego, en español y en inglés, en el orden del reseñador
# (docs/beta/jurado/resenador_steam.md y la ronda 1 de la Fase 20, adaptado): marketing/paquete_steam/capturas/<idioma>/NN_nombre.png. Cada una
# es un cuadro de una toma de tools/marketing/trailer_tomas.gd ("foto <porcentaje> <archivo>"), a 1920×1080; el idioma
# de la interfaz sale de captura_idioma. Si un PNG pasa de 2,5 MB se guarda como JPG de alta calidad (Steam acepta los
# dos). Con --fixed-fps 30, como en el tráiler: cada cuadro es 1/30 s del juego aunque el computador vaya lento (Fase 28:
# sin eso, con el servidor cargado el arranque duraba minutos de juego y los clientes del local ya se habían ido).
# Uso: tools/marketing/capturas_tienda.sh [es|en ...] [-- NN_nombre ...]   (sin idiomas: los dos; sin nombres: las 10)
set -euo pipefail
cd "$(dirname "$0")/../.."
LANGS=()
ONLY=()
while [ $# -gt 0 ]; do
  if [ "$1" = "--" ]; then
    shift
    ONLY=("$@")
    break
  fi
  LANGS+=("$1")
  shift
done
[ ${#LANGS[@]} -eq 0 ] && LANGS=(es en)
# Ronda 2 del jurado: lo que más vende en las 4 primeras (Steam las muestra al pasar el ratón): la venta, la tabla,
# el segundo acto produciendo y el modo construir; el regateo con su oferta; el antes y el después juntos; la Feria y
# la pescadería de la plaza salen (la Feria tenía la carretilla sola; la pescadería repetía el local arreglado).
# Fase 28 (P-83): el regateo pasa a Girón, con el fondo del pueblo y la cara del cliente de cerca (la carretilla
# salía en tres de las diez); la plaza, por el pasillo; la planta, a lo largo de las líneas.
SHOTS=(
  "01_fila_y_venta venta 40"
  "02_tabla tabla 40"
  "04_planta_noruega foto_planta 0"
  "08_modo_construir construir 70"
  "10_regateo foto_giron 50"
  "06_local_antes foto_renovacion 0"
  "07_local_despues foto_reformado 0"
  "09_ocho_lineas lineas 60"
  "03_aurora_y_flota foto_aurora 0"
  "05_plaza foto_plaza 0"
)
RUN=(godot)
if [ -z "${DISPLAY:-}" ] && command -v xvfb-run >/dev/null; then
  RUN=(xvfb-run -a -s "-screen 0 1920x1080x24" godot)
fi
for lang in "${LANGS[@]}"; do
  DEST=marketing/paquete_steam/capturas/$lang
  mkdir -p "$DEST"
  for shot in "${SHOTS[@]}"; do
    read -r name take pct <<< "$shot"
    if [ ${#ONLY[@]} -gt 0 ] && [[ " ${ONLY[*]} " != *" $name "* ]]; then
      continue
    fi
    data=$(mktemp -d)
    echo "Captura: $lang/$name"
    XDG_DATA_HOME="$data" captura_idioma="$lang" "${RUN[@]}" --path . --resolution 1920x1080 \
      --fixed-fps 30 res://tools/marketing/trailer_tomas.tscn -- "$take" foto "$pct" "$PWD/$DEST/$name.png" > "$data/log.txt" 2>&1 \
      || { cat "$data/log.txt"; exit 1; }
    rm -rf "${data:?}"
    rm -f "$DEST/$name.jpg"
    if [ "$(stat -c %s "$DEST/$name.png")" -gt 2500000 ]; then
      python3 -c "from PIL import Image; Image.open('$DEST/$name.png').convert('RGB').save('$DEST/$name.jpg', quality=93, subsampling=0, optimize=True)"
      rm "$DEST/$name.png"
    fi
  done
done
