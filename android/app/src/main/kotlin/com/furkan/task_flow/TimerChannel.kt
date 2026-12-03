package com.furkan.task_flow

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * The MethodChannel between Dart and the timer notification code. It is
 * registered on the UI engine (MainActivity) and on the headless engine that
 * runs a notification action while the app is closed.
 */
object TimerChannel {
    const val NAME = "task_flow/timer_notification"

    fun register(
        engine: FlutterEngine,
        context: Context,
        onDone: (() -> Unit)? = null,
        onPermission: ((MethodChannel.Result) -> Unit)? = null,
        openSettings: ((String) -> Unit)? = null,
    ) {
        val app = context.applicationContext
        MethodChannel(engine.dartExecutor.binaryMessenger, NAME).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "show" -> result.success(
                        TimerNotifications.show(app, TimerSpec.fromMap(call.arguments as Map<*, *>)),
                    )
                    "clear" -> {
                        TimerNotifications.clear(app)
                        result.success(null)
                    }
                    "status" -> result.success(TimerNotifications.status(app))
                    "fireAction" -> result.success(
                        TimerNotifications.fireAction(app, call.argument<String>("title")!!),
                    )
                    // Test hooks: what a reboot does, and a notification the
                    // system lost (swiped away by a vendor tweak, say).
                    "testRestore" -> {
                        TimerNotifications.restore(app)
                        result.success(null)
                    }
                    "testDismiss" -> {
                        TimerNotifications.dismissOngoing(app)
                        result.success(null)
                    }
                    "dndAccess" -> result.success(TimerNotifications.dndAccessGranted(app))
                    "dndOn" -> result.success(TimerNotifications.dndOn(app))
                    "dndOff" -> {
                        TimerNotifications.dndOff(app)
                        result.success(null)
                    }
                    "requestPermission" ->
                        if (onPermission == null) result.success(false) else onPermission(result)
                    "openSettings" -> {
                        openSettings?.invoke(call.argument<String>("kind")!!)
                        result.success(null)
                    }
                    "done" -> {
                        onDone?.invoke()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("timer_notification", e.message, null)
            }
        }
    }
}
