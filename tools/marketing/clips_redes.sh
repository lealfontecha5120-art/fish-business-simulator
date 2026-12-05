#!/usr/bin/env bash
# Los 10 clips para redes (marketing/paquete_steam/borradores/redes.md) a partir de las tomas del tráiler que graba
# tools/marketing/grabar_trailer.sh: de 6 a 10 segundos, 1920×1080 y una versión vertical 1080×1920 (el centro de la
# imagen sobre la misma toma desenfocada, con el logo abajo), cada uno de 3 MB o menos. Sin textos que traducir (el
# texto va en la publicación): cierran con el logo. Llevan los sonidos del juego con la cumbia debajo.
# Las tomas con interfaz salen en inglés (CLIPS_IDIOMA=es para el español).
# Uso: tools/marketing/clips_redes.sh [clip ...]   (sin nombres: los 10; con TRAILER_OUT=<carpeta> si las tomas no
# están en builds/trailer y con CLIPS_DESTINO=<carpeta> para dejarlos en otra carpeta: así los usa gifs_tienda.sh)
set -euo pipefail
cd "$(dirname "$0")/../.."
TOMAS=${TRAILER_OUT:-builds/trailer}/tomas
LANG_UI=${CLIPS_IDIOMA:-en}
DEST=${CLIPS_DESTINO:-marketing/paquete_steam/borradores/clips}
ONLY=("$@")
LOGO=marketing/steam/logo_ancho.png
LOGO_ALTO=marketing/steam/logo_alto.png
FONT=assets/fonts/Baloo2[wght].ttf
MUSIC=audio/music/cumbia.ogg
MAX_BYTES=3000000
FADE=0.3
CARD=1.4
mkdir -p "$DEST"
TMP=$(mktemp -d)
trap 'rm -rf "${TMP:?}"' EXIT

# Arranque de cada toma en segundos (WARMUP_FRAMES o "warmup" en trailer_tomas.gd).
warmup() { if [ "$1" = venta ]; then echo 5.0; else echo 2.0; fi; }
take() {
  if [ -f "$TOMAS/$LANG_UI/$1.avi" ]; then echo "$TOMAS/$LANG_UI/$1.avi"; else echo "$TOMAS/$1.avi"; fi
}

