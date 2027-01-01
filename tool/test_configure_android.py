import base64
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).with_name("configure_android.py").resolve()
MANIFEST = """<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:label="vpn_9090">
    </application>
</manifest>
"""
GRADLE = """plugins {
    id("com.android.application")
}
android {
    defaultConfig {
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
    }
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}
"""


class ConfigureAndroidTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        app = self.root / "android/app"
        app.mkdir(parents=True)
        (app / "src/main").mkdir(parents=True)
        (app / "src/debug").mkdir(parents=True)
        (app / "src/main/AndroidManifest.xml").write_text(MANIFEST, encoding="utf-8")
        (app / "src/debug/AndroidManifest.xml").write_text(
            '<manifest xmlns:android="http://schemas.android.com/apk/res/android"></manifest>',
            encoding="utf-8",
        )
        (app / "build.gradle.kts").write_text(GRADLE, encoding="utf-8")
        (self.root / "android/gradle/wrapper").mkdir(parents=True)
        (self.root / "android/settings.gradle.kts").write_text(
            """plugins {
    id("com.android.application") version "9.0.1" apply false
    id("org.jetbrains.kotlin.android") version "2.3.20" apply false
}
""",
            encoding="utf-8",
        )
        (self.root / "android/gradle/wrapper/gradle-wrapper.properties").write_text(
            "distributionUrl=https\\\\://services.gradle.org/distributions/"
            "gradle-9.1.0-all.zip\n",
            encoding="utf-8",
        )

    def tearDown(self):
        self.temp.cleanup()

    def run_script(self, *args, env=None):
        merged_env = os.environ.copy()
        if env:
            merged_env.update(env)
        return subprocess.run(
            [sys.executable, str(SCRIPT), *args],
            cwd=self.root,
            env=merged_env,
            capture_output=True,
            text=True,
            check=False,
        )

    def test_debug_configuration_uses_test_ads_and_required_sdk_levels(self):
        result = self.run_script()
        self.assertEqual(result.returncode, 0, result.stderr)
        manifest = (self.root / "android/app/src/main/AndroidManifest.xml").read_text()
        gradle = (self.root / "android/app/build.gradle.kts").read_text()
        debug_manifest = (self.root / "android/app/src/debug/AndroidManifest.xml").read_text()
        settings = (self.root / "android/settings.gradle.kts").read_text()
        wrapper = (
            self.root / "android/gradle/wrapper/gradle-wrapper.properties"
        ).read_text()
        self.assertIn("9090 VPN", manifest)
        self.assertIn("ca-app-pub-3940256099942544~3347511713", manifest)
        self.assertIn("minSdk = 23", gradle)
        self.assertIn("targetSdk = 36", gradle)
        self.assertIn('id("com.android.application") version "8.11.1"', settings)
        self.assertIn('id("org.jetbrains.kotlin.android") version "2.2.20"', settings)
        self.assertIn("gradle-8.14.3-all.zip", wrapper)
        self.assertIn('android:usesCleartextTraffic="true"', debug_manifest)

    def test_release_configuration_uses_owner_keystore_and_real_ad_ids(self):
        env = {
            "ADMOB_APP_ID": "ca-app-pub-1234567890123456~1234567890",
            "ADMOB_BANNER_AD_UNIT_ID": "ca-app-pub-1234567890123456/1234567890",
            "ADMOB_INTERSTITIAL_AD_UNIT_ID": "ca-app-pub-1234567890123456/0987654321",
            "ANDROID_KEYSTORE_BASE64": base64.b64encode(b"test-keystore").decode(),
            "ANDROID_KEY_ALIAS": "release",
            "ANDROID_KEY_PASSWORD": "test-key-password",
            "ANDROID_STORE_PASSWORD": "test-store-password",
        }
        result = self.run_script("--release", env=env)
        self.assertEqual(result.returncode, 0, result.stderr)
        manifest = (self.root / "android/app/src/main/AndroidManifest.xml").read_text()
        gradle = (self.root / "android/app/build.gradle.kts").read_text()
        properties = (self.root / "android/key.properties").read_text()
        self.assertIn(env["ADMOB_APP_ID"], manifest)
        self.assertIn('create("release")', gradle)
        self.assertIn('signingConfig = signingConfigs.getByName("release")', gradle)
        self.assertIn("import java.util.Properties", gradle)
        self.assertIn('keystoreProperties.getProperty("keyAlias")', gradle)
        self.assertNotIn(" as String", gradle)
        self.assertNotIn("getByName(\"debug\")", gradle)
        self.assertIn(env["ANDROID_KEY_PASSWORD"], properties)
        self.assertEqual(
            (self.root / "android/app/upload-keystore.jks").read_bytes(),
            b"test-keystore",
        )

    def test_release_configuration_fails_when_owner_secrets_are_missing(self):
        result = self.run_script("--release", env={"ADMOB_APP_ID": "ca-app-pub-1~2"})
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("ADMOB_BANNER_AD_UNIT_ID", result.stderr)


if __name__ == "__main__":
    unittest.main()
