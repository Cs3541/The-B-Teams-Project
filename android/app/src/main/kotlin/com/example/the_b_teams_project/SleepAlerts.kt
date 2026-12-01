package com.example.the_b_teams_project

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import java.util.Calendar
import org.json.JSONArray
import org.json.JSONObject

class SleepAlerts : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra("id", -1)
        val manager = context.getSystemService(NotificationManager::class.java)
        if (intent.action == "dismiss") {
            manager.cancel(id)
            return
        }
        if (intent.action != "sleep_alert") {
            reschedule(context)
            return
        }
        val plan = plans(context).firstOrNull { it.getInt("id") == id } ?: return
        schedule(context, plan)
        if (!manager.areNotificationsEnabled()) return
        val kind = plan.getString("kind")
        val wake = kind == "wakeAlarm"
        val channel = if (wake) "sleep_wake_alarm" else "sleep_reminders"
        if (Build.VERSION.SDK_INT >= 26) {
            val settings = NotificationChannel(channel, if (wake) "Wake alarms" else "Sleep reminders",
                if (wake) NotificationManager.IMPORTANCE_HIGH else NotificationManager.IMPORTANCE_DEFAULT)
            if (wake) {
                settings.setSound(RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM),
                    AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build())
            }
            manager.createNotificationChannel(settings)
        }
        val message = when (kind) {
            "wakeAlarm" -> "Wake up" to "Your scheduled wake time has arrived."
            "bedtimeReminder" -> "Time for bed" to "Your scheduled bedtime has arrived."
            else -> weeklyMessage(context, plan) ?: return
        }
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(context, channel)
            else Notification.Builder(context)
        builder.setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(message.first).setContentText(message.second)
            .setStyle(Notification.BigTextStyle().bigText(message.second))
            .setContentIntent(openApp(context)).setAutoCancel(true)
        if (wake) {
            builder.setCategory(Notification.CATEGORY_ALARM)
                .addAction(Notification.Action.Builder(null, "Dismiss", operation(context, id, "dismiss")).build())
            if (Build.VERSION.SDK_INT >= 26) builder.setTimeoutAfter(120000)
            else builder.setSound(RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM))
        }
        val notification = builder.build()
        if (wake && Build.VERSION.SDK_INT >= 26) notification.flags = notification.flags or Notification.FLAG_INSISTENT
        manager.notify(id, notification)
    }

    companion object {
        fun store(context: Context) = context.getSharedPreferences("sleep_alerts", Context.MODE_PRIVATE)

        private fun plans(context: Context): List<JSONObject> {
            val entries = JSONArray(store(context).getString("plans", "[]"))
            return List(entries.length()) { entries.getJSONObject(it) }
        }

        fun canScheduleExactly(context: Context) = Build.VERSION.SDK_INT < 31 ||
            context.getSystemService(AlarmManager::class.java).canScheduleExactAlarms()

        private fun operation(context: Context, id: Int, action: String = "sleep_alert") =
            PendingIntent.getBroadcast(context, id, Intent(context, SleepAlerts::class.java)
                .setAction(action).putExtra("id", id), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)

        private fun openApp(context: Context) = PendingIntent.getActivity(context, 0,
            Intent(context, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE)

        fun reschedule(context: Context) {
            val alarms = context.getSystemService(AlarmManager::class.java)
            for (day in 1..7) {
                for (offset in 0..1) alarms.cancel(operation(context, 4200 + day * 10 + offset))
            }
            for (id in 4300..4301) alarms.cancel(operation(context, id))
            plans(context).forEach { schedule(context, it) }
        }

        private fun schedule(context: Context, plan: JSONObject) {
            val date = Calendar.getInstance()
            date.set(Calendar.HOUR_OF_DAY, plan.getInt("hour"))
            date.set(Calendar.MINUTE, plan.getInt("minute"))
            date.set(Calendar.SECOND, 0)
            date.set(Calendar.MILLISECOND, 0)
            val weekday = (date.get(Calendar.DAY_OF_WEEK) + 5) % 7 + 1
            date.add(Calendar.DATE, (plan.getInt("weekday") - weekday + 7) % 7)
            if (date.timeInMillis <= System.currentTimeMillis()) date.add(Calendar.DATE, 7)
            val alarm = context.getSystemService(AlarmManager::class.java)
            val pending = operation(context, plan.getInt("id"))
            val wake = plan.getString("kind") == "wakeAlarm"
            if (canScheduleExactly(context)) {
                try {
                    if (wake) alarm.setAlarmClock(AlarmManager.AlarmClockInfo(date.timeInMillis, openApp(context)), pending)
                    else alarm.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, date.timeInMillis, pending)
                    return
                } catch (_: SecurityException) {
                }
            }
            if (!wake) alarm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, date.timeInMillis, pending)
        }

        private fun weeklyMessage(context: Context, plan: JSONObject): Pair<String, String>? {
            val store = store(context)
            val recap = plan.getString("kind") == "weeklyRecap"
            if (!store.contains("logs")) {
                return if (recap) "Weekly sleep recap" to "Open Sleep Schedule to load your sleep logs." else null
            }
            val boundary = Calendar.getInstance()
            boundary.set(Calendar.HOUR_OF_DAY, 0)
            boundary.set(Calendar.MINUTE, 0)
            boundary.set(Calendar.SECOND, 0)
            boundary.set(Calendar.MILLISECOND, 0)
            boundary.add(Calendar.DATE, -((boundary.get(Calendar.DAY_OF_WEEK) + 5) % 7))
            val end = boundary.timeInMillis
            boundary.add(Calendar.DATE, -7)
            val start = boundary.timeInMillis
            val logs = JSONArray(store.getString("logs", "[]"))
            val intervals = (0 until logs.length()).map {
                val log = logs.getJSONObject(it)
                maxOf(start, log.getLong("start")) to minOf(end, log.getLong("end"))
            }.filter { it.first < it.second }.sortedBy { it.first }
            var last = start
            var total = 0L
            for ((from, until) in intervals) {
                total += maxOf(0L, until - maxOf(last, from))
                last = maxOf(last, until)
            }
            val minutes = total / 60000
            val duration = "${minutes / 60}h ${minutes % 60}m"
            if (recap) return "Weekly sleep recap" to "$duration logged last week across ${intervals.size} sleep logs."
            val goal = plan.optInt("goal")
            if (goal <= 0 || total >= goal * 60000L) return null
            val missing = (goal * 60000L - total + 59999) / 60000
            return "Weekly sleep goal missed" to "$duration logged last week, ${missing / 60}h ${missing % 60}m short of your goal."
        }
    }
}
