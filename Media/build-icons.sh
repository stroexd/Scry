#!/usr/bin/env bash
# Renders icon.svg into PNG sizes (CurseForge / listings) and a 64x64 TGA
# (in-game minimap/broker texture; WoW cannot load PNG).
# Requires rsvg-convert (preferred) or ImageMagick for PNGs, and ImageMagick for the TGA.

set -euo pipefail
cd "$(dirname "$0")"

SRC="icon.svg"
SIZES=(512 256 128 64 32)

if command -v rsvg-convert >/dev/null; then
  PNGTOOL="rsvg-convert"
elif command -v magick >/dev/null; then
  PNGTOOL="magick"
elif command -v convert >/dev/null; then
  PNGTOOL="convert"
else
  echo "Need one of: rsvg-convert, magick, convert" >&2
  exit 1
fi

for s in "${SIZES[@]}"; do
  OUT="icon-${s}.png"
  case "$PNGTOOL" in
    rsvg-convert) rsvg-convert -w "$s" -h "$s" "$SRC" -o "$OUT" ;;
    magick)       magick -background none -density 600 "$SRC" -resize "${s}x${s}" "$OUT" ;;
    convert)      convert -background none -density 600 "$SRC" -resize "${s}x${s}" "$OUT" ;;
  esac
  echo "wrote $OUT"
done

# In-game TGA (uncompressed, 64x64). WoW loads .tga from the AddOns folder.
if command -v magick >/dev/null; then
  magick -background none icon-64.png -define tga:compression=none icon.tga && echo "wrote icon.tga"
elif command -v convert >/dev/null; then
  convert -background none icon-64.png -compress none icon.tga && echo "wrote icon.tga"
else
  echo "WARN: ImageMagick not found; skipped icon.tga (in-game icon will fall back to a built-in texture)." >&2
fi
