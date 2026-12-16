#!/usr/bin/env bash
set -euo pipefail

echo "== regenerando android desde la plantilla oficial =="
rm -rf android _tpl

npx --yes @react-native-community/cli@14.1.0 init CryptoHunter \
  --version 0.74.5 --skip-install --skip-git-init --pm npm --directory _tpl

mv _tpl/android .
rm -rf _tpl

M=android/app/src/main/AndroidManifest.xml
A=android/app/src/main/java/com/cryptohunter/MainApplication.kt
G=android/app/build.gradle

echo "== integrando notificacion nativa =="

grep -q POST_NOTIFICATIONS "$M" || sed -i 's#<uses-permission android:name="android.permission.INTERNET" />#<uses-permission android:name="android.permission.INTERNET" />\n    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />#' "$M"

sed -i 's#PackageList(this).packages#PackageList(this).packages.apply { add(NotifierPackage()) }#' "$A"

sed -i 's#implementation("com.facebook.react:react-android")#implementation("com.facebook.react:react-android")\n    implementation("androidx.core:core-ktx:1.13.1")#' "$G"

cat > android/app/src/main/java/com/cryptohunter/NotifierModule.kt <<'K'
package com.cryptohunter

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import androidx.core.app.NotificationCompat
import com.facebook.react.ReactPackage
import com.facebook.react.bridge.NativeModule
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.bridge.ReactContextBaseJavaModule
import com.facebook.react.bridge.ReactMethod
import com.facebook.react.uimanager.ViewManager

class NotifierModule(rc: ReactApplicationContext) : ReactContextBaseJavaModule(rc) {
    override fun getName() = "Notifier"
    private fun channel(nm: NotificationManager) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            nm.createNotificationChannel(
                NotificationChannel("hunter", "CryptoHunter", NotificationManager.IMPORTANCE_HIGH)
            )
        }
    }
    @ReactMethod
    fun show(title: String, body: String) {
        val nm = reactApplicationContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        channel(nm)
        val n = NotificationCompat.Builder(reactApplicationContext, "hunter")
            .setSmallIcon(android.R.drawable.stat_sys_download_done)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .build()
        nm.notify(System.currentTimeMillis().toInt(), n)
    }
}

class NotifierPackage : ReactPackage {
    override fun createNativeModules(rc: ReactApplicationContext): List<NativeModule> = listOf(NotifierModule(rc))
    override fun createViewManagers(rc: ReactApplicationContext): List<ViewManager<*, *>> = emptyList()
}
K

sed -i 's#<string name="app_name">.*</string>#<string name="app_name">CryptoHunter</string>#' android/app/src/main/res/values/strings.xml

grep -q '^newArchEnabled=' android/gradle.properties || echo "newArchEnabled=false" >> android/gradle.properties
grep -q '^hermesEnabled=' android/gradle.properties || echo "hermesEnabled=true" >> android/gradle.properties

keytool -genkeypair -v -storetype PKCS12 -keystore android/app/debug.keystore \
  -alias androiddebugkey -storepass android -keypass android \
  -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Android Debug,O=Android,C=US"

test -f "$A" && test -f "$M" && echo "INTEGRACION OK"
