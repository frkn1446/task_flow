package com.furkan.task_flow

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Keeps what the widgets say about time true while the app is closed
 * (DNT-34 F7): one exact alarm at the next instant something on them turns
 * (the running item is used up, the work no longer fits, the logical day
 * ends). At the day's end Dart works everything out again; otherwise the
 * widgets are only drawn anew. No new permission: the app already holds
 * USE_EXACT_ALARM (DNT-26).
 */
object WidgetClock {
    /** A day end that could not be worked out is tried again after this. */
    private const val RETRY_MS = 15 * 60_000L

    private var lastRefresh = 0L

    private fun intent(c: Context): PendingIntent = PendingIntent.getBroadcast(
        c,
        7301,
        Intent(c, WidgetClockReceiver::class.java),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    fun arm(c: Context) {
        val am = c.getSystemService(AlarmManager::class.java)
        val today = SurfaceActions.view(c).today
        if (!AppWidgets.anyPlaced(c) || today == null) {
            am.cancel(intent(c))
            return
        }
        val now = System.currentTimeMillis()
        val dayEnd = when {
            today.dayEndsAt > now -> today.dayEndsAt + 1_000
            now - lastRefresh in 0 until RETRY_MS -> lastRefresh + RETRY_MS
            else -> now + 1_000
        }
        val at = listOf(today.tightAt, today.runEndAt).filter { it > now }
            .fold(dayEnd) { a, b -> minOf(a, b) }
        try {
            am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent(c))
        } catch (e: SecurityException) {
            android.util.Log.w("task_flow", "No exact alarm for the widgets", e)
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent(c))
        }
    }

    /** Lets Dart work everything out again, if a widget is there to show it. */
    fun catchUp(c: Context, pending: BroadcastReceiver.PendingResult?) {
        if (!AppWidgets.anyPlaced(c)) {
            pending?.finish()
            return
        }
        lastRefresh = System.currentTimeMillis()
        SurfaceActions.submit(c, "widget", "refresh", pending = pending)
    }

    fun onAlarm(c: Context, pending: BroadcastReceiver.PendingResult?) {
        val today = SurfaceActions.view(c).today
        if (today != null && System.currentTimeMillis() < today.dayEndsAt) {
            AppWidgets.draw(c)
            pending?.finish()
        } else {
            catchUp(c, pending)
        }
    }
}

class WidgetClockReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) =
        WidgetClock.onAlarm(context.applicationContext, goAsync())
}
