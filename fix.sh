#!/usr/bin/env bash
set -euo pipefail

G=android/app/build.gradle

node -e '
const fs=require("fs");
const p=JSON.parse(fs.readFileSync("package.json","utf8"));
p.devDependencies["@react-native-community/cli"]="13.6.9";
p.devDependencies["@react-native-community/cli-platform-android"]="13.6.9";
p.dependencies["@solana/web3.js"]="1.95.8";
fs.writeFileSync("package.json", JSON.stringify(p,null,2)+"\n");
'

sed -i 's/^reactNativeArchitectures=.*/reactNativeArchitectures=armeabi-v7a,arm64-v8a/' android/gradle.properties

RN_DIR="$PWD/node_modules/react-native"
grep -q '^reactNativeDir=' android/gradle.properties \
  && sed -i "s|^reactNativeDir=.*|reactNativeDir=$RN_DIR|" android/gradle.properties \
  || echo "reactNativeDir=$RN_DIR" >> android/gradle.properties

grep -q 'buildConfig true' "$G"          || { echo "FALLO buildConfig"; exit 1; }
grep -q 'jvmTarget' "$G"                 || { echo "FALLO jvmTarget"; exit 1; }
grep -q 'androidx.appcompat' "$G"        || { echo "FALLO appcompat"; exit 1; }
grep -q 'cli-platform-android' package.json || { echo "FALLO cli"; exit 1; }
grep -q 'debuggableVariants' "$G"        || { echo "FALLO bundling"; exit 1; }

if [ -f build/build/08-patch.sh ]; then
  bash build/build/08-patch.sh
fi

echo "parches OK"
