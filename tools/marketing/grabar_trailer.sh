#!/usr/bin/env bash
# Graba las tomas del tráiler con el modo Movie Maker de Godot (--write-movie) y arma el borrador en
# español y en inglés (guion y detalles en docs/TRAILER.md). Todo queda en builds/trailer/ (no se sube): las
# tomas (.avi), tres cuadros de cada una a 1920×1080 (cuadros/, sirven de capturas) y los dos tráileres.
# Uso: tools/marketing/grabar_trailer.sh [toma ...]   (sin tomas: graba todas; después siempre monta)
# Sin pantalla (un servidor) usa xvfb-run si está instalado.
set -euo pipefail
cd "$(dirname "$0")/../.."
OUT=builds/trailer
mkdir -p "$OUT/tomas" "$OUT/cuadros"
# Que Godot no importe los cuadros (si no, entraban al paquete del juego exportado: de 5,8 a 29 MB).
touch builds/.gdignore
TAKES=("$@")
if [ ${#TAKES[@]} -eq 0 ]; then
  TAKES=(barrio mayorista tabla clientes plaza renovacion reformado pescaderia giron floridablanca noruega feria)
fi
RUN=(godot)
if [ -z "${DISPLAY:-}" ] && command -v xvfb-run >/dev/null; then
  RUN=(xvfb-run -a -s "-screen 0 1920x1080x24" godot)
fi
for t in "${TAKES[@]}"; do
  echo "Toma: $t"
  "${RUN[@]}" --path . --write-movie "$OUT/tomas/$t.avi" --fixed-fps 30 --resolution 1920x1080 \
    res://tools/marketing/trailer_tomas.tscn -- "$t" cuadros "$PWD/$OUT/cuadros" > "$OUT/tomas/$t.log" 2>&1
done
python3 tools/marketing/montar_trailer.py "$OUT/tomas" "$OUT/trailer_es.mp4" es
python3 tools/marketing/montar_trailer.py "$OUT/tomas" "$OUT/trailer_en.mp4" en
