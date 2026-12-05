#!/usr/bin/env bash
# Exporta el juego y la demo para Windows y los deja comprimidos en marketing/paquete_steam/builds/ (Fase 20, D-344),
# donde los busca steampipe/subir_a_steam.bat. Después corre la prueba de humo de cada uno.
# Necesita `godot` 4.7.2 en la ruta y las plantillas de exportación instaladas.
# Uso: tools/exportar/empaquetar.sh
set -u
cd "$(dirname "$0")/../.."
OUT="marketing/paquete_steam/builds"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$OUT"
godot --headless --path . --import > /dev/null 2>&1
fallos=0
for preset in "Windows" "Windows Demo"; do
	if [ "$preset" = "Windows" ]; then name=FishBusinessSimulator; else name=FishBusinessSimulatorDemo; fi
	mkdir -p "$TMP/$name"
	if ! godot --headless --path . --export-release "$preset" "$TMP/$name/$name.exe" > "$TMP/$name.log" 2>&1; then
		echo "No se pudo exportar \"$preset\":"; tail -20 "$TMP/$name.log"; exit 1
	fi
	rm -f "$OUT/$name.zip"
	(cd "$TMP/$name" && zip -q -9 -r "$OLDPWD/$OUT/$name.zip" .)
	echo "$OUT/$name.zip: $(du -h "$OUT/$name.zip" | cut -f1)"
	tools/exportar/prueba_humo.sh "$preset" | tail -1 || fallos=$((fallos + 1))
done
exit $((fallos > 0))
