package com.furkan.task_flow

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import org.json.JSONArray
import org.json.JSONObject

/**
 * Planning, summary, reminder and weekly notifications (ROADMAP 2.6.2). Dart
 * decides what is due and when; this object only keeps the list, arms one
 * exact alarm per item and posts the notification when it rings. The list
 * lives in SharedPreferences so a reboot can arm it again without Dart.
 */
object PlanNotifications {
    private const val PREFS = "plan_notifications"
    private const val KEY = "items"

    private val CHANNELS = mapOf(
        "planning" to "Planlama",
        "dailySummary" to "Kalan süre özeti",
        "reminders" to "Hatırlatıcılar",
        "weekly" to "Haftalık değerlendirme",
        "nudge" to "Boşta dürtmesi",
    )

    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun load(c: Context): MutableMap<String, JSONObject> {
        val out = linkedMapOf<String, JSONObject>()
        val raw = prefs(c).getString(KEY, null) ?: return out
        val arr = JSONArray(raw)
        for (i in 0 until arr.length()) {
            val o = arr.getJSONObject(i)
            out[o.getString("id")] = o
        }
        return out
    }

    private fun save(c: Context, items: Map<String, JSONObject>) {
        val arr = JSONArray()
        items.values.forEach { arr.put(it) }
        prefs(c).edit().putString(KEY, arr.toString()).apply()
    }

    private fun alarmIntent(c: Context, id: String): PendingIntent =
        PendingIntent.getBroadcast(
            c,
            id.hashCode(),
            Intent(c, PlanAlarmReceiver::class.java)
                .setAction("com.furkan.task_flow.PLAN_ALARM_${id.hashCode()}")
                .putExtra("id", id),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    private fun arm(c: Context, id: String, at: Long) {
        val am = c.getSystemService(AlarmManager::class.java)
        try {
            am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, alarmIntent(c, id))
        } catch (e: SecurityException) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, alarmIntent(c, id))
        }
    }

    private fun ensureChannels(c: Context) {
        val m = c.getSystemService(NotificationManager::class.java)
        for ((id, name) in CHANNELS) {
            m.createNotificationChannel(
                NotificationChannel("plan_$id", name, NotificationManager.IMPORTANCE_DEFAULT),
            )
        }
    }

    /** Adds or replaces [items] (maps with id, atMs, channel, title, text, target). */
    fun schedule(c: Context, items: List<Map<*, *>>) {
        val stored = load(c)
        for (m in items) {
            val id = m["id"] as String
            val o = JSONObject()
                .put("id", id)
                .put("atMs", (m["atMs"] as Number).toLong())
                .put("channel", m["channel"] as String)
                .put("title", m["title"] as String)
                .put("text", m["text"] as String)
                .put("target", m["target"] as String)
            stored[id] = o
            arm(c, id, o.getLong("atMs"))
        }
        save(c, stored)
    }

    fun cancel(c: Context, ids: List<String>) {
        val stored = load(c)
        val am = c.getSystemService(AlarmManager::class.java)
        for (id in ids) {
            am.cancel(alarmIntent(c, id))
            stored.remove(id)
        }
        save(c, stored)
    }

    /** Everything that is armed, for the test hooks and the diff check. */
    fun pending(c: Context): List<String> = load(c).keys.toList()

    private fun post(c: Context, o: JSONObject) {
        ensureChannels(c)
        val open = PendingIntent.getActivity(
            c,
            o.getString("id").hashCode(),
            Intent(Intent.ACTION_VIEW, Uri.parse("taskflow:/${o.getString("target")}"))
                .setClass(c, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val n = Notification.Builder(c, "plan_${o.getString("channel")}")
            .setSmallIcon(c.applicationInfo.icon)
            .setContentTitle(o.getString("title"))
            .setContentText(o.getString("text"))
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        c.getSystemService(NotificationManager::class.java).notify(o.getString("id").hashCode(), n)
    }

    /** An alarm rang: post the notification and forget the item. */
    fun onAlarm(c: Context, id: String) {
        val stored = load(c)
        val o = stored.remove(id) ?: return
        save(c, stored)
        post(c, o)
    }

    /** Test hook: posts the item at once, as if its alarm had rung. */
    fun fireNow(c: Context, id: String): Boolean {
        val o = load(c)[id] ?: return false
        onAlarm(c, id)
        return true
    }

    /** After a reboot: arm what is still ahead, drop what passed. */
    fun restore(c: Context) {
        val stored = load(c)
        val now = System.currentTimeMillis()
        val keep = linkedMapOf<String, JSONObject>()
        for ((id, o) in stored) {
            if (o.getLong("atMs") > now) {
                keep[id] = o
                arm(c, id, o.getLong("atMs"))
            }
        }
        save(c, keep)
    }
}

class PlanAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        PlanNotifications.onAlarm(context.applicationContext, intent.getStringExtra("id") ?: return)
    }
}
