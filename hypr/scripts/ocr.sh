#!/bin/bash
# deps: grim slurp tesseract imagemagick wl-clipboard libnotify

die() {
  notify-send "OCR error" "$1"
  exit 1
}

cleanup() {
  rm -rf "$TMP"
}

TMP=$(mktemp -d) || die "tmpdir failed"
trap cleanup EXIT

# screenshot
GEOM=$(slurp) || exit 0
grim -g "$GEOM" "$TMP/scr.png" || die "screenshot failed"

# preprocess
mogrify -modulate 100,0 -resize 400% "$TMP/scr.png" || die "preprocess failed"

# detect script
SCRIPT=$(tesseract "$TMP/scr.png" stdout --psm 0 -l osd 2>/dev/null \
  | awk -F': ' '/Script/{print $2}')

case "$SCRIPT" in
  Cyrillic) LANG="rus" ;;
  Latin)    LANG="eng" ;;
  *)        LANG="eng+rus" ;;
esac

tesseract "$TMP/scr.png" "$TMP/out" -l "$LANG" &>/dev/null \
  || die "OCR failed"

wl-copy < "$TMP/out.txt"
notify-send "OCR" "Detected script: $SCRIPT ($LANG)"

