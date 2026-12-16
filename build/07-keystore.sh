#!/usr/bin/env bash
set -euo pipefail

KS=android/app/debug.keystore

if [ -f "$KS" ]; then
  echo "  ok: keystore existente, firma estable"
  exit 0
fi

echo "== generando keystore estable (una sola vez) =="
keytool -genkeypair -v -storetype PKCS12 -keystore "$KS" \
  -alias androiddebugkey -storepass android -keypass android \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=Android Debug,O=Android,C=US"

git add -f "$KS"
git -c user.name=ci -c user.email=ci@localhost commit -m "chore: keystore estable [skip ci]" || true
git push || true

echo "  ok: 07-keystore"
