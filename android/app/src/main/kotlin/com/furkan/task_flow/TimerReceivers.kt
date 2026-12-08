package com.furkan.task_flow

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * A notification action (pause, resume, finish, +5) while the app may be
 * closed: runs the Dart entry `timerActionMain` in a headless engine, which
 * changes the session in the database and posts the updated notification
 * (ROADMAP 1.8.4, DECISIONS §8).
 */
class TimerActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.getStringExtra("action") ?: return
        val sessionId = intent.getStringExtra("sessionId") ?: return
        val app = context.applicationContext
        val pending = goAsync()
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
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(
                loader.findAppBundlePath(),
                "package:task_flow/core/notifications/background_entry.dart",
                "timerActionMain",
            ),
            listOf(action, sessionId),
        )
        // Never hold the broadcast longer than the system allows.
        handler.postDelayed(finish, 9000)
    }
}

/** An exact alarm of the timer: the plan ran out, or a reminder chime. */
class TimerAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        TimerNotifications.onAlarm(context.applicationContext, intent.getStringExtra("kind") ?: return)
    }
}

/** After a reboot the ongoing notification and its alarms come back. */
class TimerBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED &&
            intent.action != Intent.ACTION_MY_PACKAGE_REPLACED
        ) return
        TimerNotifications.restore(context.applicationContext)
        PlanNotifications.restore(context.applicationContext)
        DayRefresh.arm(context.applicationContext)
    }
}
