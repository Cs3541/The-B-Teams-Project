package com.example.the_b_teams_project

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationManager
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "sleep_schedule").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "status" -> result.success(mapOf(
                        "notifications" to getSystemService(NotificationManager::class.java).areNotificationsEnabled(),
                        "exact" to SleepAlerts.canScheduleExactly(this)
                    ))
                    "notifications" -> {
                        if (Build.VERSION.SDK_INT >= 33 &&
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 42)
                        } else {
                            startActivity(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName))
                        }
                        result.success(null)
                    }
                    "exact" -> {
                        if (Build.VERSION.SDK_INT >= 31) {
                            startActivity(Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:" + packageName)))
                        }
                        result.success(null)
                    }
                    "schedule" -> {
                        val entries = JSONArray(call.arguments as String)
                        SleepAlerts.store(this).edit().putString("plans", entries.toString()).apply()
                        SleepAlerts.reschedule(this)
                        result.success(null)
                    }
                    "logs" -> {
                        SleepAlerts.store(this).edit().putString("logs", call.arguments as String).apply()
                        result.success(null)
                    }
                    "removeLog" -> {
                        val store = SleepAlerts.store(this)
                        val logs = JSONArray(store.getString("logs", "[]"))
                        val remaining = JSONArray()
                        for (i in 0 until logs.length()) {
                            if (logs.getJSONObject(i).optString("id") != call.arguments) remaining.put(logs.getJSONObject(i))
                        }
                        store.edit().putString("logs", remaining.toString()).apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (error: Exception) {
                result.error("sleep_schedule", error.message, null)
            }
        }
    }
}
