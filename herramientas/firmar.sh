#!/bin/bash
# Uso: firmar.sh entrada.apk salida.apk   (usa el secreto LLAVE_ANDROID, "contraseña:llave en base64")
set -euo pipefail
[ -n "${LLAVE_ANDROID:-}" ] || { echo "::error::Falta el secreto LLAVE_ANDROID en apps-web"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export CLAVE="${LLAVE_ANDROID%%:*}"; echo "::add-mask::$CLAVE"
printf %s "${LLAVE_ANDROID#*:}" | tr -d ' \r\n' | base64 -d > "$T/llave.p12"
H=${BUILD_TOOLS:-$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)}
"$H/zipalign" -f -P 16 4 "$1" "$T/a.apk"
"$H/apksigner" sign --ks "$T/llave.p12" --ks-type PKCS12 --ks-key-alias luisvivas --ks-pass env:CLAVE --out "$2" "$T/a.apk"
"$H/apksigner" verify --print-certs "$2" | grep -E "certificate (DN|SHA-256)"
"$H/apksigner" verify --print-certs "$2" | grep -q "CN=Luis Vivas" || { echo "::error::El APK no quedó firmado con tu llave"; exit 1; }
if "$H/aapt2" dump badging "$2" | grep application-debuggable; then echo "::error::El APK es de depuración"; exit 1; fi
"$H/aapt2" dump badging "$2" | head -1
