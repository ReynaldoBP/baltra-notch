#!/bin/zsh
# Compila la app y la deja en «build/Baltra Notch.app».
# Con --instalar primero corre las pruebas; si pasan, la lleva a /Applications (reemplaza la anterior) y la abre: es la única copia que se usa.
set -e
cd "${0:A:h}/.."
APP="build/Baltra Notch.app"
if [[ "$1" == "--instalar" ]]; then ./scripts/probar.sh; fi
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Recursos/Info.plist "$APP/Contents/Info.plist"
ditto Recursos/Puente.framework "$APP/Contents/Resources/Puente.framework"
cp Recursos/*.js Recursos/Icono.icns "$APP/Contents/Resources/"
cp -R Recursos/*.lproj "$APP/Contents/Resources/"
swiftc -O -target arm64-apple-macosx15.0 Fuentes/**/*.swift -o "$APP/Contents/MacOS/BaltraNotch"
codesign --force --sign - "$APP"
echo "lista: $PWD/$APP"
if [[ "$1" == "--instalar" ]]; then
  pkill -x BaltraNotch || true
  sleep 0.5
  rm -rf "/Applications/Baltra Notch.app"
  mv "$APP" "/Applications/Baltra Notch.app"
  open "/Applications/Baltra Notch.app"
  echo "instalada en /Applications/Baltra Notch.app"
fi
