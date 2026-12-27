package com.furkan.task_flow

import android.content.Context
import android.widget.FrameLayout
import android.widget.TextView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** The MethodChannel that hands the widget snapshot to the widgets (ROADMAP 4.4.8). */
object WidgetChannel {
    const val NAME = "task_flow/widgets"

    fun register(engine: FlutterEngine, context: Context) {
        val app = context.applicationContext
        MethodChannel(engine.dartExecutor.binaryMessenger, NAME).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "update" -> {
                        WidgetSnapshot.save(app, call.arguments as String)
                        AppWidgets.draw(app)
                        result.success(null)
                    }
                    // Test hooks: what is stored, what is shown, and a tap.
                    "stored" -> result.success(WidgetSnapshot.stored(app))
                    "shown" -> result.success(shown(app))
                    "tap" -> result.success(
                        SurfaceActions.submit(
                            app,
                            call.argument<String>("surface") ?: "widget",
                            call.argument<String>("action")!!,
                            call.argument<String>("arg")!!.split(":"),
                        ),
                    )
                    // Test hook: the status widget drawn for a state.
                    "statusPixels" -> result.success(
                        StatusWidget.samplePixels(
                            app,
                            call.argument<String>("status") ?: "open",
                            call.argument<Int>("size") ?: 288,
                        ),
                    )
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("widgets", e.message, null)
            }
        }
    }

    private fun shown(app: Context): Map<String, Any?> {
        val view = SurfaceActions.view(app)
        val now = System.currentTimeMillis()
        return mapOf(
            "jobs" to view.rows.map { it.key },
            "timer" to view.timer?.title,
            "running" to view.timer?.running,
            "leftMs" to view.timer?.leftAt(now),
            "status" to view.today?.statusAt(now),
            "remaining" to view.today?.remainingAt(now),
            "summaryRed" to summaryRed(app, view),
        )
    }

    /** Whether "Bugün" as really drawn has its time line in red. */
    private fun summaryRed(app: Context, view: SurfaceView): Boolean {
        val drawn = TodayWidget.views(app, view).apply(app, FrameLayout(app))
        val red = app.getColor(R.color.widget_alert)
        return drawn.findViewById<TextView>(R.id.summary).currentTextColor == red
    }
}
