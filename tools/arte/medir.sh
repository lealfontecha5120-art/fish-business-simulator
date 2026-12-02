#!/usr/bin/env bash
# Medición de rendimiento de la fase de arte (tests/benchmark.tscn), siempre igual:
# - la plaza con 30 personas en la escena "calle" (como la medición de la Fase 9, la del "380")
#   y en la escena "llena" (las 30 personas a la vista, el peor caso);
# - el barrio en la escena "calle" (Media y Baja, y en OpenGL);
# - en Forward+ (Vulkan) y en el respaldo OpenGL (Compatibility), con calidad Media y Baja.
# Uso: tools/arte/medir.sh [salida.txt]
# Las llamadas de dibujo no dependen del PC. Los FPS de un servidor sin tarjeta de video no
# sirven para el juego real: hay que medirlos con F3 en el PC del jugador.
OUT="${1:-/dev/stdout}"
cd "$(dirname "$0")/../.."
run() {
	timeout 900 xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --resolution 1280x720 --fixed-fps 60 "$@" 2>&1 | grep "^RENDIMIENTO"
}
{
	run res://tests/benchmark.tscn -- plaza 30 medio calle
	run res://tests/benchmark.tscn -- plaza 30 bajo calle
	run res://tests/benchmark.tscn -- plaza 30 medio llena
	run res://tests/benchmark.tscn -- barrio 30 medio calle
	run res://tests/benchmark.tscn -- barrio 30 bajo calle
	run --rendering-driver opengl3 res://tests/benchmark.tscn -- plaza 30 medio calle
	run --rendering-driver opengl3 res://tests/benchmark.tscn -- plaza 30 bajo calle
	run --rendering-driver opengl3 res://tests/benchmark.tscn -- plaza 30 medio llena
	run --rendering-driver opengl3 res://tests/benchmark.tscn -- barrio 30 medio calle
} > "$OUT"
