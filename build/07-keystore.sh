#!/usr/bin/env bash
set -euo pipefail

if [ ! -f android/app/debug.keystore ]; then
  keytool -genkeypair -v -storetype PKCS12 -keystore android/app/debug.keystore \
    -alias androiddebugkey -storepass android -keypass android \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US"
fi

echo "  ok: 07-keystore"
