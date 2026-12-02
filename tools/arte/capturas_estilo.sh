#!/usr/bin/env bash
# Capturas de estilo (fase de arte): todas las zonas e interiores en varias condiciones.
# Uso: tools/arte/capturas_estilo.sh <carpeta_salida> [lugares...]
# Necesita Xvfb (xvfb-run) si no hay pantalla. Con Vulkan (Forward+) si hay controlador;
# si no, Godot usa el respaldo OpenGL (Compatibility) y las capturas no muestran SSAO ni brillo.
set -u
OUT="${1:?carpeta de salida}"
shift || true
PLACES=("$@")
if [ ${#PLACES[@]} -eq 0 ]; then
	PLACES=(barrio plaza giron floridablanca noruega local pescaderia casa local_plaza)
fi
mkdir -p "$OUT"
cd "$(dirname "$0")/../.."
for place in "${PLACES[@]}"; do
	echo "== $place"
	timeout 1200 xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --resolution 1280x720 \
		res://tests/capture_estilo.tscn -- "$(realpath "$OUT")" "$place" 2>&1 | grep -P "^Captura|SCRIPT ERROR|^ERROR: (?!Condition \"status)"
done
