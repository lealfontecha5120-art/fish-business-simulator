#!/usr/bin/env bash
# Medición de rendimiento de la fase de arte (tests/benchmark.tscn), siempre igual:
# - la plaza con 30 personas en la escena "calle" (como la medición de la Fase 9, la del "380")
#   y en la escena "llena" (las 30 personas a la vista, el peor caso);
# - el barrio en la escena "calle" (Media y Baja, y en OpenGL);
# - en Forward+ (Vulkan) y en el respaldo OpenGL (Compatibility), con calidad Media y Baja.
# - (Fase 12, G0) cada línea dice también la CPU por cuadro (proceso + física), la memoria de video,
#   los objetos del motor y las compilaciones de sombreadores al dibujar;
# - (Fase 12, G0) la carga de cada zona e interior y sus primeros 60 s (tests/medir_carga.tscn): tiempo
#   de carga, cuadros de más de 50 ms de CPU y compilaciones de sombreadores (tirones en el PC).
# Uso: tools/arte/medir.sh [salida.txt] [dibujo|carga|todo]   (por defecto, todo)
# Las llamadas de dibujo, la CPU por cuadro de los monitores y las compilaciones no dependen del PC. Los
# FPS de un servidor sin tarjeta de video no sirven para el juego real: en el PC del jugador se miden
# con la Prueba de rendimiento (Opciones) o con F3.
OUT="${1:-/dev/stdout}"
WHAT="${2:-todo}"
cd "$(dirname "$0")/../.."
run() {
	timeout 900 xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --resolution 1280x720 --fixed-fps 60 "$@" 2>&1 | grep "^RENDIMIENTO"
}
carga() {
	timeout 1800 xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --resolution 1280x720 --fixed-fps 60 \
		res://tests/medir_carga.tscn -- "$@" 2>&1 | grep "^CARGA"
}
{
if [ "$WHAT" != "carga" ]; then
	run res://tests/benchmark.tscn -- plaza 30 medio calle
	run res://tests/benchmark.tscn -- plaza 30 bajo calle
	run res://tests/benchmark.tscn -- plaza 30 medio llena
	run res://tests/benchmark.tscn -- barrio 30 medio calle
	run res://tests/benchmark.tscn -- barrio 30 bajo calle
	run --rendering-driver opengl3 res://tests/benchmark.tscn -- plaza 30 medio calle
	run --rendering-driver opengl3 res://tests/benchmark.tscn -- plaza 30 bajo calle
	run --rendering-driver opengl3 res://tests/benchmark.tscn -- plaza 30 medio llena
	run --rendering-driver opengl3 res://tests/benchmark.tscn -- barrio 30 medio calle
fi
if [ "$WHAT" != "dibujo" ]; then
	for place in barrio plaza giron floridablanca noruega local pescaderia casa local_plaza; do
		carga "$place"
		# La CPU del juego sin el dibujo por software del servidor (60 s a velocidad normal).
		timeout 1800 godot --headless --path . --fixed-fps 60 res://tests/medir_carga.tscn -- "$place" 2>&1 | grep "^CARGA"
	done
fi
} > "$OUT"
