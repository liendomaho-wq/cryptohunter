#!/usr/bin/env bash
set -euo pipefail

G=android/app/build.gradle

node -e '
const fs=require("fs");
const p=JSON.parse(fs.readFileSync("package.json","utf8"));
p.devDependencies["@react-native-community/cli"]="13.6.9";
p.devDependencies["@react-native-community/cli-platform-android"]="13.6.9";
fs.writeFileSync("package.json", JSON.stringify(p,null,2)+"\n");
'

sed -i 's/^reactNativeArchitectures=.*/reactNativeArchitectures=armeabi-v7a,arm64-v8a/' android/gradle.properties

if ! grep -q 'buildConfig true' "$G"; then
  sed -i 's#^android {#android {\n    buildFeatures { buildConfig true }\n    compileOptions {\n        sourceCompatibility JavaVersion.VERSION_17\n        targetCompatibility JavaVersion.VERSION_17\n    }\n    kotlinOptions { jvmTarget = "17" }#' "$G"
fi

if ! grep -q 'androidx.appcompat' "$G"; then
  sed -i 's#implementation("androidx.core:core-ktx:1.13.1")#implementation("androidx.core:core-ktx:1.13.1")\n    implementation("androidx.appcompat:appcompat:1.6.1")#' "$G"
fi

grep -q 'buildConfig true' "$G"   || { echo "FALLO buildConfig"; exit 1; }
grep -q 'jvmTarget' "$G"          || { echo "FALLO jvmTarget"; exit 1; }
grep -q 'androidx.appcompat' "$G" || { echo "FALLO appcompat"; exit 1; }
echo OK
