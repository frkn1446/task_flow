package com.furkan.task_flow

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.RemoteViews

/**
 * "Durum simgesi" (DECISIONS C39): the launcher mark, a circle with a tick,
 * whose circle shows the state of the day: red when something is past its
 * deadline or the work no longer fits today (DNT-34 F8), also when only the
 * clock has moved on ([WidgetSnapshot.statusAt]). A tap opens Bugün.
 */
class StatusWidget : AppWidgetProvider() {
    override fun onUpdate(c: Context, m: AppWidgetManager, ids: IntArray) =
        AppWidgets.onUpdate(this, c)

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
            v.setOnClickPendingIntent(R.id.root, AppWidgets.link(c, "taskflow://today"))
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
