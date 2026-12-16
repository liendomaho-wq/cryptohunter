#!/usr/bin/env bash
set -euo pipefail

# 1. CLI de autolinking (requerido por settings.gradle)
node -e '
const fs=require("fs");
const p=JSON.parse(fs.readFileSync("package.json","utf8"));
p.devDependencies["@react-native-community/cli"]="14.1.0";
p.devDependencies["@react-native-community/cli-platform-android"]="14.1.0";
fs.writeFileSync("package.json", JSON.stringify(p,null,2)+"\n");
'

# 2. Solo ABIs de teléfono (mitad de tiempo y de peso)
sed -i 's/^reactNativeArchitectures=.*/reactNativeArchitectures=armeabi-v7a,arm64-v8a/' android/gradle.properties

# 3. AppCompat explícito para el tema DayNight
sed -i 's#implementation("androidx.core:core-ktx:1.13.1")#implementation("androidx.core:core-ktx:1.13.1")\n    implementation("androidx.appcompat:appcompat:1.6.1")#' android/app/build.gradle

echo "parches aplicados"
grep -n "cli-platform-android" package.json
grep -n "reactNativeArchitectures" android/gradle.properties
