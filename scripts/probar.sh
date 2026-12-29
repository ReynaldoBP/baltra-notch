#!/bin/zsh
# Corre las pruebas con clics simulados y datos inventados. No toca la música, el calendario ni el mouse.
set -e
setopt extendedglob
cd "${0:A:h}/.."
SALIDA=$(mktemp -d)
trap 'rm -r "$SALIDA"' EXIT
swiftc -target arm64-apple-macosx15.0 Fuentes/**/^main.swift(.) Pruebas/main.swift -o "$SALIDA/probar"
"$SALIDA/probar"
