package com.grepiu.sunbeondisplay

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.Ringtone
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val SCREEN_KEEP_ON_CHANNEL = "com.grepiu.sunbeondisplay/screen_keep_on"
        private const val SOUND_CHANNEL = "com.grepiu.sunbeondisplay/sound"
        private const val APP_INFO_CHANNEL = "com.grepiu.sunbeondisplay/app_info"
        private const val BLE_KEEP_ALIVE_CHANNEL = "com.grepiu.sunbeondisplay/ble_keep_alive"
        private const val REQ_POST_NOTIFICATIONS = 9702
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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_INFO_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getAppVersion" -> {
                        try {
                            val pkgInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                packageManager.getPackageInfo(
                                    packageName,
                                    PackageManager.PackageInfoFlags.of(0)
                                )
                            } else {
                                @Suppress("DEPRECATION")
                                packageManager.getPackageInfo(packageName, 0)
                            }
                            result.success(pkgInfo.versionName ?: "1.0.0")
                        } catch (_: Throwable) {
                            result.success("1.0.0")
                        }
                    }

                    "openStore" -> {
                        val appPackage = call.argument<String>("appPackage") ?: packageName
                        try {
                            val marketIntent = Intent(
                                Intent.ACTION_VIEW,
                                Uri.parse("market://details?id=$appPackage")
                            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(marketIntent)
                            result.success(true)
                        } catch (_: Throwable) {
                            try {
                                val webIntent = Intent(
                                    Intent.ACTION_VIEW,
                                    Uri.parse("https://play.google.com/store/apps/details?id=$appPackage")
                                ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                startActivity(webIntent)
                                result.success(true)
                            } catch (_: Throwable) {
                                result.success(false)
                            }
                        }
                    }

                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BLE_KEEP_ALIVE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        if (!DisplayBleKeepAliveService.hasConnectedDevicePermission(this)) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        val managerName = call.argument<String>("managerName") ?: "순번관리하기"
                        val intent = Intent(this, DisplayBleKeepAliveService::class.java).apply {
                            putExtra(DisplayBleKeepAliveService.EXTRA_MANAGER_NAME, managerName)
                        }
                        try {
                            ContextCompat.startForegroundService(this, intent)
                            requestNotificationPermissionIfNeeded()
                            result.success(true)
                        } catch (_: Throwable) {
                            result.success(false)
                        }
                    }

                    "stop" -> {
                        try {
                            stopService(Intent(this, DisplayBleKeepAliveService::class.java))
                            result.success(true)
                        } catch (_: Throwable) {
                            result.success(false)
                        }
                    }

                    "isRunning" -> result.success(DisplayBleKeepAliveService.isRunning)

                    "requestIgnoreBatteryOptimization" -> {
                        requestBatteryOptimizationExemptionIfNeeded()
                        result.success(null)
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
            window.decorView.keepScreenOn = true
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
            window.decorView.keepScreenOn = enabled
        }
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
            != PackageManager.PERMISSION_GRANTED
        ) {
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                REQ_POST_NOTIFICATIONS
            )
        }
    }

    @SuppressLint("BatteryLife")
    private fun requestBatteryOptimizationExemptionIfNeeded() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        try {
            val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
            if (!pm.isIgnoringBatteryOptimizations(packageName)) {
                val intent = Intent(
                    Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                    Uri.parse("package:$packageName")
                )
                startActivity(intent)
            }
        } catch (_: Throwable) {
        }
    }
}
