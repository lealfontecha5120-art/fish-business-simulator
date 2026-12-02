#!/usr/bin/env bash
# Medición de rendimiento de la fase de arte: la plaza llena (30 personas) y el barrio, en
# Forward+ (Vulkan) y en el respaldo OpenGL (Compatibility), con calidad media y baja.
# Uso: tools/arte/medir.sh [salida.txt]
# Las llamadas de dibujo no dependen del PC. Los FPS de un servidor sin tarjeta de video no
# sirven para el juego real: hay que medirlos con F3 en el PC del jugador.
OUT="${1:-/dev/stdout}"
cd "$(dirname "$0")/../.."
run() {
	timeout 900 xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --resolution 1280x720 "$@" 2>&1 | grep "^RENDIMIENTO"
}
{
	run res://tests/benchmark.tscn -- plaza 30 medio
	run res://tests/benchmark.tscn -- plaza 30 bajo
	run res://tests/benchmark.tscn -- barrio 30 medio
	run --rendering-driver opengl3 res://tests/benchmark.tscn -- plaza 30 medio
	run --rendering-driver opengl3 res://tests/benchmark.tscn -- plaza 30 bajo
} > "$OUT"
