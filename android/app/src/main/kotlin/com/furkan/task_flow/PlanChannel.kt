package com.furkan.task_flow

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** The MethodChannel between Dart and [PlanNotifications] (ROADMAP 2.6.2). */
object PlanChannel {
    const val NAME = "task_flow/plan_notifications"

    fun register(engine: FlutterEngine, context: Context) {
        val app = context.applicationContext
        MethodChannel(engine.dartExecutor.binaryMessenger, NAME).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "schedule" -> {
                        PlanNotifications.schedule(app, call.argument<List<Map<*, *>>>("items")!!)
                        result.success(null)
                    }
                    "cancel" -> {
                        PlanNotifications.cancel(app, call.argument<List<String>>("ids")!!)
                        result.success(null)
                    }
                    "pending" -> result.success(PlanNotifications.pending(app))
                    "fireNow" -> result.success(PlanNotifications.fireNow(app, call.argument<String>("id")!!))
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("plan_notifications", e.message, null)
            }
        }
    }
}
