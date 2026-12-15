#!/bin/sh
# Fantasy UI textures, drawn with ImageMagick. Run from the project root.
set -e
MAGICK="${MAGICK:-$(command -v magick || true)}"
if [ -z "$MAGICK" ] || ! "$MAGICK" -version >/dev/null 2>&1; then
  echo "build_ui: ImageMagick 7 'magick' not found. Put it on PATH or set MAGICK to its full path." >&2
  exit 1
fi
magick() { "$MAGICK" "$@"; }
mkdir -p art/ui
DARK='#241306'; LIGHT='#fff0b8'
T=art/ui/_

# a soft mottled fill, masked to a rounded square
fill() { # size radius top bottom grain out
  magick -size "$1x$1" gradient:"$3-$4" \( -size "$1x$1" -seed 7 plasma:fractal -colorspace gray -blur 0x1 \) \
    -define compose:args="$5,100" -compose blend -composite "$6"
  m=$(($1 - 4))
  magick "$6" \( -size "$1x$1" xc:black -fill white -draw "roundrectangle 3,3 $m,$m $2,$2" \) -alpha off -compose copy_opacity -composite "$6"
}
# a bevelled gold band
band() { # size radius width out
  m=$(($1 - 4))
  magick -size "$1x$1" gradient:'#ffe9a0-#9a6418' \( -size "$1x$1" xc:black -fill none -stroke white -strokewidth "$3" -draw "roundrectangle 4,4 $((m - 1)),$((m - 1)) $2,$2" \) \
    -alpha off -compose copy_opacity -composite "$4"
}
frame() { # name top bottom grain jewel
  fill 96 14 "$2" "$3" "$4" ${T}f.png
  band 96 12 6 ${T}b.png
  magick ${T}f.png ${T}b.png -compose over -composite -fill none \
    -stroke "$DARK" -strokewidth 1.5 -draw 'roundrectangle 1,1 94,94 15,15' -draw 'roundrectangle 8,8 87,87 9,9' \
    -stroke "$LIGHT" -strokewidth 0.8 -draw 'roundrectangle 3,3 92,92 13,13' \
    -stroke '#c8953a' -strokewidth 1.6 -draw 'path "M 11,28 C 12,18 18,12 28,11"' -draw 'path "M 68,11 C 78,12 84,18 85,28"' \
    -draw 'path "M 11,68 C 12,78 18,84 28,85"' -draw 'path "M 68,85 C 78,84 84,78 85,68"' \
    -stroke "$DARK" -strokewidth 1.2 -fill '#e8b84a' -draw 'circle 10,10 17,10' -draw 'circle 85,10 92,10' -draw 'circle 10,85 17,85' -draw 'circle 85,85 92,85' \
    -stroke none -fill "$5" -draw 'circle 10,10 14,10' -draw 'circle 85,10 89,10' -draw 'circle 10,85 14,85' -draw 'circle 85,85 89,85' \
    -fill white -draw 'circle 8.5,8.5 9.8,8.5' -draw 'circle 83.5,8.5 84.8,8.5' -draw 'circle 8.5,83.5 9.8,83.5' -draw 'circle 83.5,83.5 84.8,83.5' \
    "art/ui/$1.png"
}
frame panel     '#33264c' '#160f26' 14 '#58d8c0'
frame parchment '#f6e6bc' '#ddc084' 9  '#c8455a'

plate() { # name top bottom rim
  fill 96 18 "$2" "$3" 8 ${T}f.png
  magick ${T}f.png -fill none -stroke "$DARK" -strokewidth 5 -draw 'roundrectangle 3,3 92,92 17,17' \
    -stroke "$4" -strokewidth 3 -draw 'roundrectangle 4,4 91,91 16,16' \
    -stroke "$LIGHT" -strokewidth 0.7 -draw 'path "M 16,7 L 80,7"' "art/ui/$1.png"
}
plate button         '#5a3f86' '#2c1d4c' '#c99a42'
plate button_hover   '#8260bc' '#47306f' '#ffe08a'
plate button_pressed '#9a6c28' '#4c3010' '#ffe08a'
plate button_off     '#37323f' '#201d27' '#6a6070'
plate slot           '#150f24' '#2e2346' '#a97c30'
plate slot_hover     '#2e2150' '#4b3878' '#ffe08a'
plate slot_off       '#0e0c14' '#1b1822' '#55505c'

# glossy bar fills
gloss() { # name light dark
  magick -size 32x20 gradient:"$2-$3" \( -size 32x6 xc:'rgba(255,255,255,0.30)' \) -geometry +0+2 -compose over -composite "art/ui/$1.png"
}
gloss bar_red    '#f0606a' '#7c1424'
gloss bar_blue   '#5aa6ff' '#1c3c8a'
gloss bar_green  '#6ad870' '#1c6a30'
gloss bar_gold   '#ffd860' '#8a5a10'
gloss bar_enemy  '#ff8a50' '#8a2410'
magick -size 32x20 xc:'#120a1c' -fill none -stroke '#a97c30' -strokewidth 2 -draw 'rectangle 1,1 30,18' art/ui/bar_back.png

# round gold ring for portraits and the minimap (transparent centre)
ring() { # name size width
  c=$(($2 / 2)); r=$((c - $3 / 2 - 3))
  magick -size "$2x$2" gradient:'#fff0b0-#8a5812' \( -size "$2x$2" xc:black -fill none -stroke white -strokewidth "$3" -draw "circle $c,$c $c,$((c - r))" \) \
    -alpha off -compose copy_opacity -composite -fill none \
    -stroke "$DARK" -strokewidth 2 -draw "circle $c,$c $c,$((c - r - $3 / 2))" -draw "circle $c,$c $c,$((c - r + $3 / 2))" \
    -stroke "$DARK" -strokewidth 1 -fill '#58d8c0' -draw "circle $c,$((c - r)) $c,$((c - r - 6))" -draw "circle $c,$((c + r)) $c,$((c + r - 6))" \
    -draw "circle $((c - r)),$c $((c - r - 6)),$c" -draw "circle $((c + r)),$c $((c + r - 6)),$c" "art/ui/$1.png"
}
ring ring_map 200 11
ring ring_face 100 8
magick -size 100x100 xc:none -fill '#241a3c' -draw 'circle 50,50 50,6' art/ui/disc.png
rm -f ${T}f.png ${T}b.png
