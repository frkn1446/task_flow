package com.furkan.task_flow

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

/**
 * The three home screen widgets (DNT-34 F6): "Bugün", "Şimdi" and "Durum
 * simgesi". They are drawn from [SurfaceActions.view] only. Colours, corners
 * and the dark look come from the system through resources, which the
 * launcher resolves, so they follow it without a new drawing.
 */
object AppWidgets {
    private val providers = listOf(
        TodayWidget::class.java,
        TimerWidget::class.java,
        StatusWidget::class.java,
    )

    private fun ids(c: Context, cls: Class<*>): IntArray =
        AppWidgetManager.getInstance(c).getAppWidgetIds(ComponentName(c, cls))

    /** Whether any of the app's widgets is on a home screen. */
    fun anyPlaced(c: Context): Boolean = providers.any { ids(c, it).isNotEmpty() }

    /** Draws every placed widget and sets the alarm for its next change. */
    fun draw(c: Context) {
        val m = AppWidgetManager.getInstance(c)
        val view = SurfaceActions.view(c)
        for (cls in providers) {
            val ids = ids(c, cls)
            if (ids.isEmpty()) continue
            m.updateAppWidget(
                ids,
                when (cls) {
                    TodayWidget::class.java -> TodayWidget.views(c, view)
                    TimerWidget::class.java -> TimerWidget.views(c, view)
                    else -> StatusWidget.views(
                        c,
                        view.today?.statusAt(System.currentTimeMillis()) ?: "open",
                    )
                },
            )
        }
        WidgetClock.arm(c)
    }

    /** A widget was placed or the launcher asks: draw, and fill it once. */
    fun onUpdate(provider: AppWidgetProvider, context: Context) {
        val c = context.applicationContext
        draw(c)
        if (WidgetSnapshot.load(c) == null) WidgetClock.catchUp(c, provider.goAsync())
    }

    fun linkIntent(c: Context, link: String): Intent =
        Intent(Intent.ACTION_VIEW, Uri.parse(link))
            .setClass(c, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK)

