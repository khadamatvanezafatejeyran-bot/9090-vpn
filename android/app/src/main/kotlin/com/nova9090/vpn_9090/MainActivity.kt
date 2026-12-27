package com.nova9090.vpn_9090

import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.nova9090.vpn_9090/installed_apps",
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "getLaunchableApps" -> {
                        val intent = Intent(Intent.ACTION_MAIN)
                            .addCategory(Intent.CATEGORY_LAUNCHER)

                        val activities = if (Build.VERSION.SDK_INT >= 33) {
                            packageManager.queryIntentActivities(
                                intent,
                                PackageManager.ResolveInfoFlags.of(0),
                            )
                        } else {
                            @Suppress("DEPRECATION")
                            packageManager.queryIntentActivities(intent, 0)
                        }

                        val apps = activities
                            .mapNotNull { info ->
                                val appPackage =
                                    info.activityInfo?.packageName
                                        ?: return@mapNotNull null

                                if (appPackage == applicationContext.packageName) {
                                    return@mapNotNull null
                                }

                                mapOf(
                                    "packageName" to appPackage,
                                    "label" to info.loadLabel(packageManager).toString(),
                                )
                            }
                            .distinctBy { it["packageName"] }
                            .sortedBy { it["label"]?.lowercase() }

                        result.success(apps)
                    }

                    "getAppVersion" -> {
                        @Suppress("DEPRECATION")
                        val info = packageManager.getPackageInfo(packageName, 0)

                        val code = if (Build.VERSION.SDK_INT >= 28) {
                            info.longVersionCode
                        } else {
                            @Suppress("DEPRECATION")
                            info.versionCode.toLong()
                        }

                        result.success("${info.versionName}+$code")
                    }

                    else -> result.notImplemented()
                }
            } catch (error: Exception) {
                result.error("settings_error", error.message, null)
            }
        }
    }
}
