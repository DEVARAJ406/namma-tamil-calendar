"""Configures the generated Android project for Namma Tamil Calendar.

Supports both Kotlin DSL (build.gradle.kts) and Groovy (build.gradle) generated
by `flutter create --platforms=android`. Sets minSdk=23, compileSdk=36,
targetSdk=36 (Play Store API 36 requirement), enables core library desugaring
for flutter_local_notifications, sets the app label to 'Namma Tamil Calendar',
and injects AdMob Test App ID and notification/network permissions.
"""

from pathlib import Path
import re


# Google AdMob official Test App ID for Android.
# Replace with your real AdMob App ID before Google Play production release.
ADMOB_TEST_APP_ID = "ca-app-pub-3940256099942544~3347511713"


def patch_manifest(manifest_path: Path) -> None:
    text = manifest_path.read_text(encoding="utf-8")

    text = re.sub(
        r'android:label="[^"]*"',
        'android:label="Namma Tamil Calendar"',
        text,
        count=1,
    )

    permissions = [
        '<uses-permission android:name="android.permission.INTERNET"/>',
        '<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>',
        '<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>',
        '<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>',
        '<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>',
        '<uses-permission android:name="android.permission.VIBRATE"/>',
    ]

    for perm in permissions:
        perm_name = re.search(r'android:name="([^"]+)"', perm).group(1)
        if perm_name not in text:
            text = text.replace(
                "<application",
                f"    {perm}\n\n    <application",
                1,
            )

    admob_meta = (
        '        <meta-data\n'
        '            android:name="com.google.android.gms.ads.APPLICATION_ID"\n'
        f'            android:value="{ADMOB_TEST_APP_ID}"/>\n'
    )
    if "com.google.android.gms.ads.APPLICATION_ID" not in text:
        text = text.replace("</application>", f"{admob_meta}    </application>", 1)

    # Scheduled notification boot & exact alarm receivers for flutter_local_notifications
    receivers = (
        '        <receiver android:exported="false" '
        'android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />\n'
        '        <receiver android:exported="false" '
        'android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">\n'
        '            <intent-filter>\n'
        '                <action android:name="android.intent.action.BOOT_COMPLETED"/>\n'
        '                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>\n'
        '            </intent-filter>\n'
        '        </receiver>\n'
    )
    if "ScheduledNotificationBootReceiver" not in text:
        text = text.replace("</application>", f"{receivers}    </application>", 1)

    manifest_path.write_text(text, encoding="utf-8")


def patch_app_gradle_kts(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    text = re.sub(r"compileSdk\s*=\s*[^\n]+", "compileSdk = 36", text)
    text = re.sub(r"targetSdk\s*=\s*[^\n]+", "targetSdk = 36", text)
    text = re.sub(r"minSdk\s*=\s*[^\n]+", "minSdk = 23", text)
    if "multiDexEnabled" not in text:
        text = re.sub(
            r"(minSdk\s*=\s*23)",
            r"\1\n        multiDexEnabled = true",
            text,
            count=1,
        )
    if "isCoreLibraryDesugaringEnabled" not in text:
        text = re.sub(
            r"(compileOptions\s*\{)",
            r"\1\n        isCoreLibraryDesugaringEnabled = true",
            text,
            count=1,
        )
    if "desugar_jdk_libs" not in text:
        if "dependencies {" in text:
            text = text.replace(
                "dependencies {",
                'dependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")',
                1,
            )
        else:
            text += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
    if "isMinifyEnabled" not in text:
        if re.search(r"release\s*\{", text):
            text = re.sub(
                r"(release\s*\{)",
                r"\1\n            isMinifyEnabled = false\n            isShrinkResources = false",
                text,
                count=1,
            )
        elif 'getByName("release") {' in text:
            text = text.replace(
                'getByName("release") {',
                'getByName("release") {\n            isMinifyEnabled = false\n            isShrinkResources = false',
                1,
            )
    path.write_text(text, encoding="utf-8")


def patch_app_gradle_groovy(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    text = re.sub(r"compileSdkVersion\s+[^\n]+", "compileSdkVersion 36", text)
    text = re.sub(r"compileSdk\s*=?\s*[^\n]+", "compileSdk = 36", text)
    text = re.sub(r"targetSdkVersion\s+[^\n]+", "targetSdkVersion 36", text)
    text = re.sub(r"targetSdk\s*=?\s*[^\n]+", "targetSdk = 36", text)
    text = re.sub(r"minSdkVersion\s+[^\n]+", "minSdkVersion 23", text)
    text = re.sub(r"minSdk\s*=?\s*[^\n]+", "minSdk = 23", text)
    if "multiDexEnabled" not in text:
        text = re.sub(
            r"(minSdk[^\n]*)",
            r"\1\n        multiDexEnabled true",
            text,
            count=1,
        )
    if "coreLibraryDesugaringEnabled" not in text:
        text = re.sub(
            r"(compileOptions\s*\{)",
            r"\1\n        coreLibraryDesugaringEnabled true",
            text,
            count=1,
        )
    if "desugar_jdk_libs" not in text:
        if "dependencies {" in text:
            text = text.replace(
                "dependencies {",
                'dependencies {\n    coreLibraryDesugaring "com.android.tools:desugar_jdk_libs:2.1.4"',
                1,
            )
        else:
            text += '\ndependencies {\n    coreLibraryDesugaring "com.android.tools:desugar_jdk_libs:2.1.4"\n}\n'
    path.write_text(text, encoding="utf-8")


def write_proguard_rules(android_dir: Path) -> None:
    rules_path = android_dir / "app" / "proguard-rules.pro"
    rules = """-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.** { *; }
-keep class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.gms.ads.**
"""
    rules_path.write_text(rules, encoding="utf-8")


def main() -> None:
    android_dir = Path("android")
    manifest = android_dir / "app" / "src" / "main" / "AndroidManifest.xml"
    if manifest.exists():
        patch_manifest(manifest)

    write_proguard_rules(android_dir)

    kts = android_dir / "app" / "build.gradle.kts"
    groovy = android_dir / "app" / "build.gradle"
    if kts.exists():
        patch_app_gradle_kts(kts)
    elif groovy.exists():
        patch_app_gradle_groovy(groovy)

    print("Namma Tamil Calendar Android configuration complete.")


if __name__ == "__main__":
    main()
