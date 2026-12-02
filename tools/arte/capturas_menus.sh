#!/usr/bin/env bash
# Capturas de la interfaz (menús, HUD, resumen, construir) a 1280x720, para revisar letras y tamaños.
# Uso: tools/arte/capturas_menus.sh <carpeta_salida>
set -u
OUT="$(realpath -m "${1:?carpeta de salida}")"
mkdir -p "$OUT"
cd "$(dirname "$0")/../.."
cap() {
	timeout 900 xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --resolution 1280x720 "$@" 2>&1 \
		| grep -P "SCRIPT ERROR|^ERROR: (?!Condition \"status|[0-9]+ resources still)" | head -5
}
cap res://tests/capture_menus.tscn -- "$OUT"
cap res://tests/capture_screenshots.tscn -- "$OUT" barrio soleado
cap res://tests/capture_fase8.tscn -- "$OUT"
cap res://tests/capture_renovation.tscn -- "$OUT"
cap res://tests/capture_build.tscn -- "$OUT"
cap res://tests/capture_shop.tscn -- "$OUT"
ls "$OUT" | wc -l