# clip <nombre> <texto de la tarjeta o ""> <toma:desde:segundos> ...
clip() {
  local name=$1 card_text=$2
  # Con nombres en la línea de comandos, solo esos.
  if [ ${#ONLY[@]} -gt 0 ] && [[ " ${ONLY[*]} " != *" $name "* ]]; then
    return 0
  fi
  shift 2
  local n=0 inputs=() durs=()
  for seg in "$@"; do
    IFS=: read -r t from dur <<< "$seg"
    local src start
    src=$(take "$t")
    start=$(python3 -c "print($(warmup "$t") + $from)")
    ffmpeg -loglevel error -y -ss "$start" -i "$src" -t "$(python3 -c "print($dur + $FADE)")" -an \
      -vf "fps=30,scale=1920:1080:flags=lanczos,format=yuv420p" -c:v libx264 -crf 12 -preset fast "$TMP/s$n.mp4"
    ffmpeg -loglevel error -y -ss "$start" -i "$src" -t "$(python3 -c "print($dur + $FADE)")" -vn \
      -af "aresample=48000" -ac 2 "$TMP/s$n.wav"
    inputs+=(-i "$TMP/s$n.mp4")
    durs+=("$dur")
    n=$((n + 1))
  done
  # La tarjeta del final: el logo sobre el último cuadro desenfocado (y, si hay, una línea sin traducir).
  local last=$((n - 1)) drawtext=""
  ffmpeg -loglevel error -y -sseof -0.1 -i "$TMP/s$last.mp4" -frames:v 1 "$TMP/fondo.png"
  if [ -n "$card_text" ]; then
    printf '%s' "$card_text" > "$TMP/tarjeta.txt"
    drawtext=",drawtext=fontfile='$FONT':textfile='$TMP/tarjeta.txt':fontsize=64:fontcolor=white:borderw=3:bordercolor=black@0.6:box=1:boxcolor=0x12212f@0.72:boxborderw=24:x=(w-text_w)/2:y=h*0.70"
  fi
  ffmpeg -loglevel error -y -loop 1 -t "$CARD" -i "$TMP/fondo.png" -i "$LOGO" -filter_complex \
    "[0:v]gblur=sigma=16,eq=brightness=-0.12[bg];[1:v]scale=1250:-1[l];[bg][l]overlay=(W-w)/2:(H-h)/2-(H*0.06)${drawtext},fps=30,format=yuv420p[v]" \
    -map "[v]" -c:v libx264 -crf 12 -preset fast "$TMP/card.mp4"
  inputs+=(-i "$TMP/card.mp4")
  # Fundidos entre las partes; el sonido de cada parte se cruza igual.
  local chain="" prev="[0:v]" offset=0 total i
  for ((i = 1; i <= n; i++)); do
    offset=$(python3 -c "print($offset + ${durs[$((i - 1))]})")
    chain+="${prev}[$i:v]xfade=transition=fade:duration=$FADE:offset=$offset[x$i];"
    prev="[x$i]"
  done
  total=$(python3 -c "print($offset + $CARD)")
  local achain="" aprev="[a0]" ainputs=()
  for ((i = 0; i < n; i++)); do ainputs+=(-i "$TMP/s$i.wav"); done
  achain="[0:a]anull[a0];"
  for ((i = 1; i < n; i++)); do
    achain+="${aprev}[$i:a]acrossfade=d=$FADE[a$i];"
    aprev="[a$i]"
  done
  ffmpeg -loglevel error -y "${ainputs[@]}" -stream_loop 1 -i "$MUSIC" -filter_complex \
    "${achain}${aprev}volume=3dB,apad=whole_dur=$total[g];[$n:a]atrim=0:$total,afade=t=in:d=0.4,afade=t=out:st=$(python3 -c "print($total - 1.2)"):d=1.2,volume=-10dB[m];[g][m]amix=inputs=2:normalize=0,atrim=0:$total,loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000[a]" \
    -map "[a]" "$TMP/audio.wav"
  ffmpeg -loglevel error -y "${inputs[@]}" -filter_complex "${chain%;}" -map "[x$n]" -c:v libx264 -crf 10 \
    -preset fast -pix_fmt yuv420p "$TMP/master.mp4"
  # Horizontal y vertical, bajando la tasa hasta que quepa en 3 MB.
  local rate out
  for rate in 2300 2000 1700 1400; do
    out="$DEST/$name.mp4"
    ffmpeg -loglevel error -y -i "$TMP/master.mp4" -i "$TMP/audio.wav" -map 0:v -map 1:a -c:v libx264 -preset slow \
      -b:v ${rate}k -maxrate ${rate}k -bufsize $((rate * 2))k -pix_fmt yuv420p -r 30 -c:a aac -b:a 96k \
      -movflags +faststart -shortest "$out"
    [ "$(stat -c %s "$out")" -le $MAX_BYTES ] && break
  done
  for rate in 2300 2000 1700 1400; do
    out="$DEST/${name}_vertical.mp4"
    ffmpeg -loglevel error -y -i "$TMP/master.mp4" -i "$TMP/audio.wav" -i "$LOGO_ALTO" -filter_complex \
      "[0:v]split[a][b];[a]scale=-2:1920,crop=1080:1920,gblur=sigma=28,eq=brightness=-0.18[bg];[b]crop=1200:1080:(iw-1200)/2:0,scale=1080:972[fg];[bg][fg]overlay=0:330[c];[2:v]scale=760:-1[l];[c][l]overlay=(W-w)/2:1390,format=yuv420p[v]" \
      -map "[v]" -map 1:a -c:v libx264 -preset slow -b:v ${rate}k -maxrate ${rate}k -bufsize $((rate * 2))k -r 30 \
      -c:a aac -b:a 96k -movflags +faststart -shortest "$out"
    [ "$(stat -c %s "$out")" -le $MAX_BYTES ] && break
  done
  echo "$name: $(python3 -c "print(round($total, 1))") s, $(stat -c %s "$DEST/$name.mp4") y $(stat -c %s "$DEST/${name}_vertical.mp4") bytes"
}

clip 01_carretilla "" barrio:0.3:4.6 venta:0.2:3.6
clip 02_tabla "" tabla:0.2:6.4
clip 03_clientes "" venta:0.0:6.6
clip 04_antes_despues "" renovacion:0.3:3.8 reformado:0.3:3.8
clip 05_plaza "" plaza:0.3:5.0 pescaderia:0.4:3.2
clip 06_feria "" feria:0.1:4.8
clip 07_noruega "" noruega:0.2:4.0 aurora:0.3:3.2
clip 08_planta "" banda:0.3:4.0 lineas:0.4:4.2
clip 09_flota "" muelle:0.2:4.6 exportadora:0.4:3.4
clip 10_demo "Steam Next Fest · 14–21 / 06 / 2027" tabla:0.6:1.3 venta:1.6:1.4 construir:0.8:1.4 plaza:0.6:1.2 banda:0.8:1.3 lineas:1.4:1.3
