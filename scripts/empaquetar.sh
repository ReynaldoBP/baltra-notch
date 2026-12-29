#!/bin/zsh
# Crea el instalador build/BaltraNotch-<versión>.dmg. Primero corre las pruebas.
set -e
cd "${0:A:h}/.."
./scripts/probar.sh
./scripts/compilar.sh
APP="build/Baltra Notch.app"
V=$(plutil -extract CFBundleShortVersionString raw Recursos/Info.plist)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
ditto "$APP" "$T/Baltra Notch.app"
ln -s /Applications "$T/Applications"
hdiutil create -quiet -volname "Baltra Notch" -srcfolder "$T" -ov -format UDZO "build/BaltraNotch-$V.dmg"
echo "instalador: $PWD/build/BaltraNotch-$V.dmg"
