from pathlib import Path
import argparse
import base64
import os
import re
import sys


TEST_ADMOB_APP_ID = "ca-app-pub-3940256099942544~3347511713"
ANDROID_GRADLE_PLUGIN_VERSION = "8.11.1"
KOTLIN_PLUGIN_VERSION = "2.2.20"
GRADLE_VERSION = "8.14.3"


def required(name):
    value = os.environ.get(name, "")
    if not value:
        sys.exit(f"Missing required release setting: {name}")
    return value


def configure_manifest(app_id):
    manifest = Path("android/app/src/main/AndroidManifest.xml")
    if not manifest.is_file():
        sys.exit("Android manifest is missing; run flutter create first.")
    text = manifest.read_text(encoding="utf-8")
    meta = re.compile(
        r'<meta-data\s+android:name="com\.google\.android\.gms\.ads\.APPLICATION_ID"'
        r'\s+android:value="[^"]*"\s*/>'
    )
    replacement = (
        '<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" '
        f'android:value="{app_id}" />'
    )
    if meta.search(text):
        text = meta.sub(replacement, text)
    else:
        application = re.search(r"<application\b[^>]*>", text)
        if application is None:
            sys.exit("Could not find the Android application element.")
        text = text[:application.end()] + f"\n        {replacement}" + text[application.end():]
    text = re.sub(r'android:label="[^"]*"', 'android:label="9090 VPN"', text, count=1)
    manifest.write_text(text, encoding="utf-8")


def configure_android_sdk():
    gradle = Path("android/app/build.gradle.kts")
    if not gradle.is_file():
        sys.exit("Android Kotlin Gradle file is missing.")
    text = gradle.read_text(encoding="utf-8")
    text = text.replace("minSdk = flutter.minSdkVersion", "minSdk = 23", 1)
    text = text.replace("targetSdk = flutter.targetSdkVersion", "targetSdk = 36", 1)
    gradle.write_text(text, encoding="utf-8")

    settings = Path("android/settings.gradle.kts")
    if not settings.is_file():
        sys.exit("Android Gradle settings file is missing.")
    text = settings.read_text(encoding="utf-8")
    text, android_replacements = re.subn(
        r'(id\("com\.android\.application"\)\s+version ")[^"]+("\s+apply false)',
        rf"\g<1>{ANDROID_GRADLE_PLUGIN_VERSION}\g<2>",
        text,
        count=1,
    )
    text, kotlin_replacements = re.subn(
        r'(id\("org\.jetbrains\.kotlin\.android"\)\s+version ")[^"]+("\s+apply false)',
        rf"\g<1>{KOTLIN_PLUGIN_VERSION}\g<2>",
        text,
        count=1,
    )
    if not android_replacements or not kotlin_replacements:
        sys.exit("Could not configure Android and Kotlin Gradle plugin versions.")
    settings.write_text(text, encoding="utf-8")

    wrapper = Path("android/gradle/wrapper/gradle-wrapper.properties")
    if not wrapper.is_file():
        sys.exit("Gradle wrapper properties file is missing.")
    text, wrapper_replacements = re.subn(
        r"(?m)^distributionUrl=.*$",
        "distributionUrl=https\\\\://services.gradle.org/distributions/"
        f"gradle-{GRADLE_VERSION}-all.zip",
        wrapper.read_text(encoding="utf-8"),
        count=1,
    )
    if not wrapper_replacements:
        sys.exit("Could not configure the Gradle wrapper version.")
    wrapper.write_text(text, encoding="utf-8")


def configure_debug_cleartext():
    manifest = Path("android/app/src/debug/AndroidManifest.xml")
    if not manifest.is_file():
        return
    text = manifest.read_text(encoding="utf-8")
    if re.search(r"<application\b", text):
        if "android:usesCleartextTraffic" not in text:
            text = re.sub(
                r"<application\b",
                '<application android:usesCleartextTraffic="true"',
                text,
                count=1,
            )
    else:
        text = text.replace(
            "</manifest>",
            '    <application android:usesCleartextTraffic="true" />\n</manifest>',
            1,
        )
    manifest.write_text(text, encoding="utf-8")


