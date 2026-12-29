#!/bin/zsh
# Genera Recursos/Icono.icns a partir de scripts/icono.swift.
set -e
cd "${0:A:h}/.."
T=$(mktemp -d); trap 'rm -r "$T"' EXIT
mkdir "$T/Icono.iconset"
swift scripts/icono.swift "$T/base.png" ${1:-a}
for t in 16 32 128 256 512; do
  sips -z $t $t "$T/base.png" --out "$T/Icono.iconset/icon_${t}x${t}.png" >/dev/null
  sips -z $((t*2)) $((t*2)) "$T/base.png" --out "$T/Icono.iconset/icon_${t}x${t}@2x.png" >/dev/null
done
iconutil -c icns "$T/Icono.iconset" -o Recursos/Icono.icns
