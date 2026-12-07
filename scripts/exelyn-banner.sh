#!/data/data/com.termux/files/usr/bin/bash
# Print the EXELYN AGENT banner. Letters are bright; the shadow glyph (░) is dim.
ART=$'\033[1;97m'
SHD=$'\033[38;5;240m'
RST=$'\033[0m'

art_line() {
  local line="$1" out="" i ch
  for ((i = 0; i < ${#line}; i++)); do
    ch="${line:i:1}"
    if [ "$ch" = "░" ]; then
      out="${out}${SHD}░${ART}"
    else
      out="${out}${ch}"
    fi
  done
  printf '%s%s%s\n' "$ART" "$out" "$RST"
}

art_line '░█▀▀░█░█░█▀▀░█░░░█░█░█▀█░░░█▀█░█▀▀░█▀▀░█▀█░▀█▀'
art_line '░█▀▀░▄▀▄░█▀▀░█░░░░█░░█░█░░░█▀█░█░█░█▀▀░█░█░░█░'
art_line '░▀▀▀░▀░▀░▀▀▀░▀▀▀░░▀░░▀░▀░░░▀░▀░▀▀▀░▀▀▀░▀░▀░░▀░'
