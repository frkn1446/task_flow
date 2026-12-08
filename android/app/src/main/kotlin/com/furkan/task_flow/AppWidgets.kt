package com.furkan.task_flow

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import org.json.JSONArray
import org.json.JSONObject

/**
 * The seven home screen widgets (ROADMAP 4.4; the status widget, C39). Dart sends one snapshot of
 * ready-made texts and colours; this file keeps it in SharedPreferences and
 * draws it. The timer widget reads the stored timer spec instead, so it is
 * right with the app closed. Every tap opens a `taskflow://` link; the
 * "✓" of the Bugün list and the timer buttons go through a headless engine.
 */
object AppWidgets {
    private const val PREFS = "widgets"
    private const val KEY = "snapshot"

    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun save(c: Context, json: String) {
        prefs(c).edit().putString(KEY, json).apply()
    }

    fun load(c: Context): JSONObject? =
        prefs(c).getString(KEY, null)?.let { JSONObject(it) }

    fun link(c: Context, link: String, code: Int): PendingIntent =
        PendingIntent.getActivity(
            c,
            code,
            Intent(Intent.ACTION_VIEW, Uri.parse(link))
                .setClass(c, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

    private val providers = listOf(
        SuggestWidget::class.java,
        TimerWidget::class.java,
        BudgetWidget::class.java,
        TodayWidget::class.java,
        PaceWidget::class.java,
        RoutinesWidget::class.java,
        StatusWidget::class.java,
    )

    /** Whether any of the app's widgets is on a home screen. */
    fun anyPlaced(c: Context): Boolean {
        val m = AppWidgetManager.getInstance(c)
        return providers.any { m.getAppWidgetIds(ComponentName(c, it)).isNotEmpty() }
    }

    /**
     * Runs `widgetActionMain(args)` of background_entry.dart in a headless
     * engine (the app may be closed) with the timer and widget channels, and
     * finishes [pending] when Dart says it is done (at the latest after 9 s).
     */
    fun runHeadless(app: Context, args: List<String>, pending: BroadcastReceiver.PendingResult) {
        val handler = Handler(Looper.getMainLooper())
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(app)
        loader.ensureInitializationComplete(app, null)
        val engine = FlutterEngine(app)
        var finished = false
        val finish = {
            if (!finished) {
                finished = true
                engine.destroy()
                pending.finish()
            }
        }
        TimerChannel.register(engine, app, onDone = { handler.post(finish) })
        WidgetChannel.register(engine, app)
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(
                loader.findAppBundlePath(),
                "package:task_flow/core/notifications/background_entry.dart",
                "widgetActionMain",
            ),
            args,
        )
        handler.postDelayed(finish, 9000)
    }

    /** Redraws every placed widget. */
    fun refreshAll(c: Context) {
        val m = AppWidgetManager.getInstance(c)
        for (cls in providers) {
            val ids = m.getAppWidgetIds(ComponentName(c, cls))
            if (ids.isEmpty()) continue
            val intent = Intent(c, cls).setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            c.sendBroadcast(intent)
            if (cls == TodayWidget::class.java) {
                m.notifyAppWidgetViewDataChanged(ids, R.id.list)
            }
        }
        DayRefresh.arm(c)
    }

    /** Takes a task off the stored Bugün list at once (the Dart side catches up). */
    fun dropTask(c: Context, id: String) {
        val snap = load(c) ?: return
        val items = snap.optJSONArray("todayItems") ?: return
        val keep = JSONArray()
        for (i in 0 until items.length()) {
            val o = items.getJSONObject(i)
            if (o.getString("id") != id) keep.put(o)
        }
        snap.put("todayItems", keep)
        save(c, snap.toString())
        refreshAll(c)
    }

    fun paint(c: Context, v: RemoteViews, snap: JSONObject?, vararg texts: Int) {
        val bg = snap?.optInt("background", 0xFFFFFFFF.toInt()) ?: 0xFFFFFFFF.toInt()
        val fg = snap?.optInt("foreground", 0xFF111111.toInt()) ?: 0xFF111111.toInt()
        v.setInt(R.id.root, "setBackgroundColor", bg)
        for (id in texts) v.setTextColor(id, fg)
    }
}

/** A widget that shows a title and a text from the snapshot. */
abstract class TextWidget(
    private val titleKey: String,
    private val textKey: String,
    private val link: String,
    private val code: Int,
    private val withBar: Boolean = false,
) : AppWidgetProvider() {
    override fun onUpdate(c: Context, m: AppWidgetManager, ids: IntArray) {
        val snap = AppWidgets.load(c)
        for (id in ids) {
            val v = RemoteViews(c.packageName, R.layout.widget_text)
            AppWidgets.paint(c, v, snap, R.id.title, R.id.text)
            v.setTextViewText(R.id.title, snap?.optString(titleKey) ?: "")
            v.setTextViewText(R.id.text, snap?.optString(textKey) ?: "")
            if (withBar) {
                v.setViewVisibility(R.id.bar, View.VISIBLE)
                v.setProgressBar(
                    R.id.bar,
                    100,
                    ((snap?.optDouble("budgetFraction", 0.0) ?: 0.0) * 100).toInt(),
                    false,
                )
            }
            v.setOnClickPendingIntent(R.id.root, AppWidgets.link(c, link, code))
            m.updateAppWidget(id, v)
        }
    }
}

/** "Şimdi ne yapsam?" (4.4.2). */
class SuggestWidget : TextWidget("suggestTitle", "suggestText", "taskflow://suggest", 41)

/** The day's time budget (4.4.4). */
class BudgetWidget : TextWidget("budgetTitle", "budgetText", "taskflow://plan", 42, withBar = true)

/** The pace card (4.4.6). */
class PaceWidget : TextWidget("paceTitle", "paceText", "taskflow://today", 43)

/** Routine progress (4.4.7). */
class RoutinesWidget : TextWidget("routinesTitle", "routinesText", "taskflow://today", 44)

/** The running timer with live time and pause / finish (4.4.3). */
class TimerWidget : AppWidgetProvider() {
    override fun onUpdate(c: Context, m: AppWidgetManager, ids: IntArray) {
        val snap = AppWidgets.load(c)
        val spec = TimerSpec.load(c)
        for (id in ids) {
            val v = RemoteViews(c.packageName, R.layout.widget_timer)
            AppWidgets.paint(c, v, snap, R.id.title, R.id.clock, R.id.text, R.id.pause, R.id.finish)
            if (spec == null) {
                v.setTextViewText(R.id.title, c.getString(R.string.widget_timer_label))
                v.setViewVisibility(R.id.clock, View.GONE)
                v.setViewVisibility(R.id.buttons, View.GONE)
                v.setTextViewText(R.id.text, snap?.optString("suggestText") ?: "")
                v.setOnClickPendingIntent(R.id.root, AppWidgets.link(c, "taskflow://suggest", 45))
            } else {
                v.setTextViewText(R.id.title, spec.title)
                v.setViewVisibility(R.id.clock, View.VISIBLE)
                v.setViewVisibility(R.id.buttons, View.VISIBLE)
                val now = System.currentTimeMillis()
                if (spec.running) {
                    // Counts down to the end, then up in overtime (like the notification).
                    val left = spec.endAtMs - now
                    v.setChronometerCountDown(R.id.clock, left > 0)
                    v.setChronometer(R.id.clock, SystemClock.elapsedRealtime() + left, null, true)
                    v.setTextViewText(R.id.text, spec.text)
                } else {
                    v.setChronometer(R.id.clock, SystemClock.elapsedRealtime(), null, false)
                    v.setTextViewText(R.id.text, spec.pausedText)
                }
                v.setTextViewText(R.id.pause, if (spec.running) spec.actionPause else spec.actionResume)
                v.setTextViewText(R.id.finish, spec.actionFinish)
                v.setOnClickPendingIntent(R.id.pause, action(c, if (spec.running) "pause" else "resume", spec.sessionId, 46))
                v.setOnClickPendingIntent(R.id.finish, action(c, "finish", spec.sessionId, 47))
                v.setOnClickPendingIntent(R.id.root, AppWidgets.link(c, "taskflow://timer", 48))
            }
            m.updateAppWidget(id, v)
        }
    }

