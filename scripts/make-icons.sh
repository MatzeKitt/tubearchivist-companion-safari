#!/bin/bash
# render the app icons from assets/icon.svg
# requires rsvg-convert and ImageMagick (brew install librsvg imagemagick)

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SVG="$ROOT/assets/icon.svg"
APP="$ROOT/Tube Archivist Companion/Shared (App)"
ICONSET="$APP/Assets.xcassets/AppIcon.appiconset"
LARGE="$APP/Assets.xcassets/LargeIcon.imageset"
BACKGROUND='#01202e'
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

glyph() {
    rsvg-convert -w "$1" -h "$1" "$SVG" -o "$2"
}

# iOS: opaque full bleed square, the system applies the mask
glyph 640 "$TMP/glyph-640.png"
magick -size 1024x1024 "xc:$BACKGROUND" "$TMP/glyph-640.png" -gravity center -composite \
    -alpha off "PNG24:$ICONSET/universal-icon-1024@1x.png"
magick "$ICONSET/universal-icon-1024@1x.png" -colorspace gray -colorspace sRGB -alpha off \
    "PNG24:$ICONSET/universal-icon-1024-tinted@1x.png"

# macOS: rounded body on the 1024 grid with a 100 px margin
glyph 520 "$TMP/glyph-520.png"
magick -size 1024x1024 xc:none -fill "$BACKGROUND" -draw 'roundrectangle 100,100 923,923 185,185' \
    "$TMP/glyph-520.png" -gravity center -composite "$TMP/mac-1024.png"
for size in 16 32 128 256 512; do
    magick "$TMP/mac-1024.png" -filter Lanczos -resize "${size}x${size}" "PNG32:$ICONSET/mac-icon-${size}@1x.png"
    magick "$TMP/mac-1024.png" -filter Lanczos -resize "$((size * 2))x$((size * 2))" "PNG32:$ICONSET/mac-icon-${size}@2x.png"
done

# launch screen and the app's welcome page
glyph 128 "$LARGE/icon128.png"
glyph 256 "$LARGE/icon128@2x.png"
glyph 384 "$LARGE/icon128@3x.png"
magick "$TMP/mac-1024.png" -filter Lanczos -resize 256x256 "PNG32:$APP/Resources/Icon.png"

echo 'icons written'
