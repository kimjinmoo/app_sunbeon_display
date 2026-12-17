package com.grepiu.sunbeondisplay

import android.media.Ringtone
import android.media.RingtoneManager
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val SCREEN_KEEP_ON_CHANNEL = "com.grepiu.sunbeondisplay/screen_keep_on"
        private const val SOUND_CHANNEL = "com.grepiu.sunbeondisplay/sound"
    }

    private var keepScreenOn: Boolean = true
    private var activeRingtone: Ringtone? = null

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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SOUND_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "playCallChime" -> {
                        result.success(playNotificationChime())
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun playNotificationChime(): Boolean {
        return try {
            activeRingtone?.stop()
            val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                ?: return false
            val ringtone = RingtoneManager.getRingtone(applicationContext, uri) ?: return false
            activeRingtone = ringtone
            ringtone.play()
            true
        } catch (_: Throwable) {
            false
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
