#!/usr/bin/env bash
set -euo pipefail
echo "== generando estructura =="

mkdir -p src
mkdir -p android/gradle/wrapper
mkdir -p android/app/src/main/java/com/cryptohunter
mkdir -p android/app/src/main/res/values
mkdir -p android/app/src/main/res/drawable

bash build/01-js.sh
bash build/02-core.sh
bash build/03-app-a.sh
bash build/04-app-b.sh
bash build/05-gradle.sh
bash build/06-android.sh
bash build/07-keystore.sh

echo "== archivos generados =="
find . -type f -not -path './.git/*' | sort
