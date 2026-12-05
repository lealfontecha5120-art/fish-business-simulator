#!/usr/bin/env bash
# GIF cortos para "Acerca de este juego" en la página de Steam (Steam los muestra a 616 px de ancho como máximo), un
# juego por idioma (el reseñador de la Fase 20, M4): marketing/paquete_steam/gifs/<idioma>/<nombre>_<idioma>.gif. El
# idioma va también en el nombre porque Steam guarda todas las imágenes de la descripción en la misma carpeta
# ({STEAM_APP_IMAGE}/extras/): con el mismo nombre, el de un idioma pisaba al del otro.
# Salen de los clips de redes (tools/marketing/clips_redes.sh, sin la tarjeta del logo del final), hechos aquí en una
# carpeta temporal con la interfaz de cada idioma; las tomas tienen que estar grabadas (tools/marketing/grabar_trailer.sh).
# Cada GIF se repite en bucle y pesa menos de 3 MB: si no cabe, baja los colores y los cuadros por segundo.
# Uso: tools/marketing/gifs_tienda.sh [es|en ...]   (sin idiomas: los dos; TRAILER_OUT=<carpeta> como en clips_redes.sh)
set -euo pipefail
cd "$(dirname "$0")/../.."
LANGS=("$@")
[ ${#LANGS[@]} -eq 0 ] && LANGS=(es en)
MAX=3000000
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
NEEDED=()
for g in "${GIFS[@]}"; do
  read -r _ clip _ _ <<< "$g"
  NEEDED+=("$clip")
done
for lang in "${LANGS[@]}"; do
  CLIPS=$TMP/clips_$lang
  DEST=marketing/paquete_steam/gifs/$lang
  mkdir -p "$CLIPS" "$DEST"
  CLIPS_IDIOMA=$lang CLIPS_DESTINO=$CLIPS tools/marketing/clips_redes.sh "${NEEDED[@]}" > "$TMP/clips_$lang.log"
  for g in "${GIFS[@]}"; do
    read -r name clip from dur <<< "$g"
    out="$DEST/${name}_$lang.gif"
    for q in "15 128" "12 96" "10 64"; do
      read -r fps colors <<< "$q"
      ffmpeg -loglevel error -y -ss "$from" -t "$dur" -i "$CLIPS/$clip.mp4" \
        -vf "fps=$fps,scale=616:-2:flags=lanczos,palettegen=max_colors=$colors:stats_mode=diff" "$TMP/pal.png"
      ffmpeg -loglevel error -y -ss "$from" -t "$dur" -i "$CLIPS/$clip.mp4" -i "$TMP/pal.png" -lavfi \
        "fps=$fps,scale=616:-2:flags=lanczos[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" \
        -loop 0 "$out"
      [ "$(stat -c %s "$out")" -le $MAX ] && break
    done
    echo "$lang/${name}_$lang.gif: $(stat -c %s "$out") bytes"
  done
done