    private fun action(c: Context, action: String, sessionId: String, code: Int): PendingIntent =
        PendingIntent.getBroadcast(
            c,
            code,
            Intent(c, TimerActionReceiver::class.java)
                .setAction("com.furkan.task_flow.WIDGET_$action")
                .putExtra("action", action)
                .putExtra("sessionId", sessionId),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

    companion object {
        fun refresh(c: Context) {
            val m = AppWidgetManager.getInstance(c)
            val ids = m.getAppWidgetIds(ComponentName(c, TimerWidget::class.java))
            if (ids.isEmpty()) return
            c.sendBroadcast(
                Intent(c, TimerWidget::class.java)
                    .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                    .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids),
            )
        }
    }
}

/** The scrollable Bugün list with "✓" (4.4.5). */
class TodayWidget : AppWidgetProvider() {
    override fun onUpdate(c: Context, m: AppWidgetManager, ids: IntArray) {
        val snap = AppWidgets.load(c)
        val empty = (snap?.optJSONArray("todayItems")?.length() ?: 0) == 0
        for (id in ids) {
            val v = RemoteViews(c.packageName, R.layout.widget_today)
            AppWidgets.paint(c, v, snap, R.id.title, R.id.empty)
            v.setTextViewText(R.id.title, snap?.optString("todayTitle") ?: "")
            v.setTextViewText(R.id.empty, snap?.optString("emptyText") ?: "")
            v.setViewVisibility(R.id.list, if (empty) View.GONE else View.VISIBLE)
            v.setViewVisibility(R.id.empty, if (empty) View.VISIBLE else View.GONE)
            v.setRemoteAdapter(R.id.list, Intent(c, TodayWidgetService::class.java))
            v.setPendingIntentTemplate(
                R.id.list,
                PendingIntent.getBroadcast(
                    c,
                    49,
                    Intent(c, WidgetActionReceiver::class.java),
                    PendingIntent.FLAG_MUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                ),
            )
            v.setOnClickPendingIntent(R.id.title, AppWidgets.link(c, "taskflow://today", 50))
            m.updateAppWidget(id, v)
        }
    }
}

class TodayWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory = Factory(applicationContext)

