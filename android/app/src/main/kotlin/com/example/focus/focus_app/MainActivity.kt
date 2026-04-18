package com.example.focus.focus_app

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.focus/pinning"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            if (call.method == "checkDndPermission") {
                if (notificationManager.isNotificationPolicyAccessGranted) {
                    result.success(true)
                } else {
                    val intent = Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
                    startActivity(intent)
                    result.success(false)
                }
            } else if (call.method == "startPinning") {
                try {
                    startLockTask()
                    if (notificationManager.isNotificationPolicyAccessGranted) {
                        notificationManager.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALARMS)
                    }
                    result.success(null)
                } catch (e: Exception) {
                    result.error("UNAVAILABLE", "Pinning not available.", null)
                }
            } else if (call.method == "stopPinning") {
                try {
                    stopLockTask()
                    if (notificationManager.isNotificationPolicyAccessGranted) {
                        notificationManager.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALL)
                    }
                    result.success(null)
                } catch (e: Exception) {
                    result.error("UNAVAILABLE", "Pinning stop not available.", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
