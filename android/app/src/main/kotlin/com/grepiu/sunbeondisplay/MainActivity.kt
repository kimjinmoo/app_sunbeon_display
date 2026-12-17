package com.grepiu.sunbeondisplay

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val SCREEN_KEEP_ON_CHANNEL = "com.grepiu.sunbeondisplay/screen_keep_on"
    }

    private var keepScreenOn: Boolean = true

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        applyKeepScreenOn(true)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SCREEN_KEEP_ON_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setEnabled" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: true
                        applyKeepScreenOn(enabled)
                        result.success(true)
                    }

                    "isEnabled" -> {
                        val active = (window.attributes.flags and
                            WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON) != 0
                        result.success(active)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    override fun onResume() {
        super.onResume()
        if (keepScreenOn) {
            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }

    private fun applyKeepScreenOn(enabled: Boolean) {
        keepScreenOn = enabled
        runOnUiThread {
            if (enabled) {
                window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            } else {
                window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            }
        }
    }
}
