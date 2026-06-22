package com.dzalg.codemaster

import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "code_master/installer"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getInstallerPackageName") {
                val installer = getInstallerPackageName()
                result.success(installer)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun getInstallerPackageName(): String? {
        return try {
            packageManager.getInstallerPackageName(packageName)
        } catch (e: PackageManager.NameNotFoundException) {
            null
        }
    }
}
