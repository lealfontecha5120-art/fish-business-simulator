#!/usr/bin/env bash
# Graba las tomas del tráiler con el modo Movie Maker de Godot (--write-movie) y arma el tráiler en español y en
# inglés (guion y detalles en docs/TRAILER.md). Las tomas con interfaz (jugando) se graban en los dos idiomas; las de
# cine, una vez. Todo queda en builds/trailer/ (no se sube; otra carpeta con TRAILER_OUT=<carpeta>): las tomas (.avi y
# su registro), cuadros de cada una a 1920×1080 (cuadros/) y los dos tráileres con su tira de cuadros. Al final copia
# los tráileres a marketing/paquete_steam/trailer/.
# Uso: tools/marketing/grabar_trailer.sh [toma ...]   (sin tomas: graba todas; después siempre monta; con
# TOMAS_IDIOMAS=es|en, las tomas con interfaz solo en ese idioma)
# Sin pantalla (un servidor) usa xvfb-run si está instalado.
set -euo pipefail
cd "$(dirname "$0")/../.."
OUT=${TRAILER_OUT:-builds/trailer}
mkdir -p "$OUT/tomas/es" "$OUT/tomas/en" "$OUT/cuadros"
OUT=$(cd "$OUT" && pwd)
# Que Godot no importe los cuadros (si no, entraban al paquete del juego exportado: de 5,8 a 29 MB).
mkdir -p builds && touch builds/.gdignore
CINE=(barrio plaza renovacion reformado feria noruega muelle aurora)
JUEGO=(tabla venta construir pescaderia banda lineas exportadora)
# Las de cine con letreros que cambian con el idioma (la llegada a la finca: "La planta", "La exportadora"; Fase 28,
# P-83) también se graban en los dos idiomas.
CINE_IDIOMAS=(noruega)
TAKES=("$@")
# Con TOMAS_IDIOMAS=en (o es) las tomas con interfaz se graban solo en ese idioma (para repetir una).
IDIOMAS=${TOMAS_IDIOMAS:-es en}
if [ ${#TAKES[@]} -eq 0 ]; then
  TAKES=("${CINE[@]}" "${JUEGO[@]}")
fi
RUN=(godot)
if [ -z "${DISPLAY:-}" ] && command -v xvfb-run >/dev/null; then
  RUN=(xvfb-run -a -s "-screen 0 1920x1080x24" godot)
fi
# El Movie Maker graba al tamaño de la ventana del proyecto (1600×900, window_width_override): override.cfg lo deja
# en 1920×1080 solo mientras se graba, con el MJPEG a buena calidad (el montaje vuelve a comprimir).
if [ -e override.cfg ]; then
  echo "Ya hay un override.cfg en el proyecto: no se graba para no pisarlo" >&2
  exit 1
fi
cat > override.cfg <<'EOF'
[display]

window/size/window_width_override=0
window/size/window_height_override=0

[editor]

movie_writer/mjpeg_quality=0.95
EOF
trap 'rm -f override.cfg' EXIT
record() {  # record <toma> <idioma> <archivo.avi>
  local data
  data=$(mktemp -d)
  echo "Toma: $1 ($2)"
  XDG_DATA_HOME="$data" captura_idioma="$2" "${RUN[@]}" --path . --write-movie "$3" --fixed-fps 30 \
    --resolution 1920x1080 res://tools/marketing/trailer_tomas.tscn -- "$1" cuadros "$OUT/cuadros" \
    > "${3%.avi}.log" 2>&1
  rm -rf "${data:?}"
}
for t in "${TAKES[@]}"; do
  if [[ " ${JUEGO[*]} ${CINE_IDIOMAS[*]} " == *" $t "* ]]; then
    if [[ " $IDIOMAS " == *" es "* ]]; then
      record "$t" es "$OUT/tomas/es/$t.avi"
      mv -f "$OUT/cuadros/${t}_"*.png "$OUT/tomas/es/" 2>/dev/null || true
    fi
    [[ " $IDIOMAS " == *" en "* ]] && record "$t" en "$OUT/tomas/en/$t.avi"
  else
    record "$t" es "$OUT/tomas/$t.avi"
  fi
done
rm -f override.cfg
python3 tools/marketing/montar_trailer.py "$OUT/tomas" "$OUT/trailer_es.mp4" es
python3 tools/marketing/montar_trailer.py "$OUT/tomas" "$OUT/trailer_en.mp4" en
mkdir -p marketing/paquete_steam/trailer
cp "$OUT/trailer_es.mp4" "$OUT/trailer_en.mp4" marketing/paquete_steam/trailer/