    private class Factory(private val c: Context) : RemoteViewsFactory {
        private var items = JSONArray()
        private var fg = 0xFF111111.toInt()

        override fun onCreate() {}
        override fun onDataSetChanged() {
            val snap = AppWidgets.load(c)
            items = snap?.optJSONArray("todayItems") ?: JSONArray()
            fg = snap?.optInt("foreground", 0xFF111111.toInt()) ?: 0xFF111111.toInt()
        }
        override fun onDestroy() {}
        override fun getCount() = items.length()
        override fun getViewAt(position: Int): RemoteViews {
            val o = items.getJSONObject(position)
            val v = RemoteViews(c.packageName, R.layout.widget_today_row)
            v.setTextViewText(R.id.row_title, o.getString("title"))
            v.setTextColor(R.id.row_title, fg)
            v.setTextColor(R.id.check, AppWidgets.load(c)?.optInt("accent", fg) ?: fg)
            v.setOnClickFillInIntent(R.id.check, Intent().putExtra("complete", o.getString("id")))
            v.setOnClickFillInIntent(
                R.id.row_title,
                Intent().putExtra("open", o.getString("id")),
            )
            return v
        }
        override fun getLoadingView(): RemoteViews? = null
        override fun getViewTypeCount() = 1
        override fun getItemId(position: Int) = position.toLong()
        override fun hasStableIds() = false
    }
}

/**
 * A tap inside the Bugün list: "✓" completes the task in the database
 * through a headless engine (the app may be closed); the title opens it.
 */
class WidgetActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        val open = intent.getStringExtra("open")
        if (open != null) {
            app.startActivity(
                Intent(Intent.ACTION_VIEW, Uri.parse("taskflow://task/$open"))
                    .setClass(app, MainActivity::class.java)
                    .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK),
            )
            return
        }
        val id = intent.getStringExtra("complete") ?: return
        AppWidgets.dropTask(app, id)
        // Dart ticks the task and works the snapshot (and the status) out.
        AppWidgets.runHeadless(app, listOf("complete", id), goAsync())
    }
}