def configure_release_signing():
    encoded = required("ANDROID_KEYSTORE_BASE64")
    alias = required("ANDROID_KEY_ALIAS")
    key_password = required("ANDROID_KEY_PASSWORD")
    store_password = required("ANDROID_STORE_PASSWORD")
    try:
        keystore = base64.b64decode(encoded, validate=True)
    except ValueError:
        sys.exit("ANDROID_KEYSTORE_BASE64 is not valid base64.")
    if not keystore:
        sys.exit("The release keystore is empty.")

    app_dir = Path("android/app")
    app_dir.mkdir(parents=True, exist_ok=True)
    keystore_path = app_dir / "upload-keystore.jks"
    keystore_path.write_bytes(keystore)
    os.chmod(keystore_path, 0o600)
    properties_path = Path("android/key.properties")
    properties_path.write_text(
        "\n".join([
            "storeFile=upload-keystore.jks",
            f"keyAlias={alias}",
            f"keyPassword={key_password}",
            f"storePassword={store_password}",
            "",
        ]),
        encoding="utf-8",
    )
    os.chmod(properties_path, 0o600)

    gradle = app_dir / "build.gradle.kts"
    if not gradle.is_file():
        sys.exit("Android Kotlin Gradle file is missing.")
    text = gradle.read_text(encoding="utf-8")

    old_properties_block = (
        'val keystoreProperties = java.util.Properties()\n'
        'val keystorePropertiesFile = rootProject.file("key.properties")\n'
        'keystoreProperties.load(keystorePropertiesFile.inputStream())\n\n'
    )
    properties_block = (
        'import java.util.Properties\n\n'
        'val keystoreProperties = Properties()\n'
        'val keystorePropertiesFile = rootProject.file("key.properties")\n'
        'keystoreProperties.load(keystorePropertiesFile.inputStream())\n\n'
    )
    if "import java.util.Properties" not in text:
        if old_properties_block in text:
            text = text.replace(old_properties_block, properties_block, 1)
        elif 'val keystoreProperties = Properties()' not in text:
            text = properties_block + text

    text = text.replace(
        'keystoreProperties["keyAlias"] as String',
        'keystoreProperties.getProperty("keyAlias")',
    )
    text = text.replace(
        'keystoreProperties["keyPassword"] as String',
        'keystoreProperties.getProperty("keyPassword")',
    )
    text = text.replace(
        'keystoreProperties["storeFile"] as String',
        'keystoreProperties.getProperty("storeFile")',
    )
    text = text.replace(
        'keystoreProperties["storePassword"] as String',
        'keystoreProperties.getProperty("storePassword")',
    )

    signing_block_pattern = re.compile(
        r'(?ms)^    signingConfigs\s*\{.*?^    \}\n\n',
    )
    text = signing_block_pattern.sub("", text)
    signing = """    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = file(keystoreProperties.getProperty("storeFile"))
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

"""
    marker = "    buildTypes {"
    if marker not in text:
        sys.exit("Could not locate Android buildTypes for release signing.")
    text = text.replace(marker, signing + marker, 1)

    text = re.sub(
        r'(?m)^(\s*)signingConfig\s*=.*\n',
        '',
        text,
    )

    release_pattern = re.compile(
        r'(buildTypes\s*\{\s*release\s*\{)(.*?)(\n\s{8}\})',
        re.DOTALL,
    )
    match = release_pattern.search(text)
    if match is None:
        sys.exit("Could not locate the Android release build type.")
    release_body = match.group(2)
    release_assignment = 'signingConfig = signingConfigs.getByName("release")'
    if release_assignment not in release_body:
        release_body = "\n            " + release_assignment + release_body
    text = text[:match.start()] + match.group(1) + release_body + match.group(3) + text[match.end():]
    gradle.write_text(text, encoding="utf-8")


parser = argparse.ArgumentParser()
parser.add_argument("--release", action="store_true")
args = parser.parse_args()

if args.release:
    app_id = required("ADMOB_APP_ID")
    if not re.fullmatch(r"ca-app-pub-\d+~\d+", app_id):
        sys.exit("ADMOB_APP_ID has an invalid format.")
    for ad_name in ("ADMOB_BANNER_AD_UNIT_ID", "ADMOB_INTERSTITIAL_AD_UNIT_ID"):
        if not re.fullmatch(r"ca-app-pub-\d+/\d+", required(ad_name)):
            sys.exit(f"{ad_name} has an invalid format.")
    configure_manifest(app_id)
    configure_android_sdk()
    configure_release_signing()
else:
    configure_manifest(TEST_ADMOB_APP_ID)
    configure_android_sdk()
    configure_debug_cleartext()