    /** The address makes every link a PendingIntent of its own. */
    fun link(c: Context, link: String): PendingIntent = PendingIntent.getActivity(
        c,
        0,
        linkIntent(c, link),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    /** The edit page of a job. */
    fun jobLink(job: WidgetJob) =
        if (job.kind == "task") "taskflow://task/${job.id}" else "taskflow://routines/${job.id}"

    /** The time of the timer: counting while it runs, standing while not. */
    fun clock(v: RemoteViews, spec: TimerSpec, named: Boolean = true) {
        val left = spec.leftAt(System.currentTimeMillis())
        v.setViewVisibility(R.id.clock, if (spec.running) View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.clock_still, if (spec.running) View.GONE else View.VISIBLE)
        if (spec.running) {
            // Down to the end, then up with a plus (like the notification).
            v.setChronometerCountDown(R.id.clock, left > 0)
            v.setChronometer(
                R.id.clock,
                SystemClock.elapsedRealtime() + left,
                if (left > 0) null else "+%s",
                true,
            )
        } else {
            v.setChronometer(R.id.clock, SystemClock.elapsedRealtime(), null, false)
            v.setTextViewText(R.id.clock_still, clockText(left) + if (named) " · ${spec.pausedText}" else "")
        }
    }

    /** "18:05", "1:18:05", "+02:10" once the plan is used up. */
    private fun clockText(leftMs: Long): String {
        val s = Math.abs(leftMs) / 1000
        val text = if (s >= 3600) {
            String.format(Locale.ROOT, "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60)
        } else {
            String.format(Locale.ROOT, "%02d:%02d", s / 60, s % 60)
        }
        return if (leftMs < 0) "+$text" else text
    }

    /** The button that starts, pauses or resumes. */
    fun toggle(c: Context, v: RemoteViews, spec: TimerSpec) {
        v.setImageViewResource(
            R.id.toggle,
            if (spec.running) R.drawable.ic_widget_pause else R.drawable.ic_widget_play,
        )
        v.setContentDescription(R.id.toggle, if (spec.running) spec.actionPause else spec.actionResume)
        v.setOnClickPendingIntent(
            R.id.toggle,
            SurfaceActions.pending(
                c,
                "widget",
                if (spec.running) "pause" else "resume",
                spec.sessionId,
            ),
        )
    }

    fun finish(c: Context, v: RemoteViews, spec: TimerSpec) {
        v.setContentDescription(R.id.finish, spec.actionFinish)
        v.setOnClickPendingIntent(
            R.id.finish,
            SurfaceActions.pending(c, "widget", "finish", spec.sessionId),
        )
    }

    /**
     * "Kalan 1 sa 40 dk · bitiş 21:30". While nobody works the end moves on
     * with every minute: a clock set ahead by what is left shows it, also
     * with the app closed. While the timer runs the end stands still.
     */
    fun summary(v: RemoteViews, today: WidgetSnapshot?) {
        val now = System.currentTimeMillis()
        val left = today?.remainingAt(now) ?: 0
        val running = today != null && today.runEndAt > now
        val pattern = if (today?.clock12 == true) "a h:mm" else "HH:mm"
        v.setTextViewText(
            R.id.summary,
            when {
                today == null -> ""
                running -> today.text("finishRunning").replace(
                    "{time}",
                    SimpleDateFormat(pattern, Locale.getDefault()).format(Date(today.runningFinish())),
                )
                left > 0 -> today.text("left").replace("{time}", minutes(left)) +
                    " · ${today.text("finish")} "
                today.jobs.isEmpty() -> today.text("done")
                else -> today.text("still")
            },
        )
        val moving = !running && left > 0
        v.setViewVisibility(R.id.finish_clock, if (moving) View.VISIBLE else View.GONE)
        if (moving) {
            v.setCharSequence(R.id.finish_clock, "setFormat24Hour", pattern)
            v.setCharSequence(R.id.finish_clock, "setFormat12Hour", pattern)
            v.setString(R.id.finish_clock, "setTimeZone", zoneAhead(now, left))
        }
        val color = if (today?.statusAt(now) == "tight") R.color.widget_alert else R.color.widget_quiet
        v.setColor(R.id.summary, "setTextColor", color)
        v.setColor(R.id.finish_clock, "setTextColor", color)
    }

    /** formatMinutes in duration_format.dart. */
    private fun minutes(total: Int): String = when {
        total < 60 -> "$total dk"
        total % 60 == 0 -> "${total / 60} sa"
        else -> "${total / 60} sa ${total % 60} dk"
    }

    /** The time zone in which it is already [ahead] minutes later. */
    private fun zoneAhead(now: Long, ahead: Int): String {
        val offset = TimeZone.getDefault().getOffset(now) / 60_000 + ahead
        // Only the hour of the day counts; ±12 h is a valid offset for all.
        val o = Math.floorMod(offset + 720, 1440) - 720
        return String.format(
            Locale.ROOT,
            "GMT%s%02d:%02d",
            if (o < 0) "-" else "+",
            Math.abs(o) / 60,
            Math.abs(o) % 60,
        )
    }
}

/**
 * "Bugün": the running timer on top, under it the routines and tasks of
 * today with ✓ and ▶. It scrolls and can be resized.
 */
class TodayWidget : AppWidgetProvider() {
    override fun onUpdate(c: Context, m: AppWidgetManager, ids: IntArray) =
        AppWidgets.onUpdate(this, c)

    companion object {
        fun views(c: Context, view: SurfaceView): RemoteViews {
            val v = RemoteViews(c.packageName, R.layout.widget_today)
            val today = view.today
            v.setTextViewText(R.id.title, today?.text("title") ?: c.getString(R.string.widget_today_label))
            v.setOnClickPendingIntent(R.id.header, AppWidgets.link(c, "taskflow://today"))
            AppWidgets.summary(v, today)

            val spec = view.timer
            v.setViewVisibility(R.id.timer, if (spec == null) View.GONE else View.VISIBLE)
            if (spec != null) {
                v.setTextViewText(R.id.timer_title, spec.title)
                v.setOnClickPendingIntent(R.id.timer_text, AppWidgets.link(c, "taskflow://timer"))
                AppWidgets.clock(v, spec)
                AppWidgets.toggle(c, v, spec)
                AppWidgets.finish(c, v, spec)
            }

            val items = RemoteViews.RemoteCollectionItems.Builder()
                .setHasStableIds(true)
                .setViewTypeCount(1)
            view.rows.forEach { items.addItem(it.key.hashCode().toLong(), row(c, it, today!!)) }
            v.setRemoteAdapter(R.id.list, items.build())
            v.setPendingIntentTemplate(
                R.id.list,
                PendingIntent.getBroadcast(
                    c,
                    0,
                    Intent(c, WidgetRowReceiver::class.java).addFlags(Intent.FLAG_RECEIVER_FOREGROUND),
                    PendingIntent.FLAG_MUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                ),
            )
            return v
        }

        private fun row(c: Context, job: WidgetJob, today: WidgetSnapshot): RemoteViews {
            val v = RemoteViews(c.packageName, R.layout.widget_today_row)
            v.setTextViewText(R.id.row_title, job.title)
            v.setTextViewText(R.id.row_detail, job.detail)
            v.setViewVisibility(R.id.row_detail, if (job.detail.isEmpty()) View.GONE else View.VISIBLE)
            v.setColor(
                R.id.row_title,
                "setTextColor",
                if (job.overdue) R.color.widget_alert else R.color.widget_text,
            )
            v.setContentDescription(R.id.check, "${today.text("complete")}: ${job.title}")
            v.setContentDescription(R.id.play, "${today.text("start")}: ${job.title}")
            fun tap(action: String) = Intent()
                .putExtra(SurfaceActions.EXTRA_ACTION, action)
                .putExtra(SurfaceActions.EXTRA_ARGS, arrayOf(job.kind, job.id))
            v.setOnClickFillInIntent(R.id.check, tap("complete"))
            v.setOnClickFillInIntent(R.id.play, tap("start"))
            v.setOnClickFillInIntent(
                R.id.row_text,
                Intent().putExtra(WidgetRowReceiver.OPEN, AppWidgets.jobLink(job)),
            )
            return v
        }
    }
}

/** A tap inside the Bugün list: ✓ and ▶, or the title, which opens the job. */
class WidgetRowReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        val open = intent.getStringExtra(OPEN)
        if (open != null) {
            app.startActivity(AppWidgets.linkIntent(app, open))
            return
        }
        SurfaceActions.submit(
            app,
            "widget",
            intent.getStringExtra(SurfaceActions.EXTRA_ACTION) ?: return,
            intent.getStringArrayExtra(SurfaceActions.EXTRA_ARGS)?.toList() ?: return,
            goAsync(),
        )
    }

    companion object {
        const val OPEN = "open"
    }
}
