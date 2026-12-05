#!/usr/bin/env bash
# GIF cortos para "Acerca de este juego" en la página de Steam (Steam los muestra a 616 px de ancho como máximo), a
# partir de los clips de redes (tools/marketing/clips_redes.sh, sin la tarjeta del logo del final). Cada uno se repite
# en bucle y pesa menos de 3 MB: si no cabe, baja los colores y los cuadros por segundo.
# Uso: tools/marketing/gifs_tienda.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
CLIPS=marketing/paquete_steam/borradores/clips
DEST=marketing/paquete_steam/gifs
MAX=3000000
mkdir -p "$DEST"
TMP=$(mktemp -d)
trap 'rm -rf "${TMP:?}"' EXIT
# nombre del gif, clip, desde (s), segundos
GIFS=(
  "tabla 02_tabla 0.4 4.0"
  "regateo 03_clientes 0.0 4.5"
  "antes_despues 04_antes_despues 2.2 4.2"
  "planta 08_planta 0.4 4.5"
  "flota 09_flota 0.2 4.0"
)
for g in "${GIFS[@]}"; do
  read -r name clip from dur <<< "$g"
  out="$DEST/$name.gif"
  for q in "15 128" "12 96" "10 64"; do
    read -r fps colors <<< "$q"
    ffmpeg -loglevel error -y -ss "$from" -t "$dur" -i "$CLIPS/$clip.mp4" \
      -vf "fps=$fps,scale=616:-2:flags=lanczos,palettegen=max_colors=$colors:stats_mode=diff" "$TMP/pal.png"
    ffmpeg -loglevel error -y -ss "$from" -t "$dur" -i "$CLIPS/$clip.mp4" -i "$TMP/pal.png" -lavfi \
      "fps=$fps,scale=616:-2:flags=lanczos[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" \
      -loop 0 "$out"
    [ "$(stat -c %s "$out")" -le $MAX ] && break
  done
  echo "$name.gif: $(stat -c %s "$out") bytes"
done
