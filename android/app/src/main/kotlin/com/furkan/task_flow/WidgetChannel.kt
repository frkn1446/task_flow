package com.furkan.task_flow

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** The MethodChannel that hands the widget snapshot to [AppWidgets] (ROADMAP 4.4.8). */
object WidgetChannel {
    const val NAME = "task_flow/widgets"

    fun register(engine: FlutterEngine, context: Context) {
        val app = context.applicationContext
        MethodChannel(engine.dartExecutor.binaryMessenger, NAME).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "update" -> {
                        val json = org.json.JSONObject(call.arguments as Map<*, *>).toString()
                        AppWidgets.save(app, json)
                        AppWidgets.refreshAll(app)
                        result.success(null)
                    }
                    "stored" -> result.success(AppWidgets.load(app)?.toString())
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
}
