package com.furkan.task_flow

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews

/**
 * "Şimdi": the running timer, or the first open job with ▶. The class keeps
 * its old name, so a timer widget placed before DNT-34 stays where it is.
 */
class TimerWidget : AppWidgetProvider() {
    override fun onUpdate(c: Context, m: AppWidgetManager, ids: IntArray) =
        AppWidgets.onUpdate(this, c)

    companion object {
        /** From this width on there is room for "Bitir" beside the timer. */
        private const val WIDE_DP = 230f

        fun views(c: Context, view: SurfaceView): RemoteViews = RemoteViews(
            mapOf(
                SizeF(100f, 40f) to views(c, view, wide = false),
                SizeF(WIDE_DP, 40f) to views(c, view, wide = true),
            ),
        )

        private fun views(c: Context, view: SurfaceView, wide: Boolean): RemoteViews {
            val v = RemoteViews(c.packageName, R.layout.widget_now)
            val spec = view.timer
            val job = view.upNext
            fun show(id: Int, visible: Boolean) =
                v.setViewVisibility(id, if (visible) View.VISIBLE else View.GONE)
            show(R.id.finish, spec != null && wide)
            show(R.id.toggle, spec != null || job != null)
            show(R.id.detail, false)
            show(R.id.clock, false)
            show(R.id.clock_still, false)
            when {
                spec != null -> {
                    v.setTextViewText(R.id.title, spec.title)
                    // Too narrow for the word; the button says it is on hold.
                    AppWidgets.clock(v, spec, named = wide)
                    AppWidgets.toggle(c, v, spec)
                    AppWidgets.finish(c, v, spec)
                    v.setOnClickPendingIntent(R.id.text, AppWidgets.link(c, "taskflow://timer"))
                }
                job != null -> {
                    v.setTextViewText(R.id.title, job.title)
                    v.setTextViewText(R.id.detail, job.detail)
                    show(R.id.detail, job.detail.isNotEmpty())
                    v.setImageViewResource(R.id.toggle, R.drawable.ic_widget_play)
                    v.setContentDescription(R.id.toggle, "${view.today!!.text("start")}: ${job.title}")
                    v.setOnClickPendingIntent(
                        R.id.toggle,
                        SurfaceActions.pending(c, "widget", "start", job.kind, job.id),
                    )
                    v.setOnClickPendingIntent(R.id.text, AppWidgets.link(c, AppWidgets.jobLink(job)))
                }
                else -> {
                    v.setTextViewText(
                        R.id.title,
                        view.today?.text("nothing") ?: c.getString(R.string.widget_timer_label),
                    )
                    v.setOnClickPendingIntent(R.id.text, AppWidgets.link(c, "taskflow://today"))
                }
            }
            return v
        }
    }
}
