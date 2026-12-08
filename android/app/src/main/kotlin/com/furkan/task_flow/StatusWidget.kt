package com.furkan.task_flow

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.RemoteViews

/**
 * "Durum simgesi" (DECISIONS C39): the launcher mark, a circle with a tick,
 * whose circle shows the state of the day. Dart works the state out (the
 * `day_status` engine, from the Today builder and the budget) and sends its
 * name in the snapshot; this widget only draws it. A tap opens Bugün.
 */
class StatusWidget : AppWidgetProvider() {
    override fun onUpdate(c: Context, m: AppWidgetManager, ids: IntArray) {
        val status = AppWidgets.load(c)?.optString("status", "open") ?: "open"
        for (id in ids) m.updateAppWidget(id, views(c, status))
        DayRefresh.arm(c)
    }

    companion object {
        /** Matte yellow, as in the icon. */
        const val OPEN = 0xFFD9B44A.toInt()

        /** The background: the circle disappears, the tick stays. */
        const val DONE = 0xFF000000.toInt()

        /** Matte red, 5.02:1 on black. */
        const val TIGHT = 0xFFC85A4B.toInt()

        fun ringColor(status: String): Int = when (status) {
            "done" -> DONE
            "tight" -> TIGHT
            else -> OPEN
        }

        fun views(c: Context, status: String): RemoteViews {
            val v = RemoteViews(c.packageName, R.layout.widget_status)
            v.setInt(R.id.status_ring, "setColorFilter", ringColor(status))
            v.setContentDescription(R.id.root, c.getString(R.string.widget_status_label))
            v.setOnClickPendingIntent(R.id.root, AppWidgets.link(c, "taskflow://today", 45))
            return v
        }

        /**
         * Test hook (Patrol): draws the widget for [status] at [size] px and
         * returns the colours at the circle, the tick and the background.
         */
        fun samplePixels(c: Context, status: String, size: Int): Map<String, Int> {
            val parent = FrameLayout(c)
            val view = views(c, status).apply(c, parent)
            parent.addView(view, ViewGroup.LayoutParams(size, size))
            val spec = View.MeasureSpec.makeMeasureSpec(size, View.MeasureSpec.EXACTLY)
            parent.measure(spec, spec)
            parent.layout(0, 0, size, size)
            val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
            parent.draw(Canvas(bitmap))
            // In the 72 dp viewport: circle centre line r = 21.75 around
            // (36, 36); the tick's elbow at (33.17, 40.71) (tool/icon_gen.py).
            fun at(x: Double, y: Double) =
                bitmap.getPixel((x / 72.0 * size).toInt(), (y / 72.0 * size).toInt())
            return mapOf(
                "ring" to at(36.0 - 21.75, 36.0),
                "tick" to at(33.17, 40.71 - 1.0),
                "background" to at(36.0, 36.0 - 10.0),
                "outside" to at(36.0, 4.0),
            ).also { bitmap.recycle() }
        }
    }
}

/**
 * The widgets are worked out again when the logical day ends, also with
 * the app closed: an exact alarm at the snapshot's `dayEndsAt` runs the
 * headless Dart engine with `refresh` (C39). No new permission: the app
 * already holds USE_EXACT_ALARM (DNT-26).
 */
object DayRefresh {
    private fun intent(c: Context): PendingIntent = PendingIntent.getBroadcast(
        c,
        7301,
        Intent(c, DayRefreshReceiver::class.java),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    /** Sets the alarm for the stored day end, when a widget is placed. */
    fun arm(c: Context) {
        val app = c.applicationContext
        val am = app.getSystemService(AlarmManager::class.java)
        val at = AppWidgets.load(app)?.optLong("dayEndsAt", 0L) ?: 0L
        if (!AppWidgets.anyPlaced(app) || at <= 0L) {
            am.cancel(intent(app))
            return
        }
        // A day end that passed while the device was off: refresh now.
        val now = System.currentTimeMillis()
        val time = if (at > now) at + 5_000L else now + 5_000L
        try {
            am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time, intent(app))
        } catch (e: SecurityException) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time, intent(app))
        }
    }
}

/** The day ended: the headless engine works the widgets out again. */
class DayRefreshReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        AppWidgets.runHeadless(context.applicationContext, listOf("refresh"), goAsync())
    }
}
