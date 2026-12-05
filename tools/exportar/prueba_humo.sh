#!/usr/bin/env bash
# Prueba de humo del juego exportado (Fase 12, Paso 9; ver docs/EXPORTAR.md).
# Exporta el paquete de una versión (de fábrica "Windows") y abre con él, sin ventana, el menú y cada lugar
# del juego durante unos segundos (desde la Fase 16, también la finca del segundo acto). Si alguno escribe un error, lo muestra y termina con código 1.
# Así se encontró que, al convertir los recursos a binario, la paleta de colores perdía sus datos.
# Uso: tools/exportar/prueba_humo.sh ["Windows" | "Windows Demo"]
set -u
cd "$(dirname "$0")/../.."
PRESET="${1:-Windows}"
# Fuera del proyecto: si no, Godot abriría el proyecto en vez del paquete exportado.
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
if ! godot --headless --path . --export-pack "$PRESET" "$TMP/juego.pck" > "$TMP/exportar.log" 2>&1; then
	echo "No se pudo exportar \"$PRESET\":"
	tail -20 "$TMP/exportar.log"
	exit 1
fi
echo "Paquete \"$PRESET\": $(du -h "$TMP/juego.pck" | cut -f1)"
fallos=0
for escena in ui/main_menu world/zones/barrio world/zones/plaza world/zones/giron world/zones/floridablanca \
		world/zones/noruega world/renovation/local_esperanza world/renovation/local_plaza world/renovation/casa_esperanza \
		world/tycoon/finca; do
	log="$TMP/$(basename "$escena").log"
	(cd "$TMP" && godot --headless --main-pack juego.pck --quit-after 600 "res://$escena.tscn") > "$log" 2>&1
	errores=$(grep -c "ERROR" "$log")
	if [ "$errores" -gt 0 ]; then
		echo "FALLA  $escena: $errores errores"
		grep -A1 "ERROR" "$log" | head -6
		fallos=$((fallos + 1))
	else
		echo "OK     $escena"
	fi
done
# Fase 26: un día entero (comprar, cerrar el día, guardar y volver a abrir), y lo mismo como en la Steam Deck.
cp tools/exportar/humo_dia.gd "$TMP/"
if (cd "$TMP" && XDG_DATA_HOME="$TMP/datos" godot --headless --main-pack juego.pck -s "$TMP/humo_dia.gd") > "$TMP/dia.log" 2>&1; then
	echo "OK     un día entero (guardar y abrir)"
else
	echo "FALLA  un día entero:"; grep -E "FALLA|ERROR" "$TMP/dia.log" | head -6; fallos=$((fallos + 1))
fi
if command -v xvfb-run > /dev/null; then
	if (cd "$TMP" && SteamDeck=1 XDG_DATA_HOME="$TMP/deck" xvfb-run -a -s "-screen 0 1280x800x24" godot --main-pack juego.pck \
			-s "$TMP/humo_dia.gd") > "$TMP/deck.log" 2>&1; then
		echo "OK     como en la Steam Deck (1280×800, nivel Steam Deck, texto al 120 %)"
	else
		echo "FALLA  como en la Steam Deck:"; grep -E "FALLA|ERROR" "$TMP/deck.log" | head -6; fallos=$((fallos + 1))
	fi
else
	echo "(sin xvfb-run: la prueba como en la Steam Deck no se corrió)"
fi
[ "$fallos" -eq 0 ] && echo "Todo abre sin errores." || echo "$fallos lugares con errores."
exit $((fallos > 0))
